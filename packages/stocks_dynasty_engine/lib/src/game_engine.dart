/// The simulation core: configuration, order execution, stepping,
/// event pause, delisting resolution, and save capture.
///
/// Port of `GameEngine.swift`; the Swift source is the specification.
library;

import 'characters.dart';
import 'company.dart';
import 'corporate_actions.dart';
import 'deterministic_random.dart';
import 'game_date.dart';
import 'json_codec.dart';
import 'orders.dart';
import 'portfolio.dart';
import 'price_eighths.dart';
import 'save_state.dart';
import 'sorting.dart';

/// Difficulty, picked at new game. Difficulty defines the starting
/// position, per the design brief.
enum Difficulty {
  classroom('classroom'),
  standard('standard'),
  hardcore('hardcore');

  final String rawValue;
  const Difficulty(this.rawValue);

  /// Starting firm capital in cents, in 1926 dollars. TUNING figures,
  /// retuned by the Capital Retune Build of December 24, 2026 under the
  /// ruling of that day: Standard and Hardcore each take the smallest
  /// round figure at which the posture stands survivable across Era 1
  /// under defined ordinary play in both venture policies — never
  /// judged, never closed, and never standing at zero at a turn end.
  /// The ladder stood in CAPITAL-RETUNE-BUILD-2026-12-24-v1.md: at
  /// $13,000 both postures still touched zero in the take-all policy;
  /// at $14,000 both stand, thinnest $996.19. Classroom stands at its
  /// standing $25,000, which already survives both policies.
  int get startingCapitalCents {
    switch (this) {
      case Difficulty.classroom:
        return 2500000;
      case Difficulty.standard:
        return 1400000;
      case Difficulty.hardcore:
        return 1400000;
    }
  }

  AssistantGuidanceLevel get assistantGuidance {
    switch (this) {
      case Difficulty.classroom:
        return AssistantGuidanceLevel.full;
      case Difficulty.standard:
        return AssistantGuidanceLevel.standard;
      case Difficulty.hardcore:
        return AssistantGuidanceLevel.minimal;
    }
  }

  static Difficulty fromJson(Object? json) {
    final raw = asString(json, 'Difficulty');
    for (final value in Difficulty.values) {
      if (value.rawValue == raw) return value;
    }
    throw FormatException('Unknown Difficulty: $raw');
  }

  String toJson() => rawValue;
}

/// The choices that define one new game.
class GameConfig {
  /// The game seed, as a 64-bit pattern (Swift `UInt64`).
  final int seed;
  final Difficulty difficulty;

  /// Player-selected number of AI rival firms, from zero upward.
  final int rivalCount;
  final GameDate startDate;

  GameConfig({
    required this.seed,
    required this.difficulty,
    required int rivalCount,
    GameDate? startDate,
  })  : rivalCount = rivalCount < 0 ? 0 : rivalCount,
        startDate =
            startDate ?? const GameDate(year: 1926, month: 1, day: 1);

  factory GameConfig.fromJson(Object? json) {
    final map = asObject(json, 'GameConfig');
    return GameConfig(
      seed: asUInt64Bits(map['seed'], 'seed'),
      difficulty: Difficulty.fromJson(map['difficulty']),
      rivalCount: asInt(map['rivalCount'], 'rivalCount'),
      // Parity note (Bug Sweep N-6, Dec 19, 2026): a missing
      // startDate falls back to the constructor's 1926 default
      // here, where Swift's synthesized Codable requires the key
      // and rejects the object. The drift is harmless in
      // direction — Dart accepts an object Swift would reject,
      // never the reverse — and Dart's own encoder always writes
      // the key, so no Dart-written save can omit it.
      startDate: map['startDate'] == null
          ? null
          : GameDate.fromJson(map['startDate']),
    );
  }

  Map<String, Object?> toJson() => {
        'difficulty': difficulty.toJson(),
        'rivalCount': rivalCount,
        'seed': UnsignedInt64(seed),
        'startDate': startDate.toJson(),
      };

  @override
  bool operator ==(Object other) =>
      other is GameConfig &&
      other.seed == seed &&
      other.difficulty == difficulty &&
      other.rivalCount == rivalCount &&
      other.startDate == startDate;

  @override
  int get hashCode => Object.hash(seed, difficulty, rivalCount, startDate);
}

/// How a holding ended at delisting.
class DelistingResolution {
  final String companyID;
  final DelistingCause cause;
  final int shares;
  final int valuePerShareCents;

  /// Cash paid to the account, in cents.
  final int payoutCents;

  /// Gain against cost basis, in cents. Negative for a loss.
  final int realizedGainCents;
  final GameDate date;

  const DelistingResolution({
    required this.companyID,
    required this.cause,
    required this.shares,
    required this.valuePerShareCents,
    required this.payoutCents,
    required this.realizedGainCents,
    required this.date,
  });

  factory DelistingResolution.fromJson(Object? json) {
    final map = asObject(json, 'DelistingResolution');
    return DelistingResolution(
      companyID: asString(map['companyID'], 'companyID'),
      cause: DelistingCause.fromJson(map['cause']),
      shares: asInt(map['shares'], 'shares'),
      valuePerShareCents:
          asInt(map['valuePerShareCents'], 'valuePerShareCents'),
      payoutCents: asInt(map['payoutCents'], 'payoutCents'),
      realizedGainCents: asInt(map['realizedGainCents'], 'realizedGainCents'),
      date: GameDate.fromJson(map['date']),
    );
  }

  Map<String, Object?> toJson() => {
        'cause': cause.toJson(),
        'companyID': companyID,
        'date': date.toJson(),
        'payoutCents': payoutCents,
        'realizedGainCents': realizedGainCents,
        'shares': shares,
        'valuePerShareCents': valuePerShareCents,
      };

  @override
  bool operator ==(Object other) =>
      other is DelistingResolution &&
      other.companyID == companyID &&
      other.cause == cause &&
      other.shares == shares &&
      other.valuePerShareCents == valuePerShareCents &&
      other.payoutCents == payoutCents &&
      other.realizedGainCents == realizedGainCents &&
      other.date == date;

  @override
  int get hashCode => Object.hash(companyID, cause, shares, valuePerShareCents,
      payoutCents, realizedGainCents, date);
}

/// What happened during one clock step.
class StepReport {
  final GameDate newDate;

  /// Delistings resolved for the firm portfolio during the step.
  final List<DelistingResolution> resolutions;

  /// Corporate actions the step crossed for held companies, applied
  /// or recorded, in the order they took effect.
  final List<AppliedCorporateAction> corporateActions;

  /// The event the clock paused on, if the step stopped for an event.
  final MarketEvent? pausedEvent;

  /// True when the step ended in daily event mode.
  final bool enteredEventMode;

  StepReport({
    required this.newDate,
    required List<DelistingResolution> resolutions,
    List<AppliedCorporateAction> corporateActions = const [],
    required this.pausedEvent,
    required this.enteredEventMode,
  })  : resolutions = List.unmodifiable(resolutions),
        corporateActions = List.unmodifiable(corporateActions);

  /// The JSON form used by the golden files. Swift's StepReport is
  /// not Codable, so this shape is the port's own, defined here for
  /// the golden replay.
  Map<String, Object?> toJson() => {
        'corporateActions': [
          for (final action in corporateActions) action.toJson()
        ],
        'enteredEventMode': enteredEventMode,
        'newDate': newDate.toJson(),
        if (pausedEvent != null) 'pausedEvent': pausedEvent!.toJson(),
        'resolutions': [
          for (final resolution in resolutions) resolution.toJson()
        ],
      };

  static StepReport fromJson(Object? json) {
    final map = asObject(json, 'StepReport');
    return StepReport(
      newDate: GameDate.fromJson(map['newDate']),
      resolutions: [
        for (final resolution in asArray(map['resolutions'], 'resolutions'))
          DelistingResolution.fromJson(resolution)
      ],
      corporateActions: [
        for (final action
            in asArray(map['corporateActions'], 'corporateActions'))
          AppliedCorporateAction.fromJson(action)
      ],
      pausedEvent: map['pausedEvent'] == null
          ? null
          : MarketEvent.fromJson(map['pausedEvent']),
      enteredEventMode: map['enteredEventMode'] == true,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is StepReport &&
      other.newDate == newDate &&
      listEquals(other.resolutions, resolutions) &&
      listEquals(other.corporateActions, corporateActions) &&
      other.pausedEvent == pausedEvent &&
      other.enteredEventMode == enteredEventMode;

  @override
  int get hashCode => Object.hash(newDate, Object.hashAll(resolutions),
      Object.hashAll(corporateActions), pausedEvent, enteredEventMode);
}

/// The simulation core.
///
/// One engine runs one firm. The engine is deterministic: one data
/// pack, one seed, and one sequence of orders and steps always produce
/// one identical state. The engine knows nothing about any interface.
class GameEngine {
  final GameConfig config;

  /// The market record the engine stands on. The engine is
  /// founded (or restored) on one pack and reads every price,
  /// company, action, and event from it — and, since the
  /// playthrough fix build, the app layer may re-seat the
  /// engine on the next era's pack of the same data set at an
  /// era changeover ([reseatPack]): the one road by which the
  /// standing pack ever changes, taken between steps, never
  /// inside one. The Swift reference engine carries no
  /// reseat — its harness games stand on one pack entire, as
  /// this engine's golden scenarios do — so the reseat is the
  /// Dart engine's one documented divergence, and no standing
  /// behavior reads it: every figure the engine states is
  /// read from the pack it stands on at the stating.
  MarketDataPack _pack;

  /// The market record the engine stands on.
  MarketDataPack get pack => _pack;

  final CommissionSchedule commissions;

  final GameClock _clock;
  final Portfolio _firmPortfolio;
  final DeterministicRandom _random;
  OfficeCharacter headBroker;
  OfficeCharacter assistant;
  final List<DelistingResolution> _resolutionHistory;
  final List<AppliedCorporateAction> _corporateActionHistory;

  GameClock get clock => _clock;
  Portfolio get firmPortfolio => _firmPortfolio;
  DeterministicRandom get random => _random;

  /// Every resolution the firm portfolio has seen, in order.
  List<DelistingResolution> get resolutionHistory =>
      List.unmodifiable(_resolutionHistory);

  /// Every corporate action the firm portfolio has crossed, in order.
  List<AppliedCorporateAction> get corporateActionHistory =>
      List.unmodifiable(_corporateActionHistory);

  GameEngine({
    required this.config,
    required MarketDataPack pack,
    CommissionSchedule? commissions,
    required this.headBroker,
    required this.assistant,
  })  : _pack = pack,
        commissions = commissions ?? CommissionSchedule.nyseFixed,
        // Weekly steps are the normal speed (Decision 41). The player
        // may switch to monthly fast speed at any time.
        _clock = GameClock(
            startDate: config.startDate,
            granularity: StepGranularity.weekly),
        _firmPortfolio =
            Portfolio(cashCents: config.difficulty.startingCapitalCents),
        _random = DeterministicRandom(seed: config.seed),
        _resolutionHistory = [],
        _corporateActionHistory = [];

  /// Restores an engine from a save. The data pack must match the
  /// pack the save was made against; pack identity is checked by the
  /// caller through `GameSave.packID`.
  ///
  /// Swift's value types copy on assignment; Dart classes do not.
  /// The restored engine therefore takes deep copies (through the
  /// JSON form) of every mutable part of the save, so stepping the
  /// restored engine can never reach back and mutate the save it was
  /// restored from — the value semantics the Swift engine relies on.
  GameEngine.restoring({
    required GameSave save,
    required MarketDataPack pack,
    CommissionSchedule? commissions,
  })  : _pack = pack,
        config = save.config,
        commissions = commissions ?? CommissionSchedule.nyseFixed,
        _clock = GameClock.fromJson(save.clock.toJson()),
        _firmPortfolio = Portfolio.fromJson(save.firmPortfolio.toJson()),
        _random = DeterministicRandom.fromJson(save.random.toJson()),
        headBroker = OfficeCharacter.fromJson(save.headBroker.toJson()),
        assistant = OfficeCharacter.fromJson(save.assistant.toJson()),
        _resolutionHistory = List.of(save.resolutionHistory),
        _corporateActionHistory = List.of(save.corporateActionHistory);

  /// Re-seats the engine on the next market record: the app
  /// layer's era changeover hands the engine the incoming
  /// era's pack of the same data set, and from that moment
  /// every price, company, corporate action, delisting, and
  /// event the engine reads is the new pack's. Nothing else
  /// moves: the clock, the firm's cash and positions, the
  /// brokers, the random stream, and the histories stand
  /// exactly as they stood — a position's company keeps its
  /// identity across the seam, and the new pack's record of
  /// it (its later prices, its actions, its delisting where
  /// one stands) governs from the reseat forward. A save
  /// taken after a reseat names the new pack as its own, the
  /// way a save has always named the pack it was made
  /// against. Called only between steps, at the changeover;
  /// no step ever crosses a reseat.
  void reseatPack(MarketDataPack next) {
    _pack = next;
  }

  /// Runs the crossings of one stated window on the pack the
  /// engine now stands on, outside any step: every corporate
  /// action and delisting the standing pack dates in (from,
  /// through] for a held company, in date order, at the
  /// step's own arithmetic — the same code a step runs over
  /// its own interval, handed a window no step will ever
  /// open. The clock does not move; nothing here is a step,
  /// and nothing a step has already crossed is crossed again,
  /// because the window is the caller's to state exactly.
  ///
  /// The one standing caller is the app layer's era
  /// changeover (the M-1 fix of the Dec 24, 2026 bug sweep):
  /// the step that crosses a changeover runs its crossings on
  /// the outgoing pack, and the reseat stands behind that
  /// step — in the turn observer, and behind the player's own
  /// completion of the changeover — so the incoming pack's
  /// opening mornings fall in no step's window: not the seam
  /// step's, which ran on the old pack, and not the next
  /// step's, which opens on the landing morning the seam step
  /// reached. The changeover therefore reseats the engine and
  /// then runs the seam window here, on the incoming pack,
  /// before the new era's baselines are read: an action or a
  /// delisting the incoming pack dates in its opening week
  /// applies exactly once, in date order, on the changeover
  /// step's own crossing, for the firm as for the accounts
  /// the app layer settles over the same window.
  ({List<DelistingResolution> resolutions, List<AppliedCorporateAction> actions})
      processCrossingsInWindow({
    required GameDate from,
    required GameDate through,
  }) {
    return _processCrossings(from: from, through: through);
  }

  // MARK: - Trading

  /// Executes one market order for the firm portfolio at the latest
  /// price a broker could have known on the current date.
  ///
  /// [asOf] prices the order at the latest price a broker could
  /// have known on that earlier date instead: the tape-lag
  /// execution the app layer works on the crash days of October
  /// 1929, when the tape had not yet printed the day's own
  /// business and the only actable prices were the ones it had
  /// printed (the technology pass, 0.4.x). No standing caller
  /// passes it, and the golden scenarios never do: with [asOf]
  /// null the execution is the standing one, unchanged.
  OrderOutcome execute(Order order, {GameDate? asOf}) {
    return executeOn(order, _firmPortfolio, asOf: asOf);
  }

  /// Executes one market order against any portfolio the engine
  /// prices — a client's account, held apart from the firm's own
  /// money (Design Brief Decision 98) — at the latest price a
  /// broker could have known on the current date. The validation,
  /// the price, and the commission are the firm's own, charged by
  /// the schedule in force today; the cash and the holdings that
  /// move are the account's. The commission itself is the
  /// caller's to settle: on a client order it is charged inside
  /// the account's cash movement here and paid over to the firm
  /// by the desk that worked the order, which is the moment
  /// client money becomes firm money.
  ///
  /// [asOf] prices the order at an earlier date's latest known
  /// price, as [execute] describes; the tradability and the
  /// commission schedule still read the clock's own date — the
  /// day the order is worked is today, and only the tape's
  /// printed price lags.
  OrderOutcome executeOn(Order order, Portfolio portfolio,
      {GameDate? asOf}) {
    if (order.shares <= 0) {
      return const OrderRejected(OrderRejection.nonPositiveShares);
    }
    final company = pack.company(order.companyID);
    if (company == null) {
      return const OrderRejected(OrderRejection.unknownCompany);
    }
    final today = _clock.currentDate;
    if (!company.isTradable(on: today)) {
      return const OrderRejected(OrderRejection.notTradableOnDate);
    }
    final point = pack.priceOf(order.companyID, asOf: asOf ?? today);
    if (point == null) {
      return const OrderRejected(OrderRejection.noVisiblePrice);
    }

    // The quoted price is counted in the pack's declared unit
    // (Specification v9); the cash settlement is in cents, rounded
    // half-up on the whole transaction.
    final tradeValue = point.settlementCents(
        shares: order.shares, unit: pack.declaredPriceUnit);
    final commission = commissions.commissionCentsOn(today,
        priceEighths: point.closeEighths, shares: order.shares);

    switch (order.side) {
      case OrderSide.buy:
        final totalCost = tradeValue + commission;
        if (portfolio.cashCents < totalCost) {
          return const OrderRejected(OrderRejection.insufficientCash);
        }
        portfolio.debitCash(totalCost);
        portfolio.applyPurchase(
            companyID: order.companyID,
            shares: order.shares,
            totalCostCents: totalCost);
        return OrderFilled(OrderFill(
          order: order,
          pricePerShare: point.closeEighths,
          tradeValueCents: tradeValue,
          commissionCents: commission,
          cashDeltaCents: -totalCost,
          realizedGainCents: 0,
        ));
      case OrderSide.sell:
        if (portfolio.sharesOf(order.companyID) < order.shares) {
          return const OrderRejected(OrderRejection.insufficientShares);
        }
        final basis = portfolio.applySale(
            companyID: order.companyID, shares: order.shares);
        final proceeds = tradeValue - commission;
        portfolio.creditCash(proceeds);
        final gain = proceeds - basis;
        portfolio.recordRealizedGain(gain);
        return OrderFilled(OrderFill(
          order: order,
          pricePerShare: point.closeEighths,
          tradeValueCents: tradeValue,
          commissionCents: commission,
          cashDeltaCents: proceeds,
          realizedGainCents: gain,
        ));
    }
  }

  // MARK: - Clock

  /// Advances the game by one step.
  ///
  /// Order of operations inside a step:
  /// 1. If a dated event falls inside the step interval, the clock
  ///    stops on the event date and enters daily event mode.
  /// 2. Corporate actions and delistings whose dates fall inside
  ///    the step interval take effect in date order, per company:
  ///    actions adjust share counts, cost basis, and cash, and
  ///    holdings in delisted companies resolve at the recorded
  ///    delisting terms.
  /// The caller autosaves after every step, per the save rules.
  StepReport step() {
    final from = _clock.currentDate;
    final target = _clock.nextStepDate();

    if (!_clock.isInEventMode) {
      final event = pack.nextEventAfter(from);
      if (event != null && event.date <= target) {
        _clock.moveTo(event.date);
        _clock.enterEventMode();
        final crossed = _processCrossings(from: from, through: event.date);
        return StepReport(
          newDate: _clock.currentDate,
          resolutions: crossed.resolutions,
          corporateActions: crossed.actions,
          pausedEvent: event,
          enteredEventMode: true,
        );
      }
    }

    _clock.advance();
    final crossed = _processCrossings(from: from, through: _clock.currentDate);
    return StepReport(
      newDate: _clock.currentDate,
      resolutions: crossed.resolutions,
      corporateActions: crossed.actions,
      pausedEvent: null,
      enteredEventMode: _clock.isInEventMode,
    );
  }

  /// Ends the current event and restores the prior step size.
  void endEvent() {
    _clock.exitEventMode();
  }

  void setGranularity(StepGranularity granularity) {
    _clock.setGranularity(granularity);
  }

  // MARK: - Delistings and Corporate Actions

  /// Processes every corporate action and delisting whose date falls
  /// in the half-open interval (from, through], per held company, in
  /// date order. A corporate action dated on the same day as a
  /// delisting applies first, so a split that precedes a takeover
  /// changes the share count the takeover pays on. Takeovers pay the
  /// recorded deal value per share. Bankruptcies and liquidations
  /// pay the recorded delisting value per share. Exchange moves keep
  /// the holding open.
  ({List<DelistingResolution> resolutions, List<AppliedCorporateAction> actions})
      _processCrossings({required GameDate from, required GameDate through}) {
    final madeResolutions = <DelistingResolution>[];
    final madeActions = <AppliedCorporateAction>[];
    final heldIDs = _firmPortfolio.positions.keys.toList()..sort();
    for (final companyID in heldIDs) {
      final company = pack.company(companyID);
      if (company == null) continue;
      final actions = pack
              .corporateActionLogFor(companyID)
              ?.actionsIn(from: from, through: through) ??
          const <CorporateAction>[];
      final record = company.delisting;
      final delisting = (record != null &&
              record.date > from &&
              record.date <= through &&
              !record.tradingContinues)
          ? record
          : null;
      // One timeline for the company: actions in date order,
      // then the delisting after any action on the same date.
      final timeline = <({GameDate date, int order, CorporateAction? action})>[
        for (var i = 0; i < actions.length; i++)
          (date: actions[i].date, order: i, action: actions[i]),
        if (delisting != null)
          (date: delisting.date, order: actions.length, action: null),
      ];
      timeline.sort((a, b) {
        final byDate = a.date.compareTo(b.date);
        return byDate != 0 ? byDate : a.order.compareTo(b.order);
      });
      for (final entry in timeline) {
        final action = entry.action;
        if (action != null) {
          final applied =
              _applyCorporateAction(companyID: companyID, action: action);
          if (applied != null) {
            _corporateActionHistory.add(applied);
            madeActions.add(applied);
          }
        } else if (delisting != null) {
          final resolution =
              _resolveDelisting(companyID: companyID, delisting: delisting);
          if (resolution != null) {
            madeResolutions.add(resolution);
          }
        }
      }
    }
    return (resolutions: madeResolutions, actions: madeActions);
  }

  /// Resolves one held company at its delisting terms and records
  /// the resolution. Returns null when the company is not held.
  DelistingResolution? _resolveDelisting(
      {required String companyID, required DelistingRecord delisting}) {
    final position = _firmPortfolio.removePosition(companyID);
    if (position == null) return null;
    final payout = delisting.valuePerShareCents * position.shares;
    _firmPortfolio.creditCash(payout);
    final gain = payout - position.totalCostCents;
    _firmPortfolio.recordRealizedGain(gain);
    final resolution = DelistingResolution(
      companyID: companyID,
      cause: delisting.cause,
      shares: position.shares,
      valuePerShareCents: delisting.valuePerShareCents,
      payoutCents: payout,
      realizedGainCents: gain,
      date: delisting.date,
    );
    _resolutionHistory.add(resolution);
    return resolution;
  }

  /// Applies one corporate action to a held position, or records it
  /// when the action kind is recorded-only. Returns null when the
  /// company is not held at the moment the action takes effect (for
  /// example, after a delisting earlier in the same step).
  AppliedCorporateAction? _applyCorporateAction(
      {required String companyID, required CorporateAction action}) {
    final sharesBefore = _firmPortfolio.sharesOf(companyID);
    if (sharesBefore <= 0) return null;

    switch (action.kind) {
      case CorporateActionKind.split:
      case CorporateActionKind.stockDividend:
        final numerator = action.ratioNumerator;
        final denominator = action.ratioDenominator;
        if (numerator == null ||
            denominator == null ||
            numerator <= 0 ||
            denominator <= 0) {
          // A ratio action without a usable ratio is recorded
          // only; the data harness is responsible for complete
          // records, and the engine never invents a ratio.
          return AppliedCorporateAction(
            companyID: companyID,
            action: action,
            sharesBefore: sharesBefore,
            sharesAfter: sharesBefore,
            cashPaidCents: 0,
            realizedGainCents: 0,
          );
        }
        // Cash in lieu of a fractional remainder share, valued at
        // the price visible on the action date and settled
        // round-half-up, like a trade.
        final totalUnits = sharesBefore * numerator;
        final remainderUnits = totalUnits.remainder(denominator);
        var cashInLieu = 0;
        if (remainderUnits > 0) {
          final point = pack.priceOf(companyID, asOf: action.date);
          if (point != null) {
            final numeratorCents =
                point.closeEighths.eighths * remainderUnits * 25;
            cashInLieu = PriceEighths.roundHalfUpDivide(
                numeratorCents, 2 * denominator);
          }
        }
        final basisRemoved = _firmPortfolio.applyRatioToPosition(
                companyID: companyID,
                numerator: numerator,
                denominator: denominator) ??
            0;
        var gain = 0;
        if (remainderUnits > 0) {
          if (cashInLieu > 0) _firmPortfolio.creditCash(cashInLieu);
          gain = cashInLieu - basisRemoved;
          _firmPortfolio.recordRealizedGain(gain);
        }
        return AppliedCorporateAction(
          companyID: companyID,
          action: action,
          sharesBefore: sharesBefore,
          sharesAfter: _firmPortfolio.sharesOf(companyID),
          cashPaidCents: cashInLieu,
          realizedGainCents: gain,
        );
      case CorporateActionKind.cashDividend:
        // The per-share amount is carried in eighths of a cent
        // (Post-Walk Ruling 7). The payment converts to cents
        // once, for the whole holding, round-half-up under the
        // settlement rounding rule — never per share: 10 shares
        // at 300 pay exactly 375 cents, 3 shares pay 113, and
        // 1 share pays 38.
        final payout = PriceEighths.roundHalfUpDivide(
            (action.cashPerShareEighthsOfCent ?? 0) * sharesBefore, 8);
        if (payout > 0) _firmPortfolio.creditDividend(payout);
        return AppliedCorporateAction(
          companyID: companyID,
          action: action,
          sharesBefore: sharesBefore,
          sharesAfter: sharesBefore,
          cashPaidCents: payout,
          realizedGainCents: 0,
        );
      case CorporateActionKind.rights:
      case CorporateActionKind.externalRights:
      case CorporateActionKind.externalDistribution:
      case CorporateActionKind.merger:
      case CorporateActionKind.nameChange:
        return AppliedCorporateAction(
          companyID: companyID,
          action: action,
          sharesBefore: sharesBefore,
          sharesAfter: sharesBefore,
          cashPaidCents: 0,
          realizedGainCents: 0,
        );
    }
  }

  // MARK: - Saving

  /// Captures the complete state of this firm as a save record.
  /// The mutable parts are deep-copied (through the JSON form), as
  /// Swift's value semantics copy them: a save is a snapshot, and
  /// later play must not mutate saves already taken.
  GameSave makeSave({required String firmID, required String firmName}) {
    return GameSave(
      firmID: firmID,
      firmName: firmName,
      packID: pack.packID,
      packVersion: pack.packVersion,
      config: config,
      clock: GameClock.fromJson(_clock.toJson()),
      firmPortfolio: Portfolio.fromJson(_firmPortfolio.toJson()),
      random: DeterministicRandom.fromJson(_random.toJson()),
      headBroker: OfficeCharacter.fromJson(headBroker.toJson()),
      assistant: OfficeCharacter.fromJson(assistant.toJson()),
      resolutionHistory: List.of(_resolutionHistory),
      corporateActionHistory: List.of(_corporateActionHistory),
    );
  }
}
