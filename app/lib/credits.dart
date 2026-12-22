// The Credits page of the Game Encyclopedia: the page Gregory
// ruled on Dec 11, 2026 — a credits page listing and linking
// all citations and sources used for the encyclopedia entries,
// the company profiles, the news, and the stock prices — in
// the form approved with Mockup 22.
//
// THE PAGE IS GENERATED, NEVER HAND-LISTED. Nothing in this
// file names a source the game carries. The aggregation below
// reads the citation data the carriers themselves hold — the
// encyclopedia entries' sources (lib/encyclopedia.dart), the
// descriptions file's citations (lib/company.dart), the news
// deck's per-item citations (lib/news.dart), the starter
// pack's price points and their routes (the engine's pack
// model, with the route rule of lib/company.dart), and the
// commission schedule's citation as the engine's revision
// notes carry it — and composes the page from what it finds.
// A later pack or entry that adds a source adds it to this
// page with no change to any list here, because there is no
// list here.
//
// Each distinct citation stands once, in the one citation
// format (Decision 63: source name, comma, date), rendered by
// the standing CitationLink of lib/links.dart: a link only
// where the project holds a real address for the source, plain
// text otherwise — never dressed as a link. The page's opening
// paragraph says so, in the words of the approved drawing.
//
// The two download-era families the data model carries — the
// cross-verified points (two independent pinned routes
// agreeing within one-eighth) and the benchmark-derived points
// (pinned benchmark files) — stand in the Stock Prices group
// when, and only when, the pack in hand ships a point under
// their labels. No point in the Era 1 pack carries either
// status, so neither family stands on the Era 1 page; the
// first era whose pack ships such a point gains the family
// from the data, which is the generation working, not a
// special case.

import 'package:material_ui/material_ui.dart';
import 'package:stocks_dynasty_engine/stocks_dynasty_engine.dart';

import 'advance.dart';
import 'brand.dart';
import 'company.dart';
import 'data_set.dart';
import 'encyclopedia.dart';
import 'founding.dart';
import 'links.dart';
import 'news.dart';

/// One block of a credits group: a line of prose (where the
/// group carries one) and the citations that stand under it,
/// each on its own line.
class CreditsBlock {
  const CreditsBlock({this.line, required this.citations});

  /// The block's prose line, composed from the carriers. Null
  /// where the block is citations alone.
  final String? line;

  /// The block's distinct citations, in the order the carriers
  /// first present them.
  final List<String> citations;
}

/// One headed group of the Credits page.
class CreditsGroup {
  const CreditsGroup({required this.heading, required this.blocks});

  /// The group's head, in Title Case.
  final String heading;

  /// The group's blocks, in standing order.
  final List<CreditsBlock> blocks;

  /// Every citation the group carries, in standing order.
  List<String> get citations {
    return <String>[
      for (final CreditsBlock block in blocks) ...block.citations,
    ];
  }
}

/// The whole Credits page, composed: its groups in the ruled
/// order — Encyclopedia Entries, Company Profiles, News, Stock
/// Prices, and The Commission Schedule last. A group whose
/// carriers hold no citation does not stand.
class CreditsRecord {
  const CreditsRecord(this.groups);

  final List<CreditsGroup> groups;
}

/// The short month names of the citation dates, as the deck's
/// own citations carry them ("Jan 2, 1926").
const List<String> _kShortMonthNames = <String>[
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

/// "Jan 2, 1926" for an engine date: the date form of the
/// deck's citations and of the News group's span.
String _issueDate(GameDate date) {
  return '${_kShortMonthNames[date.month - 1]} ${date.day}, ${date.year}';
}

/// A small count in words, as the page's prose speaks its
/// counts ("two records", "eighty items", "twenty-seven
/// issues"). Counts past ninety-nine stand in figures, which
/// the prose of a later, larger era can carry without a
/// longer table here.
String _countWord(int count) {
  const List<String> ones = <String>[
    'zero',
    'one',
    'two',
    'three',
    'four',
    'five',
    'six',
    'seven',
    'eight',
    'nine',
    'ten',
    'eleven',
    'twelve',
    'thirteen',
    'fourteen',
    'fifteen',
    'sixteen',
    'seventeen',
    'eighteen',
    'nineteen',
  ];
  const List<String> tens = <String>[
    '',
    '',
    'twenty',
    'thirty',
    'forty',
    'fifty',
    'sixty',
    'seventy',
    'eighty',
    'ninety',
  ];
  if (count < 0 || count > 99) {
    return '$count';
  }
  if (count < 20) {
    return ones[count];
  }
  final int rest = count % 10;
  if (rest == 0) {
    return tens[count ~/ 10];
  }
  return '${tens[count ~/ 10]}-${ones[rest]}';
}

String _capitalized(String text) {
  if (text.isEmpty) {
    return text;
  }
  return text[0].toUpperCase() + text.substring(1);
}

/// The distinct values of [values], in first-appearance order.
List<String> _distinctInOrder(Iterable<String> values) {
  final Set<String> seen = <String>{};
  final List<String> result = <String>[];
  for (final String value in values) {
    if (seen.add(value)) {
      result.add(value);
    }
  }
  return result;
}

/// The source a citation names: the text before its first
/// comma, in the standing reading of lib/links.dart.
String _citationSource(String citation) {
  final int comma = citation.indexOf(',');
  return (comma < 0 ? citation : citation.substring(0, comma)).trim();
}

/// A citation for a span of price points, in the company
/// page's own rule (lib/company.dart): the source name, then
/// the year the points cover, or the run of years where they
/// span more than one.
String _spanCitation(String source, List<PricePoint> points) {
  int? first;
  int? last;
  for (final PricePoint point in points) {
    if (first == null || point.date.year < first) {
      first = point.date.year;
    }
    if (last == null || point.date.year > last) {
      last = point.date.year;
    }
  }
  if (first == null || last == null) {
    return source;
  }
  if (first == last) {
    return '$source, $first';
  }
  return '$source, $first–$last';
}

/// The years a set of points covers, in the span form of
/// [_spanCitation] without a source name.
String _yearSpan(List<PricePoint> points) {
  int? first;
  int? last;
  for (final PricePoint point in points) {
    if (first == null || point.date.year < first) {
      first = point.date.year;
    }
    if (last == null || point.date.year > last) {
      last = point.date.year;
    }
  }
  if (first == null || last == null) {
    return '';
  }
  if (first == last) {
    return '$first';
  }
  return '$first–$last';
}

/// Composes the Credits page from the carriers in hand. Pure
/// and synchronous, so the composition can be tested against
/// fixture carriers as readily as against the bundled ones.
///
/// [schedule] defaults to the engine's researched New York
/// Stock Exchange schedule; its citation is read from the
/// revision notes the engine carries, never restated here.
CreditsRecord buildCreditsRecord({
  required CompanyDescriptions descriptions,
  required NewsDeck deck,
  required MarketDataPack pack,
  CommissionSchedule? schedule,
}) {
  final List<CreditsGroup> groups = <CreditsGroup>[];

  // Encyclopedia Entries: the distinct sources of every entry
  // in the book, in the book's own order. The book stands in
  // its content pack (Decision 242); the generation reads the
  // standing book the pack loaded, as it read the constants
  // before them.
  final List<String> entrySources = _distinctInOrder(<String>[
    for (final EncyclopediaEntry entry in standingEncyclopediaEntries())
      ...entry.sources,
  ]);
  if (entrySources.isNotEmpty) {
    groups.add(
      CreditsGroup(
        heading: 'Encyclopedia Entries',
        blocks: <CreditsBlock>[
          CreditsBlock(
            line: entrySources.length == 1
                ? 'The articles of this volume rest on one record of '
                      'the trade.'
                : 'The articles of this volume rest on '
                      '${_countWord(entrySources.length)} records of '
                      'the trade.',
            citations: entrySources,
          ),
        ],
      ),
    );
  }

  // Company Profiles: the distinct citations of the whole
  // descriptions file, in the file's own order.
  final List<CompanyDescription> records = descriptions.records.toList();
  final List<String> profileCitations = _distinctInOrder(<String>[
    for (final CompanyDescription record in records) ...record.citations,
  ]);
  if (profileCitations.isNotEmpty) {
    // The drawing's "same pair" is a pair of records — of
    // sources, not of citation strings: the Chronicle stands
    // in both groups under a different month, as the record
    // itself dates it.
    final Set<String> profileSources = profileCitations
        .map(_citationSource)
        .toSet();
    final Set<String> entrySourceSet = entrySources
        .map(_citationSource)
        .toSet();
    final bool sameSet =
        profileSources.length == entrySourceSet.length &&
        profileSources.containsAll(entrySourceSet);
    final String standing;
    if (sameSet && profileSources.length == 2) {
      standing = 'the same pair of records';
    } else if (sameSet) {
      standing = 'the same records';
    } else if (profileCitations.length == 1) {
      standing = 'one record of the trade';
    } else {
      standing = '${_countWord(profileCitations.length)} records of the trade';
    }
    final bool oneOpening =
        records.isNotEmpty &&
        records.every(
          (CompanyDescription record) =>
              record.asOf == records.first.asOf && record.asOf.month == 1,
        );
    groups.add(
      CreditsGroup(
        heading: 'Company Profiles',
        blocks: <CreditsBlock>[
          CreditsBlock(
            line:
                'The descriptions and facts of the '
                '${_countWord(records.length)} companies stand on '
                '$standing${oneOpening ? ', read at the opening of the year' : ''}.',
            citations: profileCitations,
          ),
        ],
      ),
    );
  }

  // News: the deck's citations, grouped by their source, each
  // source cited once with the run of its issues as its date —
  // the credits page names the run; the deck's own per-item
  // citations keep the exact dates.
  final Map<String, List<GameDate>> issuesBySource = <String, List<GameDate>>{};
  for (final NewsItem item in deck.items) {
    for (final String citation in item.citations) {
      issuesBySource
          .putIfAbsent(_citationSource(citation), () => <GameDate>[])
          .add(item.date);
    }
  }
  if (issuesBySource.isNotEmpty) {
    final List<String> newsCitations = <String>[];
    for (final MapEntry<String, List<GameDate>> entry in issuesBySource.entries) {
      final List<GameDate> dates = entry.value.toList()
        ..sort((GameDate a, GameDate b) => a.compareTo(b));
      if (dates.first == dates.last) {
        newsCitations.add('${entry.key}, ${_issueDate(dates.first)}');
      } else {
        newsCitations.add(
          '${entry.key}, ${_issueDate(dates.first)} – ${_issueDate(dates.last)}',
        );
      }
    }
    final int issueCount = deck.items
        .map((NewsItem item) => item.date)
        .toSet()
        .length;
    groups.add(
      CreditsGroup(
        heading: 'News',
        blocks: <CreditsBlock>[
          CreditsBlock(
            line:
                'Each item in the morning paper was written from the '
                'Saturday issue it names: ${_countWord(deck.items.length)} '
                'items from ${_countWord(issueCount)} issues of '
                '${issuesBySource.length == 1 ? 'one chronicle of the trade' : '${_countWord(issuesBySource.length)} chronicles of the trade'}.',
            citations: newsCitations,
          ),
        ],
      ),
    );
  }

  // Stock Prices: the pack's routes, under the company page's
  // own route rule — the Curb houses of kCurbCompanyIDs from
  // the New York Times Curb table, every other house from The
  // Annalist with the Chronicle range check standing beside it.
  //
  // The credited span runs over the era record: the points
  // dated on or after the pack's first listing. The one point
  // before it in the starter pack is the December 1925
  // baseline, carried so the first change can be computed;
  // the pack's own company notes name it the baseline month,
  // and the approved drawing credits the era year.
  GameDate? firstListing;
  for (final Company company in pack.companies) {
    if (firstListing == null || company.listingDate < firstListing) {
      firstListing = company.listingDate;
    }
  }
  if (firstListing != null) {
    final List<PricePoint> exchangePoints = <PricePoint>[];
    final List<PricePoint> curbPoints = <PricePoint>[];
    final List<PricePoint> crossVerifiedPoints = <PricePoint>[];
    final Map<String, List<PricePoint>> benchmarkPoints =
        <String, List<PricePoint>>{};
    for (final PriceSeries series in pack.series) {
      final bool curb = kCurbCompanyIDs.contains(series.companyID);
      for (final PricePoint point in series.points) {
        if (point.date < firstListing) {
          continue;
        }
        (curb ? curbPoints : exchangePoints).add(point);
        if (point.verification == VerificationStatus.crossVerified &&
            point.crossVerifiedCitation != null) {
          crossVerifiedPoints.add(point);
        }
        final BenchmarkCitation? benchmark = point.benchmarkCitation;
        if (point.verification == VerificationStatus.benchmarkDerived &&
            benchmark != null) {
          benchmarkPoints
              .putIfAbsent(benchmark.benchmarkName, () => <PricePoint>[])
              .add(point);
        }
      }
    }
    final List<String> routeCitations = <String>[
      if (exchangePoints.isNotEmpty) ...<String>[
        _spanCitation('The Annalist', exchangePoints),
        _spanCitation('Commercial and Financial Chronicle', exchangePoints),
      ],
      if (curbPoints.isNotEmpty) _spanCitation('New York Times', curbPoints),
    ];
    if (routeCitations.isNotEmpty ||
        crossVerifiedPoints.isNotEmpty ||
        benchmarkPoints.isNotEmpty) {
      final StringBuffer line = StringBuffer(
        'The weekly closes were read from the era tables.',
      );
      if (exchangePoints.isNotEmpty) {
        line.write(
          ' The Stock Exchange names follow The Annalist, and each '
          'close stands checked against the range the Chronicle '
          'printed for its own day.',
        );
      }
      if (curbPoints.isNotEmpty) {
        final List<String> curbNames = <String>[
          for (final Company company in pack.companies)
            if (kCurbCompanyIDs.contains(company.id)) company.name,
        ];
        final String joined = curbNames.length <= 1
            ? curbNames.join()
            : '${curbNames.sublist(0, curbNames.length - 1).join(', ')}, '
                  'and ${curbNames.last}';
        line.write(
          ' ${_capitalized(_countWord(curbNames.length))} '
          '${curbNames.length == 1 ? 'house trades' : 'houses trade'} '
          'on the Curb — $joined — and their closes come from the '
          'Curb table of the New York Times.',
        );
      }
      final List<CreditsBlock> blocks = <CreditsBlock>[
        CreditsBlock(line: line.toString(), citations: routeCitations),
      ];
      if (crossVerifiedPoints.isNotEmpty) {
        final List<String> routeNames = <String>[];
        for (final PricePoint point in crossVerifiedPoints) {
          final CrossVerifiedCitation citation = point.crossVerifiedCitation!;
          for (final CrossVerifiedRoute route in <CrossVerifiedRoute>[
            citation.routeA,
            citation.routeB,
          ]) {
            final String year = route.vintageDate.split('-').first;
            final String composed = int.tryParse(year) != null
                ? '${route.routeName}, $year'
                : route.routeName;
            if (!routeNames.contains(composed)) {
              routeNames.add(composed);
            }
          }
        }
        blocks.add(
          CreditsBlock(
            line:
                'Some closes stand cross-verified, each read from two '
                'independent routes that agreed within one-eighth of '
                'a dollar; their routes stand here.',
            citations: routeNames,
          ),
        );
      }
      if (benchmarkPoints.isNotEmpty) {
        blocks.add(
          CreditsBlock(
            line:
                'The benchmark-derived values were read from the '
                'pinned benchmark files named here.',
            citations: <String>[
              for (final MapEntry<String, List<PricePoint>> entry
                  in benchmarkPoints.entries)
                '${entry.key}, ${_yearSpan(entry.value)}',
            ],
          ),
        );
      }
      groups.add(CreditsGroup(heading: 'Stock Prices', blocks: blocks));
    }
  }

  // The Commission Schedule: the citation the engine's
  // revision notes carry, in the one format — the surname and
  // year of each "Name (Year)" the notes name, stated once.
  final CommissionSchedule standingSchedule =
      schedule ?? CommissionSchedule.nyseFixed;
  final RegExp noteCitation = RegExp(r'([A-Z][A-Za-z]+) \((\d{4})\)');
  final List<String> scheduleCitations = _distinctInOrder(<String>[
    for (final CommissionRevision revision in standingSchedule.revisions)
      for (final RegExpMatch match in noteCitation.allMatches(revision.note))
        '${match.group(1)}, ${match.group(2)}',
  ]);
  if (scheduleCitations.isNotEmpty) {
    groups.add(
      CreditsGroup(
        heading: 'The Commission Schedule',
        blocks: <CreditsBlock>[
          CreditsBlock(
            line:
                'The fixed commissions charged on the Trading Floor '
                'follow the schedule of the New York Stock Exchange, '
                'as tabulated in Appendix A of the study the research '
                'files cite.',
            citations: scheduleCitations,
          ),
        ],
      ),
    );
  }

  return CreditsRecord(groups);
}

/// Loads the standing carriers and composes the Credits page
/// from them: the bundled descriptions, the bundled news deck,
/// and the standing data set's founding pack, each through its
/// standing loader, so the page is composed of the same readings
/// the rest of the game stands on — the credits of a game name
/// the carriers of the century that game stands in (Decision
/// 136), and the page a player opens from the title screen,
/// before any game stands, composes from the historical set,
/// the standing the run opens on.
Future<CreditsRecord> loadCreditsRecord() async {
  final CompanyDescriptions descriptions = await loadCompanyDescriptions();
  final NewsDeck deck = await loadNewsDeck();
  final MarketDataPack pack = await loadFoundingPack(standingDataSet);
  return buildCreditsRecord(descriptions: descriptions, deck: deck, pack: pack);
}

/// The Credits page itself, in the book form of Mockup 19 and
/// Mockup 22: the navy header band naming the book and the
/// in-game month, the Volume plaque, the page on ledger paper,
/// and the standing footer line. Reached from the article
/// page's footer, where the encyclopedia's own navigation
/// stands. Reading never advances the clock.
class EncyclopediaCreditsPage extends StatelessWidget {
  const EncyclopediaCreditsPage({super.key, required this.date});

  /// The in-game date the player stands on, carried so the
  /// page's dateline follows the era, as the article page's
  /// does.
  final GameDate date;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3E9D2),
      appBar: AppBar(
        backgroundColor: kBrandNavy,
        foregroundColor: kBrassGold,
        title: Text(
          'The Game Encyclopedia',
          style: brandSerif(
            fontSize: 22,
            color: kBrassGold,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: FutureBuilder<CreditsRecord>(
        future: loadCreditsRecord(),
        builder: (BuildContext context, AsyncSnapshot<CreditsRecord> snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Text(
                  'The credits could not be read just now. The '
                  'records behind this book stand as they are '
                  'recorded all the same.',
                  style: brandSerif(fontSize: 16, color: kInkBrown),
                ),
              ),
            );
          }
          final CreditsRecord? record = snapshot.data;
          if (record == null) {
            return const Center(child: CircularProgressIndicator());
          }
          return _body(context, record);
        },
      ),
    );
  }

  Widget _body(BuildContext context, CreditsRecord record) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(28, 24, 28, 32),
      children: <Widget>[
        Container(
          padding: const EdgeInsets.fromLTRB(22, 16, 22, 16),
          decoration: BoxDecoration(
            color: kBrandNavy,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Semantics(
                      header: true,
                      child: Text(
                        'The Game Encyclopedia',
                        style: brandSerif(
                          fontSize: 24,
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'In-Game Date • ${formatMonthYear(date)}',
                      style: TextStyle(
                        fontSize: 13.5,
                        color: const Color(0xFFC9CDDE),
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  border: Border.all(
                    color: const Color(0xFFD2A636),
                    width: 1.5,
                  ),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  'Volume I',
                  style: brandSerif(
                    fontSize: 14,
                    color: const Color(0xFFD2A636),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        Container(
          padding: const EdgeInsets.fromLTRB(26, 22, 26, 22),
          decoration: BoxDecoration(
            color: const Color(0xFFFFFBEE),
            border: Border.all(color: const Color(0xFFD8CBA6)),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Semantics(
                header: true,
                child: Center(
                  child: Text(
                    'Credits',
                    style: brandSerif(
                      fontSize: 30,
                      color: kBrandNavy,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Container(height: 2, color: kInkBrown.withValues(alpha: 0.65)),
              const SizedBox(height: 3),
              Container(height: 1, color: kInkBrown.withValues(alpha: 0.4)),
              const SizedBox(height: 16),
              Text(
                'Every fact in this book was read from a printed '
                'record of its day. This page names the records '
                'behind the entries, the company profiles, the '
                'morning paper, and the prices, so any reader can '
                'follow a claim back to the paper it came from. A '
                'source in underlined type is a link, and the link '
                'opens the archive where the record is kept. A '
                'source in plain type is read issue by issue in '
                'bound volumes; no single address holds it, and '
                'the game does not dress it as one.',
                style: TextStyle(fontSize: 15.5, color: kInkBrown, height: 1.6),
              ),
              for (int i = 0; i < record.groups.length; i++) ...<Widget>[
                const SizedBox(height: 18),
                Container(height: 1, color: const Color(0xFFD8CBA6)),
                const SizedBox(height: 14),
                _group(record.groups[i]),
              ],
            ],
          ),
        ),
        const SizedBox(height: 20),
        LayoutBuilder(
          builder: (BuildContext stripContext, BoxConstraints constraints) {
            final Widget line = Text(
              'Reading never advances the clock. Take all the time you '
              'need.',
              style: TextStyle(
                fontSize: 14,
                color: const Color(0xFF5A5344),
                fontStyle: FontStyle.italic,
              ),
            );
            final Widget back = DeskPlaque(
              label: 'Back',
              semanticsLabel: 'Back',
              width: 170,
              height: 44,
              fontSize: 15.5,
              onPressed: () {
                Navigator.of(context).pop();
              },
            );
            if (constraints.maxWidth < 560) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[line, const SizedBox(height: 12), back],
              );
            }
            return Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: <Widget>[Expanded(child: line), back],
            );
          },
        ),
      ],
    );
  }

  Widget _group(CreditsGroup group) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Semantics(
          header: true,
          child: Text(
            group.heading,
            style: brandSerif(
              fontSize: 19,
              color: kBrandNavy,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        for (final CreditsBlock block in group.blocks) ...<Widget>[
          if (block.line != null) ...<Widget>[
            const SizedBox(height: 6),
            Text(
              block.line!,
              style: TextStyle(fontSize: 15.5, color: kInkBrown, height: 1.55),
            ),
          ],
          const SizedBox(height: 6),
          Padding(
            padding: const EdgeInsets.only(left: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                for (final String citation in block.citations)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: CitationLink(citation: citation, fontSize: 15),
                  ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
