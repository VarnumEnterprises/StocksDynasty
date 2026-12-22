/// The encyclopedia entry record: one entry of the Game
/// Encyclopedia, as the content pack carries it — its term, its
/// summary, its ruled standing, its article where the standing
/// is a full article, its dated growth sections, its source
/// list, its era and subject keys, and its advantage-bearing
/// flag (the 0.16.x line, Decisions 241 to 252).
///
/// Decision 242: the entries live in a content pack of their
/// own, era-keyed within it, one book for both data sets; the
/// record kind also rides a market data pack, on the offering
/// record's pattern, so an era pack can carry entries of its
/// own — a pack written before the entry record existed
/// carries no encyclopediaEntries field and decodes exactly as
/// before (see MarketDataPack in company.dart).
///
/// The record states what the research settled and nothing
/// more. An entry whose source list does not yet stand in the
/// record says so on its face (sourcesStandingEmpty), in the
/// honest-gap discipline: the list is never invented to fill
/// the field (Decision 250's standard, carried as data).
library;

import 'game_date.dart';
import 'json_codec.dart';
import 'sorting.dart';

/// The ruled standing of one entry (Decision 243): a full
/// article, or summary-complete — complete at summary length,
/// the summary its finished form. No third standing stands in
/// the book the player opens: the entry-in-preparation state
/// is abolished as a player-facing state entire.
enum EncyclopediaStanding {
  fullArticle('fullArticle', 'Full Article'),
  summaryComplete('summaryComplete', 'Summary Complete');

  final String rawValue;

  /// The standing's name, as the contents surface states it.
  final String label;
  const EncyclopediaStanding(this.rawValue, this.label);

  static EncyclopediaStanding fromJson(Object? json) {
    final raw = asString(json, 'EncyclopediaStanding');
    for (final value in EncyclopediaStanding.values) {
      if (value.rawValue == raw) return value;
    }
    throw FormatException('Unknown EncyclopediaStanding: $raw');
  }

  String toJson() => rawValue;
}

/// One run of an entry's article text: plain text, or the name
/// of an encyclopedia term the run links to (the cross-links of
/// Decisions 64(b) and 244, carried as data).
class EncyclopediaTextSpan {
  const EncyclopediaTextSpan.text(this.text) : term = null;

  const EncyclopediaTextSpan.link(this.term) : text = null;

  final String? text;
  final String? term;

  factory EncyclopediaTextSpan.fromJson(Object? json) {
    final map = asObject(json, 'EncyclopediaTextSpan');
    final term = asStringOrNull(map['term'], 'term');
    if (term != null) {
      return EncyclopediaTextSpan.link(term);
    }
    return EncyclopediaTextSpan.text(asString(map['text'], 'text'));
  }

  Map<String, Object?> toJson() => {
        if (term != null) 'term': term,
        if (text != null) 'text': text,
      };

  @override
  bool operator ==(Object other) =>
      other is EncyclopediaTextSpan && other.text == text && other.term == term;

  @override
  int get hashCode => Object.hash(text, term);
}

/// The inset illustration of the article form: a heading and a
/// short scene that teaches by example, carrying no invented
/// figures.
class EncyclopediaIllustrationData {
  final String heading;
  final List<EncyclopediaTextSpan> spans;

  EncyclopediaIllustrationData({
    required this.heading,
    required List<EncyclopediaTextSpan> spans,
  }) : spans = List.unmodifiable(spans);

  factory EncyclopediaIllustrationData.fromJson(Object? json) {
    final map = asObject(json, 'EncyclopediaIllustrationData');
    return EncyclopediaIllustrationData(
      heading: asString(map['heading'], 'heading'),
      spans: [
        for (final span in asArray(map['spans'], 'spans'))
          EncyclopediaTextSpan.fromJson(span)
      ],
    );
  }

  Map<String, Object?> toJson() => {
        'heading': heading,
        'spans': [for (final span in spans) span.toJson()],
      };

  @override
  bool operator ==(Object other) =>
      other is EncyclopediaIllustrationData &&
      other.heading == heading &&
      listEquals(other.spans, spans);

  @override
  int get hashCode => Object.hash(heading, Object.hashAll(spans));
}

/// One dated growth section of an entry (Decision 249): the
/// section an entry gains as its subject develops, keyed to
/// the date it appears. Nothing already written is contradicted
/// by a growth section, only added to. A section flagged
/// advantage-bearing rides the player's Settings standing of
/// Decision 247, like an entry so flagged.
class EncyclopediaGrowthSection {
  /// The morning the section appears, in both forms.
  final GameDate date;

  /// The section's heading, as the article states it.
  final String heading;

  /// The section's text, in paragraphs of runs.
  final List<List<EncyclopediaTextSpan>> paragraphs;

  /// Whether the section carries knowledge that would give a
  /// player an unfair advantage read early (Decision 247).
  final bool advantageBearing;

  EncyclopediaGrowthSection({
    required this.date,
    required this.heading,
    required List<List<EncyclopediaTextSpan>> paragraphs,
    this.advantageBearing = false,
  }) : paragraphs = List.unmodifiable([
          for (final paragraph in paragraphs)
            List<EncyclopediaTextSpan>.unmodifiable(paragraph)
        ]);

  factory EncyclopediaGrowthSection.fromJson(Object? json) {
    final map = asObject(json, 'EncyclopediaGrowthSection');
    return EncyclopediaGrowthSection(
      date: GameDate.fromJson(map['date']),
      heading: asString(map['heading'], 'heading'),
      paragraphs: [
        for (final paragraph in asArray(map['paragraphs'], 'paragraphs'))
          [
            for (final span in asArray(paragraph, 'paragraph'))
              EncyclopediaTextSpan.fromJson(span)
          ]
      ],
      advantageBearing: map['advantageBearing'] == null
          ? false
          : map['advantageBearing'] is bool
              ? map['advantageBearing'] as bool
              : throw const FormatException(
                  'EncyclopediaGrowthSection.advantageBearing must be a '
                  'boolean'),
    );
  }

  Map<String, Object?> toJson() => {
        if (advantageBearing) 'advantageBearing': true,
        'date': date.toJson(),
        'heading': heading,
        'paragraphs': [
          for (final paragraph in paragraphs)
            [for (final span in paragraph) span.toJson()]
        ],
      };

  @override
  bool operator ==(Object other) =>
      other is EncyclopediaGrowthSection &&
      other.date == date &&
      other.heading == heading &&
      other.advantageBearing == advantageBearing &&
      _paragraphsEqual(other.paragraphs, paragraphs);

  @override
  int get hashCode => Object.hash(
        date,
        heading,
        advantageBearing,
        Object.hashAll([
          for (final paragraph in paragraphs) Object.hashAll(paragraph)
        ]),
      );
}

bool _paragraphsEqual(
  List<List<EncyclopediaTextSpan>> a,
  List<List<EncyclopediaTextSpan>> b,
) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (!listEquals(a[i], b[i])) return false;
  }
  return true;
}

int _paragraphsHash(List<List<EncyclopediaTextSpan>> paragraphs) {
  return Object.hashAll([
    for (final paragraph in paragraphs) Object.hashAll(paragraph)
  ]);
}

/// One encyclopedia entry, as the pack carries it.
class EncyclopediaEntryRecord {
  /// The term the entry stands under: the book's one alphabet
  /// is keyed by it, and the dotted links name it.
  final String term;

  /// The entry's summary: the text of the hover and focus
  /// card, and the whole of the entry where the standing is
  /// summary-complete.
  final String summary;

  /// The entry's ruled standing (Decision 243), marked when
  /// its era population was settled.
  final EncyclopediaStanding standing;

  /// The full article's text, in paragraphs of runs. Present
  /// where the standing is fullArticle; null where the
  /// standing is summaryComplete.
  final List<List<EncyclopediaTextSpan>>? articleParagraphs;

  /// The inset illustration, where the article carries one.
  final EncyclopediaIllustrationData? illustration;

  /// The entries the article names at its foot.
  final List<String> seeAlso;

  /// The entry's source list, in the standing format of
  /// Decisions 55, 56, and 63 (Decision 250).
  final List<String> sources;

  /// Whether the entry's source list stands empty in the
  /// record: the honest-gap marker of Decision 250's standard
  /// carried as data. True stands only with an empty list;
  /// the data package's loader refuses any other pairing, so
  /// a list is never silently absent and never invented.
  final bool sourcesStandingEmpty;

  /// The era the entry's population was settled in, 1 to 9:
  /// the browse-by-era key of Decision 245.
  final int era;

  /// The subject the entry stands under on the contents
  /// surface: the browse-by-subject key of Decision 245.
  final String subject;

  /// Whether the entry carries knowledge that would give a
  /// player an unfair advantage read early (Decision 247):
  /// the one gated kind in the book, and gated only by the
  /// player's own Settings standing.
  final bool advantageBearing;

  /// The entry's dated growth sections (Decision 249), in
  /// the record's order, which the loader keeps ascending.
  final List<EncyclopediaGrowthSection> growthSections;

  EncyclopediaEntryRecord({
    required this.term,
    required this.summary,
    required this.standing,
    List<List<EncyclopediaTextSpan>>? articleParagraphs,
    this.illustration,
    List<String> seeAlso = const [],
    List<String> sources = const [],
    this.sourcesStandingEmpty = false,
    required this.era,
    required this.subject,
    this.advantageBearing = false,
    List<EncyclopediaGrowthSection> growthSections = const [],
  })  : articleParagraphs = articleParagraphs == null
            ? null
            : List.unmodifiable([
                for (final paragraph in articleParagraphs)
                  List<EncyclopediaTextSpan>.unmodifiable(paragraph)
              ]),
        seeAlso = List.unmodifiable(seeAlso),
        sources = List.unmodifiable(sources),
        growthSections = List.unmodifiable(growthSections);

  factory EncyclopediaEntryRecord.fromJson(Object? json) {
    final map = asObject(json, 'EncyclopediaEntryRecord');
    return EncyclopediaEntryRecord(
      term: asString(map['term'], 'term'),
      summary: asString(map['summary'], 'summary'),
      standing: EncyclopediaStanding.fromJson(map['standing']),
      articleParagraphs: map['articleParagraphs'] == null
          ? null
          : [
              for (final paragraph
                  in asArray(map['articleParagraphs'], 'articleParagraphs'))
                [
                  for (final span in asArray(paragraph, 'paragraph'))
                    EncyclopediaTextSpan.fromJson(span)
                ]
            ],
      illustration: map['illustration'] == null
          ? null
          : EncyclopediaIllustrationData.fromJson(map['illustration']),
      seeAlso: map['seeAlso'] == null
          ? const []
          : [
              for (final term in asArray(map['seeAlso'], 'seeAlso'))
                asString(term, 'seeAlso')
            ],
      sources: map['sources'] == null
          ? const []
          : [
              for (final source in asArray(map['sources'], 'sources'))
                asString(source, 'sources')
            ],
      sourcesStandingEmpty: map['sourcesStandingEmpty'] == null
          ? false
          : map['sourcesStandingEmpty'] is bool
              ? map['sourcesStandingEmpty'] as bool
              : throw const FormatException(
                  'EncyclopediaEntryRecord.sourcesStandingEmpty must be a '
                  'boolean'),
      era: asInt(map['era'], 'era'),
      subject: asString(map['subject'], 'subject'),
      advantageBearing: map['advantageBearing'] == null
          ? false
          : map['advantageBearing'] is bool
              ? map['advantageBearing'] as bool
              : throw const FormatException(
                  'EncyclopediaEntryRecord.advantageBearing must be a '
                  'boolean'),
      growthSections: map['growthSections'] == null
          ? const []
          : [
              for (final section
                  in asArray(map['growthSections'], 'growthSections'))
                EncyclopediaGrowthSection.fromJson(section)
            ],
    );
  }

  Map<String, Object?> toJson() => {
        if (advantageBearing) 'advantageBearing': true,
        if (articleParagraphs != null)
          'articleParagraphs': [
            for (final paragraph in articleParagraphs!)
              [for (final span in paragraph) span.toJson()]
          ],
        'era': era,
        if (growthSections.isNotEmpty)
          'growthSections': [
            for (final section in growthSections) section.toJson()
          ],
        if (illustration != null) 'illustration': illustration!.toJson(),
        if (seeAlso.isNotEmpty) 'seeAlso': seeAlso,
        'sources': sources,
        if (sourcesStandingEmpty) 'sourcesStandingEmpty': true,
        'standing': standing.toJson(),
        'subject': subject,
        'summary': summary,
        'term': term,
      };

  /// True where the entry carries a full article.
  bool get hasFullArticle => standing == EncyclopediaStanding.fullArticle;

  @override
  bool operator ==(Object other) =>
      other is EncyclopediaEntryRecord &&
      other.term == term &&
      other.summary == summary &&
      other.standing == standing &&
      ((other.articleParagraphs == null && articleParagraphs == null) ||
          (other.articleParagraphs != null &&
              articleParagraphs != null &&
              _paragraphsEqual(other.articleParagraphs!, articleParagraphs!))) &&
      other.illustration == illustration &&
      listEquals(other.seeAlso, seeAlso) &&
      listEquals(other.sources, sources) &&
      other.sourcesStandingEmpty == sourcesStandingEmpty &&
      other.era == era &&
      other.subject == subject &&
      other.advantageBearing == advantageBearing &&
      listEquals(other.growthSections, growthSections);

  @override
  int get hashCode => Object.hash(
        term,
        summary,
        standing,
        articleParagraphs == null ? null : _paragraphsHash(articleParagraphs!),
        illustration,
        Object.hashAll(seeAlso),
        Object.hashAll(sources),
        sourcesStandingEmpty,
        era,
        subject,
        advantageBearing,
        Object.hashAll(growthSections),
      );
}

/// The encyclopedia content pack (Decision 242): the book as
/// its own pack, era-keyed within it, one book for both data
/// sets. Loaded like the rest of the game's content, through
/// the data package's PackLoader.
class EncyclopediaBookPack {
  final String packID;
  final int packVersion;
  final List<EncyclopediaEntryRecord> entries;

  EncyclopediaBookPack({
    required this.packID,
    required this.packVersion,
    List<EncyclopediaEntryRecord> entries = const [],
  }) : entries = List.unmodifiable(entries);

  factory EncyclopediaBookPack.fromJson(Object? json) {
    final map = asObject(json, 'EncyclopediaBookPack');
    return EncyclopediaBookPack(
      packID: asString(map['packID'], 'packID'),
      packVersion: asInt(map['packVersion'], 'packVersion'),
      entries: map['entries'] == null
          ? const []
          : [
              for (final entry in asArray(map['entries'], 'entries'))
                EncyclopediaEntryRecord.fromJson(entry)
            ],
    );
  }

  Map<String, Object?> toJson() => {
        // Written only where the pack carries entries, on the
        // priceUnit pattern: a pack with no entries encodes
        // exactly as a pack that never carried the kind.
        if (entries.isNotEmpty)
          'entries': [for (final entry in entries) entry.toJson()],
        'packID': packID,
        'packVersion': packVersion,
      };

  /// The entry standing under one term, or null.
  EncyclopediaEntryRecord? entryFor(String term) {
    for (final entry in entries) {
      if (entry.term == term) return entry;
    }
    return null;
  }

  @override
  bool operator ==(Object other) =>
      other is EncyclopediaBookPack &&
      other.packID == packID &&
      other.packVersion == packVersion &&
      listEquals(other.entries, entries);

  @override
  int get hashCode =>
      Object.hash(packID, packVersion, Object.hashAll(entries));
}
