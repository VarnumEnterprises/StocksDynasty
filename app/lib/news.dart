// Stocks Dynasty — the morning paper: the Era 1 news deck and
// the newspaper every week and month opens with.
//
// Decision 83 (Gregory, Dec 7, 2026): each advance of the clock —
// a weekly step or a monthly step, taken from any screen — starts
// the new period with the display of the newspaper, in the
// approved news form (Mockup 7), carrying the items dated up to
// that morning and no later. The player reads the paper and
// dismisses it to go about the firm's business, landing back
// where the step was taken. A step that crosses no dated item
// prints no paper. The founding morning stands under the same
// rule: the first week of a new firm opens with its paper.
//
// This file carries the deck and the paper. The deck itself —
// data-proof/starter-slice/news-deck-1926-h1.json, eighty items
// written from the Commercial and Financial Chronicle issues of
// January 2 through July 3, 1926, each item dated by the Saturday
// issue its facts appeared in and written only from knowledge in
// print by that morning (NEWS-DECK-REPORT-2026-12-07-v1) — is
// bundled as an app asset beside the pack asset and read by the
// loader below.
//
// The loader stands in the app layer, the way the save store
// stands in lib/saves.dart: the deck is presentation data for the
// paper, not market data for the engine, so the data package —
// whose PackLoader guards the pack the engine trades on — is not
// extended to carry it. The deck is parsed here, plainly, from
// the bundled JSON, and a deck that cannot be read fails its
// load: at a founding the firm does not open, stated in a plain
// dialog, exactly as a failed pack load is handled. The deck's
// research apparatus (each item's grounding note, naming the
// issue and page its facts were read from) is not player-facing
// and is not carried past the parse; what the paper prints is the
// headline, the body, the companies an item touches, and its
// citations.
//
// The paper's interval rule is the no-look-ahead rule in its
// dated form: a step from one date to the next prints the items
// dated after the old date and on or before the new one — never
// an item before its date, and never an item twice, because a
// later step's interval begins where the last one ended. The
// founding morning prints the items dated on or before January 2,
// 1926. A restored firm prints nothing for dates already passed:
// the paper is a step event, not a state, and no route rebuilds
// one from a save.
//
// The paper's form follows Mockup 7: the masthead — The Firm's
// Morning Paper — over its dateline, the lead item standing large
// at the head, the remaining items following in date order as
// dated articles, company items carrying their companies' names
// on a plaque line in the mockup's manner, and the dismissal
// standing at the top left where the mockup's back plaque stands,
// labeled for the screen the step was taken from. Two of the
// mockup's drawn furnishings stood as a placeholder, stated in
// the build report: the market-average figure in the top bar (the
// game ships no index figure — Q2 of the dataset decisions — so
// the bar's right box carries the morning's date and the words
// Market Open, and no number is invented for it). The company
// plaques' tap-to-view route, the newspaper build's second
// placeholder, is discharged by the company detail build: each
// plaque is now a live door to that company's page
// (lib/company.dart), and the paper carries the firm's session
// for the door to open on.
//
// Accessibility, under the standing policy: the masthead and
// every headline carry header semantics, the items read in their
// printed order, the citations stand at each item's foot in the
// standard format (source name, comma, date — Decision 63), and
// the dismissal is one plain labeled plaque, reachable by
// keyboard and screen reader alike. The paper introduces no
// animation of any kind, so Reduce Motion has nothing to forgive,
// and it traps no one: dismissal is always the one action at the
// top of the page.

import 'dart:async';
import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;
import 'package:material_ui/material_ui.dart';
import 'package:stocks_dynasty_engine/stocks_dynasty_engine.dart';

import 'advance.dart';
import 'brand.dart';
import 'company.dart';
import 'data_set.dart';
import 'founding.dart';
import 'links.dart';
import 'saves.dart';

/// The bundled news deck's asset path, as declared in the app
/// pubspec.
const String kNewsDeckAsset = 'assets/news/news-deck-1926-h1.json';

/// The Era 2 news deck's asset path (the Era Transition
/// build, Dec 13, 2026): the dated items of 1937 to 1949,
/// loaded with the Era 1 deck and merged in date order, so
/// the paper prints the era's mornings as the clock reaches
/// them and never before.
const String kEra2NewsDeckAsset = 'assets/news/news-deck-era2.json';

/// The Era 3 news deck's asset path (the Era 3 transition
/// build, Dec 14, 2026): the forty-six dated items of 1950 to
/// 1962, loaded with the earlier decks and merged in date
/// order on the same terms.
const String kEra3NewsDeckAsset = 'assets/news/news-deck-era3.json';

/// The Era 4 news deck's asset path (the Era 4 transition
/// build, Dec 14, 2026): the fifty-seven dated items of 1963
/// to 1974, loaded with the earlier decks and merged in date
/// order on the same terms.
const String kEra4NewsDeckAsset = 'assets/news/news-deck-era4.json';

/// The Era 5 news deck's asset path (the Era 5 transition
/// build, Dec 14, 2026): the fifty-seven dated items of 1975
/// to 1987, loaded with the earlier decks and merged in date
/// order on the same terms.
const String kEra5NewsDeckAsset = 'assets/news/news-deck-era5.json';

/// The Era 6 news deck's asset path (the Era 6 transition
/// build, Dec 16, 2026): the fifty-seven dated items of 1988
/// to 1999, loaded with the earlier decks and merged in date
/// order on the same terms.
const String kEra6NewsDeckAsset = 'assets/news/news-deck-era6.json';

/// The Era 7 news deck's asset path (the Era 7 transition
/// build, Dec 17, 2026): the fifty-eight dated items of 2000
/// to 2008, loaded with the earlier decks and merged in date
/// order on the same terms.
const String kEra7NewsDeckAsset = 'assets/news/news-deck-era7.json';

/// The Era 8 news deck's asset path (the Era 8 transition
/// build, Dec 18, 2026): the sixty dated items of 2009 to
/// 2019, loaded with the earlier decks and merged in date
/// order on the same terms.
const String kEra8NewsDeckAsset = 'assets/news/news-deck-era8.json';

/// The Era 9 news deck's asset path (the Era 9 transition
/// build, Dec 18, 2026): the sixty dated items of 2020 to
/// 2026, loaded with the earlier decks and merged in date
/// order on the same terms — the last deck of the century,
/// the merged paper standing at 529 items whole.
const String kEra9NewsDeckAsset = 'assets/news/news-deck-era9.json';

/// The historical set's deck files, in the order they merge:
/// the whole paper of the Real World Data set (Decision 136),
/// era by era as the decks have landed.
const List<String> kHistoricalDeckAssets = <String>[
  kNewsDeckAsset,
  kEra2NewsDeckAsset,
  kEra3NewsDeckAsset,
  kEra4NewsDeckAsset,
  kEra5NewsDeckAsset,
  kEra6NewsDeckAsset,
  kEra7NewsDeckAsset,
  kEra8NewsDeckAsset,
  kEra9NewsDeckAsset,
];

/// The Invented Century's story deck files, in the order they
/// merge (Decisions 136 and 137): the dataset line's nine era
/// story decks under its shipped names, one for each era of the
/// invented century. The files landed from the dataset line as
/// shipped (data-proof/trial, TRIAL-DATA-COVERAGE-2026-12-16-v1)
/// and stand bundled under these names, carried into the game's
/// deck shape at intake — each item's date written as the
/// game's decks write it, and its company list under the game's
/// own field name; every word, date, and company is the shipped
/// file's own. The set's load fails whole on a file that cannot
/// be read, and the founding gate states the standing plainly
/// rather than print the other set's paper — a game in progress
/// never mixes sets.
const List<String> kInventedCenturyDeckAssets = <String>[
  'assets/news/news-deck-trial-era1.json',
  'assets/news/news-deck-trial-era2.json',
  'assets/news/news-deck-trial-era3.json',
  'assets/news/news-deck-trial-era4.json',
  'assets/news/news-deck-trial-era5.json',
  'assets/news/news-deck-trial-era6.json',
  'assets/news/news-deck-trial-era7.json',
  'assets/news/news-deck-trial-era8.json',
  'assets/news/news-deck-trial-era9.json',
];

/// The deck files of one data set, in merge order: the paper a
/// game standing on the set prints.
List<String> newsDeckAssetsFor(GameDataSet set) {
  switch (set) {
    case GameDataSet.realWorld:
      return kHistoricalDeckAssets;
    case GameDataSet.inventedCentury:
      return kInventedCenturyDeckAssets;
  }
}

/// The paper's name, as Mockup 7's masthead carries it.
const String kPaperName = "The Firm's Morning Paper";

/// One dated item of the deck: the facts of one Saturday issue,
/// written from that morning's knowledge alone.
class NewsItem {
  const NewsItem({
    required this.date,
    required this.kind,
    required this.headline,
    required this.body,
    required this.companyIDs,
    required this.citations,
    this.marking,
  });

  /// The morning the item may first be shown: the date of the
  /// Chronicle issue it was written from.
  final GameDate date;

  /// The deck's kind for the item: market, economy, company, or
  /// world.
  final String kind;

  /// The headline, in Title Case, as the deck carries it.
  final String headline;

  /// The item's text, in the house voice.
  final String body;

  /// The starter companies the item touches, by pack id.
  final List<String> companyIDs;

  /// The item's citations, each in the standard format (source
  /// name, comma, date).
  final List<String> citations;

  /// The item's marking, where the deck carries one (the Era
  /// 2 deck's form): a Decision 42 announcement of a mechanic
  /// its date switches on, the era's one Big-Event Day, or a
  /// piece of era texture. The marking is data, read from the
  /// deck — no headline or date in the code names one. Null
  /// on every unmarked item, which is every Era 1 item.
  final String? marking;

  /// Whether the item is a Decision 42 announcement.
  bool get isAnnouncement =>
      marking != null && marking!.startsWith('Decision 42');

  /// Whether the item is the deck's marked Big-Event Day.
  bool get isBigEventDay =>
      marking != null && marking!.startsWith('Big-Event Day');

  /// The item's section label on the paper, in the era paper's
  /// own sectioning.
  String get kindLabel {
    switch (kind) {
      case 'market':
        return 'The Market';
      case 'economy':
        return 'The Economy';
      case 'company':
        return 'Company News';
      case 'world':
        return 'The World';
      default:
        return 'The News';
    }
  }
}

/// The whole deck, in date order: the items the papers of the
/// playable span are printed from.
class NewsDeck {
  const NewsDeck(this.items);

  /// Every item in the deck, in date order (and in the deck's own
  /// order within a date, which is the order its issue carried
  /// them).
  final List<NewsItem> items;

  /// The items one step prints: dated after [from] (the morning
  /// the step was taken from) and on or before [to] (the morning
  /// it lands on). An item is never shown before its date, and
  /// never shown twice: the next step's interval opens where this
  /// one closed.
  List<NewsItem> itemsCrossed(GameDate from, GameDate to) {
    return items
        .where((NewsItem item) => item.date > from && item.date <= to)
        .toList();
  }

  /// The items dated on or before [date]: the founding morning's
  /// paper, printed for the day the firm opens.
  List<NewsItem> itemsOnOrBefore(GameDate date) {
    return items.where((NewsItem item) => item.date <= date).toList();
  }
}

final Map<GameDataSet, NewsDeck> _newsDecks = <GameDataSet, NewsDeck>{};
final Map<GameDataSet, Future<NewsDeck>> _newsDeckLoads =
    <GameDataSet, Future<NewsDeck>>{};

/// The one load of the standing data set's bundled news decks,
/// shared by every founding and every step, in the starter pack
/// loader's manner: the parsed deck is kept per set for the
/// length of the run (Decision 136), so the paper a game prints
/// is always its own century's paper and no game ever mixes
/// sets. The standing set is the run's (lib/data_set.dart): the
/// founding sets it as the player chooses, and the restore sets
/// it from the saved firm's record before anything loads. A
/// failed load is never replaced by invented items: the future
/// fails, and the caller says so.
Future<NewsDeck> loadNewsDeck() {
  final GameDataSet set = standingDataSet;
  final NewsDeck? ready = _newsDecks[set];
  if (ready != null) {
    return Future<NewsDeck>.value(ready);
  }
  return _newsDeckLoads[set] ??= Future.wait<String>(<Future<String>>[
    for (final String asset in newsDeckAssetsFor(set))
      rootBundle.loadString(asset),
  ]).then((List<String> texts) {
    final List<NewsItem> items = <NewsItem>[
      for (final String text in texts) ...parseNewsDeck(text).items,
    ]..sort((NewsItem a, NewsItem b) => a.date.compareTo(b.date));
    final NewsDeck deck = NewsDeck(items);
    _newsDecks[set] = deck;
    return deck;
  });
}

/// Parses the deck's JSON: the top-level items array, each item
/// carrying its ISO date, kind, headline, body, the companies it
/// touches, and its citations. A malformed deck throws, and the
/// load fails with it — no partial paper is ever printed from a
/// deck that did not read whole.
NewsDeck parseNewsDeck(String text) {
  final Object? decoded = jsonDecode(text);
  if (decoded is! Map<String, Object?>) {
    throw const FormatException('The news deck is not a JSON object.');
  }
  final Object? rawItems = decoded['items'];
  if (rawItems is! List) {
    throw const FormatException('The news deck carries no items list.');
  }
  final List<NewsItem> items = <NewsItem>[];
  for (final Object? raw in rawItems) {
    if (raw is! Map<String, Object?>) {
      throw const FormatException('A news item is not a JSON object.');
    }
    items.add(
      NewsItem(
        date: _parseDeckDate(raw['date']),
        kind: _deckString(raw, 'kind'),
        headline: _deckString(raw, 'headline'),
        body: _deckString(raw, 'body'),
        companyIDs: _deckStringList(raw, 'companies'),
        citations: _deckStringList(raw, 'citations'),
        marking: raw['marking'] is String ? raw['marking'] as String : null,
      ),
    );
  }
  items.sort((NewsItem a, NewsItem b) => a.date.compareTo(b.date));
  return NewsDeck(items);
}

GameDate _parseDeckDate(Object? raw) {
  if (raw is! String) {
    throw const FormatException('A news item carries no date.');
  }
  final List<String> parts = raw.split('-');
  if (parts.length != 3) {
    throw FormatException('A news item date is not an ISO date: $raw');
  }
  return GameDate(
    year: int.parse(parts[0]),
    month: int.parse(parts[1]),
    day: int.parse(parts[2]),
  );
}

String _deckString(Map<String, Object?> item, String field) {
  final Object? raw = item[field];
  if (raw is! String) {
    throw FormatException('A news item carries no $field.');
  }
  return raw;
}

List<String> _deckStringList(Map<String, Object?> item, String field) {
  final Object? raw = item[field];
  if (raw is! List) {
    throw FormatException('A news item carries no $field list.');
  }
  return raw.map((Object? entry) {
    if (entry is! String) {
      throw FormatException('A news item $field entry is not a string.');
    }
    return entry;
  }).toList();
}

/// The weekday names, for the paper's dateline.
const List<String> kWeekdayNames = <String>[
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

/// "Saturday, January 9, 1926" for a game date: the paper's
/// dateline in full. The weekday is the calendar's own, computed
/// from the date — the era's Saturdays are the deck's spine, and
/// the daily steps of an event week carry their true days.
String formatPaperDate(GameDate date) {
  final int weekday =
      DateTime(date.year, date.month, date.day).weekday; // 1 Mon – 7 Sun
  return '${kWeekdayNames[weekday - 1]}, '
      '${kMonthNames[date.month - 1]} ${date.day}, ${date.year}';
}

/// The paper's form (Decision 91): the newspaper's look and feel
/// evolves with the era, exactly as the game's art, display type,
/// assistant, and encyclopedia evolve — a print broadsheet in the
/// early decades, an online news form in the modern era, a blog
/// form after that, and so on. The form is chosen by the in-game
/// date alone, here, so a later era's form slots into the same
/// step machinery without rework. The discipline underneath never
/// varies by form: dated items, no look-ahead, citations carried,
/// and no paper on a step that crosses no item.
enum NewspaperForm {
  /// The print broadsheet of the early decades: Mockup 7's form.
  broadsheet,

  /// The online news site form, from April 29, 1996: the
  /// whole paper standing on the wire — the same dated
  /// items, the same citations, the same discipline — in
  /// the site form of the era's papers of the first rank.
  online,
}

/// The first morning the paper takes its online form:
/// April 29, 1996, the morning the financial paper of
/// record launched its first full online site (the Era 6
/// news deck's keying, ERA6-NEWS-DECK-2026-12-16-v1). The
/// printed broadsheet form stands for every paper dated on
/// or before Saturday, April 27, 1996; the online news
/// site form stands for every paper dated on or after this
/// morning. The turn is announced in the deck as a
/// Decision 42 item at its date.
const GameDate kNewspaperOnlineFrom = GameDate(year: 1996, month: 4, day: 29);

/// The form the paper takes on [date]: the broadsheet until
/// the online turn of April 29, 1996, the online news site
/// form from that morning — the one choice point Decision
/// 91 named, keyed on the Era 6 deck's record.
NewspaperForm newspaperFormForDate(GameDate date) {
  return date.compareTo(kNewspaperOnlineFrom) >= 0
      ? NewspaperForm.online
      : NewspaperForm.broadsheet;
}

/// The morning paper itself: one issue, printed for one morning,
/// standing over the screen the step was taken from. Dismissing
/// it — the one plaque at its top — returns the player to that
/// screen, where the step's own notice slip stands.
class NewspaperPage extends StatelessWidget {
  const NewspaperPage({
    super.key,
    required this.items,
    required this.date,
    required this.pack,
    required this.dismissalLabel,
    required this.session,
  });

  /// The items this issue carries, in date order. Never empty: a
  /// step that crosses no item prints no paper, and no empty
  /// newspaper is ever built.
  final List<NewsItem> items;

  /// The morning the paper is printed for: the date the step
  /// landed on, or the founding day.
  final GameDate date;

  /// The firm's market data pack, for the names of the companies
  /// the items touch.
  final MarketDataPack pack;

  /// The open firm's session: the company plaques open the
  /// Company Detail page on this session's engine, so the page
  /// they land on stops at the morning the paper was printed
  /// for. The paper itself reads nothing else from the session.
  final FirmSession session;

  /// The dismissal plaque's label, naming the screen the step was
  /// taken from: the mockup's back plaque, addressed to its true
  /// destination ("Back to Office", "Back to the Trading Floor",
  /// "Back to Your Portfolio").
  final String dismissalLabel;

  String _companyName(String companyID) {
    return pack.company(companyID)?.name ?? companyID;
  }

  @override
  Widget build(BuildContext context) {
    // The form is the date's (Decision 91): the step machinery
    // that brought the player here does not know or care which
    // form prints the morning.
    switch (newspaperFormForDate(date)) {
      case NewspaperForm.broadsheet:
        return _buildBroadsheet(context);
      case NewspaperForm.online:
        return _buildOnline(context);
    }
  }

  /// The online form: the paper standing on the wire from
  /// April 29, 1996 — the site's own chrome (a deep band
  /// carrying the paper's name and its online standing, the
  /// page a plain column on the screen's gray), and inside
  /// it the morning's issue entire: the same top bar, the
  /// same masthead, the same lead and articles the
  /// broadsheet prints, because what changed at the turn is
  /// the paper's form and nothing of its discipline —
  /// dated items only, no look-ahead, citations in the
  /// standard format (Decision 91).
  Widget _buildOnline(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE8EAEC),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 860),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 36,
                  vertical: 26,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Container(
                      key: const ValueKey<String>('newspaper-online-band'),
                      decoration: const BoxDecoration(color: kBrandNavy),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 12,
                      ),
                      child: Row(
                        children: <Widget>[
                          Expanded(
                            child: Text(
                              kPaperName,
                              style: brandSerif(
                                fontSize: 19,
                                color: const Color(0xFFF5F5F2),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          Text(
                            'The Online Edition',
                            style: brandSerif(
                              fontSize: 14,
                              color: const Color(0xFFF5F5F2),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    _buildTopBar(context),
                    const SizedBox(height: 26),
                    _buildMasthead(),
                    const SizedBox(height: 22),
                    _buildLead(context, items.first),
                    for (final NewsItem item in items.skip(1))
                      _buildArticle(context, item),
                    const SizedBox(height: 26),
                    Container(height: 2, color: kBrassGold),
                    const SizedBox(height: 10),
                    Text(
                      'The paper is printed from the record of its '
                      'morning, and from no later day.',
                      textAlign: TextAlign.center,
                      style: brandSerif(
                        fontSize: 13.5,
                        color: kInkBrown.withValues(alpha: 0.75),
                        height: 1.45,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// The broadsheet form: Mockup 7's arrangement in the 1926
  /// palette — the dismissal plaque and the morning's box across
  /// the top, the masthead, the lead story standing large, and
  /// the remaining items as dated articles.
  Widget _buildBroadsheet(BuildContext context) {
    return Scaffold(
      backgroundColor: kPaperCream,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 860),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 36,
                  vertical: 26,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    _buildTopBar(context),
                    const SizedBox(height: 26),
                    _buildMasthead(),
                    const SizedBox(height: 22),
                    _buildLead(context, items.first),
                    for (final NewsItem item in items.skip(1))
                      _buildArticle(context, item),
                    const SizedBox(height: 26),
                    Container(height: 2, color: kBrassGold),
                    const SizedBox(height: 10),
                    Text(
                      'The paper is printed from the record of its '
                      'morning, and from no later day.',
                      textAlign: TextAlign.center,
                      style: brandSerif(
                        fontSize: 13.5,
                        color: kInkBrown.withValues(alpha: 0.75),
                        height: 1.45,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// The mockup's top bar: the dismissal plaque at the left, in
  /// the place its back plaque stands, and the morning's box at
  /// the right, carrying the date and the opening of the market.
  Widget _buildTopBar(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        DeskPlaque(
          key: const ValueKey<String>('paper-dismiss'),
          label: dismissalLabel,
          semanticsLabel: '$dismissalLabel — dismiss the morning paper',
          onPressed: () {
            Navigator.of(context).pop();
          },
        ),
        const Expanded(child: SizedBox()),
        Flexible(
          child: Container(
            decoration: BoxDecoration(
              border: Border.all(color: kBrassGold, width: 1.5),
              borderRadius: BorderRadius.circular(4),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: <Widget>[
                Text(
                  formatPaperDate(date),
                  textAlign: TextAlign.right,
                  style: brandSerif(
                    fontSize: 15.5,
                    color: kInkBrown,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Market Open',
                  textAlign: TextAlign.right,
                  style: brandSerif(
                    fontSize: 13,
                    color: kInkBrown.withValues(alpha: 0.8),
                    letterSpacing: 2,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  /// The masthead: the paper's name standing large in the brand
  /// serif, an ornamental brass rule beneath it, and the
  /// dateline in letterspaced capitals — the mockup's arrangement,
  /// in the app's own materials.
  Widget _buildMasthead() {
    return Column(
      children: <Widget>[
        Semantics(
          header: true,
          child: Text(
            kPaperName,
            textAlign: TextAlign.center,
            style: brandSerif(
              fontSize: 42,
              color: kInkBrown,
              fontWeight: FontWeight.w700,
              height: 1.1,
            ),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: <Widget>[
            Expanded(child: Container(height: 2, color: kInkBrown)),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text(
                '❦',
                style: brandSerif(fontSize: 16, color: kBrassGold),
              ),
            ),
            Expanded(child: Container(height: 2, color: kInkBrown)),
          ],
        ),
        const SizedBox(height: 10),
        Text(
          formatPaperDate(date).toUpperCase(),
          textAlign: TextAlign.center,
          style: brandSerif(
            fontSize: 14,
            color: kInkBrown,
            fontWeight: FontWeight.w600,
            letterSpacing: 3,
          ),
        ),
      ],
    );
  }

  /// The lead item: the morning's first story, standing large at
  /// the head of the paper as the mockup's lead stands.
  Widget _buildLead(BuildContext context, NewsItem item) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        _kindLine(item),
        const SizedBox(height: 8),
        Semantics(
          header: true,
          child: Text(
            item.headline,
            textAlign: TextAlign.center,
            style: brandSerif(
              fontSize: 32,
              color: kInkBrown,
              fontWeight: FontWeight.w700,
              height: 1.2,
            ),
          ),
        ),
        const SizedBox(height: 12),
        _bodyText(item),
        if (item.companyIDs.isNotEmpty) _companyPlaques(context, item),
        _citations(item),
        _articleRule(),
      ],
    );
  }

  /// One following item, as a dated article in the mockup's card
  /// manner: its date standing on a small tab, its headline, its
  /// text, its companies where it touches any, and its citations
  /// at its foot.
  Widget _buildArticle(BuildContext context, NewsItem item) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Wrap(
          spacing: 12,
          runSpacing: 6,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: <Widget>[
            Container(
              decoration: BoxDecoration(
                border: Border.all(color: kBrassGold, width: 1.25),
                borderRadius: BorderRadius.circular(3),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              child: Text(
                '${kMonthNames[item.date.month - 1]} ${item.date.day}, '
                '${item.date.year}',
                style: brandSerif(
                  fontSize: 12.5,
                  color: kInkBrown,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1.5,
                ),
              ),
            ),
            _kindLine(item),
          ],
        ),
        const SizedBox(height: 8),
        Semantics(
          header: true,
          child: Text(
            item.headline,
            style: brandSerif(
              fontSize: 23,
              color: kInkBrown,
              fontWeight: FontWeight.w700,
              height: 1.25,
            ),
          ),
        ),
        const SizedBox(height: 8),
        _bodyText(item),
        if (item.companyIDs.isNotEmpty) _companyPlaques(context, item),
        _citations(item),
        _articleRule(),
      ],
    );
  }

  /// The item's section, in small letterspaced capitals.
  Widget _kindLine(NewsItem item) {
    return Text(
      item.kindLabel.toUpperCase(),
      style: brandSerif(
        fontSize: 12.5,
        color: kInkBrown.withValues(alpha: 0.75),
        fontWeight: FontWeight.w600,
        letterSpacing: 2.5,
      ),
    );
  }

  Widget _bodyText(NewsItem item) {
    return Text(
      item.body,
      style: brandSerif(fontSize: 16.5, color: kInkBrown, height: 1.55),
    );
  }

  /// The companies an item touches, named on plaque lines in the
  /// mockup's manner — the names the pack itself carries. Each
  /// plaque is a live door to the company's own page (Decision
  /// 33, by way of lib/company.dart): the newspaper build's
  /// stated placeholder, discharged by the company detail build.
  /// The detail page stacks over the paper, and its back route
  /// returns to the paper standing as it stood.
  Widget _companyPlaques(BuildContext context, NewsItem item) {
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Wrap(
        spacing: 10,
        runSpacing: 8,
        children: <Widget>[
          for (final String companyID in item.companyIDs)
            Semantics(
              button: true,
              label: '${_companyName(companyID)} — open the company page',
              onTap: () {
                _openCompanyDetail(context, companyID);
              },
              child: ExcludeSemantics(
                child: ElevatedButton(
                  onPressed: () {
                    _openCompanyDetail(context, companyID);
                  },
                  style: housePlaqueStyle(
                    backgroundColor: const Color(0xFFFBF5E3),
                    foregroundColor: kInkBrown,
                    restingSide: const BorderSide(
                      color: kBrassGold,
                      width: 1.5,
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    textStyle: brandSerif(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  child: Text(_companyName(companyID)),
                ),
              ),
            ),
        ],
      ),
    );
  }

  /// Opens the Company Detail page for one of the paper's
  /// companies, on the firm's own session.
  void _openCompanyDetail(BuildContext context, String companyID) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (BuildContext pageContext) {
          return CompanyDetailPage(session: session, companyID: companyID);
        },
      ),
    );
  }

  /// The item's citations, at its foot, in the standard format
  /// the deck carries them in (Decision 63) — each citation the
  /// standing CitationLink of lib/links.dart, as the company
  /// page, the Credits, the Encyclopedia, and the Venture Desk
  /// carry them: a citation with a destination stands as a
  /// link, and one without stands as plain text inside the
  /// link widget itself (Bug Sweep M-2, Dec 19, 2026).
  Widget _citations(NewsItem item) {
    if (item.citations.isEmpty) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        children: <Widget>[
          for (int i = 0; i < item.citations.length; i++) ...<Widget>[
            if (i > 0)
              Text(
                ' · ',
                style: brandSerif(
                  fontSize: 13,
                  color: kInkBrown.withValues(alpha: 0.7),
                  height: 1.4,
                ),
              ),
            CitationLink(citation: item.citations[i], fontSize: 13),
          ],
        ],
      ),
    );
  }

  /// The ornamental rule between articles: a hairline with the
  /// brass fleuron at its center, the masthead's own device.
  Widget _articleRule() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 20),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Container(height: 1, color: kBrassGold.withValues(alpha: 0.7)),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Text(
              '❦',
              style: brandSerif(fontSize: 13, color: kBrassGold),
            ),
          ),
          Expanded(
            child: Container(height: 1, color: kBrassGold.withValues(alpha: 0.7)),
          ),
        ],
      ),
    );
  }
}
