// Widget tests for the Stocks Dynasty title screen, founding flow,
// trading floor, and saving.
//
// These replace the flutter create counter test, which named a class the
// app no longer carries. They check the title screen's content, that
// the Settings door opens the settings page, that the New Firm door
// founds a firm and opens its office, that the founding flow's
// back chain steps one page at a time with its entries kept, and that
// the Trading Floor buys United States Steel on the founding day
// itself — January 2, 1926, at the baseline price a broker could have
// known that morning — with the engine's own cost and commission,
// then advances a week to the January 9 point on the board. The
// saving tests stand the store on a temporary folder through the
// debugSaveServices seam: a founded firm is written by the Each
// Turn autosave as it trades, read back through a fresh store
// instance, and restored through the title screen's Continue door;
// a seeded firm renders as a Your Firms row with its broker and
// figures; and a Remove deletes its file only after confirmation.
// The Settings test checks the Saving choice persists. The
// tutorial tests walk the assistant's guided first trade on the
// real screens — offer, board, ticket, Buy, portfolio, advance,
// closing — and check the holding the walk produces in the saved
// firm and the tour's settled record in the preferences; and that
// declining the offer settles the tour for the firm, so a later
// arrival by Continue never offers it again.

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stocks_dynasty/founding.dart';
import 'package:stocks_dynasty/main.dart';
import 'package:stocks_dynasty/saves.dart';
import 'package:stocks_dynasty_engine/stocks_dynasty_engine.dart';

void main() {
  testWidgets('Title screen shows the name, the years, and the four doors', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const StocksDynastyApp());

    expect(find.text('Stocks Dynasty'), findsOneWidget);
    expect(find.text('1926 — 2026'), findsOneWidget);
    expect(find.text('New Firm'), findsOneWidget);
    expect(find.text('Continue'), findsOneWidget);
    expect(find.text('Your Firms'), findsOneWidget);
    expect(find.text('Settings'), findsOneWidget);
  });

  testWidgets('Settings opens the settings page with its five sections', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const StocksDynastyApp());
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();

    expect(find.text('Links'), findsOneWidget);
    expect(find.text('Sound'), findsOneWidget);
    expect(find.text('Reading and Motion'), findsOneWidget);
    expect(find.text('Play'), findsOneWidget);
    expect(find.text('Saving'), findsOneWidget);
  });

  testWidgets('New Firm founds a firm and opens the office', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const StocksDynastyApp());
    await tester.tap(find.text('New Firm'));
    await tester.pumpAndSettle();

    // Step 1: character creation, head broker first (Decision 45).
    expect(find.text('Create Your Head Broker'), findsOneWidget);
    expect(find.text('Randomize Look'), findsOneWidget);
    expect(find.text('Randomize Name'), findsOneWidget);
    expect(find.text('Done'), findsOneWidget);

    await tester.ensureVisible(find.text('Done'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();

    // Step 2: firm naming, with the difficulty choice.
    expect(find.text('Found Your Firm'), findsOneWidget);
    expect(find.text('Name Your Firm'), findsOneWidget);
    expect(find.text('Choose How You Start'), findsOneWidget);
    expect(find.text('Open the Office'), findsOneWidget);

    // Take the founding suggestion, so the firm name field itself
    // carries the chosen name. The field already carries the first
    // suggestion as its starting text, so plain text matching finds
    // both the field and the plaque; the plaque is the button.
    await tester.tap(find.widgetWithText(ElevatedButton, 'Chen & Co.'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Open the Office'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Open the Office'));
    // Opening the office awaits the real starter pack load (a real
    // asset read), which the test clock cannot complete on its own;
    // give it real time, then settle the navigation.
    await tester.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 250));
    });
    await tester.pumpAndSettle();

    // Step 3: the office, standing at January 1926 with the Standard
    // starting capital. The default head broker is Elias Chen, so the
    // founding suggestion the flow carries is Chen & Co. The search
    // is scoped to the office page: the firm naming page stands
    // beneath it in the route stack (the back chain needs it), and
    // its name field carries the same words.
    expect(
      find.descendant(
        of: find.byType(OfficePage),
        matching: find.text('Chen & Co.'),
      ),
      findsOneWidget,
    );
    expect(find.text('January 1926'), findsOneWidget);
    expect(find.text('\$10,000'), findsOneWidget);
    // The office proves the real pack is in: the line is read from
    // the loaded starter pack itself — 28 companies carrying the
    // transcribed prices, December 1925 to July 1926.
    expect(
      find.text('28 companies, December 1925 – July 1926'),
      findsOneWidget,
    );
    // The office carries the two working doors of the trading build.
    expect(find.text('Trading Floor'), findsOneWidget);
    expect(find.text('Your Portfolio'), findsOneWidget);

    // The back chain steps one page at a time. From the office, back
    // returns to firm naming, with the firm name field still carrying
    // the chosen name.
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Found Your Firm'), findsOneWidget);
    expect(find.text('Name Your Firm'), findsOneWidget);
    final TextField firmNameField = tester.widget<TextField>(
      find.byType(TextField),
    );
    expect(firmNameField.controller?.text, 'Chen & Co.');

    // From firm naming, back returns to character creation...
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Create Your Head Broker'), findsOneWidget);

    // ...and from character creation, back returns to the title
    // screen.
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('New Firm'), findsOneWidget);
  });

  testWidgets('Trading floor buys Steel on the opening day and advances', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const StocksDynastyApp());

    // The expectations come from the engine package and the pack
    // itself, loaded here the way the app loads it. A founding
    // stands on January 2, 1926, the first day the pack's companies
    // are tradable; the price a broker could have known that
    // morning is the baseline point of December 30, 1925, which for
    // United States Steel stands at 1077 eighths. The January 9
    // point follows it, at 1090 eighths.
    late final MarketDataPack pack;
    await tester.runAsync(() async {
      pack = await loadStarterPack();
    });
    final Company steel = pack.companies.firstWhere(
      (Company company) => company.id == 'united-states-steel',
    );
    const GameDate openingDay = GameDate(year: 1926, month: 1, day: 2);
    final PricePoint openingPoint = pack.priceOf(steel.id, asOf: openingDay)!;
    expect(openingPoint.date, const GameDate(year: 1925, month: 12, day: 30));
    expect(openingPoint.closeEighths.eighths, 1077);
    final List<PricePoint> steelPoints = pack.seriesFor(steel.id)!.points;
    final PricePoint january9 = steelPoints.firstWhere(
      (PricePoint point) =>
          point.date == const GameDate(year: 1926, month: 1, day: 9),
    );
    expect(january9.closeEighths.eighths, 1090);

    await _foundAndOpenOffice(tester);

    await tester.tap(find.text('Trading Floor'));
    await tester.pumpAndSettle();
    // The firm bar stands on the opening day itself.
    expect(find.text('January 2, 1926'), findsOneWidget);

    // No step has been taken on the floor: the buy below executes
    // on the founding day, at the baseline price — the proof that a
    // fresh founding can trade from its first morning.
    await tester.ensureVisible(
      find.byKey(ValueKey<String>('board-row-${steel.id}')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(ValueKey<String>('board-row-${steel.id}')));
    await tester.pumpAndSettle();

    // The ticket opens on Steel at the baseline price, with the
    // stepper standing at ten shares.
    final Finder ticket = find.byKey(const ValueKey<String>('order-ticket'));
    expect(find.text('Order Ticket'), findsOneWidget);
    expect(
      find.descendant(
        of: ticket,
        matching: find.text(openingPoint.closeEighths.displayString),
      ),
      findsOneWidget,
    );
    expect(
      tester
          .widget<TextField>(
            find.byKey(const ValueKey<String>('order-quantity')),
          )
          .controller
          ?.text,
      '10',
    );

    // The expected cost is computed from the engine inside the
    // test: the point's settlement value for ten shares plus the
    // commission the engine's own schedule charges on the date.
    const int shares = 10;
    final int tradeValue = openingPoint.closeEighths.settlementCents(
      shares: shares,
    );
    final int commission = CommissionSchedule.prototype.commissionCentsOn(
      openingDay,
      tradeValueCents: tradeValue,
      shares: shares,
    );
    final int totalCost = tradeValue + commission;
    expect(
      find.descendant(of: ticket, matching: find.text(formatCents(totalCost))),
      findsOneWidget,
    );

    final int cashBefore = Difficulty.standard.startingCapitalCents;
    await tester.ensureVisible(ticket);
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: ticket,
        matching: find.widgetWithText(ElevatedButton, 'Buy'),
      ),
    );
    await tester.pumpAndSettle();

    // The firm bar's cash fell by exactly the engine's cost, and
    // the bar still reads the opening day: the trade belongs to the
    // founding morning, before any step on the floor.
    final Finder firmBar = find.byKey(const ValueKey<String>('firm-bar'));
    expect(
      find.descendant(
        of: firmBar,
        matching: find.text(formatCents(cashBefore - totalCost)),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(of: firmBar, matching: find.text('January 2, 1926')),
      findsOneWidget,
    );
    expect(find.textContaining('Bought 10 shares'), findsOneWidget);

    // One weekly step from the new anchor lands on January 9, and
    // the board's Steel price has moved to the January 9 point.
    await _tapAdvance(tester);
    expect(find.text('January 9, 1926'), findsOneWidget);
    final Finder steelRow = find.byKey(
      ValueKey<String>('board-row-${steel.id}'),
    );
    expect(
      find.descendant(
        of: steelRow,
        matching: find.text(january9.closeEighths.displayString),
      ),
      findsOneWidget,
    );

    // Back to the office: its cash line has followed the engine,
    // and the portfolio carries the holding.
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byType(OfficePage),
        matching: find.text(formatCents(cashBefore - totalCost)),
      ),
      findsOneWidget,
    );
    await tester.tap(find.text('Your Portfolio'));
    await tester.pumpAndSettle();
    expect(find.text('Holdings — 1 Position'), findsOneWidget);
    expect(find.text(steel.name), findsOneWidget);
  });

  testWidgets('Order ticket takes a typed quantity and steps from it', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const StocksDynastyApp());

    // The figures are the engine's own, computed here from the
    // pack the way the standing trading test computes them: the
    // opening day is January 2, 1926, and Steel stands at the
    // December 30, 1925 baseline point.
    late final MarketDataPack pack;
    await tester.runAsync(() async {
      pack = await loadStarterPack();
    });
    final Company steel = pack.companies.firstWhere(
      (Company company) => company.id == 'united-states-steel',
    );
    const GameDate openingDay = GameDate(year: 1926, month: 1, day: 2);
    final PricePoint openingPoint = pack.priceOf(steel.id, asOf: openingDay)!;

    int expectedTotalCost(int shares) {
      final int tradeValue = openingPoint.closeEighths.settlementCents(
        shares: shares,
      );
      final int commission = CommissionSchedule.prototype.commissionCentsOn(
        openingDay,
        tradeValueCents: tradeValue,
        shares: shares,
      );
      return tradeValue + commission;
    }

    await _foundAndOpenOffice(tester);
    await tester.tap(find.text('Trading Floor'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(
      find.byKey(ValueKey<String>('board-row-${steel.id}')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(ValueKey<String>('board-row-${steel.id}')));
    await tester.pumpAndSettle();

    final Finder ticket = find.byKey(const ValueKey<String>('order-ticket'));
    final Finder quantityField = find.byKey(
      const ValueKey<String>('order-quantity'),
    );
    await tester.ensureVisible(quantityField);
    await tester.pumpAndSettle();

    // Type fifteen shares: the field carries the typed number and
    // the ticket's Total Cost is the engine's figure for fifteen.
    await tester.enterText(quantityField, '15');
    await tester.pumpAndSettle();
    expect(tester.widget<TextField>(quantityField).controller?.text, '15');
    expect(
      find.descendant(
        of: ticket,
        matching: find.text(formatCents(expectedTotalCost(15))),
      ),
      findsOneWidget,
    );

    // One step on the plus button continues from the typed
    // number: sixteen shares, at the engine's figure for sixteen.
    await tester.tap(find.descendant(of: ticket, matching: find.text('+')));
    await tester.pumpAndSettle();
    expect(tester.widget<TextField>(quantityField).controller?.text, '16');
    expect(
      find.descendant(
        of: ticket,
        matching: find.text(formatCents(expectedTotalCost(16))),
      ),
      findsOneWidget,
    );

    // An emptied field restores the last valid quantity on
    // commit: clear the field, then finish editing the way a
    // player does — the keyboard's done action — and the ticket
    // stands at sixteen again rather than at nothing.
    await tester.enterText(quantityField, '');
    await tester.pumpAndSettle();
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(tester.widget<TextField>(quantityField).controller?.text, '16');
    expect(
      find.descendant(
        of: ticket,
        matching: find.text(formatCents(expectedTotalCost(16))),
      ),
      findsOneWidget,
    );
  });

  testWidgets('A founded firm saves each turn and Continue restores it', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final Directory documents = _tempSaveFolder(tester);

    await tester.pumpWidget(const StocksDynastyApp());

    // The expectations come from the engine and the pack, as in
    // the trading test: Steel at the December 30, 1925 baseline
    // point on the opening day, January 2, 1926.
    late final MarketDataPack pack;
    await tester.runAsync(() async {
      pack = await loadStarterPack();
    });
    final Company steel = pack.companies.firstWhere(
      (Company company) => company.id == 'united-states-steel',
    );
    const GameDate openingDay = GameDate(year: 1926, month: 1, day: 2);
    final PricePoint openingPoint = pack.priceOf(steel.id, asOf: openingDay)!;
    const int shares = 10;
    final int tradeValue = openingPoint.closeEighths.settlementCents(
      shares: shares,
    );
    final int commission = CommissionSchedule.prototype.commissionCentsOn(
      openingDay,
      tradeValueCents: tradeValue,
      shares: shares,
    );
    final int totalCost = tradeValue + commission;
    final int cashBefore = Difficulty.standard.startingCapitalCents;

    await _foundAndOpenOffice(tester);

    // The founding write lands as the store answers: the book
    // holds the firm at its starting capital.
    await _settleUntil(tester, () => _readOnlySavedFirm(documents) != null);
    expect(_readOnlySavedFirm(documents)?.firmName, 'Chen & Co.');
    expect(_readOnlySavedFirm(documents)?.firmPortfolio.cashCents, cashBefore);

    // Buy ten shares of Steel on the floor. The Each Turn cadence
    // writes the firm as the filled trade completes the turn.
    await tester.tap(find.text('Trading Floor'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(
      find.byKey(ValueKey<String>('board-row-${steel.id}')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(ValueKey<String>('board-row-${steel.id}')));
    await tester.pumpAndSettle();
    final Finder ticket = find.byKey(const ValueKey<String>('order-ticket'));
    await tester.ensureVisible(ticket);
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: ticket,
        matching: find.widgetWithText(ElevatedButton, 'Buy'),
      ),
    );
    await tester.pumpAndSettle();

    // The turn's save lands with the post-trade cash.
    await _settleUntil(
      tester,
      () =>
          _readOnlySavedFirm(documents)?.firmPortfolio.cashCents ==
          cashBefore - totalCost,
    );

    // A fresh store instance reads the firm back exactly: cash,
    // holdings, date, people, and difficulty all match the engine
    // that saved it.
    late final GameSave restored;
    await tester.runAsync(() async {
      final FirmSaveStore fresh = FirmSaveStore.inDirectory(documents);
      final FirmListResult listed = await fresh.listFirms();
      expect(listed.firms, hasLength(1));
      restored = await fresh.loadFirm(listed.firms.single.save.firmID);
    });
    expect(restored.firmName, 'Chen & Co.');
    expect(restored.firmPortfolio.cashCents, cashBefore - totalCost);
    expect(restored.firmPortfolio.sharesOf(steel.id), shares);
    expect(restored.clock.currentDate, openingDay);
    expect(restored.headBroker.customization.displayName, 'Elias Chen');
    expect(restored.assistant.customization.displayName, 'Clara Doyle');
    expect(restored.config.difficulty, Difficulty.standard);

    // Back out to the title screen, one page at a time: floor,
    // office, firm naming, character creation.
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Continue'), findsOneWidget);

    // Continue restores the firm and opens its office, standing at
    // the saved cash and date.
    await tester.tap(find.text('Continue'));
    await _settleUntil(
      tester,
      () => find.byType(OfficePage).evaluate().isNotEmpty,
    );
    expect(find.byType(OfficePage), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(OfficePage),
        matching: find.text('Chen & Co.'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byType(OfficePage),
        matching: find.text(formatCents(cashBefore - totalCost)),
      ),
      findsOneWidget,
    );
    expect(find.text('January 1926'), findsOneWidget);
  });

  testWidgets('Your Firms lists a saved firm with its broker and figures', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final Directory documents = _tempSaveFolder(tester);
    final int netWorth = await _seedOneFirm(tester, documents);

    await tester.pumpWidget(const StocksDynastyApp());
    await tester.tap(find.text('Your Firms'));
    await _settleUntil(
      tester,
      () => find.text('Chen & Co.').evaluate().isNotEmpty,
    );

    // The row carries the firm, its head broker, the month it
    // stands at, and its net worth as a plain figure; the actions
    // are the green Continue plaque and the smaller red Remove.
    expect(find.text('Chen & Co.'), findsOneWidget);
    expect(find.text('Elias Chen'), findsOneWidget);
    expect(find.text('January 1926'), findsOneWidget);
    expect(find.text(formatCents(netWorth)), findsOneWidget);
    expect(find.text('Continue'), findsOneWidget);
    expect(find.text('Remove'), findsOneWidget);
    expect(find.text('Found a New Firm'), findsOneWidget);
    expect(
      find.text(
        'Each firm keeps its own book, its own brokers, and its '
        'own century.',
      ),
      findsOneWidget,
    );

    // Every header stands complete on its own line, in the
    // table's own words — none abbreviated — and the Date
    // Reached column is wide enough to carry its header whole.
    // At the shares the table first shipped with, that column
    // measured 124 points and clipped the header to an ellipsis
    // in play; the rebalanced shares give it 165 and a fraction
    // at this surface. (A rendered-overflow check cannot stand
    // here: the test environment's font gives every glyph a
    // full-width advance no real serif matches, so the honest
    // guard is the column's laid-out width itself.)
    expect(find.text('Firm'), findsOneWidget);
    expect(find.text('Head Broker'), findsOneWidget);
    expect(find.text('Date Reached'), findsOneWidget);
    expect(find.text('Net Worth'), findsOneWidget);
    expect(find.text('Actions'), findsOneWidget);
    final Finder dateHeaderCell = find
        .ancestor(
          of: find.text('Date Reached'),
          matching: find.byType(Container),
        )
        .first;
    expect(tester.getSize(dateHeaderCell).width, greaterThanOrEqualTo(160));
  });

  testWidgets('Your Firms removes a firm only after confirmation', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final Directory documents = _tempSaveFolder(tester);
    await _seedOneFirm(tester, documents);

    await tester.pumpWidget(const StocksDynastyApp());
    await tester.tap(find.text('Your Firms'));
    await _settleUntil(
      tester,
      () => find.text('Chen & Co.').evaluate().isNotEmpty,
    );
    expect(find.text('Chen & Co.'), findsOneWidget);

    // Keeping the firm at the confirmation leaves the row standing.
    await tester.tap(find.text('Remove'));
    await tester.pumpAndSettle();
    expect(find.text('Remove This Firm'), findsOneWidget);
    await tester.tap(find.text('Keep the Firm'));
    await tester.pumpAndSettle();
    expect(find.text('Chen & Co.'), findsOneWidget);

    // Confirming removes the row, and the file is gone from the
    // book: a fresh store instance reads an empty list.
    await tester.tap(find.text('Remove'));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text('Remove'),
      ),
    );
    // The row gives way to the loading line first and then to the
    // empty book, so the wait stands on the empty-state line
    // itself rather than on the row's absence.
    await _settleUntil(
      tester,
      () => find
          .text(
            'No firms stand in the book yet. Found a firm, and '
            'it will stand here.',
          )
          .evaluate()
          .isNotEmpty,
    );
    expect(find.text('Chen & Co.'), findsNothing);
    expect(
      find.text(
        'No firms stand in the book yet. Found a firm, and it '
        'will stand here.',
      ),
      findsOneWidget,
    );
    await tester.runAsync(() async {
      final FirmListResult listed = await FirmSaveStore.inDirectory(documents)
          .listFirms();
      expect(listed.firms, isEmpty);
      expect(listed.unreadable, isEmpty);
    });
  });

  testWidgets('The Saving choice on Settings persists in the preferences', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final Directory documents = _tempSaveFolder(tester);

    await tester.pumpWidget(const StocksDynastyApp());
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();

    // The Saving section is a working control now: the Autosave
    // label and the three cadence plaques of Decision 80.
    expect(find.text('Autosave'), findsOneWidget);
    expect(find.text('Each Turn'), findsOneWidget);
    await tester.ensureVisible(find.text('Every 15 Minutes'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ElevatedButton, 'Every 15 Minutes'));
    await tester.pumpAndSettle();

    // The choice is written to the preferences file, and a fresh
    // preferences instance on the same folder reads it back.
    final File preferencesFile = File('${documents.path}/preferences.json');
    await _settleUntil(tester, preferencesFile.existsSync);
    await tester.runAsync(() async {
      final AutosaveMode mode = await AppPreferences.inDirectory(documents)
          .autosaveMode();
      expect(mode, AutosaveMode.every15Minutes);
    });
  });

  testWidgets('The assistant walks a new firm through its first trade', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final Directory documents = _tempSaveFolder(tester);

    await tester.pumpWidget(const StocksDynastyApp());

    late final MarketDataPack pack;
    await tester.runAsync(() async {
      pack = await loadStarterPack();
    });
    final Company steel = pack.companies.firstWhere(
      (Company company) => company.id == 'united-states-steel',
    );

    await _foundAndOpenOffice(tester);

    // The offer stands at the founding's first office arrival:
    // the firm's own assistant, Clara Doyle, Office Clerk, under
    // Standard guidance — the panel, the invitation, and the two
    // answers.
    expect(find.text('Clara Doyle · Office Clerk'), findsOneWidget);
    expect(
      find.textContaining('walk you through your first trade'),
      findsOneWidget,
    );
    expect(find.text('Begin the Walkthrough'), findsOneWidget);
    expect(find.text('No Thank You'), findsOneWidget);

    // Accept: the walk opens at its first step, in the office,
    // pointing at the Trading Floor door.
    await tester.tap(find.text('Begin the Walkthrough'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Step through that door'), findsOneWidget);
    expect(find.text('End the Tour'), findsOneWidget);

    // Step onto the floor: the board step teaches the eighths
    // price and names the choosing.
    await tester.tap(find.text('Trading Floor'));
    await tester.pumpAndSettle();
    expect(find.textContaining('eighths of a dollar'), findsOneWidget);

    // Choose Steel on the board: the walk moves to the ticket,
    // carrying the chosen name.
    await tester.ensureVisible(
      find.byKey(ValueKey<String>('board-row-${steel.id}')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(ValueKey<String>('board-row-${steel.id}')));
    await tester.pumpAndSettle();
    expect(find.textContaining('Set the quantity'), findsOneWidget);
    expect(find.textContaining(steel.name), findsWidgets);

    // Type the quantity: the walk moves to the Buy step.
    final Finder quantityField = find.byKey(
      const ValueKey<String>('order-quantity'),
    );
    await tester.ensureVisible(quantityField);
    await tester.pumpAndSettle();
    await tester.enterText(quantityField, '15');
    await tester.pumpAndSettle();
    expect(find.textContaining('press Buy'), findsOneWidget);

    // Buy: a real engine execution. The assistant notes the
    // commission on the floor, and the Each Turn save carries the
    // holding — fifteen shares of Steel in the saved firm.
    final Finder ticket = find.byKey(const ValueKey<String>('order-ticket'));
    await tester.ensureVisible(ticket);
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: ticket,
        matching: find.widgetWithText(ElevatedButton, 'Buy'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('Bought 15 shares'), findsOneWidget);
    expect(
      find.textContaining('commission on the trade came to'),
      findsOneWidget,
    );
    await _settleUntil(
      tester,
      () =>
          _readOnlySavedFirm(documents)?.firmPortfolio.sharesOf(steel.id) == 15,
    );
    expect(_readOnlySavedFirm(documents)?.firmPortfolio.sharesOf(steel.id), 15);

    // Back to the office: the walk points at the portfolio.
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(
      find.textContaining('Open Your Portfolio, and we will look'),
      findsOneWidget,
    );

    // Open the portfolio: the holding stands in the book, and the
    // assistant says what the page is.
    await tester.tap(find.text('Your Portfolio'));
    await tester.pumpAndSettle();
    expect(find.text('Holdings — 1 Position'), findsOneWidget);
    expect(find.textContaining('book of the firm'), findsOneWidget);

    // Back to the office: one step remains, on the floor.
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(
      find.textContaining('moves the calendar forward one week'),
      findsOneWidget,
    );

    // On the floor, advance one week: the walk comes home.
    await tester.tap(find.text('Trading Floor'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Press Advance One Week'), findsOneWidget);
    await _tapAdvance(tester);
    expect(find.textContaining('Step back to the office'), findsOneWidget);

    // In the office, the closing line sums up the firm, and its
    // Thank You completes the walk.
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.textContaining('That is the whole of it'), findsOneWidget);
    expect(find.text('Thank You'), findsOneWidget);
    await tester.tap(find.text('Thank You'));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey<String>('assistant-plaque')),
      findsNothing,
    );
    expect(find.textContaining('That is the whole of it'), findsNothing);

    // The tour stands settled for this firm in the preferences,
    // under the firm's own ID.
    final GameSave saved = _readOnlySavedFirm(documents)!;
    final Set<String> settled = await _settledTourFirmIDs(
      tester,
      documents,
      saved.firmID,
    );
    expect(settled, contains(saved.firmID));
  });

  testWidgets('Declining the tour settles it for the firm', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final Directory documents = _tempSaveFolder(tester);

    await tester.pumpWidget(const StocksDynastyApp());
    await _foundAndOpenOffice(tester);

    // The offer stands; declining it takes the plaque away at
    // once.
    expect(find.text('No Thank You'), findsOneWidget);
    await tester.tap(find.text('No Thank You'));
    await tester.pumpAndSettle();
    expect(find.text('Begin the Walkthrough'), findsNothing);
    expect(
      find.byKey(const ValueKey<String>('assistant-plaque')),
      findsNothing,
    );

    // The decline is written against the firm in the preferences.
    await _settleUntil(tester, () => _readOnlySavedFirm(documents) != null);
    final GameSave saved = _readOnlySavedFirm(documents)!;
    final Set<String> settled = await _settledTourFirmIDs(
      tester,
      documents,
      saved.firmID,
    );
    expect(settled, contains(saved.firmID));

    // Back out to the title screen, one page at a time, and
    // return by Continue: the restored office carries no offer —
    // the tour does not come back for this firm.
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Continue'), findsOneWidget);
    await tester.tap(find.text('Continue'));
    await _settleUntil(
      tester,
      () => find.byType(OfficePage).evaluate().isNotEmpty,
    );
    expect(find.byType(OfficePage), findsOneWidget);
    expect(find.text('Begin the Walkthrough'), findsNothing);
    expect(find.text('No Thank You'), findsNothing);
    expect(
      find.byKey(const ValueKey<String>('assistant-plaque')),
      findsNothing,
    );
  });
}

/// Reads the preferences' settled-tour record through a fresh
/// preferences instance, waiting for [firmID] to land in it.
///
/// Settling a tour writes the preferences file from the tour's own
/// unawaited future — real file work, like the save chain — so the
/// read polls the way [_settleUntil] polls, except that this
/// condition is itself a file read and must run inside runAsync.
Future<Set<String>> _settledTourFirmIDs(
  WidgetTester tester,
  Directory documents,
  String firmID,
) async {
  Set<String> settled = <String>{};
  for (int i = 0; i < 60 && !settled.contains(firmID); i++) {
    await tester.runAsync(() async {
      settled = await AppPreferences.inDirectory(documents)
          .tourSettledFirmIDs();
    });
    if (!settled.contains(firmID)) {
      await tester.pump(const Duration(milliseconds: 25));
    }
  }
  return settled;
}

/// Presses the Trading Floor's Advance control once. The floor is
/// one long scrolling page — the board runs to thirty rows — so the
/// control is scrolled into view first, the way a player would.
Future<void> _tapAdvance(WidgetTester tester) async {
  await tester.ensureVisible(
    find.byKey(const ValueKey<String>('advance-control')),
  );
  await tester.pumpAndSettle();
  await tester.tap(find.widgetWithText(ElevatedButton, 'Advance One Week'));
  await tester.pumpAndSettle();
}

/// Walks the founding flow the way the founding test does and ends
/// standing in the office: New Firm, the default characters, the
/// founding suggestion as the firm name, and Open the Office, with
/// the real pack load given real time to complete.
Future<void> _foundAndOpenOffice(WidgetTester tester) async {
  await tester.tap(find.text('New Firm'));
  await tester.pumpAndSettle();
  await tester.ensureVisible(find.text('Done'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Done'));
  await tester.pumpAndSettle();
  await tester.tap(find.widgetWithText(ElevatedButton, 'Chen & Co.'));
  await tester.pumpAndSettle();
  await tester.ensureVisible(find.text('Open the Office'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Open the Office'));
  await tester.runAsync(() async {
    await Future<void>.delayed(const Duration(milliseconds: 250));
  });
  await tester.pumpAndSettle();
  expect(find.byType(OfficePage), findsOneWidget);
}

/// Advances a background save chain until [condition] holds.
///
/// The store's work is real file work: a chain of reads and writes
/// begun in the test's fake-async zone advances one step for each
/// turn of the real event loop followed by a pump, so this helper
/// alternates the two until the condition stands — the same reason
/// the standing tests give the pack load a runAsync window, carried
/// further for a chain of several steps.
Future<void> _settleUntil(
  WidgetTester tester,
  bool Function() condition,
) async {
  for (int i = 0; i < 80 && !condition(); i++) {
    await tester.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 25));
    });
    await tester.pump(const Duration(milliseconds: 25));
  }
  await tester.pumpAndSettle();
}

/// Reads the one saved firm standing in the folder's book,
/// synchronously, or null when the book is empty or its file has
/// not landed yet. A synchronous read can stand inside
/// [_settleUntil]'s condition, where an awaited one could not.
GameSave? _readOnlySavedFirm(Directory documents) {
  final Directory saves = Directory('${documents.path}/saves');
  if (!saves.existsSync()) {
    return null;
  }
  final List<File> files = saves
      .listSync()
      .whereType<File>()
      .where((File file) => file.path.endsWith('.json'))
      .toList();
  if (files.length != 1) {
    return null;
  }
  try {
    return GameSave.fromJson(parseJson(files.single.readAsStringSync()));
  } catch (_) {
    return null;
  }
}

/// Stands the app's save services on a fresh temporary folder for
/// the length of one test, and clears the seam afterwards.
Directory _tempSaveFolder(WidgetTester tester) {
  final Directory documents = Directory.systemTemp.createTempSync(
    'stocks-dynasty-saves-',
  );
  debugSaveServices = SaveServices.inDirectory(documents);
  addTearDown(() {
    debugSaveServices = null;
    if (documents.existsSync()) {
      documents.deleteSync(recursive: true);
    }
  });
  return documents;
}

/// Seeds the book with one saved firm, built on the real pack the
/// way a founding builds it: an engine at the Standard start with
/// the default founding people, stepped onto January 2, 1926, and
/// saved. Returns the firm's net worth at its saved date, computed
/// from the save itself.
Future<int> _seedOneFirm(WidgetTester tester, Directory documents) async {
  late final int netWorth;
  await tester.runAsync(() async {
    final MarketDataPack pack = await loadStarterPack();
    final GameEngine engine = GameEngine(
      config: GameConfig(
        seed: 42,
        difficulty: Difficulty.standard,
        rivalCount: 0,
      ),
      pack: pack,
      headBroker: OfficeCharacter(
        role: CharacterRole.headBroker,
        customization: CharacterCustomization(
          displayName: 'Elias Chen',
          gender: GenderOption.man,
          ethnicBackground: 'Chinese American',
          hairStyle: 'Side Part',
          hairColor: 'Black',
          ageYears: 34,
          outfit: 'Three-Piece Suit',
        ),
        tenureStartYear: 1926,
      ),
      assistant: OfficeCharacter(
        role: CharacterRole.assistant,
        customization: CharacterCustomization(
          displayName: 'Clara Doyle',
          gender: GenderOption.woman,
          ethnicBackground: 'Irish American',
          hairStyle: 'Bob',
          hairColor: 'Brown',
          ageYears: 26,
          outfit: 'Day Dress',
        ),
        tenureStartYear: 1926,
      ),
    );
    engine.setGranularity(StepGranularity.daily);
    engine.step();
    engine.setGranularity(StepGranularity.weekly);
    final GameSave save = engine.makeSave(
      firmID: 'firm-test00000001',
      firmName: 'Chen & Co.',
    );
    netWorth = save.firmPortfolio.netWorthCents(
      pack: pack,
      asOf: save.clock.currentDate,
    );
    await FirmSaveStore.inDirectory(documents).saveFirm(save);
  });
  return netWorth;
}
