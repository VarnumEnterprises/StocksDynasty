import 'package:stocks_dynasty_data/stocks_dynasty_data.dart';
import 'package:stocks_dynasty_engine/stocks_dynasty_engine.dart';
import 'package:test/test.dart';

/// Pack loading tests. The JSON below is written in the Swift
/// encoder's shape: dates as {day, month, year} objects, prices as
/// bare integers of eighths, null optional fields absent.
void main() {
  const loader = PackLoader();

  test('loads a pack in Swift-encoded shape', () {
    const text = '''
{
  "packID": "loader-fixture",
  "packVersion": 3,
  "dataStatus": "unverified",
  "companies": [
    {
      "id": "fixture-co",
      "name": "Fixture Company",
      "eraAbbreviationVerification": "unverified",
      "modernSymbol": "FX",
      "modernSymbolVerification": "unverified",
      "industry": "Fixture",
      "listingDate": {"year": 1926, "month": 1, "day": 1},
      "note": "Loader test fixture."
    }
  ],
  "series": [
    {
      "companyID": "fixture-co",
      "points": [
        {"date": {"year": 1926, "month": 1, "day": 2}, "closeEighths": 800, "verification": "unverified"},
        {"date": {"year": 1929, "month": 10, "day": 31}, "closeEighths": 640,
         "verification": "benchmark-derived",
         "benchmarkCitation": {
           "benchmarkName": "Fixture Benchmark",
           "manifestEntryID": "fixture-entry",
           "pinnedFile": "fixture/file.csv",
           "sha256": "0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef",
           "series": "Fixture series",
           "period": "1929-10"
         }}
      ]
    }
  ],
  "events": [],
  "corporateActions": []
}
''';
    final pack = loader.loadFromJsonString(text);
    expect(pack.packID, 'loader-fixture');
    expect(pack.company('fixture-co')?.modernSymbol, 'FX');
    // A company with no delisting key decodes with a null record.
    expect(pack.company('fixture-co')?.delisting, isNull);
    final points = pack.seriesFor('fixture-co')!.points;
    expect(points.length, 2);
    expect(points[1].verification, VerificationStatus.benchmarkDerived);
    expect(points[1].benchmarkCitation?.manifestEntryID, 'fixture-entry');
    // No look-ahead through the loaded pack.
    expect(
        pack
            .priceOf('fixture-co',
                asOf: const GameDate(year: 1926, month: 6, day: 1))
            ?.closeEighths,
        PriceEighths(800));
  });

  test('a pack without the corporateActions key still loads', () {
    // The Swift initializer defaults the log list to empty and its
    // Codable synthesis falls back to the default.
    const text = '''
{"packID": "v1-shape", "packVersion": 1, "dataStatus": "placeholder",
 "companies": [], "series": [], "events": []}
''';
    final pack = loader.loadFromJsonString(text);
    expect(pack.corporateActions, isEmpty);
  });

  test('duplicate company identifiers are rejected', () {
    const text = '''
{"packID": "dup", "packVersion": 1, "dataStatus": "placeholder",
 "companies": [
   {"id": "x", "name": "X", "eraAbbreviationVerification": "placeholder",
    "modernSymbolVerification": "placeholder", "industry": "F",
    "listingDate": {"year": 1926, "month": 1, "day": 1}, "note": "n"},
   {"id": "x", "name": "X Again", "eraAbbreviationVerification": "placeholder",
    "modernSymbolVerification": "placeholder", "industry": "F",
    "listingDate": {"year": 1926, "month": 1, "day": 1}, "note": "n"}
 ],
 "series": [], "events": [], "corporateActions": []}
''';
    expect(() => loader.loadFromJsonString(text), throwsFormatException);
  });

  test('a series naming an unknown company is rejected', () {
    const text = '''
{"packID": "orphan", "packVersion": 1, "dataStatus": "placeholder",
 "companies": [],
 "series": [{"companyID": "ghost", "points": []}],
 "events": [], "corporateActions": []}
''';
    expect(() => loader.loadFromJsonString(text), throwsFormatException);
  });
}
