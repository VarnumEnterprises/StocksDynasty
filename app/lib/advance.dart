// Stocks Dynasty — the advance control: the turning of the week,
// shared by every screen that manages the firm.
//
// Decision 82 (Gregory, Dec 7, 2026): advancing time lives beyond
// the Trading Floor. The player can advance one week or one month
// from wherever the firm is being managed — the Office and Your
// Portfolio carry the same control the Trading Floor first
// carried — and the step's consequences are surfaced wherever the
// step is taken, in the floor's established slip form.
//
// This file is that one control. It reads the firm's one clock
// from the engine, offers the Game Speed pair wired to the
// engine's own pace (setGranularity, exactly as the floor first
// wired it), takes the step through GameEngine.step, fires the
// session's turn hook so the autosave cadence of Decision 80
// honors a step taken anywhere as it honors one taken on the
// floor, and renders the StepReport as the notice slip beneath
// itself. One implementation stands in three placements — the
// floor, the office, and the portfolio — and no screen keeps a
// copy of the machinery.
//
// The current date stands in each screen's own established
// furniture — the floor's firm bar, the office's month line, the
// portfolio's date line — and the control's change notice
// (onChanged) is what keeps those figures current: after every
// step the host page rebuilds and reads the engine again, so the
// date, the cash, and the values are never behind the state of
// play on any screen that carries the control.
//
// Event mode behaves the same from every screen, because it is
// the same engine state: while a market event holds the clock,
// the control offers Advance One Day and the Carry On plaque that
// ends the event through the engine, exactly as the floor did.
//
// Decision 83 (Gregory, Dec 7, 2026) stands in this control too:
// a step taken here — weekly, monthly, or a daily step in event
// mode — opens the new period with the morning paper where the
// step crosses dated news items (lib/news.dart), presented before
// the step slip, from every screen alike, because the paper hook
// lives in the one step flow all three placements share.
//
// The desk plaques also live here now: the Trading Floor's ticket
// buttons, the portfolio's Trade routes, and this control all
// draw on the one house plaque style, and this is its one home.

import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:stocks_dynasty_engine/stocks_dynasty_engine.dart';

import 'bankruptcy.dart';
import 'brand.dart';
import 'era.dart';
import 'era_state.dart';
import 'founding.dart';
import 'news.dart';
import 'saves.dart';

/// The lighter paper of the step notice slip, against the page's
/// cream — the same slip paper the Trading Floor's order ticket
/// uses, in the one house style.
const Color _kSlipPaper = Color(0xFFFBF5E3);

// ---------------------------------------------------------------------------
// Desk plaques, in the founding pages' established style: cream paper,
// brass frame, dark serif text. The chosen option fills deep green
// with a brass check dot — selection carried by fill, border, and
// the dot together, never by color alone. (These stood in
// lib/trading.dart with the Trading Floor build; they stand here
// now, where the screens that use them share them.)
// ---------------------------------------------------------------------------

/// A plain action plaque, with the fill and ink open so the order
/// ticket's Buy and Sell can carry their era colors.
class DeskPlaque extends StatelessWidget {
  const DeskPlaque({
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
      // The wrapper states the button's own standing, so a
      // screen reader — and the contrast gate — reads a
      // disabled plaque as disabled (Decision 106).
      enabled: onPressed != null,
      label: semanticsLabel ?? label,
      onTap: onPressed,
      child: ExcludeSemantics(
        child: SizedBox(
          width: width,
          height: height,
          child: ElevatedButton(
            onPressed: onPressed,
            style: housePlaqueStyle(
              backgroundColor: fill,
              foregroundColor: ink,
              disabledBackgroundColor: fill.withValues(alpha: 0.4),
              disabledForegroundColor: ink.withValues(alpha: 0.55),
              restingSide: const BorderSide(color: kBrassGold, width: 2),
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
class DeskCheckDot extends StatelessWidget {
  const DeskCheckDot({super.key});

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
class DeskOptionPlaque extends StatelessWidget {
  const DeskOptionPlaque({
    super.key,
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
          style: housePlaqueStyle(
            backgroundColor: selected ? kEraGreen : kPaperCream,
            foregroundColor: selected ? kPaperCream : kInkBrown,
            restingSide: BorderSide(
              color: kBrassGold,
              width: selected ? 2.5 : 1.5,
            ),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            textStyle: brandSerif(fontSize: 16),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              if (selected) const DeskCheckDot(),
              if (selected) const SizedBox(width: 8),
              Text(label),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// The step report in plain lines: the paused event first, then
// delisting settlements, then the corporate actions the step
// crossed for held companies — dividends among them, landing in
// firm cash where the page can show them.
// ---------------------------------------------------------------------------

List<String> stepReportLines(GameEngine engine, StepReport report) {
  String companyName(String companyID) {
    return engine.pack.company(companyID)?.name ?? companyID;
  }

  final List<String> lines = <String>[];
  final MarketEvent? event = report.pausedEvent;
  if (event != null) {
    lines.add('Market Event — ${event.title}');
    lines.add(event.summary);
  }
  for (final DelistingResolution resolution in report.resolutions) {
    lines.add(
      'Delisting — ${companyName(resolution.companyID)} was '
      '${_delistingWords(resolution.cause)}: ${resolution.shares} '
      'shares settled at ${formatCents(resolution.valuePerShareCents)} '
      'per share, ${formatCents(resolution.payoutCents)} paid to '
      'the firm.',
    );
  }
  for (final AppliedCorporateAction applied in report.corporateActions) {
    lines.add(_actionLine(engine, applied));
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

String _actionLine(GameEngine engine, AppliedCorporateAction applied) {
  final CorporateAction action = applied.action;
  final String name =
      engine.pack.company(applied.companyID)?.name ?? applied.companyID;
  switch (action.kind) {
    case CorporateActionKind.cashDividend:
      return 'Dividend Received — $name paid '
          '${formatDividendPerShare(action.cashPerShareEighthsOfCent ?? 0)} '
          'per share. '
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
    case CorporateActionKind.externalRights:
      // Subscription rights for the shares of a different
      // company (the Pennroad form): recorded on the slip as
      // the rights are, with nothing applied — the rights are
      // for another company's shares, and the entry's own
      // record carries the terms.
      return 'Subscription Rights — $name issued its holders '
          'rights to shares of another company.';
    case CorporateActionKind.externalDistribution:
      // An outright distribution of another company's shares
      // (the General Electric form): recorded on the slip as
      // the external rights are, with nothing applied — the
      // distributed shares are another company's, and the
      // entry's own record carries the terms.
      final String distributed = action.successorCompanyID == null
          ? 'another company'
          : (engine.pack.company(action.successorCompanyID!)?.name ??
                action.successorCompanyID!);
      return 'Share Distribution — $name distributed shares of '
          '$distributed to its holders.';
    case CorporateActionKind.merger:
      final String successor = action.successorCompanyID == null
          ? 'another company'
          : (engine.pack.company(action.successorCompanyID!)?.name ??
                action.successorCompanyID!);
      return 'Merger — $name merged into $successor.';
    case CorporateActionKind.nameChange:
      return 'New Name — $name now trades as '
          '${action.newName ?? name}.';
  }
}

/// A per-share dividend amount in era form. The amount is carried
/// in eighths of a cent (Post-Walk Ruling 7): a whole-cent amount
/// renders as the dollar figure the slip has always shown ($1.75);
/// a fractional amount renders as cents with the fraction glyph —
/// 37½ cents — the form the era's own dividend tables printed.
String formatDividendPerShare(int eighthsOfCent) {
  if (eighthsOfCent % 8 == 0) {
    return formatCents(eighthsOfCent ~/ 8);
  }
  const List<String> glyphs = <String>['', '⅛', '¼', '⅜', '½', '⅝', '¾', '⅞'];
  final int wholeCents = eighthsOfCent ~/ 8;
  return '$wholeCents${glyphs[eighthsOfCent % 8]} cents';
}

String _cashInLieuSuffix(AppliedCorporateAction applied) {
  if (applied.cashPaidCents <= 0) {
    return '';
  }
  return ' ${formatCents(applied.cashPaidCents)} was paid in cash '
      'for the fractional share.';
}

// ---------------------------------------------------------------------------
// The shared advance control (Decision 82).
// ---------------------------------------------------------------------------

/// The turning of the week, as one control standing on every
/// screen that manages the firm: the Game Speed pair, the Advance
/// plaque (labeled by the pace in force, and by the day while an
/// event holds the clock), the Carry On plaque while an event
/// stands, and the latest step's report as a notice slip beneath.
///
/// The control steps the firm's one engine through the session,
/// and the session's turn hook fires on a step taken here exactly
/// as it fires on a step taken anywhere — the Each Turn autosave
/// of Decision 80 saves a step from the office as it saves one
/// from the floor.
///
/// [middle] stands between the pace line and the step slip, where
/// a host has something of its own for that place: the Trading
/// Floor stands the assistant's plaque there, so the floor's
/// arrangement — controls, plaque, slip — is the arrangement it
/// has always had.
///
/// [onStep] is called with the step just taken, before the
/// rebuild, for a host listening for the step itself: the floor
/// notes the advance to the assistant's walk, whose advance lesson
/// still walks floor-ward. A step taken on the office or the
/// portfolio carries no such note, exactly as the walk was built.
///
/// [onChanged] is called after every step, so the host page
/// rebuilds and its own figures — its date line, its cash, its
/// values — read the engine's new standing.
///
/// Every step also opens the new period with the morning paper
/// (Decision 83, lib/news.dart): where the step crosses dated
/// news items, the paper for the new morning is presented before
/// the step slip, and the turn completes — the host's note of the
/// step, its rebuild, and the session's turn hook — when the
/// player dismisses it and lands back here. [paperBackLabel]
/// names this screen on the paper's dismissal plaque, so the
/// player is told the place the dismissal returns to.
/// A handle by which a host screen fires this control's one
/// step from elsewhere in its own furniture: the office's clock
/// and calendar (Mockup 20) are the Advance door of the room,
/// and pressing them takes the very step this control takes —
/// the same judgment checks, the same morning paper, the same
/// turn hook — because the handle reaches the control's own
/// advance, never a second copy of the machinery. A handle the
/// control has not registered (its screen not standing) answers
/// a press with nothing, as a clock in an empty office would.
class AdvanceHandle {
  void Function()? _advance;

  /// Takes the step, where a control stands registered.
  void advance() {
    _advance?.call();
  }
}

class AdvanceControl extends StatefulWidget {
  const AdvanceControl({
    super.key,
    required this.session,
    this.middle,
    this.onStep,
    this.onChanged,
    this.handle,
    this.paperBackLabel = 'Back to Office',
  });

  /// The open firm's session: the engine the control steps, and
  /// the saving that follows its turns (lib/saves.dart).
  final FirmSession session;

  /// The dismissal label the morning paper carries when a step
  /// is taken from this screen (Decision 83): the mockup's back
  /// plaque, addressed to the screen the step was taken from.
  final String paperBackLabel;

  /// A host's own widget standing between the pace line and the
  /// step slip — the Trading Floor's assistant plaque.
  final Widget? middle;

  /// Called with each step taken, before the rebuild.
  final VoidCallback? onStep;

  /// Called after each step, so the host page can rebuild its
  /// own figures from the engine.
  final VoidCallback? onChanged;

  /// The handle through which the host's own furniture — the
  /// office's clock and calendar — takes this control's step.
  final AdvanceHandle? handle;

  GameEngine get engine => session.engine;

  @override
  State<AdvanceControl> createState() => _AdvanceControlState();
}

class _AdvanceControlState extends State<AdvanceControl> {
  GameEngine get _engine => widget.session.engine;
  FirmSession get _session => widget.session;

  List<String> _stepLines = const <String>[];

  /// A step in flight — the engine stepped, its paper standing
  /// or its turn completing. A second press of the Advance
  /// plaque while one stands does nothing: the week turns once
  /// at a time, and the paper is dismissed before the next.
  bool _stepping = false;

  @override
  void initState() {
    super.initState();
    // The host's handle reaches this control's own advance for
    // as long as the control stands (the office-as-room build).
    widget.handle?._advance = _advance;
    // The morning paper's deck is warmed as the control first
    // stands, in the founding flow's own manner with the pack:
    // the load is an asset read that lands long before a player
    // steps, and the step itself reads the kept deck. A failed
    // warm is not stated here — a founding has already proven the
    // deck in this run, and a restore warms it the same way in
    // lib/firms.dart; the step's own read below proceeds without
    // a paper rather than trouble a turn with it.
    loadNewsDeck().ignore();
  }

  @override
  void dispose() {
    if (widget.handle?._advance == _advance) {
      widget.handle?._advance = null;
    }
    super.dispose();
  }

  Future<void> _advance() async {
    if (_stepping) {
      return;
    }
    // A judgment standing is presented before any step can be
    // taken (the bankruptcy build, Mockup 18): the game has
    // stopped at the choice, and no step moves time past it.
    // The presentation is the whole of this advance; the
    // control's own stepping resumes when the office stands
    // again with the judgment resolved.
    if (_session.bankruptcy?.pendingJudgment != null) {
      await presentBankruptcy(context, _session);
      if (mounted) {
        setState(() {});
        widget.onChanged?.call();
      }
      return;
    }
    // A changeover standing is presented the same way (the era
    // report card build): the era has turned, the game has
    // stopped at the turn, and no step passes the boundary
    // unjudged. The bankruptcy above stands first where both
    // stand — a judgment is resolved before an era turns.
    if (_session.era?.pendingChangeover != null) {
      await presentChangeover(context, _session);
      if (mounted) {
        setState(() {});
        widget.onChanged?.call();
      }
      return;
    }
    // The century's close stands presented the same way
    // (Decision 172): the century has ended, the game has
    // stopped at the close, and the Legacy Report is taken
    // before any further step. No changeover can stand
    // beside it — Era 9 has no successor.
    if (_session.era != null &&
        !_session.era!.centuryCloseSeen &&
        centuryCloseReached(_session.era!, _engine.clock.currentDate)) {
      await presentCenturyClose(context, _session);
      if (mounted) {
        setState(() {});
        widget.onChanged?.call();
      }
      return;
    }
    _stepping = true;
    try {
      final GameDate before = _engine.clock.currentDate;
      final StepReport report = _engine.step();
      final GameDate after = _engine.clock.currentDate;
      // The new period opens with its paper (Decision 83): the
      // items the step crossed — dated after the old morning, on
      // or before the new one — are presented before anything
      // else the step brings, and the turn completes on the
      // paper's dismissal. A step crossing no dated item prints
      // no paper, and the turn completes at once.
      final List<NewsItem> crossed = await _crossedItems(before, after);
      if (!mounted) {
        return;
      }
      if (crossed.isNotEmpty) {
        await Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (BuildContext context) {
              return NewspaperPage(
                items: crossed,
                date: after,
                pack: _engine.pack,
                dismissalLabel: widget.paperBackLabel,
                session: widget.session,
              );
            },
          ),
        );
        if (!mounted) {
          return;
        }
      }
      // A host listening for the step itself hears of it before
      // the rebuild, as the floor's walk always has: the note
      // lands first, so a plaque reading the walk's new step in
      // the same build reads it truly. Where a paper stood, the
      // note lands on its dismissal — the walk's closing movement
      // waits for the paper, as the paper is the period's first
      // thing (Decision 83, and the tutorial's standing).
      widget.onStep?.call();
      setState(() {
        _stepLines = stepReportLines(_engine, report);
      });
      // The host's own figures follow the engine's new standing.
      widget.onChanged?.call();
      // A step completes a turn, wherever it is taken: the
      // session's cadence decides whether the firm is written now
      // (Decision 80). The turn's own work — settler, judge,
      // observer — runs as the note is taken, ahead of the
      // turn's write, so the judgment the settlement earned
      // stands in the record as this step's last movement is
      // read: where the firm has been judged, the bankruptcy
      // screen stands over the step at once (the bankruptcy
      // build), before any further step can be taken, and the
      // host's figures are refreshed from the resolved state
      // when the screen gives the firm back. The write itself
      // proceeds in the session's chain, as it always has —
      // the control does not hold the player for a disk.
      unawaited(_session.noteTurnCompleted());
      if (_session.bankruptcy?.pendingJudgment != null) {
        if (!mounted) {
          return;
        }
        await presentBankruptcy(context, _session);
        if (mounted) {
          setState(() {});
          widget.onChanged?.call();
        }
      }
      // A step that crossed an era boundary stops at the
      // changeover (the era report card build): the turn's
      // observer has set it standing, and it is presented as
      // the step's last movement, after any judgment the step
      // earned — the new era does not open until the
      // changeover is completed.
      if (_session.era?.pendingChangeover != null) {
        if (!mounted) {
          return;
        }
        await presentChangeover(context, _session);
        if (mounted) {
          setState(() {});
          widget.onChanged?.call();
        }
      }
      // A step that crossed the century's end stops at the
      // close (Decision 172): the close is presented as the
      // step's last movement, and the Legacy Report is
      // taken before the office stands again.
      if (_session.era != null &&
          !_session.era!.centuryCloseSeen &&
          centuryCloseReached(_session.era!, _engine.clock.currentDate)) {
        if (!mounted) {
          return;
        }
        await presentCenturyClose(context, _session);
        if (mounted) {
          setState(() {});
          widget.onChanged?.call();
        }
      }
    } finally {
      _stepping = false;
    }
  }

  /// The items a step from [before] to [after] prints, read from
  /// the bundled deck. The deck is proven at every founding and
  /// warmed as this control stands, so its load is a kept value
  /// by the time a step is taken; a load that nevertheless fails
  /// prints no paper for the step rather than failing the turn —
  /// the founding gate is where a deck failure is stated.
  Future<List<NewsItem>> _crossedItems(GameDate before, GameDate after) async {
    try {
      final NewsDeck deck = await loadNewsDeck();
      return deck.itemsCrossed(before, after);
    } catch (_) {
      return const <NewsItem>[];
    }
  }

  void _carryOn() {
    _engine.endEvent();
    setState(() {});
  }

  void _setSpeed(StepGranularity granularity) {
    _engine.setGranularity(granularity);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        _buildControlRow(),
        const SizedBox(height: 8),
        _buildPaceLine(),
        if (widget.middle != null) widget.middle!,
        if (_stepLines.isNotEmpty) ...<Widget>[
          const SizedBox(height: 18),
          _buildStepSlip(),
        ],
      ],
    );
  }

  /// The pace selector and the Advance control: one row of house
  /// controls, the arrangement the Trading Floor established —
  /// the speed pair at the left, the Advance plaque at the right.
  /// On a column too narrow to hold the row whole — the office's
  /// measure — the Advance plaque takes its own line beneath,
  /// right-aligned, rather than crushing the plaques.
  Widget _buildControlRow() {
    final StepGranularity speed = _engine.clock.granularity;
    final bool inEvent = _engine.clock.isInEventMode;
    final String advanceLabel = inEvent
        ? 'Advance One Day'
        : (speed == StepGranularity.monthly
              ? 'Advance One Month'
              : 'Advance One Week');
    final Widget speedGroup = Row(
      mainAxisSize: MainAxisSize.min,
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
        DeskOptionPlaque(
          label: 'Weekly',
          selected: !inEvent && speed == StepGranularity.weekly,
          onPressed: () {
            _setSpeed(StepGranularity.weekly);
          },
        ),
        const SizedBox(width: 8),
        DeskOptionPlaque(
          label: 'Monthly',
          selected: !inEvent && speed == StepGranularity.monthly,
          onPressed: () {
            _setSpeed(StepGranularity.monthly);
          },
        ),
      ],
    );
    final Widget actionGroup = Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        if (inEvent) ...<Widget>[
          DeskPlaque(label: 'Carry On', onPressed: _carryOn),
          const SizedBox(width: 10),
        ],
        DeskPlaque(
          key: const ValueKey<String>('advance-control'),
          label: advanceLabel,
          onPressed: _advance,
        ),
      ],
    );
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        if (constraints.maxWidth >= 700) {
          return Row(
            children: <Widget>[
              speedGroup,
              const Expanded(child: SizedBox()),
              actionGroup,
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            speedGroup,
            const SizedBox(height: 10),
            Align(alignment: Alignment.centerRight, child: actionGroup),
          ],
        );
      },
    );
  }

  /// The line beneath the controls: the pace in the Settings
  /// page's own words, or the event's standing while one holds
  /// the clock.
  Widget _buildPaceLine() {
    final bool inEvent = _engine.clock.isInEventMode;
    return Text(
      inEvent
          ? 'A market event has paused the clock in daily steps. '
                'Carry On returns the clock to its pace.'
          : 'Weekly is the normal pace. Monthly is the fast pace.',
      style: brandSerif(fontSize: 14, color: kInkBrown.withValues(alpha: 0.8)),
    );
  }

  /// The latest step's report, as a notice slip in the manner of
  /// Mockup 8's dividend slip — the floor's established form,
  /// standing now wherever the step was taken.
  Widget _buildStepSlip() {
    // The slip is a live region (Decision 106): the step's
    // report — dividends, delistings, splits — is announced to
    // a screen reader as it lands, the settle half of the core
    // flow speaking its outcome as the trade half does.
    return Semantics(
      liveRegion: true,
      child: Container(
        decoration: BoxDecoration(
          color: _kSlipPaper,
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
      ),
    );
  }
}
