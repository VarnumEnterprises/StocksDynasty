// Widget tests for the Stocks Dynasty title screen, founding flow,
// trading floor, and saving.
//
// These replace the flutter create counter test, which named a class the
// app no longer carries. They check the title screen's content, that
// the Settings door opens the settings page, that the New Firm door
// founds a firm and opens its office, that Done on the head broker
// creator steps forward to the assistant creator — and the firm
// seats the assistant the player made there, under the name they
// typed — that the founding flow's back chain steps one page at a
// time with its entries kept, and that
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
// arrival by Continue never offers it again. The advance tests
// (Decision 82) turn the week from the office and from Your
// Portfolio through each page's shared Advance control, and read
// their expectations — dates, the dividend, the cash — from a
// mirror engine played the same way, never worked out by hand.
// The title finishing tests check the name stands in the bundled
// Source Serif 4, that the Settings Links choice persists the
// way the Saving choice does, and that the title footer's three
// links stand as distinct link semantics routing through the
// link opening seam (lib/links.dart) — the routed destination
// and mode watched through the debugLinkLauncher seam, so no
// browser ever opens — with the In-Game Viewer choice followed
// across a desktop platform (the Link Destination page) and a
// platform with an in-app browser view of its own. The newspaper
// tests (Decision 83) read the morning paper the founding opens
// with and the papers the steps print: a weekly step carrying
// exactly its crossed interval's items — an earlier item absent,
// a later item absent, the no-look-ahead pair — its dismissal
// landing back on the screen stepped from with the step slip
// standing; a monthly step gathering its month onto one paper; a
// step crossing no dated item printing no paper at all; and the
// founding morning presenting the January 2 paper before the
// tour's offer is met. The advance helpers dismiss the paper a
// step prints, the way a player does, so the standing tests walk
// through the papers their steps cross.

import 'dart:io';
import 'dart:ui' show SemanticsAction;

import 'package:flutter/foundation.dart'
    show TargetPlatform, debugDefaultTargetPlatformOverride;
import 'package:flutter/semantics.dart' show SemanticsNode;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stocks_dynasty/founding.dart';
import 'package:stocks_dynasty/links.dart';
import 'package:stocks_dynasty/main.dart';
import 'package:stocks_dynasty/news.dart';
import 'package:stocks_dynasty/saves.dart';
import 'package:stocks_dynasty/trading.dart';
import 'package:stocks_dynasty_engine/stocks_dynasty_engine.dart';
import 'package:url_launcher/url_launcher.dart' show LaunchMode;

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

    // Done on the head broker steps forward to the assistant
    // creator (Gregory's direction, Dec 7, 2026): the walk passes
    // both creators before the firm is named, so no firm is seated
    // with the drawn default assistant standing in for one the
    // player never made.
    expect(find.text('Create Your Assistant'), findsOneWidget);
    expect(find.text('Found Your Firm'), findsNothing);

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

    // The founding morning opens with its paper (Decision 83):
    // the January 2 issue stands over the office, and dismissing
    // it lands the player in the office, where the walk continues.
    expect(find.byType(NewspaperPage), findsOneWidget);
    await _dismissPaperIfStanding(tester);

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
    // the loaded starter pack itself — 30 companies carrying the
    // transcribed prices, December 1925 to July 1926.
    expect(
      find.text('30 companies, December 1925 – July 1926'),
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

    // From firm naming, back returns to character creation,
    // landing on the assistant creator — the last step of the
    // forward path, where the walk left the page.
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Create Your Assistant'), findsOneWidget);

    // ...and from character creation, back returns to the title
    // screen.
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('New Firm'), findsOneWidget);
  });

  testWidgets(
    'Done on the head broker steps forward to the assistant creator',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1440, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(const StocksDynastyApp());
      await tester.tap(find.text('New Firm'));
      await tester.pumpAndSettle();

      // The walk opens on the head broker creator. Give the broker a
      // name of the player's own, typed into the Broker Name field.
      expect(find.text('Create Your Head Broker'), findsOneWidget);
      expect(find.text('Broker Name'), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'Arthur Whitman');
      await tester.pumpAndSettle();

      // Done here does not leave for firm naming: it steps forward
      // to the assistant creator (Gregory's direction, Dec 7, 2026),
      // so the assistant is created, never defaulted.
      await tester.ensureVisible(find.text('Done'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();
      expect(find.text('Create Your Assistant'), findsOneWidget);
      expect(find.text('Assistant Name'), findsOneWidget);
      expect(find.text('Found Your Firm'), findsNothing);

      // Make the assistant the player's own: a typed name, and one
      // look choice changed — the Curly hairstyle in place of the
      // drawn Bob / Cloche, its plaque taking the check dot.
      await tester.enterText(find.byType(TextField), 'Sadie Nakamura');
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Curly'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Curly'));
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: find.widgetWithText(ElevatedButton, 'Curly'),
          matching: find.text('✓'),
        ),
        findsOneWidget,
      );

      // The tabs still move freely between the creators, and neither
      // typed name is lost in the walking: back to the head broker,
      // the name field carries the broker's name; forward to the
      // assistant, the field carries hers.
      await tester.ensureVisible(
        find.widgetWithText(ElevatedButton, 'Head Broker'),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(ElevatedButton, 'Head Broker'));
      await tester.pumpAndSettle();
      expect(find.text('Create Your Head Broker'), findsOneWidget);
      expect(
        tester.widget<TextField>(find.byType(TextField)).controller?.text,
        'Arthur Whitman',
      );
      await tester.ensureVisible(
        find.widgetWithText(ElevatedButton, 'Assistant'),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(ElevatedButton, 'Assistant'));
      await tester.pumpAndSettle();
      expect(find.text('Create Your Assistant'), findsOneWidget);
      expect(
        tester.widget<TextField>(find.byType(TextField)).controller?.text,
        'Sadie Nakamura',
      );

      // Done on the assistant leaves for firm naming, and the broker
      // card there carries the broker's typed name — the walk kept
      // both people as they were made.
      await tester.ensureVisible(find.text('Done'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();
      expect(find.text('Found Your Firm'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(FirmNamingPage),
          matching: find.text('Arthur Whitman'),
        ),
        findsOneWidget,
      );

      // The suggestions follow the broker's surname: take Whitman &
      // Co. and open the office, with the pack load given real time.
      await tester.tap(find.widgetWithText(ElevatedButton, 'Whitman & Co.'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Open the Office'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Open the Office'));
      await tester.runAsync(() async {
        await Future<void>.delayed(const Duration(milliseconds: 250));
      });
      await tester.pumpAndSettle();
      // The founding morning's paper stands over this office too
      // (Decision 83); dismissing it lands the walk in the office.
      await _dismissPaperIfStanding(tester);

      // The office seats both people the player made: the head
      // broker under his typed name, and the assistant under hers —
      // not the drawn Clara Doyle the flow used to seat unasked. The
      // searches are scoped to the office page, as in the founding
      // test: the pages beneath stand in the route stack.
      expect(find.byType(OfficePage), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(OfficePage),
          matching: find.text('Whitman & Co.'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byType(OfficePage),
          matching: find.text('Arthur Whitman'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byType(OfficePage),
          matching: find.text('Sadie Nakamura, Office Clerk'),
        ),
        findsOneWidget,
      );
    },
  );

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

    await tester.ensureVisible(find.text('Trading Floor'));
    await tester.pumpAndSettle();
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
    await tester.ensureVisible(find.text('Your Portfolio'));
    await tester.pumpAndSettle();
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
    await tester.ensureVisible(find.text('Trading Floor'));
    await tester.pumpAndSettle();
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
    await tester.ensureVisible(find.text('Trading Floor'));
    await tester.pumpAndSettle();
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

  testWidgets('The title name is set in the bundled Source Serif 4', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const StocksDynastyApp());

    // The name's style names the bundled family first — the
    // family the pubspec declares from the font files beside
    // their license — with the fallback chain standing behind it.
    final Text name = tester.widget<Text>(find.text('Stocks Dynasty'));
    expect(name.style?.fontFamily, 'Source Serif 4');
    expect(name.style?.fontFamilyFallback, contains('Georgia'));
  });

  testWidgets('The Links choice on Settings persists in the preferences', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final Directory documents = _tempSaveFolder(tester);

    await tester.pumpWidget(const StocksDynastyApp());
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();

    // The Links section is a working control now (Decision 57):
    // the Open Links In label and the two destination plaques.
    expect(find.text('Open Links In'), findsOneWidget);
    expect(find.text('Default Browser'), findsOneWidget);
    await tester.ensureVisible(find.text('In-Game Viewer'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ElevatedButton, 'In-Game Viewer'));
    await tester.pumpAndSettle();

    // The choice is written to the preferences file, and a fresh
    // preferences instance on the same folder reads it back.
    final File preferencesFile = File('${documents.path}/preferences.json');
    await _settleUntil(tester, preferencesFile.existsSync);
    await tester.runAsync(() async {
      final LinkOpenMode mode = await AppPreferences.inDirectory(documents)
          .linkOpenMode();
      expect(mode, LinkOpenMode.inGameViewer);
    });

    // A reopened Settings page shows the choice standing: the
    // In-Game Viewer plaque carries the check dot.
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.widgetWithText(ElevatedButton, 'In-Game Viewer'),
        matching: find.text('✓'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('Footer links carry their own link semantics and route', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    _tempSaveFolder(tester);
    final List<(Uri, LaunchMode)> launched = <(Uri, LaunchMode)>[];
    debugLinkLauncher = (Uri uri, LaunchMode mode) async {
      launched.add((uri, mode));
      return true;
    };
    addTearDown(() {
      debugLinkLauncher = null;
    });

    await tester.pumpWidget(const StocksDynastyApp());

    // The footer keeps its full plain-language label as its own
    // node, standing above the segments. (The semantics system
    // appends a line break to the gathered label; the comparison
    // trims it.)
    final Finder footerLabel = find.bySemanticsLabel(
      RegExp('^Stocks Dynasty is a project of Varnum Enterprises\\.'),
    );
    expect(footerLabel, findsOneWidget);
    expect(
      tester.getSemantics(footerLabel).getSemanticsData().label.trim(),
      'Stocks Dynasty is a project of Varnum Enterprises. '
      'Copyright 2026 Varnum Enterprises. '
      'Source Available under PolyForm Noncommercial 1.0.0.',
    );

    // Each link is a distinct semantics node of its own, carrying
    // the link trait and a tap action: the word project, the two
    // occurrences of Varnum Enterprises, and the license name.
    final Finder projectLink = find.bySemanticsLabel(
      'project, link to the Stocks Dynasty website',
    );
    final Finder varnumLinks = find.bySemanticsLabel(
      'Varnum Enterprises, link to the Varnum Enterprises website',
    );
    final Finder licenseLink = find.bySemanticsLabel(
      'PolyForm Noncommercial 1.0.0, link to the license text',
    );
    expect(projectLink, findsOneWidget);
    expect(varnumLinks, findsNWidgets(2));
    expect(licenseLink, findsOneWidget);
    for (final Finder link in <Finder>[
      projectLink,
      varnumLinks.first,
      licenseLink,
    ]) {
      final SemanticsNode node = tester.getSemantics(link);
      expect(node.getSemanticsData().flagsCollection.isLink, isTrue);
      expect(node.getSemanticsData().hasAction(SemanticsAction.tap), isTrue);
    }

    // Under the standing choice — the Default Browser, as the
    // game ships — the project link routes its destination to
    // the platform hand-off in external mode. No browser opens:
    // the seam records the call instead.
    await tester.tap(projectLink);
    await _settleUntil(tester, () => launched.isNotEmpty);
    expect(launched, <(Uri, LaunchMode)>[
      (Uri.parse('https://stocksdynasty.com'), LaunchMode.externalApplication),
    ]);

    // The license link opens the Legal page inside the game, and
    // the page carries the license text itself, read from the
    // bundled asset.
    await tester.tap(licenseLink);
    await _settleUntil(
      tester,
      () => find.byType(LegalPage).evaluate().isNotEmpty,
    );
    expect(find.byType(LegalPage), findsOneWidget);
    await _settleUntil(
      tester,
      () => find
          .byWidgetPredicate(
            (Widget widget) =>
                widget is SelectableText &&
                (widget.data?.contains(
                      'PolyForm Noncommercial License 1.0.0',
                    ) ??
                    false),
          )
          .evaluate()
          .isNotEmpty,
    );
    expect(launched, hasLength(1));
  });

  testWidgets('The In-Game Viewer choice routes by platform', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    addTearDown(() {
      debugDefaultTargetPlatformOverride = null;
      debugLinkLauncher = null;
    });

    final Directory documents = _tempSaveFolder(tester);
    final List<(Uri, LaunchMode)> launched = <(Uri, LaunchMode)>[];
    debugLinkLauncher = (Uri uri, LaunchMode mode) async {
      launched.add((uri, mode));
      return true;
    };

    // Stand the choice at In-Game Viewer in the preferences the
    // app resolves.
    await tester.runAsync(() async {
      await AppPreferences.inDirectory(documents)
          .setLinkOpenMode(LinkOpenMode.inGameViewer);
    });

    await tester.pumpWidget(const StocksDynastyApp());

    // On a desktop platform — which provides no in-app browser
    // view of its own — the Varnum Enterprises link opens the
    // Link Destination page instead: the page names the
    // destination and its full address, and nothing has been
    // handed off yet. (The test environment's own default
    // platform is a mobile one, so the desktop leg names its
    // platform outright.)
    debugDefaultTargetPlatformOverride = TargetPlatform.linux;
    await tester.tap(
      find
          .bySemanticsLabel(
            'Varnum Enterprises, link to the Varnum Enterprises website',
          )
          .first,
    );
    await _settleUntil(
      tester,
      () => find.byType(LinkDestinationPage).evaluate().isNotEmpty,
    );
    expect(find.byType(LinkDestinationPage), findsOneWidget);
    expect(find.text('https://varnent.com'), findsOneWidget);
    expect(launched, isEmpty);

    // The page's one plaque hands the address to the default
    // browser, through the same seam.
    await tester.tap(find.text('Open in Default Browser'));
    await _settleUntil(tester, () => launched.isNotEmpty);
    expect(launched, <(Uri, LaunchMode)>[
      (Uri.parse('https://varnent.com'), LaunchMode.externalApplication),
    ]);
    await tester.pageBack();
    await tester.pumpAndSettle();

    // On a platform with an in-app browser view of its own, the
    // same choice opens the destination in that view instead:
    // the hand-off carries the in-app browser mode, and no
    // destination page stands.
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    await tester.tap(
      find.bySemanticsLabel('project, link to the Stocks Dynasty website'),
    );
    await _settleUntil(tester, () => launched.length > 1);
    expect(launched.last, (
      Uri.parse('https://stocksdynasty.com'),
      LaunchMode.inAppBrowserView,
    ));
    expect(find.byType(LinkDestinationPage), findsNothing);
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
    // The clarity pass (Gregory's direction, Dec 8, 2026): every
    // line of the walk carries its next action, named as the game
    // labels it. The offer names its own button.
    expect(
      find.textContaining('Press Begin the Walkthrough'),
      findsOneWidget,
    );
    expect(find.text('Begin the Walkthrough'), findsOneWidget);
    expect(find.text('No Thank You'), findsOneWidget);

    // Accept: the walk opens at its first step, in the office,
    // pointing at the Trading Floor door.
    await tester.ensureVisible(find.text('Begin the Walkthrough'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Begin the Walkthrough'));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('Step through the Trading Floor door'),
      findsOneWidget,
    );
    expect(find.text('End the Tour'), findsOneWidget);

    // Step onto the floor: the board step teaches the eighths
    // price and names the choosing.
    await tester.ensureVisible(find.text('Trading Floor'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Trading Floor'));
    await tester.pumpAndSettle();
    expect(find.textContaining('eighths of a dollar'), findsOneWidget);
    expect(
      find.textContaining('Press any name on the board'),
      findsOneWidget,
    );

    // Choose Steel on the board: the walk moves to the ticket,
    // carrying the chosen name.
    await tester.ensureVisible(
      find.byKey(ValueKey<String>('board-row-${steel.id}')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(ValueKey<String>('board-row-${steel.id}')));
    await tester.pumpAndSettle();
    expect(find.textContaining('Set the quantity'), findsOneWidget);
    expect(find.textContaining('Quantity field'), findsOneWidget);
    expect(find.textContaining(steel.name), findsWidgets);

    // Type the quantity: the walk moves to the Buy step.
    final Finder quantityField = find.byKey(
      const ValueKey<String>('order-quantity'),
    );
    await tester.ensureVisible(quantityField);
    await tester.pumpAndSettle();
    await tester.enterText(quantityField, '15');
    await tester.pumpAndSettle();
    expect(find.textContaining('press Buy on the ticket'), findsOneWidget);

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
    expect(find.textContaining('Step back to the office'), findsOneWidget);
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
    await tester.ensureVisible(find.text('Your Portfolio'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Your Portfolio'));
    await tester.pumpAndSettle();
    expect(find.text('Holdings — 1 Position'), findsOneWidget);
    expect(find.textContaining('book of the firm'), findsOneWidget);
    expect(find.textContaining('press Back to Office'), findsOneWidget);

    // Back to the office: one step remains, on the floor.
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(
      find.textContaining('moves the calendar forward one week'),
      findsOneWidget,
    );
    expect(
      find.textContaining('Step through the Trading Floor door'),
      findsOneWidget,
    );

    // On the floor, advance one week: the walk comes home.
    await tester.ensureVisible(find.text('Trading Floor'));
    await tester.pumpAndSettle();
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
    expect(find.textContaining('Press Thank You'), findsOneWidget);
    expect(find.text('Thank You'), findsOneWidget);
    await tester.ensureVisible(find.text('Thank You'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Thank You'));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey<String>('assistant-plaque')),
      findsNothing,
    );
    expect(find.textContaining('That is the whole of it'), findsNothing);

    // The tour stands settled for this firm in the preferences,
    // under the firm's own ID. The settling write lands on the
    // real event loop while the test's clock stands still, so the
    // read waits for the record to stand on disk, the way the
    // save reads wait for theirs.
    final GameSave saved = _readOnlySavedFirm(documents)!;
    await _settleUntil(
      tester,
      () => _tourSettledOnDisk(documents, saved.firmID),
    );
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
    await tester.ensureVisible(find.text('No Thank You'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('No Thank You'));
    await tester.pumpAndSettle();
    expect(find.text('Begin the Walkthrough'), findsNothing);
    expect(
      find.byKey(const ValueKey<String>('assistant-plaque')),
      findsNothing,
    );

    // The decline is written against the firm in the preferences;
    // the read waits for the record to stand on disk, as the
    // walk's closing read does.
    await _settleUntil(tester, () => _readOnlySavedFirm(documents) != null);
    final GameSave saved = _readOnlySavedFirm(documents)!;
    await _settleUntil(
      tester,
      () => _tourSettledOnDisk(documents, saved.firmID),
    );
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
    // And no paper is rebuilt for the dates already passed
    // (Decision 83): the paper is a step event, not a state, and
    // a restore presents none.
    expect(find.byType(NewspaperPage), findsNothing);
  });

  testWidgets('The quiet offer at minimal guidance still names its action', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    _tempSaveFolder(tester);

    await tester.pumpWidget(const StocksDynastyApp());

    // Found a Hardcore firm: the two creators in order, the
    // Hardcore card on the naming page, the founding suggestion,
    // and Open the Office — the founding walk, with the one
    // difficulty change.
    await tester.tap(find.text('New Firm'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Done'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Done'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Hardcore'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Hardcore'));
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
    expect(find.byType(NewspaperPage), findsOneWidget);
    await _dismissPaperIfStanding(tester);
    expect(find.byType(OfficePage), findsOneWidget);

    // The minimal offer is one quiet line with no panel — and
    // under the clarity pass the quiet line still carries the
    // next action by its button name: quiet is not vague.
    expect(
      find.byKey(const ValueKey<String>('assistant-plaque')),
      findsNothing,
    );
    expect(
      find.textContaining('A guided first trade stands ready'),
      findsOneWidget,
    );
    expect(
      find.textContaining('press Begin the Walkthrough'),
      findsOneWidget,
    );
    expect(find.text('Begin the Walkthrough'), findsOneWidget);
    expect(find.text('No Thank You'), findsOneWidget);
  });

  // The turning of the week from the office itself (Decision 82):
  // the shared Advance control stands beneath the office's Market
  // Data line, steps the firm's one engine, refreshes the
  // office's own figures, and fires the session's turn hook — the
  // Each Turn cadence saves a step taken here exactly as it saves
  // one taken on the floor.
  testWidgets('Advance from the office steps the week and saves the turn', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final Directory documents = _tempSaveFolder(tester);

    // The expected dates come from a mirror engine stepped the
    // same way the office will be: five weekly steps from the
    // founding's standing on January 2, 1926.
    final List<GameDate> expectedDates = <GameDate>[];
    await tester.runAsync(() async {
      final MarketDataPack pack = await loadStarterPack();
      final GameEngine mirror = _foundingEngine(pack);
      for (int i = 0; i < 5; i++) {
        mirror.step();
        expectedDates.add(mirror.clock.currentDate);
      }
    });
    expect(expectedDates.last, const GameDate(year: 1926, month: 2, day: 6));

    await tester.pumpWidget(const StocksDynastyApp());
    await _foundAndOpenOffice(tester);

    // The founding write stands: the book holds the firm on
    // January 2, 1926.
    await _settleUntil(tester, () => _readOnlySavedFirm(documents) != null);
    expect(
      _readOnlySavedFirm(documents)?.clock.currentDate,
      const GameDate(year: 1926, month: 1, day: 2),
    );

    // The office carries the shared control in its own furniture:
    // the Game Speed pair and the Advance plaque stand on this
    // page, beneath the Market Data line.
    final Finder office = find.byType(OfficePage);
    expect(
      find.descendant(of: office, matching: find.text('Game Speed')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: office, matching: find.text('Advance One Week')),
      findsOneWidget,
    );

    // Five weekly advances taken here, on the office. Each turn's
    // save is let land before the next step, as the cadence
    // promises it will.
    for (int i = 0; i < 5; i++) {
      await _tapOfficeAdvance(tester);
      if (i == 0) {
        // The step's news stands on the office as a slip, in the
        // floor's established form: a quiet step says so in one
        // line.
        expect(
          find.descendant(
            of: office,
            matching: find.text(
              'No dividends, share actions, or delistings touched '
              'the firm in this step.',
            ),
          ),
          findsOneWidget,
        );
      }
      await _settleUntil(
        tester,
        () =>
            _readOnlySavedFirm(documents)?.clock.currentDate ==
            expectedDates[i],
      );
      expect(
        _readOnlySavedFirm(documents)?.clock.currentDate,
        expectedDates[i],
      );
    }

    // The office's own month line followed the engine into
    // February, and the saved firm's cash stands untouched —
    // nothing was traded, only time was turned.
    expect(
      find.descendant(of: office, matching: find.text('February 1926')),
      findsOneWidget,
    );
    expect(
      _readOnlySavedFirm(documents)?.firmPortfolio.cashCents,
      Difficulty.standard.startingCapitalCents,
    );
  });

  // The turning of the week from Your Portfolio (Decision 82):
  // the shared control stands with the summary band, and a step
  // taken here lands the February 26, 1926 Steel dividend in the
  // firm's cash — the slip on this page names it, and the band's
  // cash figure includes it to the cent. Every expectation is
  // read from a mirror engine played the same way, never worked
  // out by hand.
  testWidgets('Advance from the portfolio lands the Steel dividend', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    _tempSaveFolder(tester);

    await tester.pumpWidget(const StocksDynastyApp());

    late final MarketDataPack pack;
    await tester.runAsync(() async {
      pack = await loadStarterPack();
    });
    final Company steel = pack.companies.firstWhere(
      (Company company) => company.id == 'united-states-steel',
    );

    // The mirror: buy ten shares of Steel on the opening day,
    // then step week by week until a step's report carries the
    // dividend. The step count, the dividend, and the cash the
    // firm then holds are the expectations.
    late final int expectedSteps;
    late final int expectedDividendCents;
    late final int expectedCashCents;
    await tester.runAsync(() async {
      final GameEngine mirror = _foundingEngine(pack);
      final OrderOutcome outcome = mirror.execute(
        Order(side: OrderSide.buy, companyID: steel.id, shares: 10),
      );
      expect(outcome, isA<OrderFilled>());
      int steps = 0;
      int dividend = 0;
      while (dividend == 0 && steps < 20) {
        final StepReport report = mirror.step();
        steps++;
        for (final AppliedCorporateAction applied in report.corporateActions) {
          if (applied.companyID == steel.id &&
              applied.action.kind == CorporateActionKind.cashDividend) {
            dividend = applied.cashPaidCents;
          }
        }
      }
      expectedSteps = steps;
      expectedDividendCents = dividend;
      expectedCashCents = mirror.firmPortfolio.cashCents;
    });
    expect(expectedDividendCents, greaterThan(0));

    // Found the firm, walk to the floor, and buy the ten shares
    // on the opening day, as the trading test does.
    await _foundAndOpenOffice(tester);
    await tester.ensureVisible(find.text('Trading Floor'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Trading Floor'));
    await tester.pumpAndSettle();
    final Finder steelRow = find.byKey(
      ValueKey<String>('board-row-${steel.id}'),
    );
    await tester.ensureVisible(steelRow);
    await tester.pumpAndSettle();
    await tester.tap(steelRow);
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

    // Back to the office, then into Your Portfolio.
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Your Portfolio'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Your Portfolio'));
    await tester.pumpAndSettle();
    expect(find.text('Holdings — 1 Position'), findsOneWidget);

    // Advance from the portfolio until the dividend slip stands
    // on this page — the same number of steps the mirror took.
    final Finder portfolio = find.byType(PortfolioPage);
    int taps = 0;
    while (taps < 20 &&
        find
            .descendant(
              of: portfolio,
              matching: find.textContaining('Dividend Received'),
            )
            .evaluate()
            .isEmpty) {
      await _tapPortfolioAdvance(tester);
      taps++;
    }
    expect(taps, expectedSteps);

    // The slip on the portfolio names the dividend and what it
    // added to firm cash...
    expect(
      find.descendant(
        of: portfolio,
        matching: find.textContaining('Dividend Received — ${steel.name}'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: portfolio,
        matching: find.textContaining(
          '${formatCents(expectedDividendCents)} added to firm cash',
        ),
      ),
      findsOneWidget,
    );
    // ...the band's cash figure includes the dividend, to the
    // cent...
    expect(
      find.descendant(
        of: portfolio,
        matching: find.text(formatCents(expectedCashCents)),
      ),
      findsOneWidget,
    );
    // ...and the dividend income line stands under the band.
    expect(
      find.text(
        'Dividend Income Received to Date: '
        '${formatCents(expectedDividendCents)}',
      ),
      findsOneWidget,
    );
  });

  // The founding morning's paper (Decision 83): a new firm's
  // first office arrival presents the paper for January 2, 1926 —
  // the deck's first issue, dated the founding day itself —
  // before the office's business, and the assistant tour's offer
  // stands beneath it, met only when the paper is dismissed.
  testWidgets('The founding morning opens with its paper', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const StocksDynastyApp());
    // The founding walked by hand: the shared helper dismisses
    // the paper on its way into the office, and this test is the
    // one that reads the paper first.
    await tester.tap(find.text('New Firm'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Done'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Done'));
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

    // The paper stands over the office: the masthead, the
    // founding morning's dateline, and the January 2 items — the
    // lead story, and the Sloan item carrying its company on the
    // paper's plaque line, with the citations at its foot.
    expect(find.byType(NewspaperPage), findsOneWidget);
    expect(find.text("The Firm's Morning Paper"), findsOneWidget);
    expect(find.text('SATURDAY, JANUARY 2, 1926'), findsOneWidget);
    expect(
      find.text('The Old Year Closed in Glory on the Exchange'),
      findsOneWidget,
    );
    expect(
      find.text('Mr. Sloan Looks for a Prosperous First Half'),
      findsOneWidget,
    );
    expect(find.text('General Motors Corporation'), findsOneWidget);
    expect(
      find.text('Commercial and Financial Chronicle, Jan 2, 1926'),
      findsWidgets,
    );
    // The tour's offer is not met yet: it stands in the office,
    // beneath the paper.
    expect(find.text('Begin the Walkthrough'), findsNothing);

    // Dismissal lands the player in the office, and the offer
    // stands there to be answered.
    await tester.tap(find.byKey(const ValueKey<String>('paper-dismiss')));
    await tester.pumpAndSettle();
    expect(find.byType(NewspaperPage), findsNothing);
    expect(find.byType(OfficePage), findsOneWidget);
    expect(find.text('Begin the Walkthrough'), findsOneWidget);
  });

  // A weekly step's paper (Decision 83): the step from the
  // founding morning to January 9 prints exactly the items its
  // interval crossed — the no-look-ahead pair asserted both
  // ways: the founding item, already printed that morning, is
  // not printed again, and the January 16 item is not printed
  // before its date. Dismissal returns to the floor, where the
  // step's slip stands.
  testWidgets('A weekly step opens with the paper for the new morning', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const StocksDynastyApp());
    await _foundAndOpenOffice(tester);
    await tester.ensureVisible(find.text('Trading Floor'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Trading Floor'));
    await tester.pumpAndSettle();

    // The advance pressed by hand — the shared helper dismisses
    // the paper, and this test reads it first.
    final Finder floor = find.byType(TradingFloorPage);
    await tester.ensureVisible(
      find.descendant(
        of: floor,
        matching: find.byKey(const ValueKey<String>('advance-control')),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: floor,
        matching: find.widgetWithText(ElevatedButton, 'Advance One Week'),
      ),
    );
    await tester.pumpAndSettle();

    // The paper for January 9 stands before the slip: its own
    // items, the dismissal addressed to the floor it was taken
    // from — and neither neighbour week's headline anywhere on
    // it.
    expect(find.byType(NewspaperPage), findsOneWidget);
    expect(
      find.text('Motor Stocks Lead Another Brisk Advance'),
      findsOneWidget,
    );
    expect(
      find.text('The Old Year Closed in Glory on the Exchange'),
      findsNothing,
    );
    expect(
      find.text('An Irregular Week, With the Rails to the Rescue'),
      findsNothing,
    );
    expect(find.text('Back to the Trading Floor'), findsOneWidget);

    // Dismissal returns to the floor: the bar reads the new
    // morning, and the step's slip stands beneath the control.
    await tester.tap(find.byKey(const ValueKey<String>('paper-dismiss')));
    await tester.pumpAndSettle();
    expect(find.byType(NewspaperPage), findsNothing);
    expect(find.text('January 9, 1926'), findsOneWidget);
    expect(
      find.text(
        'No dividends, share actions, or delistings touched the '
        'firm in this step.',
      ),
      findsOneWidget,
    );
  });

  // A monthly step's paper (Decision 83): the month's items
  // gather onto one paper — the January 9 and January 30 items
  // standing together on the February 2 morning's issue — and
  // the February 6 item stands nowhere on it.
  testWidgets('A monthly step gathers its month onto one paper', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const StocksDynastyApp());
    await _foundAndOpenOffice(tester);

    // On the office: the monthly pace chosen, then the advance
    // pressed by hand, as in the weekly test.
    final Finder office = find.byType(OfficePage);
    await tester.ensureVisible(
      find.descendant(
        of: office,
        matching: find.widgetWithText(ElevatedButton, 'Monthly'),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: office,
        matching: find.widgetWithText(ElevatedButton, 'Monthly'),
      ),
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(
      find.descendant(
        of: office,
        matching: find.byKey(const ValueKey<String>('advance-control')),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: office,
        matching: find.widgetWithText(ElevatedButton, 'Advance One Month'),
      ),
    );
    await tester.pumpAndSettle();

    // One paper carries the whole crossed month: the first
    // week's item and the last week's item stand together, and
    // the next week's item does not.
    expect(find.byType(NewspaperPage), findsOneWidget);
    expect(
      find.text('Motor Stocks Lead Another Brisk Advance'),
      findsOneWidget,
    );
    expect(
      find.text('A Setback Early, Then the Buyers Returned'),
      findsOneWidget,
    );
    expect(
      find.text('Advances Run On, and the Chronicle Asks What Checks Them'),
      findsNothing,
    );

    // Dismissal returns to the office, its month line turned to
    // February and the step's slip standing on it.
    await tester.tap(find.byKey(const ValueKey<String>('paper-dismiss')));
    await tester.pumpAndSettle();
    expect(find.byType(NewspaperPage), findsNothing);
    expect(
      find.descendant(of: office, matching: find.text('February 1926')),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: office,
        matching: find.text(
          'No dividends, share actions, or delistings touched the '
          'firm in this step.',
        ),
      ),
      findsOneWidget,
    );
  });

  // A step crossing no dated item prints no paper (Decision 83):
  // the deck ends with the July 3, 1926 issue, so the monthly
  // march through the span prints a paper at every step until
  // the step from August 2 to September 2, whose interval holds
  // no item at all — that step completes at once, its slip
  // standing on the office and no paper anywhere.
  testWidgets('A step crossing no dated item prints no paper', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const StocksDynastyApp());
    await _foundAndOpenOffice(tester);

    final Finder office = find.byType(OfficePage);
    await tester.ensureVisible(
      find.descendant(
        of: office,
        matching: find.widgetWithText(ElevatedButton, 'Monthly'),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: office,
        matching: find.widgetWithText(ElevatedButton, 'Monthly'),
      ),
    );
    await tester.pumpAndSettle();

    // Seven monthly steps carry the firm to August 2, 1926, and
    // every one of them crosses dated items — seven papers
    // stand and are dismissed on the way.
    int papers = 0;
    for (int i = 0; i < 7; i++) {
      await tester.ensureVisible(
        find.descendant(
          of: office,
          matching: find.byKey(const ValueKey<String>('advance-control')),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(
          of: office,
          matching: find.widgetWithText(ElevatedButton, 'Advance One Month'),
        ),
      );
      await tester.pumpAndSettle();
      if (await _dismissPaperIfStanding(tester)) {
        papers++;
      }
    }
    expect(papers, 7);
    expect(
      find.descendant(of: office, matching: find.text('August 1926')),
      findsOneWidget,
    );

    // The eighth step crosses no dated item: no paper stands,
    // and the turn completes where it was taken, the slip on the
    // office and the month line turned to September.
    await tester.ensureVisible(
      find.descendant(
        of: office,
        matching: find.byKey(const ValueKey<String>('advance-control')),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: office,
        matching: find.widgetWithText(ElevatedButton, 'Advance One Month'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(NewspaperPage), findsNothing);
    expect(
      find.descendant(of: office, matching: find.text('September 1926')),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: office,
        matching: find.text(
          'No dividends, share actions, or delistings touched the '
          'firm in this step.',
        ),
      ),
      findsOneWidget,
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
/// Whether the tour's settled record for [firmID] stands in the
/// preferences file on disk, read synchronously — the settle
/// condition for the tour tests' closing reads. The settling
/// write is real file work on the real event loop, while the
/// test's clock stands still; the typed read through a fresh
/// AppPreferences can reach the file before the write lands, so
/// the closing reads wait for the record itself to stand.
bool _tourSettledOnDisk(Directory documents, String firmID) {
  final File file = File(
    '${documents.path}/${AppPreferences.preferencesFileName}',
  );
  if (!file.existsSync()) {
    return false;
  }
  try {
    final Object? json = parseJson(file.readAsStringSync());
    if (json is Map<String, Object?>) {
      final Object? raw = json[AppPreferences.tourSettledFirmIDsKey];
      if (raw is List) {
        return raw.contains(firmID);
      }
    }
  } catch (_) {
    return false;
  }
  return false;
}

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
/// The search stands on the floor's own page: since Decision 82
/// every page that manages the firm carries the same control, and
/// the office beneath the floor in the route stack has one of its
/// own. The step opens with its morning paper where it crossed
/// dated items (Decision 83), and the press dismisses it, landing
/// back on the floor with the step complete.
Future<void> _tapAdvance(WidgetTester tester) async {
  final Finder floor = find.byType(TradingFloorPage);
  await tester.ensureVisible(
    find.descendant(
      of: floor,
      matching: find.byKey(const ValueKey<String>('advance-control')),
    ),
  );
  await tester.pumpAndSettle();
  await tester.tap(
    find.descendant(
      of: floor,
      matching: find.widgetWithText(ElevatedButton, 'Advance One Week'),
    ),
  );
  await tester.pumpAndSettle();
  await _dismissPaperIfStanding(tester);
}

/// Presses the Office's own Advance control once (Decision 82):
/// the turning of the week taken from the office, with the search
/// standing on the office page for the same reason as the floor's.
/// The morning paper the step prints is dismissed on the way
/// back, as in _tapAdvance.
Future<void> _tapOfficeAdvance(WidgetTester tester) async {
  final Finder office = find.byType(OfficePage);
  await tester.ensureVisible(
    find.descendant(
      of: office,
      matching: find.byKey(const ValueKey<String>('advance-control')),
    ),
  );
  await tester.pumpAndSettle();
  await tester.tap(
    find.descendant(
      of: office,
      matching: find.widgetWithText(ElevatedButton, 'Advance One Week'),
    ),
  );
  await tester.pumpAndSettle();
  await _dismissPaperIfStanding(tester);
}

/// Presses Your Portfolio's own Advance control once (Decision
/// 82), the search standing on the portfolio page. The morning
/// paper the step prints is dismissed on the way back, as in
/// _tapAdvance.
Future<void> _tapPortfolioAdvance(WidgetTester tester) async {
  final Finder portfolio = find.byType(PortfolioPage);
  await tester.ensureVisible(
    find.descendant(
      of: portfolio,
      matching: find.byKey(const ValueKey<String>('advance-control')),
    ),
  );
  await tester.pumpAndSettle();
  await tester.tap(
    find.descendant(
      of: portfolio,
      matching: find.widgetWithText(ElevatedButton, 'Advance One Week'),
    ),
  );
  await tester.pumpAndSettle();
  await _dismissPaperIfStanding(tester);
}

/// Dismisses the morning paper where one stands (Decision 83),
/// by its one plaque, and reports whether one stood. The paper is
/// a step event: a step that crossed dated items — and every
/// founding — presents it over the screen acted on, and the
/// player dismisses it to land back there. The walks below
/// dismiss it the way a player does.
Future<bool> _dismissPaperIfStanding(WidgetTester tester) async {
  if (find.byType(NewspaperPage).evaluate().isEmpty) {
    return false;
  }
  await tester.ensureVisible(
    find.byKey(const ValueKey<String>('paper-dismiss')),
  );
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(const ValueKey<String>('paper-dismiss')));
  await tester.pumpAndSettle();
  return true;
}

/// Walks the founding flow the way the founding test does and ends
/// standing in the office: New Firm, Done through both creators in
/// order (head broker, then assistant) with the default characters,
/// the founding suggestion as the firm name, and Open the Office,
/// with the real pack load given real time to complete. The
/// founding morning opens with its paper (Decision 83): it stands
/// over the office as the walk arrives, and the walk dismisses it
/// before the office's business, as a player does.
Future<void> _foundAndOpenOffice(WidgetTester tester) async {
  await tester.tap(find.text('New Firm'));
  await tester.pumpAndSettle();
  await tester.ensureVisible(find.text('Done'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Done'));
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
  expect(find.byType(NewspaperPage), findsOneWidget);
  await _dismissPaperIfStanding(tester);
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
/// Builds an engine the way a founding builds it — the founding
/// flow's own people at the Standard start, seed 42 — and steps
/// it onto January 2, 1926, the first trading day (Decision 81),
/// with the weekly pace restored. The mirror the save and advance
/// tests play against the app: their expectations for dates,
/// fills, dividends, and cash are read from this engine and its
/// kin, never worked out by hand.
GameEngine _foundingEngine(MarketDataPack pack) {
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
  return engine;
}

Future<int> _seedOneFirm(WidgetTester tester, Directory documents) async {
  late final int netWorth;
  await tester.runAsync(() async {
    final MarketDataPack pack = await loadStarterPack();
    final GameEngine engine = _foundingEngine(pack);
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
