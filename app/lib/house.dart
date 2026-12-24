// Stocks Dynasty — house economics: the settlement of the
// brokers' pay, the buying of the fixtures, and the catalog
// page — the working machinery of lib/house_state.dart.
//
// Decision 93 (Gregory, Dec 8, 2026): brokers are paid on
// their books — a modest era salary plus a share of the
// commissions on the accounts each one serves. The pay
// settles out of FIRM cash (Decision 98: it is the firm's
// money, and only the firm's) on the era's own payday: wages
// in the record are weekly wages, so salary falls due on
// weekly paydays counted from the household's anchor, and
// the commission share is paid with the pay, on the same
// morning. A step that crosses paydays settles them — a
// weekly step settles one, a monthly step the paydays it
// crossed, a daily step in an event none until the week
// turns — and the settlement is evaluated at every turn's
// completion, inside the session's one chain, ahead of the
// turn's observers, so every figure any surface states for
// the turn already carries the settlement.
//
// Where the firm's cash cannot cover a settlement in full,
// the settlement pays what the cash covers — salary ahead of
// the commission share, wages before the split — and the
// remainder stands OWING in the house state, stated in the
// settlement's memorandum and on the office line while it
// stands, and paid first at the next settlement. Nothing goes
// silently negative, and nothing is forgiven in silence.
// Whether an owing that never clears becomes a bankruptcy is
// the next build's judgment (Mockup 18); this build states,
// it does not judge.
//
// Decision 95: a fixture is bought once, out of firm cash, at
// its catalog control, and stands in the office thereafter.
// The buying refuses in words where the cash cannot cover
// the price, exactly as a client ticket refuses — nothing
// moves, and the reason stands on the page.
//
// The technology pass (0.4.x; Decision 107) extends the
// household's economics to the era's leases: a fixture the
// era leased is taken at its catalog control with nothing
// charged on its morning, and its rent settles monthly in
// the turn's chain, after the payroll — wages before rent,
// the era's own order. The ticker service every firm holds
// from its founding stands on the same settlement: its
// lease at the documented rate of its standing form, and
// the black-box conversion that steps the rate, taken at
// the catalog page's own panel. A settlement the cash
// cannot cover pays what it covers and leaves the rest
// standing as lease owing, stated and paid first at the
// next settlement, in the payroll owing's own discipline.
//
// The tech tree (0.14.x; Decisions 188 to 229, Dec 20,
// 2026) gives the household's economics the tree's shape:
// the catalog page below stands restructured as the tree,
// its families in their chains, every node stating its
// standing and its prerequisite in words first (Decision
// 202) and drawn whole before its date as after it
// (Decision 229); the qualification law gains the size
// measure over the large systems (Decision 225); the
// desk-system node gains its second form, the Bloomberg
// branch, with the record's one lock-in (Decision 195);
// leases gain the road back — returnable at this page,
// chains unwinding from their end, purchases permanent
// (Decision 193) — and the unpaid run gains its cut-off
// (Decision 194); and the register's nodes stand in the
// catalog at their set figures, takable like every node
// (Decision 227). The wire's own gate — the connection
// taken before it opens (Decision 189) — stands at the
// wire's opening in lib/online_channel.dart and at the
// client desk in lib/clients.dart.

import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:stocks_dynasty_engine/stocks_dynasty_engine.dart';

import 'advance.dart';
import 'bankruptcy_state.dart';
import 'brand.dart';
import 'client_state.dart';
import 'founding.dart' show formatCents;
import 'house_state.dart';
import 'online_channel.dart';
import 'saves.dart';
import 'trading.dart' show formatFullDate;
import 'tray_state.dart';
import 'variation.dart';
import 'venture_catalog.dart';
import 'venture_state.dart';
import 'ventures.dart' show seatOwnOfferingOnBook;

/// Attributes one client trade's commission to the book it
/// came from (Decision 93): the tally of the broker whose
/// book the account stands in grows by the commission the
/// working charged, and the next settlement pays his share
/// on it. Called at the working itself (lib/client_trading
/// .dart), so the tally is the period's own record and no
/// settlement ever reconstructs it from prose.
void attributeCommission({
  required HouseState house,
  required ClientAccountState account,
  required int commissionCents,
}) {
  if (commissionCents <= 0) {
    return;
  }
  final StaffBroker? broker = house.brokerFor(brokerIDOfAccount(account));
  if (broker == null) {
    return;
  }
  broker.periodCommissionCents += commissionCents;
}

/// Settles the payroll for the paydays standing between the
/// household's anchor and [today], and returns the
/// settlement's record — or null where no whole week has
/// turned since the anchor, the common case on a daily step
/// or a trade's turn, when nothing falls due and nothing
/// moves.
///
/// Each broker draws, in roster order: his standing salary
/// owing and the period's salary first, then his standing
/// share owing and the share on the period's commissions —
/// the share an exact fraction of the book's gross, rounded
/// once. The firm's cash pays what it covers and no more;
/// what it cannot cover stands owing on the broker's entry.
/// The period's tallies read to zero either way — settled
/// into pay or into owing, never carried twice. The anchor
/// advances by the whole weeks settled, so the remainder of
/// a monthly step's days carries into the next period
/// untouched.
///
/// The settlement's house memorandum (Decision 96) is laid
/// in the tray where the tray and its banks stand: the
/// payroll is house business, and the memorandum is its
/// standing record — the lead from the banks over the
/// itemized fact, in the one memorandum form.
PayrollRecord? settleHousePayroll({
  required GameEngine engine,
  required HouseState house,
  required GameDate today,
  MessageTrayState? tray,
  LineBanks? banks,
  int firmSeed = 0,
}) {
  final int days = today.serialDay - house.lastSettledOn.serialDay;
  final int weeks = days ~/ 7;
  if (weeks <= 0 || house.brokers.isEmpty) {
    return null;
  }
  final BrokerPayRule rule = brokerPayRuleOn(today);
  int available = engine.firmPortfolio.cashCents;
  final List<PayrollLine> lines = <PayrollLine>[];
  int totalPaid = 0;
  for (final StaffBroker broker in house.brokers) {
    final int salaryDue =
        broker.salaryOwedCents + weeks * rule.weeklySalaryCents;
    final int shareDue = broker.shareOwedCents +
        rule.shareOfCents(broker.periodCommissionCents);
    final int salaryPaid = salaryDue < available ? salaryDue : available;
    available -= salaryPaid;
    final int sharePaid = shareDue < available ? shareDue : available;
    available -= sharePaid;
    broker.salaryOwedCents = salaryDue - salaryPaid;
    broker.shareOwedCents = shareDue - sharePaid;
    broker.periodCommissionCents = 0;
    totalPaid += salaryPaid + sharePaid;
    lines.add(
      PayrollLine(
        brokerID: broker.brokerID,
        name: broker.name,
        salaryPaidCents: salaryPaid,
        sharePaidCents: sharePaid,
        salaryOwedCents: broker.salaryOwedCents,
        shareOwedCents: broker.shareOwedCents,
      ),
    );
  }
  if (totalPaid > 0) {
    engine.firmPortfolio.debitCash(totalPaid);
  }
  house.lastSettledOn = house.lastSettledOn.addingDays(weeks * 7);
  final PayrollRecord record = PayrollRecord(
    date: today,
    weeks: weeks,
    lines: lines,
  );
  house.lastPayroll = record;
  if (tray != null && banks != null) {
    addHouseMemorandum(
      tray: tray,
      banks: banks,
      firmSeed: firmSeed,
      id: 'memo-payroll-${today.year}-${today.month}-${today.day}',
      date: today,
      subject: 'The Payroll Settled',
      fact: payrollMemorandumFact(record),
    );
  }
  return record;
}

/// The fact a payroll memorandum carries: the period settled,
/// each broker's drawing in salary and in share, and — where
/// the cash fell short — the owing stated in full, in words
/// and figures, with its two parts named apart.
String payrollMemorandumFact(PayrollRecord record) {
  final List<String> parts = <String>[
    'The payroll of ${record.weeks} '
        '${record.weeks == 1 ? 'week' : 'weeks'} was settled.',
  ];
  for (final PayrollLine line in record.lines) {
    parts.add(
      '${line.name} drew ${formatCents(line.salaryPaidCents)} '
      'in salary and ${formatCents(line.sharePaidCents)} in '
      'commission share.',
    );
  }
  if (record.totalOwedCents > 0) {
    parts.add(
      'The firm\'s cash could not cover the whole of it: '
      '${formatCents(record.totalOwedCents)} stands owing to '
      'the brokers — ${formatCents(record.totalSalaryOwedCents)} '
      'in salary and ${formatCents(record.totalShareOwedCents)} '
      'in commission share — and it stands in the house book '
      'until the cash covers it.',
    );
  }
  return parts.join(' ');
}

/// How the buying of one fixture ended.
enum FixturePurchaseOutcome {
  /// The firm paid the price and the fixture stands in the
  /// office.
  bought,

  /// The firm's cash could not cover the price. Nothing
  /// moved.
  insufficientFunds,

  /// The office already holds the fixture; a fixture is
  /// bought once.
  alreadyOwned,

  /// The fixture's date has not come: a firm of this morning
  /// cannot buy what its era has not made yet.
  notYetAvailable,

  /// A per-seat service stands at every desk the room
  /// holds: the stepped counts are capped by the desks
  /// standing in the room (Decisions 190 and 222). Nothing
  /// moved.
  seatLimitReached,

  /// The firm's net worth has not grown past the tree's
  /// size measure for this node (Decisions 188 and 225).
  /// Nothing moved.
  belowNetWorthGate,

  /// The desk stands in the other form: the workstation
  /// chain and the Bloomberg branch are the desk-system
  /// node's two forms, the choice per chain (Decision
  /// 195), and a taking in one form refuses while the
  /// other form stands. Nothing moved.
  deskFormHeld,
}

/// Whether one catalog entry's named prerequisites stand
/// in the office: the one stepping fixture the catalog
/// names, and the second standing where an entry names
/// two (lib/house_state.dart). The wire's prerequisite is
/// not read here — it stands over a service, not a node,
/// and reads at the wire's own opening (lib/
/// online_channel.dart; Decision 189).
bool fixturePrerequisitesMet(HouseState house, FixtureCatalogEntry entry) {
  if (entry.requiresFixtureID != null &&
      !house.ownsFixture(entry.requiresFixtureID!)) {
    return false;
  }
  if (entry.alsoRequiresFixtureID != null &&
      !house.ownsFixture(entry.alsoRequiresFixtureID!)) {
    return false;
  }
  return true;
}

/// The first of one entry's prerequisites that does not
/// stand in the office, or null where both stand: the
/// entry the node's face names in its words (Decision 202).
FixtureCatalogEntry? fixtureUnmetPrerequisite(
  HouseState house,
  FixtureCatalogEntry entry,
) {
  if (entry.requiresFixtureID != null &&
      !house.ownsFixture(entry.requiresFixtureID!)) {
    return fixtureCatalogEntry(entry.requiresFixtureID!);
  }
  if (entry.alsoRequiresFixtureID != null &&
      !house.ownsFixture(entry.alsoRequiresFixtureID!)) {
    return fixtureCatalogEntry(entry.alsoRequiresFixtureID!);
  }
  return null;
}

/// Whether the firm's net worth stands past one entry's
/// size measure (Decisions 188 and 225): the engine's own
/// net worth on this morning — the firm's cash and its own
/// holdings at the morning's prices — read against the
/// figure the entry carries at the one choice point
/// (kTechTreeNetWorthGateCents). An ungated entry stands
/// past its measure everywhere.
bool fixtureNetWorthMet({
  required GameEngine engine,
  required FixtureCatalogEntry entry,
  required GameDate today,
}) {
  if (entry.netWorthGateCents <= 0) {
    return true;
  }
  return engine.firmPortfolio.netWorthCents(
        pack: engine.pack,
        asOf: today,
      ) >=
      entry.netWorthGateCents;
}

/// The desk form standing against one desk-system taking,
/// or null where the desk stands free for it (Decision
/// 195): a workstation screen taken while a Bloomberg
/// terminal stands, or a Bloomberg terminal taken while a
/// workstation screen stands — the choice is per chain,
/// and the desk stands in one form, as a house's desks in
/// the record stood in one house's chosen form. The
/// returned id names the standing form's first fixture,
/// for the refusal's words; the road back (returnFixture)
/// frees the desk for the other form.
String? deskFormStandingAgainst(HouseState house, FixtureCatalogEntry entry) {
  final bool bloomberg = isBloombergTerminalID(entry.id);
  final bool workstation = entry.id.startsWith('desk-workstation');
  if (!bloomberg && !workstation) {
    return null;
  }
  for (final OwnedFixture fixture in house.fixtures) {
    if (bloomberg && fixture.fixtureID.startsWith('desk-workstation')) {
      return fixture.fixtureID;
    }
    if (workstation && isBloombergTerminalID(fixture.fixtureID)) {
      return fixture.fixtureID;
    }
  }
  return null;
}

/// Buys one fixture at its catalog control (Decision 95):
/// the player's own act, and the only road from the catalog
/// to the office wall. A purchase's price leaves firm cash
/// through the portfolio's standing mutation point; a lease
/// is taken with nothing charged on its morning but a
/// documented activation charge, and its rent settles
/// monthly with the house settlements (settleFixtureLeases).
/// The fixture stands in the house state with its morning
/// and its price, and the taking takes its house memorandum
/// where the tray and its banks stand. On any refusal —
/// already held, not yet of the date, a prerequisite not
/// standing, the desk standing in the other form, the size
/// measure not met, the seat count at the room's desks, or
/// the cash short — nothing moves anywhere.
///
/// The tech tree (0.14.x; Decisions 188 to 229) widens the
/// standing road without moving it: the qualification law
/// reads the date, the prerequisite, and the cash, with the
/// size measure over the large systems (Decision 225); a
/// per-seat service already standing takes one more seat
/// at this same control, to the cap of the desks the room
/// holds (Decisions 190 and 222); and the desk-system node
/// carries its two forms, the choice per chain (Decision
/// 195). A lease's charge that keys by date reads its rate
/// at its own choice point on the morning of the taking —
/// the dial-up connection's repricing and the Bloomberg
/// road alike (lib/house_state.dart).
FixturePurchaseOutcome buyFixture({
  required GameEngine engine,
  required HouseState house,
  required FixtureCatalogEntry entry,
  required GameDate today,
  MessageTrayState? tray,
  LineBanks? banks,
  int firmSeed = 0,
}) {
  final OwnedFixture? held = house.fixtureFor(entry.id);
  if (held != null && !entry.perSeat) {
    return FixturePurchaseOutcome.alreadyOwned;
  }
  if (!entry.availableOn(today)) {
    return FixturePurchaseOutcome.notYetAvailable;
  }
  if (!fixturePrerequisitesMet(house, entry)) {
    // A stepped entry (the workstation's further screens,
    // Decision 141) stands behind the fixture before it:
    // until that one stands in the office, this one is not
    // offered, on the same refusal as a date not yet come.
    return FixturePurchaseOutcome.notYetAvailable;
  }
  if (deskFormStandingAgainst(house, entry) != null) {
    return FixturePurchaseOutcome.deskFormHeld;
  }
  if (!fixtureNetWorthMet(engine: engine, entry: entry, today: today)) {
    return FixturePurchaseOutcome.belowNetWorthGate;
  }
  if (held != null) {
    // A per-seat service already standing takes one more
    // seat at this control (Decisions 190 and 222): the
    // head desk first, then a seat for each broker's desk
    // standing in the room, the count capped by the desks
    // the room holds. Nothing is charged on the morning of
    // the step; the seat's rent settles with the house
    // settlements, at the per-seat figure, once for each
    // seat held.
    if (held.seats >= fixtureSeatCap(house)) {
      return FixturePurchaseOutcome.seatLimitReached;
    }
    final int index = house.fixtures.indexOf(held);
    house.fixtures[index] = OwnedFixture(
      fixtureID: held.fixtureID,
      boughtOn: held.boughtOn,
      pricePaidCents: held.pricePaidCents,
      monthlyLeaseCents: held.monthlyLeaseCents,
      seats: held.seats + 1,
    );
    if (tray != null && banks != null) {
      addHouseMemorandum(
        tray: tray,
        banks: banks,
        firmSeed: firmSeed,
        id: 'memo-fixture-${entry.id}-seat-${held.seats + 1}',
        date: today,
        subject: 'A Fixture for the Office',
        fact: 'The firm took another seat of the '
            '${entry.name}: ${held.seats + 1} seats now '
            'stand, at ${formatCents(entry.monthlyLeaseCents)} '
            'a seat a month, the rent settling with the '
            'house settlements.',
      );
    }
    return FixturePurchaseOutcome.bought;
  }
  if (!entry.isLease && engine.firmPortfolio.cashCents < entry.priceCents) {
    return FixturePurchaseOutcome.insufficientFunds;
  }
  // A lease carrying a documented one-time charge (the
  // connections' setup and activation fees, Decision
  // 151; the second telephone line's putting-in charge,
  // Decision 192) charges it once, on the taking, like a
  // purchase price in miniature: the firm must carry it,
  // and the money moves (Bug Sweep M-8, Dec 19, 2026).
  if (entry.isLease &&
      entry.activationCents > 0 &&
      engine.firmPortfolio.cashCents < entry.activationCents) {
    return FixturePurchaseOutcome.insufficientFunds;
  }
  if (!entry.isLease) {
    engine.firmPortfolio.debitCash(entry.priceCents);
  } else if (entry.activationCents > 0) {
    engine.firmPortfolio.debitCash(entry.activationCents);
  }
  final int leaseCents = entry.id == 'internet-connection'
      ? internetConnectionMonthlyLeaseCentsOn(today)
      : isBloombergTerminalID(entry.id)
      ? bloombergMonthlyLeaseCentsOn(today)
      : entry.monthlyLeaseCents;
  house.fixtures.add(
    OwnedFixture(
      fixtureID: entry.id,
      boughtOn: today,
      pricePaidCents: entry.isLease ? 0 : entry.priceCents,
      monthlyLeaseCents: leaseCents,
    ),
  );
  if (tray != null && banks != null) {
    addHouseMemorandum(
      tray: tray,
      banks: banks,
      firmSeed: firmSeed,
      id: 'memo-fixture-${entry.id}',
      date: today,
      subject: 'A Fixture for the Office',
      fact: entry.isLease
          ? 'The firm took the ${entry.name} on its monthly '
              'lease of ${formatCents(leaseCents)}.'
              '${entry.activationCents > 0 ? ' Its one-time charge of ${formatCents(entry.activationCents)} stands paid this morning.' : ''} '
              'It stands in the office from this morning, and '
              'the rent settles with the house settlements.'
          : 'The firm bought the ${entry.name} for '
              '${formatCents(entry.priceCents)}. It stands in '
              'the office, bought once and owned outright.',
    );
  }
  return FixturePurchaseOutcome.bought;
}

/// How the letting go of one lease ended (Decision 193).
enum FixtureReturnOutcome {
  /// The lease ended: the fixture leaves the office, and
  /// its rent stops from the next month.
  returned,

  /// The office does not hold the fixture.
  notHeld,

  /// The fixture stands owned outright: a purchase is
  /// permanent, and carries no road back.
  notALease,

  /// A later link of the fixture's chain still stands: a
  /// stepped chain unwinds from its end, and that lease
  /// goes first.
  chainBlocked,

  /// The taking stands inside its minimum term: the
  /// Bloomberg branch's two years (Decision 195), the
  /// record's one documented lock-in, inside which the
  /// road back stops.
  termStanding,
}

/// The morning a Bloomberg taking's two-year minimum term
/// ends (Decision 195): the term runs two years from the
/// taking's own morning, and the taking may be let go from
/// that morning on.
GameDate bloombergTermEnd(OwnedFixture fixture) =>
    fixture.boughtOn.addingMonths(24);

/// The held fixture standing behind one lease in its
/// chain, or null where the chain's end has been reached:
/// the fixture whose own entry names this one as its
/// prerequisite, standing in the office still — the link
/// that must go first on the road back (Decision 193).
OwnedFixture? fixtureStandingBehind(HouseState house, String fixtureID) {
  for (final OwnedFixture other in house.fixtures) {
    if (other.fixtureID == fixtureID) {
      continue;
    }
    final FixtureCatalogEntry? otherEntry = fixtureCatalogEntry(
      other.fixtureID,
    );
    if (otherEntry != null &&
        (otherEntry.requiresFixtureID == fixtureID ||
            otherEntry.alsoRequiresFixtureID == fixtureID)) {
      return other;
    }
  }
  return null;
}

/// Lets one lease go (Decision 193, Dec 20, 2026): at a
/// house settlement the firm may end any lease it holds —
/// the rent stops from the next month, the fixture leaves
/// the room, and no month paid stands repaid. A stepped
/// chain unwinds from its end: the fourth screen goes
/// before the third, as it came after it. A per-seat
/// service lets one seat go at a time, and leaves the room
/// when its last seat goes. Purchases are permanent and
/// refuse here entire. The black-box conversion stands
/// outside the ruling: a conversion of a standing service,
/// not a lease the firm took, and the dome does not come
/// back. The letting go takes its house memorandum where
/// the tray and its banks stand, under a dated id, so a
/// service let go and taken again and let go again is
/// noted each time. On any refusal nothing moves anywhere.
FixtureReturnOutcome returnFixture({
  required GameEngine engine,
  required HouseState house,
  required FixtureCatalogEntry entry,
  required GameDate today,
  MessageTrayState? tray,
  LineBanks? banks,
  int firmSeed = 0,
}) {
  final OwnedFixture? held = house.fixtureFor(entry.id);
  if (held == null) {
    return FixtureReturnOutcome.notHeld;
  }
  if (!held.isLease) {
    return FixtureReturnOutcome.notALease;
  }
  if (fixtureStandingBehind(house, entry.id) != null) {
    return FixtureReturnOutcome.chainBlocked;
  }
  if (isBloombergTerminalID(entry.id) && today < bloombergTermEnd(held)) {
    return FixtureReturnOutcome.termStanding;
  }
  final bool seatStep = entry.perSeat && held.seats > 1;
  if (seatStep) {
    final int index = house.fixtures.indexOf(held);
    house.fixtures[index] = OwnedFixture(
      fixtureID: held.fixtureID,
      boughtOn: held.boughtOn,
      pricePaidCents: held.pricePaidCents,
      monthlyLeaseCents: held.monthlyLeaseCents,
      seats: held.seats - 1,
    );
  } else {
    house.fixtures.remove(held);
  }
  if (tray != null && banks != null) {
    addHouseMemorandum(
      tray: tray,
      banks: banks,
      firmSeed: firmSeed,
      id: 'memo-fixture-returned-${entry.id}-${today.year}-'
          '${today.month}-${today.day}',
      date: today,
      subject: 'A Lease Ended',
      fact: seatStep
          ? 'The firm let one seat of the ${entry.name} '
              'go: ${held.seats - 1} ${held.seats - 1 == 1 ? 'seat stands' : 'seats stand'}, '
              'and the rent reads on the seats that stand '
              'from the next month.'
          : 'The firm let the ${entry.name} go: it '
              'leaves the office this morning, its rent '
              'stops from the next month, and no month '
              'paid stands repaid.',
    );
  }
  return FixtureReturnOutcome.returned;
}

/// Converts the firm's ticker service to the black box (the
/// technology study's State 4, from 1930): Western Union's
/// conversion reaches the firm as a lease event, not a
/// purchase — the glass dome leaves, the black box takes its
/// place on the service, and the lease steps up by the
/// documented 5 dollars a month. Nothing is charged on the
/// morning of the conversion; the stepped rent settles with
/// the house settlements like every lease. With the box
/// standing, the tape keeps pace: the crash week's lag
/// belongs to the old machine, and no later day outruns the
/// tape (lib/technology.dart).
FixturePurchaseOutcome convertTickerToBlackBox({
  required GameEngine engine,
  required HouseState house,
  required GameDate today,
  MessageTrayState? tray,
  LineBanks? banks,
  int firmSeed = 0,
}) {
  if (house.tickerForm == TickerForm.blackBox) {
    return FixturePurchaseOutcome.alreadyOwned;
  }
  if (today < kBlackBoxConversionFrom) {
    return FixturePurchaseOutcome.notYetAvailable;
  }
  house.tickerForm = TickerForm.blackBox;
  // The morning stands kept on the household, so a lease
  // settlement whose period straddles it splits the charge
  // at the morning (Bug Sweep N-2, Dec 23, 2026).
  house.tickerConvertedOn = today;
  if (tray != null && banks != null) {
    addHouseMemorandum(
      tray: tray,
      banks: banks,
      firmSeed: firmSeed,
      id: 'memo-ticker-black-box',
      date: today,
      subject: 'The Black Box',
      fact: 'Western Union has converted the firm\'s ticker '
          'service to the black box, the high-speed machine '
          'printing five hundred characters a minute against '
          'the dome\'s two hundred eighty-five. The glass dome '
          'has left the office. The service\'s lease steps up '
          'to ${formatCents(kTickerLeaseBlackBoxCents)} a '
          'month, and settles with the house settlements.',
    );
  }
  return FixturePurchaseOutcome.bought;
}

/// The whole calendar months standing between two mornings:
/// the lease settlement's count — a month stands whole when
/// its anniversary morning has come.
int wholeMonthsBetween(GameDate from, GameDate through) {
  int months = (through.year - from.year) * 12 + (through.month - from.month);
  if (through.day < from.day) {
    months -= 1;
  }
  return months < 0 ? 0 : months;
}

/// The whole months of a lease period standing before a
/// dated rate change: the dial-up connection's repricing
/// split (Decision 151). A period ending at or before the
/// change stands whole before it; a period beginning at
/// or after it stands whole after it; a period the change
/// cuts splits at the change's morning, by the same
/// anniversary count the settlement itself uses.
int _wholeMonthsBeforeCut(GameDate from, GameDate through, GameDate cut) {
  if (through.compareTo(cut) <= 0) {
    return wholeMonthsBetween(from, through);
  }
  if (from.compareTo(cut) >= 0) {
    return 0;
  }
  return wholeMonthsBetween(from, cut);
}

/// The dated rate points standing over one leased fixture's
/// charge: the mornings at which the charge keys to a new
/// figure, with the figure it keys to — the dial-up
/// connection's one documented repricing (Decision 151) and
/// the Bloomberg terminal's documented road (Decision 195),
/// each read at its one choice point in lib/house_state.dart.
/// Every other lease stands at its stored rate entire, and
/// its list is empty.
List<(GameDate, int)> _leaseRateCuts(String fixtureID) {
  if (fixtureID == 'internet-connection') {
    return <(GameDate, int)>[
      (kInternetConnectionRepricedFrom, kInternetConnectionRepricedMonthlyCents),
    ];
  }
  if (isBloombergTerminalID(fixtureID)) {
    return <(GameDate, int)>[
      for (final BloombergRatePoint point in kBloombergRateSeries.skip(1))
        (point.from, point.monthlyLeaseCents),
    ];
  }
  return const <(GameDate, int)>[];
}

/// The rate one keyed fixture stands at before its first
/// cut: the dial-up connection's 19 dollars and 95 cents,
/// and the Bloomberg road's first point of 1,600 dollars —
/// the rates their choice points open with, whatever rate
/// the taking stored.
int _leaseBaseRateCents(OwnedFixture fixture) {
  if (fixture.fixtureID == 'internet-connection') {
    return 1995;
  }
  if (isBloombergTerminalID(fixture.fixtureID)) {
    return kBloombergRateSeries.first.monthlyLeaseCents;
  }
  return fixture.monthlyLeaseCents;
}

/// The segments of one leased fixture's settlement period:
/// the whole months standing at each rate the period
/// covers, in the order the rates stood. An unkeyed lease
/// stands in one segment at its stored rate; a keyed lease
/// splits at every cut the period crosses, by the same
/// anniversary count the settlement itself uses
/// (_wholeMonthsBeforeCut walked across the cuts in order).
List<(int, int)> _leaseRateSegments({
  required OwnedFixture fixture,
  required GameDate from,
  required GameDate through,
  required int heldMonths,
}) {
  final List<(GameDate, int)> cuts = _leaseRateCuts(fixture.fixtureID);
  if (cuts.isEmpty) {
    return <(int, int)>[(heldMonths, fixture.monthlyLeaseCents)];
  }
  final List<(int, int)> segments = <(int, int)>[];
  int rate = _leaseBaseRateCents(fixture);
  int counted = 0;
  for (final (GameDate cut, int rateAfter) in cuts) {
    final int before = _wholeMonthsBeforeCut(from, through, cut);
    if (before > counted) {
      segments.add((before - counted, rate));
      counted = before;
    }
    rate = rateAfter;
  }
  if (heldMonths > counted) {
    segments.add((heldMonths - counted, rate));
  }
  return segments;
}

/// One leased fixture's charge for the months a settlement
/// covers: each segment's months at its rate, and the whole
/// read once for each seat of a per-seat service (Decisions
/// 190 and 222) — the standing per-fixture charge is the
/// per-seat figure, and the seats stand on the holding.
int _fixtureLeaseChargeCents({
  required OwnedFixture fixture,
  required GameDate from,
  required GameDate through,
  required int heldMonths,
}) {
  int total = 0;
  for (final (int months, int rate) in _leaseRateSegments(
    fixture: fixture,
    from: from,
    through: through,
    heldMonths: heldMonths,
  )) {
    total += months * rate;
  }
  return total * fixture.seats;
}

/// One leased fixture's settlement line: the standing form
/// for an unkeyed lease, both rates stated with the months
/// each one carried where a keyed period straddles a cut,
/// and the seat count stated where a per-seat service
/// stands at more than one seat.
String _fixtureLeaseLine({
  required OwnedFixture fixture,
  required String name,
  required GameDate from,
  required GameDate through,
  required int heldMonths,
  required int charge,
}) {
  final List<(int, int)> segments = _leaseRateSegments(
    fixture: fixture,
    from: from,
    through: through,
    heldMonths: heldMonths,
  );
  final StringBuffer out = StringBuffer('The $name, ');
  for (int i = 0; i < segments.length; i++) {
    final (int months, int rate) = segments[i];
    if (i > 0) {
      out.write(' and ');
    }
    out.write(
      '${months == 1 ? 'one month' : '$months months'} '
      'at ${formatCents(rate)} a month',
    );
  }
  if (fixture.seats > 1) {
    out.write(' for each of ${fixture.seats} seats');
  }
  out.write(': ${formatCents(charge)}.');
  return out.toString();
}

/// One settlement of the fixture leases: the months it
/// covered, what the rent charged, what the cash paid, and
/// the itemized lines the memorandum carries — the ticker
/// service first, then each leased fixture the office holds.
class LeaseSettlement {
  const LeaseSettlement({
    required this.date,
    required this.months,
    required this.chargedCents,
    required this.paidCents,
    required this.lines,
    this.cutOffNames = const <String>[],
  });

  /// The morning of the step that settled the leases.
  final GameDate date;

  /// The whole months the settlement covered.
  final int months;

  /// All the rent the settlement charged, in cents,
  /// including any owing it carried in.
  final int chargedCents;

  /// What the firm's cash paid of it, in cents.
  final int paidCents;

  /// The settlement's itemization, one line per rent: the
  /// charge each lease stood for the months covered.
  final List<String> lines;

  /// The leased fixtures the cut-off ended at this
  /// settlement (Decision 194), named in the order they
  /// stood in the office: empty at every settlement but
  /// the one whose unpaid run reached its close.
  final List<String> cutOffNames;
}

/// The stated run of unpaid settlements after which an
/// unpaid recurring charge's services are cut off
/// (Decision 194, Dec 20, 2026): three consecutive lease
/// settlements closing with rent still standing owing. No
/// run of months stands in any source read; the figure
/// stands here, at this one choice point, under its
/// TUNING label in the design record — the build's set
/// point, carried as such and never dressed as record.
const int kFixtureLeaseCutOffRun = 3;

/// Settles the fixture leases for the whole months standing
/// between the household's lease anchor and [today], and
/// returns the settlement's record — or null where no whole
/// month has turned since the anchor, the common case on a
/// weekly step. The rents that settle: the ticker service at
/// the rate of its standing form, from the household's
/// opening; and each leased fixture the office holds, from
/// the morning it was taken — a lease is charged for each
/// whole month the firm has held it, and no month is charged
/// twice or skipped: the anchor advances by the whole months
/// settled, exactly as the payroll's anchor does. The
/// ticker's own charge splits at the black-box conversion
/// morning where a period straddles it (Bug Sweep N-2,
/// Dec 23, 2026).
///
/// The settlement runs after the payroll in the turn's
/// chain (the era's own order: wages before rent), pays what
/// the firm's cash covers, and leaves the remainder standing
/// as lease owing on the household — stated in the
/// settlement's memorandum, and paid first at the next
/// settlement. A run of settlements closing with rent still
/// owing ends the firm's taken leases at the stated run's
/// close (Decision 194; the cut-off above). Its house memorandum is laid in the tray
/// where the tray and its banks stand, in the one memorandum
/// form, and only where a rent actually settled: a turn that
/// charges nothing lays nothing.
LeaseSettlement? settleFixtureLeases({
  required GameEngine engine,
  required HouseState house,
  required GameDate today,
  MessageTrayState? tray,
  LineBanks? banks,
  int firmSeed = 0,
}) {
  final GameDate anchor = house.lastLeaseSettledOn ?? house.openedOn;
  final int months = wholeMonthsBetween(anchor, today);
  if (months <= 0) {
    // The anchor seats at its first sight even where nothing
    // falls due, so a household seated late charges no lease
    // behind itself.
    house.lastLeaseSettledOn = anchor;
    return null;
  }
  final List<String> lines = <String>[];
  int charged = house.leaseOwedCents;
  if (house.leaseOwedCents > 0) {
    lines.add(
      'Rent of ${formatCents(house.leaseOwedCents)} stood '
      'owing from the last settlement.',
    );
  }
  // The ticker service charges at the rate of the form
  // standing through the period: a period straddling the
  // black-box conversion splits at the conversion morning,
  // on the keyed leases' segment pattern — the whole months
  // before it at the dome's rate, the months from it at the
  // box's (Bug Sweep N-2, Dec 23, 2026). A household whose
  // book keeps no conversion morning charges the period at
  // its standing form's rate entire.
  final GameDate? tickerConvertedOn = house.tickerConvertedOn;
  final List<(int, int)> tickerSegments = <(int, int)>[];
  if (tickerConvertedOn == null) {
    tickerSegments.add((months, tickerMonthlyLeaseCents(house)));
  } else {
    final int before = _wholeMonthsBeforeCut(anchor, today, tickerConvertedOn);
    if (before > 0) {
      tickerSegments.add((before, kTickerLeaseGlassDomeCents));
    }
    if (months - before > 0) {
      tickerSegments.add((months - before, kTickerLeaseBlackBoxCents));
    }
  }
  int tickerCharge = 0;
  for (final (int segmentMonths, int rate) in tickerSegments) {
    tickerCharge += segmentMonths * rate;
  }
  charged += tickerCharge;
  final StringBuffer tickerLine = StringBuffer('The ticker service, ');
  for (int i = 0; i < tickerSegments.length; i++) {
    final (int segmentMonths, int rate) = tickerSegments[i];
    if (i > 0) {
      tickerLine.write(' and ');
    }
    tickerLine.write(
      '${segmentMonths == 1 ? 'one month' : '$segmentMonths months'} '
      'at ${formatCents(rate)} a month',
    );
  }
  tickerLine.write(': ${formatCents(tickerCharge)}.');
  lines.add(tickerLine.toString());
  for (final OwnedFixture fixture in house.fixtures) {
    if (!fixture.isLease) {
      continue;
    }
    final GameDate from =
        fixture.boughtOn > anchor ? fixture.boughtOn : anchor;
    final int heldMonths = wholeMonthsBetween(from, today);
    if (heldMonths <= 0) {
      continue;
    }
    final int charge = _fixtureLeaseChargeCents(
      fixture: fixture,
      from: from,
      through: today,
      heldMonths: heldMonths,
    );
    charged += charge;
    final FixtureCatalogEntry? entry = fixtureCatalogEntry(fixture.fixtureID);
    lines.add(
      _fixtureLeaseLine(
        fixture: fixture,
        name: entry?.name ?? fixture.fixtureID,
        from: from,
        through: today,
        heldMonths: heldMonths,
        charge: charge,
      ),
    );
  }
  int paid = 0;
  if (charged > 0) {
    final int available = engine.firmPortfolio.cashCents;
    paid = charged < available ? charged : available;
    if (paid > 0) {
      engine.firmPortfolio.debitCash(paid);
    }
  }
  house.leaseOwedCents = charged - paid;
  house.lastLeaseSettledOn = anchor.addingMonths(months);
  // The cut-off (Decision 194): a settlement that closes
  // with rent still owing lengthens the unpaid run, and a
  // settlement that closes clear reads the run back to
  // nothing. At the stated run's close the firm's taken
  // leases end — the services cut off, the fixtures leaving
  // the office on the road back's own terms, no month paid
  // repaid — and the owing sum stands entire, still paid
  // first at the next settlement after the payroll. The
  // ticker service stands outside the cut-off: it is every
  // firm's standing service from its founding, never a
  // lease the firm took at a control, and its rent is the
  // charge the owing rides on. The run reads to nothing
  // behind the cut, so a firm that takes leases again
  // starts its run fresh.
  final List<String> cutOffNames = <String>[];
  if (house.leaseOwedCents > 0) {
    house.leaseUnpaidRun += 1;
  } else {
    house.leaseUnpaidRun = 0;
  }
  if (house.leaseUnpaidRun >= kFixtureLeaseCutOffRun) {
    house.leaseUnpaidRun = 0;
    for (final OwnedFixture fixture in List<OwnedFixture>.of(
      house.fixtures,
    )) {
      if (fixture.isLease) {
        cutOffNames.add(
          fixtureCatalogEntry(fixture.fixtureID)?.name ?? fixture.fixtureID,
        );
        house.fixtures.remove(fixture);
      }
    }
    if (cutOffNames.isNotEmpty) {
      lines.add(
        'The run of unpaid settlements reached its close: '
        'the leased services stand cut off — '
        '${cutOffNames.join(', ')} — and the owing stands '
        'entire in the house book.',
      );
    }
  }
  final LeaseSettlement record = LeaseSettlement(
    date: today,
    months: months,
    chargedCents: charged,
    paidCents: paid,
    lines: lines,
    cutOffNames: cutOffNames,
  );
  if (tray != null && banks != null && charged > 0) {
    final List<String> parts = <String>[
      'The fixture leases of ${months == 1 ? 'one month' : '$months months'} '
          'were settled.',
      ...lines,
      'The firm paid ${formatCents(paid)} of the rent.',
    ];
    if (house.leaseOwedCents > 0) {
      parts.add(
        'The firm\'s cash could not cover the whole of it: '
        '${formatCents(house.leaseOwedCents)} stands owing on '
        'the leases, and it stands in the house book until '
        'the cash covers it.',
      );
    }
    addHouseMemorandum(
      tray: tray,
      banks: banks,
      firmSeed: firmSeed,
      id: 'memo-leases-${today.year}-${today.month}-${today.day}',
      date: today,
      subject: 'The Fixture Leases Settled',
      fact: parts.join(' '),
    );
  }
  return record;
}

/// The office's Ticker Service line (the technology pass):
/// the machine the service stands in and the lease it
/// stands on — the firm's oldest standing charge, stated
/// with the firm's money.
String tickerServiceOfficeLine(HouseState house) {
  final String form = house.tickerForm == TickerForm.blackBox
      ? 'the black box'
      : 'the glass-dome ticker';
  final StringBuffer out = StringBuffer()
    ..write(
      'The ticker service stands in $form, on its lease of '
      '${formatCents(tickerMonthlyLeaseCents(house))} a month.',
    );
  if (house.leaseOwedCents > 0) {
    out.write(
      ' ${formatCents(house.leaseOwedCents)} of rent stands '
      'owing on the leases.',
    );
  }
  return out.toString();
}

/// The office's Broker Pay line (Decision 93): the staff on
/// the books, the pay terms in words and figures, the last
/// payday's drawing where one has settled, and the owing
/// stated while any of it stands — the firm's cost of its
/// brokers, standing where the firm's money is shown.
String brokerPayOfficeLine(HouseState house, GameDate today) {
  final BrokerPayRule rule = brokerPayRuleOn(today);
  final int count = house.brokers.length;
  final StringBuffer out = StringBuffer()
    ..write(
      '$count ${count == 1 ? 'broker' : 'brokers'} on staff. '
      'Salary ${formatCents(rule.weeklySalaryCents)} a week '
      'for each broker, and ${payShareWords(rule)} of the '
      'commissions on the book each one serves.',
    );
  final PayrollRecord? last = house.lastPayroll;
  if (last == null) {
    out.write(' No payday has settled yet.');
  } else {
    out.write(
      ' The last payday, ${formatFullDate(last.date)}, paid '
      '${formatCents(last.totalPaidCents)}.',
    );
  }
  if (house.totalOwedCents > 0) {
    out.write(
      ' ${formatCents(house.totalOwedCents)} stands owing '
      'to the brokers.',
    );
  }
  return out.toString();
}

/// The office's Office Fixtures line (Decision 95): what the
/// office holds, named in full, or the plain none where it
/// holds nothing yet. The ticker service stands apart from
/// this line: it is the service every firm holds from its
/// founding, and it carries its own office line
/// (tickerServiceOfficeLine).
String officeFixturesOfficeLine(HouseState house) {
  if (house.fixtures.isEmpty) {
    return 'None yet.';
  }
  return <String>[
    for (final OwnedFixture fixture in house.fixtures)
      fixtureCatalogEntry(fixture.fixtureID)?.name ?? fixture.fixtureID,
  ].join(', ');
}

/// One held fixture's standing, in the catalog page's words:
/// a purchase with its morning and price, or a lease with
/// its morning and its monthly rent — a per-seat service
/// with its seat count, and a Bloomberg terminal with the
/// documented road its charge keys along.
String fixtureStandingLine(OwnedFixture fixture) {
  final String name =
      fixtureCatalogEntry(fixture.fixtureID)?.name ?? fixture.fixtureID;
  if (fixture.isLease) {
    if (fixture.fixtureID == 'internet-connection') {
      return '$name — held on its lease since '
          '${formatFullDate(fixture.boughtOn)}, at '
          '${formatCents(1995)} a month to June 2001 and '
          '${formatCents(kInternetConnectionRepricedMonthlyCents)} a '
          'month from that morning.';
    }
    if (isBloombergTerminalID(fixture.fixtureID)) {
      final List<String> road = <String>[
        for (final BloombergRatePoint point in kBloombergRateSeries)
          '${formatCents(point.monthlyLeaseCents)} a month from '
              '${point.from.year}',
      ];
      final String roadText = road.length > 1
          ? '${road.sublist(0, road.length - 1).join(', ')}, and '
              '${road.last}'
          : road.first;
      return '$name — held on its lease since '
          '${formatFullDate(fixture.boughtOn)}, on the '
          'vendor\u2019s documented road: $roadText.';
    }
    if (fixture.seats > 1) {
      return '$name — held on its lease of '
          '${formatCents(fixture.monthlyLeaseCents)} a seat '
          'a month since ${formatFullDate(fixture.boughtOn)}, '
          'at ${fixture.seats} seats.';
    }
    return '$name — held on its lease of '
        '${formatCents(fixture.monthlyLeaseCents)} a month since '
        '${formatFullDate(fixture.boughtOn)}.';
  }
  return '$name — bought ${formatFullDate(fixture.boughtOn)} '
      'for ${formatCents(fixture.pricePaidCents)}.';
}

// ---------------------------------------------------------------------------
// The fixture catalog page: the era's fixtures at their
// researched prices, the office's holdings at its head, and
// the buying at each entry's own control. The page manages
// the firm, so it carries the shared Advance control as part
// of its furniture (Decision 82), and a step taken here
// settles the payroll like a step taken anywhere.
// ---------------------------------------------------------------------------

/// One family of the tech tree (Decision 191): its plaque's
/// name, the note its head carries where the family has
/// one, and its nodes in their standing order — chains in
/// their stepping order, parallels in the order the record
/// seats them. The drawn order is the second telling of an
/// order the nodes' own words state first (Decision 202),
/// and the page's focus order follows this order entire.
class TechTreeFamily {
  const TechTreeFamily(this.name, this.nodeIDs, {this.note});

  /// The family's name, in Title Case, as its heading reads.
  final String name;

  /// The family's standing note, stated at its head, or
  /// null where the family carries none.
  final String? note;

  /// The family's catalog entries, in standing order. Two
  /// places on the tree stand outside the catalog and head
  /// their families on this page: the ticker service and
  /// its conversion, at the Ticker Chain's own panel; and
  /// the firm wire, a service node of its own kind at the
  /// head of the Wire and the Website.
  final List<String> nodeIDs;
}

/// The tree's families, in the order the page draws them:
/// the panels of Mockup 49 v7, widened by the families the
/// walk seated beyond the drawing's morning — the message
/// family, the routing line, the back office, the standing
/// guard, and the reading machine standing in its own
/// place. Every catalog entry stands in exactly one family.
const List<TechTreeFamily> kTechTreeFamilies = <TechTreeFamily>[
  TechTreeFamily('The Ticker Chain', <String>[
    'trans-lux',
    'dow-jones-broad-tape',
  ]),
  TechTreeFamily(
    'The Board Family',
    <String>['teleregister-board', 'board-enlargement'],
    note:
        'The hand-kept quotations board stands in the room '
        'from the founding morning, chalking the '
        'firm\u2019s own names only — holdings first, '
        'then watched names — twelve at a time as it '
        'stands, fourteen enlarged.',
  ),
  TechTreeFamily('The Room Fixtures', <String>[
    'radio-console',
    'radio-tabletop-face',
    'radio-desktop-face',
    'television-console',
    'television-color-face',
    'television-market-programming',
    'ibm-selectric',
    'fax-machine',
  ]),
  TechTreeFamily(
    'The Bookkeeping Machines',
    <String>[
      'burroughs-class-8',
      'burroughs-class-9',
      'burroughs-class-7',
      'burroughs-classes-20-30',
      'burroughs-class-10',
    ],
    note:
        'Five machines for five kinds of work, standing '
        'as parallel stablemates: no machine stands '
        'behind another (Decision 197).',
  ),
  TechTreeFamily(
    'The Telephone Family',
    <String>[
      'second-telephone-line',
      'pbx-trunk',
      'trading-turrets',
      'recorded-telephone-lines',
    ],
    note:
        'One telephone line stands in the room from the '
        'founding morning; the family\u2019s takings '
        'stand beside it, none behind another.',
  ),
  TechTreeFamily('The Message Family', <String>[
    'twx',
    'electronic-mail',
  ]),
  TechTreeFamily(
    'The Desk Screens',
    <String>[
      'trans-video',
      'quotron-desk-unit',
      'desk-workstation',
      'desk-workstation-second',
      'desk-workstation-third',
      'desk-workstation-fourth',
      'bloomberg-terminal',
      'bloomberg-terminal-second',
      'bloomberg-terminal-third',
      'bloomberg-terminal-fourth',
    ],
    note:
        'The desk stands in one form: the workstation '
        'chain, or the Bloomberg branch beside it — '
        'the choice per chain and not per screen '
        '(Decision 195). A taking in one form refuses '
        'while the other form stands; let a '
        'form\u2019s leases go to take the other.',
  ),
  TechTreeFamily('The Reading Machine', <String>['reading-machine']),
  TechTreeFamily('The Routing Line', <String>[
    'private-wire',
    'instinet',
    'dot-superdot',
    'fix-connectivity',
    'order-management-system',
    'algorithmic-trading',
    'co-location',
  ]),
  TechTreeFamily(
    'The Connections',
    <String>['internet-connection', 't1-line', 'broadband-connection'],
    note:
        'The three connections stand parallel, with no '
        'lock-out among them: the wire and the '
        'office\u2019s data run over whichever '
        'connection the house holds (Decisions 196 and '
        '228).',
  ),
  TechTreeFamily('The Wire and the Website', <String>[
    'firm-website',
    'client-portal',
    'social-media-presence',
    'research-distribution',
    'client-relationship-system',
    'blackberry',
  ]),
  TechTreeFamily('The Back Office', <String>[
    'firm-computer',
    'back-office-processing',
    'worm-email-archive',
    'cloud',
  ]),
  TechTreeFamily('The Standing Guard', <String>['cybersecurity']),
];

/// The Supply Catalog page (Decision 95; the page's name
/// ruled at Decision 230, Dec 20, 2026), opened from the
/// office's plaque: what the office holds, and — standing
/// as the tech tree (Decision 191) — the office's
/// technology drawn in its families and chains, every node
/// stated whole, named, described and priced, before its
/// date as after it (Decision 229), with the taking plaque
/// where a node stands open and its standing stated in
/// words where it does not.
class FixturesPage extends StatefulWidget {
  const FixturesPage({super.key, required this.session});

  final FirmSession session;

  @override
  State<FixturesPage> createState() => _FixturesPageState();
}

class _FixturesPageState extends State<FixturesPage> {
  FirmSession get _session => widget.session;
  GameEngine get _engine => _session.engine;
  GameDate get _today => _engine.clock.currentDate;

  /// The line banks, for the memoranda the buying makes: a
  /// load that fails leaves the buying memorandum unmade and
  /// the buying itself untouched — the founding gate is where
  /// a banks failure is stated.
  LineBanks? _banks;

  /// The last buying's outcome, stated on the page in plain
  /// words until the next one.
  String? _notice;

  @override
  void initState() {
    super.initState();
    loadLineBanks().then(
      (LineBanks banks) {
        if (mounted) {
          setState(() {
            _banks = banks;
          });
        }
      },
      onError: (Object _) {},
    );
  }

  /// Takes the corporate form (Decision 116): the house
  /// incorporates on this morning, a private corporation
  /// with no public stock, and its later settlements run
  /// against the corporation's own capital and assets.
  void _incorporate() {
    final BankruptcyState? record = _session.bankruptcy;
    if (record == null ||
        !incorporationOfferStanding(record, _today)) {
      return;
    }
    record.incorporatedOn = _today;
    _notice = 'The house stands incorporated from '
        '${formatFullDate(_today)}: a private corporation, '
        'its settlements to run against its own capital and '
        'assets from this morning on.';
    unawaited(_session.saveNow());
    if (mounted) {
      setState(() {});
    }
  }

  /// Takes the corporate form in its PUBLIC form at the
  /// same taking (Decision 126): a house still in
  /// partnership in or after 1970 meets the widened election
  /// as it stands when it incorporates, the public form
  /// offered beside the private — so this taking
  /// incorporates the house and seats its offering on the
  /// venture book on the same morning.
  void _incorporatePublic() {
    final BankruptcyState? record = _session.bankruptcy;
    if (record == null ||
        !incorporationOfferStanding(record, _today) ||
        _today.compareTo(kPublicFormOfferFrom) < 0) {
      return;
    }
    record.incorporatedOn = _today;
    _runPublicOffering(record);
    if (mounted) {
      setState(() {});
    }
  }

  /// Takes the public form on a house already incorporated
  /// (Decision 126): the offering runs on the venture
  /// desk's forms turned inward — a dated offer, a stated
  /// share of the house sold, the proceeds split by kind —
  /// with every figure TUNING, as the state file labels
  /// them: the primary part enters the firm's capital at
  /// the offering's closing, and the secondary part goes
  /// to the selling owners and never touches the house.
  void _goPublic() {
    final BankruptcyState? record = _session.bankruptcy;
    if (record == null || !publicFormOfferStanding(record, _today)) {
      return;
    }
    _runPublicOffering(record);
    if (mounted) {
      setState(() {});
    }
  }

  /// Declines the public form (Decision 126): the house
  /// holds the private form it elected, and the widened
  /// election does not stand again.
  void _declinePublicForm() {
    final BankruptcyState? record = _session.bankruptcy;
    if (record == null || !publicFormOfferStanding(record, _today)) {
      return;
    }
    record.publicFormDeclined = true;
    _notice = 'The house holds its private form: its stock '
        'stands with its own members, and no share is '
        'offered to the public.';
    unawaited(_session.saveNow());
    if (mounted) {
      setState(() {});
    }
  }

  /// Runs the house's own public offering (Decision 126;
  /// the staged build, Dec 16, 2026): the house's standing
  /// value on this morning — its cash and its own holdings
  /// at the morning's prices — carries the TUNING offering
  /// figures of lib/bankruptcy_state.dart, and the offering
  /// is seated on the venture book as a staged record in
  /// the firm's own name: no money moves on this morning.
  /// The primary proceeds land at the offering's closing
  /// through the venture roads, as permanent capital; the
  /// secondary part goes to the selling owners and never
  /// touches the house. The offering's figures stand in
  /// the bankruptcy record beside the form it widened.
  void _runPublicOffering(BankruptcyState record) {
    final int houseValue = _engine.firmPortfolio.netWorthCents(
      pack: _engine.pack,
      asOf: _today,
    );
    final int proceeds = publicOfferingProceedsCents(houseValue);
    final int primary = publicOfferingPrimaryCents(proceeds);
    record.publicFormOn = _today;
    record.offeringProceedsCents = proceeds;
    record.offeringPrimaryCents = primary;
    record.offeringStaged = true;
    final VentureBookState? book = _session.ventures;
    if (book != null) {
      seatOwnOfferingOnBook(
        book: book,
        firmName: _session.firmName,
        takenOn: _today,
        proceedsCents: proceeds,
        primaryCents: primary,
      );
    }
    _notice = proceeds > 0
        ? 'The house stands in the public form from '
            '${formatFullDate(_today)}: its offering of '
            '${formatCents(proceeds)} stands on the venture '
            'book in the house\u2019s own name, to close on '
            '${formatFullDate(ownOfferingClosingDate(_today))}, '
            'when ${formatCents(primary)} of new capital '
            'enters the firm and the rest goes to the '
            'selling owners. Its later settlements run '
            'against the corporation alone, as a private '
            'corporation\u2019s do.'
        : 'The house stands in the public form from '
            '${formatFullDate(_today)}: its offering raised '
            'nothing on the house\u2019s standing this '
            'morning, and no record of it stands on the '
            'venture book. Its later settlements run '
            'against the corporation alone, as a private '
            'corporation\u2019s do.';
    unawaited(_session.saveNow());
  }

  /// The standing line of a house in the public form
  /// (Decision 126; the staged build, Dec 16, 2026): while
  /// the offering's closing still stands ahead on the
  /// venture book, the line states the offering as it
  /// stands — its sum on the book, its closing morning,
  /// and the new capital still to land; once the closing
  /// has landed, the line states the offering as settled.
  /// A house whose offering raised nothing carries no
  /// holding, and its line states the raising as it stood.
  String _publicFormStandingLine(BankruptcyState record) {
    final VentureHolding? holding = _session.ventures?.holdingFor(
      kOwnOfferingRecordID,
    );
    if (holding != null && holding.stagesLanded == 0) {
      return 'The house stands in the public form from '
          '${formatFullDate(record.publicFormOn!)}: its '
          'offering of '
          '${formatCents(record.offeringProceedsCents)} '
          'stands on the venture book, to close on '
          '${formatFullDate(ownOfferingClosingDate(record.publicFormOn!))}, '
          'when ${formatCents(record.offeringPrimaryCents)} '
          'of new capital enters the firm and the rest goes '
          'to the selling owners. Its settlements run '
          'against the corporation alone.';
    }
    return 'The house stands in the public form from '
        '${formatFullDate(record.publicFormOn!)}: '
        'its offering raised '
        '${formatCents(record.offeringProceedsCents)}, '
        'of which '
        '${formatCents(record.offeringPrimaryCents)} '
        'stands as new capital in the firm, and its '
        'settlements run against the corporation '
        'alone.';
  }

  /// Takes or returns the alternative net capital standard
  /// (Decision 134): from September 1, 1975 the house may
  /// stand under Rule 15c3-1's alternative standard in
  /// place of the basic method's ratio, and may return to
  /// the basic method the same way, at this seat.
  void _toggleAlternativeStandard() {
    final BankruptcyState? record = _session.bankruptcy;
    if (record == null || !capitalTestRekeyedApplies(_today)) {
      return;
    }
    record.alternativeStandardElected =
        !record.alternativeStandardElected;
    _notice = record.alternativeStandardElected
        ? 'The house stands under the alternative net '
            'capital standard from this morning: the '
            'greater of \$100,000 or the standing '
            'percentage of its aggregate debit items, in '
            'place of the ratio.'
        : 'The house stands under the basic method from '
            'this morning: aggregate indebtedness within '
            'the standing percent of net capital, and the '
            '\$25,000 floor.';
    unawaited(_session.saveNow());
    if (mounted) {
      setState(() {});
    }
  }

  /// The capital standard's place on this page (Decision
  /// 134): from September 1, 1975, the election between
  /// Rule 15c3-1's basic method and its alternative
  /// standard, in plain words with the one plaque. Nothing
  /// stands here before the rekeying morning.
  List<Widget> _capitalStandardPanel() {
    final BankruptcyState? record = _session.bankruptcy;
    if (record == null || !capitalTestRekeyedApplies(_today)) {
      return const <Widget>[];
    }
    return <Widget>[
      _sectionHeading('The Capital Standard'),
      const SizedBox(height: 10),
      Text(
        record.alternativeStandardElected
            ? 'The house stands under the alternative '
                'standard of Rule 15c3-1: its net capital '
                'must stand at the greater of \$100,000 or '
                'the standing percentage of its aggregate '
                'debit items — four percent of them, the '
                'percentage lowering to two in 1982. The '
                'game reads aggregate debit items as the '
                'house\u2019s aggregate indebtedness, the '
                'mapping stated as the desk\u2019s tuning, '
                'the game\u2019s book carrying no customer '
                'debit ledger of the rule\u2019s own kind.'
            : 'The house stands under the basic method of '
                'Rule 15c3-1: aggregate indebtedness within '
                '1,500 percent of net capital — 800 percent '
                'in a house\u2019s first twelve months — and '
                'a net capital floor of \$25,000 under '
                'every house. The rule also carries an '
                'alternative standard: net capital at the '
                'greater of \$100,000 or the standing '
                'percentage of aggregate debit items, which '
                'the game reads as the house\u2019s aggregate '
                'indebtedness, the mapping stated as the '
                'desk\u2019s tuning.',
        style: brandSerif(fontSize: 16, color: kInkBrown, height: 1.5),
      ),
      const SizedBox(height: 14),
      Wrap(
        spacing: 12,
        runSpacing: 10,
        children: <Widget>[
          DeskPlaque(
            label: record.alternativeStandardElected
                ? 'Return to the Basic Method'
                : 'Elect the Alternative Standard',
            width: 300,
            onPressed: _toggleAlternativeStandard,
          ),
        ],
      ),
      const SizedBox(height: 26),
    ];
  }

  /// Declines the corporate form (Decision 116): the
  /// partnership form stands for the rest of the era, and
  /// the election does not stand again.
  void _declineIncorporation() {
    final BankruptcyState? record = _session.bankruptcy;
    if (record == null ||
        !incorporationOfferStanding(record, _today)) {
      return;
    }
    record.incorporationDeclined = true;
    _notice = 'The house remains a partnership: the '
        'partners\u2019 liability stands unlimited, as it has '
        'since the founding.';
    unawaited(_session.saveNow());
    if (mounted) {
      setState(() {});
    }
  }

  /// The corporate form's place on this page (Decision
  /// 116): the election, while it stands open — the form's
  /// terms in plain words and the two plaques — and the
  /// standing line after it is taken or declined. Nothing
  /// stands here before the offer morning of June 27, 1953.
  List<Widget> _incorporationPanel() {
    final BankruptcyState? record = _session.bankruptcy;
    if (record == null) {
      return const <Widget>[];
    }
    if (incorporationOfferStanding(record, _today)) {
      return <Widget>[
        _sectionHeading('The Corporate Form'),
        const SizedBox(height: 10),
        Text(
          _today.compareTo(kPublicFormOfferFrom) >= 0
              ? 'Since June of 1953 the Exchange admits '
                  'corporations as member firms, and since '
                  '1970 it admits publicly held corporations '
                  'as well: this house may take the form in '
                  'either of its kinds. As a private '
                  'corporation, control is held by the '
                  'house\u2019s own members, its capital locked '
                  'against withdrawal without the '
                  'Exchange\u2019s approval, and no stock '
                  'stands with the public. As a public '
                  'corporation, the house sells a share of '
                  'its own stock to the public — outside '
                  'stockholders beside the dynasty\u2019s '
                  'block, permanent capital raised in the '
                  'market, and a public mark on the house '
                  'itself — on the offering terms stated at '
                  'the plaque, every figure of them the '
                  'desk\u2019s tuning, as the record carries '
                  'no figure for this house. In either kind, '
                  'if the house incorporates, its later '
                  'settlements run against the '
                  'corporation\u2019s own capital and assets '
                  'and stop there: the dynasty\u2019s wealth '
                  'outside the firm is no longer the '
                  'backstop, and a judged corporation is '
                  'wound up at its settlement rather than '
                  'carried on. If the house declines, the '
                  'partnership form and its unlimited '
                  'liability stand for the rest of the era.'
              : 'Since June of this year the Exchange admits '
                  'corporations as member firms, and this house may '
                  'take the form: a private corporation, control held '
                  'by the house\u2019s own members, its capital locked '
                  'against withdrawal without the Exchange\u2019s '
                  'approval, and no public stock — public ownership '
                  'is not the era\u2019s to offer. If the house '
                  'incorporates, its later settlements run against '
                  'the corporation\u2019s own capital and assets and '
                  'stop there: the dynasty\u2019s wealth outside the '
                  'firm is no longer the backstop, and a judged '
                  'corporation is wound up at its settlement rather '
                  'than carried on. If the house declines, the '
                  'partnership form and its unlimited liability '
                  'stand for the rest of the era.',
          style: brandSerif(fontSize: 16, color: kInkBrown, height: 1.5),
        ),
        const SizedBox(height: 14),
        Wrap(
          spacing: 12,
          runSpacing: 10,
          children: <Widget>[
            DeskPlaque(
              label: 'Incorporate the House',
              width: 300,
              onPressed: _incorporate,
            ),
            if (_today.compareTo(kPublicFormOfferFrom) >= 0)
              DeskPlaque(
                label: 'Incorporate and Offer Shares to the Public',
                width: 300,
                onPressed: _incorporatePublic,
              ),
            DeskPlaque(
              label: 'Remain a Partnership',
              width: 300,
              onPressed: _declineIncorporation,
            ),
          ],
        ),
        const SizedBox(height: 26),
      ];
    }
    if (publicFormOfferStanding(record, _today)) {
      // The widened election (Decision 126): the house
      // stands incorporated in its private form, and since
      // 1970 the Exchange admits the public form beside it,
      // at this same seat.
      return <Widget>[
        _sectionHeading('The Corporate Form'),
        const SizedBox(height: 10),
        Text(
          'The house stands incorporated from '
          '${formatFullDate(record.incorporatedOn!)}: a '
          'private corporation, its settlements running '
          'against its own capital and assets. Since 1970 '
          'the Exchange admits publicly held corporations as '
          'member firms, and this house may take the second '
          'step: its own stock sold to the public, outside '
          'stockholders beside the dynasty\u2019s block, and '
          'permanent capital raised in the market. The '
          'offering runs on the venture desk\u2019s forms '
          'turned inward — a stated share of the house sold, '
          'the proceeds split between new capital for the '
          'house and payment to the selling owners — and '
          'every figure of it is the desk\u2019s tuning, as '
          'the record carries no figure for this house. A '
          'public corporation\u2019s settlements run against '
          'the corporation alone, as a private '
          'corporation\u2019s do: the outside stockholders '
          'are owners, and their loss at a failure stands in '
          'their stock. If the house holds its private form, '
          'the election does not stand again.',
          style: brandSerif(fontSize: 16, color: kInkBrown, height: 1.5),
        ),
        const SizedBox(height: 14),
        Wrap(
          spacing: 12,
          runSpacing: 10,
          children: <Widget>[
            DeskPlaque(
              label: 'Offer Shares to the Public',
              width: 300,
              onPressed: _goPublic,
            ),
            DeskPlaque(
              label: 'Hold the Private Form',
              width: 300,
              onPressed: _declinePublicForm,
            ),
          ],
        ),
        const SizedBox(height: 26),
      ];
    }
    if (record.incorporatedOn != null) {
      return <Widget>[
        _sectionHeading('The Corporate Form'),
        const SizedBox(height: 10),
        Text(
          record.publicFormOn != null
              ? _publicFormStandingLine(record)
              : record.publicFormDeclined
                  ? 'The house stands incorporated from '
                      '${formatFullDate(record.incorporatedOn!)}: '
                      'a private corporation by its own '
                      'election under the widened offer of '
                      '1970, its settlements running against '
                      'its own capital and assets.'
                  : 'The house stands incorporated from '
                      '${formatFullDate(record.incorporatedOn!)}: a '
                      'private corporation, its settlements running '
                      'against its own capital and assets.',
          style: brandSerif(fontSize: 16, color: kInkBrown, height: 1.5),
        ),
        const SizedBox(height: 26),
      ];
    }
    if (record.incorporationDeclined) {
      return <Widget>[
        _sectionHeading('The Corporate Form'),
        const SizedBox(height: 10),
        Text(
          'The house stands in the partnership form by its '
          'own election: the partners\u2019 liability stands '
          'unlimited, as it has since the founding.',
          style: brandSerif(fontSize: 16, color: kInkBrown, height: 1.5),
        ),
        const SizedBox(height: 26),
      ];
    }
    return const <Widget>[];
  }

  Future<void> _buy(FixtureCatalogEntry entry) async {
    final HouseState? house = _session.house;
    if (house == null) {
      return;
    }
    final FixturePurchaseOutcome outcome = buyFixture(
      engine: _engine,
      house: house,
      entry: entry,
      today: _today,
      tray: _session.messageTray,
      banks: _banks,
      firmSeed: _engine.config.seed,
    );
    switch (outcome) {
      case FixturePurchaseOutcome.bought:
        final OwnedFixture? now = house.fixtureFor(entry.id);
        _notice = entry.perSeat && now != null && now.seats > 1
            ? 'The ${entry.name} stands at ${now.seats} seats.'
            : entry.isLease
            ? 'The ${entry.name} stands in the office, on its '
                'lease.'
            : 'The ${entry.name} stands in the office.';
        // The buying stands in the state at once, and its write
        // follows in the session's chain — the app's standing
        // pattern: the state first, the save as the chain
        // answers, a failure stated by the office's handler.
        unawaited(_session.saveNow());
      case FixturePurchaseOutcome.insufficientFunds:
        // The notice names the figure the refusal turned
        // on: a lease's documented one-time charge where
        // the entry is a lease carrying one — a lease
        // entry carries no purchase price, and the notice
        // once named $0.00 for it (Bug Sweep N-1, Dec 23,
        // 2026) — and its price otherwise.
        _notice = entry.isLease && entry.activationCents > 0
            ? 'The firm\'s cash of '
                  '${formatCents(_engine.firmPortfolio.cashCents)} '
                  'cannot cover the charge of '
                  '${formatCents(entry.activationCents)}.'
            : 'The firm\'s cash of '
                  '${formatCents(_engine.firmPortfolio.cashCents)} '
                  'cannot cover the price of '
                  '${formatCents(entry.priceCents)}.';
      case FixturePurchaseOutcome.alreadyOwned:
        _notice = 'The office already holds the ${entry.name}.';
      case FixturePurchaseOutcome.notYetAvailable:
        _notice = 'The ${entry.name} is not yet made in this '
            'year.';
      case FixturePurchaseOutcome.seatLimitReached:
        _notice = 'Every desk in the room already carries the '
            '${entry.name}: the count is capped by the desks '
            'the room holds.';
      case FixturePurchaseOutcome.belowNetWorthGate:
        _notice = 'The firm\'s net worth has not grown past '
            '${formatCents(entry.netWorthGateCents)}, the '
            'measure this node stands under.';
      case FixturePurchaseOutcome.deskFormHeld:
        _notice = 'The desk stands in the other form: let that '
            'form\'s leases go to take the ${entry.name}.';
    }
    if (mounted) {
      setState(() {});
    }
  }

  /// The road back at a held lease's panel (Decision 193):
  /// the same standing pattern as the buying — the state
  /// first, the write in the session's chain, the outcome
  /// stated on the page.
  Future<void> _return(FixtureCatalogEntry entry) async {
    final HouseState? house = _session.house;
    if (house == null) {
      return;
    }
    final FixtureReturnOutcome outcome = returnFixture(
      engine: _engine,
      house: house,
      entry: entry,
      today: _today,
      tray: _session.messageTray,
      banks: _banks,
      firmSeed: _engine.config.seed,
    );
    switch (outcome) {
      case FixtureReturnOutcome.returned:
        _notice = 'The ${entry.name} is let go: its rent stops '
            'from the next month.';
        unawaited(_session.saveNow());
      case FixtureReturnOutcome.notHeld:
        _notice = 'The office does not hold the ${entry.name}.';
      case FixtureReturnOutcome.notALease:
        _notice = 'The ${entry.name} stands owned outright: a '
            'purchase is permanent.';
      case FixtureReturnOutcome.chainBlocked:
        _notice = 'The chain unwinds from its end: a later '
            'lease stands behind the ${entry.name} and goes '
            'first.';
      case FixtureReturnOutcome.termStanding:
        _notice = 'The ${entry.name} stands inside its two-year '
            'minimum term.';
    }
    if (mounted) {
      setState(() {});
    }
  }

  /// The black-box conversion at its panel: the same standing
  /// pattern as the buying — the state first, the write in
  /// the session's chain, the outcome stated on the page.
  Future<void> _convert() async {
    final HouseState? house = _session.house;
    if (house == null) {
      return;
    }
    final FixturePurchaseOutcome outcome = convertTickerToBlackBox(
      engine: _engine,
      house: house,
      today: _today,
      tray: _session.messageTray,
      banks: _banks,
      firmSeed: _engine.config.seed,
    );
    switch (outcome) {
      case FixturePurchaseOutcome.bought:
        _notice = 'The black box stands on the ticker service.';
        unawaited(_session.saveNow());
      case FixturePurchaseOutcome.insufficientFunds:
        _notice = 'The conversion cannot be taken just now.';
      case FixturePurchaseOutcome.alreadyOwned:
        _notice = 'The black box already stands on the service.';
      case FixturePurchaseOutcome.notYetAvailable:
        _notice = 'The conversion has not reached this firm yet.';
      case FixturePurchaseOutcome.seatLimitReached:
      case FixturePurchaseOutcome.belowNetWorthGate:
      case FixturePurchaseOutcome.deskFormHeld:
        _notice = 'The conversion cannot be taken just now.';
    }
    if (mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final HouseState? house = _session.house;
    return Scaffold(
      backgroundColor: kPaperCream,
      appBar: AppBar(
        backgroundColor: kBrandNavy,
        foregroundColor: kBrassGold,
        title: Text(
          'The Supply Catalog',
          style: brandSerif(
            fontSize: 22,
            color: kBrassGold,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 680),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 28,
                  vertical: 32,
                ),
                child: house == null
                    ? Text(
                        'The house book is not standing for this '
                        'firm.',
                        style: brandSerif(fontSize: 17, color: kInkBrown),
                      )
                    : _body(house),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _body(HouseState house) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const Text(
          'The office\u2019s technology, drawn as the tree it '
          'grows on. Each family stands in its place, and '
          'every node states its standing and its price in '
          'words — so the words carry the tree entire, and '
          'the order of the families is only the second '
          'telling. A node opens on its date, its '
          'prerequisite taken, and its cash in hand; the '
          'large systems open only once the firm\u2019s net '
          'worth has grown past their measure. What the '
          'record prices, the node carries at the documented '
          'figure.',
          style: TextStyle(fontSize: 16, height: 1.45, color: kInkBrown),
        ),
        const SizedBox(height: 10),
        const Text(
          'The standings, in words: Held — standing in the '
          'office. Open — ready to take. In the Register '
          '— documented in the record, at a figure the game '
          'sets where the record carries none.',
          style: TextStyle(
            fontSize: 14.5,
            height: 1.45,
            fontWeight: FontWeight.w600,
            color: kInkBrown,
          ),
        ),
        const SizedBox(height: 20),
        AdvanceControl(
          session: _session,
          paperBackLabel: 'Back to the Supply Catalog',
          onChanged: () {
            setState(() {});
          },
        ),
        const SizedBox(height: 26),
        ..._incorporationPanel(),
        ..._capitalStandardPanel(),
        _sectionHeading('What the Office Holds'),
        const SizedBox(height: 10),
        if (house.fixtures.isEmpty)
          const Text(
            'The office holds nothing yet beyond the ticker '
            'service itself: the dome ticker on the stand, '
            'the telegraph line, and the hand-kept board.',
            style: TextStyle(fontSize: 15, height: 1.4, color: kInkBrown),
          )
        else
          for (final OwnedFixture fixture in house.fixtures) ...<Widget>[
            Text(
              fixtureStandingLine(fixture),
              style: const TextStyle(
                fontSize: 15,
                height: 1.4,
                color: kInkBrown,
              ),
            ),
            const SizedBox(height: 6),
          ],
        const SizedBox(height: 26),
        if (_notice != null) ...<Widget>[
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: const Color(0xFFFBF5E3),
              border: Border.all(color: kBrassGold, width: 1.2),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              _notice!,
              style: const TextStyle(
                fontSize: 15,
                height: 1.4,
                color: kInkBrown,
              ),
            ),
          ),
          const SizedBox(height: 18),
        ],
        for (final TechTreeFamily family in kTechTreeFamilies) ...<Widget>[
          _sectionHeading(family.name),
          const SizedBox(height: 10),
          if (family.name == 'The Ticker Chain') ...<Widget>[
            _tickerPanel(house),
            const SizedBox(height: 16),
          ],
          if (family.name == 'The Wire and the Website') ...<Widget>[
            _wireNodePanel(house),
            const SizedBox(height: 16),
          ],
          if (family.note != null) ...<Widget>[
            Text(
              family.note!,
              style: const TextStyle(
                fontSize: 15,
                height: 1.45,
                color: kInkBrown,
              ),
            ),
            const SizedBox(height: 12),
          ],
          for (final String id in family.nodeIDs) ...<Widget>[
            _nodePanel(house, fixtureCatalogEntry(id)!),
            const SizedBox(height: 16),
          ],
          const SizedBox(height: 10),
        ],
        Center(
          child: DeskPlaque(
            label: 'Back to Office',
            semanticsLabel: 'Back to the office',
            onPressed: () {
              Navigator.of(context).pop();
            },
          ),
        ),
      ],
    );
  }

  /// The ticker service's panel: the form the service stands
  /// in, the lease it stands on, and — from 1930 until the
  /// conversion is taken — the conversion's own plaque. The
  /// service is every firm's standing fixture: it is stated
  /// here, never sold here.
  Widget _tickerPanel(HouseState house) {
    final bool blackBox = house.tickerForm == TickerForm.blackBox;
    final bool conversionOpen = _today >= kBlackBoxConversionFrom;
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFFBF5E3),
        border: Border.all(color: kBrassGold, width: 1.5),
        borderRadius: BorderRadius.circular(6),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            blackBox
                ? 'The Ticker Service — the Black Box'
                : 'The Ticker Service — the Glass Dome',
            style: brandSerif(
              fontSize: 18,
              color: kInkBrown,
              fontWeight: FontWeight.w600,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            blackBox
                ? 'Western Union\'s high-speed machine stands '
                    'on the service, printing five hundred '
                    'characters a minute. The tape keeps pace '
                    'now; no day outruns it.'
                : 'The self-winding ticker under its glass dome '
                    'stands on the service, printing about two '
                    'hundred eighty-five characters a minute — '
                    'the pace the crash week would outrun.',
            style: brandSerif(fontSize: 15.5, color: kInkBrown, height: 1.5),
          ),
          const SizedBox(height: 8),
          Text(
            'Lease — ${formatCents(tickerMonthlyLeaseCents(house))} '
            'a month, settled with the house settlements.',
            style: brandSerif(
              fontSize: 15.5,
              color: kInkBrown,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Documented contract rates for ticker service run '
            'from 20 to 26 dollars a month across the record '
            '(1898 to 1915, and the federal tariff of the '
            '1950s); the 1926 New York rate card itself was '
            'not found, and the figure stands '
            'bracket-documented. The black box steps the '
            'lease up 5 dollars, a step documented twice.',
            style: brandSerif(
              fontSize: 13.5,
              color: kInkBrown.withValues(alpha: 0.75),
              height: 1.45,
            ),
          ),
          if (!blackBox && conversionOpen) ...<Widget>[
            const SizedBox(height: 12),
            DeskPlaque(
              label: 'Convert to the Black Box',
              semanticsLabel: 'Convert the ticker service to '
                  'the black box; the lease steps up to '
                  '${formatCents(kTickerLeaseBlackBoxCents)} a month',
              onPressed: () {
                unawaited(_convert());
              },
            ),
          ],
        ],
      ),
    );
  }

  Widget _sectionHeading(String text) {
    return Semantics(
      header: true,
      child: Text(
        text,
        style: brandSerif(
          fontSize: 20,
          color: kBrandNavy,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  /// The wire's node at the head of its family: not a
  /// taking but a stated standing — the wire opens on its
  /// date and on a connection standing in the office
  /// (Decision 189), and its clients open their accounts at
  /// their own pages, at the flat per-trade charge the
  /// charge's one choice point carries.
  Widget _wireNodePanel(HouseState house) {
    final bool dateStood = wireStanding(_today);
    final bool connectionHeld = wireConnectionHeld(house);
    final String standing;
    if (!dateStood) {
      standing = 'Opens February 1, 1996.';
    } else if (connectionHeld) {
      standing =
          'Open — the wire stands open on the connection the '
          'house holds, and clients open their wire accounts '
          'at their own pages.';
    } else {
      standing =
          'Needs a connection standing in the office, taken '
          'first: the Internet Connection, the T1 Line, or '
          'the Broadband Connection — the wire runs over '
          'whichever connection the house holds '
          '(Decision 189).';
    }
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFFBF5E3),
        border: Border.all(color: kBrassGold, width: 1.2),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const Text(
            'The Firm Wire',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: kInkBrown,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'The firm\u2019s own online channel: the '
            'self-directed client account standing beside '
            'the advised desk. Its charge falls on the '
            'client\u2019s trades, never on the firm.',
            style: TextStyle(fontSize: 15, height: 1.4, color: kInkBrown),
          ),
          const SizedBox(height: 8),
          Text(
            'Charge — ${wireChargeWords(_today)} a trade, '
            'on the client\u2019s trades.',
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: kInkBrown,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'The wire\u2019s road, at its one choice point: '
            '14 dollars and 95 '
            'cents a trade from 1996, 9 dollars and 99 cents '
            'from January 1, 2004, 4 dollars and 95 cents '
            'from March 3, 2017, and nothing from October 7, '
            '2019.',
            style: TextStyle(
              fontSize: 13.5,
              height: 1.4,
              color: Color(0xBF3E2A1E),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            standing,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: kInkBrown,
            ),
          ),
        ],
      ),
    );
  }

  /// One node's panel on the tree: its name, its register
  /// standing where it carries one, what it does, its price
  /// or lease, its source note, and its standing — the held
  /// words with the road back where a lease stands, the
  /// taking plaque where the node stands open, or the words
  /// that say why it does not: its date, its prerequisite,
  /// its closed morning, the other desk form, the size
  /// measure, or the cash.
  Widget _nodePanel(HouseState house, FixtureCatalogEntry entry) {
    final OwnedFixture? owned = house.fixtureFor(entry.id);
    final int cash = _engine.firmPortfolio.cashCents;
    final int leaseCents = entry.id == 'internet-connection'
        ? internetConnectionMonthlyLeaseCentsOn(_today)
        : isBloombergTerminalID(entry.id)
        ? bloombergMonthlyLeaseCentsOn(_today)
        : entry.monthlyLeaseCents;
    final FixtureCatalogEntry? unmet = fixtureUnmetPrerequisite(house, entry);
    final String? otherForm = deskFormStandingAgainst(house, entry);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFFBF5E3),
        border: Border.all(color: kBrassGold, width: 1.2),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            entry.name,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: kInkBrown,
            ),
          ),
          if (entry.registerNode) ...<Widget>[
            const SizedBox(height: 4),
            const Text(
              'In the Register — documented in the record; '
              'the record carries no price for it, and the '
              'figure below is set at the level of its era '
              'and family.',
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
                color: kInkBrown,
              ),
            ),
          ],
          const SizedBox(height: 6),
          Text(
            entry.description,
            style: const TextStyle(
              fontSize: 15,
              height: 1.4,
              color: kInkBrown,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            entry.isLease
                ? 'Lease — ${formatCents(leaseCents)}'
                      '${entry.perSeat ? ' a seat' : ''} a month'
                      '${entry.activationCents > 0 ? ', and ${formatCents(entry.activationCents)} to put in, charged at the taking' : ''}.'
                : 'Price — ${formatCents(entry.priceCents)}, paid once.',
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: kInkBrown,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            entry.sourceNote,
            style: const TextStyle(
              fontSize: 13.5,
              height: 1.4,
              color: Color(0xBF3E2A1E),
            ),
          ),
          const SizedBox(height: 10),
          if (owned != null) ...<Widget>[
            Text(
              owned.isLease
                  ? entry.perSeat
                        ? 'Held — ${owned.seats} '
                              '${owned.seats == 1 ? 'seat' : 'seats'} '
                              'on its lease since '
                              '${formatFullDate(owned.boughtOn)}, at '
                              '${formatCents(owned.monthlyLeaseCents)} '
                              'a seat a month.'
                        : 'Held — on its lease since '
                              '${formatFullDate(owned.boughtOn)}.'
                  : 'Owned — bought ${formatFullDate(owned.boughtOn)} '
                        'for ${formatCents(owned.pricePaidCents)}.',
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: kInkBrown,
              ),
            ),
            if (entry.perSeat && owned.seats < fixtureSeatCap(house))
              ...<Widget>[
                const SizedBox(height: 8),
                DeskPlaque(
                  label:
                      'Take Another Seat at '
                      '${formatCents(leaseCents)} a Month',
                  semanticsLabel:
                      'Take another seat of the ${entry.name} '
                      'at ${formatCents(leaseCents)} a month',
                  onPressed: () {
                    unawaited(_buy(entry));
                  },
                ),
              ]
            else if (entry.perSeat) ...<Widget>[
              const SizedBox(height: 6),
              const Text(
                'Every desk in the room carries the service: '
                'the count is capped by the desks the room '
                'holds.',
                style: TextStyle(
                  fontSize: 15,
                  height: 1.4,
                  color: kInkBrown,
                ),
              ),
            ],
            const SizedBox(height: 8),
            if (owned.isLease)
              _returnArea(house, entry, owned)
            else
              const Text(
                'Owned outright — a purchase is permanent, '
                'and carries no road back.',
                style: TextStyle(
                  fontSize: 15,
                  height: 1.4,
                  color: kInkBrown,
                ),
              ),
          ] else if (_today < entry.availableFrom) ...<Widget>[
            Text(
              'Not yet of the date: this node opens '
              '${formatFullDate(entry.availableFrom)} — drawn '
              'whole ahead of its morning, as every node on '
              'the tree stands.',
              style: const TextStyle(
                fontSize: 15,
                height: 1.4,
                color: kInkBrown,
              ),
            ),
          ] else if (entry.availableUntil != null &&
              _today >= entry.availableUntil!) ...<Widget>[
            Text(
              'Closed to new taking since '
              '${formatFullDate(entry.availableUntil!)}: the '
              'purchase stands retired, and a holding stands '
              'on.',
              style: const TextStyle(
                fontSize: 15,
                height: 1.4,
                color: kInkBrown,
              ),
            ),
          ] else if (unmet != null) ...<Widget>[
            Text(
              'Needs ${unmet.name}, taken first.',
              style: const TextStyle(
                fontSize: 15,
                height: 1.4,
                color: kInkBrown,
              ),
            ),
          ] else if (otherForm != null) ...<Widget>[
            Text(
              'The desk stands in the other form: the '
              '$otherForm stands in the office. Let that '
              'form\u2019s leases go to take this one.',
              style: const TextStyle(
                fontSize: 15,
                height: 1.4,
                color: kInkBrown,
              ),
            ),
          ] else if (entry.netWorthGateCents > 0 &&
              !fixtureNetWorthMet(
                engine: _engine,
                entry: entry,
                today: _today,
              )) ...<Widget>[
            Text(
              'Needs the firm\u2019s net worth past '
              '${formatCents(entry.netWorthGateCents)}: the '
              'tree\u2019s size measure for the large '
              'systems.',
              style: const TextStyle(
                fontSize: 15,
                height: 1.4,
                color: kInkBrown,
              ),
            ),
          ] else if (!entry.isLease && cash < entry.priceCents) ...<Widget>[
            Text(
              'The firm\u2019s cash of ${formatCents(cash)} '
              'does not reach the price of '
              '${formatCents(entry.priceCents)}.',
              style: const TextStyle(
                fontSize: 15,
                height: 1.4,
                color: kInkBrown,
              ),
            ),
          ] else if (entry.isLease &&
              entry.activationCents > 0 &&
              cash < entry.activationCents) ...<Widget>[
            Text(
              'The firm\u2019s cash of ${formatCents(cash)} '
              'does not reach the putting-in charge of '
              '${formatCents(entry.activationCents)}, charged '
              'at the taking.',
              style: const TextStyle(
                fontSize: 15,
                height: 1.4,
                color: kInkBrown,
              ),
            ),
          ] else ...<Widget>[
            DeskPlaque(
              label: entry.isLease
                  ? 'Take the Lease at ${formatCents(leaseCents)} a Month'
                  : 'Buy for ${formatCents(entry.priceCents)}',
              semanticsLabel: entry.isLease
                  ? 'Take the lease on the ${entry.name} '
                        'at ${formatCents(leaseCents)} a month'
                  : 'Buy the ${entry.name} '
                        'for ${formatCents(entry.priceCents)}',
              onPressed: () {
                unawaited(_buy(entry));
              },
            ),
          ],
        ],
      ),
    );
  }

  /// The road back's place on a held lease's panel: the
  /// return plaque where the lease stands free to go, or
  /// the words that say what stands in its road — a later
  /// lease of its chain, which goes first (Decision 193),
  /// or a Bloomberg terminal's minimum term (Decision 195).
  Widget _returnArea(
    HouseState house,
    FixtureCatalogEntry entry,
    OwnedFixture owned,
  ) {
    final OwnedFixture? behind = fixtureStandingBehind(house, entry.id);
    if (behind != null) {
      final String behindName =
          fixtureCatalogEntry(behind.fixtureID)?.name ?? behind.fixtureID;
      return Text(
        'Stands behind the $behindName — the chain unwinds '
        'from its end, and that lease goes first.',
        style: const TextStyle(fontSize: 15, height: 1.4, color: kInkBrown),
      );
    }
    if (isBloombergTerminalID(entry.id) &&
        _today < bloombergTermEnd(owned)) {
      return Text(
        'Inside its two-year minimum term until '
        '${formatFullDate(bloombergTermEnd(owned))}: the '
        'record\u2019s one lock-in, and the road back stops '
        'at the term.',
        style: const TextStyle(fontSize: 15, height: 1.4, color: kInkBrown),
      );
    }
    return DeskPlaque(
      label: entry.perSeat && owned.seats > 1
          ? 'Let One Seat Go'
          : 'Return the Lease',
      semanticsLabel: entry.perSeat && owned.seats > 1
          ? 'Let one seat of the ${entry.name} go'
          : 'Return the lease on the ${entry.name}',
      onPressed: () {
        unawaited(_return(entry));
      },
    );
  }
}
