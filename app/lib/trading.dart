// Stocks Dynasty — the Trading Floor and Your Portfolio.
//
// The first playable trading build.
//
// The Trading Floor implements approved Mockup 2 (1926 Trading
// Screen, v3): the stock board at the engine's current date, the
// order ticket, and the firm bar carrying the date, the firm cash,
// and the holdings value. One flaw in the approved drawing is not
// followed: its quantity stepper carries two minus buttons, where
// the build's stepper carries one minus, the quantity, and one
// plus, in that order. The quantity between the buttons is a
// field the player can type in as well as step: the buttons and
// the typing read and write one and the same quantity.
//
// Your Portfolio implements approved Mockup 8 (v6) under the
// standing table rules recorded with it: uniform borders on every
// column, plain one-line headers, long names wrapping onto two
// lines within uniform rows — the vertical border between the
// Company and Shares columns and the border before the Action
// column both stand in the uniform grid. The mockup's Action is a
// Sell button; selling from the portfolio is not part of this pass,
// so the column carries the row's Trade route to that company's
// order ticket on the Trading Floor, where selling lives.
//
// Every figure on both pages is read from the GameEngine, and every
// change runs through it: orders through GameEngine.execute, the
// clock through the shared Advance control (lib/advance.dart),
// which steps through GameEngine.step and sets the pace through
// GameEngine.setGranularity. The pages keep no bookkeeping of their
// own — only the ticket's chosen quantity, the board's selected
// company, and the standing sort of each table, which are
// interface state, not game state: a press on a column header
// sorts that table by the column, a second press reverses it,
// and a row carrying no figure for the column sinks to the
// bottom in both directions. The sort is never persisted; a
// fresh arrival at either page meets the resting order. Prices speak the engine's PriceEighths in
// the era fraction form; cash is integer cents, shown by the
// founding pages' formatCents.
//
// Both pages run under the firm's session (lib/saves.dart): a
// filled trade and every step complete a turn, and the session's
// autosave cadence (Decision 80) decides whether the firm is
// written at that moment.
//
// Both pages also carry the firm's assistant tour, where one
// stands (lib/tutorial.dart): the assistant's plaque stands on
// each page while the walk speaks there, the floor notes its own
// actions to the tour as they happen, and the order ticket's
// brass frame stands heavier while the walk stands at the
// ticket's own steps.
//
// The turning of the week is not this file's machinery: the
// Advance control (lib/advance.dart) is the one shared control of
// Decision 82, standing on the floor, the office, and the
// portfolio alike. The floor hands it the tour plaque as its
// middle, so the floor's arrangement — house controls, plaque,
// step slip — is the arrangement it has always had, and notes
// each step to the walk as it did before.

import 'dart:async';

import 'package:flutter/services.dart'
    show FilteringTextInputFormatter, TextInputFormatter;
import 'package:material_ui/material_ui.dart';
import 'package:stocks_dynasty_engine/stocks_dynasty_engine.dart';

import 'advance.dart';
import 'brand.dart';
import 'company.dart';
import 'encyclopedia.dart';
import 'exchange_traded_funds.dart';
import 'index_levels.dart';
import 'index_options.dart';
import 'founding.dart';
import 'commission.dart';
import 'house_state.dart';
import 'offerings.dart';
import 'options.dart';
import 'saves.dart';
import 'technology.dart';
import 'tutorial.dart';

/// The lighter paper of the order ticket and the step notice slip,
/// against the page's cream.
const Color _kTicketPaper = Color(0xFFFBF5E3);

/// The line color of the portfolio grid: a muted ink that rules
/// every border in the table at the same weight, per the standing
/// table rules.
const Color _kTableLine = Color(0xFF9A8A72);

/// "January 15, 1926" for an engine date: the full date the firm
/// bar and the step lines carry.
String formatFullDate(GameDate date) {
  return '${kMonthNames[date.month - 1]} ${date.day}, ${date.year}';
}

/// The direction of a standing sort on one of the firm tables:
/// the board on the Trading Floor and the holdings grid in Your
/// Portfolio share the one discipline. A first press on a column
/// header sorts ascending; a second press on the same header
/// reverses it.
enum _SortDirection { ascending, descending }

/// A stable ordering of a table: rows whose keys compare equal
/// keep the order they already stood in, so a sort never shuffles
/// its ties and the resting order shows through them.
List<T> _stableSort<T>(List<T> rows, int Function(T a, T b) compare) {
  final List<MapEntry<int, T>> decorated = <MapEntry<int, T>>[
    for (int i = 0; i < rows.length; i++) MapEntry<int, T>(i, rows[i]),
  ];
  decorated.sort((MapEntry<int, T> a, MapEntry<int, T> b) {
    final int result = compare(a.value, b.value);
    return result != 0 ? result : a.key.compareTo(b.key);
  });
  return <T>[for (final MapEntry<int, T> entry in decorated) entry.value];
}

/// Compares two figure keys for a sort, under the sink rule: a
/// row carrying no figure for the column stands below every row
/// that carries one, in BOTH directions — there is no figure to
/// rank it by, high or low — and two rows without a figure stand
/// equal, keeping their standing order between themselves.
int _compareFigures(int? a, int? b, _SortDirection direction) {
  if (a == null && b == null) {
    return 0;
  }
  if (a == null) {
    return 1;
  }
  if (b == null) {
    return -1;
  }
  return direction == _SortDirection.ascending
      ? a.compareTo(b)
      : b.compareTo(a);
}

/// One sortable column header, in the header style of the table
/// it stands on: the column name, and — while the column carries
/// the sort — an arrow after the name giving the direction, so
/// the standing sort is carried by a glyph and never by color
/// alone. The control is a real button: it takes the keyboard
/// focus and answers the keyboard, and its semantics name the
/// column and, while it stands sorted, the direction it stands
/// in, so a screen reader hears the sort state.
class _SortHeader extends StatelessWidget {
  const _SortHeader({
    super.key,
    required this.label,
    required this.alignment,
    required this.style,
    required this.sorted,
    required this.onPressed,
  });

  /// The column name as the header has always printed it.
  final String label;

  /// Where the name stands in its column: the alignment the
  /// plain header carried.
  final Alignment alignment;

  /// The header text style of the table it stands on.
  final TextStyle style;

  /// The direction the column stands sorted in, or null while
  /// another column carries the sort, or none does.
  final _SortDirection? sorted;

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final _SortDirection? direction = sorted;
    final String text = direction == null
        ? label
        : '$label ${direction == _SortDirection.ascending ? '▲' : '▼'}';
    final String semanticsLabel = direction == null
        ? 'Sort by $label'
        : '$label, sorted '
              '${direction == _SortDirection.ascending ? 'ascending' : 'descending'}';
    return Semantics(
      button: true,
      label: semanticsLabel,
      onTap: onPressed,
      child: ExcludeSemantics(
        child: TextButton(
          onPressed: onPressed,
          style: TextButton.styleFrom(
            padding: EdgeInsets.zero,
            minimumSize: Size.zero,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            foregroundColor: style.color,
            textStyle: style,
          ),
          child: Align(
            alignment: alignment,
            child: Text(text, maxLines: 1, softWrap: false, style: style),
          ),
        ),
      ),
    );
  }
}

/// A band of labeled figures in a brass frame: the Trading Floor's
/// firm bar and the Portfolio's summary band share this one shape.
class _FigureBand extends StatelessWidget {
  const _FigureBand({required this.figures, this.bandKey});

  final List<({String label, String value})> figures;
  final Key? bandKey;

  @override
  Widget build(BuildContext context) {
    return Container(
      key: bandKey,
      decoration: BoxDecoration(
        color: kPaperCream,
        border: Border.all(color: kBrassGold, width: 2),
        borderRadius: BorderRadius.circular(6),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: <Widget>[
          for (int i = 0; i < figures.length; i++) ...<Widget>[
            if (i > 0)
              Container(
                width: 1,
                height: 42,
                color: kBrassGold.withValues(alpha: 0.7),
              ),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(
                    figures[i].label,
                    textAlign: TextAlign.center,
                    style: brandSerif(
                      fontSize: 12.5,
                      color: kInkBrown.withValues(alpha: 0.75),
                      fontWeight: FontWeight.w600,
                      letterSpacing: 2,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    figures[i].value,
                    textAlign: TextAlign.center,
                    style: brandSerif(fontSize: 19, color: kInkBrown),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// One labeled line on the order ticket: the label small and
/// letterspaced, the value in the reading serif.
class _TicketLine extends StatelessWidget {
  const _TicketLine({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: <Widget>[
          SizedBox(
            width: 118,
            child: Text(
              label,
              style: brandSerif(
                fontSize: 12.5,
                color: kInkBrown.withValues(alpha: 0.75),
                fontWeight: FontWeight.w600,
                letterSpacing: 2,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: brandSerif(fontSize: 17.5, color: kInkBrown),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// The Trading Floor.
// ---------------------------------------------------------------------------

/// The board columns a press on the header can sort by.
enum _BoardColumn { company, price, change }

class TradingFloorPage extends StatefulWidget {
  const TradingFloorPage({
    super.key,
    required this.session,
    this.initialCompanyID,
    this.tour,
  });

  /// The open firm's session: the engine the floor trades on, and
  /// the saving that follows its turns (lib/saves.dart).
  final FirmSession session;

  /// The firm's assistant tour, where one stands (lib/tutorial.dart):
  /// the assistant's plaque stands under the house controls, and
  /// the floor's own actions — choosing a company, setting the
  /// quantity, a filled order, an advance — are noted to it as
  /// they happen. A firm without a tour trades exactly as before.
  final AssistantTour? tour;

  GameEngine get engine => session.engine;

  /// The company the order ticket opens on, where a caller names
  /// one — the Portfolio's Trade route names the row's company.
  /// Otherwise the ticket opens on the first priced company.
  final String? initialCompanyID;

  @override
  State<TradingFloorPage> createState() => _TradingFloorPageState();
}

class _TradingFloorPageState extends State<TradingFloorPage> {
  GameEngine get _engine => widget.engine;
  FirmSession get _session => widget.session;
  GameDate get _today => _engine.clock.currentDate;

  /// Opens the Company Detail page (lib/company.dart) for one
  /// company: the order ticket's Company Detail plaque is this
  /// door. The page reads the same engine, so everything on it
  /// stops at the day the floor stands on.
  void _openCompanyDetail(String companyID) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (BuildContext pageContext) {
          return CompanyDetailPage(session: _session, companyID: companyID);
        },
      ),
    );
  }

  late String? _selectedCompanyID;
  int _quantity = 10;
  String? _tradeMessage;

  /// The Options Desk's working choices (Decision 128): the
  /// contract count of the desk's ticket, and the strike and
  /// expiry the player has chosen on it, where they stand —
  /// a choice the standing ladder or calendar no longer
  /// carries falls back to the bracket and the nearest
  /// expiry when the desk is drawn, in the ticket's own
  /// manner. Interface state, like the ticket's quantity:
  /// the positions themselves stand in the house state.
  int _optionsContracts = 1;
  int? _optionsStrikeCents;
  GameDate? _optionsExpiryMonth;
  String? _optionsMessage;

  /// Settles the desk's expired contracts at the morning
  /// the floor stands on: a contract past its expiry is
  /// gone, by lapse, by assignment, or — at an expiry
  /// standing under Exercise by Exception, from 1977 — by
  /// the exception's exercise, in the workings of
  /// lib/options.dart. Called when the floor opens
  /// and when a step lands, never while it is drawn.
  void _settleOptionsExpired() {
    final HouseState? house = _session.house;
    if (house == null || !optionsDeskOpen(_today)) {
      return;
    }
    final List<String> endings = optionsSettleExpired(
      engine: _engine,
      positions: house.optionsPositions,
      today: _today,
    );
    if (endings.isNotEmpty) {
      _optionsMessage = endings.join(' ');
      unawaited(_session.saveNow());
    }
  }

  /// The index desk's working state (Decision 144): the
  /// true series, loaded once for the floor's standing; the
  /// ticket's choices, in the equity ticket's manner; and
  /// the desk's last word. The positions themselves stand in
  /// the house state.
  IndexLevels? _indexLevels;

  /// Whether the series load failed (Bug Sweep M-3,
  /// Dec 19, 2026): the desk section states the failure
  /// plainly where it stands, so a disabled Exercise Now
  /// never stands without its reason.
  bool _indexLevelsFailed = false;
  String _indexSymbol = 'OEX';
  bool _indexIsPut = false;
  int _indexContracts = 1;
  int? _indexStrikeHundredths;
  GameDate? _indexExpiryMonth;
  String? _indexMessage;

  /// Loads the true index series for the desk and the
  /// funds: the load is the dataset's own, shared with
  /// every reading (lib/index_levels.dart). A failed load
  /// leaves the desk standing announced and unpriced, and
  /// the section says so.
  Future<void> _loadIndexLevels() async {
    try {
      final IndexLevels levels = await loadIndexLevels();
      if (mounted) {
        setState(() {
          _indexLevels = levels;
        });
        _settleIndexOptionsExpired();
      }
    } catch (_) {
      // The desk states the series' absence plainly: the
      // failure stands on the flag, and the desk section
      // prints its line where the desk stands (Bug Sweep
      // M-3, Dec 19, 2026).
      if (mounted) {
        setState(() {
          _indexLevelsFailed = true;
        });
      } else {
        _indexLevelsFailed = true;
      }
    }
  }

  /// Settles the index desk's expired contracts at the
  /// morning the floor stands on, in the equity desk's
  /// manner: cash settlement entire against the true
  /// series, a week the series does not carry settling
  /// nothing (Decision 144). Called when the floor opens
  /// and when a step lands, once the series stands loaded.
  void _settleIndexOptionsExpired() {
    final HouseState? house = _session.house;
    final IndexLevels? levels = _indexLevels;
    if (house == null || levels == null || !indexOptionsDeskOpen(_today)) {
      return;
    }
    final List<String> endings = indexOptionsSettleExpired(
      engine: _engine,
      positions: house.indexOptionsPositions,
      levels: levels,
      today: _today,
    );
    if (endings.isNotEmpty) {
      _indexMessage = endings.join(' ');
      unawaited(_session.saveNow());
    }
  }

  /// The board standing sort: the column carrying it, or null
  /// while the board stands in its resting order — the order the
  /// board has always shown, the pack order itself. The sort is
  /// view state of this page alone: it is written to no
  /// preference and no save, and a fresh arrival at the floor
  /// always meets the resting order.
  _BoardColumn? _sortColumn;
  _SortDirection _sortDirection = _SortDirection.ascending;

  /// The quantity field's controller and focus. The field and the
  /// stepper buttons read and write the one [_quantity]: typing a
  /// valid number moves it at once, and stepping rewrites the
  /// field to match.
  late final TextEditingController _quantityController;
  late final FocusNode _quantityFocusNode;

  @override
  void initState() {
    super.initState();
    _selectedCompanyID = widget.initialCompanyID ?? _firstPricedCompanyID();
    _quantityController = TextEditingController(text: '$_quantity');
    _quantityFocusNode = FocusNode();
    _quantityFocusNode.addListener(_commitQuantityOnFocusLoss);
    _settleOptionsExpired();
    unawaited(_loadIndexLevels());
    // While the floor is in front of the player, its save failures
    // are stated here.
    _session.onSaveError = (String message) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(message)));
      }
    };
  }

  @override
  void dispose() {
    _quantityFocusNode.removeListener(_commitQuantityOnFocusLoss);
    _quantityFocusNode.dispose();
    _quantityController.dispose();
    super.dispose();
  }

  /// The late-tape day standing on this morning, where the
  /// tape runs late (State 3 of the technology pass): the
  /// day whose documented lag binds the floor's prices to
  /// the printed tape. Null on every ordinary morning.
  TapeLagDay? get _lagDay =>
      tapeLagOn(engine: _engine, house: _session.house);

  /// The date the floor's prices read: the last completed
  /// tape's date on a late-tape day, and the morning's own
  /// date everywhere else. Every price on this page — the
  /// board, the ticket, the holdings value — reads this one
  /// date, so the floor never shows a price the tape has not
  /// printed on a day it runs late.
  GameDate get _priceDate =>
      tapeAsOf(engine: _engine, house: _session.house) ?? _today;

  String? _firstPricedCompanyID() {
    for (final Company company in _engine.pack.companies) {
      if (_visiblePoint(company.id) != null) {
        return company.id;
      }
    }
    return _engine.pack.companies.isEmpty
        ? null
        : _engine.pack.companies.first.id;
  }

  PricePoint? _visiblePoint(String companyID) {
    return tapePriceOf(
      engine: _engine,
      companyID: companyID,
      house: _session.house,
    );
  }

  /// The point before the visible one: the change on the board is
  /// measured against it, and only where one exists. On a
  /// late-tape day both points stand on the printed tape: the
  /// change is the tape's own movement, never a step into a
  /// price the tape has not printed.
  PricePoint? _previousPoint(String companyID) {
    final PriceSeries? series = _engine.pack.seriesFor(companyID);
    if (series == null) {
      return null;
    }
    final GameDate asOf = _priceDate;
    PricePoint? previous;
    PricePoint? current;
    for (final PricePoint point in series.points) {
      if (point.date > asOf) {
        break;
      }
      previous = current;
      current = point;
    }
    return previous;
  }

  String _companyName(String companyID) {
    return _engine.pack.company(companyID)?.name ?? companyID;
  }

  /// A press on a board column header: the first press on a
  /// column sorts by it, ascending; a press on the column
  /// already carrying the sort reverses it. No press returns the
  /// board to its resting order — the resting order is what a
  /// fresh arrival meets, and stands until the first press.
  void _pressBoardColumn(_BoardColumn column) {
    setState(() {
      if (_sortColumn == column) {
        _sortDirection = _sortDirection == _SortDirection.ascending
            ? _SortDirection.descending
            : _SortDirection.ascending;
      } else {
        _sortColumn = column;
        _sortDirection = _SortDirection.ascending;
      }
    });
  }

  /// The change figure the board sorts by, in eighths: the
  /// visible point against the point before it — the same two
  /// points the row prints its change from — or null where
  /// either point is missing, which is exactly the rows whose
  /// change stands as a dash.
  int? _changeFigure(String companyID) {
    final PricePoint? point = _visiblePoint(companyID);
    final PricePoint? previous = _previousPoint(companyID);
    if (point == null || previous == null) {
      return null;
    }
    return point.closeEighths.eighths - previous.closeEighths.eighths;
  }

  /// The board companies in the order they stand: the resting
  /// pack order, or the standing sort laid over it. A sorted
  /// board is the same rows in a new order — the ticket, the
  /// tour notes, and the selection all read companies by their
  /// identity, never by their place in the list.
  List<Company> get _boardCompanies {
    final List<Company> companies = List<Company>.of(_engine.pack.companies);
    final _BoardColumn? column = _sortColumn;
    if (column == null) {
      return companies;
    }
    switch (column) {
      case _BoardColumn.company:
        return _stableSort(companies, (Company a, Company b) {
          return _sortDirection == _SortDirection.ascending
              ? a.name.compareTo(b.name)
              : b.name.compareTo(a.name);
        });
      case _BoardColumn.price:
        return _stableSort(companies, (Company a, Company b) {
          return _compareFigures(
            _visiblePoint(a.id)?.closeEighths.eighths,
            _visiblePoint(b.id)?.closeEighths.eighths,
            _sortDirection,
          );
        });
      case _BoardColumn.change:
        return _stableSort(companies, (Company a, Company b) {
          return _compareFigures(
            _changeFigure(a.id),
            _changeFigure(b.id),
            _sortDirection,
          );
        });
    }
  }

  void _select(String companyID) {
    // Choosing a priced company is the action the walk's board
    // step waits on; the note lands before the rebuild, so the
    // ticket's tour frame (below) reads the new step in the same
    // build.
    widget.tour?.noteCompanyChosen(_companyName(companyID));
    setState(() {
      _selectedCompanyID = companyID;
      _tradeMessage = null;
    });
  }

  void _changeQuantity(int delta) {
    // Stepping to a quantity is the walk's quantity action, as
    // typing is (below).
    widget.tour?.noteQuantitySet();
    setState(() {
      final int next = _quantity + delta;
      _quantity = next < 1 ? 1 : next;
      _showQuantity(_quantity);
    });
  }

  /// Writes a quantity into the field, cursor at the end. Called
  /// only from the stepper and the commit — never while the player
  /// is typing, so the field is not rewritten under their hands.
  void _showQuantity(int value) {
    final String text = '$value';
    if (_quantityController.text != text) {
      _quantityController.text = text;
    }
    _quantityController.selection = TextSelection.collapsed(
      offset: text.length,
    );
  }

  /// Typing in the field: a valid number (digits only, at least
  /// one share) becomes the ticket's quantity at once, so the
  /// figures follow the typing the way they follow the stepper.
  /// Anything else — an emptied field, a number too large to
  /// stand — leaves the quantity where it was.
  void _onQuantityChanged(String text) {
    final int? typed = int.tryParse(text);
    if (typed != null && typed >= 1 && typed != _quantity) {
      widget.tour?.noteQuantitySet();
      setState(() {
        _quantity = typed;
      });
    }
  }

  /// The commit — editing finished, or the field left: the typed
  /// number stands if it is valid, and the field is rewritten to
  /// the quantity in force, so an emptied or invalid entry
  /// restores the last valid quantity (never below one) rather
  /// than zeroing the ticket.
  void _commitQuantity() {
    if (!mounted) {
      return;
    }
    final int? typed = int.tryParse(_quantityController.text);
    setState(() {
      if (typed != null && typed >= 1) {
        _quantity = typed;
      }
      _showQuantity(_quantity);
    });
  }

  void _commitQuantityOnFocusLoss() {
    if (!_quantityFocusNode.hasFocus) {
      _commitQuantity();
    }
  }

  void _execute(OrderSide side) {
    final String? companyID = _selectedCompanyID;
    if (companyID == null) {
      return;
    }
    final Company? company = _engine.pack.company(companyID);
    if (company == null) {
      return;
    }
    // On a late-tape day the order fills at the printed
    // tape's price: the only price the house could have
    // known (State 3). On every other morning the asOf
    // stands null and the execution is the standing one.
    final OrderOutcome outcome = _engine.execute(
      Order(side: side, companyID: companyID, shares: _quantity),
      asOf: tapeAsOf(engine: _engine, house: _session.house),
    );
    // A filled order is the walk's Buy step completing — and a
    // player who trades ahead of the plaque carries the walk
    // forward past the steps the trade completes. The note lands
    // before the rebuild, as the others do.
    if (outcome is OrderFilled) {
      // May Day (Decision 133): from May 1, 1975 the house's
      // commissions are negotiated at its own rate standing.
      // The engine charged the schedule on the fill, as it
      // charges on every fill in every era; the floor settles
      // the negotiated difference against the firm's cash
      // here — a rebate where the house's rate stands below
      // the schedule, the balance collected where it stands
      // above — so the fill the player reads is the fill at
      // the house's own price (lib/commission.dart).
      final HouseState? house = _session.house;
      if (house != null && negotiatedRatesStanding(_today)) {
        final int negotiated = houseCommissionCentsOn(
          schedule: _engine.commissions,
          house: house,
          date: _today,
          priceEighths: outcome.fill.pricePerShare,
          shares: outcome.fill.order.shares,
        );
        final int difference = outcome.fill.commissionCents - negotiated;
        if (difference > 0) {
          _engine.firmPortfolio.creditCash(difference);
        } else if (difference < 0) {
          _engine.firmPortfolio.debitCash(-difference);
        }
      }
      widget.tour?.noteBuyFilled(
        companyName: company.name,
        shares: outcome.fill.order.shares,
        commissionCents: outcome.fill.commissionCents,
      );
    }
    setState(() {
      if (outcome is OrderFilled) {
        _tradeMessage = _fillMessage(company, outcome.fill);
      } else if (outcome is OrderRejected) {
        _tradeMessage = _rejectionMessage(outcome.rejection);
      }
    });
    // A filled order completes a turn: the session's cadence
    // decides whether the firm is written now (Decision 80). A
    // rejection changed nothing and writes nothing.
    if (outcome is OrderFilled) {
      unawaited(_session.noteTurnCompleted());
    }
  }

  String _fillMessage(Company company, OrderFill fill) {
    final String price = fill.pricePerShare.displayString;
    if (fill.order.side == OrderSide.buy) {
      final int total = fill.tradeValueCents + fill.commissionCents;
      return 'Bought ${fill.order.shares} shares of ${company.name} '
          'at $price. Total cost ${formatCents(total)}.';
    }
    final int proceeds = fill.tradeValueCents - fill.commissionCents;
    final StringBuffer message = StringBuffer(
      'Sold ${fill.order.shares} shares of ${company.name} at $price. '
      'Proceeds ${formatCents(proceeds)}.',
    );
    if (fill.realizedGainCents > 0) {
      message.write(' Realized gain ${formatCents(fill.realizedGainCents)}.');
    } else if (fill.realizedGainCents < 0) {
      message.write(' Realized loss ${formatCents(-fill.realizedGainCents)}.');
    }
    return message.toString();
  }

  /// The engine's rejection reasons, in plain words on the page.
  /// The engine remains the authority; the page only translates.
  String _rejectionMessage(OrderRejection rejection) {
    switch (rejection) {
      case OrderRejection.insufficientCash:
        return 'The firm does not hold enough cash for this order.';
      case OrderRejection.insufficientShares:
        return 'The firm does not hold that many shares to sell.';
      case OrderRejection.noVisiblePrice:
        return 'No price is recorded for this company yet.';
      case OrderRejection.notTradableOnDate:
        return 'This company is not trading on this date.';
      case OrderRejection.unknownCompany:
        return 'That company does not appear on the board.';
      case OrderRejection.nonPositiveShares:
        return 'An order must carry at least one share.';
    }
  }

  /// The late tape's standing notice (State 3): the day's
  /// documented lag, stated in the era's figures, and the
  /// floor's working rule under it — the board trades at the
  /// prices the tape has printed. A live region, as the
  /// floor's own result lines are: the notice is the day's
  /// news, and it is announced as the day is met.
  Widget _lagNotice(TapeLagDay lag) {
    return Semantics(
      container: true,
      liveRegion: true,
      label: 'The tape is running late. ${lag.lagStatement} '
          'The board trades at the prices the tape has '
          'printed, the last completed tape of '
          '${formatFullDate(_priceDate)}.',
      child: ExcludeSemantics(
        child: Container(
          key: const ValueKey<String>('tape-lag-notice'),
          decoration: BoxDecoration(
            color: const Color(0xFFFBF5E3),
            border: Border.all(color: kEraDeepRust, width: 1.5),
            borderRadius: BorderRadius.circular(6),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                'The Tape Is Running Late',
                style: brandSerif(
                  fontSize: 18,
                  color: kEraDeepRust,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                '${lag.lagStatement} The board trades at the '
                'prices the tape has printed — the last '
                'completed tape, of ${formatFullDate(_priceDate)}. '
                'No order can be worked at a price the tape has '
                'not reached.',
                style: brandSerif(
                  fontSize: 15.5,
                  color: kInkBrown,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kPaperCream,
      appBar: AppBar(
        backgroundColor: kBrandNavy,
        foregroundColor: kBrassGold,
        title: Text(
          'Trading Floor',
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
              constraints: const BoxConstraints(maxWidth: 1180),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 24,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    _FigureBand(
                      bandKey: const ValueKey<String>('firm-bar'),
                      figures: <({String label, String value})>[
                        (label: 'Date', value: formatFullDate(_today)),
                        (
                          label: 'Firm Cash',
                          value: formatCents(_engine.firmPortfolio.cashCents),
                        ),
                        (
                          label: 'Holdings Value',
                          value: formatCents(
                            _engine.firmPortfolio.marketValueCents(
                              pack: _engine.pack,
                              asOf: _priceDate,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    AdvanceControl(
                      session: _session,
                      paperBackLabel: 'Back to the Trading Floor',
                      middle: widget.tour == null
                          ? null
                          : AssistantPlaque(
                              tour: widget.tour!,
                              placement: TourPlacement.floor,
                            ),
                      onStep: () {
                        // Advancing the calendar is the walk's last
                        // action, where the walk is waiting on it;
                        // at any other time the note does nothing.
                        widget.tour?.noteWeekAdvanced();
                      },
                      onChanged: () {
                        // The step moved the firm's standing: the
                        // bar, the board, and the ticket read the
                        // engine again, and the last trade's line
                        // gives way to the step's own news. The
                        // step may also have carried a contract
                        // past its expiry: the desk settles
                        // those before the floor is drawn again.
                        _settleOptionsExpired();
                        _settleIndexOptionsExpired();
                        if (mounted) {
                          setState(() {
                            _tradeMessage = null;
                          });
                        }
                      },
                    ),
                    if (_lagDay != null) ...<Widget>[
                      const SizedBox(height: 18),
                      _lagNotice(_lagDay!),
                    ],
                    const SizedBox(height: 22),
                    LayoutBuilder(
                      builder:
                          (BuildContext context, BoxConstraints constraints) {
                            final Widget board = _buildBoard();
                            final Widget ticket = _buildTicket();
                            if (constraints.maxWidth >= 980) {
                              return Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Expanded(flex: 3, child: board),
                                  const SizedBox(width: 20),
                                  Expanded(flex: 2, child: ticket),
                                ],
                              );
                            }
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: <Widget>[
                                board,
                                const SizedBox(height: 20),
                                ticket,
                              ],
                            );
                          },
                    ),
                    // The rate card (Decision 133): from
                    // May 1, 1975 the house's commissions are
                    // negotiated, and the card the player sets
                    // the rate on stands on the floor.
                    if (negotiatedRatesStanding(_today)) ...<Widget>[
                      const SizedBox(height: 22),
                      _buildRateCard(),
                    ],
                    // The Options Desk (Decision 128): it stands
                    // on the floor from April 26, 1973, and
                    // before that morning nothing of it stands
                    // here at all (Decision 10).
                    if (optionsDeskOpen(_today)) ...<Widget>[
                      const SizedBox(height: 22),
                      _buildOptionsDesk(),
                    ],
                    // The exchange-traded funds (Decision 145):
                    // the section stands on the floor from the
                    // first fund's morning, January 29, 1993.
                    if (etfRecordsStanding(_today).isNotEmpty &&
                        _session.house != null) ...<Widget>[
                      const SizedBox(height: 22),
                      _buildEtfSection(_session.house!),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // -------------------------------------------------------------------------
  // The stock board.
  // -------------------------------------------------------------------------

  Widget _buildBoard() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Semantics(
          header: true,
          child: Text(
            'Stock Board',
            style: brandSerif(
              fontSize: 24,
              color: kBrandNavy,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Prices as known on ${formatFullDate(_today)}.',
          style: brandSerif(
            fontSize: 14,
            color: kInkBrown.withValues(alpha: 0.8),
          ),
        ),
        const SizedBox(height: 10),
        _buildBoardHeader(),
        for (final Company company in _boardCompanies) _buildBoardRow(company),
      ],
    );
  }

  Widget _buildBoardHeader() {
    final TextStyle style = brandSerif(
      fontSize: 13,
      color: kInkBrown.withValues(alpha: 0.75),
      fontWeight: FontWeight.w600,
      letterSpacing: 2,
    );
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: kBrassGold, width: 1.5),
          bottom: BorderSide(color: kBrassGold, width: 1.5),
        ),
      ),
      child: Row(
        children: <Widget>[
          Expanded(
            child: _SortHeader(
              key: const ValueKey<String>('board-sort-company'),
              label: 'Company',
              alignment: Alignment.centerLeft,
              style: style,
              sorted: _sortColumn == _BoardColumn.company
                  ? _sortDirection
                  : null,
              onPressed: () {
                _pressBoardColumn(_BoardColumn.company);
              },
            ),
          ),
          SizedBox(
            width: 140,
            child: _SortHeader(
              key: const ValueKey<String>('board-sort-price'),
              label: 'Price',
              alignment: Alignment.centerRight,
              style: style,
              sorted: _sortColumn == _BoardColumn.price ? _sortDirection : null,
              onPressed: () {
                _pressBoardColumn(_BoardColumn.price);
              },
            ),
          ),
          SizedBox(
            width: 120,
            child: _SortHeader(
              key: const ValueKey<String>('board-sort-change'),
              label: 'Change',
              alignment: Alignment.centerRight,
              style: style,
              sorted: _sortColumn == _BoardColumn.change
                  ? _sortDirection
                  : null,
              onPressed: () {
                _pressBoardColumn(_BoardColumn.change);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBoardRow(Company company) {
    final PricePoint? point = _visiblePoint(company.id);
    final BorderSide rule = BorderSide(
      color: kInkBrown.withValues(alpha: 0.25),
    );
    if (point == null) {
      // No price stands recorded for this company at the current
      // date. The row says so plainly and offers no trade action;
      // no price is ever invented for the board.
      return Semantics(
        label:
            '${company.name}. No price is recorded for this '
            'company yet.',
        child: Container(
          key: ValueKey<String>('board-row-${company.id}'),
          constraints: const BoxConstraints(minHeight: 56),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(border: Border(bottom: rule)),
          child: Row(
            children: <Widget>[
              Expanded(child: _boardName(company, dimmed: true)),
              SizedBox(
                width: 140,
                child: Text(
                  'No Price Recorded',
                  textAlign: TextAlign.right,
                  style: brandSerif(
                    fontSize: 14,
                    color: kInkBrown.withValues(alpha: 0.75),
                  ),
                ),
              ),
              const SizedBox(width: 120),
            ],
          ),
        ),
      );
    }
    final PricePoint? previous = _previousPoint(company.id);
    final bool selected = company.id == _selectedCompanyID;
    return Semantics(
      button: true,
      selected: selected,
      label:
          '${company.name}'
          '${company.eraAbbreviation == null ? '' : ', board abbreviation ${company.eraAbbreviation}'}'
          ', price ${point.closeEighths.displayString}, '
          '${_changeWords(previous, point)}',
      onTap: () {
        _select(company.id);
      },
      child: ExcludeSemantics(
        child: Container(
          decoration: BoxDecoration(
            color: selected ? kEraGreen.withValues(alpha: 0.13) : null,
            // The selected row's carrying mark (Decision 106):
            // a 3px rule in the full era green at its left edge.
            // The faint wash stays beneath it, as atmosphere;
            // the rule is what a low-vision eye reads.
            border: Border(
              left: selected
                  ? const BorderSide(color: kEraGreen, width: 3)
                  : BorderSide.none,
              bottom: rule,
            ),
          ),
          child: ElevatedButton(
            key: ValueKey<String>('board-row-${company.id}'),
            onPressed: () {
              _select(company.id);
            },
            style:
                housePlaqueStyle(
                  backgroundColor: const Color(0x00000000),
                  foregroundColor: kInkBrown,
                  restingSide: BorderSide.none,
                  borderRadius: 0,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                ).copyWith(
                  shadowColor: const WidgetStatePropertyAll<Color?>(
                    Color(0x00000000),
                  ),
                ),
            child: Row(
              children: <Widget>[
                Expanded(child: _boardName(company, dimmed: false)),
                SizedBox(
                  width: 140,
                  child: Text(
                    point.closeEighths.displayString,
                    textAlign: TextAlign.right,
                    style: brandSerif(fontSize: 18, color: kInkBrown),
                  ),
                ),
                SizedBox(
                  width: 120,
                  child: Text(
                    _changeText(previous, point),
                    textAlign: TextAlign.right,
                    style: brandSerif(
                      fontSize: 16,
                      color: _changeColor(previous, point),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// The company name on the board, with its era abbreviation set
  /// small beneath it, as the board of the era printed it.
  Widget _boardName(Company company, {required bool dimmed}) {
    final Color ink = dimmed ? kInkBrown.withValues(alpha: 0.75) : kInkBrown;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Text(
          company.name,
          maxLines: 2,
          style: brandSerif(
            fontSize: 16.5,
            color: ink,
            fontWeight: FontWeight.w600,
          ),
        ),
        if (company.eraAbbreviation != null)
          Text(
            company.eraAbbreviation!,
            style: brandSerif(
              fontSize: 12.5,
              color: ink.withValues(alpha: 0.75),
              letterSpacing: 2,
            ),
          ),
      ],
    );
  }

  /// The change against the previous point, in signed era
  /// fractions, with the direction carried by the arrow and the
  /// sign as well as by the color.
  String _changeText(PricePoint? previous, PricePoint current) {
    if (previous == null) {
      return '—';
    }
    final int diff =
        current.closeEighths.eighths - previous.closeEighths.eighths;
    if (diff == 0) {
      return '0';
    }
    if (diff > 0) {
      return '▲ +${PriceEighths(diff).fractionString}';
    }
    return '▼ -${PriceEighths(-diff).fractionString}';
  }

  Color _changeColor(PricePoint? previous, PricePoint current) {
    // The figure is a word the rust carries, so a fall prints
    // in the deep rust of Decision 106; the muted ink of the
    // unchanged and unrecorded figures stands at the passing
    // shade the same decision settles.
    if (previous == null) {
      return kInkBrown.withValues(alpha: 0.75);
    }
    final int diff =
        current.closeEighths.eighths - previous.closeEighths.eighths;
    if (diff > 0) {
      return kEraGreen;
    }
    if (diff < 0) {
      return kEraDeepRust;
    }
    return kInkBrown.withValues(alpha: 0.75);
  }

  String _changeWords(PricePoint? previous, PricePoint current) {
    if (previous == null) {
      return 'no earlier price recorded';
    }
    final int diff =
        current.closeEighths.eighths - previous.closeEighths.eighths;
    if (diff == 0) {
      return 'unchanged';
    }
    if (diff > 0) {
      return 'up ${PriceEighths(diff).fractionString}';
    }
    return 'down ${PriceEighths(-diff).fractionString}';
  }

  // -------------------------------------------------------------------------
  // The order ticket.
  // -------------------------------------------------------------------------

  /// The order ticket's brass frame: its standing two points, and
  /// a heavier static frame while the assistant's walk stands at
  /// the ticket's own steps — the quantity and the Buy — so the
  /// control the assistant is speaking of is the one presented.
  /// The frame does not move or pulse; it simply stands heavier
  /// for the length of those steps.
  double get _ticketBorderWidth {
    final AssistantTour? tour = widget.tour;
    if (tour != null &&
        tour.walking &&
        (tour.step == TourStep.setQuantity || tour.step == TourStep.buy)) {
      return 3.5;
    }
    return 2;
  }

  /// The offering standing of the selected name (Decision
  /// 239, the second seat of the 0.15.x line): the offering
  /// stated beside the gate words on this ticket, over the
  /// same records and the same book the New Issues Desk
  /// reads — one data model, both seats, on the Decision 77
  /// precedent. Null where no offering of the name stands
  /// announced on this morning.
  String? _offeringLine(Company company) {
    return companyScreenOfferingLine(
      pack: _engine.pack,
      book: _session.offerings,
      company: company,
      today: _today,
    );
  }

  Widget _buildTicket() {
    final String? companyID = _selectedCompanyID;
    final Company? company = companyID == null
        ? null
        : _engine.pack.company(companyID);
    return Container(
      key: const ValueKey<String>('order-ticket'),
      decoration: BoxDecoration(
        color: _kTicketPaper,
        border: Border.all(color: kBrassGold, width: _ticketBorderWidth),
        borderRadius: BorderRadius.circular(6),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 20),
      child: company == null
          ? Text(
              'Select a company on the board.',
              style: brandSerif(fontSize: 16, color: kInkBrown),
            )
          : _ticketBody(company),
    );
  }

  Widget _ticketBody(Company company) {
    final PricePoint? point = _visiblePoint(company.id);
    final int held = _engine.firmPortfolio.sharesOf(company.id);
    final bool tradable = company.isTradable(on: _today);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Semantics(
          header: true,
          child: Text(
            'Order Ticket',
            textAlign: TextAlign.center,
            style: brandSerif(
              fontSize: 25,
              color: kBrandNavy,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const SizedBox(height: 10),
        Container(height: 1, color: kBrassGold.withValues(alpha: 0.8)),
        const SizedBox(height: 16),
        _TicketLine(
          label: 'Stock',
          value: company.eraAbbreviation == null
              ? company.name
              : '${company.name} (${company.eraAbbreviation})',
        ),
        _TicketLine(
          label: 'Price',
          value: point == null
              ? 'No Price Recorded'
              : point.closeEighths.displayString,
        ),
        _TicketLine(label: 'Shares Held', value: '$held'),
        const SizedBox(height: 12),
        Center(
          child: DeskPlaque(
            key: const ValueKey<String>('ticket-company-detail'),
            label: 'Company Detail',
            semanticsLabel: 'Company Detail — ${company.name}',
            width: 250,
            height: 46,
            fontSize: 15.5,
            onPressed: () {
              _openCompanyDetail(company.id);
            },
          ),
        ),
        if (point == null)
          Text(
            'No price is recorded for this company yet. It cannot be '
            'traded until a price stands on the board.',
            style: brandSerif(fontSize: 15.5, color: kInkBrown, height: 1.45),
          )
        else if (!tradable)
          Text(
            _today < company.listingDate
                ? 'This company begins trading on '
                      '${formatFullDate(company.listingDate)}.'
                : 'This company left the market on '
                      '${formatFullDate(company.delisting!.date)}.',
            style: brandSerif(fontSize: 15.5, color: kInkBrown, height: 1.45),
          )
        else ...<Widget>[
          _buildStepper(),
          const SizedBox(height: 18),
          _buildFigures(point),
          const SizedBox(height: 18),
          _buildOrderButtons(company, held),
        ],
        // The offering standing of the name, beside the gate
        // words above (Decision 239, the second seat): stated
        // where an offering of this name stands announced, in
        // the same words the desk states it from.
        if (_offeringLine(company) != null) ...<Widget>[
          const SizedBox(height: 12),
          Text(
            _offeringLine(company)!,
            style: brandSerif(fontSize: 15.5, color: kInkBrown, height: 1.45),
          ),
        ],
        if (_tradeMessage != null) ...<Widget>[
          const SizedBox(height: 16),
          Container(height: 1, color: kBrassGold.withValues(alpha: 0.8)),
          const SizedBox(height: 12),
          // The trade's outcome is a live region (Decision
          // 106): a screen reader hears the fill or the
          // rejection as it lands, as the tutorial's plaques
          // already speak.
          Semantics(
            liveRegion: true,
            child: Text(
              _tradeMessage!,
              style: brandSerif(fontSize: 15.5, color: kInkBrown, height: 1.45),
            ),
          ),
        ],
      ],
    );
  }

  /// The quantity control: one minus, the quantity field, one
  /// plus. (The approved drawing carries two minus buttons; that
  /// is its known flaw, and the build does not follow it.) The
  /// quantity between the buttons is a field as well as a step
  /// target — the player may type the number or step to it, and
  /// both routes move the one quantity the ticket's figures read.
  /// The field carries no box of its own; the house focus rule
  /// underlines it only while it holds the focus.
  Widget _buildStepper() {
    return Row(
      children: <Widget>[
        SizedBox(
          width: 118,
          child: Text(
            'Quantity',
            style: brandSerif(
              fontSize: 12.5,
              color: kInkBrown.withValues(alpha: 0.75),
              fontWeight: FontWeight.w600,
              letterSpacing: 2,
            ),
          ),
        ),
        _StepperButton(
          glyph: '–',
          semanticsLabel: 'One Fewer Share',
          onPressed: _quantity > 1
              ? () {
                  _changeQuantity(-1);
                }
              : null,
        ),
        SizedBox(
          width: 64,
          child: Semantics(
            label: 'Quantity in Shares',
            child: TextField(
              key: const ValueKey<String>('order-quantity'),
              controller: _quantityController,
              focusNode: _quantityFocusNode,
              keyboardType: TextInputType.number,
              inputFormatters: <TextInputFormatter>[
                FilteringTextInputFormatter.digitsOnly,
              ],
              textAlign: TextAlign.center,
              cursorColor: kInkBrown,
              style: brandSerif(
                fontSize: 22,
                color: kInkBrown,
                fontWeight: FontWeight.w600,
              ),
              decoration: InputDecoration(
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                // The field's focus mark is the house focus
                // style itself (Decision 106): the era green at
                // 2.5px, as the founding fields carry it.
                focusedBorder: const UnderlineInputBorder(
                  borderSide: BorderSide(color: kEraGreen, width: 2.5),
                ),
                isCollapsed: true,
                contentPadding: EdgeInsets.zero,
              ),
              onChanged: _onQuantityChanged,
              onEditingComplete: _commitQuantity,
              onSubmitted: (String _) {
                _commitQuantity();
              },
            ),
          ),
        ),
        _StepperButton(
          glyph: '+',
          semanticsLabel: 'One More Share',
          onPressed: () {
            _changeQuantity(1);
          },
        ),
      ],
    );
  }

  /// The order's figures, computed by the engine's own order math:
  /// the point's settlement value for the quantity, and the
  /// commission the engine's schedule charges on the current date.
  Widget _buildFigures(PricePoint point) {
    final int tradeValue = point.closeEighths.settlementCents(
      shares: _quantity,
    );
    final int commission = houseCommissionCentsOn(
      schedule: _engine.commissions,
      house: _session.house,
      date: _today,
      priceEighths: point.closeEighths,
      shares: _quantity,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        _TicketLine(label: 'Shares', value: formatCents(tradeValue)),
        _TicketLine(label: 'Commission', value: formatCents(commission)),
        _TicketLine(
          label: 'Total Cost',
          value: formatCents(tradeValue + commission),
        ),
        _TicketLine(
          label: 'Sale Proceeds',
          value: formatCents(tradeValue - commission),
        ),
      ],
    );
  }

  Widget _buildOrderButtons(Company company, int held) {
    final bool canSell = held > 0 && _quantity <= held;
    return Row(
      children: <Widget>[
        Expanded(
          child: DeskPlaque(
            label: 'Buy',
            height: 52,
            fill: kEraGreen,
            ink: kPaperCream,
            onPressed: () {
              _execute(OrderSide.buy);
            },
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: DeskPlaque(
            label: 'Sell',
            height: 52,
            // The plaque carries a word, so its fill is the
            // deep rust of Decision 106, not the bright rust.
            fill: kEraDeepRust,
            ink: kPaperCream,
            onPressed: canSell
                ? () {
                    _execute(OrderSide.sell);
                  }
                : null,
          ),
        ),
      ],
    );
  }

  // -------------------------------------------------------------------------
  // The Options Desk (Decision 128): listed calls from
  // April 26, 1973, in the floor's own forms — the chosen
  // company of the board, a ticket of expiry, strike, and
  // whole contracts, and the firm's standing positions with
  // their own closings. The workings stand in
  // lib/options.dart; this is their surface. The two-layer
  // help rule stands here as it stands everywhere: the
  // help sentence on the surface itself, and the fuller
  // teaching in the assistant's tutorial at the unlock.
  // -------------------------------------------------------------------------

  /// The rate card (Decision 133): from May 1, 1975 the
  /// fixed schedule's minimums stand ended, and the house
  /// sets its own rate against the old schedule as its
  /// measure — the desk form the evidence supports (the
  /// Era 5 fixture research, Section 5.5). The standing
  /// reads as a percent of the schedule, stepped in fives
  /// inside the documented range: the discount floor at
  /// 40, where the deepest discount houses stand, and the
  /// full-service ceiling at 120, about a fifth above the
  /// schedule on small orders. The ends are TUNING, as
  /// Decision 133 records; the setting itself stands in
  /// the household and every commission the house charges
  /// reads it (lib/commission.dart). The two-layer help
  /// rule stands here as it stands everywhere: the help
  /// sentence on the surface itself.
  Widget _buildRateCard() {
    final HouseState? house = _session.house;
    final List<Widget> children = <Widget>[
      Semantics(
        header: true,
        child: Text(
          'The Rate Card',
          style: brandSerif(
            fontSize: 24,
            color: kBrandNavy,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      const SizedBox(height: 4),
      Text(
        'Since May Day the Exchange\u2019s fixed minimums '
        'stand ended, and this house names its own price. '
        'The rate stands as a share of the old schedule: '
        'at the schedule the house charges what it always '
        'charged; below it the house meets the discount '
        'houses on their own ground; above it, a fifth at '
        'the most, the house charges for full service. '
        'Every commission the house charges — its own '
        'orders, its clients\u2019 orders, and the Options '
        'Desk\u2019s — reads the rate standing here.',
        style: brandSerif(
          fontSize: 14,
          color: kInkBrown.withValues(alpha: 0.85),
          height: 1.45,
        ),
      ),
    ];
    if (house == null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      );
    }
    final int percent = house.commissionRatePercent;
    final TextStyle choiceStyle = brandSerif(
      fontSize: 13.5,
      color: kInkBrown.withValues(alpha: 0.8),
      fontWeight: FontWeight.w600,
      letterSpacing: 1.5,
    );
    children.addAll(<Widget>[
      const SizedBox(height: 12),
      Row(
        children: <Widget>[
          Text('Rate', style: choiceStyle),
          const SizedBox(width: 14),
          _StepperButton(
            glyph: '\u2212',
            semanticsLabel: 'Five percent lower',
            onPressed: percent > kCommissionRateFloorPercent
                ? () {
                    setState(() {
                      house.commissionRatePercent = percent - 5;
                    });
                    unawaited(_session.saveNow());
                  }
                : null,
          ),
          SizedBox(
            width: 92,
            child: Text(
              '$percent%',
              textAlign: TextAlign.center,
              style: brandSerif(fontSize: 18, color: kInkBrown),
            ),
          ),
          _StepperButton(
            glyph: '+',
            semanticsLabel: 'Five percent higher',
            onPressed: percent < kCommissionRateCeilingPercent
                ? () {
                    setState(() {
                      house.commissionRatePercent = percent + 5;
                    });
                    unawaited(_session.saveNow());
                  }
                : null,
          ),
          const SizedBox(width: 18),
          Expanded(
            child: Text(
              percent == 100
                  ? 'The old schedule\u2019s own rate.'
                  : percent < 100
                  ? 'Below the old schedule — the discount '
                        'houses\u2019 ground.'
                  : 'Above the old schedule — the '
                        'full-service stand.',
              style: brandSerif(fontSize: 15, color: kInkBrown),
            ),
          ),
        ],
      ),
    ]);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: children,
    );
  }

  /// Runs one working of the desk and states its ending on
  /// the desk's notice line, saving where anything moved.
  void _runOptionsWorking(OptionsTradeResult result) {
    if (result.done) {
      unawaited(_session.saveNow());
    }
    if (mounted) {
      setState(() {
        _optionsMessage = result.message;
      });
    }
  }

  Widget _buildOptionsDesk() {
    final HouseState? house = _session.house;
    final List<Widget> children = <Widget>[
      Semantics(
        header: true,
        child: Text(
          'Options Desk',
          style: brandSerif(
            fontSize: 24,
            color: kBrandNavy,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      const SizedBox(height: 4),
      Text(
        optionsDeskHelp(_today),
        style: brandSerif(
          fontSize: 14,
          color: kInkBrown.withValues(alpha: 0.85),
          height: 1.45,
        ),
      ),
    ];
    if (house == null) {
      children.addAll(<Widget>[
        const SizedBox(height: 10),
        Text(
          'The desk\u2019s book is not standing for this firm.',
          style: brandSerif(fontSize: 14, color: kInkBrown),
        ),
      ]);
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      );
    }
    final String? companyID = _selectedCompanyID;
    final Company? company =
        companyID == null ? null : _engine.pack.company(companyID);
    final PricePoint? point =
        companyID == null ? null : _visiblePoint(companyID);
    if (company != null && point != null && optionsCarriedOn(company, _today)) {
      children.addAll(_optionsTicket(house, company, point));
    } else if (company != null) {
      children.addAll(<Widget>[
        const SizedBox(height: 10),
        Text(
          'No listed contracts stand on ${company.name} on '
          'this morning. The Exchange lists calls on its '
          'record names only, as the record lists them, and '
          'only where the name stands in the market of the '
          'day.',
          style: brandSerif(fontSize: 14, color: kInkBrown, height: 1.45),
        ),
      ]);
    }
    if (_optionsMessage != null) {
      children.addAll(<Widget>[
        const SizedBox(height: 12),
        Text(
          _optionsMessage!,
          style: brandSerif(
            fontSize: 14.5,
            color: kBrandNavy,
            fontWeight: FontWeight.w600,
            height: 1.45,
          ),
        ),
      ]);
    }
    // Listed puts (Era 5, Decision 135): from June 3, 1977
    // the record stages the put list from a pilot of
    // twenty-five corporations whose names no source read
    // carries — so the desk states the standing, and names
    // no company, until a source names the pilot names.
    // The assistant's teaching of the put form stands in
    // the tutorial at the unlock, on the two-layer rule.
    if (optionsPutsStanding(_today)) {
      children.addAll(<Widget>[
        const SizedBox(height: 16),
        Text(
          'Listed Puts',
          style: brandSerif(
            fontSize: 18,
            color: kBrandNavy,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Listed puts stand in the record from June 3, '
          '1977, mirroring the call desk entire — buying, '
          'covered writing, uncovered writing, on the '
          'uniform margin Regulation T has carried since '
          'the year\u2019s first morning. The list itself '
          'stands staged from a pilot of twenty-five '
          'corporations, five allotted to each of five '
          'exchanges, and no source the desk can read names '
          'any of the twenty-five: the put side of this '
          'desk therefore names no company, and stands '
          'ready in its whole machinery, until a source '
          'names the pilot names.',
          style: brandSerif(
            fontSize: 14,
            color: kInkBrown,
            height: 1.45,
          ),
        ),
      ]);
    }
    // The pattern day trader fence's standing, printed
    // beside the desk's margin terms (Decision 187; Bug
    // Sweep M-6, Dec 19, 2026): the fence stands in the
    // record at its dated forms — the 2001 form from
    // September 28, 2001, the intraday margin standards
    // named from June 4, 2026 — and no desk mechanic
    // stands on it, as its own record states.
    if (_today.compareTo(kPatternDayTraderFenceFrom) >= 0) {
      children.addAll(<Widget>[
        const SizedBox(height: 16),
        Text(
          'The Margin Fence',
          style: brandSerif(
            fontSize: 18,
            color: kBrandNavy,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          patternDayTraderFenceStanding(_today),
          style: brandSerif(fontSize: 14, color: kInkBrown, height: 1.45),
        ),
      ]);
    }
    children.addAll(_optionsPositions(house));
    // The index desk (Decision 144): it stands on the floor
    // inside the Options Desk's own section from March 11,
    // 1983 — in Era 5's book, as ruled — settling against
    // the true series.
    if (indexOptionsDeskOpen(_today)) {
      children.addAll(_indexDeskSection(house));
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: children,
    );
  }

  /// The index desk's section (Decision 144): the standing
  /// statement, the ticket on the standing contracts, and
  /// the firm's index book. The ticket reads the true
  /// series; where no series stands for the run's century,
  /// the section states the standing and offers nothing.
  List<Widget> _indexDeskSection(HouseState house) {
    final List<Widget> children = <Widget>[
      const SizedBox(height: 22),
      Semantics(
        header: true,
        child: Text(
          'Index Desk',
          style: brandSerif(
            fontSize: 24,
            color: kBrandNavy,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      const SizedBox(height: 4),
      Text(
        indexDeskStandingLine(_today),
        style: brandSerif(
          fontSize: 14,
          color: kInkBrown.withValues(alpha: 0.85),
          height: 1.45,
        ),
      ),
    ];
    final IndexLevels? levels = _indexLevels;
    if (levels == null || !trueSeriesStands()) {
      if (_indexLevelsFailed) {
        children.addAll(<Widget>[
          const SizedBox(height: 10),
          Text(
            'The index series could not be read: the desk '
            'stands announced and unpriced, and exercise '
            'and closing stand unavailable until the '
            'series reads.',
            style: brandSerif(fontSize: 14, color: kInkBrown, height: 1.45),
          ),
        ]);
      }
      if (_indexMessage != null) {
        children.addAll(<Widget>[
          const SizedBox(height: 12),
          Text(
            _indexMessage!,
            style: brandSerif(
              fontSize: 14.5,
              color: kBrandNavy,
              fontWeight: FontWeight.w600,
              height: 1.45,
            ),
          ),
        ]);
      }
      children.addAll(_indexPositionsList(house));
      return children;
    }
    final IndexContractSpec spec = indexContractSpec(_indexSymbol) ?? kOexSpec;
    final IndexSeries? series = levels.series(spec.seriesID);
    final int? levelHundredths = series?.levelHundredthsForWeek(_today);
    if (series == null || levelHundredths == null) {
      children.addAll(<Widget>[
        const SizedBox(height: 10),
        Text(
          'The measure carries no level for this week: a '
          'week the series does not carry prices nothing, '
          'and the desk offers no contract on silence.',
          style: brandSerif(fontSize: 14, color: kInkBrown, height: 1.45),
        ),
      ]);
    } else {
      children.addAll(
        _indexTicket(house, spec, series, levelHundredths),
      );
    }
    if (_indexMessage != null) {
      children.addAll(<Widget>[
        const SizedBox(height: 12),
        Text(
          _indexMessage!,
          style: brandSerif(
            fontSize: 14.5,
            color: kBrandNavy,
            fontWeight: FontWeight.w600,
            height: 1.45,
          ),
        ),
      ]);
    }
    children.addAll(_indexPositionsList(house));
    return children;
  }

  /// The index ticket: the contract, the call or the put,
  /// the strike ladder at 5-point intervals, the expiries
  /// (the monthly form, and LEAPS from 1993), the modeled
  /// premium, and the buy and write plaques.
  List<Widget> _indexTicket(
    HouseState house,
    IndexContractSpec spec,
    IndexSeries series,
    int levelHundredths,
  ) {
    final TextStyle choiceStyle = brandSerif(
      fontSize: 13.5,
      color: kInkBrown.withValues(alpha: 0.8),
      fontWeight: FontWeight.w600,
      letterSpacing: 1.5,
    );
    final List<GameDate> expiries = indexExpiriesOn(_today);
    GameDate expiry = expiries.first;
    for (final GameDate standing in expiries) {
      if (_indexExpiryMonth != null &&
          standing.year == _indexExpiryMonth!.year &&
          standing.month == _indexExpiryMonth!.month) {
        expiry = standing;
      }
    }
    final List<int> ladder = indexStrikeLadder(levelHundredths);
    int strike = ladder[4];
    if (_indexStrikeHundredths != null &&
        ladder.contains(_indexStrikeHundredths)) {
      strike = _indexStrikeHundredths!;
    }
    final int perContract = indexPremiumCentsPerContract(
      spec: spec,
      series: series,
      isPut: _indexIsPut,
      strikeHundredths: strike,
      on: _today,
      expiryMonth: expiry,
    );
    return <Widget>[
      const SizedBox(height: 14),
      Text(
        spec.name,
        style: brandSerif(
          fontSize: 18,
          color: kBrandNavy,
          fontWeight: FontWeight.w600,
        ),
      ),
      const SizedBox(height: 4),
      Text(
        'One contract settles in cash on the difference '
        'between the settlement value and the strike, times '
        '\$100. The premium below is the desk\u2019s modeled '
        'premium for one contract, priced at this week\u2019s '
        'level of the true series; a purchase is paid in '
        'full, and a writing stands under escrow in place '
        'of cover.',
        style: brandSerif(
          fontSize: 13.5,
          color: kInkBrown.withValues(alpha: 0.8),
          height: 1.45,
        ),
      ),
      const SizedBox(height: 10),
      Text('CONTRACT', style: choiceStyle),
      const SizedBox(height: 6),
      Wrap(
        spacing: 10,
        runSpacing: 8,
        children: <Widget>[
          for (final IndexContractSpec standing in kIndexContractSpecs)
            if (indexContractStanding(standing, _today))
              DeskPlaque(
                label: standing.symbol,
                width: 120,
                height: 44,
                fill: standing.symbol == spec.symbol
                    ? kBrassGold
                    : kPaperCream,
                onPressed: () {
                  setState(() {
                    _indexSymbol = standing.symbol;
                  });
                },
              ),
          DeskPlaque(
            label: 'Call',
            width: 120,
            height: 44,
            fill: !_indexIsPut ? kBrassGold : kPaperCream,
            onPressed: () {
              setState(() {
                _indexIsPut = false;
              });
            },
          ),
          DeskPlaque(
            label: 'Put',
            width: 120,
            height: 44,
            fill: _indexIsPut ? kBrassGold : kPaperCream,
            onPressed: () {
              setState(() {
                _indexIsPut = true;
              });
            },
          ),
        ],
      ),
      const SizedBox(height: 10),
      Text('EXPIRY', style: choiceStyle),
      const SizedBox(height: 6),
      Wrap(
        spacing: 10,
        runSpacing: 8,
        children: <Widget>[
          for (final GameDate standing in expiries)
            DeskPlaque(
              label: '${kMonthNames[standing.month - 1]} ${standing.year}',
              width: 170,
              height: 44,
              fill: standing.year == expiry.year &&
                      standing.month == expiry.month
                  ? kBrassGold
                  : kPaperCream,
              onPressed: () {
                setState(() {
                  _indexExpiryMonth = standing;
                });
              },
            ),
        ],
      ),
      const SizedBox(height: 10),
      Text('STRIKE', style: choiceStyle),
      const SizedBox(height: 6),
      Wrap(
        spacing: 10,
        runSpacing: 8,
        children: <Widget>[
          for (final int standingStrike in ladder)
            DeskPlaque(
              label: '${standingStrike ~/ 100}',
              width: 120,
              height: 44,
              fill: standingStrike == strike ? kBrassGold : kPaperCream,
              onPressed: () {
                setState(() {
                  _indexStrikeHundredths = standingStrike;
                });
              },
            ),
        ],
      ),
      const SizedBox(height: 12),
      Row(
        children: <Widget>[
          Text('Contracts', style: choiceStyle),
          const SizedBox(width: 14),
          _StepperButton(
            glyph: '\u2212',
            semanticsLabel: 'One contract fewer',
            onPressed: _indexContracts > 1
                ? () {
                    setState(() {
                      _indexContracts -= 1;
                    });
                  }
                : null,
          ),
          SizedBox(
            width: 52,
            child: Text(
              '$_indexContracts',
              textAlign: TextAlign.center,
              style: brandSerif(fontSize: 18, color: kInkBrown),
            ),
          ),
          _StepperButton(
            glyph: '+',
            semanticsLabel: 'One contract more',
            onPressed: _indexContracts < kOptionsPositionLimitContracts
                ? () {
                    setState(() {
                      _indexContracts += 1;
                    });
                  }
                : null,
          ),
          const SizedBox(width: 18),
          Expanded(
            child: Text(
              'Premium ${formatCents(perContract)} a contract',
              style: brandSerif(fontSize: 15, color: kInkBrown),
            ),
          ),
        ],
      ),
      const SizedBox(height: 12),
      Row(
        children: <Widget>[
          Expanded(
            child: DeskPlaque(
              label: 'Buy',
              height: 52,
              fill: kEraGreen,
              ink: kPaperCream,
              onPressed: () {
                final IndexOptionsResult result = buyIndexOption(
                  engine: _engine,
                  positions: house.indexOptionsPositions,
                  levels: _indexLevels!,
                  spec: spec,
                  isPut: _indexIsPut,
                  strikeHundredths: strike,
                  expiryMonth: expiry,
                  contracts: _indexContracts,
                  today: _today,
                  ratePercent: house.commissionRatePercent,
                );
                setState(() {
                  _indexMessage = result.message;
                });
                if (result.done) {
                  unawaited(_session.saveNow());
                }
              },
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: DeskPlaque(
              label: 'Write',
              height: 52,
              onPressed: () {
                final IndexOptionsResult result = writeIndexOption(
                  engine: _engine,
                  positions: house.indexOptionsPositions,
                  levels: _indexLevels!,
                  spec: spec,
                  isPut: _indexIsPut,
                  strikeHundredths: strike,
                  expiryMonth: expiry,
                  contracts: _indexContracts,
                  today: _today,
                  ratePercent: house.commissionRatePercent,
                );
                setState(() {
                  _indexMessage = result.message;
                });
                if (result.done) {
                  unawaited(_session.saveNow());
                }
              },
            ),
          ),
        ],
      ),
    ];
  }

  /// The firm's index book: every standing contract, with
  /// its closing and — on an American contract — its early
  /// exercise standing.
  List<Widget> _indexPositionsList(HouseState house) {
    if (house.indexOptionsPositions.isEmpty) {
      return const <Widget>[];
    }
    final List<Widget> children = <Widget>[
      const SizedBox(height: 16),
      Text(
        'The Index Book',
        style: brandSerif(
          fontSize: 18,
          color: kBrandNavy,
          fontWeight: FontWeight.w600,
        ),
      ),
      const SizedBox(height: 6),
    ];
    for (final IndexOptionsPosition position in house.indexOptionsPositions) {
      final IndexContractSpec? spec = indexContractSpec(position.contractSymbol);
      children.add(
        Text(
          '${position.contracts} ${position.contractSymbol} '
          '${position.isPut ? 'put' : 'call'} contracts at the '
          'strike of ${position.strikeHundredths ~/ 100}, expiring '
          '${kMonthNames[position.expiryMonth - 1]} '
          '${position.expiryYear}: '
          '${position.isLong ? 'held' : 'written, its escrow standing at ${formatCents(position.escrowCents)}'}, '
          'premium ${formatCents(position.premiumCents)}.',
          style: brandSerif(fontSize: 14.5, color: kInkBrown, height: 1.5),
        ),
      );
      children.add(const SizedBox(height: 8));
      children.add(
        Wrap(
          spacing: 10,
          runSpacing: 8,
          children: <Widget>[
            if (_indexLevels != null)
              DeskPlaque(
                label: 'Close the Standing',
                width: 200,
                height: 44,
                onPressed: () {
                  final IndexOptionsResult result = closeIndexOption(
                    engine: _engine,
                    positions: house.indexOptionsPositions,
                    levels: _indexLevels!,
                    position: position,
                    today: _today,
                    ratePercent: house.commissionRatePercent,
                  );
                  setState(() {
                    _indexMessage = result.message;
                  });
                  if (result.done) {
                    unawaited(_session.saveNow());
                  }
                },
              ),
            if (position.isLong && spec != null && spec.americanExercise)
              DeskPlaque(
                label: 'Exercise Now',
                width: 170,
                height: 44,
                onPressed: _indexLevels == null
                    ? null
                    : () {
                        final IndexOptionsResult result = exerciseIndexOption(
                          engine: _engine,
                          positions: house.indexOptionsPositions,
                          levels: _indexLevels!,
                          position: position,
                          today: _today,
                        );
                        setState(() {
                          _indexMessage = result.message;
                        });
                        if (result.done) {
                          unawaited(_session.saveNow());
                        }
                      },
              ),
            if (position.isLong)
              DeskPlaque(
                label: position.exerciseByExceptionOff
                    ? 'Exception Stands Off'
                    : 'Exception Stands On',
                width: 210,
                height: 44,
                fill: position.exerciseByExceptionOff
                    ? kPaperCream
                    : kBrassGold,
                onPressed: () {
                  setState(() {
                    position.exerciseByExceptionOff =
                        !position.exerciseByExceptionOff;
                    _indexMessage = position.exerciseByExceptionOff
                        ? 'The contrary instruction stands on the '
                              'contract: the exception will not '
                              'exercise it.'
                        : 'The contrary instruction is lifted: the '
                              'exception stands on the contract '
                              'again.';
                  });
                  unawaited(_session.saveNow());
                },
              ),
          ],
        ),
      );
      children.add(const SizedBox(height: 10));
    }
    return children;
  }

  /// The exchange-traded funds' section (Decision 145): the
  /// record list in the desk's words, and the firm's own
  /// dealing in the priced funds — whole shares at the
  /// week's computed standing, under label.
  Widget _buildEtfSection(HouseState house) {
    final IndexLevels? levels = _indexLevels;
    final List<Widget> children = <Widget>[
      Semantics(
        header: true,
        child: Text(
          'Exchange-Traded Funds',
          style: brandSerif(
            fontSize: 24,
            color: kBrandNavy,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      const SizedBox(height: 4),
      Text(
        'The average, sold as a share: the record funds '
        'trade on an exchange in whole shares, priced under '
        'label from the measure each tracks, where a true '
        'series stands. A fund whose measure stands a named '
        'gap stands named and dated, and unpriced.',
        style: brandSerif(
          fontSize: 14,
          color: kInkBrown.withValues(alpha: 0.85),
          height: 1.45,
        ),
      ),
    ];
    if (levels == null) {
      children.addAll(<Widget>[
        const SizedBox(height: 10),
        Text(
          'The true series is not standing on this floor '
          'yet: the funds stand named, and no price stands.',
          style: brandSerif(fontSize: 14, color: kInkBrown, height: 1.45),
        ),
      ]);
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      );
    }
    for (final EtfRecord record in etfRecordsStanding(_today)) {
      final int? price = etfPriceCents(
        record: record,
        levels: levels,
        date: _today,
      );
      EtfPosition? standing;
      for (final EtfPosition position in house.etfPositions) {
        if (position.fundID == record.id) {
          standing = position;
        }
      }
      children.add(const SizedBox(height: 12));
      children.add(
        Text(
          etfStandingLine(record: record, levels: levels, date: _today) +
              (price != null
                  ? ' This week\u2019s computed standing stands at '
                        '${formatCents(price)} a share.'
                  : '') +
              (standing != null && !standing.isEmpty
                  ? ' The firm holds ${standing.shares} shares at '
                        '${formatCents(standing.costCents)} of cost.'
                  : ''),
          style: brandSerif(fontSize: 14.5, color: kInkBrown, height: 1.5),
        ),
      );
      if (price != null) {
        children.add(const SizedBox(height: 8));
        children.add(
          Wrap(
            spacing: 10,
            runSpacing: 8,
            children: <Widget>[
              DeskPlaque(
                label: 'Buy 10 ${record.symbol}',
                width: 190,
                height: 44,
                onPressed: () {
                  final int commission = etfCommissionCents(
                    schedule: _engine.commissions,
                    house: house,
                    date: _today,
                    priceCents: price,
                    shares: 10,
                  );
                  final EtfTradeResult result = buyEtfForFirm(
                    engine: _engine,
                    positions: house.etfPositions,
                    levels: levels,
                    record: record,
                    shares: 10,
                    commissionCents: commission,
                    today: _today,
                  );
                  setState(() {
                    _indexMessage = result.message;
                  });
                  if (result.done) {
                    unawaited(_session.saveNow());
                  }
                },
              ),
              if (standing != null && standing.shares >= 10)
                DeskPlaque(
                  label: 'Sell 10 ${record.symbol}',
                  width: 190,
                  height: 44,
                  onPressed: () {
                    final int commission = etfCommissionCents(
                      schedule: _engine.commissions,
                      house: house,
                      date: _today,
                      priceCents: price,
                      shares: 10,
                    );
                    final EtfTradeResult result = sellEtfForFirm(
                      engine: _engine,
                      positions: house.etfPositions,
                      levels: levels,
                      record: record,
                      shares: 10,
                      commissionCents: commission,
                      today: _today,
                    );
                    setState(() {
                      _indexMessage = result.message;
                    });
                    if (result.done) {
                      unawaited(_session.saveNow());
                    }
                  },
                ),
            ],
          ),
        );
      }
    }
    if (_indexMessage != null) {
      children.addAll(<Widget>[
        const SizedBox(height: 12),
        Text(
          _indexMessage!,
          style: brandSerif(
            fontSize: 14.5,
            color: kBrandNavy,
            fontWeight: FontWeight.w600,
            height: 1.45,
          ),
        ),
      ]);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: children,
    );
  }

  /// The desk's ticket for the board's chosen company: the
  /// standing expiries of the January cycle, the strike
  /// ladder bracketing the morning's price, the contract
  /// count, and the two plaques of the full era market —
  /// buy, and write.
  List<Widget> _optionsTicket(
    HouseState house,
    Company company,
    PricePoint point,
  ) {
    final double spotDollars = point.closeEighths.eighths / 8.0;
    final List<GameDate> expiries = optionsExpiriesOn(
      _today,
      companyKey: company.id,
    );
    if (expiries.isEmpty) {
      return const <Widget>[];
    }
    GameDate expiry = expiries.first;
    for (final GameDate standing in expiries) {
      if (_optionsExpiryMonth != null &&
          standing.year == _optionsExpiryMonth!.year &&
          standing.month == _optionsExpiryMonth!.month) {
        expiry = standing;
      }
    }
    final List<int> ladder = optionsStrikeLadderCents(
      spotDollars: spotDollars,
      on: _today,
    );
    int strike = ladder[ladder.length - 1];
    if (_optionsStrikeCents != null && ladder.contains(_optionsStrikeCents)) {
      strike = _optionsStrikeCents!;
    }
    final double volatility = optionsVolatilityFor(
      _engine.pack.seriesFor(company.id),
      _today,
    );
    final int perContract = optionsCallPremiumCentsPerContract(
      spotDollars: spotDollars,
      strikeCents: strike,
      on: _today,
      expiryMonth: expiry,
      volatility: volatility,
    );
    final TextStyle choiceStyle = brandSerif(
      fontSize: 13.5,
      color: kInkBrown.withValues(alpha: 0.8),
      fontWeight: FontWeight.w600,
      letterSpacing: 1.5,
    );
    return <Widget>[
      const SizedBox(height: 14),
      Text(
        'Listed Calls on ${company.name}',
        style: brandSerif(
          fontSize: 18,
          color: kBrandNavy,
          fontWeight: FontWeight.w600,
        ),
      ),
      const SizedBox(height: 4),
      Text(
        'One contract calls for 100 shares. The premium '
        'below is the desk\u2019s modeled premium for one '
        'contract, priced at this morning\u2019s step; a '
        'purchase is paid in full, and a held contract '
        'carries no loan value.',
        style: brandSerif(
          fontSize: 13.5,
          color: kInkBrown.withValues(alpha: 0.8),
          height: 1.45,
        ),
      ),
      const SizedBox(height: 10),
      Text('EXPIRY', style: choiceStyle),
      const SizedBox(height: 6),
      Wrap(
        spacing: 10,
        runSpacing: 8,
        children: <Widget>[
          for (final GameDate standing in expiries)
            DeskPlaque(
              label:
                  '${kMonthNames[standing.month - 1]} ${standing.year}',
              width: 170,
              height: 44,
              fill: standing.year == expiry.year &&
                      standing.month == expiry.month
                  ? kBrassGold
                  : kPaperCream,
              onPressed: () {
                setState(() {
                  _optionsExpiryMonth = standing;
                });
              },
            ),
        ],
      ),
      const SizedBox(height: 10),
      Text('STRIKE', style: choiceStyle),
      const SizedBox(height: 6),
      Wrap(
        spacing: 10,
        runSpacing: 8,
        children: <Widget>[
          for (final int standingStrike in ladder)
            DeskPlaque(
              label: formatCents(standingStrike),
              width: 120,
              height: 44,
              fill: standingStrike == strike ? kBrassGold : kPaperCream,
              onPressed: () {
                setState(() {
                  _optionsStrikeCents = standingStrike;
                });
              },
            ),
        ],
      ),
      const SizedBox(height: 12),
      Row(
        children: <Widget>[
          Text('Contracts', style: choiceStyle),
          const SizedBox(width: 14),
          _StepperButton(
            glyph: '\u2212',
            semanticsLabel: 'One contract fewer',
            onPressed: _optionsContracts > 1
                ? () {
                    setState(() {
                      _optionsContracts -= 1;
                    });
                  }
                : null,
          ),
          SizedBox(
            width: 52,
            child: Text(
              '$_optionsContracts',
              textAlign: TextAlign.center,
              style: brandSerif(fontSize: 18, color: kInkBrown),
            ),
          ),
          _StepperButton(
            glyph: '+',
            semanticsLabel: 'One contract more',
            onPressed: _optionsContracts < kOptionsPositionLimitContracts
                ? () {
                    setState(() {
                      _optionsContracts += 1;
                    });
                  }
                : null,
          ),
          const SizedBox(width: 18),
          Expanded(
            child: Text(
              'Premium ${formatCents(perContract)} a contract',
              style: brandSerif(fontSize: 15, color: kInkBrown),
            ),
          ),
        ],
      ),
      const SizedBox(height: 12),
      Row(
        children: <Widget>[
          Expanded(
            child: DeskPlaque(
              label: 'Buy Call',
              height: 52,
              fill: kEraGreen,
              ink: kPaperCream,
              onPressed: () {
                _runOptionsWorking(
                  optionsBuyCall(
                    engine: _engine,
                    positions: house.optionsPositions,
                    companyID: company.id,
                    strikeCents: strike,
                    expiryMonth: expiry,
                    contracts: _optionsContracts,
                    today: _today,
                    ratePercent: house.commissionRatePercent,
                  ),
                );
              },
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: DeskPlaque(
              label: 'Write Call',
              height: 52,
              fill: kEraDeepRust,
              ink: kPaperCream,
              onPressed: () {
                _runOptionsWorking(
                  optionsWriteCall(
                    engine: _engine,
                    positions: house.optionsPositions,
                    companyID: company.id,
                    strikeCents: strike,
                    expiryMonth: expiry,
                    contracts: _optionsContracts,
                    today: _today,
                    ratePercent: house.commissionRatePercent,
                  ),
                );
              },
            ),
          ),
        ],
      ),
    ];
  }

  /// The firm's standing contracts, each with its closing
  /// in the desk's own forms: a held contract sells to
  /// close or exercises; a written contract is bought back
  /// to close. A contract past its last trading day stands
  /// here only until the next step settles it — exercise is
  /// the holder's act, and it closes with the trading day.
  List<Widget> _optionsPositions(HouseState house) {
    if (house.optionsPositions.isEmpty) {
      return <Widget>[
        const SizedBox(height: 14),
        Text(
          'The firm holds no contracts, and has none '
          'written.',
          style: brandSerif(fontSize: 14, color: kInkBrown),
        ),
      ];
    }
    final List<Widget> rows = <Widget>[
      const SizedBox(height: 16),
      Text(
        'Standing Contracts',
        style: brandSerif(
          fontSize: 18,
          color: kBrandNavy,
          fontWeight: FontWeight.w600,
        ),
      ),
    ];
    for (final OptionsPosition position in house.optionsPositions) {
      final String name =
          _engine.pack.company(position.companyID)?.name ??
              position.companyID;
      final int? mark = optionsPositionMarkCents(
        engine: _engine,
        position: position,
        today: _today,
      );
      final String sideWords = position.isLong
          ? 'holds'
          : position.covered
              ? 'has written, covered,'
              : 'has written, uncovered,';
      final String kindWords = position.isPut ? 'put ' : 'call ';
      rows.addAll(<Widget>[
        const SizedBox(height: 10),
        Text(
          'The firm $sideWords ${position.contracts} '
          '$kindWords'
          'contract${position.contracts == 1 ? '' : 's'} on '
          '$name at a strike of '
          '${formatCents(position.strikeCents)}, expiring '
          '${kMonthNames[position.expiryMonth - 1]} '
          '${position.expiryYear} — last trading day '
          '${formatFullDate(position.lastTradingDay)}'
          '${mark == null ? '' : '; standing mark ${formatCents(mark)}'}'
          '${position.marginHeldCents > 0 ? '; margin held ${formatCents(position.marginHeldCents)}' : ''}.',
          style: brandSerif(fontSize: 14.5, color: kInkBrown, height: 1.45),
        ),
        const SizedBox(height: 6),
        Wrap(
          spacing: 10,
          runSpacing: 8,
          children: <Widget>[
            if (position.isLong) ...<Widget>[
              DeskPlaque(
                label: 'Sell to Close',
                width: 190,
                height: 44,
                onPressed: () {
                  _runOptionsWorking(
                    optionsSellToClose(
                      engine: _engine,
                      positions: house.optionsPositions,
                      position: position,
                      today: _today,
                      ratePercent: house.commissionRatePercent,
                    ),
                  );
                },
              ),
              DeskPlaque(
                label: 'Exercise',
                width: 190,
                height: 44,
                onPressed:
                    _today.compareTo(position.lastTradingDay) <= 0
                        ? () {
                            _runOptionsWorking(
                              optionsExercise(
                                engine: _engine,
                                positions: house.optionsPositions,
                                position: position,
                                today: _today,
                              ),
                            );
                          }
                        : null,
              ),
              // Exercise by Exception (Era 5): the holder's
              // contrary instruction, standing on the
              // position at the desk — shown where the
              // contract's expiry stands under the exception.
              if (position.lastTradingDay.compareTo(
                    kOptionsExerciseByExceptionFrom,
                  ) >=
                  0)
                DeskPlaque(
                  label: position.exerciseByExceptionOff
                      ? 'Let the Exception Stand'
                      : 'Instruct Against the Exception',
                  width: 260,
                  height: 44,
                  onPressed: () {
                    setState(() {
                      position.exerciseByExceptionOff =
                          !position.exerciseByExceptionOff;
                      _optionsMessage = position.exerciseByExceptionOff
                          ? 'The contrary instruction stands on '
                              'the contract: at its expiry it '
                              'lapses, in the money or out, '
                              'unless the firm exercises it in '
                              'time.'
                          : 'The contrary instruction is '
                              'withdrawn: the exception stands '
                              'on the contract at its expiry.';
                    });
                    unawaited(_session.saveNow());
                  },
                ),
            ] else
              DeskPlaque(
                label: 'Buy to Close',
                width: 190,
                height: 44,
                onPressed: () {
                  _runOptionsWorking(
                    optionsBuyToClose(
                      engine: _engine,
                      positions: house.optionsPositions,
                      position: position,
                      today: _today,
                      ratePercent: house.commissionRatePercent,
                    ),
                  );
                },
              ),
          ],
        ),
      ]);
    }
    return rows;
  }
}

/// One round step of the quantity stepper.
class _StepperButton extends StatelessWidget {
  const _StepperButton({
    required this.glyph,
    required this.semanticsLabel,
    required this.onPressed,
  });

  final String glyph;
  final String semanticsLabel;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      enabled: onPressed != null,
      label: semanticsLabel,
      onTap: onPressed,
      child: ExcludeSemantics(
        child: SizedBox(
          width: 46,
          height: 46,
          child: ElevatedButton(
            onPressed: onPressed,
            style: housePlaqueStyle(
              backgroundColor: kPaperCream,
              foregroundColor: kInkBrown,
              disabledBackgroundColor: kPaperCream.withValues(alpha: 0.4),
              disabledForegroundColor: kInkBrown.withValues(alpha: 0.4),
              restingSide: const BorderSide(color: kBrassGold, width: 2),
              borderRadius: 23,
              padding: EdgeInsets.zero,
              textStyle: brandSerif(fontSize: 24),
            ),
            child: Text(glyph),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Your Portfolio.
// ---------------------------------------------------------------------------

/// The holdings grid columns a press on the header can sort by.
/// The Action column is not among them: it carries a control,
/// not a figure, and a control column does not sort.
enum _PortfolioColumn {
  company,
  shares,
  pricePaid,
  currentPrice,
  totalValue,
  gainOrLoss,
}

class PortfolioPage extends StatefulWidget {
  const PortfolioPage({super.key, required this.session, this.tour});

  /// The open firm's session: the engine the portfolio reads, and
  /// the saving that stands behind it (lib/saves.dart).
  final FirmSession session;

  /// The firm's assistant tour, where one stands (lib/tutorial.dart):
  /// the assistant's plaque stands above the holdings while the
  /// walk's portfolio step is current, and the page's Trade route
  /// hands the tour to the floor it opens, as the office does.
  final AssistantTour? tour;

  GameEngine get engine => session.engine;

  @override
  State<PortfolioPage> createState() => _PortfolioPageState();
}

class _PortfolioPageState extends State<PortfolioPage> {
  GameEngine get _engine => widget.engine;
  FirmSession get _session => widget.session;
  GameDate get _today => _engine.clock.currentDate;

  /// The grid standing sort: the column carrying it, or null
  /// while the grid stands in its resting order — the company
  /// name order the grid has always shown. As on the board, the
  /// sort is view state of this page alone: written nowhere, and
  /// a fresh arrival always meets the resting order.
  _PortfolioColumn? _sortColumn;
  _SortDirection _sortDirection = _SortDirection.ascending;

  @override
  void initState() {
    super.initState();
    // Trades made from this page's Trade route save under the
    // floor; a failure there is stated here on return only if the
    // floor has not already stated it — the floor sets its own
    // listener while it stands, and this one serves the portfolio
    // itself.
    _session.onSaveError = (String message) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(message)));
      }
    };
  }

  String _companyName(String companyID) {
    return _engine.pack.company(companyID)?.name ?? companyID;
  }

  /// Opens the Company Detail page (lib/company.dart) for one
  /// holding: the row's company name is this door, beside the
  /// Trade plaque that stays the row's trading route.
  void _openCompanyDetail(String companyID) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (BuildContext pageContext) {
          return CompanyDetailPage(session: _session, companyID: companyID);
        },
      ),
    );
  }

  /// A press on a grid column header: the board discipline,
  /// carried here whole — a first press sorts ascending, a press
  /// on the standing column reverses it.
  void _pressPortfolioColumn(_PortfolioColumn column) {
    setState(() {
      if (_sortColumn == column) {
        _sortDirection = _sortDirection == _SortDirection.ascending
            ? _SortDirection.descending
            : _SortDirection.ascending;
      } else {
        _sortColumn = column;
        _sortDirection = _SortDirection.ascending;
      }
    });
  }

  /// The figures a holding row prints and sorts by, computed the
  /// one way in the one place: the visible point, the value of
  /// the holding at that point, and the gain against the cost of
  /// the book. An unpriced holding carries no value and no gain:
  /// nulls, which the sink rule reads.
  ({PricePoint? point, int? valueCents, int? gainCents}) _figuresFor(
    Position position,
  ) {
    // The visible point reads the printed tape (tapePriceOf),
    // as the floor and the board read it: on a late-tape day
    // of October 1929 the row stands at the last printed
    // price, never the day's own close (Bug Sweep M-5,
    // Dec 19, 2026).
    final PricePoint? point = tapePriceOf(
      engine: _engine,
      companyID: position.companyID,
      house: _session.house,
    );
    final int? valueCents = point?.closeEighths.settlementCents(
      shares: position.shares,
    );
    final int? gainCents = valueCents == null
        ? null
        : valueCents - position.totalCostCents;
    return (point: point, valueCents: valueCents, gainCents: gainCents);
  }

  /// The holdings in the order they stand: the resting name
  /// order, or the standing sort laid over it. The sort reads
  /// the same figures the rows print, so the order a column
  /// gives is always the order its figures stand in.
  List<Position> _standingOrder(List<Position> positions) {
    positions.sort((Position a, Position b) {
      return _companyName(a.companyID).compareTo(_companyName(b.companyID));
    });
    final _PortfolioColumn? column = _sortColumn;
    if (column == null) {
      return positions;
    }
    switch (column) {
      case _PortfolioColumn.company:
        return _stableSort(positions, (Position a, Position b) {
          final int result = _companyName(a.companyID)
              .compareTo(_companyName(b.companyID));
          return _sortDirection == _SortDirection.ascending ? result : -result;
        });
      case _PortfolioColumn.shares:
        return _stableSort(positions, (Position a, Position b) {
          return _compareFigures(a.shares, b.shares, _sortDirection);
        });
      case _PortfolioColumn.pricePaid:
        return _stableSort(positions, (Position a, Position b) {
          return _compareFigures(
            a.averageCostCentsPerShare,
            b.averageCostCentsPerShare,
            _sortDirection,
          );
        });
      case _PortfolioColumn.currentPrice:
        return _stableSort(positions, (Position a, Position b) {
          return _compareFigures(
            _figuresFor(a).point?.closeEighths.eighths,
            _figuresFor(b).point?.closeEighths.eighths,
            _sortDirection,
          );
        });
      case _PortfolioColumn.totalValue:
        return _stableSort(positions, (Position a, Position b) {
          return _compareFigures(
            _figuresFor(a).valueCents,
            _figuresFor(b).valueCents,
            _sortDirection,
          );
        });
      case _PortfolioColumn.gainOrLoss:
        return _stableSort(positions, (Position a, Position b) {
          return _compareFigures(
            _figuresFor(a).gainCents,
            _figuresFor(b).gainCents,
            _sortDirection,
          );
        });
    }
  }

  Future<void> _trade(String companyID) async {
    widget.tour?.noteFloorOpened();
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (BuildContext context) {
          return TradingFloorPage(
            session: _session,
            initialCompanyID: companyID,
            tour: widget.tour,
          );
        },
      ),
    );
    if (mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final Portfolio portfolio = _engine.firmPortfolio;
    final List<Position> positions = _standingOrder(
      portfolio.positions.values.toList(),
    );
    return Scaffold(
      backgroundColor: kPaperCream,
      appBar: AppBar(
        backgroundColor: kBrandNavy,
        foregroundColor: kBrassGold,
        title: Text(
          'Your Portfolio',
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
              constraints: const BoxConstraints(maxWidth: 920),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 24,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Text(
                      'In-Game Date • ${formatMonthYear(_today)}',
                      textAlign: TextAlign.center,
                      style: brandSerif(
                        fontSize: 14,
                        color: kInkBrown.withValues(alpha: 0.8),
                        letterSpacing: 2.5,
                      ),
                    ),
                    const SizedBox(height: 16),
                    // The first layer of the two-layer rule
                    // (Decision 107), stood here by the 0.16.x
                    // audit (Decision 251): the sentence the page
                    // owed, in the standing widget.
                    const InMomentHelpLine(
                      'Your holdings stand here at their standing '
                      'prices. A company name opens its page, and '
                      'the Trade plaque beside it opens the ticket.',
                    ),
                    const SizedBox(height: 12),
                    _FigureBand(
                      figures: <({String label, String value})>[
                        (
                          label: 'Cash on Hand',
                          value: formatCents(portfolio.cashCents),
                        ),
                        (
                          label: 'Total Holdings Value',
                          value: formatCents(
                            portfolio.marketValueCents(
                              pack: _engine.pack,
                              asOf: _today,
                            ),
                          ),
                        ),
                        (
                          label: 'Firm Net Worth',
                          value: formatCents(
                            portfolio.netWorthCents(
                              pack: _engine.pack,
                              asOf: _today,
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (portfolio.dividendIncomeCents > 0) ...<Widget>[
                      const SizedBox(height: 12),
                      // The covered concept in the line stands as
                      // its dotted encyclopedia link (Decision
                      // 246: the links at Decision 64(b)'s
                      // widest, the portfolio among the screens).
                      Wrap(
                        alignment: WrapAlignment.center,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: <Widget>[
                          EncyclopediaLink(
                            term: 'Dividend',
                            date: _today,
                            fontSize: 15,
                          ),
                          Text(
                            ' Income Received to Date: '
                            '${formatCents(portfolio.dividendIncomeCents)}',
                            style: brandSerif(fontSize: 15, color: kInkBrown),
                          ),
                        ],
                      ),
                    ],
                    const SizedBox(height: 18),
                    AdvanceControl(
                      session: _session,
                      paperBackLabel: 'Back to Your Portfolio',
                      onChanged: () {
                        // A step taken here moved the firm's
                        // standing: the band, the date line, and
                        // the holdings read the engine again.
                        if (mounted) {
                          setState(() {});
                        }
                      },
                    ),
                    if (widget.tour != null)
                      AssistantPlaque(
                        tour: widget.tour!,
                        placement: TourPlacement.portfolio,
                      ),
                    const SizedBox(height: 24),
                    Semantics(
                      header: true,
                      child: Text(
                        positions.length == 1
                            ? 'Holdings — 1 Position'
                            : 'Holdings — ${positions.length} Positions',
                        style: brandSerif(
                          fontSize: 22,
                          color: kBrandNavy,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (positions.isEmpty)
                      Text(
                        'The firm holds no shares yet. Companies bought '
                        'on the Trading Floor will stand here.',
                        style: brandSerif(
                          fontSize: 16,
                          color: kInkBrown,
                          height: 1.5,
                        ),
                      )
                    else
                      _buildHoldingsTable(positions),
                    const SizedBox(height: 28),
                    Center(
                      child: DeskPlaque(
                        label: 'Back to Office',
                        width: 300,
                        onPressed: () {
                          Navigator.of(context).pop();
                        },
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

  /// The holdings grid under the standing table rules: one border
  /// weight on every side of every column — which carries the
  /// vertical border between Company and Shares and the border
  /// before Action — plain one-line headers, and uniform row
  /// heights with long names wrapping onto two lines inside them.
  /// On a narrow window the grid scrolls sideways at its ruled
  /// minimum width rather than crushing its columns.
  Widget _buildHoldingsTable(List<Position> positions) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final Widget table = SizedBox(
          width: 860,
          child: Container(
            decoration: const BoxDecoration(
              border: Border(
                top: BorderSide(color: _kTableLine, width: 1),
                left: BorderSide(color: _kTableLine, width: 1),
                right: BorderSide(color: _kTableLine, width: 1),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                _tableRow(
                  isHeader: true,
                  cells: <Widget>[
                    _sortHeaderCell(
                      _PortfolioColumn.company,
                      'Company',
                      TextAlign.left,
                    ),
                    _sortHeaderCell(
                      _PortfolioColumn.shares,
                      'Shares',
                      TextAlign.center,
                    ),
                    _sortHeaderCell(
                      _PortfolioColumn.pricePaid,
                      'Price Paid',
                      TextAlign.right,
                    ),
                    _sortHeaderCell(
                      _PortfolioColumn.currentPrice,
                      'Current Price',
                      TextAlign.right,
                    ),
                    _sortHeaderCell(
                      _PortfolioColumn.totalValue,
                      'Total Value',
                      TextAlign.right,
                    ),
                    _sortHeaderCell(
                      _PortfolioColumn.gainOrLoss,
                      'Gain or Loss',
                      TextAlign.right,
                    ),
                    _headerCell('Action', TextAlign.center),
                  ],
                ),
                for (final Position position in positions)
                  _positionRow(position),
              ],
            ),
          ),
        );
        if (constraints.maxWidth >= 860) {
          return table;
        }
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: table,
        );
      },
    );
  }

  static const List<int> _columnFlexes = <int>[4, 1, 2, 2, 2, 2, 2];

  Widget _tableRow({required bool isHeader, required List<Widget> cells}) {
    return Container(
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: _kTableLine, width: 1)),
      ),
      child: Row(
        children: <Widget>[
          for (int i = 0; i < cells.length; i++)
            Expanded(
              flex: _columnFlexes[i],
              child: Container(
                height: isHeader ? 42 : 56,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                decoration: BoxDecoration(
                  border: i < cells.length - 1
                      ? const Border(
                          right: BorderSide(color: _kTableLine, width: 1),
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

  Widget _headerCell(String label, TextAlign align) {
    return Align(
      alignment: align == TextAlign.left
          ? Alignment.centerLeft
          : (align == TextAlign.center
                ? Alignment.center
                : Alignment.centerRight),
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

  /// A sortable header cell of the grid: the plain header cell,
  /// made a working sort control in the same style and the same
  /// alignment, under the board discipline — the shared
  /// _SortHeader carries the arrow and the spoken sort state.
  /// The cell around it is the standing one: same height, same
  /// padding, same border, so the grid geometry never moves.
  Widget _sortHeaderCell(
    _PortfolioColumn column,
    String label,
    TextAlign align,
  ) {
    final String keyName = switch (column) {
      _PortfolioColumn.company => 'company',
      _PortfolioColumn.shares => 'shares',
      _PortfolioColumn.pricePaid => 'price-paid',
      _PortfolioColumn.currentPrice => 'current-price',
      _PortfolioColumn.totalValue => 'total-value',
      _PortfolioColumn.gainOrLoss => 'gain-or-loss',
    };
    return _SortHeader(
      key: ValueKey<String>('portfolio-sort-$keyName'),
      label: label,
      alignment: align == TextAlign.left
          ? Alignment.centerLeft
          : (align == TextAlign.center
                ? Alignment.center
                : Alignment.centerRight),
      style: brandSerif(
        fontSize: 13,
        color: kInkBrown.withValues(alpha: 0.75),
        fontWeight: FontWeight.w600,
        letterSpacing: 1.5,
      ),
      sorted: _sortColumn == column ? _sortDirection : null,
      onPressed: () {
        _pressPortfolioColumn(column);
      },
    );
  }

  Widget _bodyCell(String text, TextAlign align, {Color? color}) {
    return Align(
      alignment: align == TextAlign.left
          ? Alignment.centerLeft
          : (align == TextAlign.center
                ? Alignment.center
                : Alignment.centerRight),
      child: Text(
        text,
        style: brandSerif(fontSize: 15.5, color: color ?? kInkBrown),
      ),
    );
  }

  Widget _positionRow(Position position) {
    final String name = _companyName(position.companyID);
    final ({PricePoint? point, int? valueCents, int? gainCents}) figures =
        _figuresFor(position);
    final PricePoint? point = figures.point;
    final int? valueCents = figures.valueCents;
    final int? gainCents = figures.gainCents;
    return _tableRow(
      isHeader: false,
      cells: <Widget>[
        Align(
          alignment: Alignment.centerLeft,
          child: Semantics(
            button: true,
            label: '$name — open the company page',
            onTap: () {
              _openCompanyDetail(position.companyID);
            },
            child: ExcludeSemantics(
              child: TextButton(
                onPressed: () {
                  _openCompanyDetail(position.companyID);
                },
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 4,
                    vertical: 4,
                  ),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  alignment: Alignment.centerLeft,
                  foregroundColor: kInkBrown,
                  textStyle: brandSerif(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                child: Text(name, maxLines: 2),
              ),
            ),
          ),
        ),
        _bodyCell('${position.shares}', TextAlign.center),
        _bodyCell(
          formatCents(position.averageCostCentsPerShare),
          TextAlign.right,
        ),
        _bodyCell(
          point == null ? 'Unpriced' : point.closeEighths.displayString,
          TextAlign.right,
        ),
        _bodyCell(
          valueCents == null ? '—' : formatCents(valueCents),
          TextAlign.right,
        ),
        _bodyCell(
          gainCents == null
              ? '—'
              : (gainCents > 0
                    ? '+${formatCents(gainCents)}'
                    : formatCents(gainCents)),
          TextAlign.right,
          color: gainCents == null
              ? kInkBrown
              : (gainCents > 0
                    ? kEraGreen
                    : (gainCents < 0 ? kEraDeepRust : kInkBrown)),
        ),
        Center(
          child: DeskPlaque(
            label: 'Trade',
            semanticsLabel: 'Trade $name',
            height: 36,
            fontSize: 14.5,
            onPressed: () {
              _trade(position.companyID);
            },
          ),
        ),
      ],
    );
  }
}
