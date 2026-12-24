// The Game Encyclopedia of Decisions 64 to 69, and the dotted
// links that open it. The 0.16.x line (Decisions 241 to 252)
// completes the machinery the founding decisions ruled:
//
// Decision 242: the entries live in a content pack of their
// own — assets/encyclopedia/encyclopedia-book.json, loaded
// through the data package's PackLoader like the rest of the
// game's content, one book for both data sets. The seed
// constants that stood here retired into that pack; this file
// carries the standing book the pack loads into, and a market
// pack's own entries (the record kind rides the pack format)
// stand over the book's by term when a founding pack carries
// any. Decision 243: every entry stands as Full Article or
// Summary Complete, and the entry-in-preparation state is
// abolished as a player-facing state entire. Decision 244:
// after the in-game date passes 2001 the book stands in the
// GameWiki form, with the wiki's own furniture — contents,
// search, cross-links, and a history face — an homage in look
// and feel carrying the game's own name and branding, and no
// other house's name or mark. Decision 245, as amended: the
// contents surface stands as a way in beside the links, with
// search on it in every era. Decision 246: the links stand at
// Decision 64(b)'s widest, on every screen whose labels carry
// covered concepts. Decision 247: no knowledge in the book is
// gated by era; the one exception, advantage-bearing content,
// rides the player's Settings standing — Timed, or All at
// Once. Decision 249: entries grow with the century, dated
// sections appearing as their dates pass, in both forms.
// Decision 250: every entry carries its source list, or the
// standing-empty marker the pack data carries — a list is
// never invented to fill the field.
//
// Decision 64: the encyclopedia begins as an era reference book
// and becomes the GameWiki after 2001; reading never costs game
// time. Decision 65: linking is selective — only stock-market
// and finance concepts a young reader may genuinely not know.
// Decision 66: the link test is "something worth teaching" —
// meaning OR value. A concept the reader may not know links,
// and a known term whose investor value deserves explanation
// links (Employees is the standing example); a plain fact with
// no real investor significance takes no link (Headquarters is
// the standing example). Decision 69: Industry and Founded link
// under the value branch.
//
// Decision 67: encyclopedia links carry a DOTTED underline,
// distinct from the solid underline of a citation link. Hover
// shows a summary card; on touch, the first touch or a press
// and hold shows it; the same summary is reachable by keyboard
// focus and is announced to VoiceOver as part of the link label.
// Decision 68: the card stands close to the link, anchored at
// that word; its body is the entry summary in plain text; the
// way onward is its own final line — "Read the Full Article" —
// a link in smaller text, never folded into the summary.
//
// The book's back matter stands in the article page's
// footer: the Credits page (lib/credits.dart), ruled by
// Gregory on Dec 11, 2026 and approved with Mockup 22, where
// every citation and source behind the entries, the company
// profiles, the news, and the stock prices is listed and
// linked — generated from the carriers themselves, never
// hand-listed.

import 'dart:async';

import 'package:flutter/services.dart' show PlatformAssetBundle;
import 'package:material_ui/material_ui.dart';
import 'package:stocks_dynasty_data/stocks_dynasty_data.dart';
import 'package:stocks_dynasty_engine/stocks_dynasty_engine.dart';

import 'advance.dart';
import 'brand.dart';
import 'credits.dart';
import 'founding.dart';
import 'links.dart';
import 'saves.dart';

/// One run of an article paragraph: plain text, or the name of
/// an encyclopedia term the run links to.
class EncyclopediaSpan {
  const EncyclopediaSpan.text(this.text) : term = null;

  const EncyclopediaSpan.link(this.term) : text = null;

  final String? text;
  final String? term;

  factory EncyclopediaSpan.fromRecord(EncyclopediaTextSpan span) {
    if (span.term != null) {
      return EncyclopediaSpan.link(span.term!);
    }
    return EncyclopediaSpan.text(span.text ?? '');
  }
}

/// The inset illustration of the Mockup 19 article form: a
/// heading and a short scene that teaches by example, carrying
/// no invented figures.
class EncyclopediaIllustration {
  const EncyclopediaIllustration({required this.heading, required this.spans});

  final String heading;
  final List<EncyclopediaSpan> spans;

  factory EncyclopediaIllustration.fromRecord(
    EncyclopediaIllustrationData data,
  ) {
    return EncyclopediaIllustration(
      heading: data.heading,
      spans: <EncyclopediaSpan>[
        for (final EncyclopediaTextSpan span in data.spans)
          EncyclopediaSpan.fromRecord(span),
      ],
    );
  }
}

/// One dated growth section of an entry, in the app's form
/// (Decision 249).
class EncyclopediaGrowth {
  const EncyclopediaGrowth({
    required this.date,
    required this.heading,
    required this.paragraphs,
    this.advantageBearing = false,
  });

  final GameDate date;
  final String heading;
  final List<List<EncyclopediaSpan>> paragraphs;
  final bool advantageBearing;

  factory EncyclopediaGrowth.fromRecord(EncyclopediaGrowthSection section) {
    return EncyclopediaGrowth(
      date: section.date,
      heading: section.heading,
      paragraphs: <List<EncyclopediaSpan>>[
        for (final List<EncyclopediaTextSpan> paragraph in section.paragraphs)
          <EncyclopediaSpan>[
            for (final EncyclopediaTextSpan span in paragraph)
              EncyclopediaSpan.fromRecord(span),
          ],
      ],
      advantageBearing: section.advantageBearing,
    );
  }
}

/// One encyclopedia entry, in the app's form. [summary] always
/// stands — it is the text of the hover card, and the whole of
/// the entry where the standing is summary-complete.
/// [articleParagraphs] stands only where the standing is a
/// full article (Decision 243).
class EncyclopediaEntry {
  const EncyclopediaEntry({
    required this.term,
    required this.summary,
    required this.standing,
    this.articleParagraphs,
    this.illustration,
    this.seeAlso = const <String>[],
    this.sources = const <String>[],
    this.sourcesStandingEmpty = false,
    this.era = 1,
    this.subject = '',
    this.advantageBearing = false,
    this.growthSections = const <EncyclopediaGrowth>[],
  });

  final String term;
  final String summary;
  final EncyclopediaStanding standing;
  final List<List<EncyclopediaSpan>>? articleParagraphs;
  final EncyclopediaIllustration? illustration;
  final List<String> seeAlso;
  final List<String> sources;

  /// Whether the entry's source list stands empty in the
  /// record (Decision 250's standard, carried as data): the
  /// page states the standing plainly, and no list is invented.
  final bool sourcesStandingEmpty;

  /// The era the entry's population was settled in: the
  /// browse-by-era key, and the morning an advantage-bearing
  /// entry appears under the Timed standing.
  final int era;

  /// The subject the entry stands under on the contents
  /// surface: the browse-by-subject key.
  final String subject;

  /// Whether the entry is advantage-bearing (Decision 247).
  final bool advantageBearing;

  /// The entry's dated growth sections (Decision 249).
  final List<EncyclopediaGrowth> growthSections;

  bool get hasFullArticle => standing == EncyclopediaStanding.fullArticle;

  factory EncyclopediaEntry.fromRecord(EncyclopediaEntryRecord record) {
    return EncyclopediaEntry(
      term: record.term,
      summary: record.summary,
      standing: record.standing,
      articleParagraphs: record.articleParagraphs == null
          ? null
          : <List<EncyclopediaSpan>>[
              for (final List<EncyclopediaTextSpan> paragraph
                  in record.articleParagraphs!)
                <EncyclopediaSpan>[
                  for (final EncyclopediaTextSpan span in paragraph)
                    EncyclopediaSpan.fromRecord(span),
                ],
            ],
      illustration: record.illustration == null
          ? null
          : EncyclopediaIllustration.fromRecord(record.illustration!),
      seeAlso: record.seeAlso,
      sources: record.sources,
      sourcesStandingEmpty: record.sourcesStandingEmpty,
      era: record.era,
      subject: record.subject,
      advantageBearing: record.advantageBearing,
      growthSections: <EncyclopediaGrowth>[
        for (final EncyclopediaGrowthSection section in record.growthSections)
          EncyclopediaGrowth.fromRecord(section),
      ],
    );
  }
}

/// The asset the book's own content pack stands under
/// (Decision 242).
const String kEncyclopediaBookAsset =
    'assets/encyclopedia/encyclopedia-book.json';

/// The standing book: the entries the loaded content pack
/// carries, keyed by term, in the pack's own order. Empty
/// until the pack loads; a term with no entry takes no link
/// (Decision 66), and the word stands as plain text, exactly
/// as an unlinked term stood before the pack existed.
Map<String, EncyclopediaEntry> _standingBook = <String, EncyclopediaEntry>{};
List<EncyclopediaEntry> _standingBookOrder = <EncyclopediaEntry>[];

/// The records of the book's own content pack, as the book
/// load last read them: the base every founding stands its
/// pack's entries over. The standing is per game — the pack
/// the firm plays carries its entries with its data — so a
/// founding replaces the book from this base and its own
/// pack's entries alone, and no earlier game's pack text
/// stands in a later game's book (Bug Sweep M-2, Dec 23,
/// 2026).
List<EncyclopediaEntryRecord> _bookPackRecords =
    <EncyclopediaEntryRecord>[];
Future<void>? _bookLoad;

/// The entries of the standing book, in the book's own order.
List<EncyclopediaEntry> standingEncyclopediaEntries() {
  return List<EncyclopediaEntry>.unmodifiable(_standingBookOrder);
}

/// Stands a book from loaded records: the content pack's
/// entries first, in their order, with any further records —
/// a market pack's own entries — standing over the book's by
/// term and joining its order at the end. Called by the book
/// load and by the founding pack load, and by tests standing
/// fixture books.
void standEncyclopediaBook(
  List<EncyclopediaEntryRecord> records, {
  List<EncyclopediaEntryRecord> standingOver = const <EncyclopediaEntryRecord>[],
}) {
  final Map<String, EncyclopediaEntry> byTerm = <String, EncyclopediaEntry>{};
  final List<EncyclopediaEntry> order = <EncyclopediaEntry>[];
  void place(EncyclopediaEntryRecord record) {
    final EncyclopediaEntry entry = EncyclopediaEntry.fromRecord(record);
    if (byTerm.containsKey(entry.term)) {
      final int at = order.indexWhere(
        (EncyclopediaEntry standing) => standing.term == entry.term,
      );
      order[at] = entry;
    } else {
      order.add(entry);
    }
    byTerm[entry.term] = entry;
  }

  for (final EncyclopediaEntryRecord record in records) {
    place(record);
  }
  for (final EncyclopediaEntryRecord record in standingOver) {
    place(record);
  }
  _standingBook = byTerm;
  _standingBookOrder = order;
}

/// Stands a market pack's own entries over the book (Decision
/// 242): the founding calls this with its pack's entries, so
/// an era pack's entries join the one book, the pack's word
/// standing over the book's by term. The standing replaces,
/// never accumulates: the book is stood again from the book
/// pack's own records and this pack's entries alone, so a
/// firm founded on one data set and a firm founded after it
/// on the other (Decisions 136 and 137) each read their own
/// game's book (Bug Sweep M-2, Dec 23, 2026).
void applyPackEntriesToStandingBook(List<EncyclopediaEntryRecord> records) {
  standEncyclopediaBook(_bookPackRecords, standingOver: records);
}

/// The entry for [term], or null where the term takes no link.
EncyclopediaEntry? encyclopediaEntryFor(String term) {
  return _standingBook[term];
}

/// Whether the book's last load failed: the standing the
/// contents surface states in place of its standing line
/// when the book could not be read, so an empty book never
/// stands under words that claim it holds nothing back
/// (Bug Sweep N-3, Dec 23, 2026). Read false again the
/// moment a load stands the book.
bool _bookLoadFailed = false;

/// Whether the book's last load failed (Bug Sweep N-3,
/// Dec 23, 2026): see [_bookLoadFailed].
bool encyclopediaBookLoadFailed() {
  return _bookLoadFailed;
}

/// Loads the book's content pack, once, and stands it. A pack
/// that cannot be read leaves the book empty — never invented
/// entries in its place — and the load is offered again by the
/// next founding, as the game's other loads are. The read goes
/// through a fresh platform bundle rather than the framework's
/// caching bundle: the book is read once at the founding, and
/// a fresh read can never be stranded behind a cached one.
Future<void> ensureEncyclopediaBookLoaded() {
  return _bookLoad ??= PlatformAssetBundle()
      .loadString(kEncyclopediaBookAsset)
      .then((String text) {
        final EncyclopediaBookPack pack =
            const PackLoader().loadEncyclopediaBookFromJsonString(text);
        _bookPackRecords = pack.entries;
        _bookLoadFailed = false;
        standEncyclopediaBook(pack.entries);
      })
      .catchError((Object _) {
        _bookLoad = null;
        _bookLoadFailed = true;
      });
}

/// Reloads the book's content pack and stands it again,
/// setting aside any book stood since: the seam the tests use
/// to return to the bundled book after standing a fixture one.
@visibleForTesting
Future<void> reloadStandingEncyclopediaBook() {
  _bookLoad = null;
  return ensureEncyclopediaBookLoaded();
}

/// The player's encyclopedia standing (Decision 247), as the
/// Settings page records it in the preferences: Timed until
/// the player chooses All at Once. The standing var stands
/// here so every encyclopedia surface reads the one choice;
/// the Settings page and the startup load write it.
EncyclopediaForesightMode standingEncyclopediaForesightMode =
    EncyclopediaForesightMode.timed;

/// Loads the player's standing from the preferences, at the
/// startup and at a founding, so the book reads the choice the
/// player actually made.
Future<void> loadStandingEncyclopediaForesightMode() async {
  try {
    standingEncyclopediaForesightMode =
        await resolveSaveServices().preferences.encyclopediaForesightMode();
  } catch (_) {
    // The choice stands at its shipped standard, Timed.
  }
}

/// The first morning of each era, by era number: the morning
/// an advantage-bearing entry of that era appears under the
/// Timed standing, and the browse key's own dates.
const Map<int, GameDate> kEncyclopediaEraOpenings = <int, GameDate>{
  1: GameDate(year: 1926, month: 1, day: 1),
  2: GameDate(year: 1937, month: 1, day: 1),
  3: GameDate(year: 1950, month: 1, day: 1),
  4: GameDate(year: 1963, month: 1, day: 1),
  5: GameDate(year: 1975, month: 1, day: 1),
  6: GameDate(year: 1988, month: 1, day: 1),
  7: GameDate(year: 2000, month: 1, day: 1),
  8: GameDate(year: 2009, month: 1, day: 1),
  9: GameDate(year: 2020, month: 1, day: 1),
};

/// The era's span, as the contents surface states it.
const Map<int, String> kEncyclopediaEraSpans = <int, String>{
  1: '1926 to 1936',
  2: '1937 to 1949',
  3: '1950 to 1962',
  4: '1963 to 1974',
  5: '1975 to 1987',
  6: '1988 to 1999',
  7: '2000 to 2008',
  8: '2009 to 2019',
  9: '2020 to 2026',
};

/// "October 12, 2005" for an engine date: the full date the
/// wiki masthead and the history face carry, in the form the
/// rest of the game states a full date.
String _formatFullDate(GameDate date) {
  return '${kMonthNames[date.month - 1]} ${date.day}, ${date.year}';
}

/// Whether [entry] stands open on [date] (Decision 247): no
/// knowledge in the book is gated by era, and the one
/// exception — an advantage-bearing entry — stands under the
/// player's own standing: open from the start under All at
/// Once, appearing at its era under Timed.
bool encyclopediaEntryStandsOpen(EncyclopediaEntry entry, GameDate date) {
  if (!entry.advantageBearing) {
    return true;
  }
  if (standingEncyclopediaForesightMode ==
      EncyclopediaForesightMode.allAtOnce) {
    return true;
  }
  final GameDate opening =
      kEncyclopediaEraOpenings[entry.era] ?? kEncyclopediaEraOpenings[1]!;
  return date >= opening;
}

/// The growth sections of [entry] standing on [date]
/// (Decisions 247 and 249): a section appears as its date
/// passes, in both forms; a section flagged advantage-bearing
/// stands open from the start under All at Once, as an
/// advantage-bearing entry does.
List<EncyclopediaGrowth> visibleGrowthSections(
  EncyclopediaEntry entry,
  GameDate date,
) {
  return <EncyclopediaGrowth>[
    for (final EncyclopediaGrowth section in entry.growthSections)
      if (date >= section.date ||
          (section.advantageBearing &&
              standingEncyclopediaForesightMode ==
                  EncyclopediaForesightMode.allAtOnce))
        section,
  ];
}

/// The form the encyclopedia takes on [date], under Decisions
/// 64 and 244: the era reference book through 2001, the
/// GameWiki after — the form turns on the in-game date, mid-era
/// as it falls. This chooser is the one place the choice is
/// made.
enum EncyclopediaForm { book, wiki }

EncyclopediaForm encyclopediaFormForDate(GameDate date) {
  if (date >= const GameDate(year: 2002, month: 1, day: 1)) {
    return EncyclopediaForm.wiki;
  }
  return EncyclopediaForm.book;
}

/// A dotted-underline encyclopedia link (Decisions 67 and 68).
///
/// The link is a real button, so the keyboard reaches it and
/// the screen reader finds it; its semantics label carries the
/// term and the entry summary together, so VoiceOver announces
/// the summary on focus. Hover, keyboard focus, a first touch,
/// or activation raises the summary card, anchored at the word
/// through a layer link; the card body is the summary in plain
/// text, and its own final line — "Read the Full Article" in
/// smaller text — opens the article page. The card steps aside
/// when the pointer leaves, when focus moves on, or when the
/// player taps elsewhere. In the GameWiki form the link stands
/// in the wiki's link dress — the navy's own color, underlined
/// — as Mockup 52 draws it. A term whose entry does not stand
/// open on the morning (an advantage-bearing entry under the
/// Timed standing, Decision 247) takes no link, as a term with
/// no entry takes none.
class EncyclopediaLink extends StatefulWidget {
  const EncyclopediaLink({
    super.key,
    required this.term,
    required this.date,
    this.fontSize = 15.5,
    this.label,
  });

  /// The encyclopedia term the link names; the visible text is
  /// the term itself, unless [label] stands.
  final String term;

  /// The visible text where it differs from the term — the
  /// role gloss on the Venture Desk links the word syndicate
  /// in its small form, mid-sentence, to the Syndicate entry.
  final String? label;

  /// The in-game date, carried to the article page so its
  /// dateline and form follow the era the player stands in.
  final GameDate date;

  final double fontSize;

  @override
  State<EncyclopediaLink> createState() => _EncyclopediaLinkState();
}

class _EncyclopediaLinkState extends State<EncyclopediaLink> {
  final LayerLink _layerLink = LayerLink();
  final GlobalKey _targetKey = GlobalKey();
  final GlobalKey _cardKey = GlobalKey();
  OverlayEntry? _cardEntry;
  bool _hoverLink = false;
  bool _hoverCard = false;
  bool _focusLink = false;
  bool _focusCard = false;
  bool _pinned = false;

  /// The card's placement, settled by the fit check after its
  /// first layout: below its word by default, above the word
  /// where the foot of the screen has no room for it, and
  /// shifted left where the right edge has none.
  bool _flip = false;
  double _cardDx = 0;

  EncyclopediaEntry? get _entry {
    final EncyclopediaEntry? entry = encyclopediaEntryFor(widget.term);
    if (entry == null ||
        !encyclopediaEntryStandsOpen(entry, widget.date)) {
      return null;
    }
    return entry;
  }

  bool get _cardWanted {
    return _hoverLink || _hoverCard || _focusLink || _focusCard || _pinned;
  }

  void _syncCard() {
    if (_entry == null) {
      return;
    }
    if (_cardWanted && _cardEntry == null) {
      final OverlayEntry entry = OverlayEntry(builder: _buildCard);
      _cardEntry = entry;
      Overlay.of(context).insert(entry);
      _scheduleCardFitCheck();
    } else if (!_cardWanted && _cardEntry != null) {
      _cardEntry!.remove();
      _cardEntry = null;
      _flip = false;
      _cardDx = 0;
    }
  }

  /// Measures the standing card against the screen once it has
  /// laid out, and re-places it where it would run off an edge:
  /// the card stands close to its word (Decision 68), and
  /// closeness never costs the player the foot of the card.
  void _scheduleCardFitCheck() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_cardEntry == null || !mounted) {
        return;
      }
      final RenderBox? card =
          _cardKey.currentContext?.findRenderObject() as RenderBox?;
      final RenderBox? target =
          _targetKey.currentContext?.findRenderObject() as RenderBox?;
      if (card == null || target == null) {
        return;
      }
      final Size screen = MediaQuery.of(context).size;
      final Offset targetOrigin = target.localToGlobal(Offset.zero);
      final double targetBottom = targetOrigin.dy + target.size.height;
      bool changed = false;
      if (!_flip && targetBottom + 6 + card.size.height > screen.height) {
        _flip = true;
        changed = true;
      }
      final double overflowRight =
          targetOrigin.dx + _cardDx + card.size.width - (screen.width - 8);
      if (overflowRight > 0) {
        _cardDx -= overflowRight;
        changed = true;
      }
      if (changed) {
        _cardEntry?.markNeedsBuild();
      }
    });
  }

  void _dropCard() {
    _cardEntry?.remove();
    _cardEntry = null;
    _pinned = false;
    _hoverCard = false;
    _focusCard = false;
    _flip = false;
    _cardDx = 0;
  }

  @override
  void dispose() {
    _cardEntry?.remove();
    _cardEntry = null;
    super.dispose();
  }

  void _togglePinned() {
    _pinned = !_pinned;
    if (!_pinned) {
      _hoverLink = false;
    }
    _syncCard();
  }

  void _openArticle() {
    final EncyclopediaEntry? entry = _entry;
    if (entry == null) {
      return;
    }
    _dropCard();
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (BuildContext pageContext) {
          return EncyclopediaArticlePage(entry: entry, date: widget.date);
        },
      ),
    );
  }

  Widget _buildCard(BuildContext cardContext) {
    final EncyclopediaEntry entry = _entry!;
    return Stack(
      children: <Widget>[
        if (_pinned)
          Positioned.fill(
            child: GestureDetector(
              behavior: HitTestBehavior.translucent,
              onTap: () {
                _pinned = false;
                _syncCard();
              },
            ),
          ),
        CompositedTransformFollower(
          link: _layerLink,
          showWhenUnlinked: false,
          targetAnchor: _flip ? Alignment.topLeft : Alignment.bottomLeft,
          followerAnchor: _flip ? Alignment.bottomLeft : Alignment.topLeft,
          offset: Offset(_cardDx, _flip ? -6 : 6),
          child: Material(
              type: MaterialType.transparency,
              child: MouseRegion(
                key: _cardKey,
                onEnter: (_) {
                  _hoverCard = true;
                  _syncCard();
                },
                onExit: (_) {
                  _hoverCard = false;
                  _syncCard();
                },
                child: Container(
                  key: const ValueKey<String>('encyclopedia-summary-card'),
                  width: 320,
                  padding: const EdgeInsets.fromLTRB(16, 13, 16, 11),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFBF5E3),
                    border: Border.all(
                      color: const Color(0xFFD2A636),
                      width: 1.5,
                    ),
                    borderRadius: BorderRadius.circular(6),
                    boxShadow: const <BoxShadow>[
                      BoxShadow(
                        color: Color(0x33000000),
                        blurRadius: 10,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        entry.summary,
                        style: TextStyle(
                          fontSize: 14.5,
                          color: kInkBrown,
                          height: 1.45,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Align(
                        alignment: Alignment.centerRight,
                        child: Semantics(
                          button: true,
                          label: 'Read the Full Article — ${entry.term}',
                          onTap: _openArticle,
                          child: ExcludeSemantics(
                            child: TextButton(
                              onPressed: _openArticle,
                              onFocusChange: (bool focused) {
                                _focusCard = focused;
                                _syncCard();
                              },
                              style: TextButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 4,
                                  vertical: 2,
                                ),
                                minimumSize: Size.zero,
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                foregroundColor: kBrandNavy,
                                textStyle: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              child: const Text(
                                'Read the Full Article',
                                style: TextStyle(
                                  decoration: TextDecoration.underline,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final EncyclopediaEntry? entry = _entry;
    if (entry == null) {
      // A term with no entry — or an entry that does not stand
      // open this morning — takes no link (Decisions 66 and
      // 247); the word stands as plain text.
      return Text(widget.label ?? widget.term);
    }
    final bool wiki =
        encyclopediaFormForDate(widget.date) == EncyclopediaForm.wiki;
    return CompositedTransformTarget(
      link: _layerLink,
      child: MouseRegion(
        key: _targetKey,
        onEnter: (_) {
          _hoverLink = true;
          _syncCard();
        },
        onExit: (_) {
          _hoverLink = false;
          _syncCard();
        },
        child: Semantics(
          button: true,
          label: '${entry.term}. ${entry.summary}',
          onTap: _togglePinned,
          child: ExcludeSemantics(
            child: TextButton(
              onPressed: _togglePinned,
              onFocusChange: (bool focused) {
                _focusLink = focused;
                _syncCard();
              },
              style: TextButton.styleFrom(
                padding: EdgeInsets.zero,
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                foregroundColor: wiki ? kBrandNavy : kInkBrown,
                textStyle: TextStyle(
                  fontSize: widget.fontSize,
                  fontWeight: FontWeight.w600,
                ),
              ),
              child: Text(
                widget.label ?? entry.term,
                style: TextStyle(
                  decoration: TextDecoration.underline,
                  decorationStyle:
                      wiki ? TextDecorationStyle.solid : TextDecorationStyle.dotted,
                  decorationColor: wiki ? kBrandNavy : kInkBrown,
                  decorationThickness: 1.6,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The spans of one paragraph as inline spans, the linked runs
/// standing as dotted links (or, after the wiki turn, in the
/// wiki's link dress) inside the prose.
List<InlineSpan> _encyclopediaSpansFor(
  List<EncyclopediaSpan> spans,
  double fontSize,
  GameDate date,
) {
  return <InlineSpan>[
    for (final EncyclopediaSpan span in spans)
      if (span.term != null)
        WidgetSpan(
          alignment: PlaceholderAlignment.baseline,
          baseline: TextBaseline.alphabetic,
          child: EncyclopediaLink(
            term: span.term!,
            date: date,
            fontSize: fontSize,
          ),
        )
      else
        TextSpan(text: span.text ?? ''),
  ];
}

Widget _encyclopediaParagraph(
  List<EncyclopediaSpan> spans,
  GameDate date, {
  double fontSize = 16.5,
}) {
  return Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: Text.rich(
      TextSpan(children: _encyclopediaSpansFor(spans, fontSize, date)),
      style: TextStyle(fontSize: fontSize, color: kInkBrown, height: 1.6),
    ),
  );
}

/// The growth sections standing on [date], in the article's
/// dress: each headed with its heading and the year it came,
/// as Mockup 52 draws them — "(Added 1987)" — the growth of
/// Decision 249 visible on the article's own face.
List<Widget> _growthSectionWidgets(EncyclopediaEntry entry, GameDate date) {
  final List<EncyclopediaGrowth> visible = visibleGrowthSections(entry, date);
  if (visible.isEmpty) {
    return const <Widget>[];
  }
  return <Widget>[
    for (final EncyclopediaGrowth section in visible) ...<Widget>[
      const SizedBox(height: 6),
      Semantics(
        header: true,
        child: Text(
          '${section.heading} (Added ${section.date.year})',
          style: brandSerif(
            fontSize: 19,
            color: kBrandNavy,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      const SizedBox(height: 4),
      Container(height: 1.5, color: const Color(0xFFD8CBA6)),
      const SizedBox(height: 12),
      for (final List<EncyclopediaSpan> paragraph in section.paragraphs)
        _encyclopediaParagraph(paragraph, date),
    ],
  ];
}

/// The See Also line of an article, in the dotted treatment.
Widget _seeAlsoBlock(EncyclopediaEntry entry, GameDate date) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: <Widget>[
      Text(
        'See Also',
        style: brandSerif(
          fontSize: 17,
          color: kBrandNavy,
          fontWeight: FontWeight.w700,
        ),
      ),
      const SizedBox(height: 6),
      Wrap(
        spacing: 18,
        runSpacing: 6,
        children: <Widget>[
          for (final String term in entry.seeAlso)
            EncyclopediaLink(term: term, date: date),
        ],
      ),
      const SizedBox(height: 16),
    ],
  );
}

/// The Sources block of an article (Decision 250): the list in
/// the solid citation treatment, or — where the record carries
/// the standing-empty marker — the standing stated plainly. No
/// list is ever invented to fill the block.
Widget _sourcesBlock(EncyclopediaEntry entry) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: <Widget>[
      Text(
        'Sources',
        style: brandSerif(
          fontSize: 17,
          color: kBrandNavy,
          fontWeight: FontWeight.w700,
        ),
      ),
      const SizedBox(height: 6),
      if (entry.sources.isNotEmpty)
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          children: <Widget>[
            for (int i = 0; i < entry.sources.length; i++) ...<Widget>[
              if (i > 0)
                Text(
                  ' · ',
                  style: TextStyle(
                    fontSize: 13.5,
                    color: const Color(0xFF5A5344),
                  ),
                ),
              CitationLink(citation: entry.sources[i]),
            ],
          ],
        )
      else
        Text(
          'The source list for this entry stands empty in the '
          'book\u2019s record. It is stated as it stands, and no '
          'source is named that the record does not carry.',
          style: TextStyle(
            fontSize: 14.5,
            color: const Color(0xFF5A5344),
            fontStyle: FontStyle.italic,
            height: 1.5,
          ),
        ),
    ],
  );
}

/// The encyclopedia article page. In the book years it stands
/// in the book form approved with Mockup 19; after the turn of
/// Decision 244 it stands in the GameWiki form of Mockup 52.
/// The chooser of Decision 244 is the one place the form is
/// decided; this page reads it and stands in the form it names.
class EncyclopediaArticlePage extends StatelessWidget {
  const EncyclopediaArticlePage({
    super.key,
    required this.entry,
    required this.date,
  });

  final EncyclopediaEntry entry;
  final GameDate date;

  @override
  Widget build(BuildContext context) {
    if (encyclopediaFormForDate(date) == EncyclopediaForm.wiki) {
      return EncyclopediaWikiArticlePage(entry: entry, date: date);
    }
    return _EncyclopediaBookArticlePage(entry: entry, date: date);
  }
}

/// The article page in the book form approved with Mockup 19:
/// a navy header band naming the book and the in-game month, a
/// Volume plaque, the article on a book page, the inset
/// illustration where the article carries one, the growth
/// sections standing on the morning (Decision 249), See Also
/// links in the dotted treatment, sources in the solid citation
/// treatment, and the standing footer line — reading never
/// advances the clock. A summary-complete entry shows its
/// summary as its whole and finished form, and states its
/// standing in words (Decision 243): nothing in the book
/// stands in preparation before the player.
class _EncyclopediaBookArticlePage extends StatelessWidget {
  const _EncyclopediaBookArticlePage({required this.entry, required this.date});

  final EncyclopediaEntry entry;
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
      body: ListView(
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
                  child: Text(
                    entry.term,
                    style: brandSerif(
                      fontSize: 30,
                      color: kBrandNavy,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Container(height: 2, color: const Color(0xFFD2A636)),
                const SizedBox(height: 16),
                if (entry.hasFullArticle)
                  for (final List<EncyclopediaSpan> paragraph
                      in entry.articleParagraphs!)
                    _encyclopediaParagraph(paragraph, date)
                else ...<Widget>[
                  _encyclopediaParagraph(<EncyclopediaSpan>[
                    EncyclopediaSpan.text(entry.summary),
                  ], date),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: Text(
                      'This entry stands complete at summary length. '
                      'The summary above is the whole of the entry, '
                      'and it stands as its finished form.',
                      style: TextStyle(
                        fontSize: 15,
                        color: const Color(0xFF5A5344),
                        fontStyle: FontStyle.italic,
                        height: 1.55,
                      ),
                    ),
                  ),
                ],
                ..._growthSectionWidgets(entry, date),
                if (entry.illustration != null) ...<Widget>[
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.fromLTRB(18, 13, 18, 13),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF6EDCB),
                      border: Border.all(color: const Color(0xFFD8CBA6)),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          entry.illustration!.heading,
                          style: brandSerif(
                            fontSize: 16.5,
                            color: kBrandNavy,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text.rich(
                          TextSpan(
                            children: _encyclopediaSpansFor(
                              entry.illustration!.spans,
                              15.5,
                              date,
                            ),
                          ),
                          style: TextStyle(
                            fontSize: 15.5,
                            color: kInkBrown,
                            height: 1.55,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
                if (entry.seeAlso.isNotEmpty) _seeAlsoBlock(entry, date),
                _sourcesBlock(entry),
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
              // The book's own navigation stands in its footer:
              // the Contents surface (Decision 245) and the
              // Credits page, where every citation and source
              // the book rests on is listed and linked
              // (Gregory's ruling, Dec 11, 2026).
              final Widget contents = DeskPlaque(
                label: 'Contents',
                semanticsLabel: 'Contents — the way into the book',
                width: 170,
                height: 44,
                fontSize: 15.5,
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (BuildContext pageContext) {
                        return EncyclopediaContentsPage(date: date);
                      },
                    ),
                  );
                },
              );
              final Widget credits = DeskPlaque(
                label: 'Credits',
                semanticsLabel: 'Credits — the sources of this book',
                width: 170,
                height: 44,
                fontSize: 15.5,
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (BuildContext pageContext) {
                        return EncyclopediaCreditsPage(date: date);
                      },
                    ),
                  );
                },
              );
              if (constraints.maxWidth < 760) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    line,
                    const SizedBox(height: 12),
                    contents,
                    const SizedBox(height: 12),
                    credits,
                    const SizedBox(height: 12),
                    back,
                  ],
                );
              }
              return Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: <Widget>[
                  Expanded(child: line),
                  contents,
                  const SizedBox(width: 12),
                  credits,
                  const SizedBox(width: 12),
                  back,
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

/// The GameWiki sidebar of Mockup 52: the search box at its
/// head, the contents face in two groups — the subjects under
/// "Contents," and the book's own doors under "The Book" —
/// every name standing in the wiki's navy link dress. Shared by
/// the wiki article page and the wiki form of the contents
/// surface, so the furniture stands the same on both.
class _WikiSidebar extends StatefulWidget {
  const _WikiSidebar({required this.date});

  final GameDate date;

  @override
  State<_WikiSidebar> createState() => _WikiSidebarState();
}

class _WikiSidebarState extends State<_WikiSidebar> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openContents({String? subject, String query = ''}) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (BuildContext pageContext) {
          return EncyclopediaContentsPage(
            date: widget.date,
            initialSubject: subject,
            initialQuery: query,
          );
        },
      ),
    );
  }

  Widget _sideLink(String label, VoidCallback onPressed) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Semantics(
        button: true,
        label: label,
        onTap: onPressed,
        child: ExcludeSemantics(
          child: TextButton(
            onPressed: onPressed,
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 3),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              foregroundColor: kBrandNavy,
              textStyle: TextStyle(fontSize: 14.5),
            ),
            child: Text(label),
          ),
        ),
      ),
    );
  }

  Widget _sideHeading(String heading) {
    return Padding(
      padding: const EdgeInsets.only(top: 16, bottom: 6),
      child: Semantics(
        header: true,
        child: Text(
          heading,
          style: brandSerif(
            fontSize: 16,
            color: kBrandNavy,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<String> subjects = <String>[];
    for (final EncyclopediaEntry entry in standingEncyclopediaEntries()) {
      if (entry.subject.isNotEmpty && !subjects.contains(entry.subject)) {
        subjects.add(entry.subject);
      }
    }
    return Container(
      width: 232,
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 18),
      decoration: BoxDecoration(
        color: const Color(0xFFF6EDCB),
        border: Border.all(color: const Color(0xFFD8CBA6)),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          TextField(
            key: const ValueKey<String>('gamewiki-search-field'),
            controller: _searchController,
            decoration: InputDecoration(
              hintText: 'Search the GameWiki',
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(4),
                borderSide: const BorderSide(color: Color(0xFFD2A636)),
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 10,
                vertical: 8,
              ),
            ),
            style: TextStyle(fontSize: 14.5, color: kInkBrown),
            onSubmitted: (String value) {
              _openContents(query: value.trim());
            },
          ),
          const SizedBox(height: 8),
          DeskPlaque(
            label: 'Search',
            semanticsLabel: 'Search the GameWiki',
            width: 120,
            height: 40,
            fontSize: 14.5,
            onPressed: () {
              _openContents(query: _searchController.text.trim());
            },
          ),
          _sideHeading('Contents'),
          for (final String subject in subjects)
            _sideLink(subject, () {
              _openContents(subject: subject);
            }),
          _sideHeading('The Book'),
          _sideLink('Contents A to Z', () {
            _openContents();
          }),
          _sideLink('Credits and Sources', () {
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (BuildContext pageContext) {
                  return EncyclopediaCreditsPage(date: widget.date);
                },
              ),
            );
          }),
          _sideLink('Back', () {
            Navigator.of(context).pop();
          }),
        ],
      ),
    );
  }
}

/// The GameWiki article page (Decision 244, Mockup 52): the
/// masthead in the game's own name and branding, the sidebar
/// with its search and contents face, the Article and History
/// tabs at the head of the article column, the contents box
/// inside the article, the article with its cross-links in the
/// wiki's dress and its grown sections headed with their years,
/// and the See Also and Sources at its foot. The History tab is
/// the history face: the growth of the entry read in full, each
/// section with the date it came and its standing on the
/// morning. No name or mark of any other house stands anywhere
/// on the page.
class EncyclopediaWikiArticlePage extends StatefulWidget {
  const EncyclopediaWikiArticlePage({
    super.key,
    required this.entry,
    required this.date,
  });

  final EncyclopediaEntry entry;
  final GameDate date;

  @override
  State<EncyclopediaWikiArticlePage> createState() =>
      _EncyclopediaWikiArticlePageState();
}

class _EncyclopediaWikiArticlePageState
    extends State<EncyclopediaWikiArticlePage> {
  bool _historyOpen = false;

  Widget _tab(String label, bool open, VoidCallback onPressed) {
    return Semantics(
      button: true,
      selected: open,
      label: label,
      onTap: onPressed,
      child: ExcludeSemantics(
        child: ElevatedButton(
          onPressed: onPressed,
          style: housePlaqueStyle(
            backgroundColor: open ? const Color(0xFFFFFBEE) : kPaperCream,
            foregroundColor: open ? kInkBrown : kBrandNavy,
            restingSide: BorderSide(
              color: kBrassGold,
              width: open ? 2.5 : 1.5,
            ),
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 9),
            textStyle: brandSerif(fontSize: 15.5),
          ),
          child: Text(label),
        ),
      ),
    );
  }

  Widget _contentsBox() {
    final EncyclopediaEntry entry = widget.entry;
    final List<String> lines = <String>[
      entry.hasFullArticle ? 'The Article' : 'The Summary',
      for (final EncyclopediaGrowth section in entry.growthSections)
        '${section.heading} (Added ${section.date.year})',
    ];
    return Container(
      key: const ValueKey<String>('gamewiki-contents-box'),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      decoration: BoxDecoration(
        color: const Color(0xFFF6EDCB),
        border: Border.all(color: const Color(0xFFD8CBA6)),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            'Contents',
            style: brandSerif(
              fontSize: 16,
              color: kBrandNavy,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          for (int i = 0; i < lines.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 3),
              child: Text(
                '${i + 1} ${lines[i]}',
                style: TextStyle(fontSize: 14.5, color: kBrandNavy),
              ),
            ),
        ],
      ),
    );
  }

  Widget _articleFace() {
    final EncyclopediaEntry entry = widget.entry;
    final GameDate date = widget.date;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        _contentsBox(),
        const SizedBox(height: 18),
        if (entry.hasFullArticle)
          for (final List<EncyclopediaSpan> paragraph
              in entry.articleParagraphs!)
            _encyclopediaParagraph(paragraph, date)
        else ...<Widget>[
          _encyclopediaParagraph(<EncyclopediaSpan>[
            EncyclopediaSpan.text(entry.summary),
          ], date),
          Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Text(
              'This entry stands complete at summary length. '
              'The summary above is the whole of the entry, and '
              'it stands as its finished form.',
              style: TextStyle(
                fontSize: 15,
                color: const Color(0xFF5A5344),
                fontStyle: FontStyle.italic,
                height: 1.55,
              ),
            ),
          ),
        ],
        ..._growthSectionWidgets(entry, date),
        if (entry.illustration != null) ...<Widget>[
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(18, 13, 18, 13),
            decoration: BoxDecoration(
              color: const Color(0xFFF6EDCB),
              border: Border.all(color: const Color(0xFFD8CBA6)),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  entry.illustration!.heading,
                  style: brandSerif(
                    fontSize: 16.5,
                    color: kBrandNavy,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Text.rich(
                  TextSpan(
                    children: _encyclopediaSpansFor(
                      entry.illustration!.spans,
                      15.5,
                      date,
                    ),
                  ),
                  style: TextStyle(
                    fontSize: 15.5,
                    color: kInkBrown,
                    height: 1.55,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
        ],
        if (entry.seeAlso.isNotEmpty) _seeAlsoBlock(entry, date),
        _sourcesBlock(entry),
      ],
    );
  }

  Widget _historyFace() {
    final EncyclopediaEntry entry = widget.entry;
    final GameDate date = widget.date;
    final Set<EncyclopediaGrowth> visible =
        visibleGrowthSections(entry, date).toSet();
    return Column(
      key: const ValueKey<String>('gamewiki-history-face'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          'The entry stands in the book from Era ${entry.era}'
          '${entry.subject.isEmpty ? '' : ' — ${entry.subject}'}. '
          'Its standing: ${entry.standing.label}.',
          style: TextStyle(fontSize: 15.5, color: kInkBrown, height: 1.55),
        ),
        const SizedBox(height: 12),
        if (entry.growthSections.isEmpty)
          Text(
            'The entry has not grown. The century has added no '
            'section to it yet.',
            style: TextStyle(
              fontSize: 15,
              color: const Color(0xFF5A5344),
              fontStyle: FontStyle.italic,
              height: 1.55,
            ),
          )
        else
          for (final EncyclopediaGrowth section in entry.growthSections)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Text(
                'Added ${_formatFullDate(section.date)} — '
                '${section.heading}: '
                '${visible.contains(section) ? 'standing on this morning' : 'not yet standing on this morning'}.',
                style: TextStyle(
                  fontSize: 15.5,
                  color: kInkBrown,
                  height: 1.55,
                ),
              ),
            ),
        if (entry.advantageBearing) ...<Widget>[
          const SizedBox(height: 6),
          Text(
            'This entry is advantage-bearing. Under the Timed '
            'standing it appears at its era; under All at Once '
            'it stands open from the start. The standing is the '
            'player\u2019s own, on the Settings page.',
            style: TextStyle(
              fontSize: 15,
              color: const Color(0xFF5A5344),
              fontStyle: FontStyle.italic,
              height: 1.55,
            ),
          ),
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final EncyclopediaEntry entry = widget.entry;
    final GameDate date = widget.date;
    return Scaffold(
      backgroundColor: const Color(0xFFF3E9D2),
      appBar: AppBar(
        backgroundColor: kBrandNavy,
        foregroundColor: kBrassGold,
        title: Text(
          'The GameWiki',
          style: brandSerif(
            fontSize: 22,
            color: kBrassGold,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 28),
        children: <Widget>[
          Container(
            padding: const EdgeInsets.fromLTRB(22, 16, 22, 16),
            decoration: BoxDecoration(
              color: kBrandNavy,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Semantics(
                  header: true,
                  child: Text(
                    'The GameWiki',
                    style: brandSerif(
                      fontSize: 26,
                      color: kBrassGold,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'In-Game Date • ${_formatFullDate(date)}',
                  style: TextStyle(
                    fontSize: 13.5,
                    color: const Color(0xFFC9CDDE),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          LayoutBuilder(
            builder: (BuildContext context, BoxConstraints constraints) {
              final Widget articleColumn = Container(
                padding: const EdgeInsets.fromLTRB(24, 20, 24, 22),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFFBEE),
                  border: Border.all(color: const Color(0xFFD8CBA6)),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        _tab('Article', !_historyOpen, () {
                          setState(() {
                            _historyOpen = false;
                          });
                        }),
                        const SizedBox(width: 10),
                        _tab('History', _historyOpen, () {
                          setState(() {
                            _historyOpen = true;
                          });
                        }),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Semantics(
                      header: true,
                      child: Text(
                        entry.term,
                        style: brandSerif(
                          fontSize: 28,
                          color: kBrandNavy,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(height: 2, color: const Color(0xFFD2A636)),
                    const SizedBox(height: 16),
                    if (_historyOpen) _historyFace() else _articleFace(),
                  ],
                ),
              );
              if (constraints.maxWidth < 760) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    _WikiSidebar(date: date),
                    const SizedBox(height: 16),
                    articleColumn,
                  ],
                );
              }
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  _WikiSidebar(date: date),
                  const SizedBox(width: 18),
                  Expanded(child: articleColumn),
                ],
              );
            },
          ),
          const SizedBox(height: 18),
          Text(
            'Reading never advances the clock. Take all the time you '
            'need.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              color: const Color(0xFF5A5344),
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      ),
    );
  }
}

/// The contents surface of the encyclopedia (Decision 245, as
/// amended; Mockup 51 in the book form, Mockup 52's furniture
/// in the wiki form): the way into the book beside the dotted
/// links. Browse by subject and by era stands on it, search
/// stands on it in every era, and every entry's standing stands
/// in words beside its name (Decision 243). The entries listed
/// are the entries standing open on the morning (Decision
/// 247): the whole book, apart from an advantage-bearing entry
/// under the Timed standing before its era — and where any
/// entry so stands back, the surface says so plainly rather
/// than printing the open line over a closed door.
class EncyclopediaContentsPage extends StatefulWidget {
  const EncyclopediaContentsPage({
    super.key,
    required this.date,
    this.initialQuery = '',
    this.initialSubject,
    this.initialEra,
  });

  final GameDate date;
  final String initialQuery;
  final String? initialSubject;
  final int? initialEra;

  @override
  State<EncyclopediaContentsPage> createState() =>
      _EncyclopediaContentsPageState();
}

class _EncyclopediaContentsPageState extends State<EncyclopediaContentsPage> {
  late final TextEditingController _searchController;
  String? _subject;
  int? _era;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(text: widget.initialQuery);
    _subject = widget.initialSubject;
    _era = widget.initialEra;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  bool get _wiki =>
      encyclopediaFormForDate(widget.date) == EncyclopediaForm.wiki;

  List<EncyclopediaEntry> get _openEntries {
    return <EncyclopediaEntry>[
      for (final EncyclopediaEntry entry in standingEncyclopediaEntries())
        if (encyclopediaEntryStandsOpen(entry, widget.date)) entry,
    ];
  }

  bool get _anyEntryStandingBack {
    return standingEncyclopediaEntries().length != _openEntries.length;
  }

  List<EncyclopediaEntry> get _shownEntries {
    final String query = _searchController.text.trim().toLowerCase();
    return <EncyclopediaEntry>[
      for (final EncyclopediaEntry entry in _openEntries)
        if ((_subject == null || entry.subject == _subject) &&
            (_era == null || entry.era == _era) &&
            (query.isEmpty ||
                entry.term.toLowerCase().contains(query) ||
                entry.summary.toLowerCase().contains(query)))
          entry,
    ];
  }

  void _openEntry(EncyclopediaEntry entry) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (BuildContext pageContext) {
          return EncyclopediaArticlePage(entry: entry, date: widget.date);
        },
      ),
    );
  }

  Widget _browseRow({
    required String label,
    required bool selected,
    required VoidCallback onPressed,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Semantics(
        button: true,
        selected: selected,
        label: label,
        onTap: onPressed,
        child: ExcludeSemantics(
          child: ElevatedButton(
            onPressed: onPressed,
            style: housePlaqueStyle(
              backgroundColor: selected ? kEraGreen : kPaperCream,
              foregroundColor: selected ? kPaperCream : kInkBrown,
              restingSide: BorderSide(
                color: kBrassGold,
                width: selected ? 2.5 : 1.5,
              ),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
              textStyle: brandSerif(fontSize: 15.5),
            ),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(label),
            ),
          ),
        ),
      ),
    );
  }

  Widget _panelHeading(String heading) {
    return Padding(
      padding: const EdgeInsets.only(top: 22, bottom: 10),
      child: Semantics(
        header: true,
        child: Text(
          heading,
          style: brandSerif(
            fontSize: 20,
            color: kBrandNavy,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }

  Widget _searchBlock() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          'Search the Encyclopedia',
          style: brandSerif(
            fontSize: 16,
            color: kInkBrown,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Expanded(
              child: TextField(
                key: const ValueKey<String>('encyclopedia-search-field'),
                controller: _searchController,
                decoration: InputDecoration(
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(4),
                    borderSide: const BorderSide(color: Color(0xFFD2A636)),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                ),
                style: TextStyle(fontSize: 15.5, color: kInkBrown),
                onChanged: (String _) {
                  setState(() {});
                },
                onSubmitted: (String _) {
                  setState(() {});
                },
              ),
            ),
            const SizedBox(width: 12),
            DeskPlaque(
              label: 'Search',
              semanticsLabel: 'Search the Encyclopedia',
              width: 130,
              height: 44,
              fontSize: 15.5,
              onPressed: () {
                setState(() {});
              },
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          'Search every entry, in every era.',
          style: TextStyle(
            fontSize: 14,
            color: const Color(0xFF5A5344),
            fontStyle: FontStyle.italic,
          ),
        ),
      ],
    );
  }

  Widget _browseBlocks() {
    final List<EncyclopediaEntry> open = _openEntries;
    final List<String> subjects = <String>[];
    final List<int> eras = <int>[];
    for (final EncyclopediaEntry entry in open) {
      if (entry.subject.isNotEmpty && !subjects.contains(entry.subject)) {
        subjects.add(entry.subject);
      }
      if (!eras.contains(entry.era)) {
        eras.add(entry.era);
      }
    }
    eras.sort();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        _panelHeading('Browse by Subject'),
        for (final String subject in subjects)
          _browseRow(
            label: '$subject '
                '(${open.where((EncyclopediaEntry e) => e.subject == subject).length} '
                '${open.where((EncyclopediaEntry e) => e.subject == subject).length == 1 ? 'Entry' : 'Entries'})',
            selected: _subject == subject,
            onPressed: () {
              setState(() {
                _subject = _subject == subject ? null : subject;
              });
            },
          ),
        _panelHeading('Browse by Era'),
        for (final int era in eras)
          _browseRow(
            label: 'Era $era · ${kEncyclopediaEraSpans[era] ?? ''}',
            selected: _era == era,
            onPressed: () {
              setState(() {
                _era = _era == era ? null : era;
              });
            },
          ),
        const SizedBox(height: 6),
        Text(
          // A book that could not be read states its failure
          // where the standing line stands, in one plain
          // line, rather than claiming over an empty book
          // that it holds nothing back (Bug Sweep N-3,
          // Dec 23, 2026).
          encyclopediaBookLoadFailed()
              ? 'The book could not be read. It will be offered '
                  'again at the next founding.'
              : _anyEntryStandingBack
              ? 'Entries carrying knowledge that would give a '
                  'player an unfair advantage appear at their era '
                  'under the Timed standing, or stand open from '
                  'the start under All at Once. The standing is '
                  'yours, on the Settings page.'
              : 'Every entry stands open in every era. The book '
                  'holds nothing back.',
          style: TextStyle(
            fontSize: 14.5,
            color: const Color(0xFF5A5344),
            fontStyle: FontStyle.italic,
            height: 1.5,
          ),
        ),
      ],
    );
  }

  Widget _contentsList() {
    final List<EncyclopediaEntry> shown = _shownEntries;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        _panelHeading('Contents'),
        if (shown.isEmpty)
          Text(
            'No entry stands under that search. The book holds '
            'what it holds; try the word the desk uses.',
            style: TextStyle(
              fontSize: 15,
              color: const Color(0xFF5A5344),
              fontStyle: FontStyle.italic,
              height: 1.55,
            ),
          )
        else
          for (final EncyclopediaEntry entry in shown)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Semantics(
                button: true,
                label: '${entry.term} — ${entry.standing.label}',
                onTap: () {
                  _openEntry(entry);
                },
                child: ExcludeSemantics(
                  child: ElevatedButton(
                    key: ValueKey<String>(
                      'encyclopedia-contents-row-${entry.term}',
                    ),
                    onPressed: () {
                      _openEntry(entry);
                    },
                    style: housePlaqueStyle(
                      backgroundColor: kPaperCream,
                      foregroundColor: kInkBrown,
                      restingSide: const BorderSide(
                        color: Color(0xFFD8CBA6),
                        width: 1.5,
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 11,
                      ),
                      textStyle: brandSerif(fontSize: 15.5),
                    ),
                    child: Row(
                      children: <Widget>[
                        Expanded(child: Text(entry.term)),
                        Text(
                          entry.standing.label,
                          style: TextStyle(
                            fontSize: 14,
                            color: const Color(0xFF5A5344),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
      ],
    );
  }

  Widget _footer() {
    return Padding(
      padding: const EdgeInsets.only(top: 22),
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          final Widget line = Text(
            'Reading never advances the clock. Take all the time you '
            'need.',
            style: TextStyle(
              fontSize: 14,
              color: const Color(0xFF5A5344),
              fontStyle: FontStyle.italic,
            ),
          );
          final Widget credits = DeskPlaque(
            label: 'Credits',
            semanticsLabel: 'Credits — the sources of this book',
            width: 170,
            height: 44,
            fontSize: 15.5,
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (BuildContext pageContext) {
                    return EncyclopediaCreditsPage(date: widget.date);
                  },
                ),
              );
            },
          );
          final Widget back = DeskPlaque(
            label: 'Back to Office',
            semanticsLabel: 'Back to Office',
            width: 190,
            height: 44,
            fontSize: 15.5,
            onPressed: () {
              Navigator.of(context).pop();
            },
          );
          if (constraints.maxWidth < 640) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                line,
                const SizedBox(height: 12),
                credits,
                const SizedBox(height: 12),
                back,
              ],
            );
          }
          return Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              Expanded(child: line),
              credits,
              const SizedBox(width: 12),
              back,
            ],
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool wiki = _wiki;
    return Scaffold(
      backgroundColor: const Color(0xFFF3E9D2),
      appBar: AppBar(
        backgroundColor: kBrandNavy,
        foregroundColor: kBrassGold,
        title: Text(
          wiki ? 'The GameWiki' : 'The Game Encyclopedia',
          style: brandSerif(
            fontSize: 22,
            color: kBrassGold,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: ListView(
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
                          wiki ? 'The GameWiki' : 'The Game Encyclopedia',
                          style: brandSerif(
                            fontSize: 24,
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'In-Game Date • '
                        '${wiki ? _formatFullDate(widget.date) : formatMonthYear(widget.date)}',
                        style: TextStyle(
                          fontSize: 13.5,
                          color: const Color(0xFFC9CDDE),
                        ),
                      ),
                    ],
                  ),
                ),
                if (!wiki)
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
          if (wiki)
            LayoutBuilder(
              builder: (BuildContext context, BoxConstraints constraints) {
                final Widget main = Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    _searchBlock(),
                    _browseBlocks(),
                    _contentsList(),
                  ],
                );
                if (constraints.maxWidth < 760) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      _WikiSidebar(date: widget.date),
                      const SizedBox(height: 16),
                      main,
                    ],
                  );
                }
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    _WikiSidebar(date: widget.date),
                    const SizedBox(width: 18),
                    Expanded(child: main),
                  ],
                );
              },
            )
          else ...<Widget>[
            _searchBlock(),
            _browseBlocks(),
            _contentsList(),
          ],
          _footer(),
        ],
      ),
    );
  }
}

/// The first layer of the two-layer help rule (Decision 107),
/// in one standing widget: a sentence or two of in-the-moment
/// help standing on the surface itself, in the quiet italic of
/// the house's standing lines. The 0.16.x audit (Decision 251)
/// stands this line on every screen the rule names that did
/// not already carry its first layer in its own form; the
/// wording is each surface's own, brief where the encyclopedia
/// link carries the depth, and no word of it is duplicated in
/// the second layer.
class InMomentHelpLine extends StatelessWidget {
  const InMomentHelpLine(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: text,
      child: ExcludeSemantics(
        child: Text(
          text,
          style: TextStyle(
            fontSize: 14,
            color: kInkBrown.withValues(alpha: 0.75),
            fontStyle: FontStyle.italic,
            height: 1.45,
          ),
        ),
      ),
    );
  }
}
