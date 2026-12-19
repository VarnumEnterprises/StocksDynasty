import 'package:stocks_dynasty_engine/stocks_dynasty_engine.dart';
import 'package:test/test.dart';

import 'fixtures.dart';

/// Tests for era-true price units (Century Ruling 5, Dec 8, 2026;
/// DATA-DECISIONS-2026-12-08-v21.md; pack format Specification
/// v9). Each era stores prices in the unit its exchange actually
/// quoted: eighths, sixteenths from June 24, 1997, and decimal
/// cents from January 29, 2001, with the unit recorded in the pack
/// and conversion handled at settlement. Every value in this file
/// is a fixture.
///
/// Transcribed from the Swift suite's `PriceUnitTests.swift`. The
/// Dart port carried the PriceUnit type from the start but dropped
/// the pack's priceUnit field on decode and settled everything as
/// eighths (Bug Sweep S-1, Dec 19, 2026); these tests are the
/// standing proof the field now round-trips and the engine settles
/// and values through the pack's declared unit.
void main() {
  group('PriceUnitTests', () {
    MarketDataPack fixturePack(PriceUnit? priceUnit) {
      final company = Company(
        id: 'fixture-unit-co',
        name: 'Fixture Unit Company',
        eraAbbreviation: null,
        eraAbbreviationVerification: VerificationStatus.unverified,
        modernSymbol: 'FIX',
        modernSymbolVerification: VerificationStatus.unverified,
        industry: 'Fixture',
        listingDate: const GameDate(year: 1926, month: 1, day: 1),
        delisting: null,
        note: 'Test fixture.',
      );
      final point = PricePoint(
        date: const GameDate(year: 1926, month: 1, day: 2),
        closeEighths: PriceEighths(83),
        verification: VerificationStatus.unverified,
      );
      return MarketDataPack(
        packID: 'fixture-unit-pack',
        packVersion: 1,
        companies: [company],
        series: [
          PriceSeries(companyID: 'fixture-unit-co', points: [point])
        ],
        events: [],
        dataStatus: VerificationStatus.unverified,
        priceUnit: priceUnit,
      );
    }

    /// The declared unit ships in the pack JSON under its own name
    /// for each of the three units, and the pack round-trips equal
    /// with its declared unit intact.
    test('testPriceUnitRoundTripsThroughPackJSON', () {
      for (final (unit, raw) in [
        (PriceUnit.eighths, 'eighths'),
        (PriceUnit.sixteenths, 'sixteenths'),
        (PriceUnit.cents, 'cents'),
      ]) {
        final pack = fixturePack(unit);
        final text = canonicalJsonEncode(pack.toJson());
        expect(text, contains('"priceUnit":"$raw"'), reason: text);

        final decoded = MarketDataPack.fromJson(parseJson(text));
        expect(decoded, pack);
        expect(decoded.priceUnit, unit);
        expect(decoded.declaredPriceUnit, unit);
      }
    });

    /// A pack written before Specification v9 — no priceUnit key
    /// at all — decodes with a null field and reads as eighths
    /// under the format's default, its prices untouched.
    test('testPackWrittenBeforeSpecificationV9DecodesAsEighths', () {
      const json =
          '{"companies":[],"corporateActions":[],"dataStatus":"unverified","events":[],"packID":"fixture-pre-v9","packVersion":1,"series":[]}';
      final pack = MarketDataPack.fromJson(parseJson(json));
      expect(pack.priceUnit, isNull);
      expect(pack.declaredPriceUnit, PriceUnit.eighths);

      // And a pack built without the argument encodes no key, so
      // the JSON of every existing pack is unchanged.
      final built = fixturePack(null);
      final text = canonicalJsonEncode(built.toJson());
      expect(text, isNot(contains('priceUnit')), reason: text);
      expect(MarketDataPack.fromJson(parseJson(text)), built);
    });

    /// Exact cross-unit conversion, through eighths of a cent: an
    /// eighth is two sixteenths; two eighths are 25 cents; and the
    /// conversions that are not whole in the target unit return
    /// null rather than rounding — one sixteenth is half an
    /// eighth, and one eighth is twelve and a half cents.
    test('testExactCrossUnitConversions', () {
      expect(PriceUnit.convert(1, from: PriceUnit.eighths, to: PriceUnit.sixteenths), 2);
      expect(PriceUnit.convert(83, from: PriceUnit.eighths, to: PriceUnit.sixteenths), 166);
      expect(PriceUnit.convert(166, from: PriceUnit.sixteenths, to: PriceUnit.eighths), 83);
      expect(PriceUnit.convert(2, from: PriceUnit.eighths, to: PriceUnit.cents), 25);
      expect(PriceUnit.convert(1050, from: PriceUnit.cents, to: PriceUnit.sixteenths), 168);
      expect(PriceUnit.convert(1, from: PriceUnit.sixteenths, to: PriceUnit.eighths), isNull);
      expect(PriceUnit.convert(1, from: PriceUnit.eighths, to: PriceUnit.cents), isNull);
      expect(PriceUnit.convert(1037, from: PriceUnit.cents, to: PriceUnit.eighths), isNull);

      // The PriceEighths bridge carries the same rule.
      expect(PriceEighths.exact(count: 166, unit: PriceUnit.sixteenths),
          PriceEighths(83));
      expect(PriceEighths.exact(count: 167, unit: PriceUnit.sixteenths), isNull);
      expect(PriceEighths(83).exactCount(unit: PriceUnit.sixteenths), 166);
      expect(PriceEighths(83).exactCount(unit: PriceUnit.cents), isNull);
      expect(PriceEighths(84).exactCount(unit: PriceUnit.cents), 1050);
    });

    /// The half-cent is carried exactly before settlement, in
    /// eighths of a cent — Ruling 7's discipline. One eighth is
    /// 100 eighths of a cent (twelve and a half cents), one
    /// sixteenth is 50 (six and a quarter cents), and neither is
    /// rounded until the single round-half-up conversion at
    /// settlement.
    test('testHalfCentIsCarriedExactlyBeforeSettlement', () {
      expect(PriceUnit.eighths.eighthsOfCentForCount(1), 100);
      expect(PriceUnit.sixteenths.eighthsOfCentForCount(1), 50);
      expect(PriceUnit.cents.eighthsOfCentForCount(1), 8);
      expect(PriceUnit.eighths.eighthsOfCentPerUnit, 100);
      expect(PriceUnit.sixteenths.eighthsOfCentPerUnit, 50);
      expect(PriceUnit.cents.eighthsOfCentPerUnit, 8);

      // Settlement: computed on the whole transaction, rounded
      // once. One share at 1 eighth is 13 cents (the standing
      // rule); one share at 1 sixteenth is 6 cents, and three
      // shares at 1 sixteenth are 19 cents in total, not 18 —
      // per-share rounding would give 18.
      expect(PriceUnit.eighths.settlementCentsFor(count: 1, shares: 1), 13);
      expect(PriceUnit.sixteenths.settlementCentsFor(count: 1, shares: 1), 6);
      expect(PriceUnit.sixteenths.settlementCentsFor(count: 1, shares: 3), 19);
      expect(PriceUnit.cents.settlementCentsFor(count: 4327, shares: 1), 4327);
    });

    /// Settlement across a unit boundary: the same holding, priced
    /// under the next era's unit, settles to the same cents. A
    /// price of 10 3/8 (83 eighths) is 166 sixteenths in the next
    /// era, and ten shares settle at exactly 10375 cents under
    /// either unit — and under the eighths type's own settlement,
    /// so eighths behavior is bit-identical. Cost basis never
    /// enters the conversion: basis is recorded in cents, and only
    /// the current price converts.
    test('testSettlementAcrossAUnitBoundary', () {
      final point = PricePoint(
        date: const GameDate(year: 1997, month: 6, day: 23),
        closeEighths: PriceEighths(83),
        verification: VerificationStatus.unverified,
      );
      expect(point.settlementCents(shares: 10, unit: PriceUnit.eighths), 10375);
      expect(point.settlementCents(shares: 10, unit: PriceUnit.eighths),
          PriceEighths(83).settlementCents(shares: 10));

      final sixteenthsPoint = PricePoint(
        date: const GameDate(year: 1997, month: 6, day: 24),
        closeEighths: PriceEighths(166),
        verification: VerificationStatus.unverified,
      );
      expect(
          sixteenthsPoint.settlementCents(shares: 10, unit: PriceUnit.sixteenths),
          10375);

      // A price whole in all three units — $10.50 is 84 eighths,
      // 168 sixteenths, 1050 cents — settles identically in each.
      for (final (count, unit) in [
        (84, PriceUnit.eighths),
        (168, PriceUnit.sixteenths),
        (1050, PriceUnit.cents),
      ]) {
        expect(unit.settlementCentsFor(count: count, shares: 10), 10500);
      }
    });

    /// The switch dates themselves: eighths through June 23, 1997;
    /// sixteenths from June 24, 1997 through January 28, 2001;
    /// cents from January 29, 2001.
    test('testUnitInForceBoundaries', () {
      expect(PriceUnit.unitInForceOn(const GameDate(year: 1926, month: 1, day: 2)),
          PriceUnit.eighths);
      expect(PriceUnit.unitInForceOn(const GameDate(year: 1997, month: 6, day: 23)),
          PriceUnit.eighths);
      expect(PriceUnit.unitInForceOn(const GameDate(year: 1997, month: 6, day: 24)),
          PriceUnit.sixteenths);
      expect(PriceUnit.unitInForceOn(const GameDate(year: 2001, month: 1, day: 28)),
          PriceUnit.sixteenths);
      expect(PriceUnit.unitInForceOn(const GameDate(year: 2001, month: 1, day: 29)),
          PriceUnit.cents);
      expect(PriceUnit.unitInForceOn(const GameDate(year: 2015, month: 6, day: 30)),
          PriceUnit.cents);
      expect(
          PriceUnit.sixteenths
              .isInForceOn(const GameDate(year: 1998, month: 3, day: 2)),
          isTrue);
      expect(
          PriceUnit.eighths
              .isInForceOn(const GameDate(year: 1998, month: 3, day: 2)),
          isFalse);
    });

    /// A cents pack prices at its true values through the engine
    /// (Bug Sweep S-1): the fixture mirrors the bundled era-8
    /// trial pack's opening point — a close counted 3984 in a
    /// cents pack is $39.84, and ten shares trade and value at
    /// 39840 cents, not at the 498000 cents the eighths reading
    /// would give.
    test('testCentsPackPricesAtTrueValuesThroughTheEngine', () {
      final pack = MarketDataPack(
        packID: 'fixture-cents-pack',
        packVersion: 11,
        companies: [Fixtures.company(id: 'cents-co')],
        series: [
          PriceSeries(companyID: 'cents-co', points: [
            PricePoint(
              date: const GameDate(year: 2009, month: 1, day: 3),
              closeEighths: PriceEighths(3984),
              verification: VerificationStatus.unverified,
            ),
          ]),
        ],
        events: [],
        dataStatus: VerificationStatus.unverified,
        priceUnit: PriceUnit.cents,
      );
      final engine = GameEngine(
        config: GameConfig(
          seed: 42,
          difficulty: Difficulty.standard,
          rivalCount: 0,
          startDate: const GameDate(year: 2009, month: 1, day: 3),
        ),
        pack: pack,
        headBroker: Fixtures.broker(name: 'Ada'),
        assistant: Fixtures.assistant(name: 'Sam'),
      );
      final outcome = engine.execute(const Order(
          side: OrderSide.buy, companyID: 'cents-co', shares: 10));
      expect(outcome, isA<OrderFilled>());
      final fill = (outcome as OrderFilled).fill;
      expect(fill.tradeValueCents, 39840);
      expect(
          engine.firmPortfolio.marketValueCents(
              pack: pack,
              asOf: const GameDate(year: 2009, month: 1, day: 3)),
          39840);
    });

    /// A sixteenths pack likewise: a close counted 166 is 10 3/8,
    /// and ten shares settle at 10375 cents through the engine.
    test('testSixteenthsPackPricesAtTrueValuesThroughTheEngine', () {
      final pack = MarketDataPack(
        packID: 'fixture-sixteenths-pack',
        packVersion: 11,
        companies: [Fixtures.company(id: 'sixteenths-co')],
        series: [
          PriceSeries(companyID: 'sixteenths-co', points: [
            PricePoint(
              date: const GameDate(year: 2000, month: 1, day: 3),
              closeEighths: PriceEighths(166),
              verification: VerificationStatus.unverified,
            ),
          ]),
        ],
        events: [],
        dataStatus: VerificationStatus.unverified,
        priceUnit: PriceUnit.sixteenths,
      );
      final point = pack.priceOf('sixteenths-co',
          asOf: const GameDate(year: 2000, month: 1, day: 3))!;
      expect(
          point.settlementCents(shares: 10, unit: pack.declaredPriceUnit),
          10375);
    });
  });
}
