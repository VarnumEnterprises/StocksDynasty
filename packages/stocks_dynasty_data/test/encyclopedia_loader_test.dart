import 'package:stocks_dynasty_data/stocks_dynasty_data.dart';
import 'package:stocks_dynasty_engine/stocks_dynasty_engine.dart';
import 'package:test/test.dart';

/// Encyclopedia loading tests (the 0.16.x line, Decisions 242,
/// 243, 249, and 250): the book pack loads whole in its own
/// shape, and the loader's structural validation rejects the
/// incoherent forms — a duplicated term, a standing at war
/// with the text carried, a source list neither standing nor
/// marked standing-empty, growth sections out of order, and a
/// cross-reference to an entry the set does not carry.
void main() {
  const loader = PackLoader();

  String entryJson({
    String term = 'Syndicate',
    String standing = 'summaryComplete',
    String extra = '',
    String sources = '"sources": ["Fixture Source, Jan 1930"],',
  }) {
    return '''
    {
      "term": "$term",
      "summary": "A fixture summary for $term.",
      "standing": "$standing",
      $extra
      $sources
      "era": 1,
      "subject": "Offerings and Syndicates"
    }''';
  }

  String bookText(String entries) {
    return '''
{
  "packID": "encyclopedia-loader-fixture",
  "packVersion": 1,
  "entries": [$entries]
}''';
  }

  test('testBookPackLoadsWhole', () {
    final pack = loader.loadEncyclopediaBookFromJsonString(
      bookText(entryJson()),
    );
    expect(pack.packID, 'encyclopedia-loader-fixture');
    expect(pack.entries, hasLength(1));
    expect(pack.entries.single.term, 'Syndicate');
    expect(pack.entries.single.standing,
        EncyclopediaStanding.summaryComplete);
  });

  test('testDuplicateTermIsRejected', () {
    expect(
      () => loader.loadEncyclopediaBookFromJsonString(
        bookText('${entryJson()}, ${entryJson()}'),
      ),
      throwsFormatException,
    );
  });

  test('testFullArticleWithoutArticleIsRejected', () {
    expect(
      () => loader.loadEncyclopediaBookFromJsonString(
        bookText(entryJson(standing: 'fullArticle')),
      ),
      throwsFormatException,
    );
  });

  test('testSummaryCompleteWithArticleIsRejected', () {
    expect(
      () => loader.loadEncyclopediaBookFromJsonString(
        bookText(entryJson(
          extra: '"articleParagraphs": [[{"text": "An article."}]],',
        )),
      ),
      throwsFormatException,
    );
  });

  test('testEmptySourcesWithoutMarkerIsRejected', () {
    expect(
      () => loader.loadEncyclopediaBookFromJsonString(
        bookText(entryJson(sources: '"sources": [],')),
      ),
      throwsFormatException,
    );
  });

  test('testEmptySourcesWithMarkerLoads', () {
    final pack = loader.loadEncyclopediaBookFromJsonString(
      bookText(entryJson(
        sources: '"sources": [], "sourcesStandingEmpty": true,',
      )),
    );
    expect(pack.entries.single.sources, isEmpty);
    expect(pack.entries.single.sourcesStandingEmpty, isTrue);
  });

  test('testGrowthSectionsOutOfOrderAreRejected', () {
    expect(
      () => loader.loadEncyclopediaBookFromJsonString(
        bookText(entryJson(
          extra: '''
          "growthSections": [
            {"date": {"year": 2003, "month": 3, "day": 3},
             "heading": "Later First",
             "paragraphs": [[{"text": "Later."}]]},
            {"date": {"year": 1987, "month": 6, "day": 1},
             "heading": "Earlier Second",
             "paragraphs": [[{"text": "Earlier."}]]}
          ],''',
        )),
      ),
      throwsFormatException,
    );
  });

  test('testSeeAlsoNamingAMissingEntryIsRejected', () {
    expect(
      () => loader.loadEncyclopediaBookFromJsonString(
        bookText(entryJson(extra: '"seeAlso": ["Dividend"],')),
      ),
      throwsFormatException,
    );
  });

  test('testMarketPackEntryPopulationIsValidated', () {
    final text = '''
{
  "packID": "entry-market-loader-fixture",
  "packVersion": 1,
  "dataStatus": "placeholder",
  "companies": [],
  "series": [],
  "events": [],
  "encyclopediaEntries": [${entryJson()}, ${entryJson()}]
}''';
    expect(() => loader.loadFromJsonString(text), throwsFormatException);
  });
}
