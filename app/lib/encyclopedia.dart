// The Game Encyclopedia of Decisions 64 to 69, and the dotted
// links that open it.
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
//
// The entries below are the seed of the 0.15.x encyclopedia
// line: one full article (Employees, the article approved with
// Mockup 19) and summaries for the terms the company detail
// screen links. A term with a summary and no article yet opens
// the same article page form in a plain "entry in preparation"
// state — never a dead end. Every line is written in the house
// voice, and no entry looks past the in-game date: an entry is
// teaching text, true in every era the book form covers.

import 'package:material_ui/material_ui.dart';
import 'package:stocks_dynasty_engine/stocks_dynasty_engine.dart';

import 'advance.dart';
import 'brand.dart';
import 'credits.dart';
import 'founding.dart';
import 'links.dart';

/// One run of an article paragraph: plain text, or the name of
/// an encyclopedia term the run links to.
class EncyclopediaSpan {
  const EncyclopediaSpan.text(this.text) : term = null;

  const EncyclopediaSpan.link(this.term) : text = null;

  final String? text;
  final String? term;
}

/// The inset illustration of the Mockup 19 article form: a
/// heading and a short scene that teaches by example, carrying
/// no invented figures.
class EncyclopediaIllustration {
  const EncyclopediaIllustration({required this.heading, required this.spans});

  final String heading;
  final List<EncyclopediaSpan> spans;
}

/// One encyclopedia entry. [summary] always stands — it is the
/// text of the hover card and of the article page for an entry
/// whose full article is still in preparation.
/// [articleParagraphs] stands only where a full article has
/// been written and approved; today that is Employees alone.
class EncyclopediaEntry {
  const EncyclopediaEntry({
    required this.term,
    required this.summary,
    this.articleParagraphs,
    this.illustration,
    this.seeAlso = const <String>[],
    this.sources = const <String>[],
  });

  final String term;
  final String summary;
  final List<List<EncyclopediaSpan>>? articleParagraphs;
  final EncyclopediaIllustration? illustration;
  final List<String> seeAlso;
  final List<String> sources;

  bool get hasFullArticle => articleParagraphs != null;
}

/// The seed entries, keyed by term. Only the terms the company
/// detail screen links stand here — the Decisions 65, 66 and 69
/// test applied term by term. Headquarters has no entry and
/// takes no link, by the standing example of Decision 66.
const Map<String, EncyclopediaEntry> kEncyclopediaEntries =
    <String, EncyclopediaEntry>{
      'Dividend': EncyclopediaEntry(
        term: 'Dividend',
        summary:
            'A dividend is a payment of cash that a company makes to the '
            'people who own its shares, out of the profits of the '
            'business. A broker watches the dividend record the way a '
            'farmer watches rainfall. A payment kept up through hard '
            'years speaks of a strong house, and a payment cut or passed '
            'is often the first plain sign of trouble.',
        seeAlso: <String>['Shares Outstanding', 'Earnings Per Share', 'Employees'],
      ),
      'Shares Outstanding': EncyclopediaEntry(
        term: 'Shares Outstanding',
        summary:
            'Shares outstanding are all the shares of a company that stand '
            'in the hands of its owners. The number tells a broker how '
            'large a claim each single share carries. When a company '
            'sells new shares, every old share owns a smaller slice of '
            'the same house, unless the new money earns its keep.',
        seeAlso: <String>['Dividend', 'Earnings Per Share'],
      ),
      'Earnings Per Share': EncyclopediaEntry(
        term: 'Earnings Per Share',
        summary:
            'Earnings per share take the profit a company earned in a '
            'period and divide it by the shares outstanding, so the '
            'figure states what one share earned. A broker reads it '
            'against the periods before it. Profit per share that rises '
            'year after year is the plainest sign of a business that is '
            'growing soundly.',
        seeAlso: <String>['Shares Outstanding', 'Dividend', 'Employees'],
      ),
      'Employees': EncyclopediaEntry(
        term: 'Employees',
        summary:
            'The employees line counts the people a company keeps at work. '
            'A broker watches the number the way a farmer watches the '
            'sky. A rising count often means orders are arriving faster '
            'than the present crew can fill them, and a count that falls '
            'quarter after quarter can speak of trouble the directors '
            'have not yet named.',
        articleParagraphs: <List<EncyclopediaSpan>>[
          <EncyclopediaSpan>[
            EncyclopediaSpan.text(
              'Every company on your page runs on people. The Employees '
              'line counts them, and a broker watches that number the way '
              'a farmer watches the sky. When a company takes on more '
              'hands, it usually means orders are arriving faster than '
              'the present crew can fill them. New furnaces need crews, '
              'and new shops need clerks. A rising headcount is often the '
              'first plain sign that a business is expanding, printed in '
              'black and white before the profits show it.',
            ),
          ],
          <EncyclopediaSpan>[
            EncyclopediaSpan.text(
              'The number cuts the other way as well. When a company lets '
              'hands go, quarter after quarter, something is wrong that '
              'the directors may not yet care to say out loud. Read the '
              'number with care, though. A railroad can haul more freight '
              'with fewer men once it buys stronger locomotives, and a '
              'mill can add machines that do the work of twenty hands. '
              'The count tells you the size of the crew. It does not tell '
              'you what each pair of hands produces. Pair it with ',
            ),
            EncyclopediaSpan.link('Earnings Per Share'),
            EncyclopediaSpan.text(' and '),
            EncyclopediaSpan.link('Shares Outstanding'),
            EncyclopediaSpan.text(' before you pass judgment.'),
          ],
        ],
        illustration: EncyclopediaIllustration(
          heading: 'An Illustration',
          spans: <EncyclopediaSpan>[
            EncyclopediaSpan.text(
              'Picture a steel works in a boom year. Orders for rails and '
              'beams pour in, the furnaces run day and night, and the '
              'works takes on hundreds of new hands across the spring. No '
              'new shares are sold, and no fresh debt is taken on. The '
              'growth is paid for by the work itself. A broker reading '
              'that report sees a business straining to keep up with its '
              'customers, and that is a very different picture from a '
              'rival works quietly laying off a shift.',
            ),
          ],
        ),
        seeAlso: <String>['Industry', 'Founded'],
        sources: <String>[
          "Moody's Manual, 1926",
          'Commercial and Financial Chronicle, Oct 1926',
        ],
      ),
      'Industry': EncyclopediaEntry(
        term: 'Industry',
        summary:
            'The industry is the trade a company sits in: steel, rails, '
            'oils, motors, and their kin. A broker reads a company inside '
            'its trade, because the trade sets the weather the company '
            'works in. A sound house in a sinking trade fights the '
            'current, and a weak house in a rising trade can look better '
            'than it is.',
        seeAlso: <String>['Founded'],
      ),
      'Founded': EncyclopediaEntry(
        term: 'Founded',
        summary:
            'The founded year states when a company began, and a broker '
            'reads age as a kind of evidence. A young house can grow very '
            'fast and can fail just as fast. A house that has traded '
            'through panics and hard years and still stands has shown '
            'something about itself that no single season can show.',
        seeAlso: <String>['Industry'],
      ),
      'Allotted Participation': EncyclopediaEntry(
        term: 'Allotted Participation',
        summary:
            'The allotted participation is the share of a new issue that '
            'one house is invited to take, stated as a fixed sum before '
            'the books open. The house does not choose the size of its '
            'share and cannot take a part of it. The offer is the '
            'allotment whole, or nothing, and the sum is pledged from the '
            'capital of the firm alone.',
        seeAlso: <String>['Participant', 'Syndicate', 'Stage Reached'],
      ),
      'Participant': EncyclopediaEntry(
        term: 'Participant',
        summary:
            'A participant is a house that holds one allotted share in '
            'the syndicate that brings an issue to market. The '
            'participant pledges the allotted sum from its own capital '
            'and shares in the result in that same proportion: the fees '
            'at closing, the marks between, and the final outcome, '
            'whether gain or loss. A participant does not manage the '
            'offering and answers for no part of the issue beyond the '
            'allotment named.',
        seeAlso: <String>['Allotted Participation', 'Syndicate'],
      ),
      'Syndicate': EncyclopediaEntry(
        term: 'Syndicate',
        summary:
            'A syndicate is a group of banking and brokerage houses that '
            'joins together to bring one new issue to market. The '
            'managers set the price and the terms, the members take their '
            'allotted shares, and the profit or the loss of the offering '
            'is divided among them in proportion to those shares. A '
            'syndicate lasts only as long as its issue does, and then it '
            'is dissolved.',
        seeAlso: <String>['Participant', 'Allotted Participation'],
      ),
      'Stage Reached': EncyclopediaEntry(
        term: 'Stage Reached',
        summary:
            'A venture does not settle all at once. Its fees land when '
            'the deal closes, its value is marked again as the record '
            'dates fall due, and the final outcome arrives only at the '
            'end — each stage upon the very date the record names.',
        seeAlso: <String>['Allotted Participation', 'Participant'],
      ),
    };

/// The entry for [term], or null where the term takes no link.
EncyclopediaEntry? encyclopediaEntryFor(String term) {
  return kEncyclopediaEntries[term];
}

/// The form the encyclopedia takes on [date], under Decision
/// 64: the era reference book through 2001, the GameWiki after.
/// The book is the only form built so far; the wiki form joins
/// when the 0.15.x line reaches it, and this chooser is the one
/// place the choice is made.
enum EncyclopediaForm { book }

EncyclopediaForm encyclopediaFormForDate(GameDate date) {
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
/// player taps elsewhere.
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

  EncyclopediaEntry? get _entry => encyclopediaEntryFor(widget.term);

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
      // A term with no entry takes no link (Decision 66); the
      // word stands as plain text.
      return Text(widget.label ?? widget.term);
    }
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
                foregroundColor: kInkBrown,
                textStyle: TextStyle(
                  fontSize: widget.fontSize,
                  fontWeight: FontWeight.w600,
                ),
              ),
              child: Text(
                widget.label ?? entry.term,
                style: TextStyle(
                  decoration: TextDecoration.underline,
                  decorationStyle: TextDecorationStyle.dotted,
                  decorationColor: kInkBrown,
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

/// The encyclopedia article page, in the book form approved
/// with Mockup 19: a navy header band naming the book and the
/// in-game month, a Volume plaque, the article on a book page,
/// the inset illustration where the article carries one, See
/// Also links in the dotted treatment, sources in the solid
/// citation treatment, and the standing footer line — reading
/// never advances the clock. An entry whose full article is
/// still in preparation shows its summary and says so plainly,
/// in the same form.
class EncyclopediaArticlePage extends StatelessWidget {
  const EncyclopediaArticlePage({
    super.key,
    required this.entry,
    required this.date,
  });

  final EncyclopediaEntry entry;
  final GameDate date;

  List<InlineSpan> _spansFor(List<EncyclopediaSpan> spans, double fontSize) {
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

  Widget _paragraph(List<EncyclopediaSpan> spans) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Text.rich(
        TextSpan(children: _spansFor(spans, 16.5)),
        style: TextStyle(fontSize: 16.5, color: kInkBrown, height: 1.6),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final EncyclopediaForm form = encyclopediaFormForDate(date);
    assert(form == EncyclopediaForm.book);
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
                    _paragraph(paragraph)
                else ...<Widget>[
                  _paragraph(<EncyclopediaSpan>[
                    EncyclopediaSpan.text(entry.summary),
                  ]),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: Text(
                      'The full article for this entry is in preparation. '
                      'The summary above is the whole of the entry for now, '
                      'and it stands on its own.',
                      style: TextStyle(
                        fontSize: 15,
                        color: const Color(0xFF5A5344),
                        fontStyle: FontStyle.italic,
                        height: 1.55,
                      ),
                    ),
                  ),
                ],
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
                            children: _spansFor(
                              entry.illustration!.spans,
                              15.5,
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
                if (entry.seeAlso.isNotEmpty) ...<Widget>[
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
                if (entry.sources.isNotEmpty) ...<Widget>[
                  Text(
                    'Sources',
                    style: brandSerif(
                      fontSize: 17,
                      color: kBrandNavy,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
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
                  ),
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
              // The book's back matter stands in its footer:
              // the Credits page, where every citation and
              // source the book rests on is listed and linked
              // (Gregory's ruling, Dec 11, 2026).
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
              if (constraints.maxWidth < 560) {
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
        ],
      ),
    );
  }
}
