import 'package:stocks_dynasty_engine/stocks_dynasty_engine.dart';
import 'package:test/test.dart';

/// Tests for the researched NYSE fixed commission schedule
/// (Design Brief Decision 92; BALANCE-RESEARCH-2026-12-08-v1.md,
/// Block 1; Charles M. Jones (2002), Appendix A).
///
/// Transcribed from the Swift suite's CommissionScheduleTests:
/// the schedule's proof is its arithmetic against the research's
/// own cross-check table (the federal study's Table I, sourced
/// there to Lorie and McQuaid), walked era by era at its four
/// checked prices. The golden commission cases in trading.json
/// carry the same figures through the replay; these stand
/// whether or not the fixtures have regenerated.
///
/// Two divergences between Appendix A and the cross-check stand
/// on the record, and the tests assert Appendix A, the spine:
/// the 1942 band computes 25 cents per 100 shares above the
/// cross-check at all four prices, and the cross-check applies
/// the November 1974 increase at $20 and $40, where Appendix A's
/// text confines the additional 8 percent to orders over $5,000.
void main() {
  int commission(int year, int month, int priceEighths, int shares) {
    return CommissionSchedule.nyseFixed.commissionCentsOn(
      GameDate(year: year, month: month, day: 1),
      priceEighths: PriceEighths(priceEighths),
      shares: shares,
    );
  }

  group('CommissionScheduleTests', () {
    test('testSchedule1924MatchesCrossCheck', () {
      expect(commission(1926, 6, 160, 100), 1250);
      expect(commission(1926, 6, 320, 100), 1500);
      expect(commission(1926, 6, 480, 100), 1750);
      expect(commission(1926, 6, 640, 100), 2000);
      // The flat bands and the top band.
      expect(commission(1926, 6, 40, 100), 750);
      expect(commission(1926, 6, 800, 100), 2500);
      expect(commission(1926, 6, 2000, 100), 3500);
    });

    test('testScheduleIsLinearBefore1968', () {
      expect(commission(1926, 6, 160, 10), 125);
      expect(commission(1926, 6, 160, 25), 313);
      expect(commission(1926, 6, 160, 1000), 12500);
    });

    test('testMidCenturySchedulesMatchCrossCheck', () {
      // 1938: 1500, 1700, 1900, 2100.
      expect(commission(1940, 6, 160, 100), 1500);
      expect(commission(1940, 6, 320, 100), 1700);
      expect(commission(1940, 6, 480, 100), 1900);
      expect(commission(1940, 6, 640, 100), 2100);
      // 1947: 2000, 3000, 3200, 3400.
      expect(commission(1950, 6, 160, 100), 2000);
      expect(commission(1950, 6, 320, 100), 3000);
      expect(commission(1950, 6, 480, 100), 3200);
      expect(commission(1950, 6, 640, 100), 3400);
      // 1953: 2500, 3500, 4100, 4300.
      expect(commission(1955, 6, 160, 100), 2500);
      expect(commission(1955, 6, 320, 100), 3500);
      expect(commission(1955, 6, 480, 100), 4100);
      expect(commission(1955, 6, 640, 100), 4300);
      // 1958: 2800, 3900, 4500, 4700.
      expect(commission(1958, 6, 160, 100), 2800);
      expect(commission(1958, 6, 320, 100), 3900);
      expect(commission(1958, 6, 480, 100), 4500);
      expect(commission(1958, 6, 640, 100), 4700);
      // 1959: 2700, 3900, 4500, 4700 — and the $6.00 minimum
      // binds on a $1 stock, whose band figure is $5.00.
      expect(commission(1962, 6, 160, 100), 2700);
      expect(commission(1962, 6, 320, 100), 3900);
      expect(commission(1962, 6, 480, 100), 4500);
      expect(commission(1962, 6, 640, 100), 4700);
      expect(commission(1962, 6, 8, 100), 600);
    });

    test('testVolumeDiscountFrom1968', () {
      expect(commission(1969, 6, 320, 100), 3900);
      expect(commission(1969, 6, 320, 1000), 39000);
      expect(commission(1969, 6, 320, 2000), 62000);
    });

    test('testSurcharge1970MatchesCrossCheck', () {
      expect(commission(1971, 6, 160, 100), 4050);
      expect(commission(1971, 6, 320, 100), 5400);
      expect(commission(1971, 6, 480, 100), 6000);
      expect(commission(1971, 6, 640, 100), 6200);
    });

    test('testDualBasisFrom1972', () {
      expect(commission(1972, 6, 160, 100), 3800);
      expect(commission(1972, 6, 320, 100), 5800);
      expect(commission(1972, 6, 480, 100), 6500);
      expect(commission(1972, 6, 320, 500), 23200);
      expect(commission(1972, 6, 320, 200), 10600);
    });

    test('testUpliftsAndTheRateCard', () {
      expect(commission(1973, 10, 320, 100), 6380);
      expect(commission(1973, 10, 480, 100), 7475);
      expect(commission(1974, 12, 480, 100), 8073);
      expect(commission(1980, 6, 320, 100), 6380);
      expect(commission(2020, 6, 320, 100), 6380);
    });

    test('testScheduleRoundTripsThroughJson', () {
      final schedule = CommissionSchedule.nyseFixed;
      final decoded = CommissionSchedule.fromJson(schedule.toJson());
      expect(decoded, schedule);
      expect(decoded.revisions, hasLength(15));
    });
  });
}
