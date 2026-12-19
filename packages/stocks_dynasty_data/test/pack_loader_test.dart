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

  test('a pack carrying an externalDistribution entry loads whole', () {
    // The acceptance the Data lane's 1932 reissue waits on
    // (DATA-DECISIONS-2026-12-13-v55): the entry as the pack
    // carries it — General Electric, record December 16, 1932,
    // one share of Radio Corporation of America for each six
    // shares held, verified — decodes through the loader with
    // every field intact, recorded-only.
    const text = '''
{
  "packID": "external-distribution-fixture",
  "packVersion": 1,
  "dataStatus": "verified",
  "companies": [
    {
      "id": "general-electric",
      "name": "General Electric Company",
      "eraAbbreviationVerification": "verified",
      "modernSymbolVerification": "verified",
      "industry": "Electrical Manufacturing",
      "listingDate": {"year": 1926, "month": 1, "day": 1},
      "note": "Loader test fixture."
    },
    {
      "id": "radio-corporation-of-america",
      "name": "Radio Corporation of America",
      "eraAbbreviationVerification": "verified",
      "modernSymbolVerification": "verified",
      "industry": "Radio",
      "listingDate": {"year": 1926, "month": 1, "day": 1},
      "note": "Loader test fixture."
    }
  ],
  "series": [],
  "events": [],
  "corporateActions": [
    {
      "companyID": "general-electric",
      "actions": [
        {
          "date": {"year": 1932, "month": 12, "day": 16},
          "kind": "externalDistribution",
          "verification": "verified",
          "note": "Loader test fixture: the General Electric distribution entry.",
          "ratioNumerator": 1,
          "ratioDenominator": 6,
          "successorCompanyID": "radio-corporation-of-america"
        }
      ]
    }
  ]
}
''';
    final pack = loader.loadFromJsonString(text);
    final action = pack.corporateActions.single.actions.single;
    expect(action.kind, CorporateActionKind.externalDistribution);
    expect(action.date, const GameDate(year: 1932, month: 12, day: 16));
    expect(action.ratioNumerator, 1);
    expect(action.ratioDenominator, 6);
    expect(action.successorCompanyID, 'radio-corporation-of-america');
    expect(action.verification, VerificationStatus.verified);
    expect(action.isMechanicallyApplied, isFalse);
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

  test('a duplicate price series is rejected, with the company named', () {
    // Bug Sweep M-10 (Dec 19, 2026): the model's readers return
    // the first series for a company, so a second series would
    // load cleanly and stand unreachable forever; validation now
    // refuses it and names the company it duplicates.
    const text = '''
{"packID": "dup-series", "packVersion": 1, "dataStatus": "placeholder",
 "companies": [
   {"id": "x", "name": "X", "eraAbbreviationVerification": "placeholder",
    "modernSymbolVerification": "placeholder", "industry": "F",
    "listingDate": {"year": 1926, "month": 1, "day": 1}, "note": "n"}
 ],
 "series": [
   {"companyID": "x", "points": []},
   {"companyID": "x", "points": []}
 ],
 "events": [], "corporateActions": []}
''';
    expect(
      () => loader.loadFromJsonString(text),
      throwsA(isA<FormatException>().having(
          (e) => e.message, 'message', contains('Duplicate price series'))),
    );
    expect(
      () => loader.loadFromJsonString(text),
      throwsA(isA<FormatException>()
          .having((e) => e.message, 'message', contains('x'))),
    );
  });

  test('a duplicate corporate-action log is rejected, with the company named',
      () {
    const text = '''
{"packID": "dup-log", "packVersion": 1, "dataStatus": "placeholder",
 "companies": [
   {"id": "x", "name": "X", "eraAbbreviationVerification": "placeholder",
    "modernSymbolVerification": "placeholder", "industry": "F",
    "listingDate": {"year": 1926, "month": 1, "day": 1}, "note": "n"}
 ],
 "series": [],
 "events": [],
 "corporateActions": [
   {"companyID": "x", "actions": []},
   {"companyID": "x", "actions": []}
 ]}
''';
    expect(
      () => loader.loadFromJsonString(text),
      throwsA(isA<FormatException>().having((e) => e.message, 'message',
          contains('Duplicate corporate-action log'))),
    );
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
