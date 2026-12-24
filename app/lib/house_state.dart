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
/// item whose price the record carries only as a range
/// stands at a point set inside the range, labeled in the
/// design record; and since the tech tree (Decisions 226
/// and 227, Dec 20, 2026) every node on the tree takes a
/// cost — the register's nodes stand in this catalog at
/// figures set at the level of their own era and family,
/// their entries marked as register nodes, the record
/// carrying no price for them and their source notes
/// saying so in plain words.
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
    this.alsoRequiresFixtureID,
    this.perSeat = false,
    this.netWorthGateCents = 0,
    this.registerNode = false,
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

  /// A second fixture that must also stand in the office
  /// before this one is offered, where a node's record
  /// seats it behind two standings at once. Null on every
  /// entry but the one the tree seats so.
  final String? alsoRequiresFixtureID;

  /// Whether this entry is taken in per-seat steps: the
  /// service is priced per user per month in the record,
  /// and the firm takes one seat at a time — the head desk
  /// first, then a seat for each broker's desk standing in
  /// the room — the count capped by the desks the room
  /// holds (Decisions 190 and 222; the register prices of
  /// Decision 227 carry the form to the turrets and the
  /// BlackBerry). The monthly lease stands per seat, and
  /// the settlement charges it once for each seat held
  /// (lib/house.dart). False on every single taking.
  final bool perSeat;

  /// The net worth the firm must stand past before this
  /// node opens, in cents, where the tree's size measure
  /// stands over the node (Decisions 188 and 225): the
  /// measure's first ruled case is co-location, and its
  /// figure stands at the one choice point
  /// (kTechTreeNetWorthGateCents). Zero on every ungated
  /// entry.
  final int netWorthGateCents;

  /// Whether this entry is one of the register's nodes:
  /// documented in existence by the record and carried in
  /// the research at no price, standing in the catalog
  /// since Decision 227 at a figure set at the level of
  /// its own era and family, its standing stated in its
  /// source note in plain words. Where a documented price
  /// later surfaces for one of these nodes, the documented
  /// figure displaces the set figure where the node
  /// stands, on the standing register discipline.
  final bool registerNode;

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

/// One dated point of the Bloomberg terminal's documented
/// monthly road (Decision 195): the charge standing from
/// one morning until the next point's morning.
class BloombergRatePoint {
  const BloombergRatePoint({
    required this.from,
    required this.monthlyLeaseCents,
  });

  /// The first morning this point governs.
  final GameDate from;

  /// The terminal's monthly charge under this point, in
  /// cents.
  final int monthlyLeaseCents;
}

/// The Bloomberg terminal's documented road entire
/// (Decision 195, reopening Decision 141 to this extent):
/// 1,600 dollars a month at its 1999 standing, on the
/// vendor's own published figure for a single terminal;
/// 1,700 dollars from 2004, on the vendor's own Schedule
/// of Services; 2,250 dollars from 2019, on the schedule
/// of services of Bloomberg Finance L.P. in the City of
/// Miami agreement of May 17, 2019; and in Era 9, 2,500
/// dollars from January 1, 2023 and 2,665 dollars from
/// January 1, 2025, on the vendor's renewal rates as
/// reported — held at reported standing, one step below
/// the schedule points, as the first workstation entry's
/// source note carried them while the branch stood
/// stated and not purchasable. A further announced step
/// from January 1, 2027 stands outside the game's span
/// entire. The keying mornings for the 2004 and 2019
/// points stand at those years' first mornings: the
/// record carries the years, and the build keys the
/// years' openings, named here as the build's keying.
/// The rate a month is charged at reads here, at this
/// one choice point, and the lease settlement in
/// lib/house.dart splits any period a keying morning
/// cuts, on the dial-up repricing's own pattern.
const List<BloombergRatePoint> kBloombergRateSeries = <BloombergRatePoint>[
  BloombergRatePoint(
    from: GameDate(year: 1999, month: 1, day: 1),
    monthlyLeaseCents: 160000,
  ),
  BloombergRatePoint(
    from: GameDate(year: 2004, month: 1, day: 1),
    monthlyLeaseCents: 170000,
  ),
  BloombergRatePoint(
    from: GameDate(year: 2019, month: 1, day: 1),
    monthlyLeaseCents: 225000,
  ),
  BloombergRatePoint(
    from: GameDate(year: 2023, month: 1, day: 1),
    monthlyLeaseCents: 250000,
  ),
  BloombergRatePoint(
    from: GameDate(year: 2025, month: 1, day: 1),
    monthlyLeaseCents: 266500,
  ),
];

/// The Bloomberg terminal's monthly charge, in cents,
/// for a month standing on [date]: the last point of the
/// documented road whose morning has come, and the
/// road's first point for a date before any of them.
int bloombergMonthlyLeaseCentsOn(GameDate date) {
  int standing = kBloombergRateSeries.first.monthlyLeaseCents;
  for (final BloombergRatePoint point in kBloombergRateSeries) {
    if (point.from <= date) {
      standing = point.monthlyLeaseCents;
    }
  }
  return standing;
}

/// Whether one catalog id names a Bloomberg terminal: the
/// branch's four stepped entries share the one documented
/// road, the one two-year minimum term, and the one
/// keyed-charge settlement (Decision 195).
bool isBloombergTerminalID(String fixtureID) =>
    fixtureID.startsWith('bloomberg-terminal');

/// The tech tree's size measure (Decision 225): the net
/// worth a firm must stand past before a gated node
/// opens, in cents — 500,000 dollars. The measure's form
/// is the ruling's; the figure stands open in the brief
/// for the build to set, no threshold standing in any
/// source read, and it stands here at this one choice
/// point under its TUNING label in the design record:
/// a firm grown to half a million dollars of net worth
/// is a house of the scale the documented co-location
/// adopters stood at, and the figure is carried as the
/// build's set point, never dressed as record.
const int kTechTreeNetWorthGateCents = 50000000;

/// The number of seats a per-seat service may stand at
/// for one household: the desks the room holds — the head
/// desk and one desk for each broker on staff, the roster
/// carrying the head broker among its number (Decisions
/// 190 and 222: the chain capped by the desks the room
/// holds).
int fixtureSeatCap(HouseState house) =>
    house.brokers.isEmpty ? 1 : house.brokers.length;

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
/// (lib/house.dart). What the research cannot price stood in
/// a register below this catalog, visible and unpriced,
/// until the tech tree (0.14.x; Decisions 226 and 227,
/// Dec 20, 2026) seated every one of those nodes in this
/// catalog at a figure set at the level of its own era and
/// family — the register's entries stand in the tree section
/// at this list's end, marked as register nodes, their
/// standings carried in their source notes entire. No
/// fixture in this catalog carries a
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
    activationCents: 500,
    availableFrom: GameDate(year: 1938, month: 7, day: 1),
    sourceNote:
        'The New York Telephone tariff of the '
        'summer of 1938: six dollars a month for the line, '
        'with five dollars to put it in. The putting-in '
        'charge stands charged on the day the lease is '
        'taken, as the connections\u2019 setup charges are '
        '(Decision 192, Dec 20, 2026): a figure the record '
        'carries and the game states moves, on the pattern '
        'of Bug Sweep M-8.',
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
        'catalog\u2019s figure of 225 dollars is a point '
        'set inside that range (Decision 141). The '
        'era\u2019s premium form stands beside it on the '
        'tree as the desk\u2019s second form, at its own '
        'nodes below: the Bloomberg '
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
        'schedule point. The branch stands open on the '
        'tree (Decision 195, Dec 20, 2026), reopening '
        'Decision 141 to that extent. A '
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
        '225 dollars, a point set inside the '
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
        'same monthly charge — 225 dollars, a point '
        'set inside the documented range of 150 to 300 '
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
        'point set inside the documented range of 150 '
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
    perSeat: true,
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
        'here. The service is taken in per-seat steps '
        'on the tree (Decision 190, Dec 20, 2026): one '
        'seat at a time, the head desk first, each seat '
        'at the per-user figure, the count capped by '
        'the desks the room holds \u2014 the flat '
        'firm-wide charge the build first carried '
        'stands superseded.',
  ),
  // ------------------------------------------------------------
  // The tech tree entries (0.14.x; Decisions 188 to 229,
  // Dec 20, 2026): the face turns of the room fixtures
  // (Decision 198, priced by Decision 226), the fax machine
  // (Decision 215), the T1 line (Decision 228), the
  // Bloomberg branch (Decision 195), the website and the
  // relationship system (Decisions 203 and 222), co-location
  // (Decision 212), and the register's nodes — the standing
  // register's six in their own block below, and the walk's
  // eighteen — every one priced and takable since Decision
  // 227, the register nodes marked as register nodes, their
  // standings carried in their source notes entire. The
  // figures stand exactly as the decisions and the price
  // files (TECH-TREE-FACE-PRICES-2026-12-20-v1 and
  // TECH-TREE-REGISTER-PRICES-2026-12-20-v1) carry them.
  // ------------------------------------------------------------
  FixtureCatalogEntry(
    id: 'radio-tabletop-face',
    name: 'Radio — Tabletop Face',
    description:
        'The console retires for the tabletop set of '
        'the fifties: the cream-and-teal set on its low '
        'wooden stand, in the console\u2019s seat beneath '
        'the staff board — the first of the radio\u2019s '
        'face turns, standing as a node of its chain.',
    priceCents: 5000,
    availableFrom: GameDate(year: 1950, month: 1, day: 1),
    requiresFixtureID: 'radio-console',
    sourceNote:
        'No source searched in any fixture pass '
        'carries a price for a 1950s tabletop radio set. '
        'The documented radio points stand a generation '
        'earlier: the Philco Model 15X console at 150 '
        'dollars (June 1932), and its table sets far '
        'below the consoles — the Model 71X at 80 '
        'dollars and the Model 80B at 18 dollars and 75 '
        'cents, fall 1932. The figure of 50 dollars '
        'stands set inside that documented table-set '
        'scale, well under the console\u2019s 150 '
        'dollars: a point set by the game where the '
        'record is silent (TECH-TREE-FACE-PRICES-2026-'
        '12-20-v1; Decision 226). The room\u2019s face '
        'follows its own date keys; '
        'the node carries the taking.',
  ),
  FixtureCatalogEntry(
    id: 'radio-desktop-face',
    name: 'Radio — Desktop Face',
    description:
        'The tabletop set gives way to the desktop '
        'forms in succession: the woodgrain desktop set '
        'of the seventies, the matte-black unit of the '
        'eighties, the black-and-silver set of the two '
        'thousands, and the modern set on its side '
        'table — one node standing for the turn into '
        'the desktop class.',
    priceCents: 7500,
    availableFrom: GameDate(year: 1975, month: 1, day: 1),
    requiresFixtureID: 'radio-console',
    sourceNote:
        'No fixture pass carries a price for any '
        'successive radio set after the console: the '
        'era fixture files record the forms as dressing '
        'and carry no figure for any of them. The '
        'figure of 75 dollars stands set above the '
        'tabletop turn\u2019s point, as the desktop '
        'class stands above the table set in size and '
        'fittings, and at half the console\u2019s '
        'documented 150 dollars: a point set by the '
        'game where the record is silent (TECH-TREE-'
        'FACE-PRICES-2026-12-20-v1; Decision 226). The '
        'node is keyed to the first true desktop form, '
        'the seventies set of January 1, 1975.',
  ),
  FixtureCatalogEntry(
    id: 'television-color-face',
    name: 'Television — Color Face',
    description:
        'The set takes the color face of the fall of '
        '1965: the season the networks\u2019 prime time '
        'turned majority-color and color sets sold in '
        'large numbers, the room\u2019s picture turning '
        'with the country\u2019s.',
    priceCents: 49995,
    availableFrom: GameDate(year: 1965, month: 9, day: 1),
    requiresFixtureID: 'television-console',
    sourceNote:
        'Zenith\u2019s low-priced color model at 499 '
        'dollars and 95 cents in 1963, as reported in '
        'the contemporary press, standing for the class '
        'on the Highland pattern. The bracket stands '
        'beside it: Admiral at 399 dollars and 95 cents '
        'the same year, and RCA\u2019s first production '
        'color set, the CT-100, at 1,000 dollars in '
        '1954, reduced to 495 dollars within the year '
        '(the television research, Section 5). The '
        'figure is documented; its standing for the '
        'class follows the catalog\u2019s own precedent '
        '(TECH-TREE-FACE-PRICES-2026-12-20-v1; '
        'Decision 226).',
  ),
  FixtureCatalogEntry(
    id: 'television-market-programming',
    name: 'Television — Market Programming',
    description:
        'From November 14, 1966 the set\u2019s '
        'character changes: KWHY-TV of Los Angeles '
        'opens eight hours of market-hours market '
        'television, and the set in the room stands as '
        'a working market instrument rather than '
        'furniture.',
    priceCents: 10000,
    availableFrom: GameDate(year: 1966, month: 11, day: 14),
    requiresFixtureID: 'television-console',
    sourceNote:
        'No source carries any price for this turn, '
        'and none could in the purchase form: the '
        'programming was broadcast fare, arriving over '
        'the air around the sets already standing. The '
        'figure of 100 dollars stands set under the '
        'ruling that every face turn takes a cost '
        '(Decision 226), superseding Decision '
        '138\u2019s no-second-purchase standing for '
        'this node\u2019s price: a point set by the '
        'game at the scale of a modest one-time '
        'taking, a quarter of the set\u2019s own '
        'documented 375 dollars (TECH-TREE-FACE-'
        'PRICES-2026-12-20-v1).',
  ),
  FixtureCatalogEntry(
    id: 'fax-machine',
    name: 'Fax Machine',
    description:
        'The facsimile machine: a signed order, a '
        'confirmation, an account form, sent over an '
        'ordinary telephone line in under a minute a '
        'page — documents moving at the speed of a '
        'call instead of the speed of the post.',
    priceCents: 49500,
    availableFrom: GameDate(year: 1980, month: 1, day: 1),
    sourceNote:
        'One history of the technology carries '
        'prices falling below 500 dollars by the middle '
        '1980s — a single source, flagged as such in '
        'the research and flagged here (TECH-TREE-NEW-'
        'ELEMENTS-RESEARCH-2026-12-20-v1, K-13). The '
        'Group 3 standard of 1980 made every '
        'maker\u2019s machine speak to every '
        'other\u2019s, and the installed base ran from '
        'about 250,000 machines in 1980 to about five '
        'million by 1990, with mass adoption in 1987 '
        'and 1988. The figure stands at 495 dollars, '
        'set under the documented bound the single '
        'source carries, on the radio\u2019s one-time '
        'pattern (Decision 215).',
  ),
  FixtureCatalogEntry(
    id: 't1-line',
    name: 'The T1 Line',
    description:
        'The dedicated circuit: a leased line of the '
        'firm\u2019s own, always standing, carrying its '
        'telephones and its data on one facility under '
        'a service commitment no dialed service of the '
        'era offered — the connections family\u2019s '
        'premium member, standing beside the two access '
        'services and behind neither.',
    priceCents: 0,
    monthlyLeaseCents: 75000,
    availableFrom: GameDate(year: 1989, month: 4, day: 1),
    availableUntil: GameDate(year: 2021, month: 6, day: 30),
    sourceNote:
        'No single documented price exists for the '
        'line: it was tariffed in components — a fixed '
        'charge, a per-mile charge, a channel '
        'termination at each end, an installation '
        'charge. The figure of 750 dollars a month '
        'stands set inside the documented small-'
        'business range of 500 to 1,500 dollars a month '
        '(trade press, June 1999), read against the '
        'Dataquest long-distance averages of 760 '
        'dollars a month in 1994 and 1995, falling to '
        '620 dollars by 1999 — roughly nineteen times '
        'the broadband charge (TECH-TREE-T1-RESEARCH-'
        '2026-12-20-v1; Decision 228). The node is '
        'keyed to April 1989, the fractional form: '
        'AT&T\u2019s Accunet Spectrum, announced in the '
        'last week of that April with the stated '
        'purpose of making high-speed digital leased '
        'lines cost-justifiable to smaller companies '
        'for the first time. The purchase closes on '
        'the record of the line\u2019s end: AT&T closed '
        'T1.5 Service \u2013 Interoffice to new '
        'purchase effective June 30, 2021, and ended '
        'dedicated Internet access over T1 on July 31, '
        '2021. A line held stands on.',
  ),
  FixtureCatalogEntry(
    id: 'bloomberg-terminal',
    name: 'Bloomberg Terminal',
    description:
        'The premium desk form: the vendor\u2019s own '
        'terminal, its data, news, and messaging on one '
        'machine, at the documented road the schedule '
        'of services carries — the desk-system '
        'node\u2019s second form, the choice per chain '
        'and not per screen.',
    priceCents: 0,
    monthlyLeaseCents: 160000,
    availableFrom: GameDate(year: 1999, month: 1, day: 1),
    sourceNote:
        'The vendor\u2019s documented road (Decision '
        '195): 1,600 dollars a month at its 1999 '
        'standing for a single terminal, keyed to 1,700 '
        'dollars from 2004 on the vendor\u2019s own '
        'Schedule of Services, to 2,250 dollars from '
        '2019 on the schedule of services of Bloomberg '
        'Finance L.P. (the City of Miami agreement, '
        'order dated May 17, 2019), and on in Era 9 at '
        '2,500 dollars from January 1, 2023 and 2,665 '
        'dollars from January 1, 2025 on the '
        'vendor\u2019s renewal rates as reported — the '
        'charge for each month read at the one choice '
        'point above this catalog, and any settlement '
        'period a keying morning cuts split between '
        'the rates it covers. The branch carries the '
        'record\u2019s one documented lock-in: a '
        'two-year minimum term, inside which a taking '
        'cannot be let go on the road back.',
  ),
  FixtureCatalogEntry(
    id: 'bloomberg-terminal-second',
    name: 'Bloomberg Terminal, Second Terminal',
    description:
        'A second terminal of the firm\u2019s chosen '
        'desk form, beside the first: the same data, '
        'news, and messaging at a second desk, on the '
        'chain\u2019s same stepping as the screens.',
    priceCents: 0,
    monthlyLeaseCents: 160000,
    availableFrom: GameDate(year: 1999, month: 1, day: 1),
    requiresFixtureID: 'bloomberg-terminal',
    sourceNote:
        'The second terminal of the documented road '
        '(Decision 195): each month\u2019s charge read '
        'at the one choice point above this catalog, '
        'and the same two-year minimum term standing '
        'over the taking.',
  ),
  FixtureCatalogEntry(
    id: 'bloomberg-terminal-third',
    name: 'Bloomberg Terminal, Third Terminal',
    description:
        'A third terminal of the firm\u2019s chosen '
        'desk form, on the chain\u2019s same stepping.',
    priceCents: 0,
    monthlyLeaseCents: 160000,
    availableFrom: GameDate(year: 1999, month: 1, day: 1),
    requiresFixtureID: 'bloomberg-terminal-second',
    sourceNote:
        'The third terminal of the documented road '
        '(Decision 195): each month\u2019s charge read '
        'at the one choice point above this catalog, '
        'and the same two-year minimum term standing '
        'over the taking.',
  ),
  FixtureCatalogEntry(
    id: 'bloomberg-terminal-fourth',
    name: 'Bloomberg Terminal, Fourth Terminal',
    description:
        'A fourth terminal of the firm\u2019s chosen '
        'desk form: the documented ceiling of the '
        'era\u2019s per-desk practice, carried to the '
        'branch.',
    priceCents: 0,
    monthlyLeaseCents: 160000,
    availableFrom: GameDate(year: 1999, month: 1, day: 1),
    requiresFixtureID: 'bloomberg-terminal-third',
    sourceNote:
        'The fourth terminal of the documented road '
        '(Decision 195), at the chain\u2019s ceiling: '
        'each month\u2019s charge read at the one '
        'choice point above this catalog, and the same '
        'two-year minimum term standing over the '
        'taking.',
  ),
  FixtureCatalogEntry(
    id: 'firm-website',
    name: 'The Firm\u2019s Own Website',
    description:
        'The firm\u2019s own place on the web: its '
        'name, its word, and its door, standing where '
        'any client may read it at any hour — the '
        'public half of the online presence, and the '
        'root of the client-facing branch.',
    priceCents: 750000,
    availableFrom: GameDate(year: 1996, month: 1, day: 1),
    sourceNote:
        'The documented window stands in the research '
        '(TECH-TREE-NEW-ELEMENTS-RESEARCH-2026-12-20-'
        'v1, K-1): Ameritrade offering Internet-based '
        'trading in 1994; Charles Schwab standing its '
        'site up in 1995, with trading from April 1996; '
        'the E*TRADE website launched in February 1996; '
        'Merrill Lynch\u2019s own site standing by 1998 '
        'and 1999, the last of the great houses to '
        'arrive. The small-firm figures stand in the '
        'September 1996 Inc. survey of small and '
        'midsize firms — design at 500 to 50,000 '
        'dollars, servers at 5,000 to 60,000 dollars — '
        'and the figure of 7,500 dollars stands set '
        'inside that documented range: a server at the '
        'range\u2019s floor of 5,000 dollars and a '
        'design at 2,500 dollars beside it. The all-'
        'industry figures of the same years stand in '
        'the research as flagged, and are not used '
        '(Decision 203). The node is keyed to the '
        'first morning of 1996, inside the ruled '
        'window of 1995 to 1996.',
  ),
  FixtureCatalogEntry(
    id: 'client-relationship-system',
    name: 'Client Relationship System',
    description:
        'The client book as a system instead of a '
        'memory: every client\u2019s standing, history, '
        'and household kept in one web service the '
        'whole desk reads — the green book\u2019s '
        'natural successor, deepening the client book '
        'without touching client money.',
    priceCents: 0,
    monthlyLeaseCents: 6500,
    perSeat: true,
    availableFrom: GameDate(year: 2005, month: 5, day: 1),
    sourceNote:
        'Salesforce, founded 1999, announcing in May '
        '2005 that 5,000 Merrill Lynch financial '
        'advisers would track their clients on its web-'
        'based service, some 20,000 more advisers moved '
        'onto it after a year\u2019s pilot; the form '
        'built for the industry itself reached general '
        'availability in March 2016. The period\u2019s '
        'trade press carries the per-user fee as '
        'starting at 65 dollars per user per month, '
        'with no start-up expense — the form a firm of '
        'this game\u2019s kind would have paid it '
        '(TECH-TREE-NEW-ELEMENTS-RESEARCH-2026-12-20-'
        'v1, K-20). The system is taken in per-seat '
        'steps on the reading machine\u2019s pattern, '
        'each seat at the documented per-user figure, '
        'the count capped by the desks the room holds '
        '(Decision 222).',
  ),
  FixtureCatalogEntry(
    id: 'co-location',
    name: 'Co-Location at the Exchange',
    description:
        'Cabinet space in the matching engine\u2019s '
        'own building at Mahwah: the firm\u2019s '
        'machines standing beside the Exchange\u2019s, '
        'on length-matched cables, at the same terms '
        'for all comers — the routing line\u2019s last '
        'step toward the floor.',
    priceCents: 0,
    monthlyLeaseCents: 120000,
    availableFrom: GameDate(year: 2010, month: 9, day: 21),
    netWorthGateCents: kTechTreeNetWorthGateCents,
    sourceNote:
        'The Exchange\u2019s own filed price list of '
        'November 2013 carries 1,200 dollars per '
        'kilowatt per month for cabinets in use (an '
        'unused reserved cabinet at 360 dollars), the '
        'Commission having approved the '
        'Exchange\u2019s co-location services on '
        'September 21, 2010 (Exchange Act Release No. '
        '62960); Traders Magazine\u2019s May 2010 all-'
        'in figure of up to 400,000 dollars a year for '
        'a serious operation stands beside it, the per-'
        'kilowatt fee the firmer of the two (TECH-TREE-'
        'NEW-ELEMENTS-RESEARCH-2026-12-20-v1, K-10). '
        'The node stands gated by the tree\u2019s size '
        'measure (Decision 225): the firm grown past '
        'the stated net worth, co-location standing as '
        'the measure\u2019s first ruled case (Decision '
        '212). The taking stands at one kilowatt, the '
        'filed list\u2019s own unit.',
  ),
  FixtureCatalogEntry(
    id: 'private-wire',
    name: 'The Private Wire',
    description:
        'The firm\u2019s own leased wire network '
        'between its offices: orders traveling on the '
        'house\u2019s own wires, at the head of the '
        'routing line — the ancestor of every order-'
        'routing element the tree carries.',
    priceCents: 0,
    monthlyLeaseCents: 10000,
    availableFrom: GameDate(year: 1938, month: 1, day: 1),
    registerNode: true,
    sourceNote:
        'By 1938 E. A. Pierce controlled the largest '
        'brokerage wire network in the country, over '
        '23,000 miles of private telegraph wire used '
        'mainly for orders, the network passing to '
        'Merrill Lynch in the merger of April 1, 1940; '
        'branch-office order wires were the ordinary '
        'machinery of any multi-office house through '
        'the century\u2019s first half. No source '
        'found carries a price for a firm\u2019s wire '
        'network. The tree seats the wire at 100 '
        'dollars a month (Decisions 206 and 227): a '
        'figure set as the largest monthly taking of '
        'its decade\u2019s documented scale, twice the '
        'Trans-Lux lease, against ticker leases of 25 '
        'to 30 dollars — the record itself carrying '
        'no price for it.',
  ),
  FixtureCatalogEntry(
    id: 'instinet',
    name: 'Instinet',
    description:
        'The first electronic crossing network: '
        'institutions trading with each other off the '
        'floor — the first standing alternative to '
        'the floor for a block order, and the first '
        'branch off the routing line away from the '
        'floor entire.',
    priceCents: 0,
    monthlyLeaseCents: 10000,
    availableFrom: GameDate(year: 1969, month: 12, day: 1),
    registerNode: true,
    sourceNote:
        'Institutional Networks Corp. incorporated '
        'in 1969, its system live in December 1969, and '
        'Reuters acquiring the company whole in May '
        '1987. No source found carries a subscription '
        'or per-trade price for the early service. The '
        'tree seats the service at 100 dollars a month '
        '(Decisions 207 and 227): a figure set at the '
        'level of a standing crossing service of its '
        'era — the record itself carrying no price '
        'for it.',
  ),
  FixtureCatalogEntry(
    id: 'dot-superdot',
    name: 'DOT and SuperDOT',
    description:
        'The Exchange\u2019s own order machine in its '
        'two steps: the Designated Order Turnaround '
        'from March 1, 1976, carrying small orders '
        'under a three-minute execution rule, and '
        'SuperDOT from November 16, 1984, its successor '
        'for larger orders — the ordinary order '
        'routed electronically end to end.',
    priceCents: 0,
    monthlyLeaseCents: 7500,
    availableFrom: GameDate(year: 1976, month: 3, day: 1),
    registerNode: true,
    sourceNote:
        'No source found carries a firm-side price '
        'for access to either system. The tree seats '
        'the access at 75 dollars a month, in two dated '
        'steps at one standing charge (Decisions 208 '
        'and 227): a figure set between the screen-'
        'lease tradition and the desk-unit level of '
        'its decades — the record itself carrying no '
        'price for it.',
  ),
  FixtureCatalogEntry(
    id: 'fix-connectivity',
    name: 'FIX Connectivity',
    description:
        'One language between the firm\u2019s order '
        'machinery and every counterparty\u2019s: the '
        'protocol begun in 1992 by Fidelity Investments '
        'and Salomon Brothers, live in early 1993, its '
        'first public specification in 1995 — the '
        'trunk node of the modern routing branch.',
    priceCents: 250000,
    availableFrom: GameDate(year: 1993, month: 1, day: 1),
    registerNode: true,
    sourceNote:
        'The protocol itself stands documented as '
        'free and royalty-free, held by a non-profit '
        '— that standing stands, in words beside the '
        'figure. What firms paid vendors to implement '
        'it stands priced in no source found. The '
        'figure of 2,500 dollars once prices the '
        'implementation (Decisions 209 and 227): the '
        'vendor work of making the firm\u2019s machines '
        'speak the language, set inside the documented '
        'machine-instance band of 2,373 dollars and 60 '
        'cents to 6,935 dollars carried from the '
        'Sensimatic record.',
  ),
  FixtureCatalogEntry(
    id: 'order-management-system',
    name: 'Order Management System',
    description:
        'The blotter become a system: orders created '
        'once, routed electronically over the '
        'firm\u2019s FIX connection, allocated across '
        'accounts, and checked before they go.',
    priceCents: 0,
    monthlyLeaseCents: 20000,
    availableFrom: GameDate(year: 1995, month: 1, day: 1),
    requiresFixtureID: 'fix-connectivity',
    registerNode: true,
    sourceNote:
        'Eze Castle Software founded in Boston in '
        '1995, its first automated order management '
        'system on the market within six months, '
        'installations sending orders over FIX '
        'connections and replacing the paper blotter '
        'and the faxed confirmation; the 230 million '
        'dollars of ITG\u2019s July 2005 acquisition '
        'of Macgregor stands in the research as a '
        'company acquisition price, flagged, and not a '
        'product price. No source found carries a '
        'license price. The tree seats the system at '
        '200 dollars a month (Decisions 210 and 227): '
        'a figure set just under the workstation\u2019s '
        'point inside its documented range — the '
        'record itself carrying no price for it. The '
        'node stands behind the FIX connection, on '
        'the FIX line its ruling seats it on.',
  ),
  FixtureCatalogEntry(
    id: 'algorithmic-trading',
    name: 'Algorithmic Trading',
    description:
        'The firm\u2019s own trading become a system: '
        'orders worked by the machine\u2019s rules at '
        'the machine\u2019s speed — in its first form '
        'in Era 6, and in its full form across '
        'Era 7\u2019s ordinary execution desks.',
    priceCents: 500000,
    availableFrom: GameDate(year: 1988, month: 1, day: 1),
    registerNode: true,
    sourceNote:
        'Hull Trading, founded 1985, building the '
        'era\u2019s defining electronic market-making '
        'operation — over 7 percent of United States '
        'index options volume and about 1 percent of '
        'NYSE share volume at its peak — and sold to '
        'Goldman Sachs in July 1999 for 531 million '
        'dollars, a company acquisition price, '
        'flagged, and not a system price. No source '
        'found carries a price for a system as bought '
        'or built. The tree seats the system at 5,000 '
        'dollars once (Decisions 211 and 227): the '
        'firm\u2019s own system, built once, set '
        'inside the documented one-time machine band '
        'of its era — the record itself carrying no '
        'price for it.',
  ),
  FixtureCatalogEntry(
    id: 'twx',
    name: 'TWX Teletypewriter Exchange',
    description:
        'Teletypewriter Exchange Service, from '
        'November 21, 1931: a subscriber dialed another '
        'subscriber\u2019s teletypewriter and left a '
        'printed message at the far end — written '
        'orders and confirmations at the speed of a '
        'call, the paper already made.',
    priceCents: 0,
    monthlyLeaseCents: 1500,
    availableFrom: GameDate(year: 1931, month: 11, day: 21),
    registerNode: true,
    sourceNote:
        'The American Telephone and Telegraph '
        'Company commenced the service on November 21, '
        '1931; Western Union purchased it in January '
        '1969 and completed its conversion into Telex '
        'II by 1981. No source found carries a '
        'subscription price. The tree seats the service '
        'at 15 dollars a month (Decisions 213 and 227): '
        'a figure set between the telephone '
        'line\u2019s documented 6 dollars of 1938 and '
        'the ticker\u2019s 25 dollars — the record '
        'itself carrying no price for it.',
  ),
  FixtureCatalogEntry(
    id: 'trading-turrets',
    name: 'Trading Turrets and the Squawk Box',
    description:
        'The firm\u2019s own voice, instant and many-'
        'to-many: the open-circuit speaker systems of '
        'the eighties\u2019 desks, and the trading '
        'turrets that followed them — a broker\u2019s '
        'call heard by every desk at once, against the '
        'one-to-one telephone lines.',
    priceCents: 0,
    monthlyLeaseCents: 5000,
    perSeat: true,
    availableFrom: GameDate(year: 1975, month: 1, day: 1),
    registerNode: true,
    sourceNote:
        'Interconnect Planning Corporation founded '
        'in 1973 to build telephone equipment for the '
        'financial trading community, claiming by its '
        '2002 filing the leading installed base of '
        'trading turrets, about 110,000 institutional '
        'trading positions worldwide; one installer '
        'had connected about 500 Merrill Lynch offices '
        'by 1993. No source found carries a turret or '
        'per-position price. The tree seats the '
        'service at 50 dollars per seat a month '
        '(Decisions 216 and 227), per-seat in character '
        'as the turret stands per position, taken in '
        'per-seat steps on the reading machine\u2019s '
        'pattern, the count capped by the desks the '
        'room holds — the record itself carrying no '
        'price for it. The node is keyed to Era '
        '5\u2019s opening, its speaker form\u2019s era.',
  ),
  FixtureCatalogEntry(
    id: 'electronic-mail',
    name: 'Electronic Mail and Messaging',
    description:
        'The written word at the speed of the '
        'telephone, to one person or to the whole desk, '
        'with a record attached: electronic messaging '
        'inside the firm from 1993, and ordinary '
        'internet mail following through the middle '
        'nineties — standing behind the records gate, '
        'as its ruling seats it.',
    priceCents: 0,
    monthlyLeaseCents: 2500,
    availableFrom: GameDate(year: 1993, month: 1, day: 1),
    requiresFixtureID: 'worm-email-archive',
    registerNode: true,
    sourceNote:
        'Bloomberg introduced electronic messaging '
        'in 1993, riding on the terminal\u2019s '
        'standing charge, and offered archiving for it '
        'from 1997; the enforcement record of December '
        '2002 proves the universality of firm email by '
        'that year. No separate price stands in any '
        'source found. The tree seats the system at 25 '
        'dollars a month (Decisions 218 and 227): a '
        'figure set just above the internet '
        'connection\u2019s documented 19 dollars and 95 '
        'cents of 1995 — the record itself carrying '
        'no price for it. The node stands behind the '
        'records gate of Decision 217: the archive '
        'taken first, as the ruling seats it.',
  ),
  FixtureCatalogEntry(
    id: 'recorded-telephone-lines',
    name: 'Recorded Telephone Lines',
    description:
        'The dealing lines recorded: the firm\u2019s '
        'own calls kept on tape, by the policy of the '
        'houses that adopted the practice across '
        'Era 7.',
    priceCents: 50000,
    availableFrom: GameDate(year: 1998, month: 8, day: 17),
    registerNode: true,
    sourceNote:
        'The NASD Taping Rule, approved April 17, '
        '1998 (Release 34-39883) and effective August '
        '17, 1998, required taping only of firms whose '
        'sales forces crossed the rule\u2019s '
        'thresholds of hires from disciplined firms — '
        '40 percent for small firms down to 20 percent '
        'for larger ones — and was never a universal '
        'rule: the standing stands stated narrowly, as '
        'its ruling insists (Decision 219). No source '
        'found carries a recording-system price. The '
        'tree seats the equipment at 500 dollars once '
        '(Decision 227): the recording equipment as a '
        'one-time purchase, set at the top of the '
        'documented band the fax\u2019s sub-500-dollar '
        'figure and the Selectric\u2019s 395 dollars '
        'mark out — the record itself carrying no '
        'price for it.',
  ),
  FixtureCatalogEntry(
    id: 'firm-computer',
    name: 'The Firm\u2019s Own Computer',
    description:
        'The firm\u2019s own machine: punched-card '
        'tabulating in the thirties, and the mainframe '
        'back office the paperwork crisis forced in '
        'the sixties. The fork stands at this node: '
        'buy the machine, or buy the service instead '
        '— the back office processing service '
        'standing in its own place in this family.',
    priceCents: 1000000,
    availableFrom: GameDate(year: 1930, month: 1, day: 1),
    registerNode: true,
    sourceNote:
        'E. A. Pierce introduced IBM punched-card '
        'machines into its record keeping in the '
        '1930s. The mainframe form was forced on the '
        'whole industry by the paperwork crisis: fails '
        'to deliver at 4.1 billion dollars in December '
        '1968, the Exchange closing on Wednesdays from '
        'June 12, 1968 for about eight months, Goodbody '
        'and Co. losing about 7.5 million dollars in '
        '1969 through a single failed computer '
        'conversion, and roughly a sixth of NYSE '
        'member firms failed or absorbed by the end of '
        '1970. The crisis figures price the failure, '
        'not the machine; no source found carries a '
        'machine price for a firm of this game\u2019s '
        'kind. The tree seats the machine at 10,000 '
        'dollars once (Decisions 214 and 227): the '
        'decisive mainframe form priced as its '
        'class\u2019s purchase, above the documented '
        'Sensimatic instances of 2,373 dollars and 60 '
        'cents to 6,935 dollars, as the mainframe stood '
        'above the bookkeeping machine.',
  ),
  FixtureCatalogEntry(
    id: 'worm-email-archive',
    name: 'WORM Storage and the Email Archive',
    description:
        'The books and records kept on electronic '
        'storage under the write-once condition: the '
        'archive every later message system presumes, '
        'standing as the tree\u2019s records gate.',
    priceCents: 0,
    monthlyLeaseCents: 10000,
    availableFrom: GameDate(year: 1997, month: 4, day: 14),
    registerNode: true,
    sourceNote:
        'The Commission\u2019s rule of February 12, '
        '1997 (Release 34-38245), effective April 14, '
        '1997, first permitted a broker-dealer to keep '
        'its books and records on electronic storage '
        'media under the WORM condition — write once, '
        'read many, non-rewriteable and non-erasable; '
        'the interpretation of May 12, 2003 clarified '
        'that integrated software could satisfy the '
        'condition, and the amendments of January 3, '
        '2023 added an audit-trail alternative. The '
        'price of absence stands documented: on '
        'December 3, 2002 the Commission, the Exchange, '
        'and the NASD fined five firms 8.25 million '
        'dollars in total, 1.65 million dollars each, '
        'for failing to preserve email. No source found '
        'carries a price for the archiving systems '
        'themselves. The tree seats the archive at 100 '
        'dollars a month (Decisions 217 and 227): a '
        'standing compliance service set at the level '
        'of its decade\u2019s desk services — the '
        'fine documented, the standing cost the '
        'game\u2019s own, the two not to be confused.',
  ),
  FixtureCatalogEntry(
    id: 'cloud',
    name: 'The Cloud',
    description:
        'Capacity as a subscription instead of a '
        'purchase: the back office\u2019s machines '
        'standing in a provider\u2019s halls, the '
        'computer room emptying — the back-office '
        'line\u2019s closing node.',
    priceCents: 0,
    monthlyLeaseCents: 20000,
    availableFrom: GameDate(year: 2012, month: 1, day: 1),
    registerNode: true,
    sourceNote:
        'The industry\u2019s own regulator led: FINRA '
        'beginning with Amazon Web Services in 2012, '
        'its board approving the surveillance-platform '
        'migration in February 2014, and by July 2016 '
        'the platform delivered, 90 percent of its '
        'data standing in the public cloud, at a '
        'reported 40 percent cost reduction against a '
        'traditional data center — the figure a '
        'regulator\u2019s, and flagged as such. No '
        'source found carries a cloud price for a firm '
        'of this game\u2019s kind. The tree seats the '
        'service at 200 dollars a month (Decisions 224 '
        'and 227): the back-office line\u2019s hosted '
        'successor, set a step under the back-office '
        'service\u2019s figure, in the direction of '
        'the reported saving without borrowing its '
        'figure.',
  ),
  FixtureCatalogEntry(
    id: 'client-portal',
    name: 'The Client Portal',
    description:
        'The website\u2019s successor on the client-'
        'facing branch: the client\u2019s own account '
        'standing open to the client at any hour, the '
        'book no longer depending on the telephone and '
        'the mailed statement.',
    priceCents: 0,
    monthlyLeaseCents: 15000,
    availableFrom: GameDate(year: 1999, month: 6, day: 1),
    requiresFixtureID: 'firm-website',
    registerNode: true,
    sourceNote:
        'Merrill Lynch Online, announced June 1, '
        '1999, unified account access standing from '
        'July 1999, 721,000 online accounts and 22 '
        'percent of the house\u2019s United States '
        'private client assets online by the end of '
        '1999. No source found carries a price for '
        'building or running a portal as such. The '
        'tree seats the portal at 150 dollars a month '
        '(Decisions 204 and 227): the website\u2019s '
        'growth as a kept service, set inside the '
        'workstation\u2019s documented range at its '
        'floor, in the portal\u2019s own decade — '
        'the record itself carrying no price for it.',
  ),
  FixtureCatalogEntry(
    id: 'social-media-presence',
    name: 'The Social Media Presence',
    description:
        'The firm\u2019s presence on the social '
        'services: its word standing in the public '
        'square of the new century, under the '
        'supervision and recordkeeping rules that '
        'arrived with it — leaning on the records '
        'gate, as its ruling seats it.',
    priceCents: 0,
    monthlyLeaseCents: 5000,
    availableFrom: GameDate(year: 2010, month: 1, day: 1),
    requiresFixtureID: 'worm-email-archive',
    registerNode: true,
    sourceNote:
        'FINRA Regulatory Notice 10-06 (January '
        '2010) first applied the communications, '
        'supervision, and recordkeeping rules to firm '
        'social media, and Notice 11-39 (August 18, '
        '2011) clarified the standing, personal devices '
        'included — the presence and its supervision '
        'arrived together, and no firm could lawfully '
        'treat the presence as a free billboard from '
        '2010 onward. No source found carries a price. '
        'The tree seats the presence at 50 dollars a '
        'month (Decisions 205 and 227): the accounts '
        'cost nothing to open, and the figure prices '
        'the supervision standing the notices attach '
        'to the presence — the record itself carrying '
        'no price for it.',
  ),
  FixtureCatalogEntry(
    id: 'research-distribution',
    name: 'Research Distribution',
    description:
        'The firm\u2019s research traveling as a '
        'service, and the whole Street\u2019s estimates '
        'read in one place: I/B/E/S collecting '
        'analysts\u2019 earnings estimates from about '
        '1976, First Call\u2019s electronic access '
        'from 1984, and the hosted services of the '
        'nineties after them.',
    priceCents: 0,
    monthlyLeaseCents: 10000,
    availableFrom: GameDate(year: 1984, month: 1, day: 1),
    registerNode: true,
    sourceNote:
        'First Call\u2019s 2002 filing counts 800 '
        'contributing firms, notes delivered within '
        'minutes; Multex, founded in the internet era, '
        'hosted proprietary online research services '
        'for firms of the first rank — its founding '
        'year of 1993 resting on common account and '
        'flagged in the research as not pinned to a '
        'searched source, the flag traveling with this '
        'entry. No source found carries a subscription '
        'price for any of the three services. The tree '
        'seats the service at 100 dollars a month '
        '(Decisions 220 and 227): a subscription set '
        'at the desk-service level of its decades — '
        'the record itself carrying no price for it.',
  ),
  FixtureCatalogEntry(
    id: 'blackberry',
    name: 'The BlackBerry',
    description:
        'The firm\u2019s own people, reachable: the '
        'broker leaving the desk without leaving the '
        'firm, the device standing as the Wall Street '
        'standard through Era 7.',
    priceCents: 0,
    monthlyLeaseCents: 4000,
    perSeat: true,
    availableFrom: GameDate(year: 1999, month: 1, day: 1),
    registerNode: true,
    sourceNote:
        'Research In Motion\u2019s first BlackBerry '
        'email service launched in January 1999, '
        'Merrill Lynch and Credit Suisse First Boston '
        'ordering the devices by the thousand for '
        'their own people within a year. No source '
        'found carries a per-device or per-user price '
        'for the early service. The tree seats the '
        'service at 40 dollars per seat a month '
        '(Decisions 221 and 227), per-seat in character '
        'as the device stands per person, taken in per-'
        'seat steps on the reading machine\u2019s '
        'pattern: above the internet connection\u2019s '
        'documented 19 dollars and 95 cents, below the '
        'relationship system\u2019s documented 65 '
        'dollars per user of 2007 — the record itself '
        'carrying no price for it.',
  ),
  FixtureCatalogEntry(
    id: 'cybersecurity',
    name: 'Cybersecurity',
    description:
        'The standing guard: the work whose entire '
        'product is that nothing happens, growing each '
        'era — Era 8 in its named form, Era 9 in its '
        'full weight — standing off the internet '
        'connection, as its ruling seats it.',
    priceCents: 0,
    monthlyLeaseCents: 15000,
    availableFrom: GameDate(year: 2009, month: 1, day: 1),
    requiresFixtureID: 'internet-connection',
    registerNode: true,
    sourceNote:
        'No single adoption date exists; the '
        'documented marker is scale — JPMorgan\u2019s '
        'annual letter of April 2014 putting the '
        'firm\u2019s cybersecurity spending at over '
        '250 million dollars a year by the end of '
        '2014, with about 1,000 staff, up from 200 '
        'million and 600 staff in 2012. That figure is '
        'a great-house figure, flagged as such in the '
        'research, and anchors nothing here beyond the '
        'cost\u2019s existence; no source found carries '
        'a cybersecurity price at this game\u2019s '
        'scale. The tree seats the guard at 150 dollars '
        'a month (Decisions 223 and 227): a pure '
        'standing cost set at a small firm\u2019s scale '
        'for its era, between broadband\u2019s '
        'documented 39 dollars and 95 cents and the '
        'back-office service\u2019s figure — the '
        'record itself carrying no price for it.',
  ),
  // ------------------------------------------------------------
  // The standing register's six, seated in the catalog by
  // Decision 227: their standing notes carried entire from
  // the register they stood in, each closing with the
  // figure the tree seats it at. A documented price, if
  // one ever surfaces for any of them, displaces the set
  // figure where the node stands.
  // ------------------------------------------------------------
  FixtureCatalogEntry(
    id: 'teleregister-board',
    name: 'Teleregister Automatic Quotation Board',
    description:
        'The automatic quotation board of 1929: the '
        'firm\u2019s names kept current by wire \u2014 the '
        'previous close, the open, the high, the low, and '
        'the last price \u2014 in place of the hand '
        'chalking.',
    priceCents: 0,
    monthlyLeaseCents: 7500,
    availableFrom: GameDate(year: 1929, month: 1, day: 1),
    registerNode: true,
    sourceNote:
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
        'enlargement end the century in this register. '
        'The tree seats the board at 75 dollars a month '
        '(Decision 227, Dec 20, 2026): a figure set at '
        'the level of the era\u2019s documented board '
        'and screen leases \u2014 above the Trans-Lux '
        'screen\u2019s documented 50 dollars a month of '
        '1935 \u2014 the record itself carrying no rental '
        'for it in any of its nine passes, and the '
        'figure the game\u2019s own where the record is '
        'silent.',
  ),
  FixtureCatalogEntry(
    id: 'board-enlargement',
    name: 'A Larger Quotations Board',
    description:
        'A larger board, chalking more of the '
        'firm\u2019s names at once \u2014 fourteen in place '
        'of twelve, the two-bank form of the option '
        'drawings.',
    priceCents: 10000,
    availableFrom: GameDate(year: 1926, month: 1, day: 1),
    registerNode: true,
    sourceNote:
        'The board\'s measure is a technology '
        'upgrade (ruled Dec 12, 2026): a larger board, '
        'chalking more of the firm\'s names at once — '
        'fourteen in place of twelve, the two-bank form of '
        'the option drawings. No era price for the larger '
        'board has been researched yet, so the upgrade '
        'stands in the register, its purchase wired to the '
        'day the research prices it. The tree seats the '
        'enlargement at 100 dollars once (Decision 227, '
        'Dec 20, 2026): a figure set at the level of the '
        'era\u2019s documented one-time work on the '
        'room\u2019s furniture, at the Burroughs Class '
        '8\u2019s documented 100 dollars and under the '
        'radio console\u2019s 150 dollars \u2014 the '
        'record itself carrying no price for it. The '
        'board widens the day the enlargement is taken, '
        'with no other change.',
  ),
  FixtureCatalogEntry(
    id: 'dow-jones-broad-tape',
    name: 'Dow Jones Broad Tape',
    description:
        'The Dow Jones news service on its own tape: '
        'the market\u2019s news printed in the office as '
        'it happened, beside the ticker\u2019s prices.',
    priceCents: 0,
    monthlyLeaseCents: 3500,
    availableFrom: GameDate(year: 1926, month: 1, day: 1),
    registerNode: true,
    sourceNote:
        'The news ticker of the Dow Jones '
        'service: the broad tape that brought the news of '
        'the market into the office as it happened, standing '
        'in brokers\' rooms through the era. Its existence '
        'and its lease form are documented; no rental figure '
        'for it was found in the Era 2 fixture research '
        '(Dec 13, 2026), so it stood in the register, '
        'unoffered, while the research carried no figure '
        'for it. The tree seats the tape at 35 dollars a '
        'month (Decision 227, Dec 20, 2026): a figure set '
        'between the ticker\u2019s documented 25 dollars '
        'and the black box\u2019s 30, a step above both '
        'for the broader tape \u2014 the record itself '
        'carrying no rental for it.',
  ),
  FixtureCatalogEntry(
    id: 'quotron-desk-unit',
    name: 'Quotron Desk Quotation System',
    description:
        'Scantlin Electronics\u2019 desk quotation '
        'system: the century\u2019s first desk screen, '
        'its first units installed in 1960 and brokers '
        'leasing units in some eight hundred offices by '
        'the end of 1961.',
    priceCents: 0,
    monthlyLeaseCents: 10000,
    availableFrom: GameDate(year: 1960, month: 1, day: 1),
    registerNode: true,
    sourceNote:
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
        'without it. The tree seats the unit at 100 '
        'dollars a month (Decision 227, Dec 20, 2026): a '
        'figure set at the level of a leased desk unit of '
        'its decades, below the 1988 workstations\u2019 '
        'documented range and at twice the Trans-Lux '
        'lease tradition \u2014 the record itself '
        'carrying no lease rate for it.',
  ),
  FixtureCatalogEntry(
    id: 'trans-video',
    name: 'Trans-Lux Trans-Video Closed-Circuit System',
    description:
        'The closed-circuit video system of 1959: a '
        'small desk monitor carrying the tickers \u2014 '
        'the era\u2019s documented office video, and the '
        'screen the Quotron followed.',
    priceCents: 0,
    monthlyLeaseCents: 6000,
    availableFrom: GameDate(year: 1959, month: 1, day: 1),
    registerNode: true,
    sourceNote:
        'The closed-circuit video system of '
        '1959: a small desk monitor carrying the tickers, '
        'the era\u2019s documented office video. Its form is '
        'documented and no price was found, so it stands in '
        'the register beside the screen it preceded. The '
        'tree seats the system at 60 dollars a month '
        '(Decision 227, Dec 20, 2026): a figure set on '
        'the Trans-Lux pattern, a step above its own '
        'documented screen lease of 50 dollars a month '
        'for the desk monitor form \u2014 the record '
        'itself carrying no price for it.',
  ),
  FixtureCatalogEntry(
    id: 'back-office-processing',
    name: 'Back Office Processing Service',
    description:
        'The back office standing in a service '
        'bureau\u2019s machines: the trades cleared, the '
        'accounts kept, and the statements struck by the '
        'bureau\u2019s computers, bought as a service for '
        'the whole book.',
    priceCents: 0,
    monthlyLeaseCents: 25000,
    availableFrom: GameDate(year: 1988, month: 1, day: 1),
    registerNode: true,
    sourceNote:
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
        'and the gap stands named a fourth era, and the '
        'last. The tree seats the service at 250 dollars '
        'a month (Decision 227, Dec 20, 2026): a figure '
        'set at the level of a standing service for the '
        'whole book, a step above the workstation\u2019s '
        'point inside its documented range and far below '
        'the Bloomberg terminal\u2019s documented 1,600 '
        'dollars \u2014 the record itself carrying the '
        'service\u2019s charges only in the schedules and '
        'agreements this note names.',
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
/// standing measure everywhere else. The enlargement
/// stood in the register unpriced until the tech tree
/// seated it at its figure (Decision 227, Dec 20, 2026);
/// this reading stood wired ahead of the price, so the
/// board widened the day the price landed, with no other
/// change — as Decision 107 recorded it would.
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
    this.seats = 1,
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

  /// The seats the firm holds of a per-seat service
  /// (Decisions 190, 222, and 227): one at the first
  /// taking, and one more at each further taking, to the
  /// cap of the desks the room holds — the settlement
  /// charges the monthly lease once for each seat. One on
  /// every single taking, and on every fixture written
  /// before seats existed: a book that names no count
  /// holds the one seat its taking stood for, and no seat
  /// is invented behind it.
  final int seats;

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
      seats: asIntOrNull(map['seats'], 'seats') ?? 1,
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'boughtOn': boughtOn.toJson(),
    'fixtureID': fixtureID,
    if (monthlyLeaseCents > 0) 'monthlyLeaseCents': monthlyLeaseCents,
    'pricePaidCents': pricePaidCents,
    if (seats > 1) 'seats': seats,
  };

  @override
  bool operator ==(Object other) =>
      other is OwnedFixture &&
      other.fixtureID == fixtureID &&
      other.boughtOn == boughtOn &&
      other.pricePaidCents == pricePaidCents &&
      other.monthlyLeaseCents == monthlyLeaseCents &&
      other.seats == seats;

  @override
  int get hashCode => Object.hash(
    fixtureID,
    boughtOn,
    pricePaidCents,
    monthlyLeaseCents,
    seats,
  );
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
    this.tickerConvertedOn,
    this.lastLeaseSettledOn,
    this.leaseOwedCents = 0,
    this.leaseUnpaidRun = 0,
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

  /// The morning the black-box conversion landed, where it
  /// has: the lease settlement splits a period straddling
  /// it at the morning, the months before it at the dome's
  /// rate and the months from it at the box's, on the keyed
  /// leases' segment pattern (Bug Sweep N-2, Dec 23, 2026).
  /// Null while the dome stands, and null on a household
  /// written before the morning was kept — such a household
  /// charges its straddling period at the standing form's
  /// rate entire, the morning standing nowhere in its book
  /// to split at.
  GameDate? tickerConvertedOn;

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

  /// The run of consecutive lease settlements that closed
  /// with rent still standing owing (Decision 194, Dec 20,
  /// 2026): the count the cut-off reads. A settlement that
  /// closes clear reads the run back to nothing; a run
  /// that reaches the stated length ends the firm's taken
  /// leases at that settlement — the services cut off, the
  /// owing standing entire — and the run reads to nothing
  /// again behind the cut. Zero on every household written
  /// before the cut-off existed: no run stands behind a
  /// book that never counted one.
  int leaseUnpaidRun;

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
      tickerConvertedOn: map['tickerConvertedOn'] == null
          ? null
          : GameDate.fromJson(map['tickerConvertedOn']),
      lastLeaseSettledOn: map['lastLeaseSettledOn'] == null
          ? null
          : GameDate.fromJson(map['lastLeaseSettledOn']),
      leaseOwedCents: asIntOrNull(map['leaseOwedCents'], 'leaseOwedCents') ?? 0,
      leaseUnpaidRun:
          asIntOrNull(map['leaseUnpaidRun'], 'leaseUnpaidRun') ?? 0,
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
    if (leaseUnpaidRun > 0) 'leaseUnpaidRun': leaseUnpaidRun,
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
    if (tickerConvertedOn != null)
      'tickerConvertedOn': tickerConvertedOn!.toJson(),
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
      other.tickerConvertedOn == tickerConvertedOn &&
      other.lastLeaseSettledOn == lastLeaseSettledOn &&
      other.leaseOwedCents == leaseOwedCents &&
      other.leaseUnpaidRun == leaseUnpaidRun &&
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
    tickerConvertedOn,
    lastLeaseSettledOn,
    leaseOwedCents,
    leaseUnpaidRun,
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
