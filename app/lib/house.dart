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

import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:stocks_dynasty_engine/stocks_dynasty_engine.dart';

import 'advance.dart';
import 'bankruptcy_state.dart';
import 'brand.dart';
import 'client_state.dart';
import 'founding.dart' show formatCents;
import 'house_state.dart';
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
}

/// Buys one fixture at its catalog control (Decision 95):
/// the player's own act, and the only road from the catalog
/// to the office wall. A purchase's price leaves firm cash
/// through the portfolio's standing mutation point; a lease
/// is taken with nothing charged on its morning, and its
/// rent settles monthly with the house settlements
/// (settleFixtureLeases). The fixture stands in the house
/// state with its morning and its price, and the taking
/// takes its house memorandum where the tray and its banks
/// stand. On any refusal — already held, not yet of the
/// date, or the cash short — nothing moves anywhere.
FixturePurchaseOutcome buyFixture({
  required GameEngine engine,
  required HouseState house,
  required FixtureCatalogEntry entry,
  required GameDate today,
  MessageTrayState? tray,
  LineBanks? banks,
  int firmSeed = 0,
}) {
  if (house.ownsFixture(entry.id)) {
    return FixturePurchaseOutcome.alreadyOwned;
  }
  if (!entry.availableOn(today)) {
    return FixturePurchaseOutcome.notYetAvailable;
  }
  if (entry.requiresFixtureID != null &&
      !house.ownsFixture(entry.requiresFixtureID!)) {
    // A stepped entry (the workstation's further screens,
    // Decision 141) stands behind the fixture before it:
    // until that one stands in the office, this one is not
    // offered, on the same refusal as a date not yet come.
    return FixturePurchaseOutcome.notYetAvailable;
  }
  if (!entry.isLease && engine.firmPortfolio.cashCents < entry.priceCents) {
    return FixturePurchaseOutcome.insufficientFunds;
  }
  // A lease carrying a documented one-time charge (the
  // connections' setup and activation fees, Decision
  // 151) charges it once, on the taking, like a purchase
  // price in miniature: the firm must carry it, and the
  // money moves (Bug Sweep M-8, Dec 19, 2026).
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

/// One leased fixture's charge for the months a settlement
/// covers: the stored rate for every fixture but the
/// dial-up internet connection, whose months read the
/// rate standing in each of them at the one choice point
/// (lib/house_state.dart) — 19 dollars and 95 cents before
/// June 2001, 21 dollars and 95 cents from that morning,
/// whatever rate the taking stored.
int _fixtureLeaseChargeCents({
  required OwnedFixture fixture,
  required GameDate from,
  required GameDate through,
  required int heldMonths,
}) {
  if (fixture.fixtureID != 'internet-connection') {
    return heldMonths * fixture.monthlyLeaseCents;
  }
  final int before = _wholeMonthsBeforeCut(
    from,
    through,
    kInternetConnectionRepricedFrom,
  );
  final int after = heldMonths - before;
  return before * 1995 + after * kInternetConnectionRepricedMonthlyCents;
}

/// One leased fixture's settlement line: the standing
/// form, or — where a settlement period straddles the
/// dial-up repricing — both rates stated with the months
/// each one carried (Decision 151).
String _fixtureLeaseLine({
  required OwnedFixture fixture,
  required String name,
  required GameDate from,
  required GameDate through,
  required int heldMonths,
  required int charge,
}) {
  if (fixture.fixtureID == 'internet-connection') {
    final int before = _wholeMonthsBeforeCut(
      from,
      through,
      kInternetConnectionRepricedFrom,
    );
    final int after = heldMonths - before;
    if (before > 0 && after > 0) {
      return 'The $name, ${before == 1 ? 'one month' : '$before months'} '
          'at ${formatCents(1995)} a month and '
          '${after == 1 ? 'one month' : '$after months'} at '
          '${formatCents(kInternetConnectionRepricedMonthlyCents)} a '
          'month: ${formatCents(charge)}.';
    }
    final int rate = after > 0
        ? kInternetConnectionRepricedMonthlyCents
        : 1995;
    return 'The $name, ${heldMonths == 1 ? 'one month' : '$heldMonths months'} '
        'at ${formatCents(rate)} a month: ${formatCents(charge)}.';
  }
  return 'The $name, ${heldMonths == 1 ? 'one month' : '$heldMonths months'} '
      'at ${formatCents(fixture.monthlyLeaseCents)} a month: '
      '${formatCents(charge)}.';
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
}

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
/// settled, exactly as the payroll's anchor does.
///
/// The settlement runs after the payroll in the turn's
/// chain (the era's own order: wages before rent), pays what
/// the firm's cash covers, and leaves the remainder standing
/// as lease owing on the household — stated in the
/// settlement's memorandum, and paid first at the next
/// settlement. Its house memorandum is laid in the tray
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
  final int tickerCharge = months * tickerMonthlyLeaseCents(house);
  charged += tickerCharge;
  lines.add(
    'The ticker service, ${months == 1 ? 'one month' : '$months months'} '
    'at ${formatCents(tickerMonthlyLeaseCents(house))} a month: '
    '${formatCents(tickerCharge)}.',
  );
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
  final LeaseSettlement record = LeaseSettlement(
    date: today,
    months: months,
    chargedCents: charged,
    paidCents: paid,
    lines: lines,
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
/// its morning and its monthly rent.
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

/// The Fixture Catalog page (Decision 95), opened from the
/// office's plaque: what the office holds, and what a firm of
/// this date can buy to stand beside it.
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
        _notice = entry.isLease
            ? 'The ${entry.name} stands in the office, on its '
                'lease.'
            : 'The ${entry.name} stands in the office.';
        // The buying stands in the state at once, and its write
        // follows in the session's chain — the app's standing
        // pattern: the state first, the save as the chain
        // answers, a failure stated by the office's handler.
        unawaited(_session.saveNow());
      case FixturePurchaseOutcome.insufficientFunds:
        _notice = 'The firm\'s cash of '
            '${formatCents(_engine.firmPortfolio.cashCents)} '
            'cannot cover the price of '
            '${formatCents(entry.priceCents)}.';
      case FixturePurchaseOutcome.alreadyOwned:
        _notice = 'The office already holds the ${entry.name}.';
      case FixturePurchaseOutcome.notYetAvailable:
        _notice = 'The ${entry.name} is not yet made in this '
            'year.';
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
          'The Fixture Catalog',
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
    final List<FixtureCatalogEntry> standing = <FixtureCatalogEntry>[
      for (final FixtureCatalogEntry entry in kEra1FixtureCatalog)
        if (entry.availableOn(_today) &&
            (entry.requiresFixtureID == null ||
                house.ownsFixture(entry.requiresFixtureID!)))
          entry,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(
          'The fixtures a firm of this date can buy, each at '
          'the price the record carries. A fixture is bought '
          'once, out of firm cash, and stands in the office '
          'from that morning on; a fixture the era leased is '
          'taken on its lease, and the rent settles monthly '
          'with the house settlements.',
          style: brandSerif(fontSize: 16, color: kInkBrown, height: 1.5),
        ),
        const SizedBox(height: 20),
        AdvanceControl(
          session: _session,
          paperBackLabel: 'Back to the Fixture Catalog',
          onChanged: () {
            if (mounted) {
              setState(() {});
            }
          },
        ),
        const SizedBox(height: 26),
        ..._incorporationPanel(),
        ..._capitalStandardPanel(),
        _sectionHeading('What the Office Holds'),
        const SizedBox(height: 10),
        if (house.fixtures.isEmpty)
          Text(
            'The office holds no fixtures yet.',
            style: brandSerif(fontSize: 16, color: kInkBrown, height: 1.5),
          )
        else
          for (final OwnedFixture fixture in house.fixtures)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                fixtureStandingLine(fixture),
                style: brandSerif(
                  fontSize: 16,
                  color: kInkBrown,
                  height: 1.5,
                ),
              ),
            ),
        const SizedBox(height: 26),
        _sectionHeading('The Ticker Service'),
        const SizedBox(height: 12),
        _tickerPanel(house),
        const SizedBox(height: 26),
        _sectionHeading('The Catalog'),
        const SizedBox(height: 12),
        if (_notice != null) ...<Widget>[
          Text(
            _notice!,
            style: brandSerif(
              fontSize: 16,
              color: kInkBrown,
              fontWeight: FontWeight.w600,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 12),
        ],
        for (final FixtureCatalogEntry entry in standing) ...<Widget>[
          _catalogPanel(house, entry),
          const SizedBox(height: 16),
        ],
        const SizedBox(height: 10),
        _sectionHeading('The Register'),
        const SizedBox(height: 10),
        Text(
          'Fixtures the record documents in existence and '
          'not in price. They stand here with their standing '
          'stated, and they cannot be taken: a figure the '
          'record does not carry does not stand as a price.',
          style: brandSerif(fontSize: 16, color: kInkBrown, height: 1.5),
        ),
        const SizedBox(height: 12),
        for (final FixtureRegisterEntry entry in kFixtureRegister)
          ...<Widget>[
          _registerPanel(entry),
          const SizedBox(height: 16),
        ],
        const SizedBox(height: 10),
        Center(
          child: DeskPlaque(
            label: 'Back to Office',
            width: 300,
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

  /// One register entry: the name and its standing, stated in
  /// full, with no control — the register is read, not sold.
  Widget _registerPanel(FixtureRegisterEntry entry) {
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
            entry.name,
            style: brandSerif(
              fontSize: 18,
              color: kInkBrown,
              fontWeight: FontWeight.w600,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            entry.standingNote,
            style: brandSerif(fontSize: 15.5, color: kInkBrown, height: 1.5),
          ),
          const SizedBox(height: 8),
          Text(
            'Standing in the register — no price stands in the '
            'record for it yet.',
            style: brandSerif(
              fontSize: 15.5,
              color: kInkBrown,
              fontWeight: FontWeight.w600,
            ),
          ),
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

  /// One catalog entry: the name, what it is, its price paid
  /// once or its lease by the month, the source its price
  /// stands on, and its standing — held, with its morning and
  /// its terms, or the taking plaque, or the shortfall stated
  /// in words with no control, as a client ticket states it.
  /// A lease's rent settles with the house; a lease carrying
  /// a documented one-time charge (the connections' fees)
  /// charges it on its morning, and its shortfall states
  /// like a price's (Bug Sweep M-8, Dec 19, 2026).
  Widget _catalogPanel(HouseState house, FixtureCatalogEntry entry) {
    final OwnedFixture? owned = house.fixtureFor(entry.id);
    final int cash = _engine.firmPortfolio.cashCents;
    final int leaseCents = entry.id == 'internet-connection'
        ? internetConnectionMonthlyLeaseCentsOn(_today)
        : entry.monthlyLeaseCents;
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
            entry.name,
            style: brandSerif(
              fontSize: 18,
              color: kInkBrown,
              fontWeight: FontWeight.w600,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            entry.description,
            style: brandSerif(fontSize: 15.5, color: kInkBrown, height: 1.5),
          ),
          const SizedBox(height: 8),
          Text(
            entry.isLease
                ? 'Lease — ${formatCents(leaseCents)} '
                    'a month.'
                    '${entry.activationCents > 0 ? ' One-time charge — ${formatCents(entry.activationCents)}, paid on the taking.' : ''}'
                : 'Price — ${formatCents(entry.priceCents)}, paid once.',
            style: brandSerif(
              fontSize: 15.5,
              color: kInkBrown,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            entry.sourceNote,
            style: brandSerif(
              fontSize: 13.5,
              color: kInkBrown.withValues(alpha: 0.75),
              height: 1.45,
            ),
          ),
          const SizedBox(height: 12),
          if (owned != null)
            Text(
              owned.isLease
                  ? 'Held — on its lease since '
                      '${formatFullDate(owned.boughtOn)}.'
                  : 'Owned — bought ${formatFullDate(owned.boughtOn)} '
                      'for ${formatCents(owned.pricePaidCents)}.',
              style: brandSerif(
                fontSize: 15.5,
                color: kInkBrown,
                fontWeight: FontWeight.w600,
              ),
            )
          else if (!entry.isLease && cash < entry.priceCents)
            Text(
              'The firm\'s cash of ${formatCents(cash)} cannot '
              'cover the price of '
              '${formatCents(entry.priceCents)}.',
              style: brandSerif(fontSize: 15.5, color: kInkBrown, height: 1.5),
            )
          else if (entry.isLease &&
              entry.activationCents > 0 &&
              cash < entry.activationCents)
            Text(
              'The firm\'s cash of ${formatCents(cash)} cannot '
              'cover the one-time charge of '
              '${formatCents(entry.activationCents)}.',
              style: brandSerif(fontSize: 15.5, color: kInkBrown, height: 1.5),
            )
          else
            DeskPlaque(
              label: entry.isLease
                  ? 'Take the Lease at '
                      '${formatCents(leaseCents)} a Month'
                  : 'Buy for ${formatCents(entry.priceCents)}',
              semanticsLabel: entry.isLease
                  ? 'Take the lease of the ${entry.name} at '
                      '${formatCents(leaseCents)} a month'
                  : 'Buy the ${entry.name} for '
                      '${formatCents(entry.priceCents)}',
              onPressed: () {
                unawaited(_buy(entry));
              },
            ),
        ],
      ),
    );
  }
}
