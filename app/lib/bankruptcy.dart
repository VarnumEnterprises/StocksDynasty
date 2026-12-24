// Stocks Dynasty — bankruptcy: the judgment, the screen of
// Mockup 18, and the two roads — Carry On and Begin Again.
//
// Decision 8 (Gregory, Dec 6, 2026, revised): a firm CAN
// fail, and at bankruptcy the player chooses — the dynasty
// survives with a big penalty, or the firm restarts from
// the era checkpoint. Mockup 18 (approved; its shortened
// button forms ruled final Dec 8, 2026) draws the moment:
// "The Firm Cannot Meet Its Obligations" — the cash gone,
// and the obligations coming due larger than everything the
// firm can raise. The terms the roads run on began as the
// mockup's draft terms under Gregory's Away Ruling (Dec 8,
// 2026); the 0.4.x balance pass has settled them where they
// stand (lib/bankruptcy_state.dart): no reserve (Decision
// 102), sacrifice prices (Decision 104), and the wage
// priority (Decision 105).
//
// The judgment is the payroll's pressure come due. The house
// economics build (Decisions 93 and 95) states a short
// payroll as owing and carries it; this build reads that
// owing at each step's settlement — never mid-action — and
// judges only where the owing stands beyond everything the
// firm can raise and has stood so through a further
// settlement: a short payroll that clears is the house's
// ordinary trouble, and no judgment touches it. The
// judgment lands in the turn's own chain (lib/saves.dart:
// settler, judge, observer, write), so the state that
// carries it is the state the turn writes, and the Advance
// control presents the screen before any further step can
// be taken (lib/advance.dart).
//
// Carry On (the terms as settled): the firm's own holdings
// are sold at sacrifice prices — nine tenths of the
// morning's standing prices, the realization the judgment
// itself was read at — the brokers are paid first from
// what the sale raises under the wage priority (no broker
// more than the statute's cap, and only the owing of the
// last three months counting), the rest of the payroll
// owing is discharged, the fixtures leave with the plainer
// rooms, and every client's standing falls to the draft
// ceiling, the loss dated in each account's own record. No
// reserve stands anywhere in it: the firm keeps what
// remains. The dynasty, the date, and the firm's history
// persist; the failure stands in the firm's own record
// (the stain of Decision 85).
//
// Begin Again: the old book closes into the dynasty's
// Legacy record (lib/bankruptcy_state.dart), its files are
// removed, and a new book opens at the era's start — January
// 1926, the checkpoint of Decision 8 — under the same name
// and the same family, at the era's opening posture for its
// difficulty (Decision 18). Everything learned stays
// learned: the new firm's assistant does not offer to teach
// the game again.

import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:stocks_dynasty_engine/stocks_dynasty_engine.dart';

import 'advance.dart';
import 'bankruptcy_state.dart';
import 'brand.dart';
import 'client_state.dart';
import 'client_trading.dart';
import 'circle_state.dart';
import 'clients.dart';
import 'era_state.dart';
import 'firms.dart';
import 'founding.dart';
import 'house.dart';
import 'house_state.dart';
import 'rivals_state.dart';
import 'saves.dart';
import 'trading.dart' show formatFullDate;
import 'tray_state.dart';
import 'tutorial.dart';
import 'variation.dart';
import 'venture_state.dart';
import 'ventures.dart';

/// The line a bankruptcy leaves in a client's own record,
/// dated on the morning it fell: the conduct record's plain
/// form, as the tray's lines stand (lib/tray_state.dart).
const String kBankruptcyStandingLine =
    'The firm could not meet its obligations, and the '
    'standing fell with the house.';

/// The difficulty's name in the words the founding cards
/// print, for the screen's terms lines.
String bankruptcyDifficultyWord(Difficulty difficulty) {
  switch (difficulty) {
    case Difficulty.classroom:
      return 'Classroom';
    case Difficulty.standard:
      return 'Standard';
    case Difficulty.hardcore:
      return 'Hardcore';
  }
}

/// What one position raises at a bankruptcy sale, in
/// cents: its value at the morning's standing price, less
/// the sacrifice tenth (Decision 104). A holding with no
/// price on the morning raises nothing and goes with the
/// rest — the creditors take the book as it stands.
int bankruptcyPositionProceedsCents({
  required GameEngine engine,
  required Position position,
  required GameDate today,
}) {
  final PricePoint? point = engine.pack.priceOf(
    position.companyID,
    asOf: today,
  );
  if (point == null) {
    return 0;
  }
  return bankruptcySacrificeCents(
    point.closeEighths.settlementCents(shares: position.shares),
  );
}

/// Everything the firm's own holdings raise at a
/// bankruptcy sale, in cents: every position at its
/// sacrifice realization (Decision 104). The judgment
/// reads the holdings at this figure and the Carry On
/// sale takes this figure, position by position through
/// the one computation above, so what the judgment states
/// the firm can raise and what the sale credits agree to
/// the cent.
int bankruptcyHoldingsRaisableCents({
  required GameEngine engine,
  required GameDate today,
}) {
  int total = 0;
  for (final Position position
      in engine.firmPortfolio.positions.values) {
    total += bankruptcyPositionProceedsCents(
      engine: engine,
      position: position,
      today: today,
    );
  }
  return total;
}

/// Whether the firm stands with nothing left to settle
/// with (the playthrough fix build): no cash, and nothing
/// the Carry On settlement could raise — its own holdings
/// at their sacrifice realization (Decision 104) come to
/// nothing, whether because it holds none or because none
/// of them carries a price on the morning, and no venture
/// of its book stands unsettled at a mark. A judgment that
/// finds the firm standing so closes it (the judgment
/// carries the standing, lib/bankruptcy_state.dart): there
/// is nothing for a settlement to settle with, and a
/// reduced firm opened on nothing would meet the same
/// judgment at the next settlement, forever. While the
/// firm holds anything to settle with or earn on — a cent
/// of cash, a priced holding, a venture at a mark — this
/// reads false and the roads stand untouched.
bool bankruptcyFirmStandsEmpty({
  required GameEngine engine,
  required GameDate today,
  VentureBookState? ventures,
}) {
  if (engine.firmPortfolio.cashCents > 0) {
    return false;
  }
  if (bankruptcyHoldingsRaisableCents(engine: engine, today: today) > 0) {
    return false;
  }
  if (ventures != null) {
    for (final VentureHolding holding in ventures.holdings) {
      if (!holding.settled && holding.valueCents > 0) {
        return false;
      }
    }
  }
  return true;
}

/// One broker's wage-priority claim at a Carry On
/// settlement (Decision 105), in cents: the owing the
/// priority counts, under the statute's cap. The game's
/// payroll runs on weekly paydays, and the settlement
/// pays the standing owing down before new dues at every
/// payday, so the owing standing at the judgment is the
/// residue of the most recent paydays: the salary part
/// counts up to the window's paydays at the judgment
/// morning's pay rule — thirteen under the three-month
/// and ninety-day windows, twenty-six under the one
/// hundred eighty days from April 20, 2005, each mapped
/// onto the cadence at the one choice point
/// (lib/bankruptcy_state.dart) — and the share part
/// counts as it stands, the share being settled and read
/// to zero at every payday, so what stands is the recent
/// paydays' own residue. The cap itself is keyed by date
/// in lib/bankruptcy_state.dart.
int bankruptcyPriorityClaimCents({
  required StaffBroker broker,
  required GameDate judgedOn,
}) {
  final BrokerPayRule rule = brokerPayRuleOn(judgedOn);
  final int salaryWindowCents =
      bankruptcyPriorityWindowWeeks(judgedOn) * rule.weeklySalaryCents;
  final int salaryEligible = broker.salaryOwedCents < salaryWindowCents
      ? broker.salaryOwedCents
      : salaryWindowCents;
  final int eligible = salaryEligible + broker.shareOwedCents;
  final int cap = bankruptcyWagePriorityCapCents(judgedOn);
  return eligible < cap ? eligible : cap;
}

/// One broker's wage-priority payment at a Carry On
/// settlement: the claim the priority allowed, and what
/// the cash the sale raised actually paid of it.
class BankruptcyPriorityPayment {
  const BankruptcyPriorityPayment({
    required this.brokerID,
    required this.name,
    required this.claimCents,
    required this.paidCents,
  });

  /// The broker the payment stands against.
  final String brokerID;

  /// The broker's name, as the roster carries it.
  final String name;

  /// The claim the priority allowed, in cents.
  final int claimCents;

  /// What was paid of the claim, in cents.
  final int paidCents;
}

/// The wage-priority payments a Carry On settlement makes
/// (Decision 105): every broker's claim read by the one
/// computation above, paid in roster order — the game's
/// own settlement order — from the cash the sale raised,
/// until the cash runs out. A claim the cash cannot reach
/// is paid in part, and the rest of it is discharged with
/// the owing beyond the priority, as the settlement
/// itself does. The settlement and the screen both read
/// these payments, so the figures agree.
List<BankruptcyPriorityPayment> bankruptcyPriorityPayments({
  required HouseState house,
  required GameDate judgedOn,
  required int availableCents,
}) {
  final List<BankruptcyPriorityPayment> payments =
      <BankruptcyPriorityPayment>[];
  int remaining = availableCents;
  for (final StaffBroker broker in house.brokers) {
    final int claim = bankruptcyPriorityClaimCents(
      broker: broker,
      judgedOn: judgedOn,
    );
    final int paid = claim < remaining ? claim : remaining;
    remaining -= paid;
    payments.add(
      BankruptcyPriorityPayment(
        brokerID: broker.brokerID,
        name: broker.name,
        claimCents: claim,
        paidCents: paid,
      ),
    );
  }
  return payments;
}

/// The firm's own holdings at a morning's standing prices,
/// in cents, before any sacrifice: the reading the capital
/// test's net capital stands on (Decision 109) — the rule
/// values the house as it stands, not as a forced sale
/// would leave it.
int bankruptcyHoldingsStandingCents({
  required GameEngine engine,
  required GameDate today,
}) {
  int total = 0;
  for (final Position position in engine.firmPortfolio.positions.values) {
    final PricePoint? point = engine.pack.priceOf(
      position.companyID,
      asOf: today,
    );
    if (point != null) {
      total += point.closeEighths.settlementCents(shares: position.shares);
    }
  }
  return total;
}

/// The capital test's computation (Decision 109), run on an
/// annual report morning: the first reading of each year
/// from 1943. Returns whether a judgment was recorded.
///
/// The figures, stated plainly. AGGREGATE INDEBTEDNESS
/// (TUNING — the mapping of the rule's base onto this game's
/// ledger, flagged as ruled): everything the firm stands
/// owing on the morning — the payroll owing, the house's
/// lease owing, and the venture book's commitments taken
/// and not yet paid. NET CAPITAL (the rule's own shape):
/// the firm's cash and its own holdings at the morning's
/// standing prices, less the aggregate indebtedness — no
/// fixture and no seat stands in it, the rule's exclusions
/// of fixed assets and exchange membership value observed
/// in the only form this ledger carries them. The breach:
/// indebtedness beyond 2,000 percent of net capital — with
/// no net capital at all, any indebtedness breaches. The
/// era's rule carries no cure window: a failing computation
/// is a judgment on the morning it is read, through the
/// standing judgment road entire.
bool _evaluateCapitalTest({
  required GameEngine engine,
  required HouseState house,
  required BankruptcyState record,
  required GameDate today,
  MessageTrayState? tray,
  LineBanks? banks,
  int firmSeed = 0,
  VentureBookState? ventures,
}) {
  if (today.compareTo(kCapitalTestFrom) < 0) {
    return false;
  }
  if (record.capitalTestLastComputedYear >= today.year) {
    return false;
  }
  record.capitalTestLastComputedYear = today.year;
  int indebtedness = house.totalOwedCents + house.leaseOwedCents;
  if (ventures != null) {
    for (final VentureHolding holding in ventures.holdings) {
      if (!holding.settled) {
        final int unpaid = holding.committedCents - holding.paidCents;
        if (unpaid > 0) {
          indebtedness += unpaid;
        }
      }
    }
  }
  if (indebtedness <= 0) {
    return false;
  }
  final Portfolio portfolio = engine.firmPortfolio;
  final int standing = bankruptcyHoldingsStandingCents(
    engine: engine,
    today: today,
  );
  final int netCapital = portfolio.cashCents + standing - indebtedness;
  // The test's form keys by the computation's morning
  // (Decision 134): before September 1, 1975, Rule
  // X-15C3-1's 2,000 percent and no floor; from it, Rule
  // 15c3-1 — 1,500 percent, 800 percent in the house's
  // first twelve months, the $25,000 floor standing as a
  // breach of itself, and the alternative standard where
  // the house has elected it in place of the ratio.
  final bool rekeyed = capitalTestRekeyedApplies(today);
  final int ceiling = capitalTestMaxIndebtednessPercent(
    today,
    firstYearOfBusiness: record.inFirstYearOfBusiness(today),
  );
  final int floor = capitalTestNetCapitalFloorCents(today);
  final bool breach;
  final String breachWords;
  if (rekeyed && record.alternativeStandardElected) {
    final int required = alternativeStandardRequiredCents(
      today,
      aggregateIndebtednessCents: indebtedness,
    );
    breach = netCapital < required;
    breachWords =
        'below the ${formatCents(required)} the alternative '
        'standard requires';
  } else if (rekeyed) {
    breach = netCapital < floor ||
        netCapital <= 0 ||
        indebtedness * 100 > netCapital * ceiling;
    breachWords = netCapital < floor
        ? 'below the ${formatCents(floor)} floor the rule '
            'stands under every house'
        : 'beyond the $ceiling percent the rule allows';
  } else {
    breach =
        netCapital <= 0 || indebtedness * 100 > netCapital * ceiling;
    breachWords = 'beyond the $ceiling percent the rule allows';
  }
  if (!breach) {
    return false;
  }
  // The terminus reads here as at the payroll's judgment
  // (the playthrough fix build): a failing computation that
  // finds the firm with nothing left to settle with closes
  // it, on whichever test judged it.
  final bool closesFirm = bankruptcyFirmStandsEmpty(
    engine: engine,
    today: today,
    ventures: ventures,
  );
  record.pendingJudgment = BankruptcyJudgment(
    judgedOn: today,
    cashCents: portfolio.cashCents,
    holdingsValueCents: bankruptcyHoldingsRaisableCents(
      engine: engine,
      today: today,
    ),
    salaryOwedCents: house.totalSalaryOwedCents,
    shareOwedCents: house.totalShareOwedCents,
    capitalTest: true,
    indebtednessCents: indebtedness,
    netCapitalCents: netCapital,
    closesFirm: closesFirm,
  );
  record.owingWatchSince = null;
  record.owingWatchSettledThrough = null;
  if (tray != null && banks != null) {
    addHouseMemorandum(
      tray: tray,
      banks: banks,
      firmSeed: firmSeed,
      id: 'memo-capital-test-${today.serialDay}',
      date: today,
      subject: 'The Capital Test',
      fact:
          'The annual computation has been read under '
          '${capitalTestRuleName(today)}. The firm\u2019s '
          'aggregate indebtedness stands at '
          '${formatCents(indebtedness)} against a net '
          'capital of ${formatCents(netCapital)} \u2014 '
          '$breachWords. The rule carries no cure window. '
          '${closesFirm ? 'There is nothing left to settle with, and the firm is closed: its closing stands in the dynasty\u2019s record, and a new book is the road there is.' : 'The choice of roads stands in front of the firm.'}',
    );
  }
  return true;
}

/// Reads one turn's settlement for a bankruptcy, and records
/// the judgment where the settlement has earned it. Called
/// by the session's turn judge (lib/saves.dart) after the
/// payroll settler and before the turn's write, so a judgment
/// it records stands in the state the turn writes. Returns
/// whether a judgment was recorded on this reading.
///
/// The reading, in order: a judgment already standing is
/// left alone — the choice is the only way forward from it.
/// No owing, no watch and no judgment. An owing the firm can
/// raise — its cash and its holdings at their sacrifice
/// realization (Decision 104) together covering what stands
/// owing — clears the watch: the house is pressed, not
/// fallen. An owing beyond everything the firm can raise
/// starts the watch; only where a FURTHER payroll settlement
/// has run since the watch began (the household's anchor
/// advanced) and the owing still stands beyond raising does
/// the judgment land — the draft patience of the terms, so a
/// short payroll that clears within its cycle never meets
/// this screen. No reserve stands anywhere in the reading
/// (Decision 102): the insolvency test alone judges. And a
/// judgment that lands on a firm with nothing left to
/// settle with — no cash, no holding that raises anything,
/// no venture at a mark — is recorded as a closing judgment
/// (the playthrough fix build): the firm is closed, and the
/// new book is the only road from it.
bool evaluateBankruptcy({
  required GameEngine engine,
  required HouseState house,
  required BankruptcyState record,
  required GameDate today,
  MessageTrayState? tray,
  LineBanks? banks,
  int firmSeed = 0,
  VentureBookState? ventures,
}) {
  if (record.pendingJudgment != null) {
    return false;
  }
  // The capital test stands beside the payment test
  // (Decision 109): on an annual report morning from 1943
  // the computation is read first, and a failing computation
  // is a judgment before the payroll's own reading runs.
  if (_evaluateCapitalTest(
    engine: engine,
    house: house,
    record: record,
    today: today,
    tray: tray,
    banks: banks,
    firmSeed: firmSeed,
    ventures: ventures,
  )) {
    return true;
  }
  final int owing = house.totalOwedCents;
  if (owing <= 0) {
    record.owingWatchSince = null;
    record.owingWatchSettledThrough = null;
    return false;
  }
  final Portfolio portfolio = engine.firmPortfolio;
  final int holdingsValue = bankruptcyHoldingsRaisableCents(
    engine: engine,
    today: today,
  );
  final int raisable = portfolio.cashCents + holdingsValue;
  if (raisable >= owing) {
    record.owingWatchSince = null;
    record.owingWatchSettledThrough = null;
    return false;
  }
  final GameDate? watchSince = record.owingWatchSince;
  if (watchSince == null) {
    record.owingWatchSince = today;
    record.owingWatchSettledThrough = house.lastSettledOn;
    return false;
  }
  final GameDate settledThrough =
      record.owingWatchSettledThrough ?? watchSince;
  if (house.lastSettledOn.serialDay <= settledThrough.serialDay) {
    return false;
  }
  // The terminus (the playthrough fix build): a judgment
  // that finds the firm with nothing left to settle with
  // closes it — the standing is read on the judgment's own
  // figures and the venture book's marks, and carried on
  // the judgment itself.
  final bool closesFirm = bankruptcyFirmStandsEmpty(
    engine: engine,
    today: today,
    ventures: ventures,
  );
  record.pendingJudgment = BankruptcyJudgment(
    judgedOn: today,
    cashCents: portfolio.cashCents,
    holdingsValueCents: holdingsValue,
    salaryOwedCents: house.totalSalaryOwedCents,
    shareOwedCents: house.totalShareOwedCents,
    closesFirm: closesFirm,
  );
  record.owingWatchSince = null;
  record.owingWatchSettledThrough = null;
  if (tray != null && banks != null) {
    addHouseMemorandum(
      tray: tray,
      banks: banks,
      firmSeed: firmSeed,
      id: 'memo-bankruptcy-${today.serialDay}',
      date: today,
      subject: 'The Firm Cannot Meet Its Obligations',
      fact:
          'The payroll stands owing at ${formatCents(owing)} — '
          '${formatCents(house.totalSalaryOwedCents)} of salary '
          'and ${formatCents(house.totalShareOwedCents)} of '
          'commission share — the cash stands at '
          '${formatCents(portfolio.cashCents)}, and everything '
          'the firm can raise, its holdings at sacrifice '
          'prices, comes to ${formatCents(raisable)}. '
          '${closesFirm ? 'There is nothing left to settle with, and the firm is closed: its closing stands in the dynasty\u2019s record, and a new book is the road there is.' : 'The choice of roads stands in front of the firm.'}',
    );
  }
  return true;
}

/// Wires one session's turn judge to the reading above: the
/// founding, the restore, and the restart each set their
/// session's judge by this one hand, so the reading is wired
/// the same way in every office the firm opens.
void wireBankruptcyJudge(FirmSession session, LineBanks? banks) {
  session.turnJudge = () {
    final HouseState? house = session.house;
    final BankruptcyState? record = session.bankruptcy;
    if (house != null && record != null) {
      evaluateBankruptcy(
        engine: session.engine,
        house: house,
        record: record,
        today: session.engine.clock.currentDate,
        tray: session.messageTray,
        banks: banks,
        firmSeed: session.engine.config.seed,
        ventures: session.ventures,
      );
    }
  };
}

/// Carries a judged firm on under its own name, on the
/// settled terms (lib/bankruptcy_state.dart): the firm's
/// own holdings are sold at sacrifice prices (Decision
/// 104), the brokers are paid first from what the sale
/// raises under the wage priority (Decision 105), the rest
/// of the payroll owing is discharged, the fixtures leave
/// the office, and every client's standing falls to the
/// draft ceiling. No reserve is held back (Decision 102):
/// the firm opens with what remains. The event is recorded
/// in the firm's own record, the judgment clears, and the
/// house memorandum of the road is laid where the tray
/// stands. Returns the recorded event.
BankruptcyEvent applyCarryOn({
  required GameEngine engine,
  required BankruptcyState record,
  required GameDate today,
  ClientBookState? book,
  HouseState? house,
  MessageTrayState? tray,
  LineBanks? banks,
  int firmSeed = 0,
  VentureBookState? ventures,
}) {
  final BankruptcyJudgment? standing = record.pendingJudgment;
  if (standing == null) {
    throw StateError('No judgment stands to carry on from.');
  }
  if (standing.closesFirm) {
    // The terminus (the playthrough fix build): a judgment
    // that closes the firm leaves no firm to carry on — the
    // settlement would raise nothing, pay nothing, and open
    // the same empty firm to the same judgment. The screen
    // never offers the road on such a judgment; this guard
    // is the settlement's own statement of the standing.
    throw StateError(
      'A judgment that closes the firm leaves no firm to carry on.',
    );
  }
  final BankruptcyJudgment judgment = standing;
  final Portfolio portfolio = engine.firmPortfolio;
  // Everything the firm can raise, raised: each holding is
  // sold at its sacrifice realization — nine tenths of the
  // morning's standing price (Decision 104), the figure the
  // judgment itself was read at, taken through the one
  // computation the judgment reads — its gain or loss
  // recorded as the engine records a sale's, and no
  // commission taken: a settlement, not a trade. A holding
  // with no price on the morning contributes nothing and
  // goes with the rest — the creditors take the book as it
  // stands, and the reduced firm opens with no positions.
  final List<Position> positions = portfolio.positions.values.toList();
  for (final Position position in positions) {
    final int proceeds = bankruptcyPositionProceedsCents(
      engine: engine,
      position: position,
      today: today,
    );
    final int basis = portfolio.applySale(
      companyID: position.companyID,
      shares: position.shares,
    );
    portfolio.recordRealizedGain(proceeds - basis);
    if (proceeds > 0) {
      portfolio.creditCash(proceeds);
    }
  }
  // The ventures are realized with the firm's own book (the
  // venture desk build): an open holding is worth what it
  // stands marked at on the judgment morning, and that value
  // is raised into the firm's cash before the wage priority
  // is computed — the priority is paid from everything the
  // firm can raise. A settled holding is history and raises
  // nothing. A holding's unpaid pledge is discharged with
  // the rest of the old book's debts: the claim stood against
  // the firm as it was, and the reduced firm opens with no
  // venture standing. The book is cleared, as the fixtures
  // are cleared below.
  int ventureRealizedCents = 0;
  bool ventureBookStood = false;
  if (ventures != null) {
    ventureBookStood = ventures.holdings.isNotEmpty;
    for (final VentureHolding holding in ventures.holdings) {
      if (!holding.settled && holding.valueCents > 0) {
        ventureRealizedCents += holding.valueCents;
      }
    }
    if (ventureRealizedCents > 0) {
      portfolio.creditCash(ventureRealizedCents);
    }
    ventures.holdings.clear();
  }
  // The wage priority is paid first (Decision 105): every
  // broker's claim — the owing of the last three months, up
  // to the statute's cap — is paid from the cash the sale
  // raised, in roster order, before the firm keeps
  // anything. No reserve is held back (Decision 102): what
  // remains after the priority is the reduced firm's
  // opening capital.
  int priorityPaidCents = 0;
  if (house != null) {
    final List<BankruptcyPriorityPayment> payments =
        bankruptcyPriorityPayments(
          house: house,
          judgedOn: judgment.judgedOn,
          availableCents: portfolio.cashCents,
        );
    for (final BankruptcyPriorityPayment payment in payments) {
      priorityPaidCents += payment.paidCents;
    }
    if (priorityPaidCents > 0) {
      portfolio.debitCash(priorityPaidCents);
    }
  }
  final int kept = portfolio.cashCents;
  // The rest of the payroll owing is discharged in the
  // judgment: what the priority did not pay does not follow
  // the reduced firm, and it opens owing nothing. The
  // fixtures go with the old rooms — the office steps down
  // to plainer rooms, and what the office holds stands
  // empty.
  if (house != null) {
    for (final StaffBroker broker in house.brokers) {
      broker.salaryOwedCents = 0;
      broker.shareOwedCents = 0;
    }
    house.fixtures.clear();
  }
  // The standing is lost (Decision 86: regard falls hardest
  // on bankruptcy): every open client's standing falls to
  // the draft ceiling, the fall dated in the account's own
  // record; the pooled book's trust falls with it. A closed
  // account's record is history and is not rewritten.
  if (book != null) {
    for (final ClientAccountState account in book.openAccounts) {
      if (account.standing > kBankruptcyStandingCeiling) {
        account.standing = kBankruptcyStandingCeiling;
        account.history.add(
          ClientHistoryEntry(date: today, text: kBankruptcyStandingLine),
        );
      }
    }
    if (book.pooled.standing > kBankruptcyStandingCeiling) {
      book.pooled.standing = kBankruptcyStandingCeiling;
    }
  }
  final BankruptcyEvent event = BankruptcyEvent(
    judgment: judgment,
    resolvedOn: today,
    road: BankruptcyRoad.carryOn,
  );
  record.events.add(event);
  record.pendingJudgment = null;
  // The memorandum states the settlement plainly: what the
  // priority paid, and what was discharged (Decision 105).
  final int dischargedCents =
      judgment.totalOwedCents - priorityPaidCents;
  final String prioritySentence;
  if (house == null) {
    prioritySentence = 'The payroll owing of '
        '${formatCents(judgment.totalOwedCents)} was '
        'discharged.';
  } else if (priorityPaidCents > 0 && dischargedCents > 0) {
    prioritySentence = 'Of the payroll owing, '
        '${formatCents(priorityPaidCents)} was paid to the '
        'brokers first, under the wage priority — no broker '
        'more than '
        '${formatCents(bankruptcyWagePriorityCapCents(judgment.judgedOn))}, '
        'and only the owing of the '
        '${bankruptcyWagePriorityWindowWords(judgment.judgedOn)} '
        'counted — and the remaining '
        '${formatCents(dischargedCents)} was discharged.';
  } else if (priorityPaidCents > 0) {
    prioritySentence = 'The whole payroll owing of '
        '${formatCents(priorityPaidCents)} was paid to the '
        'brokers first, under the wage priority — no broker '
        'more than '
        '${formatCents(bankruptcyWagePriorityCapCents(judgment.judgedOn))}, '
        'and only the owing of the '
        '${bankruptcyWagePriorityWindowWords(judgment.judgedOn)} '
        'counted.';
  } else {
    prioritySentence = 'The wage priority could not be '
        'paid — the sale raised nothing — and the whole '
        'payroll owing of '
        '${formatCents(judgment.totalOwedCents)} was '
        'discharged.';
  }
  final String ventureSentence = ventureBookStood
      ? 'The ventures were realized at their standing marks '
          'for ${formatCents(ventureRealizedCents)}, and the '
          'pledges unpaid were discharged with the rest. '
      : '';
  // The judgment's terms in their date's own form (Decision
  // 110 and the section 60(e) ruling): the wage priority's
  // citation keys to September 22, 1938, and from that
  // morning the customers stand in Section 60(e)'s form —
  // stated here as language and legal shape, Decision 98's
  // wall standing: no client holding entered this sale.
  // From December 30, 1970 the terms also name the
  // Securities Investor Protection Corporation at its full
  // enacted strength (Decision 127: language and
  // announcement only — bankruptcySipcSentence carries the
  // words and the documented reason no figure moves).
  final String termsSentence =
      'The wage priority stands at '
      '${bankruptcyWagePriorityCitation(judgment.judgedOn)} '
      '${wagePriorityReformApplies(judgment.judgedOn) ? 'of the Bankruptcy Code' : 'of the Bankruptcy Act'}, on '
      '${bankruptcyWagePriorityClause(judgment.judgedOn)}, '
      '${bankruptcyWagePriorityRank(judgment.judgedOn)} in '
      'the order of payment. '
      '${customerFundFormApplies(judgment.judgedOn) ? 'The customers of the firm stand under Section 60(e): one class upon a single and separate fund, sharing ratably on their net equities as of the bankruptcy date, their identified property reclaimable outright \u2014 and no client holding entered this sale, the wall of this house standing as it has always stood. ' : ''}'
      '${bankruptcySipcSentence(judgment.judgedOn)}'
      '${judgment.capitalTest ? 'The judgment stands on the capital test of ${capitalTestRuleName(judgment.judgedOn)}: aggregate indebtedness of ${formatCents(judgment.indebtednessCents)} against a net capital of ${formatCents(judgment.netCapitalCents)} at the annual computation. ' : ''}';
  if (tray != null && banks != null) {
    addHouseMemorandum(
      tray: tray,
      banks: banks,
      firmSeed: firmSeed,
      id: 'memo-bankruptcy-carry-on-${today.serialDay}',
      date: today,
      subject: 'The Firm Carries On',
      fact:
          'The name over the door stays. The firm sold its '
          'own holdings at sacrifice prices. '
          '$prioritySentence '
          '$ventureSentence'
          '$termsSentence'
          'The office stands in plainer rooms. The capital '
          'stands at ${formatCents(kept)}, and the standing '
          'with clients stands Shaky, to be earned back.',
    );
  }
  return event;
}

/// The outcome of a restart: the new firm's session and its
/// tour, the Legacy entry the closing wrote, and the two
/// standings the screen states plainly where either failed —
/// the closing's place in the dynasty's record, and the new
/// firm's settled tour.
class BeginAgainOutcome {
  const BeginAgainOutcome({
    required this.session,
    required this.tour,
    required this.entry,
    required this.legacyRecorded,
    required this.tourSettled,
    required this.oldBookRemoved,
  });

  /// The new firm's session, opened and written.
  final FirmSession session;

  /// The new firm's assistant tour: its record stands
  /// settled (everything learned stays learned), and the
  /// tour is built so the office carries it as the restore
  /// route's offices carry theirs.
  final AssistantTour tour;

  /// The closed book's entry in the dynasty's record.
  final LegacyEntry entry;

  /// Whether the entry stands written in the Legacy record.
  final bool legacyRecorded;

  /// Whether the new firm's tour stands recorded settled.
  final bool tourSettled;

  /// Whether the old firm's own save file stands removed.
  final bool oldBookRemoved;
}

/// Begins a judged firm again at the era's start (Decision
/// 8, Mockup 18): a new book opens in January 1926 under the
/// same name and the same family — the head broker and the
/// assistant of the closed book, at the era's opening
/// posture for its difficulty — and the old book closes:
/// its closing is written into the dynasty's Legacy record,
/// its session is retired, and its files are removed. The
/// new firm is founded exactly as a founding founds (the
/// first step onto January 2, the weekly pace restored, the
/// book, tray, household, and bankruptcy record seated
/// beside it), and its founding write lands before the old
/// book's files go, so the dynasty is never without a book
/// standing in the store.
Future<BeginAgainOutcome> beginAgainFromBankruptcy({
  required FirmSession oldSession,
  required SaveServices services,
}) async {
  final GameEngine oldEngine = oldSession.engine;
  final GameDate today = oldEngine.clock.currentDate;
  final GameSave oldSave = oldEngine.makeSave(
    firmID: oldSession.firmID,
    firmName: oldSession.firmName,
  );
  final MarketDataPack pack = oldEngine.pack;

  // The new book's identity stands first, and its tour is
  // settled against it before the book exists: everything
  // learned stays learned (Mockup 18), and the assistant of
  // the new book does not offer to teach the game again.
  final String freshFirmID = newFirmID();
  bool tourSettled = true;
  try {
    await services.preferences.markTourSettled(freshFirmID);
  } catch (_) {
    tourSettled = false;
  }
  final ClientRoster roster = await loadClientRoster();
  final LineBanks banks = await loadLineBanks();
  CircleRoster? circleRoster;
  try {
    circleRoster = await loadCircleRoster();
  } catch (_) {
    circleRoster = null;
  }
  RivalRoster? rivalRoster;
  try {
    rivalRoster = await loadRivalRoster();
  } catch (_) {
    rivalRoster = null;
  }

  final GameEngine engine = GameEngine(
    config: GameConfig(
      seed: entropySeed(),
      difficulty: oldSave.config.difficulty,
      // The street stands across the dynasty's fall (the
      // rivals build): the new book opens under the same
      // count of rival houses the closed firm chose, dealt
      // fresh from the new run's seed.
      rivalCount: oldSave.config.rivalCount,
    ),
    pack: pack,
    headBroker: oldSave.headBroker,
    assistant: oldSave.assistant,
  );
  // The founding's own first step (Decision 81): onto
  // January 2, 1926, the first trading day, with the weekly
  // pace restored before play begins.
  engine.setGranularity(StepGranularity.daily);
  engine.step();
  engine.setGranularity(StepGranularity.weekly);
  final GameDate openedOn = engine.clock.currentDate;

  final FirmSession session = FirmSession(
    engine: engine,
    firmName: oldSession.firmName,
    firmID: freshFirmID,
    services: services,
  );
  // The new firm stands in the closed firm's century
  // (Decisions 136 and 137): a bankruptcy ends a firm, never
  // its data set — the restart is founded on the old session's
  // own pack, and its record names the same set beside its
  // save, so the dynasty's next book opens in the century the
  // fallen one stood in.
  session.dataSet = oldSession.dataSet;
  // The new book's pack sequence opens on the pack it stands
  // on (the playthrough fix build): the restart is founded
  // on the closed firm's own pack, as the data set comment
  // above states, and its sequence names that pack first —
  // the chain takes the later eras' packs up at the new
  // book's own changeovers, forward from where it stands.
  session.packSequence = <String>[pack.packID];
  session.clientBook = seedClientBook(
    roster: roster,
    difficulty: oldSave.config.difficulty,
    openedOn: openedOn,
  );
  session.messageTray = seedMessageTray(openedOn: openedOn);
  session.turnObserver = () {
    final ClientBookState? book = session.clientBook;
    if (book != null) {
      reconcileClientBook(book, roster, engine.clock.currentDate);
    }
    final MessageTrayState? tray = session.messageTray;
    if (book != null && tray != null) {
      reconcileTray(
        tray: tray,
        book: book,
        roster: roster,
        banks: banks,
        world: TrayWorld(
          firmSeed: engine.config.seed,
          firmName: session.firmName,
          firmCashCents: engine.firmPortfolio.cashCents,
          pack: pack,
        ),
        today: engine.clock.currentDate,
      );
    }
    // The restarted firm's circle is brought forward with
    // its tray (the inner circle build), where the circle
    // roster stands: a fresh circle, as the book above is
    // fresh, judged by the same reconciliation the founding
    // runs.
    final InnerCircleState? circle = session.circle;
    final CircleRoster? standingCircleRoster = circleRoster;
    if (book != null &&
        tray != null &&
        circle != null &&
        standingCircleRoster != null) {
      reconcileInnerCircle(
        circle: circle,
        circleRoster: standingCircleRoster,
        book: book,
        clientRoster: roster,
        tray: tray,
        banks: banks,
        engine: engine,
        house: session.house,
        bankruptcy: session.bankruptcy,
        today: engine.clock.currentDate,
        rivals: session.rivals,
      );
    }
    // The restarted firm's venture book is brought forward
    // after its circle and ahead of its era record (the
    // venture desk build), as at the founding: a fresh book,
    // as the book above is fresh, its closings called and
    // its stages landed by the same reconciliation.
    final VentureBookState? ventureBook = session.ventures;
    if (ventureBook != null) {
      reconcileVentures(
        book: ventureBook,
        engine: engine,
        today: engine.clock.currentDate,
        tray: session.messageTray,
        banks: banks,
        firmSeed: engine.config.seed,
      );
    }
    // The era record is brought forward last of all (the era
    // report card build), as at the founding.
    final EraState? era = session.era;
    if (era != null) {
      reconcileEraState(
        era: era,
        engine: engine,
        book: book,
        circle: circle,
      );
    }
  };
  session.house = seedHouseState(
    openedOn: openedOn,
    headBrokerName: engine.headBroker.customization.displayName,
  );
  session.turnSettler = () {
    final HouseState? standingHouse = session.house;
    if (standingHouse != null) {
      settleHousePayroll(
        engine: engine,
        house: standingHouse,
        today: engine.clock.currentDate,
        tray: session.messageTray,
        banks: banks,
        firmSeed: engine.config.seed,
      );
      // The fixture leases settle after the payroll in the
      // same chain (lib/house.dart). The judgment below reads
      // the payroll owing, as its terms stand; the rent's
      // owing is the leases' own book and does not enter it.
      settleFixtureLeases(
        engine: engine,
        house: standingHouse,
        today: engine.clock.currentDate,
        tray: session.messageTray,
        banks: banks,
        firmSeed: engine.config.seed,
      );
    }
    // The client accounts settle in the same chain (the
    // playthrough fix build), as at the founding: their own
    // crossings credited to their own accounts, and the
    // circle's over the same interval.
    final ClientBookState? standingBook = session.clientBook;
    if (standingBook != null) {
      final ({GameDate from, GameDate through})? settled =
          settleClientBookAccounts(
            engine: engine,
            book: standingBook,
            roster: roster,
            today: engine.clock.currentDate,
          );
      final InnerCircleState? standingCircle = session.circle;
      if (settled != null && standingCircle != null) {
        settleCircleAccounts(
          engine: engine,
          circle: standingCircle,
          circleRoster: circleRoster,
          from: settled.from,
          through: settled.through,
        );
      }
    }
  };
  session.bankruptcy = BankruptcyState(businessBeganOn: openedOn);
  wireBankruptcyJudge(session, banks);
  // The restarted firm's circle seats fresh beside its
  // record (the inner circle build): the closed firm's
  // circle closed with it, and the new firm's name in the
  // circle is its own to make.
  session.circle = seedInnerCircle(openedOn: openedOn);
  // The restarted firm's era record seats fresh beside its
  // circle (the era report card build): the closed firm's eras
  // closed with it — the dynasty's account of them stands in
  // the Legacy record — and the new firm's first era opens on
  // its founding morning with its own baselines.
  session.era = seedEraState(
    engine: engine,
    openedOn: openedOn,
    book: session.clientBook,
    circle: session.circle,
  );
  // The restarted firm's street seats beside its era record
  // (the rivals build): the same count the closed firm stood
  // under, dealt from the new run's seed where the roster
  // stands — the houses are the street's, not the fallen
  // firm's, and their ledger opens empty with the new book.
  final RivalRoster? standingRivalRoster = rivalRoster;
  if (standingRivalRoster != null) {
    session.rivals = seatRivals(
      roster: standingRivalRoster,
      firmSeed: engine.config.seed,
      count: engine.config.rivalCount,
      seatedOn: openedOn,
    );
  }
  // The restarted firm's venture book seats fresh beside its
  // street (the venture desk build): the closed firm's
  // ventures closed with it — realized or discharged in its
  // own settlement — and the new firm opens with the standing
  // book of the drawing, as a founding does.
  session.ventures = seedVentureBook(openedOn: openedOn);
  await session.open();

  // The closing stands in the dynasty's record: the Legacy
  // entry is written after the new book stands, so a failure
  // here never strands the dynasty without a firm.
  final LegacyEntry entry = LegacyEntry(
    firmName: oldSession.firmName,
    headBrokerName: oldSave.headBroker.customization.displayName,
    difficulty: oldSave.config.difficulty.rawValue,
    openedOn:
        oldSession.house?.openedOn ??
        oldSession.clientBook?.openedOn ??
        openedOn,
    closedOn: today,
    road: BankruptcyRoad.beginAgain,
    restartedOn: openedOn,
  );
  bool legacyRecorded = true;
  try {
    LegacyRecord legacy = LegacyRecord();
    try {
      legacy = await services.store.loadLegacyRecord();
    } catch (_) {
      // No book has closed before: the record opens here.
    }
    legacy.entries.add(entry);
    await services.store.saveLegacyRecord(legacy);
  } catch (_) {
    legacyRecorded = false;
  }

  // The old book closes: its save chain drains, its session
  // retires so the old office's closing writes nothing, and
  // its files are removed — the firm file itself stated in
  // the outcome, the companions best effort, as the Your
  // Firms Remove removes them.
  await oldSession.saveNow();
  oldSession.retire();
  bool oldBookRemoved = true;
  try {
    await services.store.deleteFirm(oldSession.firmID);
  } catch (_) {
    oldBookRemoved = false;
  }
  try {
    await services.store.deleteClientBook(oldSession.firmID);
  } catch (_) {
    // Best effort only, as stated above.
  }
  try {
    await services.store.deleteMessageTray(oldSession.firmID);
  } catch (_) {
    // Best effort only, as stated above.
  }
  try {
    await services.store.deleteHouseState(oldSession.firmID);
  } catch (_) {
    // Best effort only, as stated above.
  }
  try {
    await services.store.deleteBankruptcyState(oldSession.firmID);
  } catch (_) {
    // Best effort only, as stated above.
  }
  try {
    await services.store.deleteCircleState(oldSession.firmID);
  } catch (_) {
    // Best effort only, as stated above.
  }
  try {
    await services.store.deleteEraState(oldSession.firmID);
  } catch (_) {
    // Best effort only, as stated above.
  }
  try {
    await services.store.deleteRivalsState(oldSession.firmID);
  } catch (_) {
    // Best effort only, as stated above.
  }
  try {
    await services.store.deleteVentureBook(oldSession.firmID);
  } catch (_) {
    // Best effort only, as stated above.
  }
  try {
    await services.store.deleteOfferingBook(oldSession.firmID);
  } catch (_) {
    // Best effort only, as stated above.
  }
  try {
    await services.store.deleteDataSetRecord(oldSession.firmID);
  } catch (_) {
    // Best effort only, as stated above.
  }
  try {
    await services.store.deletePackSequenceRecord(oldSession.firmID);
  } catch (_) {
    // Best effort only, as stated above.
  }

  final AssistantTour tour = AssistantTour(
    engine: engine,
    firmID: freshFirmID,
    services: services,
    recordsPending: true,
  );
  unawaited(tour.load());
  return BeginAgainOutcome(
    session: session,
    tour: tour,
    entry: entry,
    legacyRecorded: legacyRecorded,
    tourSettled: tourSettled,
    oldBookRemoved: oldBookRemoved,
  );
}

/// Presents the bankruptcy screen where a judgment stands
/// against the session's firm: the judgment is written first,
/// whatever cadence the player chose (Decision 80) — a
/// judgment is not ordinary play state, and the screen the
/// game stops at must stand on the saved record as it stands
/// on the living one — and the screen is pushed over
/// whatever screen the step was taken from. No judgment, no
/// screen: the call is the Advance control's and the
/// office's standing check, and both make it freely.
Future<void> presentBankruptcy(
  BuildContext context,
  FirmSession session,
) async {
  if (session.bankruptcy?.pendingJudgment == null) {
    return;
  }
  await session.saveNow();
  if (!context.mounted) {
    return;
  }
  await Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (BuildContext context) {
        return BankruptcyPage(session: session);
      },
    ),
  );
}

/// The bankruptcy screen of Mockup 18: the moment named
/// plainly in the navy band, the morning's date beneath it,
/// the statement in the house voice, the state of the house
/// in words and figures, and the two roads — Carry On With
/// a Reduced Firm, Begin Again at the Era's Start — each
/// with its terms stated in figures and its button in the
/// ruled shortened form. The screen carries no back step and
/// no Advance control: time has stopped, and the choice is
/// the only way forward. It is a core flow, and its
/// semantics stand in full: every heading a header, every
/// figure in words as well as figures, no meaning carried
/// by color alone.
class BankruptcyPage extends StatefulWidget {
  const BankruptcyPage({super.key, required this.session});

  /// The judged firm's session: the engine, the book, the
  /// household, and the record the choice resolves.
  final FirmSession session;

  @override
  State<BankruptcyPage> createState() => _BankruptcyPageState();
}

class _BankruptcyPageState extends State<BankruptcyPage> {
  FirmSession get _session => widget.session;
  GameEngine get _engine => widget.session.engine;

  /// The judgment this screen was presented for, taken as
  /// the screen stands: the screen states THIS judgment's
  /// figures, and a road taken clears the record's standing
  /// judgment as it is worked — the screen's own account of
  /// the morning does not move under it while the working
  /// lands.
  late final BankruptcyJudgment _judgment;

  /// The line banks, for the memoranda the roads lay: a load
  /// that fails leaves the memoranda unmade and the roads
  /// themselves untouched — the founding gate is where a
  /// banks failure is stated.
  LineBanks? _banks;

  /// A road is being taken: both buttons stand down until
  /// the taking lands, so a choice is made once.
  bool _working = false;

  @override
  void initState() {
    super.initState();
    _judgment = _session.bankruptcy!.pendingJudgment!;
    _session.onSaveError = (String message) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(message)));
      }
    };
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

  Future<void> _carryOn() async {
    if (_working) {
      return;
    }
    setState(() {
      _working = true;
    });
    applyCarryOn(
      engine: _engine,
      record: _session.bankruptcy!,
      today: _engine.clock.currentDate,
      book: _session.clientBook,
      house: _session.house,
      tray: _session.messageTray,
      banks: _banks,
      firmSeed: _engine.config.seed,
      ventures: _session.ventures,
    );
    // The resolution stands in the state at once, and its
    // write follows in the session's chain before the screen
    // gives the firm back — both sides of the event stand on
    // the saved record, as the tests of the save require.
    await _session.saveNow();
    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  Future<void> _beginAgain() async {
    if (_working) {
      return;
    }
    setState(() {
      _working = true;
    });
    final BeginAgainOutcome outcome = await beginAgainFromBankruptcy(
      oldSession: _session,
      services: _session.services,
    );
    if (!mounted) {
      return;
    }
    if (!outcome.legacyRecorded ||
        !outcome.oldBookRemoved ||
        !outcome.tourSettled) {
      final List<String> missed = <String>[
        if (!outcome.legacyRecorded)
          'the closing could not be written into the '
              'dynasty record',
        if (!outcome.oldBookRemoved)
          'the old firm could not be removed from the book',
        if (!outcome.tourSettled)
          'the new firm could not be marked as taught',
      ];
      await showPlainMessage(
        context,
        title: 'The New Book',
        message:
            'The new book stands open, and one part of the '
            'closing did not land: ${missed.join('; ')}. The '
            'game goes on from the new book.',
      );
      if (!mounted) {
        return;
      }
    }
    // The whole stack gives way to the title, and the new
    // firm's office opens over it: the old book is closed,
    // and no road leads back into it. The new session closes
    // as its office closes, as every office's session does.
    final NavigatorState nav = Navigator.of(context);
    nav.popUntil((Route<dynamic> route) => route.isFirst);
    await nav.push(
      MaterialPageRoute<void>(
        builder: (BuildContext context) {
          return OfficePage(session: outcome.session, tour: outcome.tour);
        },
      ),
    );
    await outcome.session.close();
  }

  @override
  Widget build(BuildContext context) {
    final BankruptcyJudgment judgment = _judgment;
    final GameDate today = _engine.clock.currentDate;
    final Difficulty difficulty = _engine.config.difficulty;
    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: kPaperCream,
        appBar: AppBar(
          backgroundColor: kBrandNavy,
          foregroundColor: kBrassGold,
          automaticallyImplyLeading: false,
          title: Text(
            'Bankruptcy',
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
                constraints: const BoxConstraints(maxWidth: 920),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 28,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      _buildBand(),
                      const SizedBox(height: 18),
                      Text(
                        formatMonthYear(judgment.judgedOn),
                        textAlign: TextAlign.center,
                        style: brandSerif(
                          fontSize: 18,
                          color: kInkBrown,
                          letterSpacing: 3,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        judgment.closesFirm
                            ? 'The cash is gone, the holdings are '
                                  'gone, and there is nothing left '
                                  'to settle with. The obligations '
                                  'stand owing against a firm that '
                                  'holds nothing at all. It happens '
                                  'to careful houses in hard years, '
                                  'and it has happened to this one. '
                                  'The firm is closed. What matters '
                                  'now is the new book.'
                            : judgment.capitalTest
                            ? 'The annual computation has been '
                                  'read under '
                                  '${capitalTestRuleName(judgment.judgedOn)}, '
                                  'and the firm\u2019s aggregate '
                                  'indebtedness stands beyond '
                                  'what the rule allows of its '
                                  'net capital. The rule carries '
                                  'no cure window. What matters '
                                  'now is the choice in front of '
                                  'you.'
                            : 'The cash is gone, and the obligations '
                                  'coming due are larger than everything '
                                  'the firm can raise. It happens to '
                                  'careful houses in hard years, and it '
                                  'has happened to this one. What matters '
                                  'now is the choice in front of you.',
                        textAlign: TextAlign.center,
                        style: brandSerif(
                          fontSize: 17.5,
                          color: kInkBrown,
                          height: 1.55,
                        ),
                      ),
                      const SizedBox(height: 22),
                      _buildFacts(judgment, today),
                      const SizedBox(height: 26),
                      _buildRoads(judgment, difficulty),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// The navy band of Mockup 18: the moment named plainly,
  /// in gold serif, as the screen's header.
  Widget _buildBand() {
    return Container(
      color: kBrandNavy,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
      child: Semantics(
        header: true,
        child: Text(
          'The Firm Cannot Meet Its Obligations',
          textAlign: TextAlign.center,
          style: brandSerif(
            fontSize: 30,
            color: kBrassGold,
            fontWeight: FontWeight.w600,
            height: 1.25,
          ),
        ),
      ),
    );
  }

  /// The state of the house, in words and figures: the cash,
  /// the owing in its two parts, the holdings at their
  /// sacrifice realization, everything the firm can raise,
  /// and the shortfall the judgment stands on — every figure
  /// read from the judgment the settlement recorded, none
  /// recomputed for the screen.
  Widget _buildFacts(BankruptcyJudgment judgment, GameDate today) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFFBF5E3),
        border: Border.all(color: kBrassGold, width: 1.5),
        borderRadius: BorderRadius.circular(6),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Semantics(
            header: true,
            child: Text(
              'The State of the House',
              style: brandSerif(
                fontSize: 16,
                color: kInkBrown,
                fontWeight: FontWeight.w600,
                letterSpacing: 2,
              ),
            ),
          ),
          const SizedBox(height: 10),
          _factRow('Firm Cash', formatCents(judgment.cashCents)),
          _factRow(
            'Payroll Owing',
            formatCents(judgment.totalOwedCents),
          ),
          _factRow(
            'Of Salary',
            formatCents(judgment.salaryOwedCents),
          ),
          _factRow(
            'Of Commission Share',
            formatCents(judgment.shareOwedCents),
          ),
          _factRow(
            "The Firm's Holdings, at the Prices of "
            '${formatFullDate(today)}, Less the Sacrifice '
            'Tenth',
            formatCents(judgment.holdingsValueCents),
          ),
          _factRow(
            'Everything the Firm Can Raise',
            formatCents(judgment.raisableCents),
          ),
          _factRow(
            'The Shortfall',
            formatCents(judgment.shortfallCents),
            rust: true,
          ),
          if (judgment.capitalTest) ...<Widget>[
            _factRow(
              'Aggregate Indebtedness, at the Annual '
              'Computation',
              formatCents(judgment.indebtednessCents),
            ),
            _factRow(
              'Net Capital, at the Annual Computation',
              formatCents(judgment.netCapitalCents),
              rust: true,
            ),
          ],
        ],
      ),
    );
  }

  Widget _factRow(String label, String value, {bool rust = false}) {
    return Padding(
      padding: const EdgeInsets.only(top: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: <Widget>[
          Expanded(
            child: Text(
              label,
              style: brandSerif(fontSize: 15.5, color: kInkBrown),
            ),
          ),
          Text(
            value,
            style: brandSerif(
              fontSize: 15.5,
              color: rust ? kEraDeepRust : kInkBrown,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  /// The closing form of the screen (the playthrough fix
  /// build): where the judgment closes the firm, the closing
  /// is stated plainly — nothing left to settle with, the
  /// owing discharged against the closed firm, the closing
  /// to stand in the dynasty's Legacy record — and the one
  /// road there is stands below it: the new book. The state
  /// of the house above is the closing account, read in this
  /// screen's own form, as it stands on the judgment.
  Widget _buildClosing(
    BankruptcyJudgment judgment,
    Difficulty difficulty,
  ) {
    final Widget beginAgain = _roadPanel(
      heading: "Begin Again at the Era's Start",
      body:
          'The old book closes, and a new book opens in '
          'January 1926. The family and the name carry over, '
          'and everything learned stays learned. The '
          'positions, the clients, and the capital of the '
          'closed firm are gone.',
      terms:
          'The terms, in figures: the new book opens with '
          '${formatCents(difficulty.startingCapitalCents)}, '
          'the ${bankruptcyDifficultyWord(difficulty)} '
          'starting capital, and the opening clients of a '
          'new firm. The closed firm\u2019s owing of '
          '${formatCents(judgment.totalOwedCents)} dies with '
          'the closed firm.'
          '${bankruptcySipcSentence(judgment.judgedOn)}',
      buttonLabel: 'Begin Again',
      buttonSemantics: "Begin Again at the Era's Start",
      onPressed: _working ? null : _beginAgain,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(
          'The Firm Is Closed',
          style: brandSerif(
            fontSize: 17,
            color: kBrandNavy,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'There is nothing left to settle with: no cash in '
          'the house, no holding that raises anything at a '
          'sacrifice price, no venture standing at a mark. A '
          'settlement could raise nothing and pay nothing, '
          'and a firm opened on nothing would meet this same '
          'judgment at the next settlement, and at every one '
          'after it. So the firm is closed. Its owing is '
          'discharged against the closed firm, and its '
          'closing is written into the dynasty\u2019s record '
          'when the new book opens. The road below is the '
          'road there is.',
          style: brandSerif(fontSize: 16, color: kInkBrown, height: 1.5),
        ),
        const SizedBox(height: 16),
        beginAgain,
      ],
    );
  }

  /// The two roads, side by side where the window holds
  /// them and one above the other where it does not — the
  /// mockup's panels, each with its heading, its words, its
  /// terms in figures, and its button.
  Widget _buildRoads(
    BankruptcyJudgment judgment,
    Difficulty difficulty,
  ) {
    // The terminus (the playthrough fix build): a judgment
    // that closes the firm presents the closing, not the
    // roads — there is no Carry On from nothing.
    if (judgment.closesFirm) {
      return _buildClosing(judgment, difficulty);
    }
    // The Carry On figures, read from the judgment and the
    // house's own record by the settlement's one
    // computation (Decision 105): what the wage priority
    // pays, what is discharged, and what the firm opens
    // with — the screen states the settlement the road
    // will run, as the settlement will run it.
    final HouseState? house = _session.house;
    int priorityPaidCents = 0;
    if (house != null) {
      final List<BankruptcyPriorityPayment> payments =
          bankruptcyPriorityPayments(
            house: house,
            judgedOn: judgment.judgedOn,
            availableCents: judgment.raisableCents,
          );
      for (final BankruptcyPriorityPayment payment in payments) {
        priorityPaidCents += payment.paidCents;
      }
    }
    final int dischargedCents =
        judgment.totalOwedCents - priorityPaidCents;
    final int keptCents = judgment.raisableCents - priorityPaidCents;
    // The corporate form's consequence (Decision 116): a
    // firm that stands incorporated at its judgment does not
    // carry on — the settlement stops at the corporation's
    // own capital and assets, the corporation is wound up,
    // and the book closes on the Begin Again road alone.
    final BankruptcyState? record = _session.bankruptcy;
    final bool incorporated =
        record != null && !corporateCarryOnStands(record, judgment);
    if (incorporated) {
      final Widget woundUp = _roadPanel(
        heading: "Begin Again at the Era's Start",
        body:
            'The house stands incorporated, and the '
            'settlement stops at the corporation\u2019s own '
            'capital and assets: there is no backstop behind '
            'the corporation to carry a reduced firm forward. '
            'The corporation is wound up — its own holdings '
            'are sold at sacrifice prices, the brokers are '
            'paid first from what the sale raises under the '
            'wage priority, and the rest of the owing is '
            'discharged against the corporation alone. The '
            'dynasty\u2019s exposure ends at the corporation\u2019s '
            'door, and a new book opens in January 1926.',
        terms:
            'The terms, in figures: everything the '
            'corporation can raise comes to '
            '${formatCents(judgment.raisableCents)}. Of the '
            'payroll owing, ${formatCents(priorityPaidCents)} '
            'is paid to the brokers first, under the wage '
            'priority — no broker more than '
            '${formatCents(bankruptcyWagePriorityCapCents(judgment.judgedOn))}, '
            'and only the owing of the '
            '${bankruptcyWagePriorityWindowWords(judgment.judgedOn)} '
            'counted — and the remaining '
            '${formatCents(dischargedCents)} is discharged '
            'against the corporation alone. The new book '
            'opens with '
            '${formatCents(difficulty.startingCapitalCents)}, '
            'the ${bankruptcyDifficultyWord(difficulty)} '
            'starting capital.'
            '${bankruptcySipcSentence(judgment.judgedOn)}',
        buttonLabel: 'Begin Again',
        buttonSemantics: "Begin Again at the Era's Start",
        onPressed: _working ? null : _beginAgain,
      );
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(
            'The Corporate Form',
            style: brandSerif(
              fontSize: 17,
              color: kBrandNavy,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'This house took the corporate form, and its '
            'failure is the corporation\u2019s failure and no '
            'one else\u2019s. The Carry On road does not stand '
            'for a corporation: the road below is the road '
            'there is.',
            style: brandSerif(fontSize: 16, color: kInkBrown, height: 1.5),
          ),
          const SizedBox(height: 16),
          woundUp,
        ],
      );
    }
    final Widget carryOn = _roadPanel(
      heading: 'Carry On With a Reduced Firm',
      body:
          'The name over the door stays, and the family '
          'keeps the firm. The price is plain: the firm\u2019s '
          'own holdings are sold at sacrifice prices, '
          'standing with clients and with the street is '
          'lost, and the office steps down to plainer '
          'rooms. The firm continues, smaller and humbler, '
          'and earns its way back.',
      terms:
          'The terms, in figures: the firm\u2019s own holdings '
          'are sold at sacrifice prices, nine tenths of the '
          'morning\u2019s standing prices, and everything the '
          'firm can raise comes to '
          '${formatCents(judgment.raisableCents)}. Of the '
          'payroll owing, ${formatCents(priorityPaidCents)} '
          'is paid to the brokers first, under the wage '
          'priority — no broker more than '
          '${formatCents(bankruptcyWagePriorityCapCents(judgment.judgedOn))}, '
          'and only the owing of the '
          '${bankruptcyWagePriorityWindowWords(judgment.judgedOn)} '
          'counted — the remaining '
          '${formatCents(dischargedCents)} is discharged, '
          'and the firm opens with ${formatCents(keptCents)}. '
          'The fixtures leave with the old rooms, and every '
          'client standing falls to Shaky.'
          '${bankruptcySipcSentence(judgment.judgedOn)}',
      buttonLabel: 'Carry On',
      buttonSemantics: 'Carry On With a Reduced Firm',
      onPressed: _working ? null : _carryOn,
    );
    final Widget beginAgain = _roadPanel(
      heading: "Begin Again at the Era's Start",
      body:
          'The old book closes, and a new book opens in '
          'January 1926. The family and the name carry '
          'over, and everything learned stays learned. The '
          'positions, the clients, and the capital of the '
          'old book are gone.',
      terms:
          'The terms, in figures: the new book opens with '
          '${formatCents(difficulty.startingCapitalCents)}, '
          'the ${bankruptcyDifficultyWord(difficulty)} '
          'starting capital, and the opening clients of a '
          'new firm. The old book\'s owing of '
          '${formatCents(judgment.totalOwedCents)} dies with '
          'the old book.'
          '${bankruptcySipcSentence(judgment.judgedOn)}',
      buttonLabel: 'Begin Again',
      buttonSemantics: "Begin Again at the Era's Start",
      onPressed: _working ? null : _beginAgain,
    );
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        if (constraints.maxWidth >= 700) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(child: carryOn),
              const SizedBox(width: 20),
              Expanded(child: beginAgain),
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            carryOn,
            const SizedBox(height: 20),
            beginAgain,
          ],
        );
      },
    );
  }

  Widget _roadPanel({
    required String heading,
    required String body,
    required String terms,
    required String buttonLabel,
    required String buttonSemantics,
    required VoidCallback? onPressed,
  }) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: kEraRust, width: 1.5),
        borderRadius: BorderRadius.circular(6),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Semantics(
            header: true,
            child: Text(
              heading,
              textAlign: TextAlign.center,
              style: brandSerif(
                fontSize: 21,
                color: kEraRust,
                fontWeight: FontWeight.w600,
                height: 1.3,
              ),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            body,
            textAlign: TextAlign.center,
            style: brandSerif(
              fontSize: 16,
              color: kInkBrown,
              height: 1.55,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            terms,
            textAlign: TextAlign.center,
            style: brandSerif(
              fontSize: 14.5,
              color: kInkBrown.withValues(alpha: 0.85),
              height: 1.5,
            ),
          ),
          const SizedBox(height: 18),
          Center(
            child: DeskPlaque(
              label: buttonLabel,
              semanticsLabel: buttonSemantics,
              width: 220,
              height: 52,
              fontSize: 18,
              fill: kBrassGold,
              ink: kInkBrown,
              onPressed: onPressed,
            ),
          ),
        ],
      ),
    );
  }
}
