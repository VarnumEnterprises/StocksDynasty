// Stocks Dynasty — the Venture Ledger: the book of record
// of Decisions 49 to 77, drawn in Mockup 32 and approved
// there — the firm book's own account of the firm's
// syndicate participations, beside the portfolio, feeding
// the firm's totals and the Legacy (Decision 77).
//
// The desk and the Ledger are one data model in two views:
// the Venture Desk (lib/ventures.dart) is where ventures
// are worked — offers taken or passed, closings called,
// stages landed — and this Ledger is where they are
// accounted. It reads the same book (lib/venture_state.dart)
// and derives nothing of its own: each holding stands at
// its committed amount, the stage it has reached, what its
// landed stages have settled into the firm's cash, and its
// standing value, and the page's three totals are the
// book's own. What landed is what stands here, in every
// mode — on Hardcore the dealt paths of Decision 51 land
// their dealt values, and the Ledger states those, as the
// desk does; a holding standing open at the era's turn
// stands here at its mark, carried into the next era's
// book under Ruling R-3, and its line says so in the
// panel's standing words.
//
// The purses stay apart through all of it (Decisions 49
// and 98): the book is carried on the capital of the firm
// alone, and the footer's settled words state the law on
// the page itself.
//
// The help stands in the two layers of the standing rule:
// the gloss on the page — what the columns mean, covering
// the Ledger's three money columns — and the encyclopedia
// behind the Stage Reached column head, its summary card
// on hover or focus and the full article one tap past it.
// No text is duplicated between the layers: the gloss
// covers the money, the card carries the stage.

import 'package:material_ui/material_ui.dart';
import 'package:stocks_dynasty_engine/stocks_dynasty_engine.dart';

import 'advance.dart';
import 'brand.dart';
import 'encyclopedia.dart';
import 'founding.dart' show formatCents, kEraDeepRust;
import 'saves.dart';
import 'venture_catalog.dart';
import 'venture_state.dart';

const List<String> _kFullMonths = <String>[
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];

/// The Ledger's order: the book's holdings in closing
/// order — by the closing date of each holding's record,
/// the book's own order standing where two closings share
/// a date. A holding whose record is gone states itself by
/// its figures alone and stands after the dated holdings,
/// in the book's order. The desk keeps the order taken;
/// the book of record keeps the order the ventures closed.
List<VentureHolding> ventureLedgerOrder(VentureBookState book) {
  final List<int> order = <int>[
    for (int i = 0; i < book.holdings.length; i++) i,
  ];
  order.sort((int a, int b) {
    final GameDate? dateA = book.holdings[a].record?.closingDate;
    final GameDate? dateB = book.holdings[b].record?.closingDate;
    if (dateA == null && dateB == null) {
      return a - b;
    }
    if (dateA == null) {
      return 1;
    }
    if (dateB == null) {
      return -1;
    }
    final int byDate = dateA.compareTo(dateB);
    return byDate != 0 ? byDate : a - b;
  });
  return <VentureHolding>[for (final int i in order) book.holdings[i]];
}

/// The Venture Ledger page, in the form of Mockup 32 as
/// approved: the Standing Value plaque over the book — the
/// holdings table under the standing table rules, the
/// columns gloss beneath it, and the panel at the right
/// carrying the book's three figures to the firm's totals,
/// with the era-turn carry, the pairing, and the sources
/// stated under it. The page is a book of record: it works
/// nothing, and carries no Advance control — a step taken
/// anywhere else is read here when the page is opened
/// again, as the office reads the engine again.
class VentureLedgerPage extends StatefulWidget {
  const VentureLedgerPage({super.key, required this.session});

  final FirmSession session;

  @override
  State<VentureLedgerPage> createState() => _VentureLedgerPageState();
}

class _VentureLedgerPageState extends State<VentureLedgerPage> {
  FirmSession get _session => widget.session;
  GameEngine get _engine => _session.engine;
  GameDate get _today => _engine.clock.currentDate;

  @override
  Widget build(BuildContext context) {
    final VentureBookState? book = _session.ventures;
    return Scaffold(
      backgroundColor: kPaperCream,
      appBar: AppBar(
        backgroundColor: kBrandNavy,
        foregroundColor: kBrassGold,
        title: Text(
          'Venture Ledger',
          style: brandSerif(
            fontSize: 22,
            color: kBrassGold,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1060),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 28,
                  vertical: 32,
                ),
                child: book == null
                    ? Text(
                        'The venture book is not standing for this '
                        'firm.',
                        style: brandSerif(fontSize: 17, color: kInkBrown),
                      )
                    : _body(book),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _body(VentureBookState book) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Text(
                  'In-Game Date • '
                  '${_kFullMonths[_today.month - 1]} ${_today.year}',
                  style: brandSerif(
                    fontSize: 16,
                    color: kInkBrown.withValues(alpha: 0.75),
                    letterSpacing: 1.2,
                  ),
                ),
              ),
            ),
            _standingValuePlaque(book),
          ],
        ),
        const SizedBox(height: 26),
        _sectionHeading('Holdings on the Book'),
        const SizedBox(height: 12),
        if (book.holdings.isEmpty)
          Text(
            'The firm holds no ventures. A participation taken '
            'at the desk stands on this book from the morning '
            'it is taken.',
            style: brandSerif(fontSize: 16, color: kInkBrown, height: 1.5),
          )
        else
          _ledgerTable(book),
        const SizedBox(height: 26),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Expanded(flex: 6, child: _columnsGloss()),
            const SizedBox(width: 26),
            Expanded(flex: 5, child: _totalsPanel(book)),
          ],
        ),
        const SizedBox(height: 30),
        Text(
          'Ventures are carried on the capital of the firm alone. '
          'Client money is never used for a venture.',
          textAlign: TextAlign.center,
          style: brandSerif(
            fontSize: 14.5,
            color: kInkBrown.withValues(alpha: 0.75),
            height: 1.5,
          ).copyWith(fontStyle: FontStyle.italic),
        ),
        const SizedBox(height: 22),
        Align(
          alignment: Alignment.centerRight,
          child: DeskPlaque(
            label: 'Back to Office',
            onPressed: () {
              Navigator.of(context).pop();
            },
          ),
        ),
      ],
    );
  }

  /// The Standing Value plaque of the drawing: the book's
  /// worth at its last landed stages, in the desk's plaque
  /// form — the figure the Ledger feeds to the firm's
  /// totals, standing at the head of its own page.
  Widget _standingValuePlaque(VentureBookState book) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 10),
      decoration: BoxDecoration(
        color: kBrandNavy,
        border: Border.all(color: kBrassGold, width: 1.5),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Column(
        children: <Widget>[
          Text(
            'Standing Value',
            style: brandSerif(
              fontSize: 12,
              color: kBrassGold,
              fontWeight: FontWeight.w600,
              letterSpacing: 2.2,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            formatCents(book.totalValueCents),
            style: brandSerif(
              fontSize: 24,
              color: kPaperCream,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionHeading(String label) {
    return Text(
      label,
      style: brandSerif(
        fontSize: 19,
        color: kBrandNavy,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.6,
      ),
    );
  }

  Widget _glossHeading(String label) {
    return Text(
      label,
      style: brandSerif(
        fontSize: 13,
        color: kBrandNavy,
        fontWeight: FontWeight.w600,
        letterSpacing: 1.6,
      ),
    );
  }

  /// The in-the-moment layer of the help: what the columns
  /// mean, in the drawing's settled words — the Ledger's
  /// three money columns, and no word of the stage, which
  /// the encyclopedia card at the column head carries.
  Widget _columnsGloss() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        _glossHeading('What the Columns Mean'),
        const SizedBox(height: 4),
        Text(
          'Committed is the sum the firm pledged at the closing, '
          'paid from the capital of the firm alone. Settled in '
          'Cash is what the stages landed so far have paid into '
          'the cash of the firm: the fees at each closing, and '
          'the last value of any venture that has run its '
          'course. Standing Value is the worth of the holding '
          'at its last landed stage, and the holding is carried '
          'at that figure until the next stage lands.',
          style: brandSerif(
            fontSize: 14.5,
            color: kInkBrown.withValues(alpha: 0.85),
            height: 1.55,
          ),
        ),
      ],
    );
  }

  /// The feed to the firm's totals, as drawn: the ruled
  /// panel under its deep-rust head restating the book's
  /// figures in the form the totals take them — with the
  /// opening book's inherited settlements stated apart
  /// where the book carries any (the playthrough fix
  /// build, Fix 4) — and beneath it the era-turn carry in
  /// the book's own words (Ruling R-3), the pairing of desk
  /// and Ledger stated from the Ledger's side (Decision
  /// 77), and the sources line in the citation
  /// discipline's plain form.
  Widget _totalsPanel(VentureBookState book) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Container(
          decoration: BoxDecoration(
            border: Border.all(color: kInkBrown, width: 1),
            borderRadius: BorderRadius.circular(3),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text(
                "Carried to the Firm's Totals",
                style: brandSerif(
                  fontSize: 16,
                  color: kEraDeepRust,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.6,
                ),
              ),
              const SizedBox(height: 8),
              _figureRow(
                'Ventures Committed',
                formatCents(book.totalCommittedCents),
              ),
              _figureRow(
                'Stages Settled in Cash',
                formatCents(book.totalSettledInCashCents),
              ),
              // The opening book's inherited settlements
              // (the playthrough fix build, Fix 4): the fees
              // of the stages that stood landed when the
              // book was seated stand apart from Settled in
              // Cash, as settled before the founding — the
              // cash they name moved in the house's past,
              // never in the firm's play. The line stands
              // only where the book carries any.
              if (book.totalSettledBeforeFoundingCents > 0)
                _figureRow(
                  'Settled Before the Founding',
                  formatCents(book.totalSettledBeforeFoundingCents),
                ),
              _figureRow(
                'Ventures at Standing Value',
                formatCents(book.totalValueCents),
                last: true,
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Text(
          'A holding standing open at the era\u2019s turn is carried '
          'into the next era\u2019s book at its mark, and its '
          'resolution is entered in that book.',
          style: brandSerif(
            fontSize: 14.5,
            color: kInkBrown.withValues(alpha: 0.85),
            height: 1.55,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          'The Venture Desk is where ventures are worked; this '
          'Ledger is where they are accounted.',
          style: brandSerif(
            fontSize: 14.5,
            color: kInkBrown.withValues(alpha: 0.85),
            height: 1.55,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          'Every figure on this page is entered from its venture '
          'record; the record and its sources stand at the '
          'Venture Desk.',
          style: brandSerif(
            fontSize: 14,
            color: kInkBrown.withValues(alpha: 0.75),
            height: 1.5,
          ).copyWith(fontStyle: FontStyle.italic),
        ),
      ],
    );
  }

  /// One ruled line of the totals panel: the name at the
  /// left, the figure at the right, a hairline above.
  Widget _figureRow(String label, String value, {bool last = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 7),
      decoration: BoxDecoration(
        border: Border(
          top: const BorderSide(color: Color(0xFF9A8A72), width: 0.75),
          bottom: last
              ? const BorderSide(color: Color(0xFF9A8A72), width: 0.75)
              : BorderSide.none,
        ),
      ),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Text(
              label,
              style: brandSerif(fontSize: 15, color: kInkBrown),
            ),
          ),
          Text(
            value,
            style: brandSerif(
              fontSize: 15,
              color: kInkBrown,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  /// The book of record's table, under the standing table
  /// rules: the same hairline on every border, vertical
  /// rules between the columns, plain one-line headers,
  /// uniform rows with the long names wrapping to two lines
  /// inside them, and the totals row under its double rule.
  /// The columns are the Ledger's own — where the desk
  /// looks forward to the next stage, the Ledger looks at
  /// the record: what was pledged, what stage has landed,
  /// what the landed stages paid into the firm's cash, and
  /// the worth the holding stands at. The Stage Reached
  /// header carries its dotted encyclopedia term, as drawn.
  Widget _ledgerTable(VentureBookState book) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final Widget table = SizedBox(
          width: constraints.maxWidth >= 760 ? constraints.maxWidth : 760,
          child: Container(
            decoration: const BoxDecoration(
              border: Border(
                top: BorderSide(color: Color(0xFF9A8A72), width: 1),
                left: BorderSide(color: Color(0xFF9A8A72), width: 1),
                right: BorderSide(color: Color(0xFF9A8A72), width: 1),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                _ledgerRow(
                  isHeader: true,
                  cells: <Widget>[
                    _ledgerHeaderCell('Venture', TextAlign.left),
                    _ledgerHeaderCell('Committed', TextAlign.right),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: EncyclopediaLink(
                        term: 'Stage Reached',
                        date: _today,
                        fontSize: 13,
                      ),
                    ),
                    _ledgerHeaderCell('Settled in Cash', TextAlign.right),
                    _ledgerHeaderCell('Standing Value', TextAlign.right),
                  ],
                ),
                for (final VentureHolding holding
                    in ventureLedgerOrder(book))
                  _holdingRow(holding),
                _ledgerRow(
                  isHeader: false,
                  totals: true,
                  cells: <Widget>[
                    _ledgerTextCell('Totals', TextAlign.left, strong: true),
                    _ledgerTextCell(
                      formatCents(book.totalCommittedCents),
                      TextAlign.right,
                      strong: true,
                    ),
                    const SizedBox.shrink(),
                    _ledgerTextCell(
                      formatCents(book.totalSettledInCashCents),
                      TextAlign.right,
                      strong: true,
                    ),
                    _ledgerTextCell(
                      formatCents(book.totalValueCents),
                      TextAlign.right,
                      strong: true,
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
        if (constraints.maxWidth >= 760) {
          return table;
        }
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: table,
        );
      },
    );
  }

  static const List<int> _ledgerFlexes = <int>[5, 2, 3, 2, 2];

  Widget _ledgerRow({
    required bool isHeader,
    required List<Widget> cells,
    bool totals = false,
  }) {
    return Container(
      decoration: BoxDecoration(
        border: Border(
          bottom: const BorderSide(color: Color(0xFF9A8A72), width: 1),
          top: totals
              ? const BorderSide(color: Color(0xFF9A8A72), width: 1)
              : BorderSide.none,
        ),
      ),
      child: Row(
        children: <Widget>[
          for (int i = 0; i < cells.length; i++)
            Expanded(
              flex: _ledgerFlexes[i],
              child: Container(
                height: isHeader ? 42 : 56,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                decoration: BoxDecoration(
                  border: i < cells.length - 1
                      ? const Border(
                          right: BorderSide(
                            color: Color(0xFF9A8A72),
                            width: 1,
                          ),
                        )
                      : null,
                ),
                child: cells[i],
              ),
            ),
        ],
      ),
    );
  }

  Widget _ledgerHeaderCell(String label, TextAlign align) {
    return Align(
      alignment: align == TextAlign.left
          ? Alignment.centerLeft
          : Alignment.centerRight,
      child: Text(
        label,
        maxLines: 1,
        softWrap: false,
        style: brandSerif(
          fontSize: 13,
          color: kInkBrown.withValues(alpha: 0.75),
          fontWeight: FontWeight.w600,
          letterSpacing: 1.5,
        ),
      ),
    );
  }

  Widget _ledgerTextCell(String text, TextAlign align, {bool strong = false}) {
    return Align(
      alignment: align == TextAlign.left
          ? Alignment.centerLeft
          : Alignment.centerRight,
      child: Text(
        text,
        maxLines: 1,
        softWrap: false,
        style: brandSerif(
          fontSize: 14.5,
          color: kInkBrown,
          fontWeight: strong ? FontWeight.w600 : FontWeight.w400,
        ),
      ),
    );
  }

  /// One holding's line in the book of record: its name
  /// wrapped to two lines inside the uniform row, its
  /// committed sum, the stage it has reached, what its
  /// landed stages have settled into the firm's cash, and
  /// its standing value — with the commitment owing stated
  /// on the line where a closing has come and could not be
  /// paid in full, as the desk states it: the book of
  /// record carries the owing as it carries every other
  /// fact of the holding.
  Widget _holdingRow(VentureHolding holding) {
    final VentureRecord? record = holding.record;
    final String name = record?.name ?? holding.recordID;
    final bool owingStands = record != null &&
        _today >= record.closingDate &&
        holding.unpaidCents > 0 &&
        !holding.settled;
    return _ledgerRow(
      isHeader: false,
      cells: <Widget>[
        Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              name,
              maxLines: owingStands ? 1 : 2,
              style: brandSerif(
                fontSize: 14.5,
                color: kInkBrown,
                height: 1.3,
              ),
            ),
            if (owingStands)
              Text(
                '${formatCents(holding.unpaidCents)} owing',
                style: brandSerif(fontSize: 12, color: kEraDeepRust),
              ),
          ],
        ),
        _ledgerTextCell(
          formatCents(holding.committedCents),
          TextAlign.right,
        ),
        _ledgerTextCell(holding.stageReachedLabel, TextAlign.left),
        _ledgerTextCell(
          formatCents(holding.settledInCashCents),
          TextAlign.right,
        ),
        _ledgerTextCell(formatCents(holding.valueCents), TextAlign.right),
      ],
    );
  }
}
