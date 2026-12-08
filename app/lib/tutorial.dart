// Stocks Dynasty — the assistant tutorial: the guided first trade.
//
// The roadmap's 0.1.x line names the assistant-as-tutorial: the
// assistant IS the tutorial, and this file is that build. On a newly
// founded firm's first arrival in its office, the firm's own
// assistant — named, and in the role the engine gives the year,
// the Office Clerk in 1926 — offers a guided first trade. The walk
// runs on the real screens with the real engine: the player steps
// onto the real Trading Floor, reads the real board, chooses a real
// company, sets a quantity on the real ticket, and presses the real
// Buy. There is no demo data and no parallel toy flow anywhere in
// it; the only state the tour keeps is where the walk stands, what
// the player chose, and what the first fill cost in commission, so
// the assistant can speak about the trade the player actually made.
//
// The voice is the seasoned house voice of the brand record: one
// constant character, a patient senior hand at the firm who teaches
// as he goes. The assistant's form changes with the era (Decision
// 39's departures and arrivals); the character does not. The lines
// below are written in that voice — warm, plain, patient, one
// mechanic taught in one breath, never a lecture — and they address
// the assistant by the firm's own assistant name and role title
// from the engine, never by a hardcoded name.
//
// The offer's insistence follows the engine's own guidance level
// (Difficulty.assistantGuidance — Classroom full, Standard
// standard, Hardcore minimal; the values are the engine's and none
// are invented here):
//
//   * full — the offer stands as a full panel: greeting, the walk
//     described, and Begin the Walkthrough presented as the natural
//     path a new broker takes.
//   * standard — the same panel, with a shorter invitation.
//   * minimal — one quiet line, no panel, with two quiet text
//     actions standing beside it.
//
// The walk itself, once accepted, is the same at every level: a
// player who accepted has asked for the teaching.
//
// Every line of the walk carries its next action (the clarity
// pass, Gregory's direction from play, Dec 8, 2026): one warm
// sentence of the house voice, then the plain instruction of what
// to do now — the exact door, plaque, field, or button, named as
// the game labels it. A line that only comments on the screen in
// front of the player, and leaves the doing unsaid, is a defect.
// The quiet minimal line obeys the same rule: quiet is not vague.
//
// Leaving and returning: an End the Tour control stands at every
// step and ends the walk without penalty; declining the offer,
// ending the tour, and finishing it all settle the tour for the
// firm, persisted per firm in the app preferences (lib/saves.dart)
// keyed by firmID — a player-facing record about guidance, kept out
// of the GameSave, whose canonical form is the engine's record and
// carries no app concerns.
//
// The quiet resume (Gregory's ruling, Dec 8, 2026): as the walk
// advances, its standing is recorded against the firm in the same
// preferences — the step reached, and the facts the later lines
// speak (the company chosen, the first fill). A player who leaves
// a firm mid-walk is met on the return by the assistant's quiet
// resume offer: once per return, in the plaque's own treatment,
// naming where the walk stopped in plain terms, with two answers
// — take the walk up at the step it had reached, or decline and
// settle the tour for good. Leaving a return without answering
// keeps the firm resumable: the offer stands again on the next
// return, and never twice within one visit. A firm that never
// began the walk is offered the walk itself on its return, and a
// settled firm is never approached again. The restore route
// (lib/firms.dart) builds the tour for its office from these
// records, as the founding flow builds it fresh.
//
// The tour never blocks free play — every screen stays fully
// usable while it stands, its hooks only listen for the actions
// the walk is waiting on, and a player who ignores the plaque
// strands nothing: a Buy pressed early simply carries the walk
// forward past the steps it completes.
//
// Accessibility: each step's line is announced through a live
// region as it appears, the plaque carries the assistant's name and
// role as its label, focus order follows the walk (the plaque
// stands before the control it speaks of on every page), and every
// step completes from the keyboard, because every step's action is
// one of the game's own controls. The presentation is a static
// brass frame and plaque treatment — no animation of any kind, so
// Reduce Motion has nothing to forgive.

import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:stocks_dynasty_engine/stocks_dynasty_engine.dart';

import 'brand.dart';
import 'founding.dart';
import 'saves.dart';

/// The paper of the assistant's plaque: the lighter slip color the
/// Trading Floor's ticket and step notices already use.
const Color _kPlaquePaper = Color(0xFFFBF5E3);

/// Where a plaque stands: the office, the Trading Floor, or Your
/// Portfolio. Each step of the walk speaks on the page where its
/// action lives, and some steps speak on two pages in turn — the
/// fill is noted on the floor where it happened, and the office
/// then points the player at the portfolio.
enum TourPlacement { office, floor, portfolio }

/// The steps of the walk, in order. The board step carries two of
/// the brief's beats in one plaque: its line teaches the eighths
/// price, and the choosing of a company — the brief's next beat —
/// is the action that advances it, with the assistant's suggestion
/// (United States Steel) standing in the same line.
enum TourStep {
  enterFloor,
  board,
  setQuantity,
  buy,
  afterFill,
  portfolio,
  advanceWeek,
  closing,
}

/// The assistant's walkthrough for one firm: its standing, its
/// lines, and its hooks. One tour is created at a founding, and
/// one by the restore route against a restored firm; either way
/// it rides the firm's visit — office, floor, and portfolio all
/// read the same tour, so the walk survives the navigation it
/// guides. The pages call the note* hooks as the player acts;
/// each hook advances the walk only when the walk is waiting on
/// that action, and does nothing at any other time.
class AssistantTour extends ChangeNotifier {
  AssistantTour({
    required this.engine,
    required this.firmID,
    required this.services,
    bool recordsPending = false,
  }) : _recordsLoaded = !recordsPending;

  /// The firm's engine: the source of the assistant's name and
  /// role, the guidance level, and every figure the lines speak.
  final GameEngine engine;

  /// The firm this tour belongs to — the key its records stand
  /// under in the app preferences.
  final String firmID;

  /// The save services, for the preferences the tour's records
  /// ride in.
  final SaveServices services;

  TourStep _step = TourStep.enterFloor;
  bool _offerAnswered = false;
  bool _finished = false;

  /// The tour's records have been read (load()): until they land,
  /// no offer of either kind stands — the office shows nothing
  /// for a breath rather than the wrong offer. A founding's tour
  /// starts with the records standing as read: its firmID is
  /// fresh-minted at the founding and never reused, so its
  /// records are empty by construction and its offer stands at
  /// once, as it always has — load() still reads them, and a
  /// settlement somehow standing there still closes the tour.
  /// Only the restore route's tour waits on the read.
  bool _recordsLoaded;

  /// The walk was taken up again on a return visit
  /// (acceptResume): the office carries a pointer line for the
  /// steps that speak on another page, so a player who has just
  /// resumed is told where the walk waits.
  bool _resumed = false;

  /// Where a return visit's walk had stopped, and the facts its
  /// lines speak, as the progress record carried them: the step
  /// the resume offer names and the resume re-enters, the company
  /// chosen on the board, and the first fill. Null and empty
  /// while no resume is on the table.
  TourStep? _resumeStep;
  String? _resumeChosenCompanyName;
  String? _resumeFilledCompanyName;
  int _resumeFilledShares = 0;
  int _resumeFilledCommissionCents = 0;

  /// The company the player chose on the board, and the first fill
  /// the walk produced — the facts the later lines speak about.
  String? _chosenCompanyName;
  String? _filledCompanyName;
  int _filledShares = 0;
  int _filledCommissionCents = 0;

  /// Where the walk stands, while it stands.
  TourStep get step => _step;

  /// The engine's guidance level for this firm's difficulty.
  AssistantGuidanceLevel get guidance =>
      engine.config.difficulty.assistantGuidance;

  /// The assistant's name, from the firm's own customization.
  String get assistantName => engine.assistant.customization.displayName;

  /// The assistant's role title at the firm's current year — the
  /// Office Clerk in 1926, evolving with the era.
  String get roleTitle =>
      assistantRoleTitle(forYear: engine.clock.currentDate.year);

  /// The first offer stands: the records are read, the firm
  /// carries no unfinished walk to resume, the offer is
  /// unanswered, and the tour is not settled for this firm.
  bool get offerStands =>
      _recordsLoaded && _resumeStep == null && !_offerAnswered && !_finished;

  /// The quiet resume offer stands: a return visit found this
  /// firm's walk unfinished in the records, and the player has
  /// not answered the offer yet.
  bool get resumeOfferStands =>
      _recordsLoaded && _resumeStep != null && !_offerAnswered && !_finished;

  /// The walk is under way: an offer was accepted and the tour
  /// has not been ended, declined, or finished.
  bool get walking => _offerAnswered && !_finished;

  /// Reads the tour's records: the settled record, and the
  /// progress record of an unfinished walk. A firm whose tour
  /// already stands settled in the preferences is never offered
  /// anything again — settled wins over any progress record that
  /// outlived it, the two being written at different moments of
  /// the walk. A firm carrying progress and no settlement is
  /// offered the quiet resume; a firm carrying neither is offered
  /// the walk itself. Called once, unawaited, at the tour's
  /// creation; a preferences file that cannot be read leaves the
  /// first offer standing — the records are a courtesy, and the
  /// in-memory state governs the visit.
  Future<void> load() async {
    try {
      final AppPreferences preferences = services.preferences;
      final Set<String> settled = await preferences.tourSettledFirmIDs();
      if (settled.contains(firmID)) {
        _finished = true;
        _recordsLoaded = true;
        notifyListeners();
        return;
      }
      final Map<String, Object?>? record = await preferences
          .tourProgressRecord(firmID);
      if (record != null && !_offerAnswered && !_finished) {
        final TourStep? step = _stepNamed(record['step']);
        if (step != null) {
          _resumeStep = step;
          final Object? chosen = record['chosenCompany'];
          if (chosen is String) {
            _resumeChosenCompanyName = chosen;
          }
          final Object? filled = record['filledCompany'];
          if (filled is String) {
            _resumeFilledCompanyName = filled;
            final Object? shares = record['filledShares'];
            if (shares is int) {
              _resumeFilledShares = shares;
            }
            final Object? commission = record['filledCommissionCents'];
            if (commission is int) {
              _resumeFilledCommissionCents = commission;
            }
          }
        }
      }
      _recordsLoaded = true;
      notifyListeners();
    } catch (_) {
      // The first offer stands; see the note above.
      _recordsLoaded = true;
      notifyListeners();
    }
  }

  /// The step a progress record names, or null where the name is
  /// no step of the walk — a record the walk cannot read names
  /// nothing, and the firm is treated as never toured.
  static TourStep? _stepNamed(Object? name) {
    if (name is! String) {
      return null;
    }
    for (final TourStep step in TourStep.values) {
      if (step.name == name) {
        return step;
      }
    }
    return null;
  }

  /// Whether a plaque stands at [placement] just now: an offer —
  /// the first, or the quiet resume — at the office, or a line
  /// for the current step on that page. Until the records land,
  /// nothing stands: the office shows no offer for a breath
  /// rather than the wrong one.
  bool showsAt(TourPlacement placement) {
    if (_finished || !_recordsLoaded) {
      return false;
    }
    if (resumeOfferStands || offerStands) {
      return placement == TourPlacement.office;
    }
    if (!walking) {
      return false;
    }
    return lineFor(placement) != null;
  }

  /// The current step's line for [placement], or null where this
  /// step does not speak on that page.
  String? lineFor(TourPlacement placement) {
    if (!walking) {
      return null;
    }
    // A resumed walk speaks a pointer in the office for the steps
    // that live on another page — the board and ticket steps on
    // the Trading Floor, and the book in Your Portfolio — so a
    // player who has just taken the walk up again is told where
    // it waits. The first visit's walk carries no such lines:
    // there the player is already flowing from page to page, and
    // the steps speak where they live.
    if (_resumed && placement == TourPlacement.office) {
      switch (_step) {
        case TourStep.board:
        case TourStep.setQuantity:
        case TourStep.buy:
          return 'Our walk waits on the Trading Floor. Step '
              'through the Trading Floor door, and we will take '
              'it up there.';
        case TourStep.portfolio:
          return 'Our walk waits in Your Portfolio. Open Your '
              'Portfolio, and we will take it up there.';
        default:
          break;
      }
    }
    switch (_step) {
      case TourStep.enterFloor:
        if (placement != TourPlacement.office) {
          return null;
        }
        return 'We begin where every trade begins: on the Trading '
            'Floor, at the board. Step through the Trading Floor '
            'door, and I will be at your elbow.';
      case TourStep.board:
        if (placement != TourPlacement.floor) {
          return null;
        }
        return 'This is the board. Every price on it stands in '
            'dollars and eighths of a dollar, as the Street has '
            'written prices for a hundred years — each eighth is '
            'twelve and a half cents. Press any name on the board '
            'to open its ticket; United States Steel serves well '
            'for a first trade.';
      case TourStep.setQuantity:
        if (placement != TourPlacement.floor) {
          return null;
        }
        return 'The ticket carries ${_chosenCompanyName ?? 'your '
                    'company'} now. Set the quantity: type the number '
            'of shares in the Quantity field, or step to it with '
            'the minus and plus buttons beside the field. Ten '
            'shares is a steady size for a first trade.';
      case TourStep.buy:
        if (placement != TourPlacement.floor) {
          return null;
        }
        return 'The ticket shows the whole cost before you commit '
            '— the shares, the commission, and the total, all '
            'together. When the figures suit you, press Buy on '
            'the ticket, and the trade is made.';
      case TourStep.afterFill:
        if (placement == TourPlacement.floor) {
          return 'Done, and well done. $_filledShares shares of '
              '${_filledCompanyName ?? 'the company'} stand in '
              'the name of the firm. The commission on the trade '
              'came to ${formatCents(_filledCommissionCents)} — '
              'the house takes that small share of every trade, '
              'and the ticket always shows it before you buy. '
              'Step back to the office, and we will look at the '
              'holding where it stands in the book.';
        }
        if (placement == TourPlacement.office) {
          return 'Your first holding stands in the book of the '
              'firm. Open Your Portfolio, and we will look at it '
              'standing there.';
        }
        return null;
      case TourStep.portfolio:
        if (placement != TourPlacement.portfolio) {
          return null;
        }
        return 'This page is the book of the firm. Your holding '
            'stands here with the shares you hold, the price you '
            'paid, and the value the market gives it today. '
            'Every position you take from here on will stand on '
            'this page. When you have had your look, press Back '
            'to Office, and we will take the last step of the '
            'walk.';
      case TourStep.advanceWeek:
        if (placement == TourPlacement.office) {
          return 'One step remains, and it waits on the Trading '
              'Floor. Step through the Trading Floor door; the '
              'Advance control there moves the calendar forward '
              'one week, and every price on the board takes its '
              'new standing.';
        }
        if (placement == TourPlacement.floor) {
          return 'Press Advance One Week, up at the right. The '
              'calendar moves forward one week, every price on '
              'the board takes its new standing, and your '
              'holding is valued at the new price.';
        }
        return null;
      case TourStep.closing:
        if (placement == TourPlacement.floor) {
          return 'The week has turned. Step back to the office, '
              'and we will sum up where the firm stands.';
        }
        if (placement == TourPlacement.office) {
          final GameDate date = engine.clock.currentDate;
          final Portfolio portfolio = engine.firmPortfolio;
          return 'That is the whole of it — the board, the '
              'ticket, the book, and the turning week. The firm '
              'stands on ${_fullDate(date)} with '
              '${formatCents(portfolio.cashCents)} in cash and '
              'holdings worth '
              '${formatCents(portfolio.marketValueCents(pack: engine.pack, asOf: date))}. '
              'The floor is yours from here, and I am at this '
              'desk whenever a step wants explaining. Press '
              'Thank You, and go about the business of the firm.';
        }
        return null;
    }
  }

  /// "January 9, 1926" for an engine date, in the firm bar's form.
  String _fullDate(GameDate date) {
    return '${kMonthNames[date.month - 1]} ${date.day}, ${date.year}';
  }

  /// The offer's invitation, in the form this firm's guidance
  /// level gives it. Full and standard stand on the panel; minimal
  /// is the one quiet line.
  String get offerLine {
    switch (guidance) {
      case AssistantGuidanceLevel.full:
        return 'Welcome aboard. I am $assistantName, your '
            '$roleTitle, and I keep the books and the board for '
            'this firm. Let me walk you through your first trade '
            'on the real board, at real prices, one step at a '
            'time. Every step of the walk is a step you will '
            'take on your own from here on, and the whole walk '
            'takes only a few minutes. Press Begin the '
            'Walkthrough, and we will begin.';
      case AssistantGuidanceLevel.standard:
        return 'Welcome aboard. I am $assistantName, your '
            '$roleTitle. If you like, I will walk you through '
            'your first trade, step by step, on the real board. '
            'Press Begin the Walkthrough, and we will start at '
            'the Trading Floor.';
      case AssistantGuidanceLevel.minimal:
        return '$assistantName, your $roleTitle. A guided first '
            'trade stands ready — press Begin the Walkthrough '
            'if you want it.';
    }
  }

  /// Where the walk stopped, in plain terms, for the resume
  /// offer's line: the place and the moment, never the name of
  /// the step's machinery.
  String get _stoppedPhrase {
    switch (_resumeStep ?? TourStep.enterFloor) {
      case TourStep.enterFloor:
        return 'its first step, here in the office';
      case TourStep.board:
        return 'the board on the Trading Floor';
      case TourStep.setQuantity:
        return 'the order ticket on the Trading Floor, with the '
            'quantity still to set';
      case TourStep.buy:
        return 'the order ticket on the Trading Floor, with the '
            'trade still to make';
      case TourStep.afterFill:
        return 'the moment just after your first trade';
      case TourStep.portfolio:
        return 'the book of the firm, in Your Portfolio';
      case TourStep.advanceWeek:
        return 'the turning of the week';
      case TourStep.closing:
        return 'the summing up, here in the office';
    }
  }

  /// The resume offer's line, in the form this firm's guidance
  /// level gives it — the panel forms and the one quiet line, as
  /// the first offer's forms run.
  String get resumeOfferLine {
    switch (guidance) {
      case AssistantGuidanceLevel.full:
        return 'Welcome back. I am $assistantName, your '
            '$roleTitle, and I keep the books and the board for '
            'this firm. Our walk through your first trade stands '
            'unfinished: when you stepped away, we had reached '
            '$_stoppedPhrase. The rest of the walk takes only a '
            'few minutes, and every step of it is a step you '
            'will take on your own from here on. Press Resume '
            'the Walkthrough, and we will take it up from that '
            'step.';
      case AssistantGuidanceLevel.standard:
        return 'Welcome back. I am $assistantName, your '
            '$roleTitle. Our walk through your first trade '
            'stands unfinished: when you stepped away, we had '
            'reached $_stoppedPhrase. Press Resume the '
            'Walkthrough, and we will take it up from that step.';
      case AssistantGuidanceLevel.minimal:
        return '$assistantName, your $roleTitle. Our walk '
            'through your first trade stands unfinished, at '
            '$_stoppedPhrase — press Resume the Walkthrough to '
            'finish it.';
    }
  }

  // ---------------------------------------------------------------------
  // The player's answers, and the walk's hooks. Every method guards
  // the standing it applies to and does nothing outside it, so the
  // pages may call the hooks freely as actions happen.
  // ---------------------------------------------------------------------

  /// Begin the Walkthrough: the walk opens at its first step.
  void acceptOffer() {
    if (!offerStands) {
      return;
    }
    _offerAnswered = true;
    _step = TourStep.enterFloor;
    notifyListeners();
    _recordProgress();
  }

  /// No Thank You: the tour settles for this firm, unbegun.
  void declineOffer() {
    if (!offerStands) {
      return;
    }
    _settle();
  }

  /// Resume the Walkthrough: the walk takes up at the step it
  /// had reached when the firm was left, carrying the facts its
  /// lines speak — the company chosen, the first fill — as they
  /// stood when the walk was left. Steps already completed are
  /// not repeated; the steps that remain read the live engine,
  /// as they always have.
  void acceptResume() {
    if (!resumeOfferStands) {
      return;
    }
    _offerAnswered = true;
    _resumed = true;
    _step = _resumeStep!;
    _chosenCompanyName = _resumeChosenCompanyName;
    _filledCompanyName = _resumeFilledCompanyName;
    _filledShares = _resumeFilledShares;
    _filledCommissionCents = _resumeFilledCommissionCents;
    notifyListeners();
  }

  /// No Thank You at the resume offer: the tour settles for this
  /// firm, for good — the first offer's decline, at the second
  /// asking.
  void declineResume() {
    if (!resumeOfferStands) {
      return;
    }
    _settle();
  }

  /// End the Tour, at any step: the walk closes without penalty
  /// and settles for this firm.
  void endTour() {
    if (!walking) {
      return;
    }
    _settle();
  }

  /// The closing line's Thank You: the walk stands complete, and
  /// settles for this firm.
  void finishClosing() {
    if (!walking || _step != TourStep.closing) {
      return;
    }
    _settle();
  }

  void _settle() {
    _finished = true;
    notifyListeners();
    unawaited(_persistSettled());
  }

  Future<void> _persistSettled() async {
    try {
      await services.preferences.markTourSettled(firmID);
    } catch (_) {
      // The settled state stands in memory for the visit; a
      // preferences write that fails is retried by no one, and
      // the tour does not trouble the player with it — the same
      // reading the Settings page gives its own failed write,
      // minus the page to state it on.
    }
  }

  /// Records where the walk stands, against the firm, in the app
  /// preferences: the step reached, and the facts the later lines
  /// speak. Written as the walk advances, unawaited — the
  /// in-memory standing governs the visit, and the record is what
  /// a return visit reads. A write that fails is retried by no
  /// one and troubles no one, the settled record's own courtesy.
  void _recordProgress() {
    if (!walking || _finished) {
      return;
    }
    unawaited(_persistProgress());
  }

  Future<void> _persistProgress() async {
    try {
      await services.preferences.recordTourProgress(
        firmID,
        <String, Object?>{
          'step': _step.name,
          if (_chosenCompanyName != null)
            'chosenCompany': _chosenCompanyName,
          if (_filledCompanyName != null)
            'filledCompany': _filledCompanyName,
          if (_filledCompanyName != null) 'filledShares': _filledShares,
          if (_filledCompanyName != null)
            'filledCommissionCents': _filledCommissionCents,
        },
      );
    } catch (_) {
      // The visit's standing stands in memory; see the note above.
    }
  }

  /// The Trading Floor opened: the walk steps onto the board.
  void noteFloorOpened() {
    if (walking && _step == TourStep.enterFloor) {
      _step = TourStep.board;
      notifyListeners();
      _recordProgress();
    }
  }

  /// A priced company was chosen on the board.
  void noteCompanyChosen(String companyName) {
    if (!walking) {
      return;
    }
    if (_step == TourStep.board) {
      _chosenCompanyName = companyName;
      _step = TourStep.setQuantity;
      notifyListeners();
      _recordProgress();
    } else if (_step == TourStep.setQuantity &&
        _chosenCompanyName != companyName) {
      // The walk stands at the ticket, and the player has chosen
      // a different name on the board — most plainly on a resumed
      // walk, where the ticket starts empty and the line still
      // names the company carried from the visit before. The
      // walk's company follows the ticket, so the ticket lines
      // speak of the company the ticket carries now. The step
      // itself does not move: choosing was the board step's
      // action, and it stands completed.
      _chosenCompanyName = companyName;
      notifyListeners();
      _recordProgress();
    }
  }

  /// The ticket's quantity was set, by typing or by stepping.
  void noteQuantitySet() {
    if (walking && _step == TourStep.setQuantity) {
      _step = TourStep.buy;
      notifyListeners();
      _recordProgress();
    }
  }

  /// An order filled. The walk may be standing at the board, the
  /// quantity, or the Buy step — a player who trades ahead of the
  /// plaque carries the walk forward with the trade, and the fill
  /// the line speaks of is this one.
  void noteBuyFilled({
    required String companyName,
    required int shares,
    required int commissionCents,
  }) {
    if (!walking) {
      return;
    }
    if (_step == TourStep.board ||
        _step == TourStep.setQuantity ||
        _step == TourStep.buy) {
      _chosenCompanyName ??= companyName;
      _filledCompanyName = companyName;
      _filledShares = shares;
      _filledCommissionCents = commissionCents;
      _step = TourStep.afterFill;
      notifyListeners();
      _recordProgress();
    }
  }

  /// Your Portfolio opened, with the first holding standing in it.
  void notePortfolioOpened() {
    if (walking && _step == TourStep.afterFill) {
      _step = TourStep.portfolio;
      notifyListeners();
      _recordProgress();
    }
  }

  /// The player stepped back from the portfolio to the office.
  void notePortfolioReturned() {
    if (walking && _step == TourStep.portfolio) {
      _step = TourStep.advanceWeek;
      notifyListeners();
      _recordProgress();
    }
  }

  /// The calendar advanced on the floor: the walk comes home to
  /// its closing line.
  void noteWeekAdvanced() {
    if (walking && _step == TourStep.advanceWeek) {
      _step = TourStep.closing;
      notifyListeners();
      _recordProgress();
    }
  }
}

/// The assistant's plaque, standing on a page at [placement]: an
/// offer at the office — the first offer, or the quiet resume on
/// a return visit — or the current step's line where the step
/// speaks on that page. It renders nothing at all — no frame, no
/// spacing — where the tour has nothing to say, so a page that
/// carries it is unchanged when the tour is settled or silent.
///
/// The plaque rebuilds as the tour advances (it listens to the
/// tour itself), and its line stands in a live region, so each new
/// line is announced as it appears. The treatment is static: a
/// brass-framed slip of the ticket paper, the game's established
/// notice form, with no animation.
class AssistantPlaque extends StatelessWidget {
  const AssistantPlaque({
    super.key,
    required this.tour,
    required this.placement,
  });

  final AssistantTour tour;
  final TourPlacement placement;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: tour,
      builder: (BuildContext context, Widget? child) {
        if (!tour.showsAt(placement)) {
          return const SizedBox.shrink();
        }
        final Widget plaque = tour.resumeOfferStands
            ? _buildResumeOffer(context)
            : tour.offerStands
            ? _buildOffer(context)
            : _buildStepPlaque(context);
        switch (placement) {
          case TourPlacement.office:
            return Padding(
              padding: const EdgeInsets.only(bottom: 20),
              child: plaque,
            );
          case TourPlacement.floor:
            return Padding(
              padding: const EdgeInsets.only(top: 18),
              child: plaque,
            );
          case TourPlacement.portfolio:
            return Padding(
              padding: const EdgeInsets.only(top: 20),
              child: plaque,
            );
        }
      },
    );
  }

  /// The offer, in the form the firm's guidance level gives it:
  /// a full panel at full and standard guidance, one quiet line
  /// at minimal.
  Widget _buildOffer(BuildContext context) {
    if (tour.guidance == AssistantGuidanceLevel.minimal) {
      // One quiet line: no panel, no heading — the words and two
      // quiet actions, standing in the office's own flow.
      return Semantics(
        container: true,
        label: 'From ${tour.assistantName}, your ${tour.roleTitle}',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Semantics(
              liveRegion: true,
              child: Text(
                tour.offerLine,
                textAlign: TextAlign.center,
                style: brandSerif(
                  fontSize: 15,
                  color: kInkBrown.withValues(alpha: 0.85),
                  height: 1.45,
                ),
              ),
            ),
            const SizedBox(height: 6),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 8,
              children: <Widget>[
                TextButton(
                  onPressed: tour.acceptOffer,
                  child: const Text('Begin the Walkthrough'),
                ),
                TextButton(
                  onPressed: tour.declineOffer,
                  child: const Text('No Thank You'),
                ),
              ],
            ),
          ],
        ),
      );
    }
    return _plaqueShell(
      context,
      children: <Widget>[
        _plaqueLine(tour.offerLine),
        const SizedBox(height: 14),
        Wrap(
          spacing: 12,
          runSpacing: 10,
          children: <Widget>[
            _TourActionButton(
              label: 'Begin the Walkthrough',
              filled: true,
              onPressed: tour.acceptOffer,
            ),
            _TourActionButton(
              label: 'No Thank You',
              filled: false,
              onPressed: tour.declineOffer,
            ),
          ],
        ),
      ],
    );
  }

  /// The quiet resume offer, in the form the firm's guidance
  /// level gives it: a full panel at full and standard guidance,
  /// one quiet line at minimal — the first offer's own two forms,
  /// carrying the resume line and its two answers.
  Widget _buildResumeOffer(BuildContext context) {
    if (tour.guidance == AssistantGuidanceLevel.minimal) {
      // One quiet line: no panel, no heading — the words and two
      // quiet actions, standing in the office's own flow.
      return Semantics(
        container: true,
        label: 'From ${tour.assistantName}, your ${tour.roleTitle}',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Semantics(
              liveRegion: true,
              child: Text(
                tour.resumeOfferLine,
                textAlign: TextAlign.center,
                style: brandSerif(
                  fontSize: 15,
                  color: kInkBrown.withValues(alpha: 0.85),
                  height: 1.45,
                ),
              ),
            ),
            const SizedBox(height: 6),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 8,
              children: <Widget>[
                TextButton(
                  onPressed: tour.acceptResume,
                  child: const Text('Resume the Walkthrough'),
                ),
                TextButton(
                  onPressed: tour.declineResume,
                  child: const Text('No Thank You'),
                ),
              ],
            ),
          ],
        ),
      );
    }
    return _plaqueShell(
      context,
      children: <Widget>[
        _plaqueLine(tour.resumeOfferLine),
        const SizedBox(height: 14),
        Wrap(
          spacing: 12,
          runSpacing: 10,
          children: <Widget>[
            _TourActionButton(
              label: 'Resume the Walkthrough',
              filled: true,
              onPressed: tour.acceptResume,
            ),
            _TourActionButton(
              label: 'No Thank You',
              filled: false,
              onPressed: tour.declineResume,
            ),
          ],
        ),
      ],
    );
  }

  /// One step of the walk: the assistant's line, and the way out —
  /// End the Tour at every step, and at the closing step the
  /// Thank You that completes the walk.
  Widget _buildStepPlaque(BuildContext context) {
    final String line = tour.lineFor(placement)!;
    final bool closing =
        tour.step == TourStep.closing && placement == TourPlacement.office;
    return _plaqueShell(
      context,
      children: <Widget>[
        _plaqueLine(line),
        const SizedBox(height: 12),
        if (closing)
          _TourActionButton(
            label: 'Thank You',
            filled: true,
            onPressed: tour.finishClosing,
          )
        else
          Align(
            alignment: Alignment.centerLeft,
            child: _TourActionButton(
              label: 'End the Tour',
              filled: false,
              onPressed: tour.endTour,
            ),
          ),
      ],
    );
  }

  /// The plaque's frame: the ticket paper under a brass rule, the
  /// assistant's name and role at its head, and the given body
  /// beneath. The whole plaque is one semantics container labeled
  /// with its speaker, so the guidance reads as one statement from
  /// one person.
  Widget _plaqueShell(BuildContext context, {required List<Widget> children}) {
    return Semantics(
      container: true,
      label: 'From ${tour.assistantName}, your ${tour.roleTitle}',
      child: Container(
        key: const ValueKey<String>('assistant-plaque'),
        decoration: BoxDecoration(
          color: _kPlaquePaper,
          border: Border.all(color: kBrassGold, width: 1.5),
          borderRadius: BorderRadius.circular(6),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(
              '${tour.assistantName} · ${tour.roleTitle}',
              style: brandSerif(
                fontSize: 12.5,
                color: kInkBrown.withValues(alpha: 0.75),
                fontWeight: FontWeight.w600,
                letterSpacing: 2,
              ),
            ),
            const SizedBox(height: 8),
            ...children,
          ],
        ),
      ),
    );
  }

  /// A line of the walk, standing in a live region so it is
  /// announced as it appears.
  Widget _plaqueLine(String line) {
    return Semantics(
      liveRegion: true,
      child: Text(
        line,
        style: brandSerif(fontSize: 15.5, color: kInkBrown, height: 1.45),
      ),
    );
  }
}

/// One of the plaque's actions, in the house plaque style: cream
/// paper and a brass frame, or the era green fill with cream ink
/// for the action the walk commends. Mirrors the founding pages'
/// plaque buttons; Dart privacy is per library, and the styling is
/// the one house style.
class _TourActionButton extends StatelessWidget {
  const _TourActionButton({
    required this.label,
    required this.filled,
    required this.onPressed,
  });

  final String label;
  final bool filled;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      onTap: onPressed,
      child: ExcludeSemantics(
        child: ElevatedButton(
          onPressed: onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: filled ? kEraGreen : kPaperCream,
            foregroundColor: filled ? kPaperCream : kInkBrown,
            elevation: 0,
            side: const BorderSide(color: kBrassGold, width: 1.5),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(6),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
            textStyle: brandSerif(fontSize: 15.5),
          ),
          child: Text(label),
        ),
      ),
    );
  }
}
