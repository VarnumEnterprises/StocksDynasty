// Stocks Dynasty — Your Firms.
//
// The list of the player's saved firms, implementing approved
// Mockup 17 (v4 form): the five-column table — Firm | Head Broker |
// Date Reached | Net Worth | Actions — under the standing table
// rules recorded with Mockup 8 (uniform borders on every column,
// plain one-line headers, uniform row heights, long names wrapping
// onto two lines inside them). Net Worth carries a plain figure
// only; Actions carries exactly two controls on every row — the
// green Continue plaque and the smaller red Remove button. Below
// the table stands the Found a New Firm plaque, and the foot of
// the page carries the mockup's line: "Each firm keeps its own
// book, its own brokers, and its own century."
//
// Every figure is computed from the save itself against the
// bundled pack: Net Worth is the save's own portfolio valued by
// the engine — cash plus holdings at the prices visible on the
// save's date (Portfolio.netWorthCents) — never a stored number
// the game would have to trust. Date Reached is the save's
// in-game date. A save file that cannot be read is named as
// unreadable on the page and left exactly as it stands.

import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:stocks_dynasty_engine/stocks_dynasty_engine.dart';

import 'bankruptcy.dart';
import 'bankruptcy_state.dart';
import 'brand.dart';
import 'client_state.dart';
import 'client_trading.dart';
import 'circle_state.dart';
import 'clients.dart';
import 'company.dart';
import 'data_set.dart';
import 'era_state.dart';
import 'founding.dart';
import 'house.dart';
import 'house_state.dart';
import 'news.dart';
import 'offering_state.dart';
import 'offerings.dart';
import 'rivals_state.dart';
import 'saves.dart';
import 'staffing.dart';
import 'tray_state.dart';
import 'tutorial.dart';
import 'variation.dart';
import 'venture_state.dart';
import 'ventures.dart';

/// A plain era-dressed message dialog, in the founding flow's
/// established form: a serif title, the message, and one way back.
Future<void> showPlainMessage(
  BuildContext context, {
  required String title,
  required String message,
}) async {
  await showDialog<void>(
    context: context,
    builder: (BuildContext dialogContext) {
      return AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: <Widget>[
          TextButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
            },
            child: const Text('Back'),
          ),
        ],
      );
    },
  );
}

/// Restores one saved firm against the bundled pack and opens its
/// office, under a fresh session. The pack identity is checked
/// before the engine is built: a save made against a different
/// market record opens a plain statement of the fact instead, and
/// the file is left untouched. A pack that cannot be loaded is
/// stated the same way — the engine never stands on invented data.
///
/// The restored firm carries its assistant tour, built here
/// against the restored engine (lib/tutorial.dart): the tour
/// reads its records as the office opens, and the records decide
/// what stands in the office — a firm whose tour stands settled
/// is never approached; a firm whose walk stands unfinished,
/// left when the firm was last put down, is offered the quiet
/// resume on this arrival; a firm never toured is offered the
/// walk itself.
Future<void> openSavedFirm(
  BuildContext context, {
  required SaveServices services,
  required GameSave save,
}) async {
  // The firm's century is resolved before anything loads
  // (Decisions 136 and 137): the firm's own data set record
  // stands first (lib/saves.dart); a firm whose save predates
  // the record — or whose record cannot be read — is read by
  // the pack identity its save already carries, so the firm is
  // never refused for its record's sake. The run stands on the
  // resolved set from here, so every load the restore makes is
  // a reading of the firm's own century and no restored game
  // ever mixes sets.
  GameDataSet? recorded;
  try {
    recorded = await services.store.loadDataSetRecord(save.firmID);
  } catch (_) {
    recorded = null;
  }
  final GameDataSet dataSet = recorded ?? dataSetForPackID(save.packID);
  standOnDataSet(dataSet);
  // A firm whose century's founding pack has not landed cannot
  // open, and the standing is stated plainly at the door, in
  // the set's own name: the saved firm is left untouched, as
  // the founding leaves an unopened firm unfounded.
  if (!await dataSetFoundingPackStandsLanded(dataSet)) {
    if (context.mounted) {
      await showPlainMessage(
        context,
        title: dataSet.presentationName,
        message:
            'The first pack of the ${dataSet.presentationName} has '
            'not landed yet, so this firm cannot open. The saved '
            'firm has been left untouched.',
      );
    }
    return;
  }
  // The firm's pack sequence is read beside its century
  // (the playthrough fix build): the packs the firm has
  // stood on, in the order it stood on them, in the store's
  // own record (lib/saves.dart). A firm whose save predates
  // the record — or whose record cannot be read — stands on
  // the one pack its save names: before the record existed
  // the game stood on one pack for the whole of a game, so
  // the save's own pack identity is its whole sequence.
  List<String>? recordedSequence;
  try {
    recordedSequence = await services.store.loadPackSequenceRecord(
      save.firmID,
    );
  } catch (_) {
    recordedSequence = null;
  }
  final List<String> sequence = recordedSequence ?? <String>[save.packID];
  // The pack check the restore has always made, read
  // against the sequence: the sequence must belong to the
  // firm's century entire, and the save's own pack identity
  // must be the pack the sequence stands on. A save that
  // disagrees with its sequence, or a sequence naming
  // another set's pack, is a firm of a different market
  // record, and it is refused below as it always has been —
  // the check is reworked to the sequence, not removed.
  bool sequenceStands = sequence.isNotEmpty && sequence.last == save.packID;
  if (sequenceStands) {
    for (final String entry in sequence) {
      if (!packBelongsToSet(dataSet, entry)) {
        sequenceStands = false;
        break;
      }
    }
  }
  if (!sequenceStands) {
    if (context.mounted) {
      await showPlainMessage(
        context,
        title: 'Saved Firm',
        message:
            'This saved firm belongs to a different market record '
            'than the data bundled with the game, so it cannot be '
            'opened. The saved firm has been left untouched.',
      );
    }
    return;
  }
  // The pack the firm stands on — the sequence's last pack —
  // loaded by its own road: the founding pack through the
  // founding load, an era pack through the era load.
  final int? standingEraIndex = eraIndexOfPackID(dataSet, sequence.last);
  MarketDataPack pack;
  try {
    pack = standingEraIndex == null
        ? await loadFoundingPack(dataSet)
        : await loadEraPack(dataSet, standingEraIndex);
  } catch (_) {
    if (context.mounted) {
      await showPlainMessage(
        context,
        title: 'Market Data',
        message:
            'The bundled market data could not be loaded, so the '
            'firm cannot open yet.',
      );
    }
    return;
  }
  if (!context.mounted) {
    return;
  }
  // The morning paper's deck warms beside the pack (Decision 83):
  // a restored firm prints no paper for the dates behind it, but
  // its next step prints its morning's, and the deck stands ready
  // for it. The load is the founding flow's own; a failure is not
  // stated here — the step that reads the deck proceeds without a
  // paper rather than trouble the restore with it.
  loadNewsDeck().ignore();
  // The company descriptions warm beside the deck, for the same
  // reason: a restored firm's company pages read the file the
  // founding gate proved, and it stands ready for them.
  loadCompanyDescriptions().ignore();
  // The client roster warms beside the descriptions, for the
  // same reason: a restored firm's client book is read against
  // it below, and its pages read it as they open.
  loadClientRoster().ignore();
  // The line banks warm beside the roster, for the same reason:
  // a restored firm's tray is read against them below, and the
  // tray and the conversation draw every word from them.
  loadLineBanks().ignore();
  if (save.packID != pack.packID || save.packVersion != pack.packVersion) {
    await showPlainMessage(
      context,
      title: 'Saved Firm',
      message:
          'This saved firm belongs to a different market record '
          'than the data bundled with the game, so it cannot be '
          'opened. The saved firm has been left untouched.',
    );
    return;
  }
  // The era's own pack, where it stands further along the
  // chain (the playthrough fix build): a firm whose save
  // stands in a later era than the pack it stands on — a
  // save written before the packs chained, standing on its
  // founding pack deep into a later era — is re-seated on
  // its era's pack at this restore, and the sequence takes
  // the pack up. A pack that has not landed, or that does
  // not carry its era's own identity, leaves the firm on
  // the pack it stands on, exactly as it stood.
  final int eraIndex = eraForYear(save.clock.currentDate.year).index;
  final int standingPosition = packChainPosition(dataSet, pack.packID) ?? -1;
  if (eraIndex > standingPosition &&
      await eraPackStandsLanded(dataSet, eraIndex)) {
    try {
      final MarketDataPack eraPack = await loadEraPack(dataSet, eraIndex);
      if (eraPack.packID == eraPackID(dataSet, eraIndex)) {
        pack = eraPack;
        sequence.add(eraPack.packID);
      }
    } catch (_) {
      // The era pack could not be read: the firm carries on
      // on the pack it stands on.
    }
  }
  final GameEngine engine = GameEngine.restoring(save: save, pack: pack);
  final FirmSession session = FirmSession(
    engine: engine,
    firmName: save.firmName,
    firmID: save.firmID,
    services: services,
  );
  // The restored firm stands in its own century (Decisions 136
  // and 137): the set resolved at the door rides the session, so
  // the record is written beside the save on every write from
  // here, and the firm is never carried into the other set.
  session.dataSet = dataSet;
  // The restored firm's pack sequence rides the session
  // beside its century (the playthrough fix build): the
  // sequence the restore read and checked — with the era's
  // pack taken up where the restore re-seated the firm on
  // it — written beside the save on every write from here,
  // and lengthened at each changeover the firm crosses.
  session.packSequence = sequence;
  // The restored firm's client book stands beside its save (the
  // clients build, lib/client_state.dart): the saved book is read
  // back and reconciled to the save's standing morning, so the
  // clients stand exactly as they were left. A firm whose save
  // predates the book — or whose book cannot be read — is never
  // refused for its book's sake: it opens with a book seated at
  // its standing date under its own difficulty, with no history
  // invented behind it. A roster that cannot be read leaves the
  // session without a book rather than seat one from nothing;
  // the founding gate has already proven the file in any run
  // that founded a firm, and the client pages state a book that
  // is not standing plainly.
  try {
    final ClientRoster roster = await loadClientRoster();
    ClientBookState? book;
    try {
      book = await services.store.loadClientBook(save.firmID);
    } catch (_) {
      book = null;
    }
    book ??= seedClientBook(
      roster: roster,
      difficulty: save.config.difficulty,
      openedOn: save.clock.currentDate,
    );
    reconcileClientBook(book, roster, save.clock.currentDate);
    session.clientBook = book;
    session.turnObserver = () {
      final ClientBookState? standing = session.clientBook;
      if (standing != null) {
        reconcileClientBook(standing, roster, engine.clock.currentDate);
      }
    };
  } catch (_) {
    // The roster could not be read: the firm opens without a
    // book, as firms opened before this build.
  }
  // The restored firm's message tray stands beside its book
  // (the tray build, lib/tray_state.dart), under the book's own
  // discipline: the saved tray is read back as it was left; a
  // firm whose save predates the tray — or whose tray cannot be
  // read — opens with a tray seated at its standing date, empty,
  // inventing no letters behind itself. A book or banks that
  // cannot be read leaves the session without a tray rather
  // than seat one from nothing; the tray's pages state a tray
  // that is not standing plainly, and the firm is never refused
  // for its tray's sake. Where the tray stands, the turn
  // observer is extended to bring it forward with the book.
  try {
    final ClientBookState? book = session.clientBook;
    if (book != null) {
      final ClientRoster roster = await loadClientRoster();
      final LineBanks banks = await loadLineBanks();
      MessageTrayState? tray;
      try {
        tray = await services.store.loadMessageTray(save.firmID);
      } catch (_) {
        tray = null;
      }
      tray ??= seedMessageTray(openedOn: save.clock.currentDate);
      session.messageTray = tray;
      final void Function()? bookObserver = session.turnObserver;
      session.turnObserver = () {
        bookObserver?.call();
        // The staffing judgment stands between the book and
        // the tray on the restore as at the founding (the
        // staffing build, Decision 34): the household is read
        // as it stands at the call — the house block below
        // seats it before any turn is taken — and where no
        // household stands, the judgment waits for the house
        // block's own wiring.
        final ClientBookState? staffedBook = session.clientBook;
        final HouseState? staffedHouse = session.house;
        if (staffedBook != null && staffedHouse != null) {
          reconcileStaffing(
            house: staffedHouse,
            book: staffedBook,
            roster: roster,
            today: engine.clock.currentDate,
            tray: session.messageTray,
            banks: banks,
            firmSeed: engine.config.seed,
            rivals: session.rivals,
          );
        }
        final ClientBookState? standingBook = session.clientBook;
        final MessageTrayState? standingTray = session.messageTray;
        if (standingBook != null && standingTray != null) {
          reconcileTray(
            tray: standingTray,
            book: standingBook,
            roster: roster,
            banks: banks,
            world: TrayWorld(
              firmSeed: engine.config.seed,
              firmName: save.firmName,
              firmCashCents: engine.firmPortfolio.cashCents,
              pack: pack,
            ),
            today: engine.clock.currentDate,
          );
        }
      };
    }
  } catch (_) {
    // The tray could not be seated: the firm opens without one,
    // as firms opened before this build.
  }
  // The restored firm's house stands beside its tray (the
  // house economics build, lib/house_state.dart), under the
  // tray's own discipline: the saved household is read back as
  // it was left; a firm whose save predates the household — or
  // whose household cannot be read — opens with a household
  // seated at its standing date, its roster holding the head
  // broker alone, inventing no paydays, no owing, and no
  // fixtures behind itself. The firm is never refused for its
  // household's sake. Where the household stands, the turn
  // settler settles its payroll ahead of the turn's observers
  // — with the tray and its banks where they stand, for the
  // settlement's memorandum, and without them where they do
  // not: the settlement itself never waits on the tray.
  try {
    HouseState? house;
    try {
      house = await services.store.loadHouseState(save.firmID);
    } catch (_) {
      house = null;
    }
    house ??= seedHouseState(
      openedOn: save.clock.currentDate,
      headBrokerName: engine.headBroker.customization.displayName,
    );
    session.house = house;
    LineBanks? banks;
    try {
      banks = await loadLineBanks();
    } catch (_) {
      banks = null;
    }
    final LineBanks? standingBanks = banks;
    // The rosters the client accounts' settlement reads its
    // urged settlements against (the playthrough fix build),
    // warmed beside the banks: a roster that cannot be read
    // leaves the settlement's money standing — the accounts
    // still settle — with the urged side waiting for a
    // reading that stands.
    ClientRoster? settlerRoster;
    try {
      settlerRoster = await loadClientRoster();
    } catch (_) {
      settlerRoster = null;
    }
    CircleRoster? settlerCircleRoster;
    try {
      settlerCircleRoster = await loadCircleRoster();
    } catch (_) {
      settlerCircleRoster = null;
    }
    final ClientRoster? standingRoster = settlerRoster;
    final CircleRoster? standingCircleRoster = settlerCircleRoster;
    session.turnSettler = () {
      final HouseState? standingHouse = session.house;
      if (standingHouse != null) {
        settleHousePayroll(
          engine: engine,
          house: standingHouse,
          today: engine.clock.currentDate,
          tray: session.messageTray,
          banks: standingBanks,
          firmSeed: engine.config.seed,
        );
        // The fixture leases settle after the payroll in the
        // same chain (lib/house.dart).
        settleFixtureLeases(
          engine: engine,
          house: standingHouse,
          today: engine.clock.currentDate,
          tray: session.messageTray,
          banks: standingBanks,
          firmSeed: engine.config.seed,
        );
      }
      // The client accounts settle in the same chain (the
      // playthrough fix build), as at the founding: their
      // own crossings credited to their own accounts, and
      // the circle's over the same interval.
      final ClientBookState? standingBook = session.clientBook;
      if (standingBook != null) {
        final ({GameDate from, GameDate through})? settled =
            settleClientBookAccounts(
              engine: engine,
              book: standingBook,
              roster: standingRoster,
              today: engine.clock.currentDate,
            );
        final InnerCircleState? standingCircle = session.circle;
        if (settled != null && standingCircle != null) {
          settleCircleAccounts(
            engine: engine,
            circle: standingCircle,
            circleRoster: standingCircleRoster,
            from: settled.from,
            through: settled.through,
          );
        }
      }
    };
    // The firm's bankruptcy record restores beside the
    // household (the bankruptcy build), under the same
    // discipline: its events, its watch, and a judgment
    // standing unchosen all come back with the firm — a
    // judgment restored is presented by the office as it
    // opens (lib/founding.dart) — and a record that cannot
    // be read seats a fresh one, the firm's falls belonging
    // to its record. The judge is wired wherever the record
    // stands, and reads nothing where the household does
    // not stand.
    try {
      session.bankruptcy = await services.store.loadBankruptcyState(
        save.firmID,
      );
    } catch (_) {
      session.bankruptcy = BankruptcyState();
    }
    wireBankruptcyJudge(session, standingBanks);
    // The staffing judgment's second door (the staffing
    // build, Decision 34): the tray block above wires it
    // ahead of the tray where the tray stands, and this
    // wiring stands behind that one — the judgment is
    // monthly and seats its month at its first running, so
    // the second call of a turn reads the seated month and
    // moves nothing. Where the tray never stood, this call
    // is the judgment's only road, and it runs without the
    // tray's memoranda, as the settlement runs without them:
    // the capacity is judged, and only the noting waits.
    ClientRoster? staffingRoster;
    try {
      staffingRoster = await loadClientRoster();
    } catch (_) {
      staffingRoster = null;
    }
    if (staffingRoster != null) {
      final ClientRoster roster = staffingRoster;
      final void Function()? standingObserver = session.turnObserver;
      session.turnObserver = () {
        standingObserver?.call();
        final ClientBookState? book = session.clientBook;
        final HouseState? standingHouse = session.house;
        if (book != null && standingHouse != null) {
          reconcileStaffing(
            house: standingHouse,
            book: book,
            roster: roster,
            today: engine.clock.currentDate,
            tray: session.messageTray,
            banks: standingBanks,
            firmSeed: engine.config.seed,
            rivals: session.rivals,
          );
        }
      };
    }
  } catch (_) {
    // The household could not be seated: the firm opens without
    // one, as firms opened before this build.
  }
  // The restored firm's inner circle stands beside its
  // bankruptcy record (the inner circle build, lib/
  // circle_state.dart), under the record's own discipline:
  // the saved circle is read back as it was left — its
  // members, their counsels, the introductions' stamps, the
  // withdrawals; a firm whose save predates the circle — or
  // whose circle cannot be read — opens with a fresh circle
  // seated at its standing date, no member met and no
  // introduction stamped behind itself. The firm is never
  // refused for its circle's sake. Where the circle stands,
  // the turn observer is extended to bring it forward after
  // the tray, as at the founding; the reconciliation reads
  // the book, the tray, and the household as they stand at
  // the call, and waits where any of them does not stand.
  try {
    InnerCircleState? circle;
    try {
      circle = await services.store.loadCircleState(save.firmID);
    } catch (_) {
      circle = null;
    }
    circle ??= seedInnerCircle(openedOn: save.clock.currentDate);
    session.circle = circle;
    ClientRoster? clientRoster;
    CircleRoster? circleRoster;
    LineBanks? circleBanks;
    try {
      clientRoster = await loadClientRoster();
      circleRoster = await loadCircleRoster();
      circleBanks = await loadLineBanks();
    } catch (_) {
      clientRoster = null;
      circleRoster = null;
      circleBanks = null;
    }
    if (clientRoster != null && circleRoster != null && circleBanks != null) {
      final ClientRoster standingClientRoster = clientRoster;
      final CircleRoster standingCircleRoster = circleRoster;
      final LineBanks standingBanks = circleBanks;
      final void Function()? standingObserver = session.turnObserver;
      session.turnObserver = () {
        standingObserver?.call();
        final ClientBookState? book = session.clientBook;
        final MessageTrayState? tray = session.messageTray;
        final InnerCircleState? standingCircle = session.circle;
        if (book != null && tray != null && standingCircle != null) {
          reconcileInnerCircle(
            circle: standingCircle,
            circleRoster: standingCircleRoster,
            book: book,
            clientRoster: standingClientRoster,
            tray: tray,
            banks: standingBanks,
            engine: engine,
            house: session.house,
            bankruptcy: session.bankruptcy,
            today: engine.clock.currentDate,
            rivals: session.rivals,
          );
        }
      };
    }
  } catch (_) {
    // The circle could not be seated: the firm opens without
    // one, as firms opened before this build.
  }
  // The restored firm's venture book stands beside its
  // circle (the venture desk build, lib/venture_state.dart),
  // under the circle's own discipline: the saved book is read
  // back as it was left — its holdings, their stages landed,
  // the offers passed; a firm whose save predates the desk —
  // or whose book cannot be read — opens with the standing
  // book seated at its standing date, at the drawing's
  // standings, inventing no landings behind itself: the
  // seeded standing already carries the stages the date has
  // earned, and the stages ahead of it land as their mornings
  // come. The firm is never refused for its venture book's
  // sake. Where the book stands, the turn observer is
  // extended to bring it forward after the circle and ahead
  // of the era record, as at the founding; the reconciliation
  // lays its memoranda where the tray and the banks stand.
  try {
    VentureBookState? ventureBook;
    try {
      ventureBook = await services.store.loadVentureBook(save.firmID);
    } catch (_) {
      ventureBook = null;
    }
    ventureBook ??= seedVentureBook(openedOn: save.clock.currentDate);
    session.ventures = ventureBook;
    // The house's own offering reseats with its book (the
    // staged build, Dec 16, 2026): its record is synthesized
    // from the bankruptcy record's own carried figures — the
    // taking morning and the offering's two sums are all the
    // synthesis reads — and stands in the catalog's seat for
    // the session. A holding taken under the staged form
    // already stands on the saved book, and only the record
    // reseats; a firm whose offering settled whole at its
    // taking under the form built before this one carries
    // no holding, and seats it here with every stage counted
    // landed behind the seating, so its book states the
    // offering as it stands and no figure moves twice.
    final BankruptcyState? standingBankruptcy = session.bankruptcy;
    if (standingBankruptcy?.publicFormOn != null) {
      seatOwnOfferingOnBook(
        book: ventureBook,
        firmName: save.firmName,
        takenOn: standingBankruptcy!.publicFormOn!,
        proceedsCents: standingBankruptcy.offeringProceedsCents,
        primaryCents: standingBankruptcy.offeringPrimaryCents,
        settledAtTaking: !standingBankruptcy.offeringStaged,
      );
    }
    LineBanks? ventureBanks;
    try {
      ventureBanks = await loadLineBanks();
    } catch (_) {
      ventureBanks = null;
    }
    final LineBanks? standingVentureBanks = ventureBanks;
    final void Function()? standingObserver = session.turnObserver;
    session.turnObserver = () {
      standingObserver?.call();
      final VentureBookState? standingBook = session.ventures;
      if (standingBook != null) {
        reconcileVentures(
          book: standingBook,
          engine: engine,
          today: engine.clock.currentDate,
          tray: session.messageTray,
          banks: standingVentureBanks,
          firmSeed: engine.config.seed,
        );
      }
    };
  } catch (_) {
    // The venture book could not be seated: the firm opens
    // without one, as firms opened before this build.
  }
  // The restored firm's New Issues book stands beside its
  // venture book (the 0.15.x line, lib/offering_state.dart),
  // under the venture book's own discipline: the saved book
  // is read back as it was left — its participations, their
  // standings, the offers passed; a firm whose save predates
  // the desk — or whose book cannot be read — opens with an
  // empty book seated at its standing date, the desk's
  // population standing in the pack and no landing invented
  // behind the seating. The firm is never refused for its
  // offering book's sake. Where the book stands, the turn
  // observer is extended to bring it forward with the
  // venture book and ahead of the era record, as at the
  // founding; the reconciliation lays its memoranda where
  // the tray and the banks stand.
  try {
    OfferingBookState? offeringBook;
    try {
      offeringBook = await services.store.loadOfferingBook(save.firmID);
    } catch (_) {
      offeringBook = null;
    }
    offeringBook ??= seedOfferingBook(openedOn: save.clock.currentDate);
    session.offerings = offeringBook;
    LineBanks? offeringBanks;
    try {
      offeringBanks = await loadLineBanks();
    } catch (_) {
      offeringBanks = null;
    }
    final LineBanks? standingOfferingBanks = offeringBanks;
    final void Function()? standingObserver = session.turnObserver;
    session.turnObserver = () {
      standingObserver?.call();
      final OfferingBookState? standingBook = session.offerings;
      if (standingBook != null) {
        reconcileOfferings(
          book: standingBook,
          engine: engine,
          clientBook: session.clientBook,
          today: engine.clock.currentDate,
          tray: session.messageTray,
          banks: standingOfferingBanks,
          firmSeed: engine.config.seed,
        );
      }
    };
  } catch (_) {
    // The New Issues book could not be seated: the firm opens
    // without one, as firms opened before this build.
  }
  // The restored firm's era record stands beside its circle
  // (the era report card build, lib/era_state.dart), under the
  // circle's own discipline: the saved record is read back as
  // it was left — its baselines, its closed eras, its
  // generations, a changeover standing unjudged where one
  // stands; a firm whose save predates the record — or whose
  // record cannot be read — opens with a fresh record seated
  // at its standing date, its baselines read from the state as
  // it stands, so the card's era-so-far opens with the era the
  // firm already stands in and no boundary is invented behind
  // it. The firm is never refused for its record's sake. Where
  // the record stands, the turn observer is extended to bring
  // it forward last of all, after the circle, as at the
  // founding.
  try {
    EraState? era;
    try {
      era = await services.store.loadEraState(save.firmID);
    } catch (_) {
      era = null;
    }
    era ??= seedEraState(
      engine: engine,
      openedOn: save.clock.currentDate,
      book: session.clientBook,
      circle: session.circle,
    );
    session.era = era;
    final void Function()? standingObserver = session.turnObserver;
    session.turnObserver = () {
      standingObserver?.call();
      final EraState? standingEra = session.era;
      if (standingEra != null) {
        reconcileEraState(
          era: standingEra,
          engine: engine,
          book: session.clientBook,
          circle: session.circle,
        );
      }
    };
  } catch (_) {
    // The era record could not be seated: the firm opens
    // without one, as firms opened before this build.
  }
  // The restored firm's street stands beside its era record
  // (the rivals build, lib/rivals_state.dart), under the
  // circle's own discipline: the saved street is read back as
  // it was left — its houses, its ledger of inheritances; a
  // firm whose save predates the rivals — every firm founded
  // before this build — opens with a street seated from the
  // rival count its standing save already carries, none for
  // every such firm, and the seating is marked as standing
  // from the save's own count, so the Other Houses page
  // states an empty street honestly. The firm is never
  // refused for its street's sake, and the observers above
  // read the street as it stands at the call, as they read
  // the household.
  try {
    RivalsState? rivals;
    try {
      rivals = await services.store.loadRivalsState(save.firmID);
    } catch (_) {
      rivals = null;
    }
    if (rivals == null) {
      RivalRoster? rivalRoster;
      try {
        rivalRoster = await loadRivalRoster();
      } catch (_) {
        rivalRoster = null;
      }
      if (rivalRoster != null) {
        rivals = seatRivals(
          roster: rivalRoster,
          firmSeed: engine.config.seed,
          count: engine.config.rivalCount,
          seatedOn: save.clock.currentDate,
          fromStandingConfig: true,
        );
      }
    }
    session.rivals = rivals;
  } catch (_) {
    // The street could not be seated: the firm opens without
    // one, as firms opened before this build.
  }
  // The restored firm's assistant tour, built against the
  // restored engine beside the session: its records read runs
  // alongside the opening, the way the founding's does, and the
  // office it opens in carries whatever the records call for —
  // the quiet resume for an unfinished walk, the walk itself for
  // a firm never toured, and nothing for a settled firm.
  final AssistantTour tour = AssistantTour(
    engine: engine,
    firmID: save.firmID,
    services: services,
    recordsPending: true,
  );
  unawaited(tour.load());
  await session.open(saveFirst: false);
  if (!context.mounted) {
    await session.close();
    return;
  }
  await Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (BuildContext context) {
        return OfficePage(session: session, tour: tour);
      },
    ),
  );
  await session.close();
}

class YourFirmsPage extends StatefulWidget {
  const YourFirmsPage({super.key});

  @override
  State<YourFirmsPage> createState() => _YourFirmsPageState();
}

class _YourFirmsPageState extends State<YourFirmsPage> {
  SaveServices get _services => resolveSaveServices();

  bool _loading = true;
  String? _loadError;
  MarketDataPack? _pack;
  FirmListResult? _result;

  /// Each listed firm's century, by firm id (Decisions 136 and
  /// 137): resolved at the reload from the firm's own data set
  /// record, or from its save's pack identity where no record
  /// stands, so every firm in the book is valued on its own
  /// set's pack and no firm is ever valued on the other
  /// century's record.
  final Map<String, GameDataSet> _firmSets = <String, GameDataSet>{};

  /// The Invented Century's founding pack, where a firm of that
  /// set stands in the book and the pack stands landed: loaded
  /// beside the historical pack at the reload, for those firms'
  /// valuation alone. Null where no such firm stands, or where
  /// the pack could not be read — those rows state the standing
  /// plainly in place of a figure.
  MarketDataPack? _inventedPack;

  /// Each listed firm's standing pack, by firm id, where the
  /// firm stands on an era pack past its set's founding pack
  /// (the playthrough fix build): resolved at the reload from
  /// the firm's own pack sequence record, so a firm that has
  /// crossed its changeovers is valued on the pack it stands
  /// on — its holdings at its own era's prices — and not on
  /// the founding record it left behind. A firm whose
  /// standing pack could not be read is valued on its set's
  /// founding pack, as every firm was before this build.
  final Map<String, MarketDataPack> _firmStandingPacks =
      <String, MarketDataPack>{};

  @override
  void initState() {
    super.initState();
    unawaited(_reload());
  }

  Future<void> _reload() async {
    setState(() {
      _loading = true;
      _loadError = null;
    });
    final MarketDataPack pack;
    try {
      pack = await loadStarterPack();
    } catch (_) {
      if (mounted) {
        setState(() {
          _loading = false;
          _loadError =
              'The bundled market data could not be loaded, so the '
              'firms cannot be valued yet.';
        });
      }
      return;
    }
    final FirmListResult result;
    try {
      result = await _services.store.listFirms();
    } catch (_) {
      if (mounted) {
        setState(() {
          _loading = false;
          _loadError =
              'The saved firms could not be read just now. Nothing '
              'has been changed.';
        });
      }
      return;
    }
    // Each firm's century is resolved beside its listing
    // (Decisions 136 and 137): the firm's own record first, its
    // save's pack identity where no record stands — the same
    // reading the restore makes at the door. A firm of the
    // Invented Century is valued on that set's own pack, loaded
    // here only where such a firm stands in the book; a pack
    // that cannot be read leaves those rows stating the
    // standing plainly, and never troubles the rest of the book.
    final Map<String, GameDataSet> firmSets = <String, GameDataSet>{};
    bool anyInvented = false;
    for (final SavedFirm firm in result.firms) {
      GameDataSet? recorded;
      try {
        recorded = await _services.store.loadDataSetRecord(firm.save.firmID);
      } catch (_) {
        recorded = null;
      }
      final GameDataSet set =
          recorded ?? dataSetForPackID(firm.save.packID);
      firmSets[firm.save.firmID] = set;
      if (set == GameDataSet.inventedCentury) {
        anyInvented = true;
      }
    }
    MarketDataPack? inventedPack;
    if (anyInvented) {
      try {
        inventedPack = await loadFoundingPack(GameDataSet.inventedCentury);
      } catch (_) {
        inventedPack = null;
      }
    }
    // Each firm's standing pack is resolved beside its
    // century (the playthrough fix build): the last pack of
    // the firm's own sequence, loaded where it is an era pack
    // past the founding pack. A sequence that cannot be read
    // leaves the firm on its save's own identity, and a pack
    // that cannot be read leaves the row to the founding
    // pack's valuation, as it always stood.
    final Map<String, MarketDataPack> firmStandingPacks =
        <String, MarketDataPack>{};
    for (final SavedFirm firm in result.firms) {
      final GameDataSet set = firmSets[firm.save.firmID]!;
      String standingID = firm.save.packID;
      try {
        final List<String>? sequence = await _services.store
            .loadPackSequenceRecord(firm.save.firmID);
        if (sequence != null && sequence.isNotEmpty) {
          standingID = sequence.last;
        }
      } catch (_) {
        // The save's own pack identity stands, as above.
      }
      final int? eraIndex = eraIndexOfPackID(set, standingID);
      if (eraIndex != null && standingID != foundingPackID(set)) {
        try {
          firmStandingPacks[firm.save.firmID] = await loadEraPack(
            set,
            eraIndex,
          );
        } catch (_) {
          // The founding pack values the row, as it always has.
        }
      }
    }
    if (mounted) {
      setState(() {
        _loading = false;
        _pack = pack;
        _result = result;
        _firmSets
          ..clear()
          ..addAll(firmSets);
        _inventedPack = inventedPack;
        _firmStandingPacks
          ..clear()
          ..addAll(firmStandingPacks);
      });
    }
  }

  Future<void> _continueFirm(GameSave save) async {
    await openSavedFirm(context, services: _services, save: save);
    if (mounted) {
      await _reload();
    }
  }

  Future<void> _removeFirm(GameSave save) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Remove This Firm'),
          content: Text(
            'Remove ${save.firmName} from the book? The saved '
            'record will be deleted, and the firm cannot be '
            'opened again.',
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop(false);
              },
              child: const Text('Keep the Firm'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop(true);
              },
              style: TextButton.styleFrom(foregroundColor: kEraDeepRust),
              child: const Text('Remove'),
            ),
          ],
        );
      },
    );
    if (confirmed != true || !mounted) {
      return;
    }
    try {
      await _services.store.deleteFirm(save.firmID);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'The firm could not be removed just now. Its record '
              'still stands.',
            ),
          ),
        );
      }
      return;
    }
    // The firm's client book goes with its save: a book left
    // standing for a firm that no longer stands would be read
    // back by a later firm of the same name's id. The removal
    // itself has already landed; a book that cannot be removed
    // is left rather than resurrect the firm over it.
    try {
      await _services.store.deleteClientBook(save.firmID);
    } catch (_) {
      // Best effort only, as stated above.
    }
    // The firm's message tray goes with its book, on the same
    // terms: best effort, and never a reason to resurrect the
    // firm over a companion file.
    try {
      await _services.store.deleteMessageTray(save.firmID);
    } catch (_) {
      // Best effort only, as stated above.
    }
    // The firm's house state goes with its tray, on the same
    // terms.
    try {
      await _services.store.deleteHouseState(save.firmID);
    } catch (_) {
      // Best effort only, as stated above.
    }
    // The firm's bankruptcy record goes with its household,
    // on the same terms. The dynasty's Legacy record is NOT
    // among the companions removed: it is the record of
    // every closed book, and it outlives the firms it names
    // (lib/bankruptcy_state.dart).
    try {
      await _services.store.deleteBankruptcyState(save.firmID);
    } catch (_) {
      // Best effort only, as stated above.
    }
    // The firm's inner circle goes with its bankruptcy
    // record, on the same terms.
    try {
      await _services.store.deleteCircleState(save.firmID);
    } catch (_) {
      // Best effort only, as stated above.
    }
    // The firm's era record goes with its circle, on the
    // same terms.
    try {
      await _services.store.deleteEraState(save.firmID);
    } catch (_) {
      // Best effort only, as stated above.
    }
    // The firm's street goes with its era record, on the
    // same terms.
    try {
      await _services.store.deleteRivalsState(save.firmID);
    } catch (_) {
      // Best effort only, as stated above.
    }
    // The firm's venture book goes with its street, on the
    // same terms.
    try {
      await _services.store.deleteVentureBook(save.firmID);
    } catch (_) {
      // Best effort only, as stated above.
    }
    // The firm's New Issues book goes with its venture book,
    // on the same terms.
    try {
      await _services.store.deleteOfferingBook(save.firmID);
    } catch (_) {
      // Best effort only, as stated above.
    }
    // The firm's data set record goes with its venture book,
    // on the same terms: a record left standing for a firm
    // that no longer stands would name a century for a later
    // firm of the same name's id.
    try {
      await _services.store.deleteDataSetRecord(save.firmID);
    } catch (_) {
      // Best effort only, as stated above.
    }
    // The firm's pack sequence record goes with its data set
    // record, on the same terms and for the same reason.
    try {
      await _services.store.deletePackSequenceRecord(save.firmID);
    } catch (_) {
      // Best effort only, as stated above.
    }
    if (mounted) {
      await _reload();
    }
  }

  Future<void> _foundNewFirm() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (BuildContext context) {
          return const FoundingFlowPage();
        },
      ),
    );
    if (mounted) {
      await _reload();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kPaperCream,
      appBar: AppBar(
        backgroundColor: kBrandNavy,
        foregroundColor: kBrassGold,
        title: Text(
          'Your Firms',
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
                  vertical: 28,
                ),
                child: _body(),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _body() {
    if (_loading) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 48),
        child: Text(
          'Reading the firm book…',
          textAlign: TextAlign.center,
          style: brandSerif(fontSize: 17, color: kInkBrown),
        ),
      );
    }
    final String? error = _loadError;
    if (error != null) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 48),
        child: Text(
          error,
          textAlign: TextAlign.center,
          style: brandSerif(fontSize: 17, color: kInkBrown, height: 1.5),
        ),
      );
    }
    final FirmListResult result = _result!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        if (result.firms.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Text(
              'No firms stand in the book yet. Found a firm, and '
              'it will stand here.',
              textAlign: TextAlign.center,
              style: brandSerif(fontSize: 17, color: kInkBrown, height: 1.5),
            ),
          )
        else
          _buildFirmsTable(result.firms),
        if (result.unreadable.isNotEmpty) ...<Widget>[
          const SizedBox(height: 16),
          Text(
            result.unreadable.length == 1
                ? 'One saved firm could not be read. Its file has '
                      'been left untouched.'
                : 'Some saved firms could not be read. Their files '
                      'have been left untouched.',
            textAlign: TextAlign.center,
            style: brandSerif(fontSize: 15, color: kEraDeepRust, height: 1.5),
          ),
        ],
        const SizedBox(height: 28),
        Center(
          child: _FirmPlaque(
            label: 'Found a New Firm',
            width: 300,
            height: 52,
            fontSize: 18,
            onPressed: _foundNewFirm,
          ),
        ),
        const SizedBox(height: 28),
        Text(
          'Each firm keeps its own book, its own brokers, and its '
          'own century.',
          textAlign: TextAlign.center,
          style: brandSerif(
            fontSize: 15.5,
            color: kInkBrown.withValues(alpha: 0.85),
            height: 1.5,
          ),
        ),
      ],
    );
  }

  /// The firms grid under the standing table rules, in the
  /// Portfolio's construction: one border weight on every side of
  /// every column — which carries the vertical border between
  /// Firm and Head Broker and the border before Actions — plain
  /// one-line headers, and uniform row heights with long names
  /// wrapping onto two lines inside them. On a narrow window the
  /// grid scrolls sideways at its ruled minimum width.
  /// The pack a listed firm is valued on: the pack the firm
  /// stands on (the playthrough fix build) — the last pack of
  /// its own sequence, where the reload read it — and behind
  /// it, its own century's founding pack (Decisions 136 and
  /// 137): the historical pack the page loads as its base, or
  /// the Invented Century's pack where a firm of that set
  /// stands in the book. Null where the firm's set's pack
  /// could not be read: the row states the standing plainly
  /// in place of a figure, and the firm itself still opens at
  /// its door, where the restore states the standing in full.
  MarketDataPack? _packForFirm(SavedFirm firm) {
    final MarketDataPack? standing = _firmStandingPacks[firm.save.firmID];
    if (standing != null) {
      return standing;
    }
    final GameDataSet set =
        _firmSets[firm.save.firmID] ?? dataSetForPackID(firm.save.packID);
    switch (set) {
      case GameDataSet.realWorld:
        return _pack;
      case GameDataSet.inventedCentury:
        return _inventedPack;
    }
  }

  Widget _buildFirmsTable(List<SavedFirm> firms) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final Widget table = SizedBox(
          width: 872,
          child: Container(
            decoration: const BoxDecoration(
              border: Border(
                top: BorderSide(color: _kFirmTableLine, width: 1),
                left: BorderSide(color: _kFirmTableLine, width: 1),
                right: BorderSide(color: _kFirmTableLine, width: 1),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                _tableRow(
                  isHeader: true,
                  cells: <Widget>[
                    _headerCell('Firm', TextAlign.left),
                    _headerCell('Head Broker', TextAlign.left),
                    _headerCell('Date Reached', TextAlign.center),
                    _headerCell('Net Worth', TextAlign.right),
                    _headerCell('Actions', TextAlign.center),
                  ],
                ),
                for (final SavedFirm firm in firms) _firmRow(firm),
              ],
            ),
          ),
        );
        if (constraints.maxWidth >= 872) {
          return table;
        }
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: table,
        );
      },
    );
  }

  /// The columns' shares of the table's width. Date Reached
  /// stands as wide as Firm and Head Broker: at the shares this
  /// table first shipped with, its column measured 124 points
  /// and clipped the header to "Date Reache…" in play, and the
  /// longest date a cell can carry ("September 1926") overran
  /// it as well. The room comes from Firm and Head Broker,
  /// whose text runs short in practice and whose names keep
  /// their two-line wrap; Net Worth and Actions stand as they
  /// were. At the table's full width the Date Reached column
  /// measures 165 and a fraction, with clear water on both the
  /// header and the longest date.
  static const List<int> _columnFlexes = <int>[4, 4, 4, 3, 6];

  Widget _tableRow({required bool isHeader, required List<Widget> cells}) {
    return Container(
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: _kFirmTableLine, width: 1)),
      ),
      child: Row(
        children: <Widget>[
          for (int i = 0; i < cells.length; i++)
            Expanded(
              flex: _columnFlexes[i],
              child: Container(
                height: isHeader ? 42 : 68,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                decoration: BoxDecoration(
                  border: i < cells.length - 1
                      ? const Border(
                          right: BorderSide(color: _kFirmTableLine, width: 1),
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

  Widget _firmRow(SavedFirm firm) {
    final GameSave save = firm.save;
    final MarketDataPack? pack = _packForFirm(firm);
    final int? netWorth = pack == null
        ? null
        : save.firmPortfolio.netWorthCents(
            pack: pack,
            asOf: save.clock.currentDate,
          );
    return _tableRow(
      isHeader: false,
      cells: <Widget>[
        Align(
          alignment: Alignment.centerLeft,
          child: Text(
            save.firmName,
            maxLines: 2,
            style: brandSerif(
              fontSize: 15.5,
              color: kInkBrown,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        Align(
          alignment: Alignment.centerLeft,
          child: Text(
            save.headBroker.customization.displayName,
            maxLines: 2,
            style: brandSerif(fontSize: 15.5, color: kInkBrown),
          ),
        ),
        Align(
          alignment: Alignment.center,
          child: Text(
            formatMonthYear(save.clock.currentDate),
            style: brandSerif(fontSize: 15.5, color: kInkBrown),
          ),
        ),
        Align(
          alignment: Alignment.centerRight,
          child: Text(
            netWorth == null ? 'Pack Not Landed' : formatCents(netWorth),
            style: brandSerif(fontSize: 15.5, color: kInkBrown),
          ),
        ),
        Center(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              _FirmPlaque(
                label: 'Continue',
                semanticsLabel: 'Continue ${save.firmName}',
                width: 112,
                height: 40,
                fontSize: 15,
                fill: kEraGreen,
                ink: kPaperCream,
                onPressed: () {
                  unawaited(_continueFirm(save));
                },
              ),
              const SizedBox(width: 8),
              _FirmPlaque(
                label: 'Remove',
                semanticsLabel: 'Remove ${save.firmName}',
                width: 88,
                height: 32,
                fontSize: 13.5,
                // The plaque carries a word, so its fill is
                // the deep rust of Decision 106.
                fill: kEraDeepRust,
                ink: kPaperCream,
                onPressed: () {
                  unawaited(_removeFirm(save));
                },
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// The line color of the firms grid: the same muted ink that rules
/// the Portfolio's table, at the same weight on every border.
const Color _kFirmTableLine = Color(0xFF9A8A72);

/// A desk plaque in the house style — cream paper, brass frame,
/// dark serif text — with the fill and ink open so a row's Continue
/// can stand in the era green and its Remove in the era rust, as
/// Mockup 17 (v4) directs. Mirrors the Trading Floor's desk plaque;
/// Dart privacy is per library, and the styling is the one house
/// style, not a parallel one.
class _FirmPlaque extends StatelessWidget {
  const _FirmPlaque({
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
              padding: const EdgeInsets.symmetric(horizontal: 6),
              textStyle: brandSerif(fontSize: fontSize, letterSpacing: 0.8),
            ),
            child: Text(label),
          ),
        ),
      ),
    );
  }
}
