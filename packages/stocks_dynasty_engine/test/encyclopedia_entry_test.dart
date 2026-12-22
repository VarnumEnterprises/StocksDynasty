import 'package:stocks_dynasty_engine/stocks_dynasty_engine.dart';
import 'package:test/test.dart';

/// The encyclopedia entry record tests (the 0.16.x line,
/// Decisions 241 to 252): the record kind decodes and encodes
/// whole, the book pack carries its entries as its own pack, a
/// market pack written before the kind stood decodes with no
/// entries and encodes exactly as it did, and the growth
/// sections ride the record in date order.
void main() {
  group('EncyclopediaEntryRecordTests', () {
    EncyclopediaEntryRecord articleEntry() {
      return EncyclopediaEntryRecord(
        term: 'Syndicate',
        summary: 'A syndicate is a group of houses.',
        standing: EncyclopediaStanding.fullArticle,
        articleParagraphs: [
          [
            const EncyclopediaTextSpan.text('A syndicate joins '),
            const EncyclopediaTextSpan.link('Participant'),
            const EncyclopediaTextSpan.text(' houses.'),
          ],
        ],
        seeAlso: const ['Participant'],
        sources: const ['Commercial and Financial Chronicle, Oct 1928'],
        era: 1,
        subject: 'Offerings and Syndicates',
        growthSections: [
          EncyclopediaGrowthSection(
            date: const GameDate(year: 1987, month: 6, day: 1),
            heading: 'The Selling Group',
            paragraphs: [
              [const EncyclopediaTextSpan.text('The group widened.')]
            ],
          ),
          EncyclopediaGrowthSection(
            date: const GameDate(year: 2003, month: 3, day: 3),
            heading: 'The Syndicate in the Electronic Age',
            paragraphs: [
              [const EncyclopediaTextSpan.text('The wires carried it.')]
            ],
            advantageBearing: true,
          ),
        ],
      );
    }

    EncyclopediaEntryRecord summaryEntry() {
      return EncyclopediaEntryRecord(
        term: 'Participant',
        summary: 'A participant holds one allotted share.',
        standing: EncyclopediaStanding.summaryComplete,
        sources: const [],
        sourcesStandingEmpty: true,
        era: 1,
        subject: 'Offerings and Syndicates',
      );
    }

    test('testArticleEntryRoundTripsThroughJSON', () {
      final entry = articleEntry();
      final text = canonicalJsonEncode(entry.toJson());
      final decoded = EncyclopediaEntryRecord.fromJson(parseJson(text));
      expect(decoded, entry);
      expect(decoded.hasFullArticle, isTrue);
      expect(decoded.growthSections, hasLength(2));
      expect(decoded.growthSections.last.advantageBearing, isTrue);
    });

    test('testSummaryEntryRoundTripsThroughJSON', () {
      final entry = summaryEntry();
      final text = canonicalJsonEncode(entry.toJson());
      final decoded = EncyclopediaEntryRecord.fromJson(parseJson(text));
      expect(decoded, entry);
      expect(decoded.hasFullArticle, isFalse);
      expect(decoded.articleParagraphs, isNull);
      expect(decoded.sourcesStandingEmpty, isTrue);
    });

    test('testBookPackRoundTripsAndFindsItsEntries', () {
      final pack = EncyclopediaBookPack(
        packID: 'encyclopedia-book-fixture',
        packVersion: 1,
        entries: [articleEntry(), summaryEntry()],
      );
      final text = canonicalJsonEncode(pack.toJson());
      final decoded = EncyclopediaBookPack.fromJson(parseJson(text));
      expect(decoded, pack);
      expect(decoded.entryFor('Syndicate')?.term, 'Syndicate');
      expect(decoded.entryFor('Headquarters'), isNull);
    });

    test('testEmptyBookPackEncodesWithoutAnEntriesKey', () {
      final pack = EncyclopediaBookPack(
        packID: 'encyclopedia-book-empty',
        packVersion: 1,
      );
      final encoded = pack.toJson();
      expect(encoded.containsKey('entries'), isFalse);
      final decoded = EncyclopediaBookPack.fromJson(parseJson(
        canonicalJsonEncode(encoded),
      ));
      expect(decoded.entries, isEmpty);
    });

    test('testMarketPackWithoutEntriesEncodesByteIdentical', () {
      final pack = MarketDataPack(
        packID: 'entry-market-fixture',
        packVersion: 1,
        companies: const [],
        series: const [],
        events: const [],
        dataStatus: VerificationStatus.placeholder,
      );
      final encoded = pack.toJson();
      expect(encoded.containsKey('encyclopediaEntries'), isFalse);
      final decoded = MarketDataPack.fromJson(parseJson(
        canonicalJsonEncode(encoded),
      ));
      expect(decoded, pack);
      expect(decoded.encyclopediaEntries, isEmpty);
    });

    test('testMarketPackCarriesEntriesByTerm', () {
      final pack = MarketDataPack(
        packID: 'entry-market-fixture',
        packVersion: 1,
        companies: const [],
        series: const [],
        events: const [],
        encyclopediaEntries: [articleEntry(), summaryEntry()],
        dataStatus: VerificationStatus.placeholder,
      );
      final text = canonicalJsonEncode(pack.toJson());
      final decoded = MarketDataPack.fromJson(parseJson(text));
      expect(decoded, pack);
      expect(decoded.encyclopediaEntryFor('Participant')?.summary,
          'A participant holds one allotted share.');
      expect(decoded.encyclopediaEntryFor('Dividend'), isNull);
    });
  });
}
