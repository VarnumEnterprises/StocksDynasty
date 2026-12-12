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

import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:stocks_dynasty_engine/stocks_dynasty_engine.dart';

import 'advance.dart';
import 'brand.dart';
import 'client_state.dart';
import 'founding.dart' show formatCents;
import 'house_state.dart';
import 'saves.dart';
import 'trading.dart' show formatFullDate;
import 'tray_state.dart';
import 'variation.dart';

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
/// to the office wall. The price leaves firm cash through
/// the portfolio's standing mutation point, the fixture
/// stands in the house state with its morning and its price,
/// and the buying takes its house memorandum where the tray
/// and its banks stand. On any refusal — already owned, not
/// yet of the date, or the cash short — nothing moves
/// anywhere.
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
  if (engine.firmPortfolio.cashCents < entry.priceCents) {
    return FixturePurchaseOutcome.insufficientFunds;
  }
  engine.firmPortfolio.debitCash(entry.priceCents);
  house.fixtures.add(
    OwnedFixture(
      fixtureID: entry.id,
      boughtOn: today,
      pricePaidCents: entry.priceCents,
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
      fact: 'The firm bought the ${entry.name} for '
          '${formatCents(entry.priceCents)}. It stands in '
          'the office, bought once and owned outright.',
    );
  }
  return FixturePurchaseOutcome.bought;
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
/// holds nothing yet.
String officeFixturesOfficeLine(HouseState house) {
  if (house.fixtures.isEmpty) {
    return 'None yet.';
  }
  return <String>[
    for (final OwnedFixture fixture in house.fixtures)
      fixtureCatalogEntry(fixture.fixtureID)?.name ?? fixture.fixtureID,
  ].join(', ');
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
        _notice = 'The ${entry.name} stands in the office.';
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
        if (entry.availableOn(_today)) entry,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(
          'The fixtures a firm of this date can buy, each at '
          'the price the record carries. A fixture is bought '
          'once, out of firm cash, and stands in the office '
          'from that morning on.',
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
                '${fixtureCatalogEntry(fixture.fixtureID)?.name ?? fixture.fixtureID}'
                ' — bought ${formatFullDate(fixture.boughtOn)} '
                'for ${formatCents(fixture.pricePaidCents)}.',
                style: brandSerif(
                  fontSize: 16,
                  color: kInkBrown,
                  height: 1.5,
                ),
              ),
            ),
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
  /// once, the source its price stands on, and its standing —
  /// owned, with its morning and price, or the buying plaque,
  /// or the shortfall stated in words with no control, as a
  /// client ticket states it.
  Widget _catalogPanel(HouseState house, FixtureCatalogEntry entry) {
    final OwnedFixture? owned = house.fixtureFor(entry.id);
    final int cash = _engine.firmPortfolio.cashCents;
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
            'Price — ${formatCents(entry.priceCents)}, paid once.',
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
              'Owned — bought ${formatFullDate(owned.boughtOn)} '
              'for ${formatCents(owned.pricePaidCents)}.',
              style: brandSerif(
                fontSize: 15.5,
                color: kInkBrown,
                fontWeight: FontWeight.w600,
              ),
            )
          else if (cash < entry.priceCents)
            Text(
              'The firm\'s cash of ${formatCents(cash)} cannot '
              'cover the price of '
              '${formatCents(entry.priceCents)}.',
              style: brandSerif(fontSize: 15.5, color: kInkBrown, height: 1.5),
            )
          else
            DeskPlaque(
              label: 'Buy for ${formatCents(entry.priceCents)}',
              semanticsLabel:
                  'Buy the ${entry.name} for '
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
