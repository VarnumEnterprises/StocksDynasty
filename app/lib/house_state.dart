// Stocks Dynasty — house state: the firm's own household —
// its brokers and their pay, and the fixtures the office
// holds — held in the app layer under the save store's
// discipline.
//
// Decision 93 (Gregory, Dec 8, 2026) rules the pay shape: a
// broker costs a modest era salary PLUS a share of the
// commissions on the accounts he serves — his book. Decision
// 95 rules the upgrades: an era catalog of real fixtures at
// researched prices, bought once and owned thereafter, their
// standing shown in the office the clients see. Decision 98
// holds the purses apart through all of it: pay and fixtures
// are the FIRM's money moving, never the clients'.
//
// This file is that household's state for one firm: the
// brokers on staff and what each is owed and has drawn, the
// commissions each book has produced in the standing pay
// period, the fixtures the office holds, and the last
// payroll's itemized record. The technology pass (0.4.x)
// adds the household's standing in the era's machinery: the
// ticker service's form and its lease, the leases the
// office's fixtures stand on and the rent owing they can
// leave, and the names the firm watches for its quotations
// board. The pay rules and the fixture
// catalog stand here as data, cited to the balance research
// (BALANCE-RESEARCH-2026-12-08-v1) the way the commission
// schedule stands cited in the engine. The settlement and the
// buying stand in lib/house.dart; the screens that show the
// household stand in the office, the client desk, and the
// catalog page.
//
// Why the state stands in the app layer, beside the save and
// not inside it: the engine's GameSave is the Swift oracle's
// format, byte for byte, and nothing in this build reaches
// the engine — payroll and purchases move the firm's cash
// through the portfolio's standing mutation points, exactly
// as a client trade's commission credits it, and no engine
// behavior reads a broker's pay. The household therefore
// persists the way the client book and the tray persist: one
// file per firm in a folder of its own inside the saves
// folder — saves/houses/<firmID>.json — in the save's
// canonical form, written atomically inside the session's one
// serialized save chain, after the tray.
//
// The book a broker serves (Decision 93): every key client's
// account names the broker whose book it stands in (lib/
// client_state.dart). A firm opens with the head broker alone
// on the roster, and the whole book — every key client, and
// the pooled book with them — stands in his book until the
// staffing build's hires (Decision 34; lib/staffing.dart)
// divide it at the player's hand: an account names its
// broker, and a commission follows the account.

import 'package:stocks_dynasty_engine/stocks_dynasty_engine.dart';

import 'client_state.dart';
import 'exchange_traded_funds.dart';
import 'index_options.dart';
import 'options.dart';

/// The stable id of the head broker's roster entry: the one
/// broker every firm opens with, whose book is the firm's
/// whole book until the player seats accounts in a hired
/// broker's book (Decision 34; lib/staffing.dart).
const String kHeadBrokerID = 'head-broker';

/// The broker whose book one client's account stands in: the
/// account's own naming where it carries one, and the head
/// broker where it does not — a book written before accounts
/// named their brokers reads as the head broker's book, which
/// is the only book there was to stand in.
String brokerIDOfAccount(ClientAccountState account) {
  return account.brokerID ?? kHeadBrokerID;
}

/// The broker whose book the pooled book stands in, under the
/// key accounts' own resolution: the pooled book's own naming
/// where it carries one, and the head broker where it does
/// not — the pooled book stood in his book before it named
/// one, as every account did.
String brokerIDOfPooled(PooledBookState pooled) {
  return pooled.brokerID ?? kHeadBrokerID;
}

/// One dated form of the broker pay rules (Decision 93), in
/// the commission schedule's own shape: the rules in force on
/// a date are the last form whose morning has come. The
/// figures are the balance research's, cited in each form's
/// note; a figure the research does not carry does not stand
/// here.
class BrokerPayRule {
  const BrokerPayRule({
    required this.inForceFrom,
    required this.weeklySalaryCents,
    required this.shareNumerator,
    required this.shareDenominator,
    required this.note,
  });

  /// The first morning this form governs.
  final GameDate inForceFrom;

  /// The salary one broker draws for one week, in cents.
  final int weeklySalaryCents;

  /// The broker's share of his book's gross commissions, as
  /// an exact fraction: numerator over denominator.
  final int shareNumerator;
  final int shareDenominator;

  /// The citation the figures stand on, in the research's own
  /// labels.
  final String note;

  /// The share of one period's commissions, in cents: the
  /// exact fraction of the whole, rounded half-up to the cent
  /// once — the schedule's own final-rounding discipline,
  /// applied once per broker per settlement.
  int shareOfCents(int commissionCents) {
    final int scaled = commissionCents * shareNumerator;
    return (2 * scaled + shareDenominator) ~/ (2 * shareDenominator);
  }
}

/// The pay rules across the century, as the research carries
/// them. Era 1 stands alone for now; a later era's form joins
/// the list when its era builds, on its own research — the
/// 1952 salary instance in the record (a customer's man at
/// $50 per week, a documented court finding) is Era 3's
/// anchor, and it does not stand here ahead of its era.
const List<BrokerPayRule> kBrokerPayRules = <BrokerPayRule>[
  BrokerPayRule(
    inForceFrom: GameDate(year: 1926, month: 1, day: 1),
    weeklySalaryCents: 1000,
    shareNumerator: 1,
    shareDenominator: 3,
    note:
        'The salary stands at the record\'s one Era 1 '
        'instance: a customer\'s man at 10 dollars per week '
        '(Irving '
        'M. Weiss, hired early 1929 at a midtown boutique '
        'house; an anecdote in the record, labeled as such — '
        'the research carries no Era 1 scale, and none is '
        'drawn). The share stands at a third of the book\'s '
        'gross commissions: the documented band is 33 to 45 '
        'percent (the Tully Committee, 1995), and a period '
        'official described the fixed-rate era\'s take as "a '
        'third to a half" (Commissioner Sommer, 1975) — the '
        'third is the band\'s documented floor, and the '
        'band\'s upper reaches belong to the recruiting '
        'market, which is the poaching build\'s ground.',
  ),
];

/// The pay rules in force on [date]: the last form whose
/// morning has come, or the first form for a date before any
/// of them — the era opens under its own rules.
BrokerPayRule brokerPayRuleOn(GameDate date) {
  BrokerPayRule standing = kBrokerPayRules.first;
  for (final BrokerPayRule rule in kBrokerPayRules) {
    if (rule.inForceFrom <= date) {
      standing = rule;
    }
  }
  return standing;
}

/// The share of a pay rule, in words for the office line: a
/// third, a half, or the plain fraction where the words have
/// no shorter form.
String payShareWords(BrokerPayRule rule) {
  if (rule.shareNumerator == 1 && rule.shareDenominator == 3) {
    return 'a third';
  }
  if (rule.shareNumerator == 1 && rule.shareDenominator == 2) {
    return 'a half';
  }
  return '${rule.shareNumerator} of every '
      '${rule.shareDenominator} parts';
}

/// One fixture of the era catalog (Decision 95): a real item
/// a firm of the date could truly buy, at the price the
/// research carries, with its source standing beside it. An
/// item whose price the record carries only as a range, or
/// not at all, does not stand in the catalog — the register
/// of what was left out, and why, stands below the catalog
/// (kFixtureRegister) and in the build report.
class FixtureCatalogEntry {
  const FixtureCatalogEntry({
    required this.id,
    required this.name,
    required this.description,
    required this.priceCents,
    required this.availableFrom,
    required this.sourceNote,
    this.monthlyLeaseCents = 0,
    this.activationCents = 0,
    this.availableUntil,
    this.requiresFixtureID,
  });

  /// The fixture's stable id, the name its ownership stands
  /// under in the house state.
  final String id;

  /// The fixture's full name, as the era's own trade named it.
  final String name;

  /// One plain line on what the fixture is and does in the
  /// office's working life, from the record.
  final String description;

  /// The researched price, in cents: a one-time purchase,
  /// charged once to firm cash and owned thereafter. A lease
  /// entry carries no purchase price: its price stands in
  /// [monthlyLeaseCents].
  final int priceCents;

  /// The fixture's monthly lease, in cents, where the era
  /// leased the thing rather than selling it — the ticker's
  /// own form, and the projection service's (Decision 95:
  /// one-time purchases one-time and leases recurring). Zero
  /// on a purchase entry. A lease is taken at its catalog
  /// control with nothing charged on the day; the rent
  /// settles monthly with the house settlements
  /// (lib/house.dart).
  final int monthlyLeaseCents;

  /// Whether this entry is a lease rather than a purchase.
  bool get isLease => monthlyLeaseCents > 0;

  /// The one-time charge taken with a lease on the day the
  /// lease is taken, in cents, where the record carries one:
  /// a service's setup or activation fee (the dial-up
  /// connection's 25-dollar setup; broadband's 60-dollar
  /// activation — Decision 151). Charged once, to firm cash,
  /// at the taking (lib/house.dart, buyFixture); the rent
  /// itself settles monthly as every lease's does. Zero on
  /// every entry whose record carries no such charge. The
  /// figures stood stated in the two entries' source notes
  /// only, and no money moved for them, until the sweep
  /// fix build charged them (Bug Sweep M-8, Dec 19, 2026).
  final int activationCents;

  /// The first morning the fixture can be bought: the era of
  /// its making. A fixture is never sold before its date —
  /// no look-ahead in furniture any more than in prices.
  final GameDate availableFrom;

  /// The first morning the fixture can no longer be bought,
  /// where the record closes its purchase: the line
  /// discontinued, the model retired. Null on every entry
  /// whose purchase stands open — a fixture already held
  /// stands in the room regardless; the closing retires the
  /// purchase, never the machine (the Selectric's standing,
  /// ERA6-FIXTURE-PRICES-2026-12-16-v1).
  final GameDate? availableUntil;

  /// The fixture that must already stand in the office
  /// before this one is offered, where the catalog steps:
  /// the desk workstation's second, third, and fourth
  /// screens stand behind the screens before them
  /// (Decision 141). Null on every unstepped entry.
  final String? requiresFixtureID;

  /// The citation the price stands on.
  final String sourceNote;

  /// Whether a firm standing on [date] can buy this fixture.
  bool availableOn(GameDate date) =>
      date >= availableFrom &&
      (availableUntil == null || date < availableUntil!);
}

/// The dial-up internet connection's documented repricing
/// (Decision 151, as ruled Dec 17, 2026): the connection
/// stands in the catalog at 19 dollars and 95 cents a
/// month from its October 1, 1995 entry, and its charge
/// moves to 21 dollars and 95 cents a month from June
/// 2001 — the documented cross-provider figure of that
/// season, published by AT&T WorldNet and EarthLink
/// alike (ERA7-FIXTURE-PRICES-2026-12-17-v1, Section
/// 4.1). America Online's 23 dollars and 90 cents of May
/// 2001 was one house's figure and is not keyed. The
/// catalog entry and a lease already taken keep the
/// entry figure in their own fields; the rate a month is
/// charged at reads here, at this one choice point, and
/// the lease settlement in lib/house.dart splits any
/// period the keying morning cuts.
const GameDate kInternetConnectionRepricedFrom = GameDate(
  year: 2001,
  month: 6,
  day: 1,
);

/// The dial-up connection's monthly charge from June 1,
/// 2001, in cents: 21 dollars and 95 cents, documented.
const int kInternetConnectionRepricedMonthlyCents = 2195;

/// The dial-up internet connection's monthly charge, in
/// cents, for a month standing on [date]: the entry
/// figure before June 2001, the documented moved figure
/// from that morning on.
int internetConnectionMonthlyLeaseCentsOn(GameDate date) {
  return date.compareTo(kInternetConnectionRepricedFrom) >= 0
      ? kInternetConnectionRepricedMonthlyCents
      : 1995;
}

/// The Era 1 fixture catalog: the Burroughs machines at the
/// record's documented point prices, and — since the
/// technology pass's priced research landed
/// (TECHNOLOGY-FIXTURE-PRICES-2026-12-11-v1) — the Trans-Lux
/// projection service on its documented lease and the radio
/// console at its documented list price. The ticker service
/// itself stands apart from the catalog: every firm holds it
/// from its founding morning, on the lease the research
/// documents (kTickerLeaseGlassDomeCents), and its black-box
/// conversion stands at the catalog page's own panel
/// (lib/house.dart). What the research still cannot price —
/// the Teleregister board, and the larger quotations board
/// of the board-size upgrade — stands in the register below
/// the catalog, visible and unpriced, exactly as the record
/// carries it. No fixture in this catalog carries a
/// mechanical effect on prices or knowledge: the record
/// rules no such effect for any of them, so each is standing
/// and color — what the office holds, and what the clients
/// see when they call. The technology fixtures change the
/// room the office stands in (lib/technology.dart), which is
/// presentation, the fixture's proper effect under
/// Decision 95.
const List<FixtureCatalogEntry> kEra1FixtureCatalog = <FixtureCatalogEntry>[
  FixtureCatalogEntry(
    id: 'trans-lux',
    name: 'Trans-Lux Projection Service',
    description:
        'The tape projected on a ground-glass screen '
        'the whole room reads at once, in place of one man '
        'reading a strip of paper at the dome. The projector '
        'and screen are leased with their maintenance; the '
        'ticker service the screen projects stands apart, '
        'and is still owed.',
    priceCents: 0,
    monthlyLeaseCents: 5000,
    availableFrom: GameDate(year: 1927, month: 1, day: 1),
    sourceNote:
        'The base rate of the stock quotation '
        'projection lease stood at 50 dollars a month in '
        'January 1935 (Morny v. Western Union, 40 F. Supp. '
        '193, quoting the Movie Ticker letters of that '
        'winter): the same service, the same machines, and '
        'the same lessees, eight years after this service '
        'opens — no 1920s rate was found, and the figure '
        'carries its 1935 date with it.',
  ),
  FixtureCatalogEntry(
    id: 'radio-console',
    name: 'Radio Receiver, Console',
    description:
        'A floor-standing console set for the '
        'room: the market reports and closing prices the '
        'wire services broadcast, and the era\'s public '
        'moments in its own voice. It brings the firm no '
        'price the wire did not bring sooner; its gift is '
        'the voice.',
    priceCents: 15000,
    availableFrom: GameDate(year: 1931, month: 1, day: 1),
    sourceNote:
        'The Philco Model 15X console at its '
        'documented list price of 150 dollars (June 1932), '
        'standing in the catalog for its class: the same '
        'maker\'s consoles of the window run from 100 to '
        '250 dollars.',
  ),
  FixtureCatalogEntry(
    id: 'burroughs-class-8',
    name: 'Burroughs Class 8 Portable Adding Machine',
    description:
        'A portable adding machine for the house '
        'books: the day totals, the client ledgers, and the '
        'cash, figured at a desk instead of in a head.',
    priceCents: 10000,
    availableFrom: GameDate(year: 1925, day: 1, month: 1),
    sourceNote:
        'Burroughs collector reference '
        '(burroughsinfo.com); the price of 100 dollars is '
        'corroborated '
        'by a Burroughs Magazine advertisement of May 1927.',
  ),
  FixtureCatalogEntry(
    id: 'burroughs-class-9',
    name:
        'Burroughs Class 9 Portable Adding and '
        'Subtracting Machine',
    description:
        'A portable machine that adds and subtracts: '
        'an account that runs both ways is figured both ways, '
        'at the desk where it stands.',
    priceCents: 20000,
    availableFrom: GameDate(year: 1926, month: 1, day: 1),
    sourceNote:
        'Burroughs collector reference '
        '(burroughsinfo.com).',
  ),
  FixtureCatalogEntry(
    id: 'burroughs-class-7',
    name:
        'Burroughs Class 7 Moon-Hopkins Bookkeeping '
        'and Billing Machine',
    description:
        'A bookkeeping and billing machine: the '
        'house statements and the client bills, struck by '
        'machine instead of written out by hand.',
    priceCents: 65000,
    availableFrom: GameDate(year: 1923, month: 1, day: 1),
    sourceNote:
        'Burroughs collector reference '
        '(burroughsinfo.com); the model stood in production '
        'from 1923 to 1957.',
  ),
  // ------------------------------------------------------------
  // The Era 2 entries (ERA2 fixture research, Dec 13, 2026):
  // the same catalog, gated by their dates — the list a 1940s
  // office reads. The descriptions stand in the Era 1 manner,
  // authored at the build on the research's record; the
  // prices and their standings are the research's own.
  // ------------------------------------------------------------
  FixtureCatalogEntry(
    id: 'burroughs-classes-20-30',
    name: 'Burroughs Classes 20 to 30 Bookkeeping Machines',
    description:
        'The heavy bookkeeping machines of the '
        'regulated office: the ledgers, the statements, and '
        'the annual reports of a house whose paper the '
        'Commission now reads, figured at speed and struck '
        'clean.',
    priceCents: 155700,
    availableFrom: GameDate(year: 1941, month: 7, day: 1),
    sourceNote:
        'The price of 1,557 dollars stands on the '
        'United States government price list of 1941 to 1942 '
        'for the Burroughs Classes 20 to 30: a government '
        'list price, not a retail one, and the entry carries '
        'it as such.',
  ),
  FixtureCatalogEntry(
    id: 'burroughs-class-10',
    name: 'Burroughs Class 10 Adding Machine',
    description:
        'A desk adding machine of the postwar '
        'office: quicker keys, a fuller keyboard, and the '
        'day\u2019s totals figured where the work stands.',
    priceCents: 50000,
    availableFrom: GameDate(year: 1947, month: 1, day: 1),
    sourceNote:
        'Burroughs collector reference '
        '(burroughsinfo.com), the same standing as the '
        'Class 8 and Class 9 entries of Era 1.',
  ),
  FixtureCatalogEntry(
    id: 'second-telephone-line',
    name: 'A Second Telephone Line',
    description:
        'A second line into the office: one voice '
        'for the orders and one for everything else, in a '
        'decade when the telephone became the room\u2019s '
        'second ticker.',
    priceCents: 0,
    monthlyLeaseCents: 600,
    availableFrom: GameDate(year: 1938, month: 7, day: 1),
    sourceNote:
        'The New York Telephone tariff of the '
        'summer of 1938: six dollars a month for the line, '
        'with five dollars to put it in. The catalog\u2019s '
        'lease form charges nothing on the day a lease is '
        'taken, so the putting-in charge stands stated '
        'here, in the note, where the record carries it.',
  ),
  FixtureCatalogEntry(
    id: 'pbx-trunk',
    name: 'Private Branch Exchange, Additional Trunk',
    description:
        'An additional trunk on the office\u2019s '
        'branch exchange: the board takes another call '
        'without turning one away.',
    priceCents: 0,
    monthlyLeaseCents: 250,
    availableFrom: GameDate(year: 1938, month: 7, day: 1),
    sourceNote:
        'The New York Telephone tariff of the '
        'summer of 1938: two dollars and a half a month for '
        'an additional trunk on a private branch exchange.',
  ),
  // ------------------------------------------------------------
  // The Era 3 entry (ERA3 fixture research, Dec 14, 2026):
  // the era's one new priced fixture. The description stands
  // in the Era 1 manner, authored at the build on the
  // research's record; the price and its date are the
  // research's own.
  // ------------------------------------------------------------
  FixtureCatalogEntry(
    id: 'ibm-selectric',
    name: 'IBM Selectric Typewriter',
    description:
        'The electric typewriter in its new form: '
        'a typing element in place of the typebars, and the '
        'correspondence of the office struck clean at a '
        'speed the hand machines never reached. The machine '
        'the assistant\u2019s desk of 1961 onward actually '
        'held.',
    priceCents: 39500,
    availableFrom: GameDate(year: 1961, month: 7, day: 31),
    // The purchase closes at Era 6's opening (the Era 6
    // fixture research): the line was discontinued June
    // 30, 1987, and the record retires the purchase, not
    // the machine — a Selectric already standing in a
    // firm's room stands in the room as it stood.
    availableUntil: GameDate(year: 1988, month: 1, day: 1),
    sourceNote:
        'The IBM Selectric typewriter was '
        'introduced on July 31, 1961. It sold for 395 '
        'dollars; the wide-carriage model sold for 445 '
        'dollars (contemporary newspaper account of the '
        'unveiling, as carried in the Lexington History '
        'Museum\u2019s record; the same 395 and 445 in the '
        'period Popular Science account of November 1961, '
        'and 395 in the technology press\u2019s '
        'fiftieth-anniversary history). The compiled IBM '
        'price table carries the standard model at 395 '
        'dollars effective July 31, 1961, rising to 435 '
        'dollars on January 2, 1962: the catalog figure is '
        'the introduction price, and the January 1962 step '
        'stands as this entry\u2019s own era note.',
  ),
  // ------------------------------------------------------------
  // The television entry (Decision 138, Dec 16, 2026; the
  // research of record is TELEVISION-FIXTURE-RESEARCH-
  // 2026-12-16-v1): the broadcast receiver on the radio's
  // pattern entire — a one-time purchase at a documented
  // advertised price, its date traveling with it on the
  // Trans-Lux pattern. It stands in the catalog from Era
  // 3's first morning and in the room from its purchase
  // onward in every later era, its face following the era
  // as dressing (lib/founding.dart); the radio stands
  // undisplaced beside it, each at its own price.
  // ------------------------------------------------------------
  FixtureCatalogEntry(
    id: 'television-console',
    name: 'Television Receiver, Console',
    description:
        'A floor-standing console set for the '
        'room: the nightly newscast and the era\u2019s '
        'public moments in their own pictures, and from '
        'the autumn of 1966 the market itself in its '
        'hours. It brings the firm no price the wire did '
        'not bring sooner; its gift is the picture.',
    priceCents: 37500,
    availableFrom: GameDate(year: 1950, month: 1, day: 1),
    sourceNote:
        'The RCA Victor Highland, a 17-inch '
        'console, at its documented advertised price of '
        '375 dollars (March 6, 1951), standing in the '
        'catalog for its class: the same maker\u2019s line '
        'in the same advertisement runs from 229 dollars '
        'and 95 cents to 865 dollars, its table models '
        'from 279 dollars and 95 cents.',
  ),
  // ------------------------------------------------------------
  // The Era 6 entries (Decision 141 and Decision 146, Dec
  // 16, 2026; the research of record is ERA6-FIXTURE-
  // PRICES-2026-12-16-v1): the desk workstation — the desk
  // screen at last, in the service bureau's form — and the
  // internet connection the firm's own wire stands on.
  // The workstation steps: the first screen stands on the
  // head desk, and each further screen stands behind the
  // one before it, to the documented four-screen ceiling
  // of the era's trading desks. Each step is its own
  // workstation at the same monthly charge.
  // ------------------------------------------------------------
  FixtureCatalogEntry(
    id: 'desk-workstation',
    name: 'Desk Quotation Workstation',
    description:
        'A quotation workstation on the head desk: '
        'the last sale, the book of the day, and the '
        'client\u2019s standing, on a screen at the '
        'broker\u2019s elbow, kept by the service bureau '
        'that keeps the Street\u2019s machines. The first '
        'screen of the room, after three eras of waiting '
        'in the register.',
    priceCents: 0,
    monthlyLeaseCents: 22500,
    availableFrom: GameDate(year: 1988, month: 1, day: 1),
    sourceNote:
        'The desk quotation workstation of the '
        'era, in the ADP form: the great installations of '
        '1988 (Merrill Lynch\u2019s 23,000 systems; '
        'Shearson Lehman Hutton\u2019s nearly 20,000 '
        'workstations) replaced the Quotron fleets desk '
        'by desk. The charge stands documented as a range '
        '— 150 to 300 dollars per workstation per month '
        '(Computerworld, February 15, 1988) — and the '
        'catalog\u2019s figure of 225 dollars is a TUNING '
        'point inside that range, labeled as tuning '
        'wherever it stands (Decision 141). The era\u2019s '
        'premium form stands documented beside it, not '
        'taken as this catalog\u2019s form: the Bloomberg '
        'terminal at 1,600 dollars a month, keyed to '
        '1,700 dollars a month from 2004 on its own '
        'Schedule of Services (Decision 151), and to '
        '2,250 dollars a month from 2019 on the '
        'schedule of services of Bloomberg Finance '
        'L.P., in the City of Miami agreement, order '
        'dated May 17, 2019 (Decision 161). The premium '
        'point\u2019s road runs on in Era 9 on the '
        'vendor\u2019s renewal rates as reported: 2,500 '
        'dollars a month from January 1, 2023, and '
        '2,665 dollars a month from January 1, 2025 '
        '(NeuGroup\u2019s reports of the vendor\u2019s '
        'renewal letters, 2022 and October 9, 2024), '
        'held at reported standing, one step below the '
        'schedule point, and recorded here on the same '
        'pattern \u2014 stated, not purchasable. A '
        'further announced step from January 1, 2027 '
        'stands outside the game\u2019s span entire.',
  ),
  FixtureCatalogEntry(
    id: 'desk-workstation-second',
    name: 'Desk Quotation Workstation, Second Screen',
    description:
        'A second workstation screen on the head '
        'desk, beside the first: the era\u2019s trading '
        'desks carried two screens as a matter of course, '
        'one for the quotations and one for the book.',
    priceCents: 0,
    monthlyLeaseCents: 22500,
    availableFrom: GameDate(year: 1988, month: 1, day: 1),
    requiresFixtureID: 'desk-workstation',
    sourceNote:
        'The second screen of the documented '
        'per-desk practice (the era\u2019s trading '
        'positions carried two to four monitors): a '
        'second workstation at the same monthly charge — '
        '225 dollars, a TUNING point inside the '
        'documented range of 150 to 300 dollars per '
        'workstation per month (Computerworld, February '
        '15, 1988; Decision 141).',
  ),
  FixtureCatalogEntry(
    id: 'desk-workstation-third',
    name: 'Desk Quotation Workstation, Third Screen',
    description:
        'A third workstation screen on the head '
        'desk: the quotations, the book, and the news of '
        'the day standing open together, as the busiest '
        'desks of the era stood.',
    priceCents: 0,
    monthlyLeaseCents: 22500,
    availableFrom: GameDate(year: 1988, month: 1, day: 1),
    requiresFixtureID: 'desk-workstation-second',
    sourceNote:
        'The third screen of the documented '
        'per-desk practice: a third workstation at the '
        'same monthly charge — 225 dollars, a TUNING '
        'point inside the documented range of 150 to 300 '
        'dollars per workstation per month (Computerworld, '
        'February 15, 1988; Decision 141).',
  ),
  FixtureCatalogEntry(
    id: 'desk-workstation-fourth',
    name: 'Desk Quotation Workstation, Fourth Screen',
    description:
        'A fourth workstation screen on the head '
        'desk: the documented ceiling of the era\u2019s '
        'desk practice, the full row of a working '
        'trader\u2019s desk in the boom\u2019s last years.',
    priceCents: 0,
    monthlyLeaseCents: 22500,
    availableFrom: GameDate(year: 1988, month: 1, day: 1),
    requiresFixtureID: 'desk-workstation-third',
    sourceNote:
        'The fourth screen, the documented '
        'ceiling of the era\u2019s per-desk practice (a '
        'day trader photographed May 16, 1999 at four '
        'monitors; the operating system\u2019s support '
        'for nine, from June 25, 1998, is a system limit '
        'and not house practice): a fourth workstation '
        'at the same monthly charge — 225 dollars, a '
        'TUNING point inside the documented range of 150 '
        'to 300 dollars per workstation per month '
        '(Computerworld, February 15, 1988; Decision 141).',
  ),
  FixtureCatalogEntry(
    id: 'internet-connection',
    name: 'Internet Connection',
    description:
        'The office\u2019s connection to the wire: '
        'the research desk\u2019s new library, the post '
        'that travels in a moment, and — from 1996 — the '
        'door the firm\u2019s own online channel stands '
        'behind, where clients reach their accounts at '
        'any hour.',
    priceCents: 0,
    monthlyLeaseCents: 1995,
    activationCents: 2500,
    availableFrom: GameDate(year: 1995, month: 10, day: 1),
    availableUntil: GameDate(year: 2025, month: 10, day: 1),
    sourceNote:
        'Unlimited access at 19 dollars and 95 '
        'cents a month, documented from the autumn of '
        '1995 (EarthLink\u2019s Form 10-K for 1996) and '
        'standing as the cross-provider figure from the '
        'end of 1996, with a one-time setup charge of 25 '
        'dollars, charged to firm cash on the day the '
        'connection is taken (Bug Sweep M-8, Dec 19, '
        '2026). Its published '
        'price moves to 21 dollars and 95 cents a month '
        'from June 2001, the documented cross-provider '
        'figure of that season (AT&T WorldNet and '
        'EarthLink alike), and the settlement reads the '
        'rate standing in each month it covers at the '
        'choice point above this catalog (Decision 151). '
        'The connection closes to new purchase at '
        'October 1, 2025 (Decision 174): the form\u2019s '
        'principal bearer, America Online, discontinued '
        'its dial-up service on September 30, 2025 '
        '(announced August 2025), the Census having '
        'counted 163,401 dial-up-only households in '
        '2023 and the NetZero and Juno remnants standing '
        'noted beside it. A connection held stands to '
        'the era\u2019s end entire.',
  ),
  // The Era 7 entry (Decision 151, Dec 17, 2026; the
  // research of record is ERA7-FIXTURE-PRICES-2026-12-
  // 17-v1, Section 4): broadband, the always-on
  // connection — a successor fixture standing beside the
  // dial-up connection, not a redressing of it, the two
  // priced side by side for the era entire.
  FixtureCatalogEntry(
    id: 'broadband-connection',
    name: 'Broadband Connection',
    description:
        'The always-on connection: access by cable '
        'modem or digital subscriber line, standing '
        'connected whether or not a session is open, '
        'occupying no telephone line and dialing '
        'nothing. It stands beside the dial-up '
        'connection, not in its place \u2014 a different '
        'service in kind, sold by different sellers on '
        'different plant, and the firm\u2019s wire runs '
        'over whichever connection the house holds.',
    priceCents: 0,
    monthlyLeaseCents: 3995,
    activationCents: 6000,
    availableFrom: GameDate(year: 2001, month: 1, day: 22),
    sourceNote:
        'The Verizon Infospeed DSL tariff, revised '
        'effective January 22, 2001: 39 dollars and 95 '
        'cents a month, month to month, for the '
        '768K/128K tier, with a service activation fee '
        'of 60 dollars, charged to firm cash on the day '
        'the connection is taken (Bug Sweep M-8, '
        'Dec 19, 2026). The '
        'documented averages stand beside the tariff '
        'point: cable at 39 dollars and 40 cents and '
        'consumer DSL at 47 dollars and 18 cents in '
        'January 2001; the all-broadband average at 39 '
        'dollars in February 2004, 36 dollars in '
        'December 2005, and 34 dollars and 50 cents in '
        'April 2008. The tariff point carries entire '
        'through Era 9 (Decision 175): no successor '
        'tariff in catalog form stands in the record of '
        '2020 to 2026, and the era\u2019s road stands '
        'documented beside the point \u2014 the Federal '
        'Communications Commission\u2019s Urban Rate '
        'Survey all-technology averages at 78 dollars '
        'and 75 cents in 2020 rising to 98 dollars and '
        '49 cents in 2025, and published business '
        'starting prices of 70 dollars (Comcast '
        'Business) and 65 dollars (Spectrum Business) '
        '\u2014 published starting prices, not a tariff, '
        'and the catalog keeps its documented point.',
  ),
  // The Era 9 entry (Decision 176, Dec 18, 2026; the
  // research of record is ERA9-FIXTURE-PRICES-2026-12-
  // 18-v1, Section 7): the reading machine, in its one
  // documented priced form — the general office
  // service's, the trade's own builds standing
  // documented and unpriced beside it.
  FixtureCatalogEntry(
    id: 'reading-machine',
    name: 'Reading Machine Service',
    description:
        'The reading machine, at the desk: the '
        'machine\u2019s first pass over the morning\u2019s '
        'filings, transcripts, and statements, each '
        'summary standing with the documents it read '
        'named beside it, for the assistant to check '
        'against the documents themselves. The machine '
        'prepares a reading; the broker\u2019s hand '
        'confirms, as with every instrument in this '
        'room.',
    priceCents: 0,
    monthlyLeaseCents: 3000,
    availableFrom: GameDate(year: 2023, month: 11, day: 1),
    sourceNote:
        'The Microsoft 365 Copilot form: 30 dollars '
        'per user per month, announced July 18, 2023 '
        'and generally available November 1, 2023 '
        '(Decision 176). The figure is the general '
        'office service\u2019s; the opening standing\u2019s '
        '300-seat minimum was removed in early 2024, a '
        'launch term held at its standing. The '
        'trade\u2019s own builds stand documented and '
        'unpriced beside it: the Morgan Stanley '
        'Assistant, fully live September 2023 over '
        'some 100,000 documents; the JPMorgan LLM '
        'Suite, summer 2024; the Goldman GS AI '
        'Assistant, June 2025; and the public form of '
        'November 30, 2022, restricted at the great '
        'houses in early 2023. The consumer '
        'subscription of February 2023 prices nothing '
        'here.',
  ),
];

/// The catalog entry standing against one id, or null.
FixtureCatalogEntry? fixtureCatalogEntry(String id) {
  for (final FixtureCatalogEntry entry in kEra1FixtureCatalog) {
    if (entry.id == id) {
      return entry;
    }
  }
  return null;
}

/// The form the firm's ticker service stands in: the glass
/// dome of the founding room, or the Western Union black box
/// the conversion program of December 1929 brought — the
/// 500-character-a-minute machine that retired the tape lag
/// (lib/technology.dart). The conversion is a lease event at
/// the catalog page, not a purchase: the machine is the
/// service's, and the lease steps up at the conversion.
enum TickerForm {
  glassDome('glassDome'),
  blackBox('blackBox');

  const TickerForm(this.rawValue);

  final String rawValue;

  /// The standing form of a written house book: the black box
  /// only where the book names it, the dome everywhere else —
  /// a book written before the conversion existed reads as
  /// the dome it stood under.
  static TickerForm fromJson(Object? json) {
    return json == 'blackBox' ? TickerForm.blackBox : TickerForm.glassDome;
  }

  String toJson() => rawValue;
}

/// The ticker service's monthly lease under the glass dome,
/// in cents: 25 dollars a month, the documented bracket's
/// standing figure (contract rates of 25 dollars a month in
/// 1898 and 20 dollars in New York City in 1899; 26 dollars
/// in Buffalo in 1915; the 1926 New York rate card itself
/// was not found, and the figure is carried as
/// bracket-documented, never dressed as that rate card).
const int kTickerLeaseGlassDomeCents = 2500;

/// The ticker service's monthly lease under the black box,
/// in cents: the dome's lease stepped up 5 dollars at the
/// conversion — the step documented twice, independently:
/// the California Railroad Commission's authorized increase
/// for the self-winding conversion of 1929, and the federal
/// tariff's spread between normal and high speed a
/// generation later.
const int kTickerLeaseBlackBoxCents = 3000;

/// The first morning the black-box conversion can be taken:
/// Western Union's nationwide installation program was
/// announced in December 1929, and the conversion reaches a
/// firm of this size with the new year (the technology
/// study's State 4, from 1930).
const GameDate kBlackBoxConversionFrom = GameDate(year: 1930, month: 1, day: 1);

/// The ticker lease in force for one household, in cents a
/// month: the rate of the form the service stands in.
int tickerMonthlyLeaseCents(HouseState house) {
  return house.tickerForm == TickerForm.blackBox
      ? kTickerLeaseBlackBoxCents
      : kTickerLeaseGlassDomeCents;
}

/// One fixture of the register: a real fixture of the era
/// whose price the research does not carry, standing visible
/// in the catalog's register with its standing stated, and
/// NOT buyable — the catalog's discipline is that a figure
/// the record does not carry does not stand as a price
/// (Decision 95; TECHNOLOGY-FIXTURE-PRICES-2026-12-11-v1).
/// An entry leaves the register for the priced catalog on
/// the day documented research prices it, and not before.
class FixtureRegisterEntry {
  const FixtureRegisterEntry({
    required this.id,
    required this.name,
    required this.standingNote,
  });

  /// The fixture's stable id: the id its ownership will
  /// stand under in the house state on the day it is priced
  /// and taken — the board enlargement's measure already
  /// reads this id (boardMeasure), so the wiring stands
  /// ready ahead of the price.
  final String id;

  /// The fixture's full name, as the era's own trade named it.
  final String name;

  /// The fixture's standing, stated plainly: what is
  /// documented, what is not, and what its arrival waits on.
  final String standingNote;
}

/// The register of Era 1 fixtures documented in existence
/// and not in price. The Class 6 and Class 20/30 Burroughs
/// machines stand outside both lists, carried only as price
/// ranges in the balance research; the register here holds
/// the two fixtures the technology pass's rulings name.
const List<FixtureRegisterEntry> kFixtureRegister = <FixtureRegisterEntry>[
  FixtureRegisterEntry(
    id: 'teleregister-board',
    name: 'Teleregister Automatic Quotation Board',
    standingNote:
        'The automatic board of 1929: the house\'s '
        'chosen names with the previous close, the open, the '
        'day\'s high and low, and the last price, kept current '
        'by wire. The board\'s existence and its monthly-lease '
        'form are documented; no rental figure for it was '
        'found in any source searched — the Era 3 research '
        'pass of Dec 14, 2026 searched the 1950 to 1962 '
        'sources specifically, the board\'s third pass, and '
        'found its form, its scale, and its charge structure '
        'documented again and no rental figure for any year. '
        'It stands out of the '
        'priced catalog, and out of the room, until a '
        'documented rental surfaces (the Teleregister wait, '
        'ruled Dec 11, 2026). The Era 6 research pass of '
        'Dec 16, 2026 searched the 1988 to 1999 sources, '
        'the board\u2019s sixth pass, and closed empty: no '
        'source of the era states a board rental, a charge, '
        'or the board as a living service at all — the '
        'maker\u2019s line ended with its purchase in 1981 '
        '— and Decision 141 builds nothing for it. '
        'The Era 7 research pass of Dec 17, 2026 '
        'searched the 2000 to 2008 sources, the '
        'board\u2019s seventh pass, and closed empty '
        'again: the successor company\u2019s own history '
        'names the system a living quotation service '
        'into the 2000s under the Telequote name, and '
        'no rental figure for any year stands in the '
        'record — and Decision 151 builds nothing '
        'for it. The Era 8 research pass of Dec 17, '
        '2026 searched the 2009 to 2019 sources, the '
        'board\u2019s eighth pass, and closed empty a '
        'last time for this line: no source of the '
        'era states a board rental, a board charge, '
        'or the board as a living service — the '
        'maker\u2019s line ended in 1981, twenty-eight '
        'years before the era opened — and '
        'Decision 162 builds nothing for it. The ninth '
        'pass (Era 9 fixture research, Dec 18, 2026) '
        'searched the 2020 to 2026 sources and closed '
        'empty, and the register item closes with the '
        'century: the board and the larger board\u2019s '
        'enlargement end the century in this register, '
        'unpriced.',
  ),
  FixtureRegisterEntry(
    id: 'board-enlargement',
    name: 'A Larger Quotations Board',
    standingNote:
        'The board\'s measure is a technology '
        'upgrade (ruled Dec 12, 2026): a larger board, '
        'chalking more of the firm\'s names at once — '
        'fourteen in place of twelve, the two-bank form of '
        'the option drawings. No era price for the larger '
        'board has been researched yet, so the upgrade '
        'stands in the register, its purchase wired to the '
        'day the research prices it.',
  ),
  FixtureRegisterEntry(
    id: 'dow-jones-broad-tape',
    name: 'Dow Jones Broad Tape',
    standingNote:
        'The news ticker of the Dow Jones '
        'service: the broad tape that brought the news of '
        'the market into the office as it happened, standing '
        'in brokers\' rooms through the era. Its existence '
        'and its lease form are documented; no rental figure '
        'for it was found in the Era 2 fixture research '
        '(Dec 13, 2026), so it stands in the register, '
        'unpriced and unoffered, until documented research '
        'prices it.',
  ),
  // The Era 3 register (ERA3 fixture research, Dec 14,
  // 2026; Decision 118): the century's first desk screen
  // waits here with the board — lease-only in form, its
  // installations and office counts documented, and no
  // dollar rate found in any source searched. The screen
  // enters the priced catalog only on the day a dated lease
  // figure surfaces, and Era 3's room is built without it.
  FixtureRegisterEntry(
    id: 'quotron-desk-unit',
    name: 'Quotron Desk Quotation System',
    standingNote:
        'Scantlin Electronics\u2019 desk quotation '
        'system: the century\u2019s first desk screen, its '
        'first units installed in 1960 and brokers leasing '
        'units in some eight hundred offices by the end of '
        '1961. Its lease-only form, its office and unit '
        'counts, and its charge structure are documented; '
        'no lease rate was found in the trade press, the '
        'Commission\u2019s record of the 1960 offering, the '
        'court records, or the contemporary reporting of '
        'the installations. It stands in the register under '
        'Decision 118 (Dec 14, 2026), and the era builds '
        'without it: a figure the record does not carry '
        'does not stand as a price.',
  ),
  FixtureRegisterEntry(
    id: 'trans-video',
    name: 'Trans-Lux Trans-Video Closed-Circuit System',
    standingNote:
        'The closed-circuit video system of '
        '1959: a small desk monitor carrying the tickers, '
        'the era\u2019s documented office video. Its form is '
        'documented and no price was found, so it stands in '
        'the register beside the screen it preceded.',
  ),
  // The Era 6 register (ERA6 fixture research, Dec 16,
  // 2026): the back office's computerized form is a
  // processing service in this era, bought per trade and
  // per account from a service bureau — its charges stand
  // in separate price schedules the record does not carry,
  // and the gap is named as that schedule.
  FixtureRegisterEntry(
    id: 'back-office-processing',
    name: 'Back Office Processing Service',
    standingNote:
        'The era\u2019s back office stands in a '
        'service bureau\u2019s machines: the largest of '
        'them processed more than fifteen percent of the '
        'nation\u2019s retail equity transactions in '
        'fiscal 1998, over six hundred twenty thousand '
        'trades a day on average and over a million on '
        'October 28, 1997. The service is bought per trade '
        'and per account, and its charges stand in '
        'separate price schedules dated January 20, 1998 '
        'that do not stand in the record read for this '
        'catalog, so the service stands in the register, '
        'unpriced, its gap named as that schedule. From '
        'March 30, 2007 the service stands in its '
        'Broadridge form \u2014 the former Brokerage '
        'Services division of ADP, an independent '
        'company from that morning \u2014 and the Era 8 '
        'research of Dec 17, 2026 read it entire in '
        'that form and priced nothing: its charges '
        'stand in pricing agreements that do not stand '
        'in the record, and the gap stands named a '
        'third era (Decision 161). The Era 9 research of '
        'Dec 18, 2026 read the service entire in its '
        'Broadridge form a last time: over ten trillion '
        'dollars a day in United States and Canadian '
        'equity and fixed income trades on its fiscal '
        '2023 and 2024 Form 10-K record, the T+1 '
        'settlement of May 28, 2024 standing in its '
        'record as its own work \u2014 and its charges '
        'stand in agreements the record does not carry, '
        'so the register entry stays unpriced, the gap '
        'named a fourth era, and the last.',
  ),
];

/// The register entry standing against one id, or null.
FixtureRegisterEntry? fixtureRegisterEntry(String id) {
  for (final FixtureRegisterEntry entry in kFixtureRegister) {
    if (entry.id == id) {
      return entry;
    }
  }
  return null;
}

/// The standing measure of the quotations board (the board
/// law, ruled Dec 12, 2026): the number of the firm's names
/// the board chalks at once — holdings first, then watched
/// names, to this measure (lib/technology.dart).
const int kBoardMeasureStanding = 12;

/// The enlarged board's measure, when the enlargement is
/// priced, researched, and taken: fourteen names, the
/// two-bank form of the option drawings.
const int kBoardMeasureEnlarged = 14;

/// The board's measure for one household: the enlarged
/// measure where the office holds the enlargement, the
/// standing measure everywhere else. The enlargement stands
/// in the register unpriced today, so no household can hold
/// it yet; the reading stands wired so the day its price
/// lands, the board widens with its purchase and no other
/// change.
int boardMeasure(HouseState house) {
  return house.ownsFixture('board-enlargement')
      ? kBoardMeasureEnlarged
      : kBoardMeasureStanding;
}

/// One broker on the firm's staff: the pay record Decision 93
/// keeps for him — the commissions his book has produced in
/// the standing pay period, and what stands owing to him from
/// settlements the firm's cash could not cover in full.
class StaffBroker {
  StaffBroker({
    required this.brokerID,
    required this.name,
    required this.isHeadBroker,
    this.periodCommissionCents = 0,
    this.salaryOwedCents = 0,
    this.shareOwedCents = 0,
  });

  /// The broker's stable id: kHeadBrokerID for the head
  /// broker; a hired broker's own id when staffing lands.
  final String brokerID;

  /// The broker's name, as the office prints it.
  final String name;

  /// Whether this entry is the firm's head broker — the
  /// founding entry of every roster, and the book every
  /// account stands in until hires divide it.
  final bool isHeadBroker;

  /// The gross commissions this broker's book has produced
  /// since the last settlement, in cents: the tally the
  /// settlement pays the share on, written at the working of
  /// each client order (lib/house.dart), and read to zero at
  /// each settlement — settled into pay or into owing, never
  /// left standing twice.
  int periodCommissionCents;

  /// Salary that fell due at a settlement the firm's cash
  /// could not cover, in cents: carried as owing, and paid
  /// first at the next settlement, ahead of that period's
  /// own share. Never hidden and never forgiven in silence —
  /// the settlement's memorandum and the office line state
  /// it while it stands.
  int salaryOwedCents;

  /// Commission share that fell due at a settlement the
  /// firm's cash could not cover, in cents: carried as
  /// owing beside the salary, and paid after salary — wages
  /// before the split, the era's own order.
  int shareOwedCents;

  /// All that stands owing to this broker, in cents.
  int get totalOwedCents => salaryOwedCents + shareOwedCents;

  factory StaffBroker.fromJson(Object? json) {
    final Map<String, Object?> map = asObject(json, 'StaffBroker');
    return StaffBroker(
      brokerID: asString(map['brokerID'], 'brokerID'),
      name: asString(map['name'], 'name'),
      isHeadBroker: map['isHeadBroker'] == true,
      periodCommissionCents: asInt(
        map['periodCommissionCents'],
        'periodCommissionCents',
      ),
      salaryOwedCents: asInt(map['salaryOwedCents'], 'salaryOwedCents'),
      shareOwedCents: asInt(map['shareOwedCents'], 'shareOwedCents'),
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'brokerID': brokerID,
    'isHeadBroker': isHeadBroker,
    'name': name,
    'periodCommissionCents': periodCommissionCents,
    'salaryOwedCents': salaryOwedCents,
    'shareOwedCents': shareOwedCents,
  };

  @override
  bool operator ==(Object other) =>
      other is StaffBroker &&
      other.brokerID == brokerID &&
      other.name == name &&
      other.isHeadBroker == isHeadBroker &&
      other.periodCommissionCents == periodCommissionCents &&
      other.salaryOwedCents == salaryOwedCents &&
      other.shareOwedCents == shareOwedCents;

  @override
  int get hashCode => Object.hash(
    brokerID,
    name,
    isHeadBroker,
    periodCommissionCents,
    salaryOwedCents,
    shareOwedCents,
  );
}

/// One fixture the office holds: the catalog item, the
/// morning it was taken, and the price that was paid — the
/// firm's standing, owned outright where the era sold the
/// thing (Decision 95), and held on its monthly lease where
/// the era leased it.
class OwnedFixture {
  const OwnedFixture({
    required this.fixtureID,
    required this.boughtOn,
    required this.pricePaidCents,
    this.monthlyLeaseCents = 0,
  });

  /// The catalog id of the fixture (kEra1FixtureCatalog).
  final String fixtureID;

  /// The morning the firm took it: bought it, or took its
  /// lease.
  final GameDate boughtOn;

  /// The price the firm paid, in cents: the catalog's price
  /// on the morning of the taking. A lease fixture pays
  /// nothing on its morning; its price stands in
  /// [monthlyLeaseCents].
  final int pricePaidCents;

  /// The fixture's monthly lease, in cents, where the firm
  /// holds it on a lease: the catalog's rate on the morning
  /// of the taking, settled monthly with the house
  /// settlements (lib/house.dart). Zero on a purchase. A
  /// fixture written before leases existed reads zero here —
  /// every fixture then standing was a purchase, and the
  /// reading is the truth of it.
  final int monthlyLeaseCents;

  /// Whether the firm holds this fixture on a lease.
  bool get isLease => monthlyLeaseCents > 0;

  factory OwnedFixture.fromJson(Object? json) {
    final Map<String, Object?> map = asObject(json, 'OwnedFixture');
    return OwnedFixture(
      fixtureID: asString(map['fixtureID'], 'fixtureID'),
      boughtOn: GameDate.fromJson(map['boughtOn']),
      pricePaidCents: asInt(map['pricePaidCents'], 'pricePaidCents'),
      monthlyLeaseCents:
          asIntOrNull(map['monthlyLeaseCents'], 'monthlyLeaseCents') ?? 0,
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'boughtOn': boughtOn.toJson(),
    'fixtureID': fixtureID,
    if (monthlyLeaseCents > 0) 'monthlyLeaseCents': monthlyLeaseCents,
    'pricePaidCents': pricePaidCents,
  };

  @override
  bool operator ==(Object other) =>
      other is OwnedFixture &&
      other.fixtureID == fixtureID &&
      other.boughtOn == boughtOn &&
      other.pricePaidCents == pricePaidCents &&
      other.monthlyLeaseCents == monthlyLeaseCents;

  @override
  int get hashCode =>
      Object.hash(fixtureID, boughtOn, pricePaidCents, monthlyLeaseCents);
}

/// One broker's line in one payroll settlement: what the
/// settlement paid him, and what it left owing — the
/// itemization the office and the memorandum state.
class PayrollLine {
  const PayrollLine({
    required this.brokerID,
    required this.name,
    required this.salaryPaidCents,
    required this.sharePaidCents,
    required this.salaryOwedCents,
    required this.shareOwedCents,
  });

  final String brokerID;
  final String name;

  /// The salary this settlement paid, in cents.
  final int salaryPaidCents;

  /// The commission share this settlement paid, in cents.
  final int sharePaidCents;

  /// The salary standing owing after this settlement.
  final int salaryOwedCents;

  /// The commission share standing owing after it.
  final int shareOwedCents;

  int get paidCents => salaryPaidCents + sharePaidCents;
  int get owedCents => salaryOwedCents + shareOwedCents;

  factory PayrollLine.fromJson(Object? json) {
    final Map<String, Object?> map = asObject(json, 'PayrollLine');
    return PayrollLine(
      brokerID: asString(map['brokerID'], 'brokerID'),
      name: asString(map['name'], 'name'),
      salaryPaidCents: asInt(map['salaryPaidCents'], 'salaryPaidCents'),
      sharePaidCents: asInt(map['sharePaidCents'], 'sharePaidCents'),
      salaryOwedCents: asInt(map['salaryOwedCents'], 'salaryOwedCents'),
      shareOwedCents: asInt(map['shareOwedCents'], 'shareOwedCents'),
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'brokerID': brokerID,
    'name': name,
    'salaryOwedCents': salaryOwedCents,
    'salaryPaidCents': salaryPaidCents,
    'shareOwedCents': shareOwedCents,
    'sharePaidCents': sharePaidCents,
  };

  @override
  bool operator ==(Object other) =>
      other is PayrollLine &&
      other.brokerID == brokerID &&
      other.name == name &&
      other.salaryPaidCents == salaryPaidCents &&
      other.sharePaidCents == sharePaidCents &&
      other.salaryOwedCents == salaryOwedCents &&
      other.shareOwedCents == shareOwedCents;

  @override
  int get hashCode => Object.hash(
    brokerID,
    name,
    salaryPaidCents,
    sharePaidCents,
    salaryOwedCents,
    shareOwedCents,
  );
}

/// One settlement of the payroll: the morning it settled, the
/// paydays it covered, and every broker's line — the record
/// the office line reads and the save keeps.
class PayrollRecord {
  const PayrollRecord({
    required this.date,
    required this.weeks,
    required this.lines,
  });

  /// The morning of the step that settled the payroll: the
  /// turn's own morning, the morning the money moved.
  final GameDate date;

  /// The weekly paydays the settlement covered.
  final int weeks;

  /// Every broker's line, in roster order.
  final List<PayrollLine> lines;

  int get totalPaidCents {
    int total = 0;
    for (final PayrollLine line in lines) {
      total += line.paidCents;
    }
    return total;
  }

  int get totalOwedCents {
    int total = 0;
    for (final PayrollLine line in lines) {
      total += line.owedCents;
    }
    return total;
  }

  int get totalSalaryOwedCents {
    int total = 0;
    for (final PayrollLine line in lines) {
      total += line.salaryOwedCents;
    }
    return total;
  }

  int get totalShareOwedCents {
    int total = 0;
    for (final PayrollLine line in lines) {
      total += line.shareOwedCents;
    }
    return total;
  }

  factory PayrollRecord.fromJson(Object? json) {
    final Map<String, Object?> map = asObject(json, 'PayrollRecord');
    return PayrollRecord(
      date: GameDate.fromJson(map['date']),
      weeks: asInt(map['weeks'], 'weeks'),
      lines: <PayrollLine>[
        for (final Object? entry in asArray(map['lines'], 'lines'))
          PayrollLine.fromJson(entry),
      ],
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'date': date.toJson(),
    'lines': <Object?>[for (final PayrollLine line in lines) line.toJson()],
    'weeks': weeks,
  };

  @override
  bool operator ==(Object other) =>
      other is PayrollRecord &&
      other.date == date &&
      other.weeks == weeks &&
      _payrollLinesEqual(other.lines, lines);

  @override
  int get hashCode => Object.hash(date, weeks, Object.hashAll(lines));
}

bool _payrollLinesEqual(List<PayrollLine> a, List<PayrollLine> b) {
  if (a.length != b.length) {
    return false;
  }
  for (int i = 0; i < a.length; i++) {
    if (a[i] != b[i]) {
      return false;
    }
  }
  return true;
}

/// One firm's whole household: the brokers on staff and their
/// pay standing, the fixtures the office holds, the morning
/// through which the payroll stands settled, and the last
/// settlement's record.
class HouseState {
  HouseState({
    required this.openedOn,
    required this.lastSettledOn,
    required List<StaffBroker> brokers,
    List<OwnedFixture>? fixtures,
    this.lastPayroll,
    this.lastCapacityMonthKey,
    this.tickerForm = TickerForm.glassDome,
    this.lastLeaseSettledOn,
    this.leaseOwedCents = 0,
    List<String>? watchedCompanyIDs,
    List<OptionsPosition>? optionsPositions,
    List<IndexOptionsPosition>? indexOptionsPositions,
    List<EtfPosition>? etfPositions,
    this.commissionRatePercent = 100,
  }) : brokers = List<StaffBroker>.of(brokers),
       fixtures = fixtures ?? <OwnedFixture>[],
       watchedCompanyIDs = watchedCompanyIDs ?? <String>[],
       optionsPositions = optionsPositions ?? <OptionsPosition>[],
       indexOptionsPositions =
           indexOptionsPositions ?? <IndexOptionsPosition>[],
       etfPositions = etfPositions ?? <EtfPosition>[];

  /// The morning the household opened: the founding morning,
  /// or the standing morning of a firm whose save predates
  /// the household — seated late, it invents no paydays
  /// behind itself.
  final GameDate openedOn;

  /// The morning through which the weekly paydays stand
  /// settled: the anchor the next settlement counts its
  /// whole weeks from, so a monthly step settles the paydays
  /// it crossed and no payday is ever settled twice or
  /// skipped.
  GameDate lastSettledOn;

  /// The brokers on staff, in roster order: the head broker
  /// first, and hired brokers after him when staffing lands.
  final List<StaffBroker> brokers;

  /// The fixtures the office holds, in the order they were
  /// bought.
  final List<OwnedFixture> fixtures;

  /// The last settlement's itemized record, where one has
  /// settled.
  PayrollRecord? lastPayroll;

  /// The month through which the staffing capacity judgment
  /// stands made (Decision 34; lib/staffing.dart), in the
  /// tray's own month-key form: the judgment is monthly, and
  /// the key is what keeps it monthly — seated silently at
  /// its first sight, so a household seated late judges no
  /// month behind itself, and read defensively, so a
  /// household written before the judgment existed reads
  /// null here and seats at its standing month.
  String? lastCapacityMonthKey;

  /// The form the firm's ticker service stands in (the
  /// technology pass): the glass dome every firm opens with,
  /// and the black box after the conversion is taken at the
  /// catalog page. The form sets the service's monthly lease
  /// (tickerMonthlyLeaseCents), the machine the room draws,
  /// and whether the tape can run late on the firm.
  TickerForm tickerForm;

  /// The morning through which the fixture leases stand
  /// settled: the anchor the lease settlement counts its
  /// whole months from (lib/house.dart), seated silently at
  /// its first sight at the household's opening morning —
  /// a household seated late charges no lease behind itself —
  /// and null until that first sight, so a household written
  /// before the leases existed seats at its opening morning
  /// when the settlement first reads it.
  GameDate? lastLeaseSettledOn;

  /// Lease rent a settlement's cash could not cover, in
  /// cents: carried as owing, stated in the settlement's
  /// memorandum and on the office line while it stands, and
  /// paid first at the next lease settlement. Never hidden
  /// and never forgiven in silence — the payroll owing's own
  /// discipline, kept apart from it: the bankruptcy judgment
  /// reads the payroll owing, and this owing is the rent's
  /// own book.
  int leaseOwedCents;

  /// The names the firm watches, in the order they were
  /// marked: the quotations board's second company, after
  /// the holdings (the board law, lib/technology.dart). A
  /// name is marked and unmarked at its company page; the
  /// board reads the list as it stands, and a name the pack
  /// no longer carries simply does not chalk.
  final List<String> watchedCompanyIDs;

  /// The firm's standing listed-options positions (Decision
  /// 128, Era 4): the contracts the Options Desk holds and
  /// has written, in the order they opened — a third kind of
  /// holding beside the shares and the venture records,
  /// standing in the household's own file because the desk's
  /// money is the firm's money and its book is the firm's
  /// book (lib/options.dart carries the record and every
  /// working). Empty before the desk opens on April 26,
  /// 1973, and on every household written before the desk
  /// was built — read defensively, in the watched names'
  /// own manner, so an older household opens with an empty
  /// book and no position invented behind it.
  final List<OptionsPosition> optionsPositions;

  /// The index desk's book (Decision 144, Dec 16, 2026):
  /// the firm's standing contracts on the market itself,
  /// cash-settled entire, their escrow standing inside the
  /// positions themselves. The book stands in the
  /// household's own file beside the equity desk's, in the
  /// equity book's own manner — empty before the desk opens
  /// on March 11, 1983, and on every household written
  /// before the desk was built, read defensively so an
  /// older household opens with an empty book.
  final List<IndexOptionsPosition> indexOptionsPositions;

  /// The exchange-traded fund book (Decision 145, Dec 16,
  /// 2026): the firm's own holdings of the record funds,
  /// whole shares at their computed standings, standing in
  /// the household's own file in the options book's manner.
  /// Empty before the first fund stands on January 29,
  /// 1993, and on every household written before the funds
  /// were built, read defensively.
  final List<EtfPosition> etfPositions;

  /// The firm's commission rate standing, as a percent of
  /// the old fixed schedule (Decision 133): 100 stands for
  /// the schedule itself. Before May 1, 1975 the schedule
  /// is the rate and this standing is not read; from that
  /// morning the house's commissions are negotiated, and
  /// this standing — set by the player on the Trading
  /// Floor against the old schedule as its measure, inside
  /// the documented range — is what every commission the
  /// house charges reads (lib/commission.dart). A
  /// household written before the rate card was built
  /// reads 100: the schedule's own rate, no discount
  /// invented behind it.
  int commissionRatePercent;

  /// The roster entry standing against one broker id.
  StaffBroker? brokerFor(String brokerID) {
    for (final StaffBroker broker in brokers) {
      if (broker.brokerID == brokerID) {
        return broker;
      }
    }
    return null;
  }

  /// The head broker's entry: every roster carries one, the
  /// founding entry the seeding writes.
  StaffBroker get headBroker {
    for (final StaffBroker broker in brokers) {
      if (broker.isHeadBroker) {
        return broker;
      }
    }
    return brokers.first;
  }

  /// Whether the office already holds one fixture.
  bool ownsFixture(String fixtureID) {
    for (final OwnedFixture fixture in fixtures) {
      if (fixture.fixtureID == fixtureID) {
        return true;
      }
    }
    return false;
  }

  /// The owned record of one fixture, where it stands.
  OwnedFixture? fixtureFor(String fixtureID) {
    for (final OwnedFixture fixture in fixtures) {
      if (fixture.fixtureID == fixtureID) {
        return fixture;
      }
    }
    return null;
  }

  /// All that stands owing to the brokers, in cents: the
  /// figure the office line states while any of it stands.
  int get totalOwedCents {
    int total = 0;
    for (final StaffBroker broker in brokers) {
      total += broker.totalOwedCents;
    }
    return total;
  }

  /// The salary part of all that stands owing, in cents:
  /// the bankruptcy judgment (lib/bankruptcy_state.dart)
  /// states the owing in its two parts, as the settlement's
  /// own memorandum does.
  int get totalSalaryOwedCents {
    int total = 0;
    for (final StaffBroker broker in brokers) {
      total += broker.salaryOwedCents;
    }
    return total;
  }

  /// The commission-share part of all that stands owing, in
  /// cents.
  int get totalShareOwedCents {
    int total = 0;
    for (final StaffBroker broker in brokers) {
      total += broker.shareOwedCents;
    }
    return total;
  }

  factory HouseState.fromJson(Object? json) {
    final Map<String, Object?> map = asObject(json, 'HouseState');
    return HouseState(
      openedOn: GameDate.fromJson(map['openedOn']),
      lastSettledOn: GameDate.fromJson(map['lastSettledOn']),
      brokers: <StaffBroker>[
        for (final Object? entry in asArray(map['brokers'], 'brokers'))
          StaffBroker.fromJson(entry),
      ],
      fixtures: <OwnedFixture>[
        for (final Object? entry in asArray(map['fixtures'], 'fixtures'))
          OwnedFixture.fromJson(entry),
      ],
      lastPayroll: map['lastPayroll'] == null
          ? null
          : PayrollRecord.fromJson(map['lastPayroll']),
      lastCapacityMonthKey: map['lastCapacityMonthKey'] is String
          ? map['lastCapacityMonthKey'] as String
          : null,
      tickerForm: TickerForm.fromJson(map['tickerForm']),
      lastLeaseSettledOn: map['lastLeaseSettledOn'] == null
          ? null
          : GameDate.fromJson(map['lastLeaseSettledOn']),
      leaseOwedCents: asIntOrNull(map['leaseOwedCents'], 'leaseOwedCents') ?? 0,
      watchedCompanyIDs: <String>[
        for (final Object? entry in asArray(
          map['watchedCompanyIDs'] ?? const <Object?>[],
          'watchedCompanyIDs',
        ))
          asString(entry, 'watchedCompanyIDs'),
      ],
      optionsPositions: <OptionsPosition>[
        for (final Object? entry in asArray(
          map['optionsPositions'] ?? const <Object?>[],
          'optionsPositions',
        ))
          OptionsPosition.fromJson(entry),
      ],
      indexOptionsPositions: <IndexOptionsPosition>[
        for (final Object? entry in asArray(
          map['indexOptionsPositions'] ?? const <Object?>[],
          'indexOptionsPositions',
        ))
          IndexOptionsPosition.fromJson(entry),
      ],
      etfPositions: <EtfPosition>[
        for (final Object? entry in asArray(
          map['etfPositions'] ?? const <Object?>[],
          'etfPositions',
        ))
          EtfPosition.fromJson(entry),
      ],
      commissionRatePercent:
          asIntOrNull(map['commissionRatePercent'], 'commissionRatePercent') ??
          100,
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'brokers': <Object?>[
      for (final StaffBroker broker in brokers) broker.toJson(),
    ],
    'fixtures': <Object?>[
      for (final OwnedFixture fixture in fixtures) fixture.toJson(),
    ],
    if (lastCapacityMonthKey != null)
      'lastCapacityMonthKey': lastCapacityMonthKey,
    if (lastLeaseSettledOn != null)
      'lastLeaseSettledOn': lastLeaseSettledOn!.toJson(),
    if (lastPayroll != null) 'lastPayroll': lastPayroll!.toJson(),
    'lastSettledOn': lastSettledOn.toJson(),
    if (leaseOwedCents > 0) 'leaseOwedCents': leaseOwedCents,
    'openedOn': openedOn.toJson(),
    if (optionsPositions.isNotEmpty)
      'optionsPositions': <Object?>[
        for (final OptionsPosition position in optionsPositions)
          position.toJson(),
      ],
    if (indexOptionsPositions.isNotEmpty)
      'indexOptionsPositions': <Object?>[
        for (final IndexOptionsPosition position in indexOptionsPositions)
          position.toJson(),
      ],
    if (etfPositions.isNotEmpty)
      'etfPositions': <Object?>[
        for (final EtfPosition position in etfPositions) position.toJson(),
      ],
    if (commissionRatePercent != 100)
      'commissionRatePercent': commissionRatePercent,
    'tickerForm': tickerForm.toJson(),
    if (watchedCompanyIDs.isNotEmpty)
      'watchedCompanyIDs': <Object?>[
        for (final String id in watchedCompanyIDs) id,
      ],
  };

  /// The canonical byte form of this household: the encoding
  /// the store writes, identical for identical households.
  String encodeCanonical() => canonicalJsonEncode(toJson());

  @override
  bool operator ==(Object other) =>
      other is HouseState &&
      other.openedOn == openedOn &&
      other.lastSettledOn == lastSettledOn &&
      other.lastPayroll == lastPayroll &&
      other.lastCapacityMonthKey == lastCapacityMonthKey &&
      other.tickerForm == tickerForm &&
      other.lastLeaseSettledOn == lastLeaseSettledOn &&
      other.leaseOwedCents == leaseOwedCents &&
      _staffBrokersEqual(other.brokers, brokers) &&
      _ownedFixturesEqual(other.fixtures, fixtures) &&
      _stringListsEqual(other.watchedCompanyIDs, watchedCompanyIDs) &&
      optionsPositionsEqual(other.optionsPositions, optionsPositions) &&
      _indexOptionsPositionsEqual(
        other.indexOptionsPositions,
        indexOptionsPositions,
      ) &&
      _etfPositionsEqual(other.etfPositions, etfPositions) &&
      other.commissionRatePercent == commissionRatePercent;

  @override
  int get hashCode => Object.hash(
    openedOn,
    lastSettledOn,
    lastPayroll,
    lastCapacityMonthKey,
    tickerForm,
    lastLeaseSettledOn,
    leaseOwedCents,
    Object.hashAll(brokers),
    Object.hashAll(fixtures),
    Object.hashAll(watchedCompanyIDs),
    Object.hashAll(optionsPositions),
    Object.hashAll(indexOptionsPositions),
    Object.hashAll(etfPositions),
    commissionRatePercent,
  );
}

bool _indexOptionsPositionsEqual(
  List<IndexOptionsPosition> a,
  List<IndexOptionsPosition> b,
) {
  if (a.length != b.length) {
    return false;
  }
  for (int i = 0; i < a.length; i++) {
    if (a[i] != b[i]) {
      return false;
    }
  }
  return true;
}

bool _etfPositionsEqual(List<EtfPosition> a, List<EtfPosition> b) {
  if (a.length != b.length) {
    return false;
  }
  for (int i = 0; i < a.length; i++) {
    if (a[i] != b[i]) {
      return false;
    }
  }
  return true;
}

bool _stringListsEqual(List<String> a, List<String> b) {
  if (a.length != b.length) {
    return false;
  }
  for (int i = 0; i < a.length; i++) {
    if (a[i] != b[i]) {
      return false;
    }
  }
  return true;
}

bool _staffBrokersEqual(List<StaffBroker> a, List<StaffBroker> b) {
  if (a.length != b.length) {
    return false;
  }
  for (int i = 0; i < a.length; i++) {
    if (a[i] != b[i]) {
      return false;
    }
  }
  return true;
}

bool _ownedFixturesEqual(List<OwnedFixture> a, List<OwnedFixture> b) {
  if (a.length != b.length) {
    return false;
  }
  for (int i = 0; i < a.length; i++) {
    if (a[i] != b[i]) {
      return false;
    }
  }
  return true;
}

/// Seats one firm's household at its opening: the roster
/// holds the head broker alone — his name the founding
/// character's own — with no tally, no owing, and no
/// fixtures, and the payroll anchor stands on the opening
/// morning, so the first payday falls a week into the firm's
/// life and not a day before.
HouseState seedHouseState({
  required GameDate openedOn,
  required String headBrokerName,
}) {
  return HouseState(
    openedOn: openedOn,
    lastSettledOn: openedOn,
    brokers: <StaffBroker>[
      StaffBroker(
        brokerID: kHeadBrokerID,
        name: headBrokerName,
        isHeadBroker: true,
      ),
    ],
  );
}
