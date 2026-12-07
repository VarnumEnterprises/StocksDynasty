import 'package:stocks_dynasty_engine/stocks_dynasty_engine.dart';
import 'package:test/test.dart';

import 'fixtures.dart';

/// Transcribed from the Swift suite's ClockTests (ClockAndSaveTests
/// .swift) and WeeklyClockTests (FormatV2Tests.swift).
void main() {
  group('ClockTests', () {
    test('testMonthlyStepAdvancesOneMonth', () {
      final clock = GameClock(
          startDate: const GameDate(year: 1926, month: 1, day: 1),
          granularity: StepGranularity.monthly);
      expect(clock.advance(), const GameDate(year: 1926, month: 2, day: 1));
      expect(clock.stepIndex, 1);
    });

    test('testMonthlyStepClampsDayAtMonthEnd', () {
      final clock = GameClock(
          startDate: const GameDate(year: 1926, month: 1, day: 31),
          granularity: StepGranularity.monthly);
      expect(clock.advance(), const GameDate(year: 1926, month: 2, day: 28));
    });

    test('testWeeklyStepAdvancesSevenDays', () {
      final clock = GameClock(
          startDate: const GameDate(year: 1926, month: 1, day: 1),
          granularity: StepGranularity.weekly);
      expect(clock.advance(), const GameDate(year: 1926, month: 1, day: 8));
    });

    test('testPlayerCanSwitchBetweenWeeklyAndMonthly', () {
      final clock = GameClock(
          startDate: const GameDate(year: 1926, month: 1, day: 1),
          granularity: StepGranularity.monthly);
      clock.setGranularity(StepGranularity.weekly);
      expect(clock.advance(), const GameDate(year: 1926, month: 1, day: 8));
      clock.setGranularity(StepGranularity.monthly);
      expect(clock.advance(), const GameDate(year: 1926, month: 2, day: 8));
    });

    test('testEventPausesClockIntoDailyMode', () {
      final engine = Fixtures.engine(pack: Fixtures.pack(withEvent: true));
      final first = engine.step();
      expect(first.pausedEvent, isNull);
      final second = engine.step();
      expect(second.newDate, const GameDate(year: 1926, month: 2, day: 14));
      expect(second.pausedEvent, isNotNull);
      expect(second.enteredEventMode, isTrue);
      // Daily steps while the event runs.
      final third = engine.step();
      expect(third.newDate, const GameDate(year: 1926, month: 2, day: 15));
      // Leaving the event restores monthly steps.
      engine.endEvent();
      final fourth = engine.step();
      expect(fourth.newDate, const GameDate(year: 1926, month: 3, day: 15));
    });

    test('testSerialDayRoundTrip', () {
      for (final date in [
        const GameDate(year: 1926, month: 1, day: 1),
        const GameDate(year: 1929, month: 10, day: 29),
        const GameDate(year: 2000, month: 2, day: 29),
        const GameDate(year: 2026, month: 12, day: 31),
      ]) {
        expect(GameDate.fromSerialDay(date.serialDay), date);
      }
    });
  });

  group('WeeklyClockTests', () {
    test('testWeeklyCadenceCrossesMonthBoundary', () {
      final clock = GameClock(
          startDate: const GameDate(year: 1926, month: 1, day: 1),
          granularity: StepGranularity.weekly);
      expect(clock.advance(), const GameDate(year: 1926, month: 1, day: 8));
      expect(clock.advance(), const GameDate(year: 1926, month: 1, day: 15));
      expect(clock.advance(), const GameDate(year: 1926, month: 1, day: 22));
      expect(clock.advance(), const GameDate(year: 1926, month: 1, day: 29));
      expect(clock.advance(), const GameDate(year: 1926, month: 2, day: 5));
      expect(clock.stepIndex, 5);
    });

    test('testAdvanceToMonthEndLandsOnLastWeekEndInMonth', () {
      final clock = GameClock(
          startDate: const GameDate(year: 1926, month: 1, day: 1),
          granularity: StepGranularity.weekly);
      expect(clock.advanceToMonthEnd(),
          const GameDate(year: 1926, month: 1, day: 29));
      expect(clock.stepIndex, 4);
      // Already at the last week-end of the month: no further move.
      expect(clock.advanceToMonthEnd(),
          const GameDate(year: 1926, month: 1, day: 29));
      expect(clock.stepIndex, 4);
    });

    test('testMonthEndCloseIsLastWeekEndClose', () {
      // Week-end closes on January 2 and January 30. The close a
      // broker could quote at month end (January 31) is the last
      // week-end close on or before it.
      final series = PriceSeries(companyID: 'cadence-co', points: [
        PricePoint(
            date: const GameDate(year: 1926, month: 1, day: 2),
            closeEighths: PriceEighths(800),
            verification: VerificationStatus.placeholder),
        PricePoint(
            date: const GameDate(year: 1926, month: 1, day: 30),
            closeEighths: PriceEighths(880),
            verification: VerificationStatus.placeholder),
      ]);
      expect(
          series.price(asOf: const GameDate(year: 1926, month: 1, day: 31))
              ?.closeEighths,
          PriceEighths(880));
      expect(
          series.price(asOf: const GameDate(year: 1926, month: 1, day: 29))
              ?.closeEighths,
          PriceEighths(800));
    });

    test('testWeeklyIsNormalSpeedAndMonthlyIsFastSpeed', () {
      expect(StepGranularity.normalSpeed, StepGranularity.weekly);
      expect(StepGranularity.fastSpeed, StepGranularity.monthly);
      // A new engine starts at the normal (weekly) speed.
      final engine = GameEngine(
        config: GameConfig(seed: 1, difficulty: Difficulty.standard, rivalCount: 0),
        pack: Fixtures.pack(),
        headBroker: Fixtures.broker(name: 'Ada'),
        assistant: Fixtures.assistant(name: 'Sam'),
      );
      expect(engine.clock.granularity, StepGranularity.weekly);
      final report = engine.step();
      expect(report.newDate, const GameDate(year: 1926, month: 1, day: 8));
    });

    test('testWeeklyRunsAreDeterministic', () {
      GameSave run() {
        final engine = GameEngine(
          config: GameConfig(seed: 7, difficulty: Difficulty.standard, rivalCount: 0),
          pack: Fixtures.pack(),
          headBroker: Fixtures.broker(name: 'Ada'),
          assistant: Fixtures.assistant(name: 'Sam'),
        );
        engine.execute(const Order(
            side: OrderSide.buy, companyID: 'steady-rail', shares: 10));
        for (var i = 0; i < 10; i++) {
          engine.step();
        }
        return engine.makeSave(firmID: 'firm-w', firmName: 'Weekly');
      }

      expect(run(), run());
    });

    test('testMonthlyStepFromWeeklyCadenceDate', () {
      final clock = GameClock(
          startDate: const GameDate(year: 1926, month: 1, day: 29),
          granularity: StepGranularity.weekly);
      clock.setGranularity(StepGranularity.monthly);
      // February 1926 has 28 days, so the day clamps from 29 to 28.
      expect(clock.advance(), const GameDate(year: 1926, month: 2, day: 28));
    });
  });
}
