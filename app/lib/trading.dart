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
// clock through GameEngine.step, the pace through
// GameEngine.setGranularity. The pages keep no bookkeeping of their
// own — only the ticket's chosen quantity, the board's selected
// company, and the latest step's report lines, which are interface
// state, not game state. Prices speak the engine's PriceEighths in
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

import 'dart:async';

import 'package:flutter/services.dart'
    show FilteringTextInputFormatter, TextInputFormatter;
import 'package:material_ui/material_ui.dart';
import 'package:stocks_dynasty_engine/stocks_dynasty_engine.dart';

import 'brand.dart';
import 'founding.dart';
import 'saves.dart';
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

// ---------------------------------------------------------------------------
// Desk plaques, in the founding pages' established style: cream paper,
// brass frame, dark serif text. The chosen option fills deep green
// with a brass check dot — selection carried by fill, border, and
// the dot together, never by color alone. These mirror the founding
// file's private plaques because Dart privacy is per library; the
// styling is the one house style, not a parallel one.
// ---------------------------------------------------------------------------

/// A plain action plaque, with the fill and ink open so the order
/// ticket's Buy and Sell can carry their era colors.
class _DeskPlaque extends StatelessWidget {
  const _DeskPlaque({
    super.key,
    required this.label,
    required this.onPressed,
    this.semanticsLabel,
    this.width,
    this.height = 48,
    this.fontSize = 17,
    this.fill = kPaperCream,
    this.ink = kInkBrown,
  });

  final String label;
  final VoidCallback? onPressed;
  final String? semanticsLabel;
  final double? width;
  final double height;
  final double fontSize;
  final Color fill;
  final Color ink;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: semanticsLabel ?? label,
      onTap: onPressed,
      child: ExcludeSemantics(
        child: SizedBox(
          width: width,
          height: height,
          child: ElevatedButton(
            onPressed: onPressed,
            style: ElevatedButton.styleFrom(
              backgroundColor: fill,
              foregroundColor: ink,
              disabledBackgroundColor: fill.withValues(alpha: 0.4),
              disabledForegroundColor: ink.withValues(alpha: 0.55),
              elevation: 0,
              side: const BorderSide(color: kBrassGold, width: 2),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(6),
              ),
              textStyle: brandSerif(fontSize: fontSize, letterSpacing: 0.8),
            ),
            child: Text(label),
          ),
        ),
      ),
    );
  }
}

/// The gold check dot that marks a chosen option.
class _DeskCheckDot extends StatelessWidget {
  const _DeskCheckDot();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 20,
      height: 20,
      decoration: const BoxDecoration(
        color: kBrassGold,
        shape: BoxShape.circle,
      ),
      child: Center(
        child: Text(
          '✓',
          style: brandSerif(
            fontSize: 12,
            color: const Color(0xFF1E4D3F),
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

/// One selectable option plaque, for the Game Speed pair.
class _DeskOptionPlaque extends StatelessWidget {
  const _DeskOptionPlaque({
    required this.label,
    required this.selected,
    required this.onPressed,
  });

  final String label;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      onTap: onPressed,
      child: ExcludeSemantics(
        child: ElevatedButton(
          onPressed: onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: selected ? kEraGreen : kPaperCream,
            foregroundColor: selected ? kPaperCream : kInkBrown,
            elevation: 0,
            side: BorderSide(color: kBrassGold, width: selected ? 2.5 : 1.5),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(6),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            textStyle: brandSerif(fontSize: 16),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              if (selected) const _DeskCheckDot(),
              if (selected) const SizedBox(width: 8),
              Text(label),
            ],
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

  late String? _selectedCompanyID;
  int _quantity = 10;
  String? _tradeMessage;
  List<String> _stepLines = const <String>[];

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

  String? _firstPricedCompanyID() {
    for (final Company company in _engine.pack.companies) {
      if (_engine.pack.priceOf(company.id, asOf: _today) != null) {
        return company.id;
      }
    }
    return _engine.pack.companies.isEmpty
        ? null
        : _engine.pack.companies.first.id;
  }

  PricePoint? _visiblePoint(String companyID) {
    return _engine.pack.priceOf(companyID, asOf: _today);
  }

  /// The point before the visible one: the change on the board is
  /// measured against it, and only where one exists.
  PricePoint? _previousPoint(String companyID) {
    final PriceSeries? series = _engine.pack.seriesFor(companyID);
    if (series == null) {
      return null;
    }
    PricePoint? previous;
    PricePoint? current;
    for (final PricePoint point in series.points) {
      if (point.date > _today) {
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
    final OrderOutcome outcome = _engine.execute(
      Order(side: side, companyID: companyID, shares: _quantity),
    );
    // A filled order is the walk's Buy step completing — and a
    // player who trades ahead of the plaque carries the walk
    // forward past the steps the trade completes. The note lands
    // before the rebuild, as the others do.
    if (outcome is OrderFilled) {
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

  void _advance() {
    final StepReport report = _engine.step();
    // Advancing the calendar is the walk's last action, where the
    // walk is waiting on it; at any other time the note does
    // nothing.
    widget.tour?.noteWeekAdvanced();
    setState(() {
      _stepLines = _stepLinesFor(report);
      _tradeMessage = null;
    });
    // A step completes a turn, as a filled trade does.
    unawaited(_session.noteTurnCompleted());
  }

  void _carryOn() {
    _engine.endEvent();
    setState(() {});
  }

  void _setSpeed(StepGranularity granularity) {
    _engine.setGranularity(granularity);
    setState(() {});
  }

  /// The step report in plain lines: the paused event first, then
  /// delisting settlements, then the corporate actions the step
  /// crossed for held companies — dividends among them, landing in
  /// firm cash where the page can show them.
  List<String> _stepLinesFor(StepReport report) {
    final List<String> lines = <String>[];
    final MarketEvent? event = report.pausedEvent;
    if (event != null) {
      lines.add('Market Event — ${event.title}');
      lines.add(event.summary);
    }
    for (final DelistingResolution resolution in report.resolutions) {
      lines.add(
        'Delisting — ${_companyName(resolution.companyID)} was '
        '${_delistingWords(resolution.cause)}: ${resolution.shares} '
        'shares settled at ${formatCents(resolution.valuePerShareCents)} '
        'per share, ${formatCents(resolution.payoutCents)} paid to '
        'the firm.',
      );
    }
    for (final AppliedCorporateAction applied in report.corporateActions) {
      lines.add(_actionLine(applied));
    }
    if (lines.isEmpty) {
      lines.add(
        'No dividends, share actions, or delistings touched the '
        'firm in this step.',
      );
    }
    return lines;
  }

  String _delistingWords(DelistingCause cause) {
    switch (cause) {
      case DelistingCause.mergerOrAcquisition:
        return 'taken over';
      case DelistingCause.bankruptcy:
        return 'bankrupt';
      case DelistingCause.liquidation:
        return 'wound up';
      case DelistingCause.exchangeMove:
        return 'moved to another exchange';
      case DelistingCause.other:
        return 'delisted';
    }
  }

  String _actionLine(AppliedCorporateAction applied) {
    final CorporateAction action = applied.action;
    final String name = _companyName(applied.companyID);
    switch (action.kind) {
      case CorporateActionKind.cashDividend:
        return 'Dividend Received — $name paid '
            '${formatCents(action.cashPerShareCents ?? 0)} per share. '
            '${formatCents(applied.cashPaidCents)} added to firm cash.';
      case CorporateActionKind.split:
        return 'Share Split — $name: ${applied.sharesBefore} shares '
            'became ${applied.sharesAfter} shares.'
            '${_cashInLieuSuffix(applied)}';
      case CorporateActionKind.stockDividend:
        return 'Stock Dividend — $name: ${applied.sharesBefore} shares '
            'became ${applied.sharesAfter} shares.'
            '${_cashInLieuSuffix(applied)}';
      case CorporateActionKind.rights:
        return 'Rights Offering — $name issued rights to its holders.';
      case CorporateActionKind.merger:
        final String successor = action.successorCompanyID == null
            ? 'another company'
            : _companyName(action.successorCompanyID!);
        return 'Merger — $name merged into $successor.';
      case CorporateActionKind.nameChange:
        return 'New Name — $name now trades as '
            '${action.newName ?? name}.';
    }
  }

  String _cashInLieuSuffix(AppliedCorporateAction applied) {
    if (applied.cashPaidCents <= 0) {
      return '';
    }
    return ' ${formatCents(applied.cashPaidCents)} was paid in cash '
        'for the fractional share.';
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
                              asOf: _today,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    _buildHouseControls(),
                    if (widget.tour != null)
                      AssistantPlaque(
                        tour: widget.tour!,
                        placement: TourPlacement.floor,
                      ),
                    if (_stepLines.isNotEmpty) ...<Widget>[
                      const SizedBox(height: 18),
                      _buildStepNotices(),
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
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// The pace selector and the Advance control: one row of house
  /// controls under the firm bar.
  Widget _buildHouseControls() {
    final StepGranularity speed = _engine.clock.granularity;
    final bool inEvent = _engine.clock.isInEventMode;
    final String advanceLabel = inEvent
        ? 'Advance One Day'
        : (speed == StepGranularity.monthly
              ? 'Advance One Month'
              : 'Advance One Week');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          children: <Widget>[
            Text(
              'Game Speed',
              style: brandSerif(
                fontSize: 14,
                color: kInkBrown,
                fontWeight: FontWeight.w600,
                letterSpacing: 2,
              ),
            ),
            const SizedBox(width: 12),
            _DeskOptionPlaque(
              label: 'Weekly',
              selected: !inEvent && speed == StepGranularity.weekly,
              onPressed: () {
                _setSpeed(StepGranularity.weekly);
              },
            ),
            const SizedBox(width: 8),
            _DeskOptionPlaque(
              label: 'Monthly',
              selected: !inEvent && speed == StepGranularity.monthly,
              onPressed: () {
                _setSpeed(StepGranularity.monthly);
              },
            ),
            const Expanded(child: SizedBox()),
            if (inEvent) ...<Widget>[
              _DeskPlaque(label: 'Carry On', onPressed: _carryOn),
              const SizedBox(width: 10),
            ],
            _DeskPlaque(
              key: const ValueKey<String>('advance-control'),
              label: advanceLabel,
              onPressed: _advance,
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          inEvent
              ? 'A market event has paused the clock in daily steps. '
                    'Carry On returns the clock to its pace.'
              : 'Weekly is the normal pace. Monthly is the fast pace.',
          style: brandSerif(
            fontSize: 14,
            color: kInkBrown.withValues(alpha: 0.8),
          ),
        ),
      ],
    );
  }

  /// The latest step's report, as a notice slip in the manner of
  /// Mockup 8's dividend slip.
  Widget _buildStepNotices() {
    return Container(
      decoration: BoxDecoration(
        color: _kTicketPaper,
        border: Border.all(color: kBrassGold, width: 1.5),
        borderRadius: BorderRadius.circular(6),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          for (int i = 0; i < _stepLines.length; i++)
            Padding(
              padding: EdgeInsets.only(top: i == 0 ? 0 : 6),
              child: Text(
                _stepLines[i],
                style: brandSerif(
                  fontSize: 15.5,
                  color: kInkBrown,
                  height: 1.45,
                ),
              ),
            ),
        ],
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
        for (final Company company in _engine.pack.companies)
          _buildBoardRow(company),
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
          Expanded(child: Text('Company', style: style)),
          SizedBox(
            width: 140,
            child: Text('Price', style: style, textAlign: TextAlign.right),
          ),
          SizedBox(
            width: 120,
            child: Text('Change', style: style, textAlign: TextAlign.right),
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
                    color: kInkBrown.withValues(alpha: 0.65),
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
            border: Border(bottom: rule),
          ),
          child: ElevatedButton(
            key: ValueKey<String>('board-row-${company.id}'),
            onPressed: () {
              _select(company.id);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0x00000000),
              foregroundColor: kInkBrown,
              elevation: 0,
              shadowColor: const Color(0x00000000),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(0),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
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
    final Color ink = dimmed ? kInkBrown.withValues(alpha: 0.65) : kInkBrown;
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
    if (previous == null) {
      return kInkBrown.withValues(alpha: 0.6);
    }
    final int diff =
        current.closeEighths.eighths - previous.closeEighths.eighths;
    if (diff > 0) {
      return kEraGreen;
    }
    if (diff < 0) {
      return kEraRust;
    }
    return kInkBrown.withValues(alpha: 0.6);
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
        if (_tradeMessage != null) ...<Widget>[
          const SizedBox(height: 16),
          Container(height: 1, color: kBrassGold.withValues(alpha: 0.8)),
          const SizedBox(height: 12),
          Text(
            _tradeMessage!,
            style: brandSerif(fontSize: 15.5, color: kInkBrown, height: 1.45),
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
  /// The field carries no box of its own; a brass rule underlines
  /// it only while it holds the focus.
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
                focusedBorder: UnderlineInputBorder(
                  borderSide: BorderSide(
                    color: kBrassGold.withValues(alpha: 0.7),
                    width: 1.5,
                  ),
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
    final int commission = _engine.commissions.commissionCentsOn(
      _today,
      tradeValueCents: tradeValue,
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
          child: _DeskPlaque(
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
          child: _DeskPlaque(
            label: 'Sell',
            height: 52,
            fill: kEraRust,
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
      label: semanticsLabel,
      onTap: onPressed,
      child: ExcludeSemantics(
        child: SizedBox(
          width: 46,
          height: 46,
          child: ElevatedButton(
            onPressed: onPressed,
            style: ElevatedButton.styleFrom(
              backgroundColor: kPaperCream,
              foregroundColor: kInkBrown,
              disabledBackgroundColor: kPaperCream.withValues(alpha: 0.4),
              disabledForegroundColor: kInkBrown.withValues(alpha: 0.4),
              elevation: 0,
              side: const BorderSide(color: kBrassGold, width: 2),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(23),
              ),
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
    final List<Position> positions = portfolio.positions.values.toList();
    positions.sort((Position a, Position b) {
      return _companyName(a.companyID).compareTo(_companyName(b.companyID));
    });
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
                      Text(
                        'Dividend Income Received to Date: '
                        '${formatCents(portfolio.dividendIncomeCents)}',
                        textAlign: TextAlign.center,
                        style: brandSerif(fontSize: 15, color: kInkBrown),
                      ),
                    ],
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
                      child: _DeskPlaque(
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
                    _headerCell('Company', TextAlign.left),
                    _headerCell('Shares', TextAlign.center),
                    _headerCell('Price Paid', TextAlign.right),
                    _headerCell('Current Price', TextAlign.right),
                    _headerCell('Total Value', TextAlign.right),
                    _headerCell('Gain or Loss', TextAlign.right),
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
    final PricePoint? point = _engine.pack.priceOf(
      position.companyID,
      asOf: _today,
    );
    final int? valueCents = point?.closeEighths.settlementCents(
      shares: position.shares,
    );
    final int? gainCents = valueCents == null
        ? null
        : valueCents - position.totalCostCents;
    return _tableRow(
      isHeader: false,
      cells: <Widget>[
        Align(
          alignment: Alignment.centerLeft,
          child: Text(
            name,
            maxLines: 2,
            style: brandSerif(
              fontSize: 15.5,
              color: kInkBrown,
              fontWeight: FontWeight.w600,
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
                    : (gainCents < 0 ? kEraRust : kInkBrown)),
        ),
        Center(
          child: _DeskPlaque(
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
