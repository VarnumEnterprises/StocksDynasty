import 'package:stocks_dynasty_engine/stocks_dynasty_engine.dart';
import 'package:test/test.dart';

import 'fixtures.dart';

/// Transcribed from the Swift suite's DualTickerAndPackTests
/// (FormatV2Tests.swift) and BenchmarkDerivedTests.swift.
void main() {
  group('DualTickerAndPackTests', () {
    test('testCompanyCarriesEraAbbreviationAndModernSymbolSeparately', () {
      final company = Company(
        id: 'fixture-x',
        name: 'Fixture X',
        eraAbbreviation: null,
        eraAbbreviationVerification: VerificationStatus.unverified,
        modernSymbol: 'X',
        modernSymbolVerification: VerificationStatus.unverified,
        industry: 'Fixture',
        listingDate: const GameDate(year: 1926, month: 1, day: 1),
        delisting: null,
        note: 'Test fixture.',
      );
      expect(company.eraAbbreviation, isNull);
      expect(company.modernSymbol, 'X');
      final text = canonicalJsonEncode(company.toJson());
      final decoded = Company.fromJson(parseJson(text));
      expect(decoded, company);
      expect(text.contains('"modernSymbol":"X"'), isTrue, reason: text);
    });

    test('testPackRoundTripsThroughJSONWithNewFields', () {
      final pack = Fixtures.actionPack();
      final text = canonicalJsonEncode(pack.toJson());
      final decoded = MarketDataPack.fromJson(parseJson(text));
      expect(decoded, pack);
      expect(decoded.corporateActionLogFor('action-co')?.actions.length, 3);
    });

    test('testSaveLibraryRoundTripsWithCorporateActionHistory', () {
      final engine = Fixtures.engine(pack: Fixtures.actionPack());
      engine.execute(const Order(
          side: OrderSide.buy, companyID: 'action-co', shares: 10));
      engine.step();
      engine.step();
      final library = SaveLibrary();
      library.upsert(engine.makeSave(firmID: 'firm-1', firmName: 'Firm'));
      final text = library.encodeCanonical();
      final decoded = SaveLibrary.decodeCanonical(text);
      expect(decoded, library);
      expect(decoded.firms.first.corporateActionHistory.length, 2);
      expect(decoded.firms.first.firmPortfolio.dividendIncomeCents, 500);
      expect(decoded.formatVersion, 2);
    });
  });

  group('BenchmarkDerivedTests', () {
    BenchmarkCitation fixtureCitation() => BenchmarkCitation(
          benchmarkName: 'Fixture Benchmark Library',
          manifestEntryID: 'fixture-benchmark-monthly',
          pinnedFile: 'fixture/fixture-benchmark.csv',
          sha256:
              '0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef',
          series: 'Fixture market series',
          period: '1929-10',
        );

    MarketDataPack fixturePack() {
      final point = PricePoint(
        date: const GameDate(year: 1929, month: 10, day: 31),
        closeEighths: PriceEighths(800),
        verification: VerificationStatus.benchmarkDerived,
        benchmarkCitation: fixtureCitation(),
      );
      final series =
          PriceSeries(companyID: 'market-average-fixture', points: [point]);
      return MarketDataPack(
        packID: 'fixture-benchmark-pack',
        packVersion: 2,
        companies: [Fixtures.company(id: 'market-average-fixture')],
        series: [series],
        events: [],
        dataStatus: VerificationStatus.unverified,
      );
    }

    test('testBenchmarkDerivedPointRoundTripsThroughPackJSON', () {
      final pack = fixturePack();
      final text = canonicalJsonEncode(pack.toJson());

      // The status ships under its hyphenated name, and the citation
      // ships with it: benchmark name, manifest entry, pinned file,
      // and hash all visible in the pack JSON itself.
      expect(text.contains('"verification":"benchmark-derived"'), isTrue,
          reason: text);
      expect(text.contains('"manifestEntryID":"fixture-benchmark-monthly"'),
          isTrue,
          reason: text);
      // Note: Swift's Foundation JSONEncoder escapes "/" as "\/" in
      // strings, so the Swift test asserts the escaped form. The
      // canonical encoder here does not escape "/", which is a
      // formatting difference only — canonical comparison parses
      // both sides — so this suite asserts the unescaped form, and
      // the exact value is proven by the decode round-trip below.
      expect(text.contains('"pinnedFile":"fixture/fixture-benchmark.csv"'),
          isTrue,
          reason: text);
      expect(
          text.contains(
              '0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef'),
          isTrue,
          reason: text);

      final decoded = MarketDataPack.fromJson(parseJson(text));
      expect(decoded, pack);
      final decodedPoint =
          decoded.seriesFor('market-average-fixture')?.points.first;
      expect(decodedPoint?.verification, VerificationStatus.benchmarkDerived);
      expect(decodedPoint?.benchmarkCitation, fixtureCitation());
      expect(decodedPoint?.benchmarkCitation?.series, 'Fixture market series');
      expect(decodedPoint?.benchmarkCitation?.period, '1929-10');
    });

    test('testBenchmarkDerivedStatusIsNotVerified', () {
      // The ruling's core distinction: benchmark-derived is its own
      // status, with its own raw value, never the verified value.
      expect(VerificationStatus.benchmarkDerived.rawValue, 'benchmark-derived');
      expect(VerificationStatus.benchmarkDerived,
          isNot(VerificationStatus.verified));
    });

    test('testPricePointWrittenBeforeSpecificationV3DecodesWithoutCitation',
        () {
      // A Specification v2 point: no benchmarkCitation key at all.
      // It must still decode, with a null citation and its original
      // status, so existing packs are untouched by the v3 addition.
      const json =
          '{"closeEighths":800,"date":{"day":5,"month":10,"year":1929},"verification":"unverified"}';
      final point = PricePoint.fromJson(parseJson(json));
      expect(point.closeEighths, PriceEighths(800));
      expect(point.verification, VerificationStatus.unverified);
      expect(point.benchmarkCitation, isNull);
    });
  });
}
