import 'package:stocks_dynasty_engine/stocks_dynasty_engine.dart';
import 'package:test/test.dart';

import 'fixtures.dart';

/// Transcribed from the Swift suite's PriceEighthsTests
/// (FormatV2Tests.swift). Every price is a fixture value chosen for
/// arithmetic clarity; no value here is historical data.
void main() {
  group('PriceEighthsTests', () {
    test('testFractionDisplayForms', () {
      expect(PriceEighths(83).fractionString, '10 3/8');
      expect(PriceEighths(83).displayString, '\$10 3/8');
      expect(PriceEighths(83).wholeDollars, 10);
      expect(PriceEighths(83).remainderEighths, 3);
      // Era quotation reduced halves and quarters.
      expect(PriceEighths(84).fractionString, '10 1/2');
      expect(PriceEighths(82).fractionString, '10 1/4');
      expect(PriceEighths(86).fractionString, '10 3/4');
      expect(PriceEighths(80).fractionString, '10');
      expect(PriceEighths(3).fractionString, '3/8');
      expect(PriceEighths.fromDollarsAndEighths(10, 3), PriceEighths(83));
    });

    test('testExactCentsConversionOnlyForQuarterMultiples', () {
      expect(PriceEighths(80).exactCents, 1000);
      expect(PriceEighths(84).exactCents, 1050);
      // 10 3/8 is 1037.5 cents: exact in half-cents, not in cents.
      expect(PriceEighths(83).exactCents, isNull);
      expect(PriceEighths(83).centsTimesTwo, 2075);
      expect(PriceEighths.exactFromCents(1050), PriceEighths(84));
      expect(PriceEighths.exactFromCents(25), PriceEighths(2));
      expect(PriceEighths.exactFromCents(1001), isNull);
    });

    test('testSettlementRoundsHalfUpPerTransaction', () {
      // One share at 1 eighth is exactly 12.5 cents, settling at 13.
      expect(PriceEighths(1).settlementCents(shares: 1), 13);
      // One share at 3 eighths is exactly 37.5 cents, settling at 38.
      expect(PriceEighths(3).settlementCents(shares: 1), 38);
      // Rounding is per transaction, not per share: three shares at
      // 1 eighth are exactly 37.5 cents in total, settling at 38,
      // not at 13 times 3.
      expect(PriceEighths(1).settlementCents(shares: 3), 38);
      // Whole-dollar prices settle exactly.
      expect(PriceEighths(83).settlementCents(shares: 10), 10375);
      expect(PriceEighths(800).settlementCents(shares: 10), 100000);
    });

    test('testArithmeticAndComparison', () {
      final ten = PriceEighths(80);
      final tenAndThree = PriceEighths(83);
      expect(ten + PriceEighths(3), tenAndThree);
      expect(tenAndThree - ten, PriceEighths(3));
      expect(tenAndThree > ten, isTrue);
      expect(tenAndThree.times(shares: 10), 830);
    });

    test('testPriceEncodesAsBareIntegerOfEighths', () {
      final encoded = canonicalJsonEncode(PriceEighths(83).toJson());
      expect(encoded, '83');
      final decoded = PriceEighths.fromJson(parseJson(encoded));
      expect(decoded, PriceEighths(83));
      // A price point carries the field as a bare integer too.
      final point = PricePoint(
        date: const GameDate(year: 1926, month: 1, day: 1),
        closeEighths: PriceEighths(800),
        verification: VerificationStatus.placeholder,
      );
      final pointText = canonicalJsonEncode(point.toJson());
      expect(pointText.contains('"closeEighths":800'), isTrue, reason: pointText);
    });
  });

  // The fixture pack reference keeps the import of fixtures used by
  // sibling suites; this suite mirrors the Swift file layout where
  // PriceEighthsTests shares its file with the clock tests.
  test('fixture pack builds', () {
    expect(Fixtures.pack().companies.length, 4);
  });
}
