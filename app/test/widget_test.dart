// Widget tests for the Stocks Dynasty title screen, founding flow,
// trading floor, and saving.
//
// These replace the flutter create counter test, which named a class the
// app no longer carries. They check the title screen's content, that
// the Settings door opens the settings page, that the New Firm door
// founds a firm and opens its office, that Next on the head broker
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
// The data set tests (Decisions 136 and 137) check the
// founding page's century choice — both sets under their own
// names, nothing preselected — a founding carried through on
// the Invented Century's own pack, and a founded firm's saved
// record naming its century, the record standing first at
// the restore's door;
// a seeded firm renders as a Your Firms row with its broker and
// figures; and a Remove deletes its file only after confirmation.
// The Settings test checks the Saving choice persists. The
// tutorial tests walk the assistant's guided first trade on the
// real screens — offer, board, ticket, Buy, portfolio, advance,
// closing — and check the holding the walk produces in the saved
// firm and the tour's settled record in the preferences; and that
// declining the offer settles the tour for the firm, so a later
// arrival by Continue never offers it again. The resume tests
// (Gregory's ruling, Dec 8, 2026) leave a walk unfinished against
// its progress record, return by Continue, and check the quiet
// resume offer: its standing once per return, the walk taken up
// at the step it had reached and run home, the decline that
// settles for good, the firm never toured offered the walk
// itself, the minimal guidance form of the offer, and a resume
// taken up after the firm traded freely. The advance tests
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
// through the papers their steps cross. The sorting tests
// (Gregory's direction from play, Dec 8, 2026, extended by his
// ruling the same night to both tables) press the column headers
// of the Trading Floor board and the Your Portfolio holdings
// grid and read the standing row order against orders worked out
// from the pack and a mirror engine — the resting order on
// arrival, each column ascending and descending, the sink rule
// for rows carrying no figure standing in both directions, the
// spoken sort state on the headers, a header worked from the
// keyboard, and the tour walking its first trade across a board
// that stands sorted. The End the Tour test (Gregory's rider,
// in play, Dec 8, 2026) checks the way out of the walk stands as
// a plaque button in the tour's own button form, and still
// settles the walk as it always has. The company detail tests
// (Mockup 3, Decisions 33 and 53 to 69) open a company's page
// from the order ticket's plaque, from a holdings row's name,
// and from the morning paper's company plaques, and read the
// page against the pack, the descriptions file, and the deck
// themselves: the description standing with no header of its
// own, the dividend line in its full none form on the founding
// morning and in its paid form — whole cents and the fractional
// Gulf payment alike — once the record carries one, the price
// history stopping at the in-game date with no later point
// anywhere on the page, the connected news standing under its
// section, the citations in the one format with the Chronicle
// citation routing through the link opening seam, and the
// encyclopedia's dotted links raising their summary cards and
// leading on to the article page — the full Employees article
// reached through See Also, an entry in preparation standing in
// the same form for a term whose article is not yet written.
// The client tests (Mockups 9 and 11, Decisions 18, 19, 43, 44,
// 94, and 98) open the Client Book from the office on a Standard
// founding and read the desk against the roster itself: the
// opening three key clients standing as cards and the fourth
// face absent, the pooled book standing as one summary card and
// never a door, the firm's cash and the client funds held
// standing in two named purses, and Clara Bowtie's own page
// carrying her story as of the founding morning, her style and
// temperament, her standing instructions, and her empty account
// in the plain no-funds form. The persistence walk founds, reads
// the client book file from the saves folder beside the firm,
// grows the book by two monthly advances taken on the desk
// itself, and returns by Continue to find the grown book
// standing as it was left. The plain tests hold the roster
// parser strict, the seeding counts to Decision 18, the
// reconciliation to its dates — a later face never early, a
// closing never before its morning — the conduct law to its
// tempering, and the book's JSON to a round trip. The tray
// tests (Decisions 89, 94, 96, 97, and 98) open the Message
// Tray from the office and the Client Book on a founded firm:
// the tray fills with the mornings — house memoranda at the
// joining, correspondence on its schedule, letters of color on
// theirs — its counts standing in words, and a letter read
// where it stands; a hand-set changed-instruction letter
// answered in the tray lands in the client's standing through
// the conduct law and in the detail page's Standing
// Instructions; the assistant's conversation shows a drafted
// reply that moves nothing until its own Send is pressed, and
// a prepared ticket that executes nothing at all; and the
// tray's state persists beside the firm and restores by
// Continue. The plain tests hold the line banks strict, the
// variation engine seeded — the same firm dealt the same
// lines, another firm dealt differently — and the tray's
// generation, answering, neglect, and JSON to the same laws.
// The bankruptcy tests (Decision 8, Mockup 18, and the
// settled terms of Decisions 102, 104, and 105) hold the
// judgment to its settlement: an owing beyond everything the
// firm can raise — holdings read at their sacrifice
// realization, no reserve standing anywhere in the reading —
// standing through a further payroll settlement, never at
// the first short payroll, never where the owing clears or
// the holdings can raise it. They hold Carry On to the
// settled terms exactly — the holdings sold at sacrifice
// prices, the wage priority paid first under its window and
// cap, the rest of the owing discharged, the fixtures gone,
// the firm opening with what remains, every standing at the
// draft ceiling with the fall dated in the account's own
// record — and Begin Again to its checkpoint: the old book
// closed into the dynasty's Legacy record, its files gone,
// the new book standing at January 2, 1926 at the Standard
// opening with its tour settled, and the retired session
// writing nothing back. The screen's figures are read against
// the judgment itself, and the record stands on disk on both
// sides of the choice. The office room tests (Mockup 20 v2,
// the 0.4.x opener) hold the room to its mapping: every named
// fixture is the door to its standing surface and reaches it;
// the letter tray's badge and its spoken name carry the
// unread count the tray itself holds, never color alone; the
// furniture labels are hovers that rise on the pointer and on
// keyboard focus alike, the doors carrying their names to
// assistive technology and answering the keyboard in the
// room's traversal order; the clock and calendar door turns
// the week by the office's own Advance step; and the office
// door offers both ways out under the Exit Door Ruling — Save
// and Quit to Menu writes the firm's standing, Quit to Menu
// leaves the saved firm exactly where it stood.

import 'dart:async';
import 'dart:convert' show utf8;
import 'dart:io';
import 'dart:typed_data' show ByteData;
import 'dart:ui' show PointerDeviceKind, SemanticsAction;

import 'package:flutter/foundation.dart'
    show TargetPlatform, debugDefaultTargetPlatformOverride;
import 'package:flutter/semantics.dart' show SemanticsNode;
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stocks_dynasty/advance.dart';
import 'package:stocks_dynasty/bankruptcy.dart';
import 'package:stocks_dynasty/bankruptcy_state.dart';
import 'package:stocks_dynasty/circle.dart';
import 'package:stocks_dynasty/circle_state.dart';
import 'package:stocks_dynasty/client_state.dart';
import 'package:stocks_dynasty/client_trading.dart';
import 'package:stocks_dynasty/clients.dart';
import 'package:stocks_dynasty/commission.dart';
import 'package:stocks_dynasty/company.dart';
import 'package:stocks_dynasty/conversation.dart';
import 'package:stocks_dynasty/credits.dart';
import 'package:stocks_dynasty/data_set.dart';
import 'package:stocks_dynasty/encyclopedia.dart';
import 'package:stocks_dynasty/era.dart';
import 'package:stocks_dynasty/era_state.dart';
import 'package:stocks_dynasty/exchange_traded_funds.dart';
import 'package:stocks_dynasty/founding.dart';
import 'package:stocks_dynasty/house.dart';
import 'package:stocks_dynasty/house_state.dart';
import 'package:stocks_dynasty/index_fund.dart';
import 'package:stocks_dynasty/index_levels.dart';
import 'package:stocks_dynasty/index_options.dart';
import 'package:stocks_dynasty/links.dart';
import 'package:stocks_dynasty/main.dart';
import 'package:stocks_dynasty/news.dart';
import 'package:stocks_dynasty/offering_state.dart';
import 'package:stocks_dynasty/offerings.dart';
import 'package:stocks_dynasty/online_channel.dart';
import 'package:stocks_dynasty/options.dart';
import 'package:stocks_dynasty/posture.dart';
import 'package:stocks_dynasty/rivals.dart';
import 'package:stocks_dynasty/rivals_state.dart';
import 'package:stocks_dynasty/saves.dart';
import 'package:stocks_dynasty/settings.dart';
import 'package:stocks_dynasty/staffing.dart';
import 'package:stocks_dynasty/staffing_state.dart';
import 'package:stocks_dynasty/technology.dart';
import 'package:stocks_dynasty/trading.dart';
import 'package:stocks_dynasty/tray.dart';
import 'package:stocks_dynasty/tray_state.dart';
import 'package:stocks_dynasty/variation.dart';
import 'package:stocks_dynasty/venture_catalog.dart';
import 'package:stocks_dynasty/venture_ledger.dart';
import 'package:stocks_dynasty/venture_state.dart';
import 'package:stocks_dynasty/ventures.dart';
import 'package:stocks_dynasty_data/stocks_dynasty_data.dart';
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

  testWidgets('Settings opens the settings page with its six sections', (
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
    // The Encyclopedia section stands last (Decision 247's
    // choice), below the fold the page opens on: the page is
    // dragged to its foot to bring the section into the built
    // window.
    await tester.drag(find.byType(ListView), const Offset(0, -900));
    await tester.pumpAndSettle();
    expect(find.text('The Encyclopedia'), findsOneWidget);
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
    expect(find.text('Next'), findsOneWidget);
    expect(find.text('Done'), findsNothing);

    await tester.ensureVisible(find.text('Next'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();

    // Next on the head broker steps forward to the assistant
    // creator, and Done stands only on the assistant (Gregory's
    // ruling, Dec 24, 2026): the walk passes
    // both creators before the firm is named, so no firm is seated
    // with the drawn default assistant standing in for one the
    // player never made.
    expect(find.text('Create Your Assistant'), findsOneWidget);
    expect(find.text('Found Your Firm'), findsNothing);

    await tester.ensureVisible(find.text('Done'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();

    // Step 2: firm naming, with the difficulty choice. At the
    // head of the page stands the century choice (Decisions 136
    // and 137): both sets under their own names, each with its
    // one plain sentence, and nothing preselected — the office
    // does not open until the player chooses.
    expect(find.text('Found Your Firm'), findsOneWidget);
    expect(find.text('Choose Your Century'), findsOneWidget);
    expect(find.text('Real World Data'), findsOneWidget);
    expect(find.text('Invented Century'), findsOneWidget);
    expect(
      find.text(
        'The historical record, reconstructed — the real '
        'companies of the century, at the prices the record '
        'carries, in the years the record gives them.',
      ),
      findsOneWidget,
    );
    expect(
      find.text(
        'A century invented for the game — companies that '
        'never stood on any exchange, with prices, fortunes, '
        'and stories of their own, in the manner of the record.',
      ),
      findsOneWidget,
    );
    expect(find.text('Name Your Firm'), findsOneWidget);
    expect(find.text('Choose How You Start'), findsOneWidget);
    expect(find.text('Open the Office'), findsOneWidget);
    expect(
      find.text('The office opens once a century stands chosen.'),
      findsOneWidget,
    );

    // Take the founding suggestion, so the firm name field itself
    // carries the chosen name. The field already carries the first
    // suggestion as its starting text, so plain text matching finds
    // both the field and the plaque; the plaque is the button.
    await tester.tap(find.widgetWithText(ElevatedButton, 'Chen & Co.'));
    await tester.pumpAndSettle();

    // Stand the founding on the historical century: the hint
    // under the office plaque gives way once a century stands.
    // The standing is stood by the founding state's own field
    // (see _standFoundingOnRealWorld): the page itself
    // presents this set as coming soon and refuses its
    // taking, and the walk under the selection is what this
    // test exercises.
    await _standFoundingOnRealWorld(tester);
    expect(
      find.text('The office opens once a century stands chosen.'),
      findsNothing,
    );

    await tester.ensureVisible(find.text('Open the Office'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Open the Office'));
    // Opening the office awaits the real starter pack load (a real
    // asset read), which the test clock cannot complete on its own;
    // the wait stands on the load's completion — the founding
    // morning's paper standing — not on a fixed window of time.
    await _awaitFoundingPaper(tester);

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
    expect(find.text('\$14,000'), findsOneWidget);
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
    // the chosen name. The office's own step back goes by its route:
    // the room carries no back button (Mockup 20).
    await _backFromOffice(tester);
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
    'Next on the head broker steps forward to the assistant creator',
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

      // The head broker stage offers Next and no Done (Gregory's
      // ruling, Dec 24, 2026): Next here does not leave for firm
      // naming — it steps forward to the assistant creator, so
      // the assistant is created, never defaulted.
      expect(find.text('Next'), findsOneWidget);
      expect(find.text('Done'), findsNothing);
      await tester.ensureVisible(find.text('Next'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
      expect(find.text('Create Your Assistant'), findsOneWidget);
      expect(find.text('Assistant Name'), findsOneWidget);
      expect(find.text('Found Your Firm'), findsNothing);
      // The assistant stage carries Done, and Next is gone.
      expect(find.text('Done'), findsOneWidget);
      expect(find.text('Next'), findsNothing);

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
      // Co. and open the office, the pack load awaited on its
      // completion below.
      await tester.tap(find.widgetWithText(ElevatedButton, 'Whitman & Co.'));
      await tester.pumpAndSettle();
      // The century: stood on the Real World set by the
      // founding state's own field (see
      // _standFoundingOnRealWorld).
      await _standFoundingOnRealWorld(tester);
      await tester.ensureVisible(find.text('Open the Office'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Open the Office'));
      await _awaitFoundingPaper(tester);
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

  // The creation flow's button readings stand pinned
  // (Gregory's ruling, Dec 24, 2026): Next on the head broker,
  // Done on the assistant, and Done completes creation as it
  // always has.
  testWidgets(
    'The creation flow reads Next on the head broker and Done on the assistant',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1440, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(const StocksDynastyApp());
      await tester.tap(find.text('New Firm'));
      await tester.pumpAndSettle();

      // The head broker stage offers Next, and no Done.
      expect(find.text('Create Your Head Broker'), findsOneWidget);
      expect(find.text('Next'), findsOneWidget);
      expect(find.text('Done'), findsNothing);

      // Next lands on the assistant stage.
      await tester.ensureVisible(find.text('Next'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
      expect(find.text('Create Your Assistant'), findsOneWidget);

      // The assistant stage offers Done, and no Next.
      expect(find.text('Done'), findsOneWidget);
      expect(find.text('Next'), findsNothing);

      // Done completes creation: the walk leaves for firm naming.
      await tester.ensureVisible(find.text('Done'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();
      expect(find.text('Found Your Firm'), findsOneWidget);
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
    final int commission = CommissionSchedule.nyseFixed.commissionCentsOn(
      openingDay,
      priceEighths: openingPoint.closeEighths,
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
    // less the payroll the week's payday settled on the step
    // (Decision 93, the house economics build) — the head
    // broker's $10.00 salary, with no client commissions in the
    // period to share — and the portfolio carries the holding.
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byType(OfficePage),
        matching: find.text(formatCents(cashBefore - totalCost - 1000)),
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
      final int commission = CommissionSchedule.nyseFixed.commissionCentsOn(
        openingDay,
        priceEighths: openingPoint.closeEighths,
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

  // The century choice (Decisions 136 and 137): the Invented
  // Century stands to be chosen beside the historical set, its
  // packs landed from the Data lane and bundled — a founding on
  // it opens its office on its own pack, its own paper, and its
  // own companies, and the firm the book restores stands back
  // in that same century. The selection is proven both ways:
  // the whole standing suite founds on Real World Data, and
  // this test founds on the Invented Century.
  testWidgets('The founding opens on the Invented Century', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final Directory documents = _tempSaveFolder(tester);

    await tester.pumpWidget(const StocksDynastyApp());
    await tester.tap(find.text('New Firm'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Next'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Done'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    expect(find.byType(FirmNamingPage), findsOneWidget);

    // Nothing is preselected: the office plaque stands disabled
    // until a century stands chosen.
    final ElevatedButton officePlaque = tester.widget<ElevatedButton>(
      find.ancestor(
        of: find.text('Open the Office'),
        matching: find.byType(ElevatedButton),
      ),
    );
    expect(officePlaque.onPressed, isNull);

    // Both centuries stand landed: the bundle carries the
    // Invented Century's founding pack, and no card states a
    // pack still to land.
    late final bool inventedLanded;
    await tester.runAsync(() async {
      inventedLanded = await dataSetFoundingPackStandsLanded(
        GameDataSet.inventedCentury,
      );
    });
    expect(inventedLanded, isTrue);
    await tester.pumpAndSettle();
    expect(find.text('Its first pack has not landed yet.'), findsNothing);

    // Choose the Invented Century and open the office: the
    // founding morning opens with the invented set's own paper,
    // and dismissing it lands the walk in the office.
    await tester.tap(find.widgetWithText(ElevatedButton, 'Chen & Co.'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(
      find.widgetWithText(ElevatedButton, 'Invented Century'),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ElevatedButton, 'Invented Century'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Open the Office'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Open the Office'));
    await _awaitFoundingPaper(tester);
    expect(find.byType(NewspaperPage), findsOneWidget);
    await _dismissPaperIfStanding(tester);
    expect(find.byType(OfficePage), findsOneWidget);

    // The founded firm stands on the invented set's own record:
    // its save names the trial pack, and its data set record
    // names the Invented Century plainly.
    await _settleUntilLong(tester, () => _readOnlySavedFirm(documents) != null);
    final GameSave save = _readOnlySavedFirm(documents)!;
    expect(save.packID, 'pack-trial-era1');
    final File recordFile = File(
      '${documents.path}/saves/data-sets/${save.firmID}.json',
    );
    await _settleUntilLong(tester, () => recordFile.existsSync());
    final String recordText = recordFile.readAsStringSync();
    expect(recordText, contains('"invented-century"'));
    expect(recordText, contains('"Invented Century"'));

    // The restore stands the firm back in its own century: the
    // office opens again by Continue, on the same pack.
    await _leaveOfficeToTitle(tester);
    await _continueToOffice(tester);

    // The run stands back on the historical set for the tests
    // that follow.
    standOnDataSet(GameDataSet.realWorld);
  });

  // Gregory's ruling (Dec 24, 2026): for now the game runs on
  // the fictional set alone. The founding page offers the
  // Invented Century as the selectable set, and presents Real
  // World Data as a coming soon feature — named, visible, and
  // not selectable: its card carries the standing in words,
  // its plaque carries no press, and a taking attempted on it
  // leaves the choice unstood.
  testWidgets(
    'The founding presents Real World Data as coming soon and '
    'refuses its taking',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1440, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      _tempSaveFolder(tester);

      await tester.pumpWidget(const StocksDynastyApp());
      await tester.tap(find.text('New Firm'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Next'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Done'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();
      expect(find.byType(FirmNamingPage), findsOneWidget);

      // Both sets stand named at the head of the page, each
      // with its one plain sentence, and the Real World card
      // carries its standing in words.
      expect(find.text('Real World Data'), findsOneWidget);
      expect(find.text('Invented Century'), findsOneWidget);
      expect(find.text('Coming soon.'), findsOneWidget);

      // The Real World plaque carries no press; the Invented
      // Century plaque stands ready to be taken.
      final ElevatedButton realWorldPlaque = tester.widget<ElevatedButton>(
        find.widgetWithText(ElevatedButton, 'Real World Data'),
      );
      expect(realWorldPlaque.onPressed, isNull);
      final ElevatedButton inventedPlaque = tester.widget<ElevatedButton>(
        find.widgetWithText(ElevatedButton, 'Invented Century'),
      );
      expect(inventedPlaque.onPressed, isNotNull);

      // A taking attempted on the coming soon card leaves the
      // choice unstood: the office plaque still stands
      // disabled, and its hint still stands.
      await tester.ensureVisible(
        find.widgetWithText(ElevatedButton, 'Real World Data'),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(ElevatedButton, 'Real World Data'));
      await tester.pumpAndSettle();
      expect(
        find.text('The office opens once a century stands chosen.'),
        findsOneWidget,
      );
      final ElevatedButton officePlaque = tester.widget<ElevatedButton>(
        find.ancestor(
          of: find.text('Open the Office'),
          matching: find.byType(ElevatedButton),
        ),
      );
      expect(officePlaque.onPressed, isNull);

      // The fictional set takes as it always has: its taking
      // stands the choice, and the hint gives way.
      await tester.ensureVisible(
        find.widgetWithText(ElevatedButton, 'Invented Century'),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(ElevatedButton, 'Invented Century'));
      await tester.pumpAndSettle();
      expect(
        find.text('The office opens once a century stands chosen.'),
        findsNothing,
      );
    },
  );

  // The gate stands at the selection alone (Gregory's ruling,
  // Dec 24, 2026): a firm founded on the Real World set saves
  // and restores exactly as it did — in its own century, on
  // its own pack — and the restore reads the century from the
  // firm's own record as it always has.
  testWidgets('A Real World save still restores', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final Directory documents = _tempSaveFolder(tester);

    await tester.pumpWidget(const StocksDynastyApp());
    await _foundAndOpenOffice(tester);

    // The founded firm stands on the historical set's own
    // pack, as its save names it.
    await _settleUntilLong(tester, () => _readOnlySavedFirm(documents) != null);
    expect(_readOnlySavedFirm(documents)?.packID, 'starter-1926-h1');

    // Out to the title and back by Continue: the office opens
    // on the same firm, and the run stands in the Real World
    // century the firm was founded in.
    await _leaveOfficeToTitle(tester);
    await _continueToOffice(tester);
    expect(standingDataSet, GameDataSet.realWorld);
    expect(
      find.descendant(
        of: find.byType(OfficePage),
        matching: find.text('Chen & Co.'),
      ),
      findsOneWidget,
    );
  });

  // The standing set is part of the game's saved state, named
  // in it plainly (Decision 136): a founded firm's own record
  // names its century beside its save, and the restore reads
  // the record first — a firm whose record names the Invented
  // Century is restored against that century's pack, even
  // though its save's pack identity is the historical set's,
  // and the mismatch is refused plainly at the door.
  testWidgets('A founded firm carries its century in its saved record', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final Directory documents = _tempSaveFolder(tester);

    await tester.pumpWidget(const StocksDynastyApp());
    await _foundAndOpenOffice(tester);

    await _settleUntilLong(tester, () => _readOnlySavedFirm(documents) != null);
    final String firmID = _readOnlySavedFirm(documents)!.firmID;
    final File recordFile = File(
      '${documents.path}/saves/data-sets/$firmID.json',
    );
    await _settleUntilLong(tester, () => recordFile.existsSync());
    final String recordText = recordFile.readAsStringSync();
    expect(recordText, contains('"real-world-data"'));
    expect(recordText, contains('"Real World Data"'));
    late final GameDataSet? recorded;
    await tester.runAsync(() async {
      recorded = await FirmSaveStore.inDirectory(documents)
          .loadDataSetRecord(firmID);
    });
    expect(recorded, GameDataSet.realWorld);

    // The record stands first at the door: name the Invented
    // Century in this firm's record, and the restore loads that
    // century's pack — whereupon the save's own pack identity,
    // the historical set's, refuses the opening plainly, and
    // the firm is left untouched. Had the door read the save's
    // pack identity instead of the record, the firm would have
    // opened; the record governs.
    await tester.runAsync(() async {
      await FirmSaveStore.inDirectory(documents)
          .saveDataSetRecord(firmID, GameDataSet.inventedCentury);
    });
    await _leaveOfficeToTitle(tester);
    await tester.tap(find.text('Continue'));
    await _settleUntil(
      tester,
      () => find
          .text(
            'This saved firm belongs to a different market record '
            'than the data bundled with the game, so it cannot be '
            'opened. The saved firm has been left untouched.',
          )
          .evaluate()
          .isNotEmpty,
    );
    expect(find.byType(OfficePage), findsNothing);
    await tester.tap(find.text('Back'));
    await tester.pumpAndSettle();

    // The run stands back on the historical set, as above.
    standOnDataSet(GameDataSet.realWorld);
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
    final int commission = CommissionSchedule.nyseFixed.commissionCentsOn(
      openingDay,
      priceEighths: openingPoint.closeEighths,
      shares: shares,
    );
    final int totalCost = tradeValue + commission;
    final int cashBefore = Difficulty.standard.startingCapitalCents;

    await _foundAndOpenOffice(tester);

    // The founding write lands as the store answers: the book
    // holds the firm at its starting capital.
    await _settleUntilLong(tester, () => _readOnlySavedFirm(documents) != null);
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
    await _settleUntilLong(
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
    // office, firm naming, character creation. The office's step
    // goes by its route: the room carries no back button.
    await tester.pageBack();
    await tester.pumpAndSettle();
    await _backFromOffice(tester);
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
    expect(find.textContaining('Press Begin the Walkthrough'), findsOneWidget);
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
    expect(find.textContaining('Press any name on the board'), findsOneWidget);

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
    await _settleUntilLong(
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
    await _settleUntilLong(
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
    await _settleUntilLong(tester, () => _readOnlySavedFirm(documents) != null);
    final GameSave saved = _readOnlySavedFirm(documents)!;
    await _settleUntilLong(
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
    await _leaveOfficeToTitle(tester);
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
    await tester.ensureVisible(find.text('Next'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Next'));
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
    // The century: stood on the Real World set by the
    // founding state's own field (see
    // _standFoundingOnRealWorld).
    await _standFoundingOnRealWorld(tester);
    await tester.ensureVisible(find.text('Open the Office'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Open the Office'));
    await _awaitFoundingPaper(tester);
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
    expect(find.textContaining('press Begin the Walkthrough'), findsOneWidget);
    expect(find.text('Begin the Walkthrough'), findsOneWidget);
    expect(find.text('No Thank You'), findsOneWidget);
  });

  // The quiet resume (Gregory's ruling, Dec 8, 2026): a walk left
  // unfinished when the firm is put down stands recorded against
  // the firm, and the return by Continue is offered its resume —
  // once, by the firm's own assistant, naming where the walk
  // stopped. Taking it up re-enters the walk at the step it had
  // reached, the earlier steps not repeated, and runs it home;
  // the progress record goes with the settling.
  testWidgets('An unfinished tour offers its resume on return, and resumes', (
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
    await _settleUntilLong(tester, () => _readOnlySavedFirm(documents) != null);
    final String firmID = _readOnlySavedFirm(documents)!.firmID;

    // Begin the walk and carry it to the Buy step: the floor, the
    // board, Steel chosen, the quantity typed.
    await tester.ensureVisible(find.text('Begin the Walkthrough'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Begin the Walkthrough'));
    await tester.pumpAndSettle();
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
    final Finder quantityField = find.byKey(
      const ValueKey<String>('order-quantity'),
    );
    await tester.ensureVisible(quantityField);
    await tester.pumpAndSettle();
    await tester.enterText(quantityField, '15');
    await tester.pumpAndSettle();
    expect(find.textContaining('press Buy on the ticket'), findsOneWidget);

    // The walk's standing stands recorded against the firm at the
    // Buy step — the record a return visit reads.
    await _settleUntilLong(
      tester,
      () => _tourProgressStepOnDisk(documents, firmID) == 'buy',
    );
    expect(_tourProgressStepOnDisk(documents, firmID), 'buy');

    // Leave the firm mid-walk: back to the office, and down the
    // founding chain to the title screen.
    await tester.pageBack();
    await tester.pumpAndSettle();
    await _leaveOfficeToTitle(tester);

    // Return by Continue: the resume offer stands in the office —
    // the firm's own assistant at its head, the walk named
    // unfinished where it stopped, and its two answers. The first
    // offer does not stand in its place.
    await _continueToOffice(tester);
    await _settleUntil(
      tester,
      () => find.textContaining('stands unfinished').evaluate().isNotEmpty,
    );
    expect(find.text('Clara Doyle · Office Clerk'), findsOneWidget);
    expect(find.textContaining('stands unfinished'), findsOneWidget);
    expect(find.textContaining('with the trade still to make'), findsOneWidget);
    expect(find.text('Resume the Walkthrough'), findsOneWidget);
    expect(find.text('No Thank You'), findsOneWidget);
    expect(
      find.textContaining('walk you through your first trade'),
      findsNothing,
    );

    // Take the walk up: the office points at the Trading Floor,
    // where the walk waits — and the steps already completed do
    // not speak again.
    await tester.ensureVisible(find.text('Resume the Walkthrough'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Resume the Walkthrough'));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('Our walk waits on the Trading Floor'),
      findsOneWidget,
    );
    expect(
      find.textContaining('We begin where every trade begins'),
      findsNothing,
    );
    await tester.ensureVisible(find.text('Trading Floor'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Trading Floor'));
    await tester.pumpAndSettle();
    expect(find.textContaining('press Buy on the ticket'), findsOneWidget);
    expect(find.textContaining('Press any name on the board'), findsNothing);
    expect(find.textContaining('Set the quantity'), findsNothing);

    // Make the trade the walk was waiting on: Steel on the
    // ticket, fifteen shares, Buy — a real fill in this visit,
    // and the Each Turn save carries the holding.
    await tester.ensureVisible(
      find.byKey(ValueKey<String>('board-row-${steel.id}')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(ValueKey<String>('board-row-${steel.id}')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(quantityField);
    await tester.pumpAndSettle();
    await tester.enterText(quantityField, '15');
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
    expect(
      find.textContaining('commission on the trade came to'),
      findsOneWidget,
    );
    await _settleUntilLong(
      tester,
      () =>
          _readOnlySavedFirm(documents)?.firmPortfolio.sharesOf(steel.id) == 15,
    );

    // The walk runs home from the step it resumed at: the
    // portfolio, the turning week, the closing line, and its
    // Thank You — as the first visit's walk runs them.
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(
      find.textContaining('Open Your Portfolio, and we will look'),
      findsOneWidget,
    );
    await tester.ensureVisible(find.text('Your Portfolio'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Your Portfolio'));
    await tester.pumpAndSettle();
    expect(find.textContaining('book of the firm'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Trading Floor'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Trading Floor'));
    await tester.pumpAndSettle();
    await _tapAdvance(tester);
    expect(find.textContaining('Step back to the office'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.textContaining('That is the whole of it'), findsOneWidget);
    await tester.ensureVisible(find.text('Thank You'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Thank You'));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey<String>('assistant-plaque')),
      findsNothing,
    );

    // The tour stands settled for the firm, and its progress
    // record went with the settling — no resume stands against a
    // finished walk.
    await _settleUntilLong(tester, () => _tourSettledOnDisk(documents, firmID));
    await _settleUntilLong(
      tester,
      () => _tourProgressStepOnDisk(documents, firmID) == null,
    );
    expect(_tourProgressStepOnDisk(documents, firmID), isNull);
  });

  // Declining the resume offer settles the tour for good: the
  // record clears with the settling, and a later return is
  // offered nothing at all — no resume, and no first offer in its
  // place.
  testWidgets('Declining the resume settles the tour for good', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final Directory documents = _tempSaveFolder(tester);

    await tester.pumpWidget(const StocksDynastyApp());
    await _foundAndOpenOffice(tester);
    await _settleUntilLong(tester, () => _readOnlySavedFirm(documents) != null);
    final String firmID = _readOnlySavedFirm(documents)!.firmID;

    // Begin the walk and carry it onto the board, then leave.
    await tester.ensureVisible(find.text('Begin the Walkthrough'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Begin the Walkthrough'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Trading Floor'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Trading Floor'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Press any name on the board'), findsOneWidget);
    await _settleUntilLong(
      tester,
      () => _tourProgressStepOnDisk(documents, firmID) == 'board',
    );
    await tester.pageBack();
    await tester.pumpAndSettle();
    await _leaveOfficeToTitle(tester);

    // Return: the resume offer stands, naming the board.
    await _continueToOffice(tester);
    await _settleUntil(
      tester,
      () => find.textContaining('stands unfinished').evaluate().isNotEmpty,
    );
    expect(
      find.textContaining('the board on the Trading Floor'),
      findsOneWidget,
    );

    // Decline it: the plaque leaves at once.
    await tester.ensureVisible(find.text('No Thank You'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('No Thank You'));
    await tester.pumpAndSettle();
    expect(find.text('Resume the Walkthrough'), findsNothing);
    expect(
      find.byKey(const ValueKey<String>('assistant-plaque')),
      findsNothing,
    );

    // The settling stands on disk, and the progress went with it.
    await _settleUntilLong(tester, () => _tourSettledOnDisk(documents, firmID));
    await _settleUntilLong(
      tester,
      () => _tourProgressStepOnDisk(documents, firmID) == null,
    );
    expect(_tourProgressStepOnDisk(documents, firmID), isNull);

    // Back to the title and return once more: nothing is offered.
    await _backFromOffice(tester);
    expect(find.text('Continue'), findsOneWidget);
    await _continueToOffice(tester);
    await _pumpRealRounds(tester);
    expect(find.text('Resume the Walkthrough'), findsNothing);
    expect(find.text('Begin the Walkthrough'), findsNothing);
    expect(
      find.byKey(const ValueKey<String>('assistant-plaque')),
      findsNothing,
    );
    expect(find.byType(NewspaperPage), findsNothing);
  });

  // The resume offer is per return, not a nag: it stands once in
  // a visit however the player moves within the visit, and
  // leaving a return unanswering offers it again on the next.
  testWidgets('The resume offer stands once per return', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final Directory documents = _tempSaveFolder(tester);

    await tester.pumpWidget(const StocksDynastyApp());
    await _foundAndOpenOffice(tester);
    await _settleUntilLong(tester, () => _readOnlySavedFirm(documents) != null);
    final String firmID = _readOnlySavedFirm(documents)!.firmID;

    // Begin the walk, carry it onto the board, and leave.
    await tester.ensureVisible(find.text('Begin the Walkthrough'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Begin the Walkthrough'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Trading Floor'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Trading Floor'));
    await tester.pumpAndSettle();
    await _settleUntilLong(
      tester,
      () => _tourProgressStepOnDisk(documents, firmID) == 'board',
    );
    await tester.pageBack();
    await tester.pumpAndSettle();
    await _leaveOfficeToTitle(tester);

    // The first return: the offer stands, once.
    await _continueToOffice(tester);
    await _settleUntil(
      tester,
      () => find.textContaining('stands unfinished').evaluate().isNotEmpty,
    );
    expect(find.textContaining('stands unfinished'), findsOneWidget);
    expect(find.text('Resume the Walkthrough'), findsOneWidget);

    // Move within the visit — to the floor and back. The offer
    // does not stand on the floor, and back in the office the
    // same standing offer stands, still the one.
    await tester.ensureVisible(find.text('Trading Floor'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Trading Floor'));
    await tester.pumpAndSettle();
    expect(find.text('Resume the Walkthrough'), findsNothing);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.textContaining('stands unfinished'), findsOneWidget);
    expect(find.text('Resume the Walkthrough'), findsOneWidget);

    // Leave this return unanswering, and come back: the offer
    // stands again on the new return, once.
    await _backFromOffice(tester);
    expect(find.text('Continue'), findsOneWidget);
    await _continueToOffice(tester);
    await _settleUntil(
      tester,
      () => find.textContaining('stands unfinished').evaluate().isNotEmpty,
    );
    expect(find.textContaining('stands unfinished'), findsOneWidget);
    expect(find.text('Resume the Walkthrough'), findsOneWidget);
  });

  // A firm founded but never toured — the walk never began, so no
  // progress stands against it — is offered the walk itself on
  // its return, not a resume.
  testWidgets('A firm never toured is offered the walk on return', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final Directory documents = _tempSaveFolder(tester);

    await tester.pumpWidget(const StocksDynastyApp());
    await _foundAndOpenOffice(tester);

    // The first offer stands; leave it unanswered and put the
    // firm down. The founding write lands first — Continue reads
    // the book it stands in.
    await _settleUntilLong(tester, () => _readOnlySavedFirm(documents) != null);
    expect(find.text('Begin the Walkthrough'), findsOneWidget);
    await _leaveOfficeToTitle(tester);

    // Return: the walk itself is offered, in its first form.
    await _continueToOffice(tester);
    await _settleUntil(
      tester,
      () => find.text('Begin the Walkthrough').evaluate().isNotEmpty,
    );
    expect(find.text('Begin the Walkthrough'), findsOneWidget);
    expect(
      find.textContaining('walk you through your first trade'),
      findsOneWidget,
    );
    expect(find.text('Resume the Walkthrough'), findsNothing);
    expect(find.textContaining('stands unfinished'), findsNothing);
  });

  // The quiet resume at minimal guidance: no panel, one quiet
  // line naming where the walk stopped and carrying its action,
  // and the two quiet answers — the first offer's minimal form,
  // at the second asking.
  testWidgets('The quiet resume at minimal guidance names its action', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final Directory documents = _tempSaveFolder(tester);

    await tester.pumpWidget(const StocksDynastyApp());

    // Found a Hardcore firm, as the minimal offer test founds it.
    await tester.tap(find.text('New Firm'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Next'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Next'));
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
    // The century: stood on the Real World set by the
    // founding state's own field (see
    // _standFoundingOnRealWorld).
    await _standFoundingOnRealWorld(tester);
    await tester.ensureVisible(find.text('Open the Office'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Open the Office'));
    await _awaitFoundingPaper(tester);
    expect(find.byType(NewspaperPage), findsOneWidget);
    await _dismissPaperIfStanding(tester);
    expect(find.byType(OfficePage), findsOneWidget);
    await _settleUntilLong(tester, () => _readOnlySavedFirm(documents) != null);
    final String firmID = _readOnlySavedFirm(documents)!.firmID;

    // Begin the walk from the quiet offer and carry it onto the
    // board, then leave the firm. The offer is scrolled into
    // view first, as the sibling walks do: the office grew by
    // the house lines and the catalog plaque (the house
    // economics build), and the plaque now stands below the
    // fold of a first arrival.
    await tester.ensureVisible(find.text('Begin the Walkthrough'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Begin the Walkthrough'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Trading Floor'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Trading Floor'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Press any name on the board'), findsOneWidget);
    await _settleUntilLong(
      tester,
      () => _tourProgressStepOnDisk(documents, firmID) == 'board',
    );
    await tester.pageBack();
    await tester.pumpAndSettle();
    await _leaveOfficeToTitle(tester);

    // Return: the resume offer in its minimal form — no panel
    // stands, the one quiet line names where the walk stopped
    // and carries its action, and both quiet answers stand
    // beside it.
    await _continueToOffice(tester);
    await _settleUntil(
      tester,
      () => find.textContaining('stands unfinished').evaluate().isNotEmpty,
    );
    expect(
      find.byKey(const ValueKey<String>('assistant-plaque')),
      findsNothing,
    );
    expect(find.textContaining('stands unfinished'), findsOneWidget);
    expect(
      find.textContaining('the board on the Trading Floor'),
      findsOneWidget,
    );
    expect(find.textContaining('press Resume the Walkthrough'), findsOneWidget);
    expect(find.text('Resume the Walkthrough'), findsOneWidget);
    expect(find.text('No Thank You'), findsOneWidget);

    // Take it up: the walk stands where it stopped, and the
    // office points at the floor where it waits. The offer is
    // scrolled into view first, as above.
    await tester.ensureVisible(find.text('Resume the Walkthrough'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Resume the Walkthrough'));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('Our walk waits on the Trading Floor'),
      findsOneWidget,
    );
  });

  // A firm that traded freely between the walk's leaving and its
  // resume — the offer standing unanswered, the tour inert — takes
  // the walk up at its step all the same, and the fill the walk's
  // lines speak of is the live one made in the return visit.
  testWidgets('A tour resumes after the firm has traded freely', (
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
    await _settleUntilLong(tester, () => _readOnlySavedFirm(documents) != null);
    final String firmID = _readOnlySavedFirm(documents)!.firmID;

    // Begin the walk and carry it to the Buy step, then leave.
    await tester.ensureVisible(find.text('Begin the Walkthrough'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Begin the Walkthrough'));
    await tester.pumpAndSettle();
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
    final Finder quantityField = find.byKey(
      const ValueKey<String>('order-quantity'),
    );
    await tester.ensureVisible(quantityField);
    await tester.pumpAndSettle();
    await tester.enterText(quantityField, '15');
    await tester.pumpAndSettle();
    await _settleUntilLong(
      tester,
      () => _tourProgressStepOnDisk(documents, firmID) == 'buy',
    );
    await tester.pageBack();
    await tester.pumpAndSettle();
    await _leaveOfficeToTitle(tester);

    // Return, and trade freely with the resume offer standing
    // unanswered in the office: five shares of Steel, the tour
    // inert throughout.
    await _continueToOffice(tester);
    await _settleUntil(
      tester,
      () => find.textContaining('stands unfinished').evaluate().isNotEmpty,
    );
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
    await tester.ensureVisible(quantityField);
    await tester.pumpAndSettle();
    await tester.enterText(quantityField, '5');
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
    expect(find.textContaining('Bought 5 shares'), findsOneWidget);
    await _settleUntilLong(
      tester,
      () =>
          _readOnlySavedFirm(documents)?.firmPortfolio.sharesOf(steel.id) == 5,
    );
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.textContaining('stands unfinished'), findsOneWidget);

    // Take the walk up and make its trade: seven shares this
    // time, and the fill note speaks of this visit's fill.
    await tester.ensureVisible(find.text('Resume the Walkthrough'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Resume the Walkthrough'));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('Our walk waits on the Trading Floor'),
      findsOneWidget,
    );
    await tester.ensureVisible(find.text('Trading Floor'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Trading Floor'));
    await tester.pumpAndSettle();
    expect(find.textContaining('press Buy on the ticket'), findsOneWidget);
    await tester.ensureVisible(
      find.byKey(ValueKey<String>('board-row-${steel.id}')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(ValueKey<String>('board-row-${steel.id}')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(quantityField);
    await tester.pumpAndSettle();
    await tester.enterText(quantityField, '7');
    await tester.pumpAndSettle();
    await tester.ensureVisible(ticket);
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: ticket,
        matching: find.widgetWithText(ElevatedButton, 'Buy'),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      find.textContaining(
        '7 shares of United States Steel Corporation '
        'stand in the name of the firm',
      ),
      findsOneWidget,
    );
    expect(
      find.textContaining('commission on the trade came to'),
      findsOneWidget,
    );

    // End the tour from the floor plaque: the walk closes and
    // settles, its work in this visit done.
    await tester.ensureVisible(find.text('End the Tour'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('End the Tour'));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey<String>('assistant-plaque')),
      findsNothing,
    );
    await _settleUntilLong(tester, () => _tourSettledOnDisk(documents, firmID));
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
    await _settleUntilLong(tester, () => _readOnlySavedFirm(documents) != null);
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
      await _settleUntilLong(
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
    // February. Nothing was traded, only time was turned — and
    // the payroll settled at each weekly payday (Decision 93,
    // the house economics build): five paydays at the head
    // broker's $10.00 salary, with no commissions in the period
    // to share — and, the steps having crossed February 2, one
    // month of the ticker service's lease at $25.00 settled
    // with the last of them (the technology pass, Decision
    // 107) — is the whole of what the cash gave up.
    expect(
      find.descendant(of: office, matching: find.text('February 1926')),
      findsOneWidget,
    );
    expect(
      _readOnlySavedFirm(documents)?.firmPortfolio.cashCents,
      Difficulty.standard.startingCapitalCents - 5 * 1000 - 2500,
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
    // cent, less the payroll the weekly paydays settled along
    // the way (Decision 93, the house economics build): the
    // mirror carries no household, so its cash stands higher
    // than the firm's by one $10.00 head-broker salary for
    // every weekly step taken — no client traded in this flow,
    // so no commission share stands beside the salary — and by
    // one month of the ticker service's lease at $25.00, the
    // steps having crossed February 2 on their way to the
    // dividend (the technology pass, Decision 107).
    expect(
      find.descendant(
        of: portfolio,
        matching: find.text(
          formatCents(expectedCashCents - expectedSteps * 1000 - 2500),
        ),
      ),
      findsOneWidget,
    );
    // ...and the dividend income line stands under the band,
    // its first word the encyclopedia's dotted link (Decision
    // 246), so the line's remainder carries the words and the
    // figure.
    expect(
      find.textContaining(
        'Income Received to Date: '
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
    await tester.ensureVisible(find.text('Next'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Done'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ElevatedButton, 'Chen & Co.'));
    await tester.pumpAndSettle();
    // The century: stood on the Real World set by the
    // founding state's own field (see
    // _standFoundingOnRealWorld).
    await _standFoundingOnRealWorld(tester);
    await tester.ensureVisible(find.text('Open the Office'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Open the Office'));
    await _awaitFoundingPaper(tester);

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

  // The board sorting (Gregory's direction from play, Dec 8,
  // 2026): the board column headers are working sort controls —
  // a press sorts, a second press reverses — and a row carrying
  // no figure for the column sinks to the bottom in both
  // directions. Every expected order here is worked out from the
  // pack itself at the morning in question, never written down
  // by hand.
  testWidgets('Board headers sort the board, with the sink rule standing', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const StocksDynastyApp());

    late final MarketDataPack pack;
    await tester.runAsync(() async {
      pack = await loadStarterPack();
    });
    const GameDate openingDay = GameDate(year: 1926, month: 1, day: 2);
    const GameDate secondWeek = GameDate(year: 1926, month: 1, day: 9);
    final List<String> restingOrder = <String>[
      for (final Company company in pack.companies) company.id,
    ];

    await _foundAndOpenOffice(tester);
    await tester.ensureVisible(find.text('Trading Floor'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Trading Floor'));
    await tester.pumpAndSettle();

    // A fresh arrival meets the resting order: the board as it
    // has always stood.
    expect(_boardOrder(tester, pack), restingOrder);

    // The Price header stands as a sort control, unsorted, and
    // says so.
    final Finder priceHeader = find.byKey(
      const ValueKey<String>('board-sort-price'),
    );
    expect(
      tester.getSemantics(priceHeader).getSemanticsData().label,
      'Sort by Price',
    );

    // Price, ascending: the order of the morning prices, with
    // Chrysler — carrying no price on the opening morning —
    // sunk to the bottom.
    await _tapBoardHeader(tester, 'board-sort-price');
    expect(
      _boardOrder(tester, pack),
      _expectedBoardOrder(pack, openingDay, 'price', true),
    );
    expect(_boardOrder(tester, pack).last, 'chrysler');
    expect(find.text('Price ▲'), findsOneWidget);
    expect(
      tester.getSemantics(priceHeader).getSemanticsData().label,
      'Price, sorted ascending',
    );

    // Price again: the order reverses, and Chrysler sinks still.
    await _tapBoardHeader(tester, 'board-sort-price');
    expect(
      _boardOrder(tester, pack),
      _expectedBoardOrder(pack, openingDay, 'price', false),
    );
    expect(_boardOrder(tester, pack).last, 'chrysler');
    expect(find.text('Price ▼'), findsOneWidget);
    expect(
      tester.getSemantics(priceHeader).getSemanticsData().label,
      'Price, sorted descending',
    );

    // Company, ascending and descending: the name order and its
    // reverse.
    await _tapBoardHeader(tester, 'board-sort-company');
    expect(
      _boardOrder(tester, pack),
      _expectedBoardOrder(pack, openingDay, 'company', true),
    );
    await _tapBoardHeader(tester, 'board-sort-company');
    expect(
      _boardOrder(tester, pack),
      _expectedBoardOrder(pack, openingDay, 'company', false),
    );

    // Change on the opening morning: only the three Curb names
    // carry an earlier point to measure against, so the other
    // twenty-seven rows sink in their resting order beneath
    // them, in both directions alike.
    await _tapBoardHeader(tester, 'board-sort-change');
    expect(
      _boardOrder(tester, pack),
      _expectedBoardOrder(pack, openingDay, 'change', true),
    );
    await _tapBoardHeader(tester, 'board-sort-change');
    expect(
      _boardOrder(tester, pack),
      _expectedBoardOrder(pack, openingDay, 'change', false),
    );

    // A weekly step under the standing Change sort: the figures
    // move to the new morning and the order follows them.
    // Chrysler is priced now but carries no earlier point, so it
    // is the one row sunk, in both directions.
    await _tapAdvance(tester);
    expect(
      _boardOrder(tester, pack),
      _expectedBoardOrder(pack, secondWeek, 'change', false),
    );
    expect(_boardOrder(tester, pack).last, 'chrysler');
    await _tapBoardHeader(tester, 'board-sort-change');
    expect(
      _boardOrder(tester, pack),
      _expectedBoardOrder(pack, secondWeek, 'change', true),
    );
    expect(_boardOrder(tester, pack).last, 'chrysler');

    // The sort stood on the page, not on the firm: leaving and
    // returning meets the resting order again.
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Trading Floor'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Trading Floor'));
    await tester.pumpAndSettle();
    expect(_boardOrder(tester, pack), restingOrder);
  });

  // The sort headers are real buttons: they take the keyboard
  // focus and answer it, so the board can be sorted without a
  // pointer.
  testWidgets('Board sort headers answer the keyboard', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const StocksDynastyApp());

    late final MarketDataPack pack;
    await tester.runAsync(() async {
      pack = await loadStarterPack();
    });
    const GameDate openingDay = GameDate(year: 1926, month: 1, day: 2);

    await _foundAndOpenOffice(tester);
    await tester.ensureVisible(find.text('Trading Floor'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Trading Floor'));
    await tester.pumpAndSettle();

    // Stand the focus on the Price header button, through the
    // context of the label it carries: the focus the button
    // keeps stands above its text.
    final Finder priceHeader = find.descendant(
      of: find.byType(TradingFloorPage),
      matching: find.byKey(const ValueKey<String>('board-sort-price')),
    );
    final BuildContext labelContext = tester.element(
      find.descendant(of: priceHeader, matching: find.text('Price')),
    );
    Focus.of(labelContext).requestFocus();
    await tester.pumpAndSettle();

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(
      _boardOrder(tester, pack),
      _expectedBoardOrder(pack, openingDay, 'price', true),
    );
    expect(
      tester.getSemantics(priceHeader).getSemanticsData().label,
      'Price, sorted ascending',
    );

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(
      _boardOrder(tester, pack),
      _expectedBoardOrder(pack, openingDay, 'price', false),
    );
  });

  // The tour walks by company identity, never by a row place:
  // its first trade runs whole across a board the player has
  // sorted.
  testWidgets('The tour walks its first trade on a sorted board', (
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
    await _settleUntilLong(tester, () => _readOnlySavedFirm(documents) != null);

    // Begin the walk and take it to the floor.
    await tester.ensureVisible(find.text('Begin the Walkthrough'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Begin the Walkthrough'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Trading Floor'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Trading Floor'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Press any name on the board'), findsOneWidget);

    // Sort the board by price, descending, with the walk
    // standing on it: the board reorders under the plaque, and
    // the walk does not lose its place.
    await _tapBoardHeader(tester, 'board-sort-price');
    await _tapBoardHeader(tester, 'board-sort-price');
    expect(
      _boardOrder(tester, pack),
      _expectedBoardOrder(
        pack,
        const GameDate(year: 1926, month: 1, day: 2),
        'price',
        false,
      ),
    );
    expect(find.textContaining('Press any name on the board'), findsOneWidget);

    // The walk runs on: Steel chosen where the sort has put it,
    // the quantity typed, the trade made — and the fill note
    // speaks, as it does on a resting board.
    await tester.ensureVisible(
      find.byKey(ValueKey<String>('board-row-${steel.id}')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(ValueKey<String>('board-row-${steel.id}')));
    await tester.pumpAndSettle();
    final Finder quantityField = find.byKey(
      const ValueKey<String>('order-quantity'),
    );
    await tester.ensureVisible(quantityField);
    await tester.pumpAndSettle();
    await tester.enterText(quantityField, '15');
    await tester.pumpAndSettle();
    expect(find.textContaining('press Buy on the ticket'), findsOneWidget);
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
    expect(
      find.textContaining('commission on the trade came to'),
      findsOneWidget,
    );
    await _settleUntilLong(
      tester,
      () =>
          _readOnlySavedFirm(documents)?.firmPortfolio.sharesOf(steel.id) == 15,
    );
  });

  // The holdings grid sorting (Gregory's ruling, Dec 8, 2026,
  // extending the board direction to both tables): every data
  // column sorts and reverses, the Action column does not, and
  // the resting order on arrival is the name order. Expectations
  // are read from a mirror engine played with the same orders.
  testWidgets('Portfolio headers sort the holdings grid', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const StocksDynastyApp());

    late final MarketDataPack pack;
    await tester.runAsync(() async {
      pack = await loadStarterPack();
    });
    const GameDate openingDay = GameDate(year: 1926, month: 1, day: 2);

    // The mirror: the same three orders the page will take.
    final GameEngine mirror = _foundingEngine(pack);
    mirror.execute(
      Order(side: OrderSide.buy, companyID: 'united-states-steel', shares: 10),
    );
    mirror.execute(Order(side: OrderSide.buy, companyID: 'armour', shares: 40));
    mirror.execute(
      Order(side: OrderSide.buy, companyID: 'general-electric', shares: 4),
    );
    final List<Position> mirrorPositions = mirror.firmPortfolio.positions.values
        .toList();
    final List<String> heldNames = <String>[
      for (final Position position in mirrorPositions)
        pack.company(position.companyID)!.name,
    ];

    await _foundAndOpenOffice(tester);
    await tester.ensureVisible(find.text('Trading Floor'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Trading Floor'));
    await tester.pumpAndSettle();
    await _buyOnFloor(tester, 'united-states-steel', 10);
    await _buyOnFloor(tester, 'armour', 40);
    await _buyOnFloor(tester, 'general-electric', 4);

    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Your Portfolio'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Your Portfolio'));
    await tester.pumpAndSettle();
    expect(find.text('Holdings — 3 Positions'), findsOneWidget);

    // Resting order on arrival: the name order.
    expect(
      _portfolioOrder(tester, heldNames),
      _expectedPortfolioOrder(
        mirrorPositions,
        pack,
        openingDay,
        'company',
        true,
      ),
    );

    // Every data column, ascending then descending.
    for (final String column in <String>[
      'company',
      'shares',
      'price-paid',
      'current-price',
      'total-value',
      'gain-or-loss',
    ]) {
      await _tapPortfolioHeader(tester, 'portfolio-sort-$column');
      expect(
        _portfolioOrder(tester, heldNames),
        _expectedPortfolioOrder(
          mirrorPositions,
          pack,
          openingDay,
          column,
          true,
        ),
        reason: 'ascending by $column',
      );
      await _tapPortfolioHeader(tester, 'portfolio-sort-$column');
      expect(
        _portfolioOrder(tester, heldNames),
        _expectedPortfolioOrder(
          mirrorPositions,
          pack,
          openingDay,
          column,
          false,
        ),
        reason: 'descending by $column',
      );
    }

    // The Action column carries a control, not a figure: a press
    // on its header sorts nothing.
    final List<String> beforeAction = _portfolioOrder(tester, heldNames);
    await tester.ensureVisible(
      find.descendant(
        of: find.byType(PortfolioPage),
        matching: find.text('Action'),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(PortfolioPage),
        matching: find.text('Action'),
      ),
    );
    await tester.pumpAndSettle();
    expect(_portfolioOrder(tester, heldNames), beforeAction);

    // A fresh arrival meets the resting name order again.
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Your Portfolio'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Your Portfolio'));
    await tester.pumpAndSettle();
    expect(
      _portfolioOrder(tester, heldNames),
      _expectedPortfolioOrder(
        mirrorPositions,
        pack,
        openingDay,
        'company',
        true,
      ),
    );
  });

  // The End the Tour rider (Gregory, in play, Dec 8, 2026): the
  // way out of the walk stood as bare text, and he directed a
  // proper button. It stands now as a plaque button in the
  // tour's own button form — the quiet unfilled plaque of No
  // Thank You — and it settles the walk exactly as the text
  // control did.
  testWidgets('End the Tour stands as a plaque button and still settles', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final Directory documents = _tempSaveFolder(tester);

    await tester.pumpWidget(const StocksDynastyApp());
    await _foundAndOpenOffice(tester);
    await _settleUntilLong(tester, () => _readOnlySavedFirm(documents) != null);
    final String firmID = _readOnlySavedFirm(documents)!.firmID;

    // Begin the walk: a step plaque stands in the office, with
    // the way out standing in it.
    await tester.ensureVisible(find.text('Begin the Walkthrough'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Begin the Walkthrough'));
    await tester.pumpAndSettle();

    final Finder endLabel = find.text('End the Tour');
    expect(endLabel, findsOneWidget);
    // The label stands inside the plaque, on a raised plaque
    // button — and on no bare text button anywhere.
    expect(
      find.descendant(
        of: find.byKey(const ValueKey<String>('assistant-plaque')),
        matching: endLabel,
      ),
      findsOneWidget,
    );
    expect(
      find.ancestor(of: endLabel, matching: find.byType(ElevatedButton)),
      findsOneWidget,
    );
    expect(
      find.ancestor(of: endLabel, matching: find.byType(TextButton)),
      findsNothing,
    );

    // The standing action, unchanged: the walk closes and the
    // tour settles for the firm.
    await tester.tap(find.widgetWithText(ElevatedButton, 'End the Tour'));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey<String>('assistant-plaque')),
      findsNothing,
    );
    await _settleUntilLong(tester, () => _tourSettledOnDisk(documents, firmID));
  });

  // The Company Detail page from the order ticket's plaque
  // (Mockup 3, Decision 33): the description standing with no
  // header of its own, the facts the record carries, the price
  // history stopping at the in-game date, and the sources in the
  // one citation format. Expectations are read from the pack and
  // the descriptions file themselves, never written down by hand.
  testWidgets('Company detail opens from the ticket and tells the record', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    late final MarketDataPack pack;
    late final CompanyDescriptions descriptions;
    await tester.runAsync(() async {
      pack = await loadStarterPack();
      descriptions = await loadCompanyDescriptions();
    });
    final Company steel = pack.companies.firstWhere(
      (Company company) => company.id == 'united-states-steel',
    );
    final CompanyDescription steelRecord = descriptions.forCompany(steel.id)!;
    const GameDate openingDay = GameDate(year: 1926, month: 1, day: 2);
    final PricePoint openingPoint = pack.priceOf(steel.id, asOf: openingDay)!;

    await tester.pumpWidget(const StocksDynastyApp());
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

    // The ticket's new plaque is the door.
    final Finder door = find.byKey(
      const ValueKey<String>('ticket-company-detail'),
    );
    await tester.ensureVisible(door);
    await tester.pumpAndSettle();
    await tester.tap(door);
    await tester.pumpAndSettle();
    final Finder page = find.byType(CompanyDetailPage);
    expect(page, findsOneWidget);

    // The description stands as the file carries it, word for
    // word, with no header of its own above it.
    expect(
      find.descendant(of: page, matching: find.text(steelRecord.text)),
      findsOneWidget,
    );
    // The industry fact, read from the pack.
    expect(
      find.descendant(of: page, matching: find.text(steel.industry)),
      findsOneWidget,
    );
    // No dividend stands in the record on the founding morning:
    // the none stands in its full form, never bare (Decision 62).
    expect(
      find.descendant(
        of: page,
        matching: find.text(
          'None Paid in 1926 — None in the Record Since December 1925',
        ),
      ),
      findsOneWidget,
    );
    // The price history holds the one point the morning can
    // know, at its own date — and no later point stands anywhere
    // on the page (no look-ahead, Decision 33).
    expect(
      find.descendant(
        of: page,
        matching: find.text(formatFullDate(openingPoint.date)),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(of: page, matching: find.text('January 9, 1926')),
      findsNothing,
    );
    // No story in the deck has touched Steel by the founding
    // morning, and the section says so plainly.
    final Finder newsLine = find.descendant(
      of: page,
      matching: find.text(
        'No story in the paper has touched this company yet.',
      ),
    );
    await tester.ensureVisible(newsLine);
    await tester.pumpAndSettle();
    expect(newsLine, findsOneWidget);
    // The sources stand in the one format (Decision 63): the
    // description's own citations, at the foot of the page.
    for (final String citation in steelRecord.citations) {
      final Finder line = find.descendant(
        of: page,
        matching: find.text(citation),
      );
      await tester.ensureVisible(line);
      await tester.pumpAndSettle();
      expect(line, findsOneWidget);
    }

    // The back route lands on the floor the player came from.
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.byType(CompanyDetailPage), findsNothing);
    expect(find.byType(TradingFloorPage), findsOneWidget);
  });

  // The page follows the record as the weeks turn: eight weekly
  // steps carry the calendar past Steel's February dividend, and
  // the page then states the payment in its full form — amount,
  // date — with the history still stopping at the morning the
  // player stands on. General Electric's page carries its
  // connected news by then, under its own section.
  testWidgets('Company detail follows the record as the weeks turn', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    late final MarketDataPack pack;
    await tester.runAsync(() async {
      pack = await loadStarterPack();
    });
    final Company steel = pack.companies.firstWhere(
      (Company company) => company.id == 'united-states-steel',
    );
    final Company electric = pack.companies.firstWhere(
      (Company company) => company.id == 'general-electric',
    );
    const GameDate february27 = GameDate(year: 1926, month: 2, day: 27);
    final PricePoint visiblePoint = pack.priceOf(steel.id, asOf: february27)!;

    await tester.pumpWidget(const StocksDynastyApp());
    await _foundAndOpenOffice(tester);
    await tester.ensureVisible(find.text('Trading Floor'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Trading Floor'));
    await tester.pumpAndSettle();
    for (int i = 0; i < 8; i++) {
      await _tapAdvance(tester);
    }
    expect(find.text('February 27, 1926'), findsOneWidget);

    await tester.ensureVisible(
      find.byKey(ValueKey<String>('board-row-${steel.id}')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(ValueKey<String>('board-row-${steel.id}')));
    await tester.pumpAndSettle();
    final Finder door = find.byKey(
      const ValueKey<String>('ticket-company-detail'),
    );
    await tester.ensureVisible(door);
    await tester.pumpAndSettle();
    await tester.tap(door);
    await tester.pumpAndSettle();
    final Finder page = find.byType(CompanyDetailPage);
    expect(page, findsOneWidget);

    // The dividend the record now carries, in the standing form.
    final Finder dividendLine = find.descendant(
      of: page,
      matching: find.text('\$1.75 per share, February 26, 1926'),
    );
    await tester.ensureVisible(dividendLine);
    await tester.pumpAndSettle();
    expect(dividendLine, findsOneWidget);
    // The history reaches the morning's own point and no further.
    expect(
      find.descendant(
        of: page,
        matching: find.text(formatFullDate(visiblePoint.date)),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(of: page, matching: find.text('March 6, 1926')),
      findsNothing,
    );
    await tester.pageBack();
    await tester.pumpAndSettle();

    // General Electric: the January item stands in its news.
    await tester.ensureVisible(
      find.byKey(ValueKey<String>('board-row-${electric.id}')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(ValueKey<String>('board-row-${electric.id}')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(door);
    await tester.pumpAndSettle();
    await tester.tap(door);
    await tester.pumpAndSettle();
    expect(page, findsOneWidget);
    // Its dividend line still stands in the full none form: the
    // record carries no payment for the company at all. The fact
    // stands at the head of the page, so it is read before the
    // scroll below.
    expect(
      find.descendant(
        of: page,
        matching: find.text(
          'None Paid in 1926 — None in the Record Since December 1925',
        ),
      ),
      findsOneWidget,
    );
    // The news stands below a nine-row history: the page's list
    // builds as it scrolls, so the walk scrolls the way a player
    // does until the headline stands.
    final Finder headline = find.descendant(
      of: page,
      matching: find.text('General Electric Answers the Trade Commission'),
    );
    final Finder pageList = find.descendant(
      of: page,
      matching: find.byType(ListView),
    );
    for (int i = 0; i < 12 && headline.evaluate().isEmpty; i++) {
      await tester.drag(pageList, const Offset(0, -420));
      await tester.pumpAndSettle();
    }
    expect(headline, findsOneWidget);
  });

  // The fractional dividend renders in its era form on the page:
  // the monthly march to July carries the calendar past Gulf
  // Oil's June record date, and its page states the payment as
  // the era's own tables printed it — 37½ cents — from the
  // action log's eighths of a cent.
  testWidgets('Company detail states the fractional dividend in era form', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    late final MarketDataPack pack;
    await tester.runAsync(() async {
      pack = await loadStarterPack();
    });
    final Company gulf = pack.companies.firstWhere(
      (Company company) => company.id == 'gulf-oil',
    );

    await tester.pumpWidget(const StocksDynastyApp());
    await _foundAndOpenOffice(tester);

    // The monthly pace, then six monthly steps from the office:
    // January to July, each step's paper dismissed on the way.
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
    for (int i = 0; i < 6; i++) {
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
      await _dismissPaperIfStanding(tester);
    }

    await tester.ensureVisible(find.text('Trading Floor'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Trading Floor'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(
      find.byKey(ValueKey<String>('board-row-${gulf.id}')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(ValueKey<String>('board-row-${gulf.id}')));
    await tester.pumpAndSettle();
    final Finder door = find.byKey(
      const ValueKey<String>('ticket-company-detail'),
    );
    await tester.ensureVisible(door);
    await tester.pumpAndSettle();
    await tester.tap(door);
    await tester.pumpAndSettle();
    final Finder page = find.byType(CompanyDetailPage);
    expect(page, findsOneWidget);
    final Finder dividendLine = find.descendant(
      of: page,
      matching: find.text('37½ cents per share, June 20, 1926'),
    );
    await tester.ensureVisible(dividendLine);
    await tester.pumpAndSettle();
    expect(dividendLine, findsOneWidget);
    // The carried Saturday stands in the history as the pack
    // carries it: the record's own treatment, disclosed in the
    // company's record, never hidden from the page.
    expect(
      find.descendant(of: page, matching: find.text('February 20, 1926')),
      findsOneWidget,
    );
  });

  // The other two doors: a holdings row's company name in Your
  // Portfolio, and a company plaque on the founding morning's
  // paper. Each lands on the same page, and each back route
  // lands on the surface the player came from — the portfolio
  // grid in the one case, the paper still standing in the other.
  testWidgets('The portfolio name and the paper plaque open the same page', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    late final MarketDataPack pack;
    await tester.runAsync(() async {
      pack = await loadStarterPack();
    });
    final Company steel = pack.companies.firstWhere(
      (Company company) => company.id == 'united-states-steel',
    );

    await tester.pumpWidget(const StocksDynastyApp());
    await _foundAndOpenOffice(tester);
    await tester.ensureVisible(find.text('Trading Floor'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Trading Floor'));
    await tester.pumpAndSettle();
    await _buyOnFloor(tester, steel.id, 10);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.byType(OfficePage), findsOneWidget);
    await tester.ensureVisible(find.text('Your Portfolio'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Your Portfolio'));
    await tester.pumpAndSettle();
    expect(find.byType(PortfolioPage), findsOneWidget);

    // The row's name is the door; the Trade plaque beside it is
    // untouched.
    final Finder nameDoor = find.descendant(
      of: find.byType(PortfolioPage),
      matching: find.text(steel.name),
    );
    await tester.ensureVisible(nameDoor);
    await tester.pumpAndSettle();
    await tester.tap(nameDoor);
    await tester.pumpAndSettle();
    expect(find.byType(CompanyDetailPage), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.byType(CompanyDetailPage), findsNothing);
    expect(find.byType(PortfolioPage), findsOneWidget);
  });

  testWidgets('A company plaque on the founding paper opens its page', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const StocksDynastyApp());
    // The founding walk, stopped at the paper: the walk's own
    // helper dismisses the paper, and this test meets it first.
    await tester.tap(find.text('New Firm'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Next'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Done'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ElevatedButton, 'Chen & Co.'));
    await tester.pumpAndSettle();
    // The century: stood on the Real World set by the
    // founding state's own field (see
    // _standFoundingOnRealWorld).
    await _standFoundingOnRealWorld(tester);
    await tester.ensureVisible(find.text('Open the Office'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Open the Office'));
    await _awaitFoundingPaper(tester);
    expect(find.byType(NewspaperPage), findsOneWidget);

    // The January 2 paper touches General Motors; its plaque is
    // a live door, and the detail page stacks over the paper.
    final Finder plaque = find.descendant(
      of: find.byType(NewspaperPage),
      matching: find.text('General Motors Corporation'),
    );
    await tester.ensureVisible(plaque);
    await tester.pumpAndSettle();
    await tester.tap(plaque);
    await tester.pumpAndSettle();
    expect(find.byType(CompanyDetailPage), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(CompanyDetailPage),
        matching: find.text('General Motors Corporation'),
      ),
      findsWidgets,
    );

    // Back returns to the paper standing as it stood; its
    // dismissal then lands on the office, as it always has.
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.byType(CompanyDetailPage), findsNothing);
    expect(find.byType(NewspaperPage), findsOneWidget);
    await _dismissPaperIfStanding(tester);
    expect(find.byType(OfficePage), findsOneWidget);
  });

  // The encyclopedia on the page (Decisions 65 to 69): the
  // Dividend label is a dotted link whose semantics carry the
  // summary; a press raises the summary card, anchored at the
  // word; the card's own final line opens the article page,
  // where a summary-complete entry stands as its finished form
  // and states its standing in words (Decision 243 — the
  // in-preparation state is abolished entire); and See Also
  // leads onward to the one full article, Employees, in the
  // approved Mockup 19 form.
  testWidgets('Encyclopedia links teach in place and lead to the article', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    late final MarketDataPack pack;
    await tester.runAsync(() async {
      pack = await loadStarterPack();
    });
    final Company steel = pack.companies.firstWhere(
      (Company company) => company.id == 'united-states-steel',
    );

    await tester.pumpWidget(const StocksDynastyApp());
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
    final Finder door = find.byKey(
      const ValueKey<String>('ticket-company-detail'),
    );
    await tester.ensureVisible(door);
    await tester.pumpAndSettle();
    await tester.tap(door);
    await tester.pumpAndSettle();
    final Finder page = find.byType(CompanyDetailPage);
    expect(page, findsOneWidget);

    // The link's spoken label carries the term and the summary
    // together (Decision 67).
    expect(
      find.bySemanticsLabel(RegExp('A dividend is a payment of cash')),
      findsOneWidget,
    );
    // A press raises the summary card (Decision 68).
    final Finder dividendLink = find.descendant(
      of: page,
      matching: find.text('Dividend'),
    );
    await tester.ensureVisible(dividendLink);
    await tester.pumpAndSettle();
    await tester.tap(dividendLink);
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey<String>('encyclopedia-summary-card')),
      findsOneWidget,
    );
    expect(find.text('Read the Full Article'), findsOneWidget);

    // The card's final line opens the article page: Dividend
    // stands summary-complete, and the page states the standing
    // in words in the same form — never a dead end, and never
    // an entry in preparation (Decision 243).
    await tester.tap(find.text('Read the Full Article'));
    await tester.pumpAndSettle();
    expect(find.byType(EncyclopediaArticlePage), findsOneWidget);
    expect(
      find.textContaining('This entry stands complete at summary length'),
      findsOneWidget,
    );
    expect(find.textContaining('in preparation'), findsNothing);

    // See Also leads onward: Employees carries the full article.
    final Finder seeAlso = find.descendant(
      of: find.byType(EncyclopediaArticlePage),
      matching: find.text('Employees'),
    );
    await tester.ensureVisible(seeAlso);
    await tester.pumpAndSettle();
    await tester.tap(seeAlso);
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey<String>('encyclopedia-summary-card')),
      findsOneWidget,
    );
    await tester.tap(find.text('Read the Full Article'));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('Every company on your page runs on people'),
      findsOneWidget,
    );
    // The article page scrolls like every reading page: the
    // walk scrolls until the illustration, the sources, and the
    // standing footer line stand.
    final Finder articleList = find.descendant(
      of: find.byType(EncyclopediaArticlePage).last,
      matching: find.byType(ListView),
    );
    final Finder illustration = find.text('An Illustration');
    for (int i = 0; i < 12 && illustration.evaluate().isEmpty; i++) {
      await tester.drag(articleList, const Offset(0, -420));
      await tester.pumpAndSettle();
    }
    expect(illustration, findsOneWidget);
    final Finder source = find.text("Moody's Manual, 1926");
    for (int i = 0; i < 12 && source.evaluate().isEmpty; i++) {
      await tester.drag(articleList, const Offset(0, -420));
      await tester.pumpAndSettle();
    }
    expect(source, findsOneWidget);
    final Finder footerLine = find.textContaining(
      'Reading never advances the clock',
    );
    for (int i = 0; i < 12 && footerLine.evaluate().isEmpty; i++) {
      await tester.drag(articleList, const Offset(0, -420));
      await tester.pumpAndSettle();
    }
    expect(footerLine, findsOneWidget);
  });

  // A citation on the page opens through the player's standing
  // link choice (Decisions 57 and 63): with fresh preferences
  // the choice stands at its default, the default browser, and
  // the Chronicle citation routes to the FRASER title record the
  // research files ground — watched through the link opening
  // seam, so no browser ever opens.
  testWidgets('A citation opens through the link choice', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    _tempSaveFolder(tester);
    final List<({Uri uri, LaunchMode mode})> launched =
        <({Uri uri, LaunchMode mode})>[];
    debugLinkLauncher = (Uri uri, LaunchMode mode) async {
      launched.add((uri: uri, mode: mode));
      return true;
    };
    addTearDown(() {
      debugLinkLauncher = null;
    });

    late final MarketDataPack pack;
    await tester.runAsync(() async {
      pack = await loadStarterPack();
    });
    final Company steel = pack.companies.firstWhere(
      (Company company) => company.id == 'united-states-steel',
    );

    await tester.pumpWidget(const StocksDynastyApp());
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
    final Finder door = find.byKey(
      const ValueKey<String>('ticket-company-detail'),
    );
    await tester.ensureVisible(door);
    await tester.pumpAndSettle();
    await tester.tap(door);
    await tester.pumpAndSettle();
    final Finder page = find.byType(CompanyDetailPage);
    expect(page, findsOneWidget);

    final Finder citation = find.descendant(
      of: page,
      matching: find.text('Commercial and Financial Chronicle, Jan 1926'),
    );
    // The Sources stand at the foot of the page, below the
    // price history and the company news: the page is scrolled
    // to them first, as a player scrolls — the watch plaque
    // the technology pass set under the price (Decision 107)
    // stands between, and the foot of the page is reached by
    // the scroll, not by standing still.
    await tester.drag(find.byType(ListView), const Offset(0, -900));
    await tester.pumpAndSettle();
    await tester.ensureVisible(citation);
    await tester.pumpAndSettle();
    await tester.tap(citation);
    await _settleUntil(tester, () => launched.isNotEmpty);
    expect(launched, hasLength(1));
    expect(
      launched.single.uri.toString(),
      'https://fraser.stlouisfed.org/title/commercial-financial-chronicle-1339',
    );
    expect(launched.single.mode, LaunchMode.externalApplication);
  });

  // The descriptions parser stands on its own: a record parses
  // whole, an unknown company looks up to nothing — the screen
  // then shows no description, never a fabricated line — and a
  // broken file is a FormatException the founding gate can state
  // plainly.
  test('Company descriptions parse strictly and look up by id', () {
    final CompanyDescriptions book = parseCompanyDescriptions(
      '{"packID":"test","descriptions":['
      '{"id":"alpha","name":"Alpha Company","asOf":"1926-01-02",'
      '"description":"Alpha makes things.","wordCount":3,'
      '"citations":["Moody\'s Manual, 1926"]}]}',
    );
    expect(book.forCompany('alpha')?.text, 'Alpha makes things.');
    expect(
      book.forCompany('alpha')?.asOf,
      const GameDate(year: 1926, month: 1, day: 2),
    );
    expect(book.forCompany('missing'), isNull);
    expect(
      () => parseCompanyDescriptions('{"descriptions": 4}'),
      throwsFormatException,
    );
    expect(() => parseCompanyDescriptions('not json'), throwsFormatException);
    expect(
      () => parseCompanyDescriptions('{"descriptions": [{"id": 7}]}'),
      throwsFormatException,
    );
  });

  // The Client Book (Mockup 9 v2, Decisions 18, 19, and 98):
  // the office door opens the relationship desk on a Standard
  // founding — the opening three key clients standing as cards,
  // the fourth era-open face not yet arrived, the pooled book
  // standing as one summary card that is not a door, and the two
  // purses named apart, the firm's cash against the client funds
  // held. Clara Bowtie's card opens her own page (Mockup 11),
  // carrying her story as of the founding morning and no later
  // segment, her style and temperament, her standing
  // instructions, and her account standing funded at its
  // seating (the playthrough fix build: a key client's account
  // is seated with its own cash — the funds held are the pooled
  // book's $6,000 and the three key accounts' $3,000 each).
  testWidgets('Client book opens from the office and shows the desk', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    _tempSaveFolder(tester);

    await tester.pumpWidget(const StocksDynastyApp());
    await _foundAndOpenOffice(tester);
    await _openClientBook(tester);

    final Finder book = find.byType(ClientBookPage);
    Finder onBook(Finder matching) =>
        find.descendant(of: book, matching: matching);
    expect(onBook(find.text('Firm Cash')), findsOneWidget);
    expect(onBook(find.text('\$14,000')), findsOneWidget);
    expect(onBook(find.text('Client Funds Held')), findsOneWidget);
    expect(onBook(find.text('\$15,000')), findsOneWidget);
    expect(
      onBook(
        find.text(
          'Client funds belong to the clients. The firm holds '
          'them and trades with them only as each client allows; '
          'they are never the money of the firm.',
        ),
      ),
      findsOneWidget,
    );
    expect(onBook(find.text('Babe Ruff')), findsOneWidget);
    expect(onBook(find.text('Clara Bowtie')), findsOneWidget);
    expect(onBook(find.text('Henry Fjord')), findsOneWidget);
    expect(onBook(find.text('Louie Strongarm')), findsNothing);
    expect(onBook(find.text('20 clients investing together')), findsOneWidget);
    expect(onBook(find.text('Combined Funds \$6,000')), findsOneWidget);
    expect(
      onBook(
        find.text(
          'Schoolteachers, shopkeepers, widows, and clerks, saving '
          'in small lots.',
        ),
      ),
      findsOneWidget,
    );

    // The pooled card is a summary, not a person: pressing it
    // opens no page.
    await tester.ensureVisible(
      onBook(find.text('20 clients investing together')),
    );
    await tester.pumpAndSettle();
    await tester.tap(onBook(find.text('20 clients investing together')));
    await tester.pumpAndSettle();
    expect(find.byType(ClientDetailPage), findsNothing);
    expect(find.byType(ClientBookPage), findsOneWidget);

    // Clara Bowtie's card is a door to her own page.
    await tester.ensureVisible(onBook(find.text('Clara Bowtie')));
    await tester.pumpAndSettle();
    await tester.tap(onBook(find.text('Clara Bowtie')));
    await tester.pumpAndSettle();
    expect(find.byType(ClientDetailPage), findsOneWidget);
    final Finder detail = find.byType(ClientDetailPage);
    Finder onDetail(Finder matching) =>
        find.descendant(of: detail, matching: matching);
    expect(onDetail(find.text('Her Story')), findsOneWidget);
    expect(
      onDetail(find.textContaining('Clara Bowtie grew up poor in Brooklyn')),
      findsOneWidget,
    );
    // The July 1927 segment stands nowhere on a January 1926
    // page: the biography is the biography as of the date.
    expect(onDetail(find.textContaining('It Girl')), findsNothing);
    await _scrollDetailTo(tester, onDetail(find.text('Her Style')));
    expect(onDetail(find.text('Temperament: Even Tempered')), findsOneWidget);
    await _scrollDetailTo(tester, onDetail(find.text('Standing Instructions')));
    expect(
      onDetail(find.text('Keep her earnings in steady dividend shares.')),
      findsOneWidget,
    );
    await _scrollDetailTo(tester, onDetail(find.text('Her Account')));
    expect(
      onDetail(
        find.text(
          'These funds are hers, held with the firm. They are not '
          'the money of the firm.',
        ),
      ),
      findsOneWidget,
    );
    // Her account stands funded at its seating: her cash
    // figure and her account value both read her $3,000,
    // and the empty form stands nowhere.
    expect(onDetail(find.text('\$3,000')), findsNWidgets(2));
    expect(
      onDetail(find.textContaining('No funds placed yet')),
      findsNothing,
    );
  });

  // Client state persists beside the firm (Decisions 18 and 98):
  // the founding write lands the book in the saves folder's
  // clients folder; two monthly advances taken on the desk
  // itself grow the book by the two next faces in arrival order;
  // and a return by Continue finds the grown book standing as it
  // was left, read back from its own file.
  testWidgets('Client book persists, grows by the month, and restores', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final Directory documents = _tempSaveFolder(tester);

    await tester.pumpWidget(const StocksDynastyApp());
    await _foundAndOpenOffice(tester);

    // The founding write carries the book with the firm.
    await _settleUntilLong(tester, () => _clientBookOnDisk(documents) != null);
    final ClientBookState founded = _clientBookOnDisk(documents)!;
    expect(founded.difficulty, 'standard');
    expect(founded.openedOn, const GameDate(year: 1926, month: 1, day: 2));
    expect(founded.clients.length, 3);
    expect(founded.pooled.clientCount, 20);
    expect(founded.pooled.combinedFundsCents, 600000);

    await _openClientBook(tester);
    await _tapClientBookMonthlyAdvance(tester);
    await _tapClientBookMonthlyAdvance(tester);
    final Finder book = find.byType(ClientBookPage);
    expect(
      find.descendant(of: book, matching: find.text('Louie Strongarm')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: book, matching: find.text('Josie Bacon')),
      findsOneWidget,
    );
    // The grown book is written with its turns.
    await _settleUntilLong(
      tester,
      () => _clientBookOnDisk(documents)?.clients.length == 5,
    );
    expect(_clientBookOnDisk(documents)?.clients.length, 5);

    // Leave to the title and return by Continue: the restored
    // firm shows the book as saved, five faces standing.
    await tester.ensureVisible(
      find.descendant(of: book, matching: find.text('Back to Office')),
    );
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(of: book, matching: find.text('Back to Office')),
    );
    await tester.pumpAndSettle();
    expect(find.byType(OfficePage), findsOneWidget);
    await _leaveOfficeToTitle(tester);
    await _continueToOffice(tester);
    await _openClientBook(tester);
    final Finder restored = find.byType(ClientBookPage);
    expect(
      find.descendant(of: restored, matching: find.text('Louie Strongarm')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: restored, matching: find.text('Josie Bacon')),
      findsOneWidget,
    );
    // The pooled count stands at 22, not the founded 20: the
    // two monthly advances crossed one staffing judgment
    // (the staffing build, Decision 34) — the first seated
    // its month silently, and the second grew the book by
    // two into the room the one broker's capacity leaves
    // over the founded twenty.
    expect(
      find.descendant(
        of: restored,
        matching: find.text('22 clients investing together'),
      ),
      findsOneWidget,
    );
  });

  // A client account with holdings (Decision 98): the detail
  // page reads the account from the state itself — cash standing
  // as client money, the holding in the portfolio's figures at
  // the price visible on the in-game date, and the account value
  // the sum of the two. The figures are read from the pack, the
  // way the standing tests read theirs.
  testWidgets('Client detail reads a holding from the account state', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final Directory documents = _tempSaveFolder(tester);

    late final MarketDataPack pack;
    await tester.runAsync(() async {
      pack = await loadStarterPack();
    });
    final GameEngine engine = _foundingEngine(pack);
    final GameDate today = engine.clock.currentDate;
    final PricePoint point = pack.priceOf('united-states-steel', asOf: today)!;
    final int valueCents = point.closeEighths.settlementCents(shares: 10);
    final ClientBookState book = ClientBookState(
      openedOn: today,
      difficulty: Difficulty.standard.rawValue,
      clients: <ClientAccountState>[
        ClientAccountState(
          clientID: 'clara-bowtie',
          joinedOn: today,
          standing: 78,
          cashCents: 12345,
          holdings: <String, ClientHolding>{
            'united-states-steel': ClientHolding(
              shares: 10,
              totalCostCents: valueCents - 500,
            ),
          },
          history: <ClientHistoryEntry>[
            ClientHistoryEntry(date: today, text: kClientJoinedLine),
          ],
        ),
      ],
      pooled: PooledBookState(
        clientCount: 20,
        combinedFundsCents: 600000,
        standing: 60,
      ),
    );
    final FirmSession session = FirmSession(
      engine: engine,
      firmName: 'Chen & Co.',
      firmID: 'firm-test00000002',
      services: SaveServices.inDirectory(documents),
    );
    session.clientBook = book;

    await tester.pumpWidget(
      MaterialApp(
        home: ClientDetailPage(session: session, clientID: 'clara-bowtie'),
      ),
    );
    await _settleUntil(
      tester,
      () => find.text('Her Account').evaluate().isNotEmpty,
    );
    final Finder detail = find.byType(ClientDetailPage);
    Finder onDetail(Finder matching) =>
        find.descendant(of: detail, matching: matching);
    await _scrollDetailTo(tester, onDetail(find.text('Her Account')));
    expect(onDetail(find.text('Cash')), findsOneWidget);
    expect(onDetail(find.text('\$123.45')), findsOneWidget);
    expect(
      onDetail(find.text('United States Steel Corporation')),
      findsOneWidget,
    );
    expect(
      onDetail(
        find.text(
          '10 shares • ${point.closeEighths.displayString} • '
          '${formatCents(valueCents)} • ▲ +\$5',
        ),
      ),
      findsOneWidget,
    );
    expect(onDetail(find.text('Account Value')), findsOneWidget);
    expect(
      onDetail(find.text(formatCents(12345 + valueCents))),
      findsOneWidget,
    );
  });

  // The client roster parses strictly, seeds by Decision 18,
  // reconciles by its dates, tempers the conduct law per client,
  // and round-trips through its canonical JSON (Decisions 18,
  // 19, 44, and 94).
  test('Client roster, seeding, reconciliation, and conduct law', () {
    ClientRoster roster() {
      return parseClientRoster(
        '{"clients":['
        '{"id":"alpha","name":"Alpha One","pronoun":"he",'
        '"investsIn":"Railroads","controlStyle":"mandate",'
        '"style":"Steady.","instruction":"Hold steady.",'
        '"patience":"slow","startingStanding":50,'
        '"spanStart":"1926-01","spanEnd":"1936-12",'
        '"exitDate":null,"exitLine":null,'
        '"bio":[{"from":"1926-01","text":"Alpha stands."}]},'
        '{"id":"bravo","name":"Bravo Two","pronoun":"she",'
        '"investsIn":"Pictures","controlStyle":"advisory",'
        '"style":"Quick.","instruction":"Decide fast.",'
        '"patience":"quick","startingStanding":60,'
        '"spanStart":"1926-01","spanEnd":"1936-12",'
        '"exitDate":null,"exitLine":null,'
        '"bio":[{"from":"1926-01","text":"Bravo stands."}]},'
        '{"id":"closing","name":"Closing Three","pronoun":"he",'
        '"investsIn":"Bonds","controlStyle":"discretionary",'
        '"style":"Brief.","instruction":"Trade on judgment.",'
        '"patience":"measured","startingStanding":40,'
        '"spanStart":"1926-01","spanEnd":"1936-12",'
        '"exitDate":"1926-03","exitLine":"The account closed in March.",'
        '"bio":[{"from":"1926-01","text":"Closing stands."}]},'
        '{"id":"late","name":"Late Four","pronoun":"she",'
        '"investsIn":"Aircraft","controlStyle":"mandate",'
        '"style":"Late.","instruction":"Place in bonds.",'
        '"patience":"measured","startingStanding":70,'
        '"spanStart":"1927-12","spanEnd":"1936-12",'
        '"exitDate":null,"exitLine":null,'
        '"bio":[{"from":"1927-12","text":"Late stands."}]}'
        '],"openingCounts":{"classroom":3,"standard":2,"hardcore":1},'
        '"pooledSeeds":{'
        '"classroom":{"clientCount":30,"combinedFundsCents":900000,"standing":60},'
        '"standard":{"clientCount":20,"combinedFundsCents":600000,"standing":60},'
        '"hardcore":{"clientCount":12,"combinedFundsCents":360000,"standing":60}},'
        '"pooledFlavor":"Small savers."}',
      );
    }

    final ClientRoster parsed = roster();
    expect(parsed.people.length, 4);
    expect(parsed.forClient('bravo')?.temperament, ClientTemperament.quick);
    expect(() => parseClientRoster('{"clients": 4}'), throwsFormatException);
    expect(
      () => parseClientRoster(
        '{"clients":[{"id":"alpha"}],"openingCounts":{},'
        '"pooledSeeds":{},"pooledFlavor":"Small savers."}',
      ),
      throwsFormatException,
    );

    const GameDate opened = GameDate(year: 1926, month: 1, day: 2);
    final ClientBookState classroom = seedClientBook(
      roster: parsed,
      difficulty: Difficulty.classroom,
      openedOn: opened,
    );
    expect(classroom.clients.length, 3);
    expect(classroom.pooled.clientCount, 30);
    final ClientBookState standard = seedClientBook(
      roster: parsed,
      difficulty: Difficulty.standard,
      openedOn: opened,
    );
    expect(standard.clients.length, 2);
    expect(standard.pooled.clientCount, 20);
    final ClientBookState hardcore = seedClientBook(
      roster: parsed,
      difficulty: Difficulty.hardcore,
      openedOn: opened,
    );
    expect(hardcore.clients.length, 1);
    expect(hardcore.pooled.clientCount, 12);

    // A later face never joins early, and joins on its morning.
    final ClientBookState growing = seedClientBook(
      roster: parsed,
      difficulty: Difficulty.classroom,
      openedOn: opened,
    );
    reconcileClientBook(
      growing,
      parsed,
      const GameDate(year: 1927, month: 11, day: 30),
    );
    expect(growing.accountFor('late'), isNull);
    reconcileClientBook(
      growing,
      parsed,
      const GameDate(year: 1927, month: 12, day: 1),
    );
    expect(growing.accountFor('late'), isNotNull);
    expect(
      growing.accountFor('late')?.joinedOn,
      const GameDate(year: 1927, month: 12, day: 1),
    );

    // A closing lands on its morning and not before: the March
    // exit at month precision closes on the first of April.
    final ClientBookState closing = seedClientBook(
      roster: parsed,
      difficulty: Difficulty.classroom,
      openedOn: opened,
    );
    reconcileClientBook(
      closing,
      parsed,
      const GameDate(year: 1926, month: 3, day: 31),
    );
    expect(closing.accountFor('closing')?.isClosed, isFalse);
    reconcileClientBook(
      closing,
      parsed,
      const GameDate(year: 1926, month: 4, day: 1),
    );
    expect(closing.accountFor('closing')?.isClosed, isTrue);
    expect(
      closing.accountFor('closing')?.history.last.text,
      'The account closed in March.',
    );

    // The conduct law, tempered: attention lands whole on a
    // measured client, half on a slow one, half again on a quick
    // one; an urged loss costs most, and costs a slow client
    // least.
    ClientAccountState account(int standing) {
      return ClientAccountState(
        clientID: 'alpha',
        joinedOn: opened,
        standing: standing,
      );
    }

    final ClientAccountState measured = account(50);
    expect(
      measured.applyConduct(
        ClientConduct.attention,
        ClientTemperament.measured,
      ),
      'Steady',
    );
    expect(measured.standing, 54);
    final ClientAccountState slow = account(50);
    slow.applyConduct(ClientConduct.attention, ClientTemperament.slow);
    expect(slow.standing, 52);
    final ClientAccountState quick = account(50);
    quick.applyConduct(ClientConduct.attention, ClientTemperament.quick);
    expect(quick.standing, 56);
    final ClientAccountState urged = account(50);
    urged.applyConduct(ClientConduct.urgedLoss, ClientTemperament.measured);
    expect(urged.standing, 41);
    final ClientAccountState urgedSlow = account(50);
    urgedSlow.applyConduct(ClientConduct.urgedLoss, ClientTemperament.slow);
    expect(urgedSlow.standing, 46);

    // The book round-trips through its canonical bytes.
    final ClientBookState restored = ClientBookState.fromJson(
      parseJson(standard.encodeCanonical()),
    );
    expect(restored, standard);
  });

  // The line banks (Decision 89): strictly parsed, and the
  // engine over them seeded — a firm's text stable under its
  // seed, and varied across firms.
  test('Line banks parse strictly, and the variation engine is seeded', () {
    final LineBanks banks = parseLineBanks(
      '{"banks":{"a":["One","Two for {firm}"],"b":["Solo"]}}',
    );
    expect(banks.bank('a').length, 2);
    expect(banks.bank('b').single, 'Solo');
    expect(() => banks.bank('missing'), throwsStateError);
    // Strict shapes: an empty bank, an unknown slot, an unclosed
    // slot, and a missing banks object all fail the parse.
    expect(() => parseLineBanks('{"banks":{"a":[]}}'), throwsFormatException);
    expect(
      () => parseLineBanks('{"banks":{"a":["Bad {nope}"]}}'),
      throwsFormatException,
    );
    expect(
      () => parseLineBanks('{"banks":{"a":["Bad {firm"]}}'),
      throwsFormatException,
    );
    expect(() => parseLineBanks('{"items":[]}'), throwsFormatException);
    // Determinism: the same seed and key choose the same line,
    // every time.
    const List<String> lines = <String>['L0', 'L1', 'L2', 'L3', 'L4', 'L5'];
    for (int i = 0; i < 20; i++) {
      expect(
        variationPick(lines, seed: 42, key: 'key-$i'),
        variationPick(lines, seed: 42, key: 'key-$i'),
      );
    }
    // Variation across firms: two seeds deal differently
    // somewhere across forty keys.
    bool differs = false;
    for (int i = 0; i < 40; i++) {
      if (variationPick(lines, seed: 42, key: 'key-$i') !=
          variationPick(lines, seed: 99, key: 'key-$i')) {
        differs = true;
      }
    }
    expect(differs, isTrue);
    // Fill: slots substitute, and an unfilled slot is an error.
    expect(
      variationFill('Dear {firm}.', <String, String>{'firm': 'Acme'}),
      'Dear Acme.',
    );
    expect(
      () => variationFill('Dear {firm}.', <String, String>{}),
      throwsFormatException,
    );
  });

  // The tray's own laws (Decisions 94 and 96): generation on
  // its schedule, an answer landing through the conduct law, an
  // unanswered letter drawing neglect once, and the state
  // round-tripping through its canonical bytes.
  test('Tray generation, answering, neglect, and the round trip', () {
    final ClientRoster roster = parseClientRoster(
      '{"clients":['
      '{"id":"alpha","name":"Alpha Aames","pronoun":"he",'
      '"investsIn":"Railroads","controlStyle":"mandate",'
      '"style":"Measured.","instruction":"Alpha instruction.",'
      '"patience":"measured","startingStanding":50,'
      '"spanStart":"1926-01","spanEnd":"1936-12",'
      '"exitDate":null,"exitLine":null,'
      '"bio":[{"from":"1926-01","text":"Alpha stands."}]},'
      '{"id":"bravo","name":"Bravo Boone","pronoun":"she",'
      '"investsIn":"Pictures","controlStyle":"advisory",'
      '"style":"Quick.","instruction":"Bravo instruction.",'
      '"patience":"quick","startingStanding":60,'
      '"spanStart":"1926-01","spanEnd":"1936-12",'
      '"exitDate":null,"exitLine":null,'
      '"bio":[{"from":"1926-01","text":"Bravo stands."}]}'
      '],"openingCounts":{"classroom":3,"standard":2,"hardcore":1},'
      '"pooledSeeds":{'
      '"classroom":{"clientCount":30,"combinedFundsCents":900000,"standing":60},'
      '"standard":{"clientCount":20,"combinedFundsCents":600000,"standing":60},'
      '"hardcore":{"clientCount":12,"combinedFundsCents":360000,"standing":60}},'
      '"pooledFlavor":"Small savers."}',
    );
    final LineBanks banks = _trayTestBanks();
    final MarketDataPack pack = const PackLoader().loadFromJsonString(
      File('assets/packs/starter-1926-h1.json').readAsStringSync(),
    );
    final GameDate opened = GameDate(year: 1926, month: 1, day: 2);
    final ClientBookState book = seedClientBook(
      roster: roster,
      difficulty: Difficulty.standard,
      openedOn: opened,
    );
    final MessageTrayState tray = seedMessageTray(openedOn: opened);
    final TrayWorld world = TrayWorld(
      firmSeed: 42,
      firmName: 'Test and Co.',
      firmCashCents: 1000000,
      pack: pack,
    );
    bool reconcile(GameDate today) => reconcileTray(
      tray: tray,
      book: book,
      roster: roster,
      banks: banks,
      world: world,
      today: today,
    );

    // At the opening morning: a house memorandum for each
    // seated client, and nothing else — and the pass is
    // idempotent at the same morning.
    expect(reconcile(opened), isTrue);
    expect(tray.items.length, 2);
    expect(
      tray.items.every((TrayItem i) => i.kind == TrayItemKind.memorandum),
      isTrue,
    );
    expect(reconcile(opened), isFalse);

    // By January 20 the opening letters (due the eleventh) and
    // the first letters of color (due the eighteenth) stand.
    reconcile(GameDate(year: 1926, month: 1, day: 20));
    final List<TrayItem> correspondence = tray.items
        .where((TrayItem i) => i.kind == TrayItemKind.correspondence)
        .toList();
    expect(correspondence.length, 2);
    expect(
      correspondence.every((TrayItem i) => i.decisionKind == null),
      isTrue,
    );
    expect(
      tray.items.where((TrayItem i) => i.kind == TrayItemKind.color).length,
      2,
    );
    expect(tray.unreadCount, tray.items.length);

    // The same firm, rebuilt from its seed, is dealt the same
    // letters: the tray's text is stable for a firm.
    final ClientBookState bookAgain = seedClientBook(
      roster: roster,
      difficulty: Difficulty.standard,
      openedOn: opened,
    );
    final MessageTrayState trayAgain = seedMessageTray(openedOn: opened);
    reconcileTray(
      tray: trayAgain,
      book: bookAgain,
      roster: roster,
      banks: banks,
      world: world,
      today: GameDate(year: 1926, month: 1, day: 20),
    );
    expect(
      trayAgain.items.map((TrayItem i) => i.subject).toList(),
      tray.items.map((TrayItem i) => i.subject).toList(),
    );

    // Walk forward until a changed-instruction letter stands
    // open, and accept it: the instruction lands on the
    // account, and standing moves by tempered attention plus
    // execution (measured 10, slow 5, quick 15).
    TrayItem? instruction;
    GameDate cursor = GameDate(year: 1926, month: 1, day: 20);
    for (int i = 0; i < 60 && instruction == null; i++) {
      cursor = cursor.addingDays(7);
      reconcile(cursor);
      for (final TrayItem item in tray.pendingDecisions) {
        if (item.decisionKind == TrayDecisionKind.changedInstruction) {
          instruction = item;
          break;
        }
      }
    }
    expect(instruction, isNotNull);
    final ClientAccountState account = book.accountFor(instruction!.clientID!)!;
    final ClientPerson person = roster.forClient(instruction.clientID!)!;
    final int standingBefore = account.standing;
    expect(
      answerTrayItem(
        tray: tray,
        book: book,
        roster: roster,
        item: instruction,
        choiceID: 'accept',
        today: cursor,
      ),
      isTrue,
    );
    expect(account.instructionOverride, instruction.instructionText);
    final int expectedMove = switch (person.temperament) {
      ClientTemperament.measured => 10,
      ClientTemperament.slow => 5,
      ClientTemperament.quick => 15,
    };
    expect(account.standing, standingBefore + expectedMove);
    expect(
      account.history.any(
        (ClientHistoryEntry e) => e.text == kTrayAcceptedInstructionLine,
      ),
      isTrue,
    );
    expect(instruction.answeredChoice, 'accept');
    // A second answer is refused.
    expect(
      answerTrayItem(
        tray: tray,
        book: book,
        roster: roster,
        item: instruction,
        choiceID: 'decline',
        today: cursor,
      ),
      isFalse,
    );

    // Walk until another decision stands open, then past its
    // patience: neglect lands once, tempered (measured −3,
    // slow −1, quick −4), and the item closes.
    TrayItem? second;
    for (int i = 0; i < 60 && second == null; i++) {
      cursor = cursor.addingDays(7);
      reconcile(cursor);
      for (final TrayItem item in tray.pendingDecisions) {
        if (item.id != instruction.id) {
          second = item;
          break;
        }
      }
    }
    expect(second, isNotNull);
    final ClientAccountState secondAccount = book.accountFor(
      second!.clientID!,
    )!;
    final ClientPerson secondPerson = roster.forClient(second.clientID!)!;
    final int beforeNeglect = secondAccount.standing;
    reconcile(second.deadline!.addingDays(1));
    expect(second.expired, isTrue);
    final int expectedNeglect = switch (secondPerson.temperament) {
      ClientTemperament.measured => -3,
      ClientTemperament.slow => -1,
      ClientTemperament.quick => -4,
    };
    expect(secondAccount.standing, beforeNeglect + expectedNeglect);
    expect(
      secondAccount.history.any(
        (ClientHistoryEntry e) => e.text == kTrayUnansweredLine,
      ),
      isTrue,
    );
    // Neglect does not land twice.
    final int afterNeglect = secondAccount.standing;
    reconcile(second.deadline!.addingDays(30));
    expect(secondAccount.standing, afterNeglect);

    // The tray round-trips through its canonical bytes.
    final MessageTrayState restored = MessageTrayState.fromJson(
      parseJson(tray.encodeCanonical()),
    );
    expect(restored, tray);
  });

  // The Office as a Room (Mockup 20 v2, approved; the 0.4.x
  // opener): the office page is the room, and every named
  // fixture is the door to its standing surface. The room
  // reads the standing firm: the nameplate carries its name,
  // its morning, and its cash.
  testWidgets(
    'The office stands as a room, and its doors reach their surfaces',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1440, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      _tempSaveFolder(tester);
      await tester.pumpWidget(const StocksDynastyApp());
      await _foundAndOpenOffice(tester);

      // The nameplate stands as information, not a door: the
      // firm, its morning, and its cash, read from the firm.
      expect(find.text('Chen & Co.'), findsOneWidget);
      expect(find.textContaining('Cash \$14,000'), findsOneWidget);

      // Each door, tapped by the name its hover and its focus
      // carry, opens the surface the mapping names; the way
      // back lands in the room again.
      Future<void> visit(String label, Type page) async {
        await tester.ensureVisible(find.text(label));
        await tester.pumpAndSettle();
        await tester.tap(find.text(label));
        await tester.pumpAndSettle();
        expect(find.byType(page), findsOneWidget, reason: label);
        await tester.pageBack();
        await tester.pumpAndSettle();
        expect(find.byType(OfficePage), findsOneWidget, reason: label);
      }

      await visit('Trading Floor', TradingFloorPage);
      await visit('Your Portfolio', PortfolioPage);
      await visit('Client Book', ClientBookPage);
      await visit('Staffing', StaffingPage);
      await visit('Settings', SettingsPage);

      // The assistant is visited by her figure: her nameplate
      // hangs at the room's edge, off the figure itself, so the
      // walk taps the figure the mapping names.
      await tester.ensureVisible(
        find.byKey(const ValueKey<String>('room-door-assistant')),
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey<String>('room-door-assistant')),
      );
      await tester.pumpAndSettle();
      expect(find.byType(AssistantConversationPage), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.byType(OfficePage), findsOneWidget);

      // The letter tray opens as Messages.
      await tester.ensureVisible(find.text('Messages'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Messages'));
      await tester.pumpAndSettle();
      expect(find.byType(MessageTrayPage), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.byType(OfficePage), findsOneWidget);

      // The morning paper opens as The Newspaper, standing with
      // the founding edition, and its dismissal names the room.
      await tester.ensureVisible(find.text('The Newspaper'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('The Newspaper'));
      await tester.pumpAndSettle();
      expect(find.byType(NewspaperPage), findsOneWidget);
      expect(find.text('Back to Office'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey<String>('paper-dismiss')));
      await tester.pumpAndSettle();
      expect(find.byType(OfficePage), findsOneWidget);
    },
  );

  // The letter tray's badge is a count, never color alone
  // (Mockup 20 v2; the accessibility standard): the numeral
  // on the tray, the count in the door's spoken name, and the
  // office's own line all read the tray the session holds.
  testWidgets('The letter tray door states the unread count the tray holds', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    _tempSaveFolder(tester);
    await tester.pumpWidget(const StocksDynastyApp());
    await _foundAndOpenOffice(tester);

    // At the founding the tray stands empty: the office
    // carries no count line, the badge carries no numeral,
    // and the door's spoken name is plain.
    expect(find.textContaining('unread in the tray'), findsNothing);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey<String>('room-tray-badge')),
        matching: find.byType(Text),
      ),
      findsNothing,
    );
    expect(
      tester
          .getSemantics(
            find.byKey(const ValueKey<String>('room-door-messages')),
          )
          .label,
      'Messages',
    );

    // Three weeks of mornings fill the tray — twelve items,
    // all unread, as the tray's own test walks them — and the
    // room's three statements move with it, together.
    for (int i = 0; i < 3; i++) {
      await _tapOfficeAdvance(tester);
    }
    expect(find.text('12 unread in the tray.'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey<String>('room-tray-badge')),
        matching: find.text('12'),
      ),
      findsOneWidget,
    );
    expect(
      tester
          .getSemantics(
            find.byKey(const ValueKey<String>('room-door-messages')),
          )
          .label,
      'Messages, 12 unread',
    );
  });

  // The furniture labels are hovers, not standing labels
  // (Mockup 20 v2), and the same label rises on keyboard
  // focus: hover/focus parity under the accessibility
  // standard. The doors answer the keyboard in the room's
  // traversal order, and Enter opens the focused door.
  testWidgets('The room labels rise on hover and on focus alike', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    _tempSaveFolder(tester);
    await tester.pumpWidget(const StocksDynastyApp());
    await _foundAndOpenOffice(tester);

    // The label plate's opacity for a door, read through its
    // label text: at rest the plate stands clear (the label
    // is a hover, not a standing sign); raised, it stands
    // solid. The minimum over the label's Opacity ancestors
    // is the plate's own — a page fade above it reads solid.
    double labelOpacity(String label) {
      final List<Opacity> opacities = tester
          .widgetList<Opacity>(
            find.ancestor(of: find.text(label), matching: find.byType(Opacity)),
          )
          .toList();
      return opacities
          .map((Opacity opacity) => opacity.opacity)
          .reduce((double a, double b) => a < b ? a : b);
    }

    expect(labelOpacity('Your Portfolio'), 0.0);

    // The pointer raises the label; moving away lowers it.
    final TestGesture pointer = await tester.createGesture(
      kind: PointerDeviceKind.mouse,
    );
    await pointer.addPointer(location: Offset.zero);
    addTearDown(() async => pointer.removePointer());
    await pointer.moveTo(
      tester.getCenter(
        find.byKey(const ValueKey<String>('room-door-portfolio')),
      ),
    );
    await tester.pump();
    expect(labelOpacity('Your Portfolio'), 1.0);
    await pointer.moveTo(const Offset(24, 880));
    await tester.pump();
    expect(labelOpacity('Your Portfolio'), 0.0);

    // The keyboard walks the doors in the room's order —
    // Trading Floor, The Newspaper, Messages, Your
    // Portfolio — and focus raises the same label the
    // pointer raised.
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(labelOpacity('Trading Floor'), 1.0);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(labelOpacity('Your Portfolio'), 1.0);
    expect(labelOpacity('Trading Floor'), 0.0);

    // Enter on the focused door opens its surface.
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(find.byType(PortfolioPage), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.byType(OfficePage), findsOneWidget);
  });

  // The clock and calendar are the office's Advance step
  // itself (Mockup 20 v2; Decision 82): the door turns the
  // week by the same step the standing control takes, and
  // the control still stands in the office below the room.
  testWidgets('The clock and calendar door turns the week', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final Directory documents = _tempSaveFolder(tester);
    await tester.pumpWidget(const StocksDynastyApp());
    await _foundAndOpenOffice(tester);

    expect(
      find.byKey(const ValueKey<String>('advance-control')),
      findsOneWidget,
    );
    await _settleUntilLong(tester, () => _readOnlySavedFirm(documents) != null);
    final GameDate opening = _readOnlySavedFirm(documents)!.clock.currentDate;

    await tester.ensureVisible(find.text('Advance to Next Week'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Advance to Next Week'));
    await tester.pumpAndSettle();
    await _dismissPaperIfStanding(tester);
    expect(find.byType(OfficePage), findsOneWidget);

    // The week turned: the saved firm stands seven days on,
    // and the room's datelines — the nameplate's line and
    // the morning paper's — carry the new morning.
    final GameDate weekOne = opening.addingDays(7);
    await _settleUntilLong(tester, () {
      final GameSave? saved = _readOnlySavedFirm(documents);
      return saved != null && saved.clock.currentDate == weekOne;
    });
    expect(
      find.textContaining(
        '${kMonthNames[weekOne.month - 1]} ${weekOne.day}, ${weekOne.year}',
      ),
      findsNWidgets(2),
    );
  });

  // The office door is the exit, and it offers both ways out
  // (the Exit Door Ruling): Save and Quit to Menu writes the
  // firm's standing; Quit to Menu leaves the saved firm
  // exactly where it stood. The proof runs under Never, so
  // nothing writes between the player's choices: a week
  // played and not saved is there to be kept or left.
  testWidgets('The office door offers both ways out, and each keeps its word', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final Directory documents = _tempSaveFolder(tester);
    await tester.runAsync(() async {
      await AppPreferences.inDirectory(documents)
          .setAutosaveMode(AutosaveMode.never);
    });
    await tester.pumpWidget(const StocksDynastyApp());
    await _foundAndOpenOffice(tester);
    await _settleUntilLong(tester, () => _readOnlySavedFirm(documents) != null);
    final GameDate opening = _readOnlySavedFirm(documents)!.clock.currentDate;
    final GameDate weekOne = opening.addingDays(7);

    // A week passes in the room; under Never nothing has
    // written it to the book.
    await _tapOfficeAdvance(tester);
    await _pumpRealRounds(tester);
    expect(_readOnlySavedFirm(documents)!.clock.currentDate, opening);

    // The door offers both ways out, and Stay in the Office
    // keeps the room.
    await tester.ensureVisible(
      find.byKey(const ValueKey<String>('room-door-exit')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey<String>('room-door-exit')));
    await tester.pumpAndSettle();
    expect(find.text('Save and Quit to Menu'), findsOneWidget);
    expect(find.text('Quit to Menu'), findsOneWidget);
    await tester.tap(find.text('Stay in the Office'));
    await tester.pumpAndSettle();
    expect(find.byType(OfficePage), findsOneWidget);

    // Save and Quit to Menu: the title stands, and the book
    // now carries the week.
    await tester.ensureVisible(
      find.byKey(const ValueKey<String>('room-door-exit')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey<String>('room-door-exit')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save and Quit to Menu'));
    // The write is real file work: the title stands when it
    // has landed and the room has closed behind it. The wait
    // takes the long form, as every saved-file wait does.
    await _settleUntilLong(
      tester,
      () => find.text('Continue').evaluate().isNotEmpty,
    );
    expect(find.text('Continue'), findsOneWidget);
    await _settleUntilLong(tester, () {
      final GameSave? saved = _readOnlySavedFirm(documents);
      return saved != null && saved.clock.currentDate == weekOne;
    });

    // Return, play another week, and leave without saving:
    // the book still stands at the saved week.
    await _continueToOffice(tester);
    await _tapOfficeAdvance(tester);
    await tester.ensureVisible(
      find.byKey(const ValueKey<String>('room-door-exit')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey<String>('room-door-exit')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Quit to Menu'));
    await _settleUntilLong(
      tester,
      () => find.text('Continue').evaluate().isNotEmpty,
    );
    expect(find.text('Continue'), findsOneWidget);
    await _pumpRealRounds(tester);
    final GameSave? standing = _readOnlySavedFirm(documents);
    expect(standing, isNotNull);
    expect(standing!.clock.currentDate, weekOne);
  });

  // The Message Tray (Decision 96): founded through the real
  // flow, the tray fills with the mornings — memoranda at the
  // joining, correspondence and letters of color on their
  // schedules — its counts stand in words, and a letter reads
  // where it stands.
  testWidgets('The tray fills with the mornings and reads from the office', (
    WidgetTester tester,
  ) async {
    final Directory documents = _tempSaveFolder(tester);
    await tester.pumpWidget(const StocksDynastyApp());
    await tester.pumpAndSettle();
    await _foundAndOpenOffice(tester);

    // The tray's own file stands beside the firm from the
    // founding write.
    await _settleUntilLong(tester, () => _messageTrayOnDisk(documents) != null);
    expect(_messageTrayOnDisk(documents), isNotNull);

    // The office carries the tray's door and the assistant's:
    // in the room's form (Mockup 20) the letter tray's name is
    // Messages and the assistant's is Talk to the Assistant.
    final Finder office = find.byType(OfficePage);
    expect(
      find.descendant(of: office, matching: find.text('Messages')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: office, matching: find.text('Talk to the Assistant')),
      findsOneWidget,
    );

    // Three weeks on: three joining memoranda, three opening
    // letters (due the eleventh), three letters of color
    // (due the eighteenth), and the three weekly payroll
    // memoranda (Decision 93, the house economics build) —
    // twelve items, all unread.
    for (int i = 0; i < 3; i++) {
      await _tapOfficeAdvance(tester);
    }
    await _openTray(tester);
    expect(find.text('12 items stand unread.'), findsOneWidget);
    expect(find.text('Correspondence'), findsOneWidget);
    expect(find.text('House Memoranda'), findsOneWidget);
    expect(find.text('Letters of Color'), findsOneWidget);
    expect(find.textContaining('From Babe Ruff'), findsWidgets);

    // A letter opens and reads where it stands, and the count
    // follows it home.
    await tester.tap(
      find
          .descendant(
            of: find.byType(MessageTrayPage),
            matching: find.textContaining('From Babe Ruff • Unread'),
          )
          .first,
    );
    await tester.pumpAndSettle();
    expect(find.byType(TrayItemPage), findsOneWidget);
    expect(find.text('Back to the Tray'), findsOneWidget);
    expect(find.textContaining('account'), findsWidgets);
    await tester.ensureVisible(find.text('Back to the Tray'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Back to the Tray'));
    await tester.pumpAndSettle();
    expect(find.text('11 items stand unread.'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byType(OfficePage),
        matching: find.text('11 unread in the tray.'),
      ),
      findsOneWidget,
    );
  });

  // A correspondence decision landing (Decisions 94 and 96): a
  // hand-set changed-instruction letter, answered in the tray,
  // moves the client's standing through the conduct law and
  // stands in the detail page's Standing Instructions.
  testWidgets('A correspondence decision lands in the client systems', (
    WidgetTester tester,
  ) async {
    final Directory documents = _tempSaveFolder(tester);
    final MarketDataPack pack = (await tester.runAsync(loadStarterPack))!;
    final GameEngine engine = _foundingEngine(pack);
    final FirmSession session = FirmSession(
      engine: engine,
      firmName: 'Chen & Co.',
      firmID: 'firm-test00000003',
      services: SaveServices.inDirectory(documents),
    );
    final ClientBookState book = ClientBookState(
      openedOn: const GameDate(year: 1926, month: 1, day: 2),
      difficulty: 'standard',
      clients: <ClientAccountState>[
        ClientAccountState(
          clientID: 'clara-bowtie',
          joinedOn: const GameDate(year: 1926, month: 1, day: 2),
          standing: 78,
          history: <ClientHistoryEntry>[
            const ClientHistoryEntry(
              date: GameDate(year: 1926, month: 1, day: 2),
              text: 'The account opened with the firm.',
            ),
          ],
        ),
      ],
      pooled: PooledBookState(
        clientCount: 20,
        combinedFundsCents: 600000,
        standing: 60,
      ),
    );
    session.clientBook = book;
    final MessageTrayState tray = seedMessageTray(
      openedOn: GameDate(year: 1926, month: 1, day: 2),
    );
    const String proposal =
        'Hold a reserve in cash at all times, so that a good chance '
        'never finds the account empty.';
    tray.items.add(
      TrayItem(
        id: 'clara-bowtie-c2',
        kind: TrayItemKind.correspondence,
        date: GameDate(year: 1926, month: 1, day: 2),
        clientID: 'clara-bowtie',
        subject: 'A Change in the Instruction on My Account',
        body:
            'Dear Sirs,\n\nI write to ask a change. $proposal\n\n'
            'Yours truly,\nClara Bowtie',
        decisionKind: TrayDecisionKind.changedInstruction,
        deadline: GameDate(year: 1926, month: 1, day: 30),
        instructionText: proposal,
      ),
    );
    session.messageTray = tray;

    await tester.pumpWidget(
      MaterialApp(home: MessageTrayPage(session: session)),
    );
    await _settleUntil(
      tester,
      () => find
          .text('A Change in the Instruction on My Account')
          .evaluate()
          .isNotEmpty,
    );
    await tester.tap(find.text('A Change in the Instruction on My Account'));
    await tester.pumpAndSettle();
    expect(find.byType(TrayItemPage), findsOneWidget);
    await tester.ensureVisible(find.text('Accept the New Instruction'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Accept the New Instruction'));
    // The answer's record stands once the save chain lands.
    await _settleUntil(
      tester,
      () => find
          .textContaining('Answered on January 2, 1926')
          .evaluate()
          .isNotEmpty,
    );

    // The answer stands on the item, the instruction stands on
    // the account, and standing moved by tempered attention
    // plus execution — Clara Bowtie is measured: 78 + 4 + 6.
    final TrayItem item = tray.itemFor('clara-bowtie-c2')!;
    expect(item.answeredChoice, 'accept');
    final ClientAccountState account = book.accountFor('clara-bowtie')!;
    expect(account.instructionOverride, proposal);
    expect(account.standing, 88);
    expect(
      account.history.any(
        (ClientHistoryEntry e) => e.text == kTrayAcceptedInstructionLine,
      ),
      isTrue,
    );
    expect(find.textContaining('Answered on January 2, 1926'), findsOneWidget);

    // The detail page speaks the changed instruction. The key
    // stands the app fresh: the tray's route stack does not
    // carry into the new tree.
    await tester.pumpWidget(
      MaterialApp(
        key: UniqueKey(),
        home: ClientDetailPage(session: session, clientID: 'clara-bowtie'),
      ),
    );
    await _settleUntil(
      tester,
      () => find.text('Standing Instructions').evaluate().isNotEmpty,
    );
    await _scrollDetailTo(tester, find.text('Standing Instructions'));
    expect(find.text(proposal), findsOneWidget);
    expect(find.textContaining('Changed by letter'), findsOneWidget);
  });

  // The assistant's preparations (Decision 97): a drafted reply
  // moves nothing until its own Send is pressed, and a
  // prepared ticket executes nothing at all — the firm's cash
  // and the client's account stand exactly as they stood.
  testWidgets('The assistant prepares, and only the player completes', (
    WidgetTester tester,
  ) async {
    final Directory documents = _tempSaveFolder(tester);
    final MarketDataPack pack = (await tester.runAsync(loadStarterPack))!;
    final GameEngine engine = _foundingEngine(pack);
    final FirmSession session = FirmSession(
      engine: engine,
      firmName: 'Chen & Co.',
      firmID: 'firm-test00000004',
      services: SaveServices.inDirectory(documents),
    );
    final ClientBookState book = ClientBookState(
      openedOn: const GameDate(year: 1926, month: 1, day: 2),
      difficulty: 'standard',
      clients: <ClientAccountState>[
        ClientAccountState(
          clientID: 'henry-fjord',
          joinedOn: const GameDate(year: 1926, month: 1, day: 2),
          standing: 52,
          history: <ClientHistoryEntry>[
            const ClientHistoryEntry(
              date: GameDate(year: 1926, month: 1, day: 2),
              text: 'The account opened with the firm.',
            ),
          ],
        ),
      ],
      pooled: PooledBookState(
        clientCount: 20,
        combinedFundsCents: 600000,
        standing: 60,
      ),
    );
    session.clientBook = book;
    final MessageTrayState tray = seedMessageTray(
      openedOn: GameDate(year: 1926, month: 1, day: 2),
    );
    tray.items.add(
      TrayItem(
        id: 'henry-fjord-c2',
        kind: TrayItemKind.correspondence,
        date: GameDate(year: 1926, month: 1, day: 2),
        clientID: 'henry-fjord',
        subject: 'A Word About the Care of My Account',
        body:
            'Dear Sirs,\n\nMy statements have come late twice '
            'running.\n\nYours truly,\nHenry Fjord',
        decisionKind: TrayDecisionKind.complaint,
        deadline: GameDate(year: 1926, month: 2, day: 15),
      ),
    );
    tray.preparations.add(
      PreparedTicket(
        id: 'ticket-henry-fjord-c3',
        clientID: 'henry-fjord',
        companyID: 'united-states-steel',
        shares: 20,
        createdOn: GameDate(year: 1926, month: 1, day: 2),
        sourceItemID: 'henry-fjord-c3',
      ),
    );
    session.messageTray = tray;
    final int firmCashBefore = engine.firmPortfolio.cashCents;

    await tester.pumpWidget(
      MaterialApp(home: AssistantConversationPage(session: session)),
    );
    await _settleUntil(
      tester,
      () => find.text('A Drafted Reply').evaluate().isNotEmpty,
    );
    await tester.scrollUntilVisible(
      find.text('A Drafted Reply'),
      250,
      scrollable: find.descendant(
        of: find.byType(AssistantConversationPage),
        matching: find.byType(Scrollable),
      ),
    );
    await tester.pumpAndSettle();
    // The draft stands addressed and signed, and nothing has
    // moved: the complaint is unanswered and standing is 52.
    expect(find.textContaining('Dear Mr. Fjord,'), findsOneWidget);
    expect(find.textContaining('Chen & Co.'), findsWidgets);
    expect(tray.itemFor('henry-fjord-c2')!.answeredChoice, isNull);
    expect(book.accountFor('henry-fjord')!.standing, 52);

    // The ticket stands prepared, naming its honest wait: the
    // account holds no funds placed yet.
    await tester.scrollUntilVisible(
      find.text('A Ticket Made Out'),
      250,
      scrollable: find.descendant(
        of: find.byType(AssistantConversationPage),
        matching: find.byType(Scrollable),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      find.textContaining('Buy 20 shares of United States Steel'),
      findsOneWidget,
    );
    expect(
      find.textContaining('The account holds no funds placed yet'),
      findsOneWidget,
    );

    // The reply's own Send completes it: tempered attention
    // lands — Henry Fjord is slow: 52 + 2 — and the draft
    // leaves the desk.
    await tester.scrollUntilVisible(
      find.text('Send the Reply'),
      250,
      scrollable: find.descendant(
        of: find.byType(AssistantConversationPage),
        matching: find.byType(Scrollable),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Send the Reply'));
    // The sent line stands once the save chain lands.
    await _settleUntil(
      tester,
      () => find
          .textContaining('Sent. Henry Fjord has the answer')
          .evaluate()
          .isNotEmpty,
    );
    expect(tray.itemFor('henry-fjord-c2')!.answeredChoice, 'reply');
    expect(book.accountFor('henry-fjord')!.standing, 54);
    expect(
      find.textContaining('Sent. Henry Fjord has the answer'),
      findsOneWidget,
    );
    expect(find.text('A Drafted Reply'), findsNothing);

    // And nothing executed anywhere: the firm's cash and the
    // client's account stand exactly as they stood.
    expect(engine.firmPortfolio.cashCents, firmCashBefore);
    final ClientAccountState fjord = book.accountFor('henry-fjord')!;
    expect(fjord.cashCents, 0);
    expect(fjord.holdings, isEmpty);
  });

  // Client trading at the desk (Decisions 20, 92, 94, 97, and
  // 98): a funded ticket is worked at its own control — the
  // order executes against the client's account at the morning
  // price, the commission lands in firm cash, and the standing
  // takes the execution driver.
  testWidgets('A funded ticket is worked at the desk', (
    WidgetTester tester,
  ) async {
    final Directory documents = _tempSaveFolder(tester);
    final MarketDataPack pack = (await tester.runAsync(loadStarterPack))!;
    final GameEngine engine = _foundingEngine(pack);
    final FirmSession session = FirmSession(
      engine: engine,
      firmName: 'Chen & Co.',
      firmID: 'firm-test00000005',
      services: SaveServices.inDirectory(documents),
    );
    final ClientBookState book = ClientBookState(
      openedOn: const GameDate(year: 1926, month: 1, day: 2),
      difficulty: 'standard',
      clients: <ClientAccountState>[
        ClientAccountState(
          clientID: 'henry-fjord',
          joinedOn: const GameDate(year: 1926, month: 1, day: 2),
          standing: 52,
          cashCents: 500000,
          history: <ClientHistoryEntry>[
            const ClientHistoryEntry(
              date: GameDate(year: 1926, month: 1, day: 2),
              text: 'The account opened with the firm.',
            ),
          ],
        ),
      ],
      pooled: PooledBookState(
        clientCount: 20,
        combinedFundsCents: 600000,
        standing: 60,
      ),
    );
    session.clientBook = book;
    final MessageTrayState tray = seedMessageTray(
      openedOn: GameDate(year: 1926, month: 1, day: 2),
    );
    tray.preparations.add(
      PreparedTicket(
        id: 'ticket-henry-fjord-c3',
        clientID: 'henry-fjord',
        companyID: 'united-states-steel',
        shares: 20,
        createdOn: GameDate(year: 1926, month: 1, day: 2),
        sourceItemID: 'henry-fjord-c3',
      ),
    );
    session.messageTray = tray;

    await tester.pumpWidget(
      MaterialApp(home: AssistantConversationPage(session: session)),
    );
    await _settleUntil(
      tester,
      () => find.text('A Ticket Made Out').evaluate().isNotEmpty,
    );
    await tester.scrollUntilVisible(
      find.text('Work the Order'),
      250,
      scrollable: find.descendant(
        of: find.byType(AssistantConversationPage),
        matching: find.byType(Scrollable),
      ),
    );
    await tester.pumpAndSettle();
    // The ticket quotes the morning price in era form and its
    // figures whole: Steel stands at the December 30 point,
    // $134⅝ in the era's own form, and 20 shares at it come to
    // shares and $5 in commission under the 1924 schedule.
    expect(
      find.textContaining('At this morning price of \$134\u215D a share'),
      findsOneWidget,
    );
    expect(
      find.textContaining(
        '\$2,692.50 in shares and \$5 in commission, \$2,697.50 in all',
      ),
      findsOneWidget,
    );
    expect(
      find.textContaining('client money becomes firm money'),
      findsOneWidget,
    );

    // The player's hand works it: the account pays, the firm
    // takes the commission, the standing takes the execution
    // driver (Henry Fjord is slow: 52 + 3), and the ticket
    // leaves the desk.
    await tester.tap(find.text('Work the Order'));
    await _settleUntil(
      tester,
      () => find
          .textContaining('Worked. Henry Fjord now holds 20 shares')
          .evaluate()
          .isNotEmpty,
    );
    final ClientAccountState fjord = book.accountFor('henry-fjord')!;
    expect(fjord.cashCents, 500000 - 269750);
    expect(fjord.holdings['united-states-steel']?.shares, 20);
    expect(fjord.holdings['united-states-steel']?.totalCostCents, 269750);
    expect(engine.firmPortfolio.cashCents, 1400000 + 500);
    expect(fjord.standing, 55);
    expect(tray.preparations, isEmpty);
    expect(
      fjord.history.last.text,
      contains('The commission stands to the firm.'),
    );
    // And the working stands in the book on disk, written with
    // the session.
    await _settleUntilLong(
      tester,
      () =>
          _clientBookOnDisk(documents)?.accountFor('henry-fjord')?.cashCents ==
          500000 - 269750,
    );
  });

  // The client desk's own laws (Decisions 20, 92, and 94): a
  // ticket the account cannot cover does not execute; a house
  // ticket is barred for a mandate and an advisory account and
  // works for a discretionary one; a letter's ticket works for
  // every style; and the urged terms fire on an urged position
  // and not on an unurged one.
  test('Client trading works, refuses, gates, and settles urged', () {
    final ClientRoster roster = parseClientRoster(
      '{"clients":['
      '{"id":"mandy","name":"Mandy Mandel","pronoun":"she",'
      '"investsIn":"Railroads","controlStyle":"mandate",'
      '"style":"Measured.","instruction":"Mandy instruction.",'
      '"patience":"measured","startingStanding":50,'
      '"spanStart":"1926-01","spanEnd":"1936-12",'
      '"exitDate":null,"exitLine":null,'
      '"bio":[{"from":"1926-01","text":"Mandy stands."}]},'
      '{"id":"ada","name":"Ada Advis","pronoun":"she",'
      '"investsIn":"Pictures","controlStyle":"advisory",'
      '"style":"Slow.","instruction":"Ada instruction.",'
      '"patience":"slow","startingStanding":60,'
      '"spanStart":"1926-01","spanEnd":"1936-12",'
      '"exitDate":null,"exitLine":null,'
      '"bio":[{"from":"1926-01","text":"Ada stands."}]},'
      '{"id":"desmond","name":"Desmond Disc","pronoun":"he",'
      '"investsIn":"Bonds","controlStyle":"discretionary",'
      '"style":"Quick.","instruction":"Desmond instruction.",'
      '"patience":"quick","startingStanding":40,'
      '"spanStart":"1926-01","spanEnd":"1936-12",'
      '"exitDate":null,"exitLine":null,'
      '"bio":[{"from":"1926-01","text":"Desmond stands."}]}'
      '],"openingCounts":{"classroom":3,"standard":2,"hardcore":1},'
      '"pooledSeeds":{'
      '"classroom":{"clientCount":30,"combinedFundsCents":900000,"standing":60},'
      '"standard":{"clientCount":20,"combinedFundsCents":600000,"standing":60},'
      '"hardcore":{"clientCount":12,"combinedFundsCents":360000,"standing":60}},'
      '"pooledFlavor":"Small savers."}',
    );
    final MarketDataPack pack = const PackLoader().loadFromJsonString(
      File('assets/packs/starter-1926-h1.json').readAsStringSync(),
    );
    final GameEngine engine = _foundingEngine(pack);
    const GameDate today = GameDate(year: 1926, month: 1, day: 2);
    ClientAccountState account(String id, int standing, int cash) {
      return ClientAccountState(
        clientID: id,
        joinedOn: today,
        standing: standing,
        cashCents: cash,
      );
    }

    final ClientBookState book = ClientBookState(
      openedOn: today,
      difficulty: 'standard',
      clients: <ClientAccountState>[
        account('mandy', 50, 200000),
        account('ada', 60, 200000),
        account('desmond', 40, 200000),
      ],
      pooled: PooledBookState(
        clientCount: 20,
        combinedFundsCents: 600000,
        standing: 60,
      ),
    );
    final MessageTrayState tray = seedMessageTray(openedOn: today);
    PreparedTicket ticket(
      String id,
      String client,
      int shares,
      TicketOrigin origin,
    ) {
      final PreparedTicket made = PreparedTicket(
        id: id,
        clientID: client,
        companyID: 'united-states-steel',
        shares: shares,
        createdOn: today,
        sourceItemID: id,
        origin: origin,
      );
      tray.preparations.add(made);
      return made;
    }

    ClientTicketResult work(PreparedTicket made) {
      return completePreparedTicket(
        engine: engine,
        book: book,
        tray: tray,
        roster: roster,
        ticket: made,
        today: today,
      );
    }

    // Steel on the founding morning stands at 1077 eighths:
    // 10 shares settle at 134625 cents, and the 1924 schedule
    // charges 250 on them — 134875 in all.
    final PreparedTicket big = ticket(
      't-mandy-big',
      'mandy',
      50,
      TicketOrigin.instruction,
    );
    final PreparedTicket mandyHouse = ticket(
      't-mandy-house',
      'mandy',
      10,
      TicketOrigin.house,
    );
    final PreparedTicket adaHouse = ticket(
      't-ada-house',
      'ada',
      10,
      TicketOrigin.house,
    );
    final PreparedTicket mandyLetter = ticket(
      't-mandy-letter',
      'mandy',
      10,
      TicketOrigin.instruction,
    );
    final PreparedTicket desmondHouse = ticket(
      't-desmond-house',
      'desmond',
      10,
      TicketOrigin.house,
    );

    // The account cannot cover the big order: nothing moves.
    expect(work(big).outcome, ClientTicketOutcome.insufficientFunds);
    expect(book.accountFor('mandy')!.cashCents, 200000);
    expect(engine.firmPortfolio.cashCents, 1400000);
    expect(tray.preparations, contains(big));

    // A house ticket is barred where the client has not given
    // the firm discretion: the mandate and the advisory alike.
    expect(work(mandyHouse).outcome, ClientTicketOutcome.barredByStyle);
    expect(work(adaHouse).outcome, ClientTicketOutcome.barredByStyle);
    expect(book.accountFor('mandy')!.cashCents, 200000);
    expect(book.accountFor('ada')!.cashCents, 200000);

    // The letter's own ticket works for the mandate: the
    // account pays, the firm takes the commission, the
    // standing takes the tempered execution driver (measured:
    // 50 + 6), and the lot stands unurged — her letter asked
    // for it, and the firm urged nothing.
    final ClientTicketResult letterResult = work(mandyLetter);
    expect(letterResult.completed, isTrue);
    expect(letterResult.fill?.commissionCents, 250);
    final ClientAccountState mandy = book.accountFor('mandy')!;
    expect(mandy.cashCents, 200000 - 134875);
    expect(mandy.holdings['united-states-steel']?.shares, 10);
    expect(mandy.holdings['united-states-steel']?.totalCostCents, 134875);
    expect(mandy.holdings['united-states-steel']?.urgedShares, 0);
    expect(engine.firmPortfolio.cashCents, 1400000 + 250);
    expect(mandy.standing, 56);
    expect(tray.preparations, isNot(contains(mandyLetter)));
    expect(mandy.history.last.text, contains('in commission'));

    // A house ticket works for the discretionary account, on
    // the firm's own judgment (quick: 40 + 9).
    expect(work(desmondHouse).completed, isTrue);
    final ClientAccountState desmond = book.accountFor('desmond')!;
    expect(desmond.cashCents, 200000 - 134875);
    expect(desmond.standing, 49);
    expect(engine.firmPortfolio.cashCents, 1400000 + 500);

    // The firm-initiated lot draws no urged terms: nothing was
    // urged, so a sale of it settles nothing.
    expect(
      settleUrgedSale(
        account: desmond,
        person: roster.forClient('desmond')!,
        companyID: 'united-states-steel',
        companyName: 'United States Steel',
        soldShares: 10,
        proceedsCents: 150000,
        today: today,
      ),
      isNull,
    );
    expect(desmond.standing, 49);

    // An urged lot settled at a gain draws the urged gain,
    // tempered (quick: +5 lands as +7), and the urged record
    // closes.
    markClientHoldingUrged(
      account: desmond,
      companyID: 'united-states-steel',
      shares: 10,
      costCents: 134875,
    );
    final UrgedSettlement? gainSettlement = settleUrgedSale(
      account: desmond,
      person: roster.forClient('desmond')!,
      companyID: 'united-states-steel',
      companyName: 'United States Steel',
      soldShares: 10,
      proceedsCents: 150000,
      today: today,
    );
    expect(gainSettlement?.driver, ClientConduct.urgedGain);
    expect(gainSettlement?.gainCents, 15125);
    expect(desmond.standing, 56);
    expect(desmond.holdings['united-states-steel']?.urgedShares, 0);

    // An urged lot settled at a loss draws the urged loss,
    // tempered (measured: -9 lands whole).
    markClientHoldingUrged(
      account: mandy,
      companyID: 'united-states-steel',
      shares: 10,
      costCents: 134875,
    );
    final UrgedSettlement? lossSettlement = settleUrgedSale(
      account: mandy,
      person: roster.forClient('mandy')!,
      companyID: 'united-states-steel',
      companyName: 'United States Steel',
      soldShares: 10,
      proceedsCents: 100000,
      today: today,
    );
    expect(lossSettlement?.driver, ClientConduct.urgedLoss);
    expect(lossSettlement?.gainCents, -34875);
    expect(mandy.standing, 47);
  });

  // A settled client trade stands through the save: the book
  // on disk carries the account as the working left it — cash,
  // holding, standing, and the record — the tray on disk holds
  // no worked ticket, and the firm save carries the commission
  // in the firm's cash.
  test('A settled client trade stands through save and restore', () async {
    final Directory documents = Directory.systemTemp.createTempSync(
      'stocks-dynasty-trading-',
    );
    addTearDown(() {
      if (documents.existsSync()) {
        documents.deleteSync(recursive: true);
      }
    });
    final MarketDataPack pack = const PackLoader().loadFromJsonString(
      File('assets/packs/starter-1926-h1.json').readAsStringSync(),
    );
    final GameEngine engine = _foundingEngine(pack);
    final SaveServices services = SaveServices.inDirectory(documents);
    final FirmSession session = FirmSession(
      engine: engine,
      firmName: 'Test and Co.',
      firmID: 'firm-test00000006',
      services: services,
    );
    const GameDate today = GameDate(year: 1926, month: 1, day: 2);
    final ClientBookState book = ClientBookState(
      openedOn: today,
      difficulty: 'standard',
      clients: <ClientAccountState>[
        ClientAccountState(
          clientID: 'henry-fjord',
          joinedOn: today,
          standing: 52,
          cashCents: 500000,
        ),
      ],
      pooled: PooledBookState(
        clientCount: 20,
        combinedFundsCents: 600000,
        standing: 60,
      ),
    );
    session.clientBook = book;
    final MessageTrayState tray = seedMessageTray(openedOn: today);
    final PreparedTicket made = PreparedTicket(
      id: 'ticket-henry-fjord-c9',
      clientID: 'henry-fjord',
      companyID: 'united-states-steel',
      shares: 20,
      createdOn: today,
      sourceItemID: 'henry-fjord-c9',
    );
    tray.preparations.add(made);
    session.messageTray = tray;
    final ClientRoster roster = parseClientRoster(
      File('assets/clients/era1-clients.json').readAsStringSync(),
    );
    final ClientTicketResult result = completePreparedTicket(
      engine: engine,
      book: book,
      tray: tray,
      roster: roster,
      ticket: made,
      today: today,
    );
    expect(result.completed, isTrue);
    await session.saveNow();

    final ClientBookState? restoredBook = _clientBookOnDisk(documents);
    expect(restoredBook, isNotNull);
    final ClientAccountState fjord = restoredBook!.accountFor('henry-fjord')!;
    expect(fjord.cashCents, 500000 - 269750);
    expect(fjord.holdings['united-states-steel']?.shares, 20);
    expect(fjord.holdings['united-states-steel']?.totalCostCents, 269750);
    expect(fjord.standing, 55);
    expect(
      fjord.history.last.text,
      contains('The commission stands to the firm.'),
    );
    expect(_messageTrayOnDisk(documents)?.preparations, isEmpty);
    final GameSave firmSave = await services.store.loadFirm(
      'firm-test00000006',
    );
    expect(firmSave.firmPortfolio.cashCents, 1400000 + 500);
  });

  // Tray persistence (Decisions 96 and 80): the tray's file
  // stands in the saves folder beside the firm, and a firm
  // returned to by Continue finds its tray standing as it was
  // left.
  testWidgets('Tray state persists beside the firm and restores', (
    WidgetTester tester,
  ) async {
    final Directory documents = _tempSaveFolder(tester);
    await tester.pumpWidget(const StocksDynastyApp());
    await tester.pumpAndSettle();
    await _foundAndOpenOffice(tester);

    // Two weeks on: three joining memoranda, the three opening
    // letters, and the two weekly payroll memoranda (Decision
    // 93, the house economics build) stand in the tray's file.
    await _tapOfficeAdvance(tester);
    await _tapOfficeAdvance(tester);
    await _settleUntilLong(
      tester,
      () => _messageTrayOnDisk(documents)?.items.length == 8,
    );
    expect(_messageTrayOnDisk(documents)?.items.length, 8);

    await _leaveOfficeToTitle(tester);
    await _continueToOffice(tester);
    await _openTray(tester);
    expect(find.text('8 items stand unread.'), findsOneWidget);
  });

  // House economics (Decision 93): the payroll settles at the
  // weekly payday — the salary and the share of the commissions
  // on the book each broker serves, itemized per broker, the
  // commissions attributed at the working to the book they came
  // from. Two clients trade the same order on the founding
  // morning; one stands in the head broker's book, the other in
  // a second broker's, and each book's tally carries its own
  // commission into the settlement.
  test('Payroll settles at the payday, attributed by book', () async {
    final Directory documents = Directory.systemTemp.createTempSync(
      'stocks-dynasty-house-',
    );
    addTearDown(() {
      if (documents.existsSync()) {
        documents.deleteSync(recursive: true);
      }
    });
    final MarketDataPack pack = const PackLoader().loadFromJsonString(
      File('assets/packs/starter-1926-h1.json').readAsStringSync(),
    );
    final GameEngine engine = _foundingEngine(pack);
    final SaveServices services = SaveServices.inDirectory(documents);
    final FirmSession session = FirmSession(
      engine: engine,
      firmName: 'Test and Co.',
      firmID: 'firm-test00000007',
      services: services,
    );
    const GameDate today = GameDate(year: 1926, month: 1, day: 2);
    final ClientBookState book = ClientBookState(
      openedOn: today,
      difficulty: 'standard',
      clients: <ClientAccountState>[
        ClientAccountState(
          clientID: 'henry-fjord',
          joinedOn: today,
          standing: 52,
          cashCents: 500000,
        ),
        ClientAccountState(
          clientID: 'babe-ruff',
          joinedOn: today,
          standing: 55,
          cashCents: 500000,
          brokerID: 'broker-two',
        ),
      ],
      pooled: PooledBookState(
        clientCount: 20,
        combinedFundsCents: 600000,
        standing: 60,
      ),
    );
    session.clientBook = book;
    final MessageTrayState tray = seedMessageTray(openedOn: today);
    session.messageTray = tray;
    final HouseState house = HouseState(
      openedOn: today,
      lastSettledOn: today,
      brokers: <StaffBroker>[
        StaffBroker(
          brokerID: kHeadBrokerID,
          name: 'Elias Chen',
          isHeadBroker: true,
        ),
        StaffBroker(
          brokerID: 'broker-two',
          name: 'Second Broker',
          isHeadBroker: false,
        ),
      ],
    );
    session.house = house;
    final ClientRoster roster = parseClientRoster(
      File('assets/clients/era1-clients.json').readAsStringSync(),
    );

    // Each client buys ten shares of Steel by letter: the same
    // order, the same morning, the same 250-cent commission —
    // and each commission tallies to its own book.
    for (final String clientID in <String>['henry-fjord', 'babe-ruff']) {
      final PreparedTicket ticket = PreparedTicket(
        id: 'ticket-$clientID-house',
        clientID: clientID,
        companyID: 'united-states-steel',
        shares: 10,
        createdOn: today,
        sourceItemID: '$clientID-house',
      );
      tray.preparations.add(ticket);
      final ClientTicketResult result = completePreparedTicket(
        engine: engine,
        book: book,
        tray: tray,
        roster: roster,
        ticket: ticket,
        today: today,
        house: house,
      );
      expect(result.completed, isTrue);
    }
    expect(house.brokerFor(kHeadBrokerID)?.periodCommissionCents, 250);
    expect(house.brokerFor('broker-two')?.periodCommissionCents, 250);
    expect(engine.firmPortfolio.cashCents, 1400000 + 500);

    // No payday has crossed yet: a settlement evaluated on the
    // founding morning itself settles nothing.
    expect(
      settleHousePayroll(engine: engine, house: house, today: today),
      isNull,
    );

    // The week turns, and the settlement pays each broker the
    // $10.00 salary and a third of his book's 250 cents — 83
    // cents, the exact fraction rounded half-up once.
    engine.step();
    final PayrollRecord? record = settleHousePayroll(
      engine: engine,
      house: house,
      today: engine.clock.currentDate,
    );
    expect(record, isNotNull);
    expect(record!.weeks, 1);
    expect(record.lines.length, 2);
    for (final PayrollLine line in record.lines) {
      expect(line.salaryPaidCents, 1000);
      expect(line.sharePaidCents, 83);
      expect(line.owedCents, 0);
    }
    expect(engine.firmPortfolio.cashCents, 1400000 + 500 - 2166);
    expect(house.brokerFor(kHeadBrokerID)?.periodCommissionCents, 0);
    expect(house.brokerFor('broker-two')?.periodCommissionCents, 0);
    expect(house.totalOwedCents, 0);
    expect(house.lastSettledOn, const GameDate(year: 1926, month: 1, day: 9));
    expect(house.lastPayroll, record);

    // The household round-trips through its canonical form.
    expect(HouseState.fromJson(parseJson(house.encodeCanonical())), house);
  });

  // House economics (Decision 93): where the firm's cash cannot
  // cover a settlement, the settlement pays what the cash
  // covers — salary ahead of the share — and the remainder
  // stands owing on the broker's entry and in the settlement's
  // own words, paid first at the next settlement. Nothing goes
  // silently negative, and nothing is forgiven in silence.
  test('A short payroll stands owing, stated, and clears', () {
    final MarketDataPack pack = const PackLoader().loadFromJsonString(
      File('assets/packs/starter-1926-h1.json').readAsStringSync(),
    );
    final GameEngine engine = _foundingEngine(pack);
    const GameDate today = GameDate(year: 1926, month: 1, day: 2);
    final ClientBookState book = ClientBookState(
      openedOn: today,
      difficulty: 'standard',
      clients: <ClientAccountState>[
        ClientAccountState(
          clientID: 'henry-fjord',
          joinedOn: today,
          standing: 52,
          cashCents: 500000,
        ),
      ],
      pooled: PooledBookState(
        clientCount: 20,
        combinedFundsCents: 600000,
        standing: 60,
      ),
    );
    final MessageTrayState tray = seedMessageTray(openedOn: today);
    final HouseState house = seedHouseState(
      openedOn: today,
      headBrokerName: 'Elias Chen',
    );
    final ClientRoster roster = parseClientRoster(
      File('assets/clients/era1-clients.json').readAsStringSync(),
    );

    // The firm's cash is drawn down to $5.00, and one letter
    // trade brings its 250-cent commission in: $7.50 stands
    // against a $10.00 salary and an 83-cent share.
    engine.firmPortfolio.debitCash(1400000 - 500);
    final PreparedTicket ticket = PreparedTicket(
      id: 'ticket-henry-fjord-short',
      clientID: 'henry-fjord',
      companyID: 'united-states-steel',
      shares: 10,
      createdOn: today,
      sourceItemID: 'henry-fjord-short',
    );
    tray.preparations.add(ticket);
    final ClientTicketResult result = completePreparedTicket(
      engine: engine,
      book: book,
      tray: tray,
      roster: roster,
      ticket: ticket,
      today: today,
      house: house,
    );
    expect(result.completed, isTrue);
    expect(engine.firmPortfolio.cashCents, 750);

    engine.step();
    final PayrollRecord? record = settleHousePayroll(
      engine: engine,
      house: house,
      today: engine.clock.currentDate,
    );
    expect(record, isNotNull);
    final PayrollLine line = record!.lines.single;
    expect(line.salaryPaidCents, 750);
    expect(line.sharePaidCents, 0);
    expect(line.salaryOwedCents, 250);
    expect(line.shareOwedCents, 83);
    expect(engine.firmPortfolio.cashCents, 0);
    final StaffBroker head = house.headBroker;
    expect(head.salaryOwedCents, 250);
    expect(head.shareOwedCents, 83);
    // The owing stands in the settlement's own words, with its
    // figure and its two parts named.
    final String fact = payrollMemorandumFact(record);
    expect(fact, contains('stands owing to the brokers'));
    expect(fact, contains(formatCents(333)));
    expect(fact, contains(formatCents(250)));
    expect(fact, contains(formatCents(83)));

    // Cash comes in, the next week turns, and the settlement
    // pays the owing first: $2.50 of salary and 83 cents of
    // share carried, $10.00 of new salary — $13.33 in all, and
    // nothing left owing.
    engine.firmPortfolio.creditCash(100000);
    engine.step();
    final PayrollRecord? second = settleHousePayroll(
      engine: engine,
      house: house,
      today: engine.clock.currentDate,
    );
    expect(second, isNotNull);
    expect(second!.lines.single.salaryPaidCents, 1250);
    expect(second.lines.single.sharePaidCents, 83);
    expect(second.lines.single.owedCents, 0);
    expect(house.totalOwedCents, 0);
    expect(engine.firmPortfolio.cashCents, 100000 - 1333);
  });

  // House economics (Decision 95): a fixture is bought once out
  // of firm cash at its researched price and stands in the
  // office thereafter; the buying refuses in its outcome where
  // the cash cannot cover the price, where the fixture already
  // stands, and where its date has not come — and the household,
  // fixtures and payroll standing, stands through the save.
  test('A fixture is bought once and stands through the save', () async {
    final Directory documents = Directory.systemTemp.createTempSync(
      'stocks-dynasty-fixtures-',
    );
    addTearDown(() {
      if (documents.existsSync()) {
        documents.deleteSync(recursive: true);
      }
    });
    final MarketDataPack pack = const PackLoader().loadFromJsonString(
      File('assets/packs/starter-1926-h1.json').readAsStringSync(),
    );
    final GameEngine engine = _foundingEngine(pack);
    final SaveServices services = SaveServices.inDirectory(documents);
    final FirmSession session = FirmSession(
      engine: engine,
      firmName: 'Test and Co.',
      firmID: 'firm-test00000008',
      services: services,
    );
    const GameDate today = GameDate(year: 1926, month: 1, day: 2);
    final HouseState house = seedHouseState(
      openedOn: today,
      headBrokerName: 'Elias Chen',
    );
    session.house = house;

    final FixtureCatalogEntry class8 = fixtureCatalogEntry(
      'burroughs-class-8',
    )!;
    expect(
      buyFixture(engine: engine, house: house, entry: class8, today: today),
      FixturePurchaseOutcome.bought,
    );
    expect(engine.firmPortfolio.cashCents, 1400000 - 10000);
    expect(house.ownsFixture('burroughs-class-8'), isTrue);
    expect(house.fixtureFor('burroughs-class-8')?.pricePaidCents, 10000);

    // Bought once: a second buying is refused and debits
    // nothing.
    expect(
      buyFixture(engine: engine, house: house, entry: class8, today: today),
      FixturePurchaseOutcome.alreadyOwned,
    );
    expect(engine.firmPortfolio.cashCents, 1400000 - 10000);

    // The cash short: the Class 7 machine at $650.00 against
    // $50.00 standing refuses, and nothing is owned.
    engine.firmPortfolio.debitCash(1400000 - 10000 - 5000);
    expect(engine.firmPortfolio.cashCents, 5000);
    final FixtureCatalogEntry class7 = fixtureCatalogEntry(
      'burroughs-class-7',
    )!;
    expect(
      buyFixture(engine: engine, house: house, entry: class7, today: today),
      FixturePurchaseOutcome.insufficientFunds,
    );
    expect(house.ownsFixture('burroughs-class-7'), isFalse);
    expect(engine.firmPortfolio.cashCents, 5000);

    // Not yet of the date: the Class 9 machine is a 1926
    // machine, and a firm standing in December 1925 cannot buy
    // it, cash or no cash.
    engine.firmPortfolio.creditCash(100000);
    final FixtureCatalogEntry class9 = fixtureCatalogEntry(
      'burroughs-class-9',
    )!;
    expect(
      buyFixture(
        engine: engine,
        house: house,
        entry: class9,
        today: const GameDate(year: 1925, month: 12, day: 30),
      ),
      FixturePurchaseOutcome.notYetAvailable,
    );
    expect(house.ownsFixture('burroughs-class-9'), isFalse);

    // A payday settles, and the household — the fixture
    // standing, the payroll record standing — stands through
    // the save whole.
    engine.step();
    final PayrollRecord? record = settleHousePayroll(
      engine: engine,
      house: house,
      today: engine.clock.currentDate,
    );
    expect(record, isNotNull);
    await session.saveNow();
    final HouseState restored = await services.store.loadHouseState(
      'firm-test00000008',
    );
    expect(restored, house);
    expect(restored.ownsFixture('burroughs-class-8'), isTrue);
    expect(restored.lastPayroll?.lines.single.salaryPaidCents, 1000);
  });

  // House economics on the screens (Decisions 93 and 95): the
  // office states the broker pay and the office fixtures beside
  // the firm cash; the catalog page sells the Class 8 machine at
  // its plaque; the bought machine stands on the office line;
  // and a week turned at the office settles the first payday
  // into the house file on disk.
  testWidgets('The office states the pay, and the catalog sells a fixture', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final Directory documents = _tempSaveFolder(tester);
    await tester.pumpWidget(const StocksDynastyApp());
    await tester.pumpAndSettle();
    await _foundAndOpenOffice(tester);

    final Finder office = find.byType(OfficePage);
    expect(
      find.descendant(of: office, matching: find.text('Broker Pay')),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: office,
        matching: find.textContaining('a third of the commissions'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: office,
        matching: find.textContaining('No payday has settled yet.'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(of: office, matching: find.text('Office Fixtures')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: office, matching: find.text('None yet.')),
      findsOneWidget,
    );

    // The catalog: the three machines stand at their researched
    // prices, and the Class 8 is bought at its plaque.
    await tester.ensureVisible(find.text('The Supply Catalog'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('The Supply Catalog'));
    await tester.pumpAndSettle();
    expect(find.byType(FixturesPage), findsOneWidget);
    expect(
      find.text('Burroughs Class 8 Portable Adding Machine'),
      findsOneWidget,
    );
    expect(find.textContaining('Burroughs Class 9 Portable'), findsOneWidget);
    expect(
      find.textContaining('Burroughs Class 7 Moon-Hopkins'),
      findsOneWidget,
    );
    // The enlargement stands at the same 100 dollars on
    // the tree (Decision 227): the plaque is found by
    // its own semantics label, the machine named.
    final Finder buyPlaque = find.bySemanticsLabel(
      'Buy the Burroughs Class 8 Portable Adding Machine '
      'for ${formatCents(10000)}',
    );
    await tester.ensureVisible(buyPlaque);
    await tester.pumpAndSettle();
    await tester.tap(buyPlaque);
    await tester.pumpAndSettle();
    expect(find.textContaining('stands in the office.'), findsOneWidget);
    await _settleUntilLong(
      tester,
      () =>
          _houseStateOnDisk(documents)?.ownsFixture('burroughs-class-8') ==
          true,
    );

    // Back at the office, the fixtures line names the machine.
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: office,
        matching: find.textContaining('Burroughs Class 8 Portable'),
      ),
      findsOneWidget,
    );

    // A week turned at the office settles the first payday: the
    // house file on disk carries the $10.00 salary, and the firm
    // save carries the cash after the machine and the pay —
    // $10,000.00 less $100.00 less $10.00.
    await _tapOfficeAdvance(tester);
    await _settleUntilLong(
      tester,
      () => _houseStateOnDisk(documents)?.lastPayroll != null,
    );
    expect(
      _houseStateOnDisk(documents)?.lastPayroll?.lines.single.salaryPaidCents,
      1000,
    );
    expect(
      _readOnlySavedFirm(documents)?.firmPortfolio.cashCents,
      1400000 - 10000 - 1000,
    );
  });

  // Bankruptcy (Decision 8, Mockup 18): the judgment is the
  // payroll's pressure come due — an owing beyond everything
  // the firm can raise, standing through a further payroll
  // settlement. A short payroll alone never meets the screen:
  // the first unpayable settlement only opens the watch, a
  // reading on the same settlement judges nothing, the owing
  // that clears clears the watch with it, and an owing the
  // firm's own holdings can raise is pressure, not a fall.
  test('The judgment lands at the second unpayable settlement, '
      'and not before', () {
    final MarketDataPack pack = const PackLoader().loadFromJsonString(
      File('assets/packs/starter-1926-h1.json').readAsStringSync(),
    );
    final ClientRoster roster = parseClientRoster(
      File('assets/clients/era1-clients.json').readAsStringSync(),
    );
    final LineBanks memoBanks = LineBanks(<String, List<String>>{
      'memoLead': <String>['Memorandum —'],
      'memoSalutation': <String>['For the partners of the house:'],
      'memoClosing': <String>['Entered in the house book.'],
    });

    // The short scene of the house tests: the firm's cash drawn
    // to $5.00, one Fjord letter trade worked for its 250-cent
    // commission — $7.50 standing against a $10.83 payroll.
    ({GameEngine engine, HouseState house, MessageTrayState tray})
    shortScene() {
      final GameEngine engine = _foundingEngine(pack);
      const GameDate today = GameDate(year: 1926, month: 1, day: 2);
      final ClientBookState book = ClientBookState(
        openedOn: today,
        difficulty: 'standard',
        clients: <ClientAccountState>[
          ClientAccountState(
            clientID: 'henry-fjord',
            joinedOn: today,
            standing: 52,
            cashCents: 500000,
          ),
        ],
        pooled: PooledBookState(
          clientCount: 20,
          combinedFundsCents: 600000,
          standing: 60,
        ),
      );
      final MessageTrayState tray = seedMessageTray(openedOn: today);
      final HouseState house = seedHouseState(
        openedOn: today,
        headBrokerName: 'Elias Chen',
      );
      engine.firmPortfolio.debitCash(1400000 - 500);
      final PreparedTicket ticket = PreparedTicket(
        id: 'ticket-henry-fjord-fall',
        clientID: 'henry-fjord',
        companyID: 'united-states-steel',
        shares: 10,
        createdOn: today,
        sourceItemID: 'henry-fjord-fall',
      );
      tray.preparations.add(ticket);
      final ClientTicketResult result = completePreparedTicket(
        engine: engine,
        book: book,
        tray: tray,
        roster: roster,
        ticket: ticket,
        today: today,
        house: house,
      );
      expect(result.completed, isTrue);
      expect(engine.firmPortfolio.cashCents, 750);
      return (engine: engine, house: house, tray: tray);
    }

    bool judge(
      GameEngine engine,
      HouseState house,
      BankruptcyState record,
      MessageTrayState tray,
    ) {
      return evaluateBankruptcy(
        engine: engine,
        house: house,
        record: record,
        today: engine.clock.currentDate,
        tray: tray,
        banks: memoBanks,
        firmSeed: 42,
      );
    }

    // The fall: the first week turns and the payroll settles
    // short — $3.33 owing, the cash gone — and the reading
    // opens its watch and judges nothing.
    final fall = shortScene();
    final BankruptcyState record = BankruptcyState();
    fall.engine.step();
    settleHousePayroll(
      engine: fall.engine,
      house: fall.house,
      today: fall.engine.clock.currentDate,
    );
    expect(fall.house.totalOwedCents, 333);
    expect(judge(fall.engine, fall.house, record, fall.tray), isFalse);
    expect(record.pendingJudgment, isNull);
    expect(
      record.owingWatchSince,
      const GameDate(year: 1926, month: 1, day: 9),
    );
    // A reading on the same settlement judges nothing either:
    // no further settlement has run behind the owing.
    expect(judge(fall.engine, fall.house, record, fall.tray), isFalse);
    expect(record.pendingJudgment, isNull);

    // The second week turns: the payroll settles short again,
    // and the judgment lands on the settlement's own figures.
    fall.engine.step();
    settleHousePayroll(
      engine: fall.engine,
      house: fall.house,
      today: fall.engine.clock.currentDate,
    );
    expect(fall.house.totalOwedCents, 1333);
    expect(judge(fall.engine, fall.house, record, fall.tray), isTrue);
    final BankruptcyJudgment judgment = record.pendingJudgment!;
    expect(judgment.judgedOn, const GameDate(year: 1926, month: 1, day: 16));
    expect(judgment.cashCents, 0);
    expect(judgment.holdingsValueCents, 0);
    expect(judgment.salaryOwedCents, 1250);
    expect(judgment.shareOwedCents, 83);
    expect(judgment.totalOwedCents, 1333);
    expect(judgment.shortfallCents, 1333);
    expect(record.owingWatchSince, isNull);
    // The tray carries the judgment as a house memorandum.
    final TrayItem memo = fall.tray.items.singleWhere(
      (TrayItem item) =>
          item.id == 'memo-bankruptcy-${judgment.judgedOn.serialDay}',
    );
    expect(memo.subject, 'The Firm Cannot Meet Its Obligations');
    // A judgment standing is left alone by a further reading.
    expect(judge(fall.engine, fall.house, record, fall.tray), isFalse);
    expect(record.pendingJudgment, judgment);

    // The owing that clears: cash returns before the second
    // settlement, the settlement pays the owing first, and no
    // watch and no judgment ever stand.
    final cleared = shortScene();
    final BankruptcyState clearedRecord = BankruptcyState();
    cleared.engine.step();
    settleHousePayroll(
      engine: cleared.engine,
      house: cleared.house,
      today: cleared.engine.clock.currentDate,
    );
    expect(
      judge(cleared.engine, cleared.house, clearedRecord, cleared.tray),
      isFalse,
    );
    expect(clearedRecord.owingWatchSince, isNotNull);
    cleared.engine.firmPortfolio.creditCash(100000);
    cleared.engine.step();
    settleHousePayroll(
      engine: cleared.engine,
      house: cleared.house,
      today: cleared.engine.clock.currentDate,
    );
    expect(cleared.house.totalOwedCents, 0);
    expect(
      judge(cleared.engine, cleared.house, clearedRecord, cleared.tray),
      isFalse,
    );
    expect(clearedRecord.owingWatchSince, isNull);
    expect(clearedRecord.pendingJudgment, isNull);

    // The owing the holdings can raise: the firm's own Steel
    // stands worth more than the payroll owing, and the
    // reading judges nothing and opens no watch.
    final GameEngine richEngine = _foundingEngine(pack);
    const GameDate opened = GameDate(year: 1926, month: 1, day: 2);
    final ClientBookState richBook = ClientBookState(
      openedOn: opened,
      difficulty: 'standard',
      clients: <ClientAccountState>[
        ClientAccountState(
          clientID: 'henry-fjord',
          joinedOn: opened,
          standing: 52,
          cashCents: 500000,
        ),
      ],
      pooled: PooledBookState(
        clientCount: 20,
        combinedFundsCents: 600000,
        standing: 60,
      ),
    );
    final MessageTrayState richTray = seedMessageTray(openedOn: opened);
    final HouseState richHouse = seedHouseState(
      openedOn: opened,
      headBrokerName: 'Elias Chen',
    );
    final OrderOutcome bought = richEngine.execute(
      const Order(
        side: OrderSide.buy,
        companyID: 'united-states-steel',
        shares: 10,
      ),
    );
    expect(bought, isA<OrderFilled>());
    richEngine.firmPortfolio.debitCash(
      richEngine.firmPortfolio.cashCents - 500,
    );
    final PreparedTicket richTicket = PreparedTicket(
      id: 'ticket-henry-fjord-rich',
      clientID: 'henry-fjord',
      companyID: 'united-states-steel',
      shares: 10,
      createdOn: opened,
      sourceItemID: 'henry-fjord-rich',
    );
    richTray.preparations.add(richTicket);
    final ClientTicketResult richResult = completePreparedTicket(
      engine: richEngine,
      book: richBook,
      tray: richTray,
      roster: roster,
      ticket: richTicket,
      today: opened,
      house: richHouse,
    );
    expect(richResult.completed, isTrue);
    richEngine.step();
    settleHousePayroll(
      engine: richEngine,
      house: richHouse,
      today: richEngine.clock.currentDate,
    );
    expect(richHouse.totalOwedCents, 333);
    final BankruptcyState richRecord = BankruptcyState();
    expect(judge(richEngine, richHouse, richRecord, richTray), isFalse);
    expect(richRecord.owingWatchSince, isNull);
    expect(richRecord.pendingJudgment, isNull);
  });

  // Bankruptcy (Decision 102): no reserve stands anywhere in
  // the judgment. A Classroom firm — the posture whose draft
  // reserve was the largest, $2,500 — whose owing stands
  // beyond everything it can raise by far less than that old
  // figure is judged on insolvency alone: the shortfall is
  // small, and no reserve saves it.
  test('A shortfall smaller than the old reserve still stands '
      'judged, under Classroom', () {
    final MarketDataPack pack = const PackLoader().loadFromJsonString(
      File('assets/packs/starter-1926-h1.json').readAsStringSync(),
    );
    final GameEngine engine = _foundingEngineWithDifficulty(
      pack,
      Difficulty.classroom,
    );
    const GameDate opened = GameDate(year: 1926, month: 1, day: 2);
    final HouseState house = seedHouseState(
      openedOn: opened,
      headBrokerName: 'Elias Chen',
    );
    final MessageTrayState tray = seedMessageTray(openedOn: opened);
    final BankruptcyState record = BankruptcyState();

    bool judge() {
      settleHousePayroll(
        engine: engine,
        house: house,
        today: engine.clock.currentDate,
      );
      return evaluateBankruptcy(
        engine: engine,
        house: house,
        record: record,
        today: engine.clock.currentDate,
        tray: tray,
        firmSeed: 42,
      );
    }

    // The cash is drawn to five dollars and the owing stands
    // at $18.33: under the draft terms the firm would never
    // have stood judged at all — the $2,500 reserve stood
    // between it and the judgment. Under the settled terms
    // the insolvency alone decides, and the shortfall the
    // judgment records, $23.33 after the second settlement
    // pays what the cash covers, is nowhere near the old
    // reserve.
    engine.firmPortfolio.debitCash(engine.firmPortfolio.cashCents - 500);
    house.headBroker.salaryOwedCents = 1833;
    expect(judge(), isFalse);
    expect(record.owingWatchSince, opened);
    engine.step();
    expect(judge(), isTrue);
    final BankruptcyJudgment judgment = record.pendingJudgment!;
    expect(judgment.judgedOn, const GameDate(year: 1926, month: 1, day: 9));
    expect(judgment.shortfallCents, 2333);
    expect(judgment.shortfallCents, lessThan(250000));
    expect(judgment.cashCents, 0);
  });

  // Bankruptcy (Decision 102): a solvent firm is untouched by
  // the reading. Its owing stands under everything it can
  // raise, the settlement pays it as a solvent firm's
  // settlement does, and no watch opens, no judgment stands,
  // and no event is recorded.
  test('A solvent firm is untouched by the judgment reading', () {
    final MarketDataPack pack = const PackLoader().loadFromJsonString(
      File('assets/packs/starter-1926-h1.json').readAsStringSync(),
    );
    final GameEngine engine = _foundingEngine(pack);
    const GameDate opened = GameDate(year: 1926, month: 1, day: 2);
    final HouseState house = seedHouseState(
      openedOn: opened,
      headBrokerName: 'Elias Chen',
    );
    final MessageTrayState tray = seedMessageTray(openedOn: opened);
    final BankruptcyState record = BankruptcyState();

    bool judge() {
      settleHousePayroll(
        engine: engine,
        house: house,
        today: engine.clock.currentDate,
      );
      return evaluateBankruptcy(
        engine: engine,
        house: house,
        record: record,
        today: engine.clock.currentDate,
        tray: tray,
        firmSeed: 42,
      );
    }

    // The cash stands at $10,000 against a payroll owing of
    // $9,000: met by the cash alone at the first reading, and
    // paid in full at the second, the week's new salary with
    // it — $99.00 of cash left standing, nothing owing, and
    // the bankruptcy record exactly as it stood.
    engine.firmPortfolio.debitCash(engine.firmPortfolio.cashCents - 1000000);
    house.headBroker.salaryOwedCents = 900000;
    expect(judge(), isFalse);
    expect(record.owingWatchSince, isNull);
    engine.step();
    expect(judge(), isFalse);
    expect(house.totalOwedCents, 0);
    expect(engine.firmPortfolio.cashCents, 99000);
    expect(record.owingWatchSince, isNull);
    expect(record.pendingJudgment, isNull);
    expect(record.events, isEmpty);
  });

  // Bankruptcy (Decision 104): the judgment reads the
  // holdings at their sacrifice realization. A firm whose
  // owing stands between the sacrifice value of its holdings
  // and their full standing value — a firm the old reading
  // would have called able to raise its owing — stands
  // judged, and the judgment's own holdings figure is the
  // sacrifice figure, the figure the Carry On sale will
  // realize.
  test('The judgment reads the holdings at sacrifice prices', () {
    final MarketDataPack pack = const PackLoader().loadFromJsonString(
      File('assets/packs/starter-1926-h1.json').readAsStringSync(),
    );
    final GameEngine engine = _foundingEngine(pack);
    const GameDate opened = GameDate(year: 1926, month: 1, day: 2);
    final HouseState house = seedHouseState(
      openedOn: opened,
      headBrokerName: 'Elias Chen',
    );
    final MessageTrayState tray = seedMessageTray(openedOn: opened);
    final BankruptcyState record = BankruptcyState();

    bool judge() {
      settleHousePayroll(
        engine: engine,
        house: house,
        today: engine.clock.currentDate,
      );
      return evaluateBankruptcy(
        engine: engine,
        house: house,
        record: record,
        today: engine.clock.currentDate,
        tray: tray,
        firmSeed: 42,
      );
    }

    final OrderOutcome bought = engine.execute(
      const Order(
        side: OrderSide.buy,
        companyID: 'united-states-steel',
        shares: 10,
      ),
    );
    expect(bought, isA<OrderFilled>());
    engine.firmPortfolio.debitCash(engine.firmPortfolio.cashCents);
    // The owing stands at $1,280.00: above the holdings'
    // sacrifice realization and below their full standing
    // value, both read at the opening morning.
    final int fullValue = engine.firmPortfolio.marketValueCents(
      pack: pack,
      asOf: opened,
    );
    final int sacrificeValue = bankruptcyHoldingsRaisableCents(
      engine: engine,
      today: opened,
    );
    expect(sacrificeValue, lessThan(128000));
    expect(128000, lessThan(fullValue));
    expect(bankruptcySacrificeCents(fullValue), sacrificeValue);
    house.headBroker.salaryOwedCents = 128000;
    expect(judge(), isFalse);
    expect(record.owingWatchSince, opened);
    engine.step();
    expect(judge(), isTrue);
    final BankruptcyJudgment judgment = record.pendingJudgment!;
    const GameDate morning = GameDate(year: 1926, month: 1, day: 9);
    expect(judgment.judgedOn, morning);
    expect(
      judgment.holdingsValueCents,
      bankruptcyHoldingsRaisableCents(engine: engine, today: morning),
    );
    expect(
      judgment.holdingsValueCents,
      lessThan(
        engine.firmPortfolio.marketValueCents(pack: pack, asOf: morning),
      ),
    );
    expect(judgment.salaryOwedCents, 129000);
  });

  // Bankruptcy (Decision 105): the wage priority claim of one
  // broker — the salary owing of the last three months, read
  // as thirteen weekly paydays at the pay rule of the
  // judgment morning, plus the commission share standing,
  // the whole under the statute's cap of $600 in Era 1 — and
  // the payments the settlement makes of the claims, in
  // roster order, until the cash raised runs out.
  test('The wage priority pays the window and the cap, in '
      'roster order', () {
    const GameDate judgedOn = GameDate(year: 1926, month: 1, day: 2);
    expect(bankruptcyWagePriorityCapCents(judgedOn), 60000);
    final StaffBroker windowed = StaffBroker(
      brokerID: 'broker-a',
      name: 'Broker A',
      isHeadBroker: true,
      salaryOwedCents: 80000,
    );
    final StaffBroker capped = StaffBroker(
      brokerID: 'broker-b',
      name: 'Broker B',
      isHeadBroker: false,
      salaryOwedCents: 30000,
      shareOwedCents: 55000,
    );
    final StaffBroker plain = StaffBroker(
      brokerID: 'broker-c',
      name: 'Broker C',
      isHeadBroker: false,
      salaryOwedCents: 5000,
      shareOwedCents: 2000,
    );
    // The window binds the first: $800.00 of salary owing
    // reads as the thirteen weekly salaries of the last
    // three months, $130.00. The cap binds the second: the
    // window's $130.00 plus a $550.00 share stands at
    // $680.00 and reads as $600.00. Neither binds the third.
    expect(
      bankruptcyPriorityClaimCents(broker: windowed, judgedOn: judgedOn),
      13000,
    );
    expect(
      bankruptcyPriorityClaimCents(broker: capped, judgedOn: judgedOn),
      60000,
    );
    expect(
      bankruptcyPriorityClaimCents(broker: plain, judgedOn: judgedOn),
      7000,
    );
    final HouseState house = HouseState(
      openedOn: judgedOn,
      lastSettledOn: judgedOn,
      brokers: <StaffBroker>[windowed, capped, plain],
    );
    // Five hundred dollars raised pays the first claim
    // whole, the second in part, and the third not at all —
    // roster order, the game's own settlement order.
    final List<BankruptcyPriorityPayment> short = bankruptcyPriorityPayments(
      house: house,
      judgedOn: judgedOn,
      availableCents: 50000,
    );
    expect(short.map((BankruptcyPriorityPayment p) => p.paidCents), <int>[
      13000,
      37000,
      0,
    ]);
    // Two thousand dollars raised pays every claim whole.
    final List<BankruptcyPriorityPayment> full = bankruptcyPriorityPayments(
      house: house,
      judgedOn: judgedOn,
      availableCents: 200000,
    );
    expect(full.map((BankruptcyPriorityPayment p) => p.paidCents), <int>[
      13000,
      60000,
      7000,
    ]);
  });

  // Bankruptcy (Decision 8, Mockup 18, and the settled terms
  // of Decisions 102, 104, and 105): Carry On sells the
  // firm's own holdings at sacrifice prices — nine tenths of
  // the morning's standing prices, the realization the
  // judgment itself was read at — pays the head broker's
  // payroll owing first under the wage priority, the owing
  // of the last three months up to the statute's cap of
  // $600, discharges the rest, holds nothing back as a
  // reserve, takes the fixtures with the old rooms, and
  // drops every standing to the draft ceiling, the fall
  // dated in the account's own record. The event stands in
  // the firm's own record, and the road stands in the tray,
  // its memorandum stating the payment and the discharge.
  test('Carry On applies the settled terms exactly', () {
    final MarketDataPack pack = const PackLoader().loadFromJsonString(
      File('assets/packs/starter-1926-h1.json').readAsStringSync(),
    );
    final GameEngine engine = _foundingEngine(pack);
    const GameDate opened = GameDate(year: 1926, month: 1, day: 2);
    final ClientBookState book = ClientBookState(
      openedOn: opened,
      difficulty: 'standard',
      clients: <ClientAccountState>[
        ClientAccountState(
          clientID: 'henry-fjord',
          joinedOn: opened,
          standing: 52,
          cashCents: 500000,
        ),
      ],
      pooled: PooledBookState(
        clientCount: 20,
        combinedFundsCents: 600000,
        standing: 60,
      ),
    );
    final MessageTrayState tray = seedMessageTray(openedOn: opened);
    final HouseState house = seedHouseState(
      openedOn: opened,
      headBrokerName: 'Elias Chen',
    );
    final LineBanks memoBanks = LineBanks(<String, List<String>>{
      'memoLead': <String>['Memorandum —'],
      'memoSalutation': <String>['For the partners of the house:'],
      'memoClosing': <String>['Entered in the house book.'],
    });

    // The firm holds ten shares of Steel of its own, and a
    // Burroughs machine stands in the office.
    final OrderOutcome bought = engine.execute(
      const Order(
        side: OrderSide.buy,
        companyID: 'united-states-steel',
        shares: 10,
      ),
    );
    expect(bought, isA<OrderFilled>());
    expect(
      buyFixture(
        engine: engine,
        house: house,
        entry: fixtureCatalogEntry('burroughs-class-8')!,
        today: opened,
      ),
      FixturePurchaseOutcome.bought,
    );
    // The cash is drawn away entirely, two weeks turn, and
    // the judgment morning stands with the holdings alone
    // raisable against a payroll owing beyond their
    // sacrifice realization.
    engine.firmPortfolio.debitCash(engine.firmPortfolio.cashCents);
    engine.step();
    engine.step();
    final GameDate morning = engine.clock.currentDate;
    expect(morning, const GameDate(year: 1926, month: 1, day: 16));
    // The holdings read at their sacrifice realization — the
    // figure the judgment itself was read at (Decision 104).
    final int holdingsValue = bankruptcyHoldingsRaisableCents(
      engine: engine,
      today: morning,
    );
    final int salaryOwed = holdingsValue + 5000;
    house.headBroker.salaryOwedCents = salaryOwed;
    house.headBroker.shareOwedCents = 83;
    final BankruptcyState record = BankruptcyState();
    record.pendingJudgment = BankruptcyJudgment(
      judgedOn: morning,
      cashCents: 0,
      holdingsValueCents: holdingsValue,
      salaryOwedCents: salaryOwed,
      shareOwedCents: 83,
    );

    final BankruptcyEvent event = applyCarryOn(
      engine: engine,
      record: record,
      today: morning,
      book: book,
      house: house,
      tray: tray,
      banks: memoBanks,
      firmSeed: 42,
    );

    // The wage priority paid first (Decision 105): the head
    // broker's claim is the owing of the last three months —
    // thirteen weekly salaries at the Era 1 rate, $130.00 —
    // plus the commission share standing, $0.83, well under
    // the $600 cap: $130.83 is paid. The rest of the owing
    // stands beyond the window and is discharged, and the
    // firm opens with what remains of what the sale raised.
    // No reserve stands anywhere in the settlement
    // (Decision 102).
    const int expectedPaid = 13 * 1000 + 83;
    final int expectedDischarged = salaryOwed + 83 - expectedPaid;
    final int expectedKept = holdingsValue - expectedPaid;
    expect(engine.firmPortfolio.cashCents, expectedKept);
    expect(engine.firmPortfolio.positions, isEmpty);
    expect(house.totalOwedCents, 0);
    expect(house.fixtures, isEmpty);
    final ClientAccountState fjord = book.clients.single;
    expect(fjord.standing, 20);
    expect(fjord.history.last.text, kBankruptcyStandingLine);
    expect(fjord.history.last.date, morning);
    expect(book.pooled.standing, 20);
    expect(record.pendingJudgment, isNull);
    expect(record.hasStain, isTrue);
    expect(event.road, BankruptcyRoad.carryOn);
    expect(record.events.single, event);
    // The road stands in the tray as a house memorandum, and
    // the memorandum states the payment and the discharge
    // plainly.
    final TrayItem memo = tray.items.singleWhere(
      (TrayItem item) =>
          item.id == 'memo-bankruptcy-carry-on-${morning.serialDay}',
    );
    expect(memo.subject, 'The Firm Carries On');
    expect(memo.body, contains(formatCents(expectedPaid)));
    expect(memo.body, contains('was paid to the brokers first'));
    expect(memo.body, contains(formatCents(expectedDischarged)));
    expect(memo.body, contains('was discharged'));
    expect(memo.body, contains(formatCents(expectedKept)));
    // The firm's record round-trips through its canonical form.
    expect(
      BankruptcyState.fromJson(parseJson(record.encodeCanonical())),
      record,
    );
  });

  // Bankruptcy (Decision 8, Mockup 18): Begin Again closes
  // the old book into the dynasty's Legacy record and opens
  // the new book at the era's start — January 2, 1926, the
  // Standard opening posture, the same name and the same head
  // broker — with everything learned still learned, the old
  // book's files gone, and the retired session writing
  // nothing back.
  testWidgets('Begin Again closes the old book and opens the '
      'new one at the era start', (WidgetTester tester) async {
    final Directory documents = _tempSaveFolder(tester);
    final MarketDataPack pack = const PackLoader().loadFromJsonString(
      File('assets/packs/starter-1926-h1.json').readAsStringSync(),
    );
    final ClientRoster roster = parseClientRoster(
      File('assets/clients/era1-clients.json').readAsStringSync(),
    );
    final SaveServices services = SaveServices.inDirectory(documents);
    final GameEngine engine = _foundingEngine(pack);
    const String oldID = 'firm-test00000009';
    final FirmSession session = FirmSession(
      engine: engine,
      firmName: 'Test and Co.',
      firmID: oldID,
      services: services,
    );
    const GameDate opened = GameDate(year: 1926, month: 1, day: 2);
    session.clientBook = seedClientBook(
      roster: roster,
      difficulty: Difficulty.standard,
      openedOn: opened,
    );
    session.messageTray = seedMessageTray(openedOn: opened);
    session.house = seedHouseState(
      openedOn: opened,
      headBrokerName: 'Elias Chen',
    );
    final BankruptcyState record = BankruptcyState();
    session.bankruptcy = record;
    // Three weeks pass, and the judgment stands unchosen on
    // the third morning.
    engine.step();
    engine.step();
    engine.step();
    final GameDate closedOn = engine.clock.currentDate;
    record.pendingJudgment = BankruptcyJudgment(
      judgedOn: closedOn,
      cashCents: 0,
      holdingsValueCents: 0,
      salaryOwedCents: 200000,
      shareOwedCents: 0,
    );

    // The opening, the drain, and the restart run unawaited,
    // and the test settles until they land: a session's save
    // chain advances one step for each turn of the real event
    // loop followed by a pump, the standing discipline of
    // [_settleUntil], and an await inside one runAsync window
    // would wait on turns that never come.
    late BeginAgainOutcome outcome;
    bool restarted = false;
    unawaited(() async {
      await session.open();
      await session.saveNow();
      outcome = await beginAgainFromBankruptcy(
        oldSession: session,
        services: services,
      );
      restarted = true;
    }());
    await _settleUntilLong(tester, () => restarted);
    expect(outcome.legacyRecorded, isTrue);
    expect(outcome.oldBookRemoved, isTrue);
    expect(outcome.tourSettled, isTrue);

    // The dynasty's record carries the closing, in full.
    final File legacyFile = File(
      '${documents.path}/saves/${FirmSaveStore.legacyFolderName}'
      '/${FirmSaveStore.legacyRecordFileName}',
    );
    expect(legacyFile.existsSync(), isTrue);
    final LegacyRecord legacy = LegacyRecord.fromJson(
      parseJson(legacyFile.readAsStringSync()),
    );
    final LegacyEntry entry = legacy.entries.single;
    expect(entry.firmName, 'Test and Co.');
    expect(entry.headBrokerName, 'Elias Chen');
    expect(entry.difficulty, 'standard');
    expect(entry.openedOn, opened);
    expect(entry.closedOn, closedOn);
    expect(entry.road, BankruptcyRoad.beginAgain);
    expect(entry.restartedOn, opened);
    expect(outcome.entry, entry);

    // The old book's files are gone, every one.
    final String savesPath = '${documents.path}/saves';
    expect(File('$savesPath/$oldID.json').existsSync(), isFalse);
    expect(
      File(
        '$savesPath/${FirmSaveStore.clientBooksFolderName}'
        '/$oldID.json',
      ).existsSync(),
      isFalse,
    );
    expect(
      File(
        '$savesPath/${FirmSaveStore.messageTraysFolderName}'
        '/$oldID.json',
      ).existsSync(),
      isFalse,
    );
    expect(
      File(
        '$savesPath/${FirmSaveStore.houseStatesFolderName}'
        '/$oldID.json',
      ).existsSync(),
      isFalse,
    );
    expect(
      File(
        '$savesPath/${FirmSaveStore.bankruptcyStatesFolderName}'
        '/$oldID.json',
      ).existsSync(),
      isFalse,
    );

    // The new book stands at the era's start, at its
    // difficulty's opening posture, under the same name.
    final FirmSession fresh = outcome.session;
    expect(fresh.firmID, isNot(oldID));
    expect(fresh.firmName, 'Test and Co.');
    expect(fresh.engine.clock.currentDate, opened);
    expect(fresh.engine.firmPortfolio.cashCents, 1400000);
    expect(fresh.clientBook, isNotNull);
    expect(fresh.bankruptcy!.hasStain, isFalse);
    expect(fresh.bankruptcy!.pendingJudgment, isNull);
    // Its save stands in the book, alone.
    final GameSave? saved = _readOnlySavedFirm(documents);
    expect(saved, isNotNull);
    expect(saved!.firmID, fresh.firmID);
    // Everything learned stays learned: the new firm's tour
    // stands settled in the preferences.
    final Set<String> settled = await _settledTourFirmIDs(
      tester,
      documents,
      fresh.firmID,
    );
    expect(settled, contains(fresh.firmID));

    // The retired session writes nothing back: neither its
    // closing nor a late save lands a file for the closed
    // book.
    unawaited(session.close());
    unawaited(session.saveNow());
    await _pumpRealRounds(tester);
    expect(File('$savesPath/$oldID.json').existsSync(), isFalse);
    unawaited(fresh.close());
    await _pumpRealRounds(tester);
  });

  // Bankruptcy (Decision 8, Mockup 18): the office presents
  // the screen where a judgment stands as it opens — the
  // figures on the screen read from the judgment itself —
  // the judgment stands on the saved record before the
  // choice, and Carry On gives the firm back to its office
  // with the resolution standing on the record.
  testWidgets('The office presents the bankruptcy, and Carry '
      'On returns the firm to it', (WidgetTester tester) async {
    final Directory documents = _tempSaveFolder(tester);
    final MarketDataPack pack = const PackLoader().loadFromJsonString(
      File('assets/packs/starter-1926-h1.json').readAsStringSync(),
    );
    final ClientRoster roster = parseClientRoster(
      File('assets/clients/era1-clients.json').readAsStringSync(),
    );
    final SaveServices services = SaveServices.inDirectory(documents);
    final GameEngine engine = _foundingEngine(pack);
    const String firmID = 'firm-test00000010';
    final FirmSession session = FirmSession(
      engine: engine,
      firmName: 'Test and Co.',
      firmID: firmID,
      services: services,
    );
    const GameDate opened = GameDate(year: 1926, month: 1, day: 2);
    session.clientBook = seedClientBook(
      roster: roster,
      difficulty: Difficulty.standard,
      openedOn: opened,
    );
    session.messageTray = seedMessageTray(openedOn: opened);
    session.house = seedHouseState(
      openedOn: opened,
      headBrokerName: 'Elias Chen',
    );
    // Ten shares of Steel of the firm's own and no cash at
    // all, against a payroll owing beyond the holdings'
    // sacrifice realization: the judgment stands as the
    // office opens.
    final OrderOutcome bought = engine.execute(
      const Order(
        side: OrderSide.buy,
        companyID: 'united-states-steel',
        shares: 10,
      ),
    );
    expect(bought, isA<OrderFilled>());
    engine.firmPortfolio.debitCash(engine.firmPortfolio.cashCents);
    final int holdingsValue = bankruptcyHoldingsRaisableCents(
      engine: engine,
      today: opened,
    );
    final int salaryOwed = holdingsValue + 5000;
    session.house!.headBroker.salaryOwedCents = salaryOwed;
    final BankruptcyState record = BankruptcyState();
    record.pendingJudgment = BankruptcyJudgment(
      judgedOn: opened,
      cashCents: 0,
      holdingsValueCents: holdingsValue,
      salaryOwedCents: salaryOwed,
      shareOwedCents: 0,
    );
    session.bankruptcy = record;

    unawaited(session.open());
    await _settleUntilLong(tester, () => _readOnlySavedFirm(documents) != null);
    await tester.pumpWidget(MaterialApp(home: OfficePage(session: session)));
    await _settleUntilLong(
      tester,
      () => find.byType(BankruptcyPage).evaluate().isNotEmpty,
    );
    expect(find.byType(BankruptcyPage), findsOneWidget);
    final Finder page = find.byType(BankruptcyPage);
    expect(
      find.descendant(
        of: page,
        matching: find.text('The Firm Cannot Meet Its Obligations'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(of: page, matching: find.text('January 1926')),
      findsOneWidget,
    );
    // The screen's figures are the judgment's own: the owing
    // in the facts and in the Carry On terms, the shortfall
    // in the facts.
    expect(
      find.descendant(of: page, matching: find.text(formatCents(salaryOwed))),
      findsWidgets,
    );
    expect(
      find.descendant(of: page, matching: find.text(formatCents(5000))),
      findsWidgets,
    );
    // The judgment stands on the saved record before the
    // choice is made.
    expect(_bankruptcyStateOnDisk(documents)?.pendingJudgment, isNotNull);

    // Carry On: the screen gives the firm back to its office,
    // the wage priority paid first, the rest of the owing
    // discharged, and nothing held back.
    final Finder carryOn = find.descendant(
      of: page,
      matching: find.text('Carry On'),
    );
    await tester.ensureVisible(carryOn);
    await tester.pumpAndSettle();
    await tester.tap(carryOn);
    await _settleUntilLong(
      tester,
      () => find.byType(BankruptcyPage).evaluate().isEmpty,
    );
    expect(find.byType(BankruptcyPage), findsNothing);
    expect(find.byType(OfficePage), findsOneWidget);
    // What remains of what the sale raised, after the head
    // broker's wage priority claim: thirteen weekly salaries,
    // the owing of the last three months, under the cap.
    final int expectedKept = holdingsValue - 13 * 1000;
    expect(engine.firmPortfolio.cashCents, expectedKept);
    expect(engine.firmPortfolio.positions, isEmpty);
    expect(session.house!.totalOwedCents, 0);
    expect(record.pendingJudgment, isNull);
    // And the resolution stands on the saved record.
    await _settleUntilLong(
      tester,
      () => _bankruptcyStateOnDisk(documents)?.events.isNotEmpty ?? false,
    );
    expect(
      _bankruptcyStateOnDisk(documents)?.events.single.road,
      BankruptcyRoad.carryOn,
    );
    unawaited(session.close());
    await _pumpRealRounds(tester);
  });

  // Bankruptcy (Decision 8, Mockup 18): an Advance taken with
  // a judgment standing presents the screen instead of
  // stepping — the game stops at the choice, and no step
  // moves time past it.
  testWidgets('An Advance taken with a judgment standing '
      'presents the screen and moves no time', (WidgetTester tester) async {
    final Directory documents = _tempSaveFolder(tester);
    final MarketDataPack pack = const PackLoader().loadFromJsonString(
      File('assets/packs/starter-1926-h1.json').readAsStringSync(),
    );
    final ClientRoster roster = parseClientRoster(
      File('assets/clients/era1-clients.json').readAsStringSync(),
    );
    final SaveServices services = SaveServices.inDirectory(documents);
    final GameEngine engine = _foundingEngine(pack);
    const String firmID = 'firm-test00000011';
    final FirmSession session = FirmSession(
      engine: engine,
      firmName: 'Test and Co.',
      firmID: firmID,
      services: services,
    );
    const GameDate opened = GameDate(year: 1926, month: 1, day: 2);
    session.clientBook = seedClientBook(
      roster: roster,
      difficulty: Difficulty.standard,
      openedOn: opened,
    );
    session.messageTray = seedMessageTray(openedOn: opened);
    session.house = seedHouseState(
      openedOn: opened,
      headBrokerName: 'Elias Chen',
    );
    final BankruptcyState record = BankruptcyState();
    session.bankruptcy = record;

    unawaited(session.open());
    await _settleUntilLong(tester, () => _readOnlySavedFirm(documents) != null);
    await tester.pumpWidget(MaterialApp(home: OfficePage(session: session)));
    await tester.pumpAndSettle();
    expect(find.byType(BankruptcyPage), findsNothing);

    // The judgment lands while the office stands, and the
    // next Advance presents the screen: the clock does not
    // move.
    record.pendingJudgment = BankruptcyJudgment(
      judgedOn: opened,
      cashCents: 0,
      holdingsValueCents: 0,
      salaryOwedCents: 1000,
      shareOwedCents: 83,
    );
    await _tapOfficeAdvance(tester);
    await _settleUntilLong(
      tester,
      () => find.byType(BankruptcyPage).evaluate().isNotEmpty,
    );
    expect(find.byType(BankruptcyPage), findsOneWidget);
    expect(engine.clock.currentDate, opened);

    // The choice resolves it, and the office stands again.
    final Finder carryOn = find.descendant(
      of: find.byType(BankruptcyPage),
      matching: find.text('Carry On'),
    );
    await tester.ensureVisible(carryOn);
    await tester.pumpAndSettle();
    await tester.tap(carryOn);
    await _settleUntilLong(
      tester,
      () => find.byType(BankruptcyPage).evaluate().isEmpty,
    );
    expect(find.byType(BankruptcyPage), findsNothing);
    expect(find.byType(OfficePage), findsOneWidget);
    unawaited(session.close());
    await _pumpRealRounds(tester);
  });

  // Staffing (Decision 34, the staffing build): a broker
  // hired from the candidate pool joins the roster and the
  // payroll at the house pay, and the settlement pays him on
  // his own book — the accounts the player seats with him —
  // from the first payday after his hiring. The hiring takes
  // its house memorandum, and a person is hired once.
  test(
    'A hired broker joins the payroll and settles on his own book',
    () async {
      final Directory documents = Directory.systemTemp.createTempSync(
        'stocks-dynasty-staffing-',
      );
      addTearDown(() {
        if (documents.existsSync()) {
          documents.deleteSync(recursive: true);
        }
      });
      final MarketDataPack pack = const PackLoader().loadFromJsonString(
        File('assets/packs/starter-1926-h1.json').readAsStringSync(),
      );
      final GameEngine engine = _foundingEngine(pack);
      final SaveServices services = SaveServices.inDirectory(documents);
      final FirmSession session = FirmSession(
        engine: engine,
        firmName: 'Test and Co.',
        firmID: 'firm-test00000011',
        services: services,
      );
      const GameDate today = GameDate(year: 1926, month: 1, day: 2);
      final ClientAccountState fjord = ClientAccountState(
        clientID: 'henry-fjord',
        joinedOn: today,
        standing: 52,
        cashCents: 500000,
      );
      final ClientAccountState ruff = ClientAccountState(
        clientID: 'babe-ruff',
        joinedOn: today,
        standing: 55,
        cashCents: 500000,
      );
      final ClientBookState book = ClientBookState(
        openedOn: today,
        difficulty: 'standard',
        clients: <ClientAccountState>[fjord, ruff],
        pooled: PooledBookState(
          clientCount: 20,
          combinedFundsCents: 600000,
          standing: 60,
        ),
      );
      session.clientBook = book;
      final MessageTrayState tray = seedMessageTray(openedOn: today);
      session.messageTray = tray;
      final HouseState house = HouseState(
        openedOn: today,
        lastSettledOn: today,
        brokers: <StaffBroker>[
          StaffBroker(
            brokerID: kHeadBrokerID,
            name: 'Elias Chen',
            isHeadBroker: true,
          ),
        ],
      );
      session.house = house;
      final ClientRoster roster = parseClientRoster(
        File('assets/clients/era1-clients.json').readAsStringSync(),
      );
      final LineBanks banks = parseLineBanks(
        File('assets/text/era1-line-banks.json').readAsStringSync(),
      );

      // The board of the month stands at three, is the same
      // board asked twice, and offers no one already held.
      final BrokerCandidate candidate = staffCandidateFor('margaret-ellison')!;
      final List<BrokerCandidate> board = staffingBoard(
        firmSeed: engine.config.seed,
        date: today,
        house: house,
      );
      expect(board.length, kStaffingBoardSize);
      expect(
        staffingBoard(
          firmSeed: engine.config.seed,
          date: today,
          house: house,
        ).map((BrokerCandidate c) => c.id),
        board.map((BrokerCandidate c) => c.id),
      );

      // The hiring: the roster grows, the memorandum stands,
      // and the board no longer offers her.
      expect(
        hireBroker(
          house: house,
          candidate: candidate,
          today: today,
          tray: tray,
          banks: banks,
          firmSeed: engine.config.seed,
        ),
        BrokerHireOutcome.hired,
      );
      expect(house.brokers.length, 2);
      expect(house.brokerFor('margaret-ellison')?.name, 'Margaret Ellison');
      expect(
        tray.items.any(
          (TrayItem item) =>
              item.id == 'memo-hire-margaret-ellison' &&
              item.subject == 'A Broker Joins the Firm',
        ),
        isTrue,
      );
      expect(
        staffingBoard(
          firmSeed: engine.config.seed,
          date: today,
          house: house,
        ).any((BrokerCandidate c) => c.id == 'margaret-ellison'),
        isFalse,
      );
      expect(
        hireBroker(
          house: house,
          candidate: candidate,
          today: today,
          tray: tray,
          banks: banks,
          firmSeed: engine.config.seed,
        ),
        BrokerHireOutcome.alreadyOnStaff,
      );
      expect(house.brokers.length, 2);

      // The seating: Ruff's account moves to the hire's book;
      // Fjord's, seated with the head broker by name, keeps the
      // standing null the old books read.
      assignAccountToBroker(ruff, 'margaret-ellison');
      expect(ruff.brokerID, 'margaret-ellison');
      assignAccountToBroker(fjord, kHeadBrokerID);
      expect(fjord.brokerID, isNull);

      // Each client buys ten shares of Steel by letter: the
      // same 250-cent commission, tallied to its own book.
      for (final String clientID in <String>['henry-fjord', 'babe-ruff']) {
        final PreparedTicket ticket = PreparedTicket(
          id: 'ticket-$clientID-staffing',
          clientID: clientID,
          companyID: 'united-states-steel',
          shares: 10,
          createdOn: today,
          sourceItemID: '$clientID-staffing',
        );
        tray.preparations.add(ticket);
        final ClientTicketResult result = completePreparedTicket(
          engine: engine,
          book: book,
          tray: tray,
          roster: roster,
          ticket: ticket,
          today: today,
          house: house,
        );
        expect(result.completed, isTrue);
      }
      expect(house.brokerFor(kHeadBrokerID)?.periodCommissionCents, 250);
      expect(house.brokerFor('margaret-ellison')?.periodCommissionCents, 250);

      // The week turns, and the settlement pays each broker the
      // salary and a third of his own book's commissions.
      engine.step();
      final PayrollRecord? record = settleHousePayroll(
        engine: engine,
        house: house,
        today: engine.clock.currentDate,
      );
      expect(record, isNotNull);
      expect(record!.lines.length, 2);
      for (final PayrollLine line in record.lines) {
        expect(line.salaryPaidCents, 1000);
        expect(line.sharePaidCents, 83);
        expect(line.owedCents, 0);
      }
      expect(engine.firmPortfolio.cashCents, 1400000 + 500 - 2166);
      expect(house.brokerFor('margaret-ellison')?.periodCommissionCents, 0);

      // The household and the book round-trip through their
      // canonical forms, the seating standing in both.
      expect(HouseState.fromJson(parseJson(house.encodeCanonical())), house);
      final ClientBookState restoredBook = ClientBookState.fromJson(
        parseJson(book.encodeCanonical()),
      );
      expect(restoredBook, book);
      expect(
        restoredBook.accountFor('babe-ruff')?.brokerID,
        'margaret-ellison',
      );
    },
  );

  // Staffing (Decision 34): the monthly capacity judgment —
  // a broker over his key capacity serves his book strained
  // (the conduct law's neglect, in the account's own
  // history), the pooled book over the staff's capacity
  // drifts and takes the neglect on its standing, and the
  // pooled book under its capacity grows at the roster
  // seeds' own rate. The judgment seats its first month
  // silently, and the household and book forms written
  // before it read with their standing defaults.
  test(
    'Capacity judges the books monthly: strain, drift, and growth',
    () async {
      final ClientRoster roster = parseClientRoster(
        File('assets/clients/era1-clients.json').readAsStringSync(),
      );
      final LineBanks banks = parseLineBanks(
        File('assets/text/era1-line-banks.json').readAsStringSync(),
      );
      const GameDate opened = GameDate(year: 1926, month: 1, day: 2);
      const List<String> clientIDs = <String>[
        'babe-ruff',
        'clara-bowtie',
        'henry-fjord',
        'louie-strongarm',
        'josie-bacon',
        'charlie-chaplain',
        'scott-fitzgarland',
      ];
      final ClientBookState book = ClientBookState(
        openedOn: opened,
        difficulty: 'standard',
        clients: <ClientAccountState>[
          for (final String id in clientIDs)
            ClientAccountState(
              clientID: id,
              joinedOn: opened,
              standing: 60,
              cashCents: 100000,
            ),
        ],
        pooled: PooledBookState(
          clientCount: 20,
          combinedFundsCents: 600000,
          standing: 60,
        ),
      );
      final HouseState house = HouseState(
        openedOn: opened,
        lastSettledOn: opened,
        brokers: <StaffBroker>[
          StaffBroker(
            brokerID: kHeadBrokerID,
            name: 'Elias Chen',
            isHeadBroker: true,
          ),
        ],
      );
      final MessageTrayState tray = seedMessageTray(openedOn: opened);

      // The first sight seats the month silently: nothing is
      // judged, and a second call in the month moves nothing.
      expect(
        reconcileStaffing(
          house: house,
          book: book,
          roster: roster,
          today: opened,
          tray: tray,
          banks: banks,
          firmSeed: 42,
        ),
        isTrue,
      );
      expect(house.lastCapacityMonthKey, '1926-01');
      expect(book.pooled.clientCount, 20);
      for (final ClientAccountState account in book.clients) {
        expect(account.standing, 60);
      }
      expect(
        reconcileStaffing(
          house: house,
          book: book,
          roster: roster,
          today: const GameDate(year: 1926, month: 1, day: 20),
          tray: tray,
          banks: banks,
          firmSeed: 42,
        ),
        isFalse,
      );

      // A hire joins, and one account is seated with her: the
      // head broker's book stands at six — over his capacity of
      // five — and hers at one, well within it.
      hireBroker(
        house: house,
        candidate: staffCandidateFor('rosa-delgado')!,
        today: opened,
        tray: tray,
        banks: banks,
        firmSeed: 42,
      );
      assignAccountToBroker(book.accountFor('babe-ruff')!, 'rosa-delgado');
      expect(keyLoadForBroker(book, kHeadBrokerID), 6);
      expect(keyLoadForBroker(book, 'rosa-delgado'), 1);

      // February judges: the strained book's six clients each
      // lose standing with the strain line in their history;
      // the hire's one client stands untouched; and the pooled
      // book grows by two into the room two brokers make.
      expect(
        reconcileStaffing(
          house: house,
          book: book,
          roster: roster,
          today: const GameDate(year: 1926, month: 2, day: 2),
          tray: tray,
          banks: banks,
          firmSeed: 42,
        ),
        isTrue,
      );
      for (final ClientAccountState account in book.clients) {
        if (account.clientID == 'babe-ruff') {
          expect(account.standing, 60);
          expect(account.history, isEmpty);
        } else {
          expect(account.standing, lessThan(60));
          expect(account.history.last.text, kCapacityStrainLine);
        }
      }
      expect(book.pooled.clientCount, 22);
      expect(book.pooled.combinedFundsCents, 660000);

      // The pooled book seated with the hire stands in her
      // book; the pooled book's own naming round-trips, and a
      // book written without it reads the head broker's book.
      assignPooledBookToBroker(book, 'rosa-delgado');
      expect(brokerIDOfPooled(book.pooled), 'rosa-delgado');
      final Map<String, Object?> bookJson =
          parseJson(book.encodeCanonical()) as Map<String, Object?>;
      (bookJson['pooled'] as Map<String, Object?>).remove('brokerID');
      final ClientBookState oldBook = ClientBookState.fromJson(bookJson);
      expect(oldBook.pooled.brokerID, isNull);
      expect(brokerIDOfPooled(oldBook.pooled), kHeadBrokerID);
      assignPooledBookToBroker(book, kHeadBrokerID);
      expect(book.pooled.brokerID, isNull);

      // A pooled book over the staff's capacity drifts: two
      // brokers serve sixty, so sixty-two stands over — two
      // drift away at the seeds' own rate, the standing takes
      // the neglect whole, and the tray carries the warning.
      book.pooled.clientCount = 62;
      book.pooled.combinedFundsCents = 62 * kPooledFundsPerClientCents;
      final int standingBefore = book.pooled.standing;
      expect(
        reconcileStaffing(
          house: house,
          book: book,
          roster: roster,
          today: const GameDate(year: 1926, month: 3, day: 2),
          tray: tray,
          banks: banks,
          firmSeed: 42,
        ),
        isTrue,
      );
      expect(book.pooled.clientCount, 60);
      expect(book.pooled.combinedFundsCents, 60 * kPooledFundsPerClientCents);
      expect(
        book.pooled.standing,
        standingBefore + ClientConduct.neglect.baseMovement,
      );
      expect(
        tray.items.any(
          (TrayItem item) =>
              item.id == 'memo-pooled-drift-1926-03' &&
              item.subject == 'Clients Drift Away',
        ),
        isTrue,
      );

      // A household written before the judgment existed reads
      // with no month seated, and seats at its standing month.
      final Map<String, Object?> houseJson =
          parseJson(house.encodeCanonical()) as Map<String, Object?>;
      houseJson.remove('lastCapacityMonthKey');
      final HouseState oldHouse = HouseState.fromJson(houseJson);
      expect(oldHouse.lastCapacityMonthKey, isNull);
      expect(oldHouse.brokers, house.brokers);
    },
  );

  // Staffing (Decision 34, Mockup 5): the Your Firm page —
  // a founded firm hires from the board the month deals, the
  // roster and the capacity figures follow the hiring, a
  // client is seated in the hire's book from the page, and
  // the house file on disk carries the hire.
  testWidgets('Your Firm hires from the board and seats the books', (
    WidgetTester tester,
  ) async {
    final Directory documents = _tempSaveFolder(tester);
    await tester.pumpWidget(const StocksDynastyApp());
    await tester.pumpAndSettle();
    await _foundAndOpenOffice(tester);

    // The office carries the firm's door: in the room's form
    // (Mockup 20) the staff board's name is Staffing.
    final Finder office = find.byType(OfficePage);
    expect(
      find.descendant(of: office, matching: find.text('Staffing')),
      findsOneWidget,
    );
    await tester.ensureVisible(find.text('Staffing'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Staffing'));
    await tester.pumpAndSettle();
    expect(find.byType(StaffingPage), findsOneWidget);

    // The founded firm stands as drawn: one broker, the
    // capacity read against him, the board standing.
    expect(find.text('Brokers on Staff'), findsOneWidget);
    expect(find.text('Brokers Looking for a Place'), findsOneWidget);
    expect(find.text('Client Capacity'), findsOneWidget);
    expect(find.text('Key Clients: 3 of 5 served'), findsOneWidget);
    expect(find.text('Pooled Clients: 20 of 30 served'), findsOneWidget);
    expect(find.text('Hire'), findsNWidgets(kStaffingBoardSize));

    // The hiring: the first name on the board joins, the
    // notice states it, and the capacity follows the roster.
    await tester.ensureVisible(find.text('Hire').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Hire').first);
    await tester.pumpAndSettle();
    await _settleUntilLong(
      tester,
      () => (_houseStateOnDisk(documents)?.brokers.length ?? 0) == 2,
    );
    final HouseState house = _houseStateOnDisk(documents)!;
    final StaffBroker hire = house.brokers.last;
    expect(hire.isHeadBroker, isFalse);
    expect(find.text('${hire.name} joined the firm.'), findsOneWidget);
    expect(find.text('Pooled Clients: 20 of 60 served'), findsOneWidget);
    expect(find.text('Hire'), findsNWidgets(kStaffingBoardSize));

    // The seating: the first book's move plaque seats its
    // client with the hire, and the book on disk follows.
    await tester.ensureVisible(find.text('Move to ${hire.name}').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Move to ${hire.name}').first);
    await tester.pumpAndSettle();
    await _settleUntilLong(
      tester,
      () =>
          _clientBookStateOnDisk(documents)?.clients.any(
            (ClientAccountState account) => account.brokerID == hire.brokerID,
          ) ??
          false,
    );
    final ClientBookState book = _clientBookStateOnDisk(documents)!;
    expect(
      book.clients
          .where(
            (ClientAccountState account) => account.brokerID == hire.brokerID,
          )
          .length,
      1,
    );
  });

  // The inner circle (Decisions 84 to 90, the inner circle
  // build): the introduction routes read the morning's real
  // state — a bridge stands only at the ruled standing, the
  // standing-alone road is barred by a bankruptcy stain at any
  // figure, a market road stands on the firm's own holdings,
  // and a man whose span has not opened is not meetable at
  // all.
  test('The circle introduction reads its routes from real state', () {
    final ClientRoster roster = parseClientRoster(
      File('assets/clients/era1-clients.json').readAsStringSync(),
    );
    final CircleRoster circleRoster = parseCircleRoster(
      File('assets/clients/era1-circle.json').readAsStringSync(),
    );
    const GameDate opened = GameDate(year: 1926, month: 1, day: 2);
    ClientBookState bookWith(int rogersonStanding) {
      return ClientBookState(
        openedOn: opened,
        difficulty: 'standard',
        clients: <ClientAccountState>[
          ClientAccountState(
            clientID: 'will-rogerson',
            joinedOn: opened,
            standing: rogersonStanding,
            cashCents: 100000,
          ),
        ],
        pooled: PooledBookState(
          clientCount: 20,
          combinedFundsCents: 600000,
          standing: 60,
        ),
      );
    }

    final InnerCircleState circle = seedInnerCircle(openedOn: opened);
    final CircleInvestor barook = circleRoster.forInvestor('bernard-barook')!;
    const CircleFacts poor = CircleFacts(
      netWorthCents: 0,
      seasonsSurvived: 0,
      hasStain: false,
      firmCompanyIDs: <String>{},
    );
    // Rogerson at 55: the bridge is short of the ruled 60, and
    // no other road stands — Barook is not meetable.
    expect(
      introductionStatus(
        investor: barook,
        circle: circle,
        book: bookWith(55),
        clientRoster: roster,
        circleRoster: circleRoster,
        facts: poor,
      ).meetable,
      isFalse,
    );
    // Rogerson at 75: the bridge carries the introduction.
    final IntroductionStatus bridged = introductionStatus(
      investor: barook,
      circle: circle,
      book: bookWith(75),
      clientRoster: roster,
      circleRoster: circleRoster,
      facts: poor,
    );
    expect(bridged.meetable, isTrue);
    expect(bridged.bridgeClient?.id, 'will-rogerson');

    // Kenneday by standing alone: the figures stand ready, and
    // a stain bars the road at any figure.
    final CircleInvestor kenneday = circleRoster.forInvestor('joe-kenneday')!;
    const CircleFacts rich = CircleFacts(
      netWorthCents: 99999999,
      seasonsSurvived: 9,
      hasStain: false,
      firmCompanyIDs: <String>{},
    );
    expect(
      introductionStatus(
        investor: kenneday,
        circle: circle,
        book: bookWith(0),
        clientRoster: roster,
        circleRoster: circleRoster,
        facts: rich,
      ).standingReady,
      isTrue,
    );
    const CircleFacts stained = CircleFacts(
      netWorthCents: 99999999,
      seasonsSurvived: 9,
      hasStain: true,
      firmCompanyIDs: <String>{},
    );
    final IntroductionStatus barred = introductionStatus(
      investor: kenneday,
      circle: circle,
      book: bookWith(0),
      clientRoster: roster,
      circleRoster: circleRoster,
      facts: stained,
    );
    expect(barred.standingReady, isFalse);
    expect(barred.meetable, isFalse);

    // Meenan before his rise: the span itself is shut, whatever
    // the routes say; in his span, the Radio road stands on the
    // firm's own holdings.
    final CircleInvestor meenan = circleRoster.forInvestor('mickey-meenan')!;
    expect(
      meenan.spanOpenOn(const GameDate(year: 1928, month: 2, day: 1)),
      isFalse,
    );
    expect(
      meenan.spanOpenOn(const GameDate(year: 1928, month: 3, day: 1)),
      isTrue,
    );
    const CircleFacts radioHeld = CircleFacts(
      netWorthCents: 0,
      seasonsSurvived: 0,
      hasStain: false,
      firmCompanyIDs: <String>{'radio-corporation-of-america'},
    );
    expect(
      introductionStatus(
        investor: meenan,
        circle: circle,
        book: bookWith(0),
        clientRoster: roster,
        circleRoster: circleRoster,
        facts: radioHeld,
      ).meetable,
      isTrue,
    );
    // Durand on the automobile road.
    final CircleInvestor durand = circleRoster.forInvestor('billy-durand')!;
    const CircleFacts autosHeld = CircleFacts(
      netWorthCents: 0,
      seasonsSurvived: 0,
      hasStain: false,
      firmCompanyIDs: <String>{'general-motors'},
    );
    expect(
      introductionStatus(
        investor: durand,
        circle: circle,
        book: bookWith(0),
        clientRoster: roster,
        circleRoster: circleRoster,
        facts: autosHeld,
      ).marketReady,
      isTrue,
    );
  });

  // The regard law (Decisions 86 and 94): the conduct law's
  // drivers, tempered by temperament and halved again for the
  // circle — a slow man's attention lands one point, a measured
  // man's execution three, a quick man's neglect two, and a
  // sub-point movement still lands one point in its direction.
  // A crossing is noted in the circle's own words.
  test('Regard moves as ruled: tempered twice, crossings noted', () {
    final CircleRoster circleRoster = parseCircleRoster(
      File('assets/clients/era1-circle.json').readAsStringSync(),
    );
    const GameDate day = GameDate(year: 1926, month: 5, day: 4);
    CircleMemberState memberFor(String id, int standing) {
      return CircleMemberState(
        investorID: id,
        metOn: day,
        account: ClientAccountState(
          clientID: id,
          joinedOn: day,
          standing: standing,
          cashCents: 100000,
        ),
      );
    }

    final CircleMemberState barook = memberFor('bernard-barook', 45);
    applyCircleRegard(
      member: barook,
      investor: circleRoster.forInvestor('bernard-barook')!,
      driver: ClientConduct.attention,
      date: day,
      line: 'Attention.',
    );
    expect(barook.account.standing, 46);

    final CircleMemberState livermoor = memberFor('jesse-livermoor', 45);
    applyCircleRegard(
      member: livermoor,
      investor: circleRoster.forInvestor('jesse-livermoor')!,
      driver: ClientConduct.execution,
      date: day,
      line: 'Execution.',
    );
    expect(livermoor.account.standing, 48);

    final CircleMemberState durand = memberFor('billy-durand', 45);
    applyCircleRegard(
      member: durand,
      investor: circleRoster.forInvestor('billy-durand')!,
      driver: ClientConduct.neglect,
      date: day,
      line: 'Neglect.',
    );
    expect(durand.account.standing, 43);

    // A slow man's neglect tempers to nothing at the halving,
    // and the book's own rule lands it as one point down.
    final CircleMemberState cotton = memberFor('art-cotton', 45);
    applyCircleRegard(
      member: cotton,
      investor: circleRoster.forInvestor('art-cotton')!,
      driver: ClientConduct.neglect,
      date: day,
      line: 'Neglect.',
    );
    expect(cotton.account.standing, 44);

    // The crossing into A Confidant is noted in his history.
    final CircleMemberState climber = memberFor('jesse-livermoor', 69);
    applyCircleRegard(
      member: climber,
      investor: circleRoster.forInvestor('jesse-livermoor')!,
      driver: ClientConduct.attention,
      date: day,
      line: 'Attention.',
    );
    expect(climber.account.standing, 71);
    expect(circleRegardWord(climber.account.standing), 'A Confidant');
    expect(
      climber.account.history.last.text,
      'His regard for the firm rose to A Confidant.',
    );
  });

  // The circle in play (Decisions 85 to 88 and 94): a meeting
  // seats the account at the band's purse and the seated
  // regard; the months of kept capacity climb the regard to A
  // Confidant; counsel followed works the order against his
  // account, marks the lot urged on his counsel, and pays the
  // commission into firm cash; the urged settlement judges the
  // lot at its sale; and counsel ignored lapses at its expiry
  // with the neglect landing.
  test('The circle in play: meeting, climb, counsel, urging, lapse', () async {
    final ClientRoster roster = parseClientRoster(
      File('assets/clients/era1-clients.json').readAsStringSync(),
    );
    final CircleRoster circleRoster = parseCircleRoster(
      File('assets/clients/era1-circle.json').readAsStringSync(),
    );
    final LineBanks banks = parseLineBanks(
      File('assets/text/era1-line-banks.json').readAsStringSync(),
    );
    final MarketDataPack pack = const PackLoader().loadFromJsonString(
      File('assets/packs/starter-1926-h1.json').readAsStringSync(),
    );
    final GameEngine engine = _foundingEngine(pack);
    const GameDate opened = GameDate(year: 1926, month: 1, day: 2);
    final ClientBookState book = ClientBookState(
      openedOn: opened,
      difficulty: 'standard',
      clients: <ClientAccountState>[],
      pooled: PooledBookState(
        clientCount: 20,
        combinedFundsCents: 600000,
        standing: 60,
      ),
    );
    final MessageTrayState tray = seedMessageTray(openedOn: opened);
    final InnerCircleState circle = seedInnerCircle(openedOn: opened);
    final CircleInvestor durand = circleRoster.forInvestor('billy-durand')!;

    bool reconcile(GameDate today) {
      return reconcileInnerCircle(
        circle: circle,
        circleRoster: circleRoster,
        book: book,
        clientRoster: roster,
        tray: tray,
        banks: banks,
        engine: engine,
        house: null,
        bankruptcy: null,
        today: today,
      );
    }

    // The meeting: seated at the firm-shaping purse, the
    // seated regard, and the meeting's attention on top of it
    // (a quick man's +4, tempered and halved: +3).
    acceptCircleMeeting(
      circle: circle,
      investor: durand,
      today: opened,
      tray: tray,
      banks: banks,
      firmSeed: 42,
      firmName: 'Test and Co.',
    );
    final CircleMemberState member = circle.memberFor('billy-durand')!;
    expect(member.account.cashCents, kCircleSeatCashFirmShapingCents);
    expect(member.account.standing, kCircleRegardSeated + 3);
    expect(
      tray.items.any(
        (TrayItem item) => item.id == 'memo-circle-met-billy-durand',
      ),
      isTrue,
    );

    // The months climb: February seats the month silently,
    // and each judged month of kept capacity lands a quick
    // man's attention (+3) until the regard stands at A
    // Confidant.
    reconcile(const GameDate(year: 1926, month: 2, day: 2));
    for (int month = 3; month <= 11; month++) {
      reconcile(GameDate(year: 1926, month: month, day: 2));
    }
    expect(
      member.account.standing,
      greaterThanOrEqualTo(kCircleRegardConfidant),
    );
    expect(circleRegardWord(member.account.standing), 'A Confidant');

    // The engine's own clock is brought to the counsel's
    // morning, as it stands in play: a working prices at the
    // engine's morning, and Chrysler carries no price the
    // house could have known in January.
    engine.setGranularity(StepGranularity.weekly);
    while (engine.clock.currentDate.compareTo(
          const GameDate(year: 1926, month: 11, day: 2),
        ) <
        0) {
      engine.step();
    }

    // Counsel: standing open (his volunteered word, or dealt
    // at the ask), and following it works the order.
    CounselOffer? offer = member.standingOffer;
    if (offer == null) {
      offer = makeCounsel(
        investor: durand,
        member: member,
        ask: CounselAsk.market,
        banks: banks,
        firmSeed: 42,
        pack: pack,
        today: const GameDate(year: 1926, month: 11, day: 2),
        firmPortfolio: engine.firmPortfolio,
      );
      expect(offer, isNotNull);
      member.counsels.add(offer!);
    }
    final CounselOffer standing = offer;
    final int firmCashBefore = engine.firmPortfolio.cashCents;
    final int hisCashBefore = member.account.cashCents;
    final CounselFollowResult followed = followCounsel(
      engine: engine,
      member: member,
      investor: durand,
      offer: standing,
      today: const GameDate(year: 1926, month: 11, day: 2),
    );
    expect(followed.outcome, CounselFollowOutcome.worked);
    expect(standing.followedOn, const GameDate(year: 1926, month: 11, day: 2));
    final ClientHolding holding = member.account.holdings[standing.companyID]!;
    expect(holding.shares, standing.shares);
    expect(holding.urgedShares, standing.shares);
    expect(holding.urgedCostCents, followed.fill!.tradeValueCents);
    expect(member.account.cashCents, lessThan(hisCashBefore));
    expect(
      engine.firmPortfolio.cashCents,
      firmCashBefore + followed.fill!.commissionCents,
    );
    expect(
      member.account.history.last.text,
      contains('on the counsel of Billy Durand'),
    );

    // The urged settlement judges the lot at its sale: a gain
    // lands the urged gain's regard, and the urged record
    // closes.
    final int regardBeforeSale = member.account.standing;
    final UrgedSettlement? settlement = settleCircleUrgedSale(
      member: member,
      investor: durand,
      companyID: standing.companyID,
      companyName: standing.companyName,
      soldShares: standing.shares,
      proceedsCents: holding.urgedCostCents + 10000,
      today: const GameDate(year: 1926, month: 11, day: 9),
    );
    expect(settlement, isNotNull);
    expect(settlement!.driver, ClientConduct.urgedGain);
    expect(settlement.gainCents, 10000);
    expect(member.account.standing, regardBeforeSale + 3);
    expect(member.account.holdings[standing.companyID]!.urgedShares, 0);

    // Counsel ignored: a fresh counsel lapses at its expiry
    // morning, in the same month so no monthly judgment rides
    // with it, and the neglect lands (a quick man's -2).
    final CounselOffer second = makeCounsel(
      investor: durand,
      member: member,
      ask: CounselAsk.company,
      banks: banks,
      firmSeed: 42,
      pack: pack,
      today: const GameDate(year: 1926, month: 11, day: 2),
      firmPortfolio: engine.firmPortfolio,
      companyID: 'general-motors',
    )!;
    member.counsels.add(second);
    final int regardBeforeLapse = member.account.standing;
    reconcile(second.expiresOn);
    expect(second.ignoredOn, second.expiresOn);
    expect(member.account.standing, regardBeforeLapse - 2);
  });

  // Meenan inverted (the People Rulings of Dec 8, 2026): his
  // record states the contrary plainly, he alone of the six
  // carries it, and following his counsel heeds the warning —
  // no ticket, no lot marked, no money moved — with the
  // attention landing for a warning heeded.
  test('Meenan counsel runs contrary, and heeding moves no money', () {
    final CircleRoster circleRoster = parseCircleRoster(
      File('assets/clients/era1-circle.json').readAsStringSync(),
    );
    final LineBanks banks = parseLineBanks(
      File('assets/text/era1-line-banks.json').readAsStringSync(),
    );
    final MarketDataPack pack = const PackLoader().loadFromJsonString(
      File('assets/packs/starter-1926-h1.json').readAsStringSync(),
    );
    final GameEngine engine = _foundingEngine(pack);
    final CircleInvestor meenan = circleRoster.forInvestor('mickey-meenan')!;
    expect(meenan.counselInverted, isTrue);
    expect(meenan.contraryNote, isNotNull);
    expect(meenan.contraryNote, contains('runs contrary'));
    for (final CircleInvestor investor in circleRoster.investors) {
      if (investor.id != 'mickey-meenan') {
        expect(investor.counselInverted, isFalse, reason: investor.id);
      }
    }
    const GameDate day = GameDate(year: 1928, month: 4, day: 2);
    final CircleMemberState member = CircleMemberState(
      investorID: 'mickey-meenan',
      metOn: day,
      account: ClientAccountState(
        clientID: 'mickey-meenan',
        joinedOn: day,
        standing: 80,
        cashCents: kCircleSeatCashFirmShapingCents,
      ),
    );
    final CounselOffer offer = makeCounsel(
      investor: meenan,
      member: member,
      ask: CounselAsk.market,
      banks: banks,
      firmSeed: 42,
      pack: pack,
      today: day,
      firmPortfolio: engine.firmPortfolio,
    )!;
    member.counsels.add(offer);
    final CounselFollowResult result = followCounsel(
      engine: engine,
      member: member,
      investor: meenan,
      offer: offer,
      today: day,
    );
    expect(result.outcome, CounselFollowOutcome.heeded);
    expect(offer.followedOn, day);
    expect(member.account.cashCents, kCircleSeatCashFirmShapingCents);
    expect(member.account.holdings, isEmpty);
    expect(member.account.standing, 83);
    expect(member.account.history.last.text, contains('stood away'));
  });

  // The historical exits (Decision 90): Livermoor's account
  // closes on the record's day, Kenneday's on the first
  // morning after the record's month, the tray carries both
  // under their kinds' subjects, and the regard each carried
  // away stands as the warmth the next era reads.
  test('The circle exits land on the record dates', () {
    final ClientRoster roster = parseClientRoster(
      File('assets/clients/era1-clients.json').readAsStringSync(),
    );
    final CircleRoster circleRoster = parseCircleRoster(
      File('assets/clients/era1-circle.json').readAsStringSync(),
    );
    final LineBanks banks = parseLineBanks(
      File('assets/text/era1-line-banks.json').readAsStringSync(),
    );
    final MarketDataPack pack = const PackLoader().loadFromJsonString(
      File('assets/packs/starter-1926-h1.json').readAsStringSync(),
    );
    final GameEngine engine = _foundingEngine(pack);
    const GameDate seated = GameDate(year: 1933, month: 6, day: 1);
    final ClientBookState book = ClientBookState(
      openedOn: seated,
      difficulty: 'standard',
      clients: <ClientAccountState>[],
      pooled: PooledBookState(
        clientCount: 20,
        combinedFundsCents: 600000,
        standing: 60,
      ),
    );
    final MessageTrayState tray = seedMessageTray(openedOn: seated);
    final InnerCircleState circle = seedInnerCircle(openedOn: seated);
    CircleMemberState seat(String id, int standing) {
      final CircleMemberState member = CircleMemberState(
        investorID: id,
        metOn: seated,
        account: ClientAccountState(
          clientID: id,
          joinedOn: seated,
          standing: standing,
          cashCents: 100000,
        ),
      );
      circle.members.add(member);
      return member;
    }

    final CircleMemberState livermoor = seat('jesse-livermoor', 55);
    final CircleMemberState kenneday = seat('joe-kenneday', 60);
    bool reconcile(GameDate today) {
      return reconcileInnerCircle(
        circle: circle,
        circleRoster: circleRoster,
        book: book,
        clientRoster: roster,
        tray: tray,
        banks: banks,
        engine: engine,
        house: null,
        bankruptcy: null,
        today: today,
      );
    }

    reconcile(const GameDate(year: 1934, month: 3, day: 6));
    expect(livermoor.account.isClosed, isFalse);
    reconcile(const GameDate(year: 1934, month: 3, day: 7));
    expect(
      livermoor.account.closedOn,
      const GameDate(year: 1934, month: 3, day: 7),
    );
    expect(kenneday.account.isClosed, isFalse);
    reconcile(const GameDate(year: 1934, month: 8, day: 1));
    expect(
      kenneday.account.closedOn,
      const GameDate(year: 1934, month: 8, day: 1),
    );
    expect(
      tray.items.any(
        (TrayItem item) =>
            item.id == 'memo-circle-exit-jesse-livermoor' &&
            item.subject == 'A Fall in the Circle',
      ),
      isTrue,
    );
    expect(
      tray.items.any(
        (TrayItem item) =>
            item.id == 'memo-circle-exit-joe-kenneday' &&
            item.subject == 'A Chair in Washington',
      ),
      isTrue,
    );
    expect(circle.warmthCarried, 60);
  });

  // Persistence (the one save chain): a circle mid-play —
  // a member with a followed and a standing counsel, an
  // introduction stamped, a withdrawal standing — writes
  // through the session's chain and reads back whole through
  // the store; a firm with no circle file reads as the
  // restore's fresh-seat case; and a circle written before a
  // field existed reads it at its standing default.
  test('The circle saves and restores mid-play through the chain', () async {
    final Directory documents = Directory.systemTemp.createTempSync(
      'stocks-dynasty-circle-',
    );
    addTearDown(() {
      if (documents.existsSync()) {
        documents.deleteSync(recursive: true);
      }
    });
    final MarketDataPack pack = const PackLoader().loadFromJsonString(
      File('assets/packs/starter-1926-h1.json').readAsStringSync(),
    );
    final GameEngine engine = _foundingEngine(pack);
    final SaveServices services = SaveServices.inDirectory(documents);
    final FirmSession session = FirmSession(
      engine: engine,
      firmName: 'Test and Co.',
      firmID: 'firm-test00000007',
      services: services,
    );
    const GameDate today = GameDate(year: 1926, month: 6, day: 2);
    final InnerCircleState circle = seedInnerCircle(
      openedOn: const GameDate(year: 1926, month: 1, day: 2),
    );
    circle.members.add(
      CircleMemberState(
        investorID: 'billy-durand',
        metOn: const GameDate(year: 1926, month: 2, day: 2),
        account: ClientAccountState(
          clientID: 'billy-durand',
          joinedOn: const GameDate(year: 1926, month: 2, day: 2),
          standing: 63,
          cashCents: 900000,
          holdings: <String, ClientHolding>{
            'general-motors': const ClientHolding(
              shares: 25,
              totalCostCents: 300000,
              urgedShares: 25,
              urgedCostCents: 300000,
            ),
          },
          history: <ClientHistoryEntry>[
            const ClientHistoryEntry(
              date: GameDate(year: 1926, month: 2, day: 2),
              text: 'The account opened with the firm.',
            ),
          ],
        ),
        counsels: <CounselOffer>[
          CounselOffer(
            id: 'counsel-billy-durand-1',
            investorID: 'billy-durand',
            dealtOn: const GameDate(year: 1926, month: 5, day: 2),
            expiresOn: const GameDate(year: 1926, month: 5, day: 16),
            ask: CounselAsk.market,
            companyID: 'general-motors',
            companyName: 'General Motors',
            shares: 25,
            text: 'Counsel as spoken.',
            volunteered: false,
            followedOn: const GameDate(year: 1926, month: 5, day: 4),
          ),
          CounselOffer(
            id: 'counsel-billy-durand-2',
            investorID: 'billy-durand',
            dealtOn: today,
            expiresOn: const GameDate(year: 1926, month: 6, day: 16),
            ask: CounselAsk.company,
            companyID: 'chrysler',
            companyName: 'Chrysler',
            shares: 10,
            text: 'Counsel standing.',
            volunteered: true,
          ),
        ],
      ),
    );
    circle.meetableSince['bernard-barook'] = today;
    circle.withdrawnUntil['art-cotton'] = const GameDate(
      year: 1926,
      month: 9,
      day: 2,
    );
    session.circle = circle;
    await session.saveNow();

    final InnerCircleState restored = await services.store.loadCircleState(
      'firm-test00000007',
    );
    final CircleMemberState member = restored.memberFor('billy-durand')!;
    expect(member.account.standing, 63);
    expect(member.account.holdings['general-motors']!.urgedShares, 25);
    expect(member.counsels.length, 2);
    expect(
      member.counsels.first.followedOn,
      const GameDate(year: 1926, month: 5, day: 4),
    );
    expect(member.standingOffer?.id, 'counsel-billy-durand-2');
    expect(restored.meetableSince['bernard-barook'], today);
    expect(
      restored.withdrawnUntil['art-cotton'],
      const GameDate(year: 1926, month: 9, day: 2),
    );
    expect(restored.encodeCanonical(), circle.encodeCanonical());

    // A firm with no circle file: the store states it, and
    // the restore's answer is a fresh circle at the standing
    // date (lib/firms.dart), never a refused firm.
    await expectLater(
      services.store.loadCircleState('firm-never-was'),
      throwsA(isA<SaveStoreException>()),
    );

    // A circle written before the counsels list existed reads
    // it as empty, and one written before the stamps existed
    // reads them as none.
    final Map<String, Object?> json =
        parseJson(circle.encodeCanonical()) as Map<String, Object?>;
    final Map<String, Object?> memberJson =
        (json['members'] as List<Object?>).single as Map<String, Object?>;
    memberJson.remove('counsels');
    json.remove('meetableSince');
    json.remove('withdrawnUntil');
    final InnerCircleState older = InnerCircleState.fromJson(json);
    expect(older.members.single.counsels, isEmpty);
    expect(older.meetableSince, isEmpty);
    expect(older.withdrawnUntil, isEmpty);
  });

  // The meeting walk (Decisions 85 and 98): the office
  // carries the circle's door; the circle page states the
  // era's names from real state — at the founding no meeting
  // stands seekable, Rogerson not yet standing in the book —
  // and the meeting page states Barook's terms and seats him
  // above the book when they are accepted.
  testWidgets('The office opens the circle, and a meeting is taken', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final Directory documents = _tempSaveFolder(tester);
    await tester.pumpWidget(const StocksDynastyApp());
    await tester.pumpAndSettle();
    await _foundAndOpenOffice(tester);

    final Finder circleDoor = find.text('The Inner Circle');
    await tester.ensureVisible(circleDoor);
    await tester.pumpAndSettle();
    await tester.tap(circleDoor);
    // The circle page's opening reconciliation writes through
    // the save chain where it moved anything — real file work,
    // waited for the way the house's other waits run.
    await _settleUntil(
      tester,
      () => find.text('Of the Circle').evaluate().isNotEmpty,
    );
    expect(find.byType(InnerCirclePage), findsOneWidget);
    expect(find.text('Of the Circle'), findsOneWidget);
    expect(find.text('Not Yet Met'), findsOneWidget);
    expect(find.text('Bernard Barook'), findsWidgets);
    // At the founding, no introduction stands ready: the
    // bridges are not yet in the book, the firm holds no
    // shares, and its standing is a new firm's standing.
    expect(find.text('Seek the Meeting'), findsNothing);
    expect(
      find.textContaining('that name does not stand in your book'),
      findsWidgets,
    );

    // The meeting itself, pushed for Barook as the circle
    // page pushes it when his introduction stands ready: his
    // terms stand stated, and accepting them seats him.
    final InnerCirclePage circlePage = tester.widget(
      find.byType(InnerCirclePage),
    );
    final NavigatorState navigator = Navigator.of(
      tester.element(find.byType(InnerCirclePage)),
    );
    unawaited(
      navigator.push(
        MaterialPageRoute<void>(
          builder: (BuildContext context) {
            return CircleMeetingPage(
              session: circlePage.session,
              investorID: 'bernard-barook',
            );
          },
        ),
      ),
    );
    await _settleUntil(
      tester,
      () => find.text('His Terms').evaluate().isNotEmpty,
    );
    expect(find.byType(CircleMeetingPage), findsOneWidget);
    await tester.tap(find.text('Accept His Terms'));
    await _settleUntilLong(
      tester,
      () => find.textContaining('The meeting is taken.').evaluate().isNotEmpty,
    );
    expect(find.textContaining('The meeting is taken.'), findsOneWidget);
    await tester.tap(find.text('Back to the Inner Circle'));
    await tester.pumpAndSettle();
    final Finder backToOffice = find.text('Back to Office');
    await tester.ensureVisible(backToOffice);
    await tester.pumpAndSettle();
    await tester.tap(backToOffice);
    await tester.pumpAndSettle();

    // Re-entered, the circle page shows him of the circle.
    final Finder circleDoorAgain = find.text('The Inner Circle');
    await tester.ensureVisible(circleDoorAgain);
    await tester.pumpAndSettle();
    await tester.tap(circleDoorAgain);
    await _settleUntil(
      tester,
      () => find.text('Meet With Bernard Barook').evaluate().isNotEmpty,
    );
    expect(find.text('Meet With Bernard Barook'), findsOneWidget);

    // The circle file stands on disk beside the firm.
    await _settleUntilLong(tester, () {
      final Directory circles = Directory('${documents.path}/saves/circles');
      return circles.existsSync() &&
          circles.listSync().whereType<File>().any(
            (File file) => file.path.endsWith('.json'),
          );
    });
    final Directory circles = Directory('${documents.path}/saves/circles');
    expect(circles.existsSync(), isTrue);
  });

  // The era report card (the era report card build): the
  // card's figures are the seated firm's real state — cash
  // and holdings then and now, the book's openings, closings,
  // and moved standings, the circle's meetings, leavings, and
  // warmth, the house's staff and fixtures, and the dynasty's
  // generations — stated in the house's words, with no letter
  // grades anywhere on it.
  test('The report card reads a seated firm\'s real state', () {
    final MarketDataPack pack = const PackLoader().loadFromJsonString(
      File('assets/packs/starter-1926-h1.json').readAsStringSync(),
    );
    final ClientRoster roster = parseClientRoster(
      File('assets/clients/era1-clients.json').readAsStringSync(),
    );
    final CircleRoster circleRoster = parseCircleRoster(
      File('assets/clients/era1-circle.json').readAsStringSync(),
    );
    final GameEngine engine = _foundingEngine(pack);
    const GameDate opened = GameDate(year: 1926, month: 1, day: 2);
    // Ten shares of Steel of the firm's own, so the holdings
    // figure stands in the card's first section.
    final OrderOutcome bought = engine.execute(
      const Order(
        side: OrderSide.buy,
        companyID: 'united-states-steel',
        shares: 10,
      ),
    );
    expect(bought, isA<OrderFilled>());
    final ClientAccountState fjord = ClientAccountState(
      clientID: 'henry-fjord',
      joinedOn: opened,
      standing: 52,
      cashCents: 500000,
    );
    final ClientAccountState strongarm = ClientAccountState(
      clientID: 'louie-strongarm',
      joinedOn: opened,
      standing: 40,
      cashCents: 300000,
    );
    final ClientBookState book = ClientBookState(
      openedOn: opened,
      difficulty: 'standard',
      clients: <ClientAccountState>[fjord, strongarm],
      pooled: PooledBookState(
        clientCount: 20,
        combinedFundsCents: 600000,
        standing: 60,
      ),
    );
    final InnerCircleState circle = seedInnerCircle(openedOn: opened);
    final HouseState house = seedHouseState(
      openedOn: opened,
      headBrokerName: 'Elias Chen',
    );
    house.brokers.add(
      StaffBroker(
        brokerID: 'broker-ruth-vance',
        name: 'Ruth Vance',
        isHeadBroker: false,
      ),
    );
    house.fixtures.add(
      const OwnedFixture(
        fixtureID: 'burroughs-class-8',
        boughtOn: GameDate(year: 1926, month: 2, day: 2),
        pricePaidCents: 10000,
      ),
    );
    final Directory documents = Directory.systemTemp.createTempSync(
      'stocks-dynasty-era-',
    );
    addTearDown(() {
      if (documents.existsSync()) {
        documents.deleteSync(recursive: true);
      }
    });
    final SaveServices services = SaveServices.inDirectory(documents);
    final FirmSession session = FirmSession(
      engine: engine,
      firmName: 'Test and Co.',
      firmID: 'firm-era-test-01',
      services: services,
    );
    session.clientBook = book;
    session.messageTray = seedMessageTray(openedOn: opened);
    session.house = house;
    session.bankruptcy = BankruptcyState();
    session.circle = circle;
    // The era seats at the founding, on the book and the
    // circle as they stand; the era's story is then played
    // onto the state the way the turns play it.
    final EraState era = seedEraState(
      engine: engine,
      openedOn: opened,
      book: book,
      circle: circle,
    );
    session.era = era;
    final int cashAtStart = era.firmCashAtStartCents;
    final int holdingsAtStart = era.holdingsValueAtStartCents;
    expect(holdingsAtStart, greaterThan(0));
    // An arrival joins, a founding account closes, a standing
    // moves, the pooled book grows, the circle is met and
    // left, and the firm's cash falls.
    final ClientAccountState bacon = ClientAccountState(
      clientID: 'josie-bacon',
      joinedOn: const GameDate(year: 1926, month: 6, day: 1),
      standing: 48,
      cashCents: 200000,
    );
    book.clients.add(bacon);
    circle.members.add(
      CircleMemberState(
        investorID: 'bernard-barook',
        metOn: const GameDate(year: 1926, month: 2, day: 2),
        account: ClientAccountState(
          clientID: 'bernard-barook',
          joinedOn: const GameDate(year: 1926, month: 2, day: 2),
          standing: 80,
          cashCents: 900000,
        ),
      ),
    );
    final ClientAccountState livermoorAccount = ClientAccountState(
      clientID: 'jesse-livermoor',
      joinedOn: const GameDate(year: 1926, month: 2, day: 2),
      standing: 75,
      cashCents: 900000,
    );
    circle.members.add(
      CircleMemberState(
        investorID: 'jesse-livermoor',
        metOn: const GameDate(year: 1926, month: 2, day: 2),
        account: livermoorAccount,
      ),
    );
    reconcileEraState(era: era, engine: engine, book: book, circle: circle);
    strongarm.closedOn = const GameDate(year: 1926, month: 3, day: 3);
    strongarm.standing = 30;
    livermoorAccount.closedOn = const GameDate(year: 1934, month: 3, day: 7);
    fjord.standing = 75;
    book.pooled.clientCount = 24;
    book.pooled.combinedFundsCents = 650000;
    book.pooled.standing = 55;
    engine.firmPortfolio.debitCash(100000);

    final EraReport report = computeEraReport(
      session: session,
      clientRoster: roster,
      circleRoster: circleRoster,
    );
    expect(report.eraIndex, 1);
    expect(report.complete, isFalse);
    final String firm = report.firmLines.join('\n');
    expect(firm, contains(formatCents(cashAtStart)));
    expect(firm, contains(formatCents(cashAtStart - 100000)));
    expect(firm, contains('a fall of ${formatCents(100000)}'));
    expect(firm, contains(formatCents(holdingsAtStart)));
    final String bookLines = report.bookLines.join('\n');
    expect(bookLines, contains('Accounts opened in this era: Josie Bacon.'));
    expect(
      bookLines,
      contains(
        'Louie Strongarm closed the account in March 1926, '
        'standing Shaky at the closing.',
      ),
    );
    expect(
      bookLines,
      contains(
        'Henry Fjord stood Steady when the era first saw the '
        'account and stands High now.',
      ),
    );
    expect(bookLines, contains('counted 20 clients'));
    expect(bookLines, contains('counts 24'));
    final String circleLines = report.circleLines.join('\n');
    expect(circleLines, contains('No warmth was carried into this era'));
    expect(
      circleLines,
      contains('Met in this era: Bernard Barook, Jesse Livermoor.'),
    );
    expect(
      circleLines,
      contains('Bernard Barook stands A Confidant with the house.'),
    );
    expect(
      circleLines,
      contains(
        'Jesse Livermoor left the circle in March 1934, '
        'carrying A Confidant away.',
      ),
    );
    expect(
      circleLines,
      contains('The warmth this era would hand on today stands A Confidant.'),
    );
    final String houseLines = report.houseLines.join('\n');
    expect(
      houseLines,
      contains(
        'On staff: Elias Chen, Ruth Vance — the head broker '
        'and 1 hired hand.',
      ),
    );
    expect(houseLines, contains('Burroughs Class 8 Portable Adding Machine'));
    final String dynasty = report.dynastyLines.join('\n');
    expect(dynasty, contains('No bankruptcy judgment stands in this era.'));
    expect(
      dynasty,
      contains('Head brokers of the house: Elias Chen, 1926 to today.'),
    );
    // No letter grades stand anywhere on the card: the brief
    // rules no scale, and the card invents none.
    for (final String line in <String>[
      ...report.firmLines,
      ...report.bookLines,
      ...report.circleLines,
      ...report.houseLines,
      ...report.dynastyLines,
    ]) {
      expect(line, isNot(contains('Grade')));
    }
  });

  // The standing bands (Decision 99): each section of the
  // card carries a standing word in Era 1's vocabulary,
  // derived from the figures the card already computes — the
  // firm entire against its opening, the pooled book's
  // standing at the book's own cuts, the circle's best regard
  // at the circle's own cuts, the brokers on staff, and the
  // era's bankruptcy count.
  test('The report card bands derive from the era figures', () {
    final MarketDataPack pack = const PackLoader().loadFromJsonString(
      File('assets/packs/starter-1926-h1.json').readAsStringSync(),
    );
    final GameEngine engine = _foundingEngine(pack);
    const GameDate opened = GameDate(year: 1926, month: 1, day: 2);
    final OrderOutcome bought = engine.execute(
      const Order(
        side: OrderSide.buy,
        companyID: 'united-states-steel',
        shares: 10,
      ),
    );
    expect(bought, isA<OrderFilled>());
    final ClientBookState book = ClientBookState(
      openedOn: opened,
      difficulty: 'standard',
      clients: <ClientAccountState>[],
      pooled: PooledBookState(
        clientCount: 20,
        combinedFundsCents: 600000,
        standing: 60,
      ),
    );
    final InnerCircleState circle = seedInnerCircle(openedOn: opened);
    final HouseState house = seedHouseState(
      openedOn: opened,
      headBrokerName: 'Elias Chen',
    );
    final Directory documents = Directory.systemTemp.createTempSync(
      'stocks-dynasty-era-',
    );
    addTearDown(() {
      if (documents.existsSync()) {
        documents.deleteSync(recursive: true);
      }
    });
    final SaveServices services = SaveServices.inDirectory(documents);
    final FirmSession session = FirmSession(
      engine: engine,
      firmName: 'Test and Co.',
      firmID: 'firm-era-test-bands-01',
      services: services,
    );
    session.clientBook = book;
    session.messageTray = seedMessageTray(openedOn: opened);
    session.house = house;
    session.bankruptcy = BankruptcyState();
    session.circle = circle;
    final EraState era = seedEraState(
      engine: engine,
      openedOn: opened,
      book: book,
      circle: circle,
    );
    session.era = era;

    EraReport report() => computeEraReport(session: session);

    // At the seating, the firm stands where it opened, the
    // pooled book stands Steady at 60, the circle stands
    // unmet (no warmth stands anywhere, so its word is the
    // weakest), the head broker stands alone, and no judgment
    // stands against the dynasty.
    expect(report().firmBand, 'Strained');
    expect(report().bookBand, 'Fair');
    expect(report().circleBand, 'Distant');
    expect(report().houseBand, 'Single Handed');
    expect(report().dynastyBand, 'Unbroken');

    // The book's word follows the pooled standing across the
    // book's own cuts.
    book.pooled.standing = 80;
    expect(report().bookBand, 'Strong');
    book.pooled.standing = 20;
    expect(report().bookBand, 'Weak');
    book.pooled.standing = 60;
    expect(report().bookBand, 'Fair');

    // The house's word follows the brokers on staff.
    house.brokers.add(
      StaffBroker(
        brokerID: 'broker-ruth-vance',
        name: 'Ruth Vance',
        isHeadBroker: false,
      ),
    );
    expect(report().houseBand, 'Short Handed');
    house.brokers.add(
      StaffBroker(
        brokerID: 'broker-ada-whitfield',
        name: 'Ada Whitfield',
        isHeadBroker: false,
      ),
    );
    expect(report().houseBand, 'Full Strength');

    // The circle's word follows the best regard standing in
    // it, at the circle's own cuts.
    circle.members.add(
      CircleMemberState(
        investorID: 'jesse-livermoor',
        metOn: opened,
        account: ClientAccountState(
          clientID: 'jesse-livermoor',
          joinedOn: opened,
          standing: 45,
          cashCents: 900000,
        ),
      ),
    );
    expect(report().circleBand, 'Cordial');
    circle.members.add(
      CircleMemberState(
        investorID: 'bernard-barook',
        metOn: opened,
        account: ClientAccountState(
          clientID: 'bernard-barook',
          joinedOn: opened,
          standing: 80,
          cashCents: 900000,
        ),
      ),
    );
    expect(report().circleBand, 'Close');
    for (final CircleMemberState member in circle.members) {
      member.account.standing = 10;
    }
    expect(report().circleBand, 'Distant');

    // The firm's word follows the firm entire against its
    // opening: doubled stands Sound, and fallen below the
    // opening stands Failing.
    final int startTotal =
        era.firmCashAtStartCents + era.holdingsValueAtStartCents;
    engine.firmPortfolio.creditCash(startTotal);
    expect(report().firmBand, 'Sound');
    engine.firmPortfolio.debitCash(startTotal);
    expect(report().firmBand, 'Strained');
    engine.firmPortfolio.debitCash(100000);
    expect(report().firmBand, 'Failing');
  });

  // The standing bands on a closed era (Decision 99): the
  // frozen record's card derives its words from the frozen
  // figures — the firm entire at its closing, the pooled
  // book's standing at the closing, the warmth handed on,
  // the brokers on staff at the closing, and the era's
  // bankruptcy count.
  test('The closed era card carries its bands', () {
    ClosedEraRecord recordWith({
      required int firmEndCents,
      required int pooledStanding,
      required int? warmthOut,
      required int brokerCount,
      required int bankruptcies,
    }) {
      return ClosedEraRecord(
        eraIndex: 1,
        startedOn: const GameDate(year: 1926, month: 1, day: 2),
        endedOn: const GameDate(year: 1937, month: 1, day: 4),
        firmCashAtStartCents: 1000000,
        firmCashAtEndCents: firmEndCents,
        holdingsAtStartCents: 0,
        holdingsAtEndCents: 0,
        bookStandingAtStart: const <String, int>{},
        bookStandingAtEnd: const <String, int>{},
        accountsOpenedIDs: const <String>[],
        accountsClosedIDs: const <String>[],
        pooledAtStart: const EraPooledSnapshot(
          accountCount: 20,
          fundsCents: 600000,
          standing: 60,
        ),
        pooledAtEnd: EraPooledSnapshot(
          accountCount: 20,
          fundsCents: 600000,
          standing: pooledStanding,
        ),
        circleAtEnd: const <ClosedCircleEntry>[],
        warmthCarriedIn: null,
        warmthCarriedOut: warmthOut,
        brokersOnStaffAtEnd: <String>[
          for (int i = 0; i < brokerCount; i++) 'Broker $i',
        ],
        fixturesHeldAtEnd: const <String>[],
        bankruptciesInEra: bankruptcies,
        departedBrokerName: null,
        departedAssistantName: 'Clara Doyle',
        assistantDepartureReason:
            'won a radio contest and is going on tour as a singer',
        newBrokerName: 'Elias Chen',
        newAssistantName: 'Ada Whitfield',
      );
    }

    final EraReport strong = reportForClosedEra(
      record: recordWith(
        firmEndCents: 1300000,
        pooledStanding: 75,
        warmthOut: 80,
        brokerCount: 3,
        bankruptcies: 0,
      ),
    );
    expect(strong.firmBand, 'Sound');
    expect(strong.bookBand, 'Strong');
    expect(strong.circleBand, 'Close');
    expect(strong.houseBand, 'Full Strength');
    expect(strong.dynastyBand, 'Unbroken');

    final EraReport middle = reportForClosedEra(
      record: recordWith(
        firmEndCents: 1100000,
        pooledStanding: 50,
        warmthOut: 45,
        brokerCount: 2,
        bankruptcies: 1,
      ),
    );
    expect(middle.firmBand, 'Strained');
    expect(middle.bookBand, 'Fair');
    expect(middle.circleBand, 'Cordial');
    expect(middle.houseBand, 'Short Handed');
    expect(middle.dynastyBand, 'Once Fallen');

    final EraReport weak = reportForClosedEra(
      record: recordWith(
        firmEndCents: 900000,
        pooledStanding: 10,
        warmthOut: null,
        brokerCount: 1,
        bankruptcies: 2,
      ),
    );
    expect(weak.firmBand, 'Failing');
    expect(weak.bookBand, 'Weak');
    expect(weak.circleBand, 'Distant');
    expect(weak.houseBand, 'Single Handed');
    expect(weak.dynastyBand, 'Oft Fallen');
  });

  // The Legacy Report at 2026 (Decisions 13 and 99): the
  // card read in the century's last era carries the same
  // bands by the same machinery, and the vocabulary stands
  // keyed per era at its one choice point — each era's own
  // settled set as its line authored it, Era 9's by
  // Decision 173 (the Era 9 transition build).
  testWidgets('The Legacy Report at 2026 carries the bands', (
    WidgetTester tester,
  ) async {
    expect(reportCardVocabularyForEra(1), same(kEra1ReportCardVocabulary));
    expect(reportCardVocabularyForEra(1).firm.strong, 'Sound');
    expect(reportCardVocabularyForEra(1).firm.middle, 'Strained');
    expect(reportCardVocabularyForEra(1).firm.weak, 'Failing');
    expect(reportCardVocabularyForEra(9), same(kEra9ReportCardVocabulary));

    final MarketDataPack pack = const PackLoader().loadFromJsonString(
      File('assets/packs/starter-1926-h1.json').readAsStringSync(),
    );
    const GameDate opened = GameDate(year: 2026, month: 6, day: 1);
    final GameEngine engine = _engineStandingAt(
      pack,
      date: opened,
      headBroker: _eraBroker(ageYears: 40),
      assistant: _eraAssistant(),
    );
    final ClientBookState book = ClientBookState(
      openedOn: opened,
      difficulty: 'standard',
      clients: <ClientAccountState>[],
      pooled: PooledBookState(
        clientCount: 20,
        combinedFundsCents: 600000,
        standing: 60,
      ),
    );
    final InnerCircleState circle = seedInnerCircle(openedOn: opened);
    circle.members.add(
      CircleMemberState(
        investorID: 'bernard-barook',
        metOn: opened,
        account: ClientAccountState(
          clientID: 'bernard-barook',
          joinedOn: opened,
          standing: 45,
          cashCents: 900000,
        ),
      ),
    );
    final Directory documents = Directory.systemTemp.createTempSync(
      'stocks-dynasty-era-',
    );
    addTearDown(() {
      if (documents.existsSync()) {
        documents.deleteSync(recursive: true);
      }
    });
    final SaveServices services = SaveServices.inDirectory(documents);
    final FirmSession session = FirmSession(
      engine: engine,
      firmName: 'Test and Co.',
      firmID: 'firm-era-test-bands-03',
      services: services,
    );
    session.clientBook = book;
    session.messageTray = seedMessageTray(openedOn: opened);
    session.house = seedHouseState(
      openedOn: opened,
      headBrokerName: 'Elias Chen',
    );
    session.bankruptcy = BankruptcyState();
    session.circle = circle;
    session.era = seedEraState(
      engine: engine,
      openedOn: opened,
      book: book,
      circle: circle,
    );
    expect(session.era!.eraIndex, 9);

    final EraReport report = computeEraReport(session: session);
    expect(report.eraIndex, 9);
    expect(report.firmBand, 'Holding From Home');
    expect(report.bookBand, 'Watching From Home');
    expect(report.circleBand, 'Heard in Time');
    expect(report.houseBand, 'One Desk at the Kitchen Table');
    expect(report.dynastyBand, 'Standing at the Century\u2019s Close');

    await tester.pumpWidget(
      MaterialApp(home: EraReportCardPage(session: session)),
    );
    await _settleUntil(
      tester,
      () =>
          find.text('Standing: Standing at the Century\u2019s Close.')
              .evaluate()
              .isNotEmpty,
    );
    expect(find.text('Standing: Holding From Home.'), findsOneWidget);
    expect(find.text('Standing: Watching From Home.'), findsOneWidget);
    expect(find.text('Standing: Heard in Time.'), findsOneWidget);
    expect(
      find.text('Standing: One Desk at the Kitchen Table.'),
      findsOneWidget,
    );
    expect(
      find.text('Standing: Standing at the Century\u2019s Close.'),
      findsOneWidget,
    );
  });

  // The boundary (the era report card build): a clock standing
  // in Era 1 sets nothing standing; a clock standing in Era 2
  // sets the changeover standing with the crossing morning as
  // its boundary; the standing changeover saves and restores
  // through the chain; and a record seated fresh at a standing
  // date in Era 2 opens in Era 2 with nothing invented behind
  // it (the older-save case).
  test('The boundary sets the changeover standing, and the '
      'record saves and restores', () async {
    final Directory documents = Directory.systemTemp.createTempSync(
      'stocks-dynasty-era-',
    );
    addTearDown(() {
      if (documents.existsSync()) {
        documents.deleteSync(recursive: true);
      }
    });
    final MarketDataPack pack = const PackLoader().loadFromJsonString(
      File('assets/packs/starter-1926-h1.json').readAsStringSync(),
    );
    final SaveServices services = SaveServices.inDirectory(documents);
    const GameDate opened = GameDate(year: 1926, month: 1, day: 2);
    ClientBookState emptyBook() {
      return ClientBookState(
        openedOn: opened,
        difficulty: 'standard',
        clients: <ClientAccountState>[],
        pooled: PooledBookState(
          clientCount: 20,
          combinedFundsCents: 600000,
          standing: 60,
        ),
      );
    }

    final GameEngine engineDec = _engineStandingAt(
      pack,
      date: const GameDate(year: 1936, month: 12, day: 28),
      headBroker: _eraBroker(ageYears: 62),
      assistant: _eraAssistant(),
    );
    final ClientBookState book = emptyBook();
    final InnerCircleState circle = seedInnerCircle(openedOn: opened);
    final EraState era = seedEraState(
      engine: engineDec,
      openedOn: opened,
      book: book,
      circle: circle,
    );
    expect(era.eraIndex, 1);
    reconcileEraState(era: era, engine: engineDec, book: book, circle: circle);
    expect(era.pendingChangeover, isNull);

    // A step across the boundary, taken through the session's
    // own turn chain, sets the changeover standing.
    final FirmSession session = FirmSession(
      engine: engineDec,
      firmName: 'Test and Co.',
      firmID: 'firm-era-test-02',
      services: services,
    );
    session.clientBook = book;
    session.messageTray = seedMessageTray(openedOn: opened);
    session.house = seedHouseState(
      openedOn: opened,
      headBrokerName: 'Elias Chen',
    );
    session.bankruptcy = BankruptcyState();
    session.circle = circle;
    session.era = era;
    session.turnObserver = () {
      reconcileEraState(
        era: session.era!,
        engine: engineDec,
        book: session.clientBook,
        circle: session.circle,
      );
    };
    engineDec.step();
    expect(
      engineDec.clock.currentDate,
      const GameDate(year: 1937, month: 1, day: 4),
    );
    await session.noteTurnCompleted();
    expect(era.pendingChangeover, isNotNull);
    expect(era.pendingChangeover!.closedEraIndex, 1);
    expect(
      era.pendingChangeover!.boundaryOn,
      const GameDate(year: 1937, month: 1, day: 4),
    );

    // The standing changeover stands on the saved record.
    await session.saveNow();
    final EraState restored = await services.store.loadEraState(
      'firm-era-test-02',
    );
    expect(restored.pendingChangeover, isNotNull);
    expect(restored.pendingChangeover!.closedEraIndex, 1);
    expect(restored.eraIndex, 1);
    expect(restored.bookBaseline, equals(era.bookBaseline));

    // The older-save case: a record seated fresh at a
    // standing date already in Era 2 opens in Era 2, and no
    // boundary is invented behind it.
    final GameEngine engineJan = _engineStandingAt(
      pack,
      date: const GameDate(year: 1937, month: 1, day: 4),
      headBroker: _eraBroker(ageYears: 62),
      assistant: _eraAssistant(),
    );
    final EraState fresh = seedEraState(
      engine: engineJan,
      openedOn: const GameDate(year: 1937, month: 1, day: 4),
      book: emptyBook(),
      circle: seedInnerCircle(
        openedOn: const GameDate(year: 1937, month: 1, day: 4),
      ),
    );
    expect(fresh.eraIndex, 2);
    reconcileEraState(
      era: fresh,
      engine: engineJan,
      book: emptyBook(),
      circle: null,
    );
    expect(fresh.pendingChangeover, isNull);
  });

  // No step passes the boundary unjudged (the era report card
  // build): with a changeover standing, the Advance control
  // presents the changeover instead of stepping, and the clock
  // does not move.
  testWidgets('The Advance control presents a standing '
      'changeover instead of stepping', (WidgetTester tester) async {
    final Directory documents = _tempSaveFolder(tester);
    final MarketDataPack pack = const PackLoader().loadFromJsonString(
      File('assets/packs/starter-1926-h1.json').readAsStringSync(),
    );
    final SaveServices services = SaveServices.inDirectory(documents);
    final GameEngine engine = _engineStandingAt(
      pack,
      date: const GameDate(year: 1937, month: 1, day: 4),
      headBroker: _eraBroker(ageYears: 62),
      assistant: _eraAssistant(),
    );
    const GameDate opened = GameDate(year: 1926, month: 1, day: 2);
    final FirmSession session = FirmSession(
      engine: engine,
      firmName: 'Test and Co.',
      firmID: 'firm-era-test-03',
      services: services,
    );
    session.clientBook = ClientBookState(
      openedOn: opened,
      difficulty: 'standard',
      clients: <ClientAccountState>[],
      pooled: PooledBookState(
        clientCount: 20,
        combinedFundsCents: 600000,
        standing: 60,
      ),
    );
    session.messageTray = seedMessageTray(openedOn: opened);
    session.house = seedHouseState(
      openedOn: opened,
      headBrokerName: 'Elias Chen',
    );
    session.bankruptcy = BankruptcyState();
    session.circle = seedInnerCircle(openedOn: opened);
    session.era = EraState(
      eraIndex: 1,
      eraStartedOn: opened,
      firmCashAtStartCents: 1000000,
      holdingsValueAtStartCents: 0,
      pendingChangeover: const EraPending(
        closedEraIndex: 1,
        boundaryOn: GameDate(year: 1937, month: 1, day: 4),
      ),
    );
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 680),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 28),
                child: AdvanceControl(session: session),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Advance One Week'));
    await _settleUntilLong(
      tester,
      () => find.byType(EraChangeoverPage).evaluate().isNotEmpty,
    );
    expect(find.byType(EraChangeoverPage), findsOneWidget);
    expect(
      engine.clock.currentDate,
      const GameDate(year: 1937, month: 1, day: 4),
    );
  });

  // The retiring changeover (Decisions 38, 39, 46, 47, 48,
  // and 90): a broker of 62 at the founding stands 72 at Era
  // 1's end and retires at the turn; the descendant is offered
  // first, of the family and the family name; the generation
  // joins the wall at its aged look; the assistant departs on
  // the brief's own happy reason; the circle reseats empty and
  // the warmth carries; the tray is told; and the whole
  // standing stands on the saved record.
  test('The changeover retires a 65-year-old broker and '
      'seats the new era', () async {
    final Directory documents = Directory.systemTemp.createTempSync(
      'stocks-dynasty-era-',
    );
    addTearDown(() {
      if (documents.existsSync()) {
        documents.deleteSync(recursive: true);
      }
    });
    final MarketDataPack pack = const PackLoader().loadFromJsonString(
      File('assets/packs/starter-1926-h1.json').readAsStringSync(),
    );
    final CircleRoster circleRoster = parseCircleRoster(
      File('assets/clients/era1-circle.json').readAsStringSync(),
    );
    final LineBanks banks = parseLineBanks(
      File('assets/text/era1-line-banks.json').readAsStringSync(),
    );
    final SaveServices services = SaveServices.inDirectory(documents);
    final GameEngine engine = _engineStandingAt(
      pack,
      date: const GameDate(year: 1937, month: 1, day: 4),
      headBroker: _eraBroker(ageYears: 62),
      assistant: _eraAssistant(),
    );
    const GameDate opened = GameDate(year: 1926, month: 1, day: 2);
    final ClientBookState book = ClientBookState(
      openedOn: opened,
      difficulty: 'standard',
      clients: <ClientAccountState>[
        ClientAccountState(
          clientID: 'henry-fjord',
          joinedOn: opened,
          standing: 66,
          cashCents: 500000,
        ),
      ],
      pooled: PooledBookState(
        clientCount: 20,
        combinedFundsCents: 600000,
        standing: 60,
      ),
    );
    final InnerCircleState circle = seedInnerCircle(openedOn: opened);
    circle.members.add(
      CircleMemberState(
        investorID: 'bernard-barook',
        metOn: const GameDate(year: 1930, month: 5, day: 5),
        account: ClientAccountState(
          clientID: 'bernard-barook',
          joinedOn: const GameDate(year: 1930, month: 5, day: 5),
          standing: 80,
          cashCents: 900000,
        ),
      ),
    );
    final ClientAccountState livermoorAccount = ClientAccountState(
      clientID: 'jesse-livermoor',
      joinedOn: const GameDate(year: 1930, month: 5, day: 5),
      standing: 75,
      cashCents: 900000,
    );
    livermoorAccount.closedOn = const GameDate(year: 1934, month: 3, day: 7);
    circle.members.add(
      CircleMemberState(
        investorID: 'jesse-livermoor',
        metOn: const GameDate(year: 1930, month: 5, day: 5),
        account: livermoorAccount,
      ),
    );
    final FirmSession session = FirmSession(
      engine: engine,
      firmName: 'Test and Co.',
      firmID: 'firm-era-test-04',
      services: services,
    );
    session.clientBook = book;
    session.messageTray = seedMessageTray(openedOn: opened);
    session.house = seedHouseState(
      openedOn: opened,
      headBrokerName: 'Elias Chen',
    );
    session.bankruptcy = BankruptcyState();
    session.circle = circle;
    final EraState era = seedEraState(
      engine: engine,
      openedOn: opened,
      book: book,
      circle: circle,
    );
    session.era = era;
    reconcileEraState(era: era, engine: engine, book: book, circle: circle);
    expect(era.pendingChangeover, isNotNull);
    expect(brokerRetiresAt(engine.headBroker, eraSpan(1)), isTrue);
    expect(brokerAgeInYear(engine.headBroker, 1936), 72);

    // The descendant stands first (Decision 48): the family
    // name, the family's background, a young face.
    final ({CharacterCustomization customization, int presetIndex}) offer =
        descendantOfferFor(engine.headBroker, seed: 7);
    expect(offer.customization.displayName, endsWith(' Chen'));
    expect(offer.customization.ethnicBackground, 'Chinese American');
    expect(offer.customization.ageYears, 22);

    await completeChangeover(
      session: session,
      result: ChangeoverDesignResult(
        successor: offer.customization,
        assistant: CharacterCustomization(
          displayName: 'Ada Whitfield',
          gender: GenderOption.woman,
          ethnicBackground: 'European American',
          hairStyle: 'Bob / Cloche',
          hairColor: 'Brown',
          ageYears: 22,
          outfit: 'Flapper Dress',
        ),
      ),
      banks: banks,
    );

    final EraState now = session.era!;
    expect(now.eraIndex, 2);
    expect(now.eraStartedOn, const GameDate(year: 1937, month: 1, day: 4));
    expect(now.pendingChangeover, isNull);
    expect(now.closedEras, hasLength(1));
    final ClosedEraRecord record = now.closedEras.single;
    expect(record.departedBrokerName, 'Elias Chen');
    expect(record.departedAssistantName, 'Clara Doyle');
    expect(
      record.assistantDepartureReason,
      'won a radio contest and is going on tour as a singer',
    );
    expect(record.newBrokerName, offer.customization.displayName);
    expect(record.newAssistantName, 'Ada Whitfield');
    expect(record.warmthCarriedOut, 80);
    expect(record.circleAtEnd, hasLength(2));
    expect(now.warmthCarriedIn, 80);
    expect(now.generations, hasLength(1));
    expect(now.generations.single.name, 'Elias Chen');
    expect(now.generations.single.customization.ageYears, 72);
    expect(now.generations.single.tenureStartYear, 1926);
    expect(now.generations.single.tenureEndYear, 1936);
    expect(
      engine.headBroker.customization.displayName,
      offer.customization.displayName,
    );
    expect(engine.headBroker.tenureStartYear, 1937);
    expect(engine.assistant.customization.displayName, 'Ada Whitfield');
    expect(engine.assistant.tenureStartYear, 1937);
    expect(session.house!.brokers.first.name, offer.customization.displayName);
    expect(session.circle!.members, isEmpty);
    expect(
      session.circle!.openedOn,
      const GameDate(year: 1937, month: 1, day: 4),
    );
    final List<String> memoIDs = <String>[
      for (final TrayItem item in session.messageTray!.items) item.id,
    ];
    expect(memoIDs, contains('era-turn-2'));
    expect(memoIDs, contains('era-broker-2'));
    expect(memoIDs, contains('era-assistant-2'));
    final TrayItem farewell = session.messageTray!.items.firstWhere(
      (TrayItem item) => item.id == 'era-assistant-2',
    );
    expect(farewell.subject, 'A Farewell at the Desk');
    // The closed era's frozen card tells the turn in its own
    // dynasty section.
    final EraReport closedReport = reportForClosedEra(
      record: record,
      circleRoster: circleRoster,
    );
    expect(closedReport.complete, isTrue);
    expect(
      closedReport.dynastyLines.join('\n'),
      contains('Elias Chen retired at the turn'),
    );
    expect(
      closedReport.circleLines.join('\n'),
      contains('handed on warmth of A Confidant'),
    );
    // The whole standing stands on the saved record, and the
    // firm save carries the successor.
    final EraState restored = await services.store.loadEraState(
      'firm-era-test-04',
    );
    expect(restored.eraIndex, 2);
    expect(restored.closedEras, hasLength(1));
    expect(restored.generations, hasLength(1));
    expect(restored.warmthCarriedIn, 80);
    final GameSave firmSave = await services.store.loadFirm('firm-era-test-04');
    expect(
      firmSave.headBroker.customization.displayName,
      offer.customization.displayName,
    );
  });

  // The continuing changeover (Decisions 38 and 40): a broker
  // of 34 at the founding stands 44 at Era 1's end and carries
  // on, aging with the calendar; of the look the design page
  // hands back, the hair and the outfit are taken and nothing
  // else — a hostile look that renames the broker, changes
  // the age, the background, and the gender moves none of
  // them.
  test('A younger broker ages into the new era with only '
      'hair and outfit changed', () async {
    final Directory documents = Directory.systemTemp.createTempSync(
      'stocks-dynasty-era-',
    );
    addTearDown(() {
      if (documents.existsSync()) {
        documents.deleteSync(recursive: true);
      }
    });
    final MarketDataPack pack = const PackLoader().loadFromJsonString(
      File('assets/packs/starter-1926-h1.json').readAsStringSync(),
    );
    final LineBanks banks = parseLineBanks(
      File('assets/text/era1-line-banks.json').readAsStringSync(),
    );
    final SaveServices services = SaveServices.inDirectory(documents);
    final GameEngine engine = _engineStandingAt(
      pack,
      date: const GameDate(year: 1937, month: 1, day: 4),
      headBroker: _eraBroker(ageYears: 34),
      assistant: _eraAssistant(),
    );
    const GameDate opened = GameDate(year: 1926, month: 1, day: 2);
    final ClientBookState book = ClientBookState(
      openedOn: opened,
      difficulty: 'standard',
      clients: <ClientAccountState>[],
      pooled: PooledBookState(
        clientCount: 20,
        combinedFundsCents: 600000,
        standing: 60,
      ),
    );
    final FirmSession session = FirmSession(
      engine: engine,
      firmName: 'Test and Co.',
      firmID: 'firm-era-test-05',
      services: services,
    );
    session.clientBook = book;
    session.messageTray = seedMessageTray(openedOn: opened);
    session.house = seedHouseState(
      openedOn: opened,
      headBrokerName: 'Elias Chen',
    );
    session.bankruptcy = BankruptcyState();
    session.circle = seedInnerCircle(openedOn: opened);
    final EraState era = seedEraState(
      engine: engine,
      openedOn: opened,
      book: book,
      circle: session.circle,
    );
    session.era = era;
    reconcileEraState(
      era: era,
      engine: engine,
      book: book,
      circle: session.circle,
    );
    expect(era.pendingChangeover, isNotNull);
    expect(brokerRetiresAt(engine.headBroker, eraSpan(1)), isFalse);

    await completeChangeover(
      session: session,
      result: ChangeoverDesignResult(
        continuingLook: CharacterCustomization(
          displayName: 'Someone Else',
          gender: GenderOption.woman,
          ethnicBackground: 'Another Background',
          hairStyle: 'Curly',
          hairColor: 'Red',
          ageYears: 22,
          outfit: 'Flapper Dress',
        ),
        assistant: CharacterCustomization(
          displayName: 'Ada Whitfield',
          gender: GenderOption.woman,
          ethnicBackground: 'European American',
          hairStyle: 'Bob / Cloche',
          hairColor: 'Brown',
          ageYears: 22,
          outfit: 'Flapper Dress',
        ),
      ),
      banks: banks,
    );

    final CharacterCustomization look = engine.headBroker.customization;
    expect(look.displayName, 'Elias Chen');
    expect(look.ageYears, 34);
    expect(look.ethnicBackground, 'Chinese American');
    expect(look.gender, GenderOption.man);
    expect(look.hairColor, 'Black');
    expect(look.hairStyle, 'Curly');
    expect(look.outfit, 'Flapper Dress');
    expect(engine.headBroker.tenureStartYear, 1926);
    expect(brokerAgeInYear(engine.headBroker, 1937), 45);
    expect(engine.assistant.customization.displayName, 'Ada Whitfield');
    final EraState now = session.era!;
    expect(now.eraIndex, 2);
    expect(now.generations, isEmpty);
    expect(now.closedEras.single.departedBrokerName, isNull);
    expect(now.closedEras.single.newBrokerName, 'Elias Chen');
    final List<String> subjects = <String>[
      for (final TrayItem item in session.messageTray!.items) item.subject,
    ];
    expect(subjects, contains('The Head Broker Carries On'));
  });

  // The changeover in the office (Mockup 6's celebration and
  // Mockup 4's successor mode, Decisions 47 and 48): the
  // office presents the standing changeover as it opens; the
  // celebration names the departures and carries no creation
  // controls; the design page opens on the labeled descendant;
  // Next walks broker then Done assistant; and the office stands in
  // the new era when the flow gives the firm back — with the
  // closed era's card standing in the report card's own list.
  testWidgets('The office presents the changeover, and the '
      'new era seats through the design page', (WidgetTester tester) async {
    final Directory documents = _tempSaveFolder(tester);
    final MarketDataPack pack = const PackLoader().loadFromJsonString(
      File('assets/packs/starter-1926-h1.json').readAsStringSync(),
    );
    final SaveServices services = SaveServices.inDirectory(documents);
    final GameEngine engine = _engineStandingAt(
      pack,
      date: const GameDate(year: 1937, month: 1, day: 4),
      headBroker: _eraBroker(ageYears: 62),
      assistant: _eraAssistant(),
    );
    const GameDate opened = GameDate(year: 1926, month: 1, day: 2);
    final FirmSession session = FirmSession(
      engine: engine,
      firmName: 'Test and Co.',
      firmID: 'firm-era-test-06',
      services: services,
    );
    session.clientBook = ClientBookState(
      openedOn: opened,
      difficulty: 'standard',
      clients: <ClientAccountState>[
        ClientAccountState(
          clientID: 'henry-fjord',
          joinedOn: opened,
          standing: 66,
          cashCents: 500000,
        ),
      ],
      pooled: PooledBookState(
        clientCount: 20,
        combinedFundsCents: 600000,
        standing: 60,
      ),
    );
    session.messageTray = seedMessageTray(openedOn: opened);
    session.house = seedHouseState(
      openedOn: opened,
      headBrokerName: 'Elias Chen',
    );
    session.bankruptcy = BankruptcyState();
    session.circle = seedInnerCircle(openedOn: opened);
    final EraState era = seedEraState(
      engine: engine,
      openedOn: opened,
      book: session.clientBook,
      circle: session.circle,
    );
    session.era = era;
    reconcileEraState(
      era: era,
      engine: engine,
      book: session.clientBook,
      circle: session.circle,
    );
    expect(era.pendingChangeover, isNotNull);

    unawaited(session.open());
    await tester.pumpWidget(MaterialApp(home: OfficePage(session: session)));
    await _settleUntilLong(
      tester,
      () => find.byType(EraChangeoverPage).evaluate().isNotEmpty,
    );
    expect(find.byType(EraChangeoverPage), findsOneWidget);
    expect(find.text('A Farewell to the Head Broker'), findsOneWidget);
    // The farewell at the desk stands in its full passage
    // since Mockup 34 (Decision 111): the radio contest told
    // whole, under its card title.
    expect(find.text('A Voice on the Air'), findsOneWidget);
    expect(
      find.textContaining('held a contest for new singers'),
      findsOneWidget,
    );
    // The celebration carries no creation controls: the
    // design page is a step forward, not a part of this one.
    expect(find.byType(ChangeoverDesignPage), findsNothing);
    expect(find.text('Randomize Look'), findsNothing);

    // The closed era's card stands behind its plaque, stated
    // complete.
    final Finder celebrationCard = find.descendant(
      of: find.byType(EraChangeoverPage),
      matching: find.text('The Era Report Card'),
    );
    await tester.ensureVisible(celebrationCard);
    await tester.tap(celebrationCard);
    await _settleUntilLong(
      tester,
      () => find.byType(EraReportCardPage).evaluate().isNotEmpty,
    );
    expect(find.textContaining('closed January 4, 1937'), findsOneWidget);
    expect(find.text('The Client Book'), findsOneWidget);
    expect(find.text('The Dynasty'), findsOneWidget);
    await tester.pageBack();
    await _settleUntilLong(
      tester,
      () => find.byType(EraChangeoverPage).evaluate().isNotEmpty,
    );

    // Forward: the design page opens on the descendant,
    // labeled as such.
    await tester.ensureVisible(find.text('Meet the New Era'));
    await tester.tap(find.text('Meet the New Era'));
    await _settleUntilLong(
      tester,
      () => find.byType(ChangeoverDesignPage).evaluate().isNotEmpty,
    );
    expect(find.text('Create the Successor'), findsOneWidget);
    expect(find.text('The Family Descendant'), findsOneWidget);
    expect(
      find.textContaining('family descendant of Elias Chen'),
      findsOneWidget,
    );
    // Next walks to the assistant creator, then Done completes
    // (the founding's readings, Gregory's ruling, Dec 24, 2026).
    final Finder nextPlaque = find.descendant(
      of: find.byType(ChangeoverDesignPage),
      matching: find.text('Next'),
    );
    final Finder donePlaque = find.descendant(
      of: find.byType(ChangeoverDesignPage),
      matching: find.text('Done'),
    );
    expect(nextPlaque, findsOneWidget);
    expect(donePlaque, findsNothing);
    await tester.ensureVisible(nextPlaque);
    await tester.tap(nextPlaque);
    await _settleUntilLong(
      tester,
      () => find.text('Create Your Assistant').evaluate().isNotEmpty,
    );
    expect(donePlaque, findsOneWidget);
    expect(nextPlaque, findsNothing);
    await tester.ensureVisible(donePlaque);
    await tester.tap(donePlaque);
    await _settleUntilLong(
      tester,
      () =>
          find.byType(OfficePage).evaluate().isNotEmpty &&
          find.byType(EraChangeoverPage).evaluate().isEmpty,
    );
    expect(find.byType(EraChangeoverPage), findsNothing);
    expect(session.era!.eraIndex, 2);
    expect(session.era!.closedEras, hasLength(1));
    expect(engine.headBroker.customization.displayName, endsWith(' Chen'));
    expect(engine.assistant.tenureStartYear, 1937);
    expect(find.text('Era 2 — 1937 to 1949'), findsOneWidget);

    // The report card now reads the new era, with the closed
    // era standing in its own list.
    await tester.ensureVisible(find.text('The Era Report Card'));
    await tester.tap(find.text('The Era Report Card'));
    await _settleUntilLong(
      tester,
      () => find.byType(EraReportCardPage).evaluate().isNotEmpty,
    );
    expect(
      find.textContaining('The era opened January 4, 1937'),
      findsOneWidget,
    );
    await tester.ensureVisible(find.text('Era 1 Report Card'));
    await tester.tap(find.text('Era 1 Report Card'));
    await _settleUntilLong(
      tester,
      () => find.textContaining('retired at the turn').evaluate().isNotEmpty,
    );
    expect(find.textContaining('retired at the turn'), findsWidgets);
  });

  // The rivals (Decisions 23 and 88, the rivals build): the
  // roster parses strictly, the dealing seats the player's
  // count deterministically from the run's seed — none, some,
  // and the full ten — the street round-trips through the one
  // save chain, and a rivals file written before a field
  // existed reads it at its standing default.
  test('The street is dealt deterministically and saves whole', () async {
    final RivalRoster rivalRoster = parseRivalRoster(
      File('assets/clients/era1-rivals.json').readAsStringSync(),
    );
    const GameDate opened = GameDate(year: 1926, month: 1, day: 2);

    final RivalsState none = seatRivals(
      roster: rivalRoster,
      firmSeed: 42,
      count: 0,
      seatedOn: opened,
    );
    expect(none.houses, isEmpty);
    expect(none.chosenCount, 0);
    expect(none.hasRivals, isFalse);

    final RivalsState three = seatRivals(
      roster: rivalRoster,
      firmSeed: 42,
      count: 3,
      seatedOn: opened,
    );
    expect(three.houses, hasLength(3));
    final RivalsState threeAgain = seatRivals(
      roster: rivalRoster,
      firmSeed: 42,
      count: 3,
      seatedOn: opened,
    );
    expect(threeAgain.houses, three.houses);
    expect(threeAgain.encodeCanonical(), three.encodeCanonical());

    final RivalsState ten = seatRivals(
      roster: rivalRoster,
      firmSeed: 42,
      count: 10,
      seatedOn: opened,
    );
    expect(ten.houses, hasLength(10));
    expect(
      ten.houses.map((RivalHouse house) => house.id).toSet(),
      hasLength(10),
    );
    // A count past the choice's range seats the range's end.
    expect(
      seatRivals(
        roster: rivalRoster,
        firmSeed: 42,
        count: 14,
        seatedOn: opened,
      ).houses,
      hasLength(10),
    );

    // The inheritance dealing is as deterministic as the
    // seating: the same departure in the same run names the
    // same house, and no departure names a house off the
    // street.
    final RivalHouse? picked = inheritingHouse(
      rivals: three,
      firmSeed: 42,
      key: 'declined-billy-durand-1926-6-2',
    );
    expect(picked, isNotNull);
    expect(three.houseFor(picked!.id), picked);
    expect(
      inheritingHouse(
        rivals: three,
        firmSeed: 42,
        key: 'declined-billy-durand-1926-6-2',
      ),
      picked,
    );
    expect(
      inheritingHouse(rivals: none, firmSeed: 42, key: 'anything'),
      isNull,
    );
    expect(inheritingHouse(rivals: null, firmSeed: 42, key: 'x'), isNull);

    // The save chain: the street, with an inheritance in its
    // ledger, writes through the session and reads back whole.
    final Directory documents = Directory.systemTemp.createTempSync(
      'stocks-dynasty-rivals-',
    );
    addTearDown(() {
      if (documents.existsSync()) {
        documents.deleteSync(recursive: true);
      }
    });
    final MarketDataPack pack = const PackLoader().loadFromJsonString(
      File('assets/packs/starter-1926-h1.json').readAsStringSync(),
    );
    final GameEngine engine = _foundingEngine(pack);
    final SaveServices services = SaveServices.inDirectory(documents);
    final FirmSession session = FirmSession(
      engine: engine,
      firmName: 'Test and Co.',
      firmID: 'firm-test00000008',
      services: services,
    );
    recordInheritance(
      rivals: three,
      house: picked,
      date: const GameDate(year: 1926, month: 6, day: 2),
      kind: RivalInheritanceKind.circleDeclined,
      subjectName: 'Billy Durand',
    );
    session.rivals = three;
    await session.saveNow();
    final RivalsState restored = await services.store.loadRivalsState(
      'firm-test00000008',
    );
    expect(restored.encodeCanonical(), three.encodeCanonical());
    expect(restored.inheritances.single.rivalID, picked.id);

    // A street written before the ledger existed reads it as
    // empty, and one written before the count was kept reads
    // the count as none.
    final Map<String, Object?> json =
        parseJson(three.encodeCanonical()) as Map<String, Object?>;
    json.remove('houses');
    json.remove('inheritances');
    json.remove('chosenCount');
    final RivalsState older = RivalsState.fromJson(json);
    expect(older.houses, isEmpty);
    expect(older.inheritances, isEmpty);
    expect(older.chosenCount, 0);
  });

  // Inheritance of neglect (Decision 88): a declined meeting
  // names its house — in the memorandum the departure already
  // writes, in the circle's own record of the withdrawal, and
  // in the street's ledger — deterministically; and with no
  // rivals seated the departure stands exactly as it stood
  // before this build, to another house, unnamed.
  test('A declined meeting names its house, or none stands', () {
    final CircleRoster circleRoster = parseCircleRoster(
      File('assets/clients/era1-circle.json').readAsStringSync(),
    );
    final RivalRoster rivalRoster = parseRivalRoster(
      File('assets/clients/era1-rivals.json').readAsStringSync(),
    );
    final LineBanks banks = parseLineBanks(
      File('assets/text/era1-line-banks.json').readAsStringSync(),
    );
    const GameDate opened = GameDate(year: 1926, month: 1, day: 2);
    final CircleInvestor durand = circleRoster.forInvestor('billy-durand')!;

    (InnerCircleState, MessageTrayState, RivalsState) arrange(int count) {
      final InnerCircleState circle = seedInnerCircle(openedOn: opened);
      circle.meetableSince['billy-durand'] = opened;
      final MessageTrayState tray = seedMessageTray(openedOn: opened);
      final RivalsState rivals = seatRivals(
        roster: rivalRoster,
        firmSeed: 42,
        count: count,
        seatedOn: opened,
      );
      return (circle, tray, rivals);
    }

    final (InnerCircleState circle, MessageTrayState tray, RivalsState rivals) =
        arrange(3);
    final RivalHouse? house = declineCircleMeeting(
      circle: circle,
      investor: durand,
      today: opened,
      tray: tray,
      banks: banks,
      firmSeed: 42,
      rivals: rivals,
    );
    expect(house, isNotNull);
    expect(rivals.houseFor(house!.id), house);
    expect(circle.withdrawnTo['billy-durand'], house.id);
    final TrayItem memo = tray.itemFor('memo-circle-declined-billy-durand')!;
    expect(memo.subject, 'A Meeting Declined');
    expect(memo.body, contains(house.name));
    expect(rivals.inheritances, hasLength(1));
    expect(
      rivals.inheritances.single.kind,
      RivalInheritanceKind.circleDeclined,
    );
    expect(rivals.inheritances.single.rivalID, house.id);
    expect(rivals.inheritances.single.subjectName, durand.name);

    // The same decline in the same run names the same house.
    final (
      InnerCircleState circle2,
      MessageTrayState tray2,
      RivalsState rivals2,
    ) = arrange(
      3,
    );
    final RivalHouse? house2 = declineCircleMeeting(
      circle: circle2,
      investor: durand,
      today: opened,
      tray: tray2,
      banks: banks,
      firmSeed: 42,
      rivals: rivals2,
    );
    expect(house2, house);
    expect(tray2.itemFor('memo-circle-declined-billy-durand')!.body, memo.body);

    // No rivals seated: the departure stands as it always has.
    final (
      InnerCircleState circle0,
      MessageTrayState tray0,
      RivalsState rivals0,
    ) = arrange(
      0,
    );
    final RivalHouse? noHouse = declineCircleMeeting(
      circle: circle0,
      investor: durand,
      today: opened,
      tray: tray0,
      banks: banks,
      firmSeed: 42,
      rivals: rivals0,
    );
    expect(noHouse, isNull);
    expect(circle0.withdrawnTo, isEmpty);
    expect(rivals0.inheritances, isEmpty);
    expect(
      tray0.itemFor('memo-circle-declined-billy-durand')!.body,
      contains('has taken his account to another house for now'),
    );
  });

  // An emptied regard (Decision 88): the month's judgment
  // closes the account, and the closing names its house in
  // the account's own history, in the memorandum, in the
  // circle's record, and in the ledger.
  test('An emptied regard names the house it went to', () {
    final ClientRoster roster = parseClientRoster(
      File('assets/clients/era1-clients.json').readAsStringSync(),
    );
    final CircleRoster circleRoster = parseCircleRoster(
      File('assets/clients/era1-circle.json').readAsStringSync(),
    );
    final RivalRoster rivalRoster = parseRivalRoster(
      File('assets/clients/era1-rivals.json').readAsStringSync(),
    );
    final LineBanks banks = parseLineBanks(
      File('assets/text/era1-line-banks.json').readAsStringSync(),
    );
    final MarketDataPack pack = const PackLoader().loadFromJsonString(
      File('assets/packs/starter-1926-h1.json').readAsStringSync(),
    );
    final GameEngine engine = _foundingEngine(pack);
    const GameDate opened = GameDate(year: 1926, month: 1, day: 2);
    final ClientBookState book = ClientBookState(
      openedOn: opened,
      difficulty: 'standard',
      clients: <ClientAccountState>[],
      pooled: PooledBookState(
        clientCount: 20,
        combinedFundsCents: 600000,
        standing: 60,
      ),
    );
    final MessageTrayState tray = seedMessageTray(openedOn: opened);
    final InnerCircleState circle = seedInnerCircle(openedOn: opened);
    final RivalsState rivals = seatRivals(
      roster: rivalRoster,
      firmSeed: 42,
      count: 3,
      seatedOn: opened,
    );
    final CircleInvestor durand = circleRoster.forInvestor('billy-durand')!;
    acceptCircleMeeting(
      circle: circle,
      investor: durand,
      today: opened,
      tray: tray,
      banks: banks,
      firmSeed: 42,
      firmName: 'Test and Co.',
    );
    final CircleMemberState member = circle.memberFor('billy-durand')!;
    member.account.standing = 0;

    bool reconcile(GameDate today) {
      return reconcileInnerCircle(
        circle: circle,
        circleRoster: circleRoster,
        book: book,
        clientRoster: roster,
        tray: tray,
        banks: banks,
        engine: engine,
        house: null,
        bankruptcy: null,
        today: today,
        rivals: rivals,
      );
    }

    // February seats the month silently; March judges, and
    // the emptied regard closes the account to a named house.
    reconcile(const GameDate(year: 1926, month: 2, day: 2));
    expect(member.account.isClosed, isFalse);
    reconcile(const GameDate(year: 1926, month: 3, day: 2));
    expect(member.account.isClosed, isTrue);
    final String? houseID = circle.withdrawnTo['billy-durand'];
    expect(houseID, isNotNull);
    final RivalHouse house = rivals.houseFor(houseID!)!;
    expect(
      member.account.history.last.text,
      'His regard emptied, and he took his account to ${house.name}.',
    );
    expect(
      tray.itemFor('memo-circle-emptied-billy-durand-1926-3')!.body,
      contains('taken his business to ${house.name}'),
    );
    expect(rivals.inheritances, hasLength(1));
    expect(rivals.inheritances.single.kind, RivalInheritanceKind.circleEmptied);
    expect(rivals.inheritances.single.rivalID, house.id);
  });

  // An introduction missed (Decision 88): an investor left
  // waiting past the delay grace takes his account to a named
  // house, and the memorandum, the circle's record, and the
  // ledger all carry the naming.
  test('An introduction missed names the house it went to', () {
    final ClientRoster roster = parseClientRoster(
      File('assets/clients/era1-clients.json').readAsStringSync(),
    );
    final CircleRoster circleRoster = parseCircleRoster(
      File('assets/clients/era1-circle.json').readAsStringSync(),
    );
    final RivalRoster rivalRoster = parseRivalRoster(
      File('assets/clients/era1-rivals.json').readAsStringSync(),
    );
    final LineBanks banks = parseLineBanks(
      File('assets/text/era1-line-banks.json').readAsStringSync(),
    );
    final MarketDataPack pack = const PackLoader().loadFromJsonString(
      File('assets/packs/starter-1926-h1.json').readAsStringSync(),
    );
    final GameEngine engine = _foundingEngine(pack);
    const GameDate opened = GameDate(year: 1926, month: 1, day: 2);
    // Sloane stands in the book at the bridge standing, so
    // Barook — who bridges through him — stands meetable.
    final ClientBookState book = ClientBookState(
      openedOn: opened,
      difficulty: 'standard',
      clients: <ClientAccountState>[
        ClientAccountState(
          clientID: 'alfred-sloane',
          joinedOn: opened,
          standing: 60,
          cashCents: 100000,
        ),
      ],
      pooled: PooledBookState(
        clientCount: 20,
        combinedFundsCents: 600000,
        standing: 60,
      ),
    );
    final MessageTrayState tray = seedMessageTray(openedOn: opened);
    final InnerCircleState circle = seedInnerCircle(openedOn: opened);
    final RivalsState rivals = seatRivals(
      roster: rivalRoster,
      firmSeed: 42,
      count: 3,
      seatedOn: opened,
    );
    final CircleInvestor barook = circleRoster.forInvestor('bernard-barook')!;

    bool reconcile(GameDate today) {
      return reconcileInnerCircle(
        circle: circle,
        circleRoster: circleRoster,
        book: book,
        clientRoster: roster,
        tray: tray,
        banks: banks,
        engine: engine,
        house: null,
        bankruptcy: null,
        today: today,
        rivals: rivals,
      );
    }

    // The founding morning stamps him meetable; left waiting
    // past the grace, he goes — to a named house.
    reconcile(opened);
    expect(circle.meetableSince['bernard-barook'], opened);
    reconcile(const GameDate(year: 1926, month: 4, day: 15));
    expect(circle.meetableSince.containsKey('bernard-barook'), isFalse);
    final String? houseID = circle.withdrawnTo['bernard-barook'];
    expect(houseID, isNotNull);
    final RivalHouse house = rivals.houseFor(houseID!)!;
    final TrayItem memo = tray.itemFor(
      'memo-circle-missed-bernard-barook-192604',
    )!;
    expect(memo.subject, 'An Introduction Missed');
    expect(memo.body, contains('has taken his account to ${house.name}'));
    expect(
      rivals.inheritances.any(
        (RivalInheritance entry) =>
            entry.kind == RivalInheritanceKind.circleMissed &&
            entry.rivalID == house.id &&
            entry.subjectName == barook.name,
      ),
      isTrue,
    );
  });

  // The pooled book's drift (Decisions 44 and 88): the one
  // neglect departure of the client book names its house in
  // the memorandum it already writes, and the ledger keeps
  // the count; with no rivals seated the drift stands as it
  // always has, away to no named house.
  test('The pooled drift names its house, or none stands', () {
    final ClientRoster roster = parseClientRoster(
      File('assets/clients/era1-clients.json').readAsStringSync(),
    );
    final RivalRoster rivalRoster = parseRivalRoster(
      File('assets/clients/era1-rivals.json').readAsStringSync(),
    );
    final LineBanks banks = parseLineBanks(
      File('assets/text/era1-line-banks.json').readAsStringSync(),
    );
    const GameDate opened = GameDate(year: 1926, month: 1, day: 2);

    (HouseState, ClientBookState, MessageTrayState) arrange() {
      final HouseState house = HouseState(
        openedOn: opened,
        lastSettledOn: opened,
        brokers: <StaffBroker>[
          StaffBroker(
            brokerID: kHeadBrokerID,
            name: 'Elias Chen',
            isHeadBroker: true,
          ),
        ],
      );
      final ClientBookState book = ClientBookState(
        openedOn: opened,
        difficulty: 'standard',
        clients: <ClientAccountState>[],
        pooled: PooledBookState(
          clientCount: 32,
          combinedFundsCents: 32 * kPooledFundsPerClientCents,
          standing: 60,
        ),
      );
      final MessageTrayState tray = seedMessageTray(openedOn: opened);
      return (house, book, tray);
    }

    final (HouseState house, ClientBookState book, MessageTrayState tray) =
        arrange();
    final RivalsState rivals = seatRivals(
      roster: rivalRoster,
      firmSeed: 42,
      count: 3,
      seatedOn: opened,
    );
    reconcileStaffing(
      house: house,
      book: book,
      roster: roster,
      today: opened,
      tray: tray,
      banks: banks,
      firmSeed: 42,
      rivals: rivals,
    );
    expect(book.pooled.clientCount, 32);
    reconcileStaffing(
      house: house,
      book: book,
      roster: roster,
      today: const GameDate(year: 1926, month: 2, day: 2),
      tray: tray,
      banks: banks,
      firmSeed: 42,
      rivals: rivals,
    );
    expect(book.pooled.clientCount, 30);
    expect(rivals.inheritances, hasLength(1));
    final RivalInheritance drift = rivals.inheritances.single;
    expect(drift.kind, RivalInheritanceKind.pooledDrift);
    expect(drift.count, 2);
    final RivalHouse driftHouse = rivals.houseFor(drift.rivalID)!;
    expect(
      tray.itemFor('memo-pooled-drift-1926-02')!.body,
      contains('drifted away this month, to ${driftHouse.name}.'),
    );

    // No rivals seated: the same drift, to no named house.
    final (HouseState house0, ClientBookState book0, MessageTrayState tray0) =
        arrange();
    reconcileStaffing(
      house: house0,
      book: book0,
      roster: roster,
      today: opened,
      tray: tray0,
      banks: banks,
      firmSeed: 42,
    );
    reconcileStaffing(
      house: house0,
      book: book0,
      roster: roster,
      today: const GameDate(year: 1926, month: 2, day: 2),
      tray: tray0,
      banks: banks,
      firmSeed: 42,
    );
    expect(book0.pooled.clientCount, 30);
    expect(
      tray0.itemFor('memo-pooled-drift-1926-02')!.body,
      contains('drifted away this month. The book now counts'),
    );
  });

  // The Other Houses page states the street from real state:
  // the seated houses by name and repute, and under one of
  // them the inheritance the ledger carries; an empty street
  // seated from a standing save says so in its own words.
  testWidgets('The Other Houses page states the street as it stands', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final Directory documents = Directory.systemTemp.createTempSync(
      'stocks-dynasty-rivals-page-',
    );
    addTearDown(() {
      if (documents.existsSync()) {
        documents.deleteSync(recursive: true);
      }
    });
    final MarketDataPack pack = const PackLoader().loadFromJsonString(
      File('assets/packs/starter-1926-h1.json').readAsStringSync(),
    );
    final GameEngine engine = _foundingEngine(pack);
    final FirmSession session = FirmSession(
      engine: engine,
      firmName: 'Chen & Co.',
      firmID: 'firm-test00000009',
      services: SaveServices.inDirectory(documents),
    );
    final RivalRoster rivalRoster = parseRivalRoster(
      File('assets/clients/era1-rivals.json').readAsStringSync(),
    );
    final RivalsState rivals = seatRivals(
      roster: rivalRoster,
      firmSeed: 42,
      count: 3,
      seatedOn: const GameDate(year: 1926, month: 1, day: 2),
    );
    recordInheritance(
      rivals: rivals,
      house: rivals.houses.first,
      date: const GameDate(year: 1926, month: 3, day: 2),
      kind: RivalInheritanceKind.circleDeclined,
      subjectName: 'Billy Durand',
    );
    session.rivals = rivals;

    await tester.pumpWidget(MaterialApp(home: RivalsPage(session: session)));
    await _settleUntil(
      tester,
      () => find.text(rivals.houses.first.name).evaluate().isNotEmpty,
    );
    for (final RivalHouse house in rivals.houses) {
      expect(find.text(house.name), findsOneWidget);
      expect(find.textContaining('The street holds them at'), findsWidgets);
    }
    expect(
      find.textContaining(
        'Billy Durand came to them in March 1926, when a meeting '
        'was declined.',
      ),
      findsOneWidget,
    );
    expect(
      find.textContaining('Nothing of this firm\'s has come to them.'),
      findsWidgets,
    );

    // An empty street, seated at a restore from the standing
    // save's own count, states its standing plainly.
    session.rivals = seatRivals(
      roster: rivalRoster,
      firmSeed: 42,
      count: 0,
      seatedOn: const GameDate(year: 1926, month: 1, day: 2),
      fromStandingConfig: true,
    );
    await tester.pumpWidget(MaterialApp(home: RivalsPage(session: session)));
    await _settleUntil(
      tester,
      () => find
          .textContaining('founded before the street was dealt')
          .evaluate()
          .isNotEmpty,
    );
    expect(
      find.textContaining('its save carries no rivals, so none stand'),
      findsOneWidget,
    );
  });

  // The assistant states the rivals from real state (Decision
  // 97): her Other Houses answer names the seated street and
  // what neglect has sent it, read from the rivals' state.
  testWidgets('The assistant states the other houses from the record', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final Directory documents = Directory.systemTemp.createTempSync(
      'stocks-dynasty-rivals-talk-',
    );
    addTearDown(() {
      if (documents.existsSync()) {
        documents.deleteSync(recursive: true);
      }
    });
    final MarketDataPack pack = const PackLoader().loadFromJsonString(
      File('assets/packs/starter-1926-h1.json').readAsStringSync(),
    );
    final GameEngine engine = _foundingEngine(pack);
    final FirmSession session = FirmSession(
      engine: engine,
      firmName: 'Chen & Co.',
      firmID: 'firm-test00000010',
      services: SaveServices.inDirectory(documents),
    );
    session.clientBook = ClientBookState(
      openedOn: const GameDate(year: 1926, month: 1, day: 2),
      difficulty: 'standard',
      clients: <ClientAccountState>[],
      pooled: PooledBookState(
        clientCount: 20,
        combinedFundsCents: 600000,
        standing: 60,
      ),
    );
    session.messageTray = seedMessageTray(
      openedOn: const GameDate(year: 1926, month: 1, day: 2),
    );
    final RivalRoster rivalRoster = parseRivalRoster(
      File('assets/clients/era1-rivals.json').readAsStringSync(),
    );
    final RivalsState rivals = seatRivals(
      roster: rivalRoster,
      firmSeed: 42,
      count: 3,
      seatedOn: const GameDate(year: 1926, month: 1, day: 2),
    );
    recordInheritance(
      rivals: rivals,
      house: rivals.houses.first,
      date: const GameDate(year: 1926, month: 3, day: 2),
      kind: RivalInheritanceKind.circleMissed,
      subjectName: 'Bernard Barook',
    );
    session.rivals = rivals;

    await tester.pumpWidget(
      MaterialApp(home: AssistantConversationPage(session: session)),
    );
    await _settleUntilLong(
      tester,
      () => find.text('The Other Houses').evaluate().isNotEmpty,
    );
    await tester.tap(find.text('The Other Houses'));
    await _settleUntilLong(
      tester,
      () => find
          .textContaining('The street against the firm:')
          .evaluate()
          .isNotEmpty,
    );
    expect(
      find.textContaining('${rivals.houses.first.name} stands at'),
      findsOneWidget,
    );
    expect(
      find.textContaining(
        'What neglect has sent them: ${rivals.houses.first.name} took '
        'Bernard Barook in March 1926.',
      ),
      findsOneWidget,
    );
  });

  // The difficulty wiring (Decisions 11 and 18): the posture
  // statement reads each difficulty its own figures from the
  // seated difficulty itself — capital and guidance move with
  // the posture and with nothing else, and the failure
  // reading moves with neither: insolvency alone judges the
  // firm, at every posture alike, no reserve standing
  // anywhere in it (Decision 102).
  test('The posture statement reads each difficulty its own figures', () {
    expect(postureWord(Difficulty.classroom), 'Classroom');
    expect(postureWord(Difficulty.standard), 'Standard');
    expect(postureWord(Difficulty.hardcore), 'Hardcore');

    final String classroom = postureOfficeStatement(Difficulty.classroom);
    expect(classroom, contains('the Classroom posture'));
    expect(classroom, contains('founded with \$25,000 of firm capital'));
    expect(classroom, contains('guidance stands at its fullest'));
    expect(classroom, contains('insolvency alone judges it'));
    expect(classroom, isNot(contains('reserve')));
    expect(classroom, contains('chosen at the founding and does not change'));

    final String standard = postureOfficeStatement(Difficulty.standard);
    expect(standard, contains('the Standard posture'));
    expect(standard, contains('founded with \$14,000 of firm capital'));
    expect(standard, contains('guidance stands at its standard measure'));
    expect(standard, contains('insolvency alone judges it'));
    expect(standard, isNot(contains('reserve')));

    final String hardcore = postureOfficeStatement(Difficulty.hardcore);
    expect(hardcore, contains('the Hardcore posture'));
    expect(hardcore, contains('founded with \$14,000 of firm capital'));
    expect(hardcore, contains('guidance stands at its quietest'));
    expect(hardcore, contains('insolvency alone judges it'));
    expect(hardcore, isNot(contains('reserve')));
  });

  // The office states the posture it was founded under: a
  // Classroom founding stands in the office with its own
  // capital and its own terms, and no other posture's figures.
  testWidgets('The office states the Classroom posture it was founded under', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    _tempSaveFolder(tester);

    await tester.pumpWidget(const StocksDynastyApp());
    await tester.tap(find.text('New Firm'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Next'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Done'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Classroom'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Classroom'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ElevatedButton, 'Chen & Co.'));
    await tester.pumpAndSettle();
    // The century: stood on the Real World set by the
    // founding state's own field (see
    // _standFoundingOnRealWorld).
    await _standFoundingOnRealWorld(tester);
    await tester.ensureVisible(find.text('Open the Office'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Open the Office'));
    await _awaitFoundingPaper(tester);
    expect(find.byType(NewspaperPage), findsOneWidget);
    await _dismissPaperIfStanding(tester);
    expect(find.byType(OfficePage), findsOneWidget);

    // The line stands with the firm's standing facts, and the
    // terms under the lines carry the posture's own figures:
    // the capital it was founded with, the fullest guidance,
    // and what a failure would leave it.
    expect(find.text('Difficulty'), findsOneWidget);
    expect(find.text('Classroom'), findsOneWidget);
    expect(find.text('\$25,000'), findsOneWidget);
    expect(
      find.textContaining('founded with \$25,000 of firm capital'),
      findsOneWidget,
    );
    expect(
      find.textContaining('guidance stands at its fullest'),
      findsOneWidget,
    );
    expect(find.textContaining('insolvency alone judges it'), findsOneWidget);
    expect(find.textContaining('does not change'), findsOneWidget);
    expect(find.textContaining('\$5,000'), findsNothing);
  });

  // The same office under a Hardcore founding states the
  // Hardcore terms — the posture-blind path that should differ
  // and does: less capital, the quietest guidance, and the
  // same insolvency reading every posture carries.
  testWidgets('The office states the Hardcore posture it was founded under', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    _tempSaveFolder(tester);

    await tester.pumpWidget(const StocksDynastyApp());
    await tester.tap(find.text('New Firm'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Next'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Next'));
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
    // The century: stood on the Real World set by the
    // founding state's own field (see
    // _standFoundingOnRealWorld).
    await _standFoundingOnRealWorld(tester);
    await tester.ensureVisible(find.text('Open the Office'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Open the Office'));
    await _awaitFoundingPaper(tester);
    expect(find.byType(NewspaperPage), findsOneWidget);
    await _dismissPaperIfStanding(tester);
    expect(find.byType(OfficePage), findsOneWidget);

    expect(find.text('Difficulty'), findsOneWidget);
    expect(find.text('Hardcore'), findsOneWidget);
    expect(find.text('\$14,000'), findsOneWidget);
    expect(
      find.textContaining('founded with \$14,000 of firm capital'),
      findsOneWidget,
    );
    expect(
      find.textContaining('guidance stands at its quietest'),
      findsOneWidget,
    );
    expect(find.textContaining('insolvency alone judges it'), findsOneWidget);
    expect(find.textContaining('\$25,000'), findsNothing);
  });

  // The assistant states the posture from the record she
  // keeps (Decision 97): under a Hardcore seating her answer
  // carries the posture's own capital, its founding book's
  // shape from the roster record, and what a failure would
  // leave the firm.
  testWidgets('The assistant states the posture from the record', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final Directory documents = Directory.systemTemp.createTempSync(
      'stocks-dynasty-posture-talk-',
    );
    addTearDown(() {
      if (documents.existsSync()) {
        documents.deleteSync(recursive: true);
      }
    });
    final MarketDataPack pack = const PackLoader().loadFromJsonString(
      File('assets/packs/starter-1926-h1.json').readAsStringSync(),
    );
    final GameEngine engine = _foundingEngineWithDifficulty(
      pack,
      Difficulty.hardcore,
    );
    final FirmSession session = FirmSession(
      engine: engine,
      firmName: 'Chen & Co.',
      firmID: 'firm-test00000011',
      services: SaveServices.inDirectory(documents),
    );
    final ClientRoster roster = parseClientRoster(
      File('assets/clients/era1-clients.json').readAsStringSync(),
    );
    session.clientBook = seedClientBook(
      roster: roster,
      difficulty: Difficulty.hardcore,
      openedOn: const GameDate(year: 1926, month: 1, day: 2),
    );
    session.messageTray = seedMessageTray(
      openedOn: const GameDate(year: 1926, month: 1, day: 2),
    );

    await tester.pumpWidget(
      MaterialApp(home: AssistantConversationPage(session: session)),
    );
    await _settleUntilLong(
      tester,
      () => find.text('The Firm\u2019s Posture').evaluate().isNotEmpty,
    );
    await tester.tap(find.text('The Firm\u2019s Posture'));
    await _settleUntilLong(
      tester,
      () => find
          .textContaining('stands under the Hardcore posture')
          .evaluate()
          .isNotEmpty,
    );
    expect(
      find.textContaining('founded with \$14,000 of firm capital'),
      findsOneWidget,
    );
    expect(
      find.textContaining(
        'Its book opened with 2 key clients and 12 pooled households',
      ),
      findsOneWidget,
    );
    expect(
      find.textContaining('My guidance stands at its quietest'),
      findsOneWidget,
    );
    expect(find.textContaining('insolvency alone judges it'), findsOneWidget);
    expect(
      find.textContaining('The posture does not change in play'),
      findsOneWidget,
    );
  });

  // A restored firm keeps the posture it was founded under:
  // the difficulty rides the save in the config, and the
  // restored engine seats the same capital the founding did.
  testWidgets('A restored firm keeps the posture it was founded under', (
    WidgetTester tester,
  ) async {
    final Directory documents = Directory.systemTemp.createTempSync(
      'stocks-dynasty-posture-save-',
    );
    addTearDown(() {
      if (documents.existsSync()) {
        documents.deleteSync(recursive: true);
      }
    });
    late final GameSave restored;
    await tester.runAsync(() async {
      final MarketDataPack pack = await loadStarterPack();
      final GameEngine engine = _foundingEngineWithDifficulty(
        pack,
        Difficulty.hardcore,
      );
      final GameSave save = engine.makeSave(
        firmID: 'firm-test00000012',
        firmName: 'Chen & Co.',
      );
      await FirmSaveStore.inDirectory(documents).saveFirm(save);
      restored = await FirmSaveStore.inDirectory(documents)
          .loadFirm('firm-test00000012');
    });
    expect(restored.config.difficulty, Difficulty.hardcore);
    expect(
      restored.firmPortfolio.cashCents,
      Difficulty.hardcore.startingCapitalCents,
    );
  });

  // The founding choice (Decision 23): the naming page's
  // count stands in the run — a founding that picks three
  // houses writes a street of three to the rivals file, and
  // the office's Other Houses door opens on those very names.
  testWidgets('The founding seats the street the player chose', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final Directory documents = _tempSaveFolder(tester);

    await tester.pumpWidget(const StocksDynastyApp());
    await tester.tap(find.text('New Firm'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Next'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Done'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ElevatedButton, 'Chen & Co.'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('3'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('3'));
    await tester.pumpAndSettle();
    // The century: stood on the Real World set by the
    // founding state's own field (see
    // _standFoundingOnRealWorld).
    await _standFoundingOnRealWorld(tester);
    await tester.ensureVisible(find.text('Open the Office'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Open the Office'));
    await _awaitFoundingPaper(tester);
    expect(find.byType(NewspaperPage), findsOneWidget);
    await _dismissPaperIfStanding(tester);
    expect(find.byType(OfficePage), findsOneWidget);

    await _settleUntilLong(tester, () => _rivalsStateOnDisk(documents) != null);
    final RivalsState street = _rivalsStateOnDisk(documents)!;
    expect(street.chosenCount, 3);
    expect(street.houses, hasLength(3));
    expect(street.seatedFromStandingConfig, isFalse);

    await tester.ensureVisible(find.text('The Other Houses'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('The Other Houses'));
    await _settleUntil(
      tester,
      () => find.byType(RivalsPage).evaluate().isNotEmpty,
    );
    for (final RivalHouse house in street.houses) {
      expect(find.text(house.name), findsOneWidget);
    }
  });

  test('The portrait presets stand distinct in their drawing facts', () {
    // Mockup 21's production note: the picker row's faces are
    // kept distinct from one another. The drawing-fact bundle a
    // preset carries — skin tone, face shape, glasses, mustache,
    // and its default hair and outfit — names no other preset.
    final Set<String> bundles = <String>{};
    for (final PortraitPreset preset in kPortraitPresets) {
      final String bundle = <Object?>[
        preset.skinTone,
        preset.faceShape,
        preset.glasses,
        preset.mustache,
        preset.defaultHairStyle,
        preset.defaultHairColor,
        preset.defaultOutfit,
      ].join('|');
      expect(bundles.add(bundle), isTrue, reason: preset.description);
    }
    expect(bundles, hasLength(kPortraitPresets.length));
    // The row spans more than one face construction, and the
    // mustache of the approved sample stands on the row: on the
    // hero man's preset and the senior three-piece man's, and
    // nowhere else.
    expect(
      kPortraitPresets.map((PortraitPreset p) => p.faceShape).toSet(),
      hasLength(greaterThan(1)),
    );
    expect(
      kPortraitPresets
          .where((PortraitPreset p) => p.mustache)
          .map((PortraitPreset p) => p.description),
      containsAll(<String>[
        'Portrait: European American man with glasses',
        'Portrait: African American man with glasses',
      ]),
    );
    expect(
      kPortraitPresets.where((PortraitPreset p) => p.mustache),
      hasLength(2),
    );
    // A seated look stands on its own preset: the pair of
    // background and gender names it exactly.
    for (final PortraitPreset preset in kPortraitPresets) {
      final CharacterCustomization look = CharacterCustomization(
        displayName: 'Test Person',
        gender: preset.gender,
        ethnicBackground: preset.ethnicBackground,
        hairStyle: preset.defaultHairStyle,
        hairColor: preset.defaultHairColor,
        ageYears: 34,
        outfit: preset.defaultOutfit,
      );
      expect(portraitPresetFor(look), same(preset));
    }
  });

  test('Age writes on the same face by the one factor', () {
    // The age factor: nothing at twenty-eight and under, the
    // whole measure at sixty-eight and beyond, even between.
    expect(portraitAgeFactor(22), 0);
    expect(portraitAgeFactor(28), 0);
    expect(portraitAgeFactor(48), 0.5);
    expect(portraitAgeFactor(68), 1);
    expect(portraitAgeFactor(80), 1);
    // A young face keeps its chosen hair color exactly.
    final Color black = hairColorValue('Black');
    expect(portraitHairColorFor(black, 22), black);
    expect(portraitHairColorFor(black, 28), black);
    // The same head of hair, older: blended toward gray, and
    // further at sixty-two than at fifty — the aged look derives
    // from the founded look, never replaces it.
    final Color atFifty = portraitHairColorFor(black, 50);
    final Color atSixtyTwo = portraitHairColorFor(black, 62);
    expect(atFifty, isNot(black));
    expect(atSixtyTwo, isNot(atFifty));
    final Color gray = hairColorValue('Gray');
    double distanceToGray(Color color) {
      final double dr = (color.r - gray.r) * 255;
      final double dg = (color.g - gray.g) * 255;
      final double db = (color.b - gray.b) * 255;
      return dr * dr + dg * dg + db * db;
    }

    expect(distanceToGray(atSixtyTwo), lessThan(distanceToGray(atFifty)));
    expect(distanceToGray(atFifty), lessThan(distanceToGray(black)));
    // A color already gray lightens toward silver on the same
    // measure, rather than standing still.
    final Color silvered = portraitHairColorFor(gray, 68);
    expect(silvered, isNot(gray));
    expect(silvered.computeLuminance(), greaterThan(gray.computeLuminance()));
  });

  // The Credits page (Gregory's ruling, Dec 11, 2026; Mockup
  // 22): the record is composed of the standing carriers —
  // the entries' sources, the descriptions file, the deck,
  // the pack, and the engine's schedule — and shows the Era 1
  // set exactly, each citation stated once, in the ruled
  // order of groups.
  testWidgets('The credits record is composed of the standing carriers', (
    WidgetTester tester,
  ) async {
    late final CompanyDescriptions descriptions;
    late final NewsDeck deck;
    late final MarketDataPack pack;
    await tester.runAsync(() async {
      descriptions = await loadCompanyDescriptions();
      deck = await loadNewsDeck();
      pack = await loadStarterPack();
    });
    final CreditsRecord record = buildCreditsRecord(
      descriptions: descriptions,
      deck: deck,
      pack: pack,
    );
    expect(record.groups.map((CreditsGroup group) => group.heading), <String>[
      'Encyclopedia Entries',
      'Company Profiles',
      'News',
      'Stock Prices',
      'The Commission Schedule',
    ]);
    CreditsGroup group(String heading) {
      return record.groups.firstWhere(
        (CreditsGroup group) => group.heading == heading,
      );
    }

    expect(group('Encyclopedia Entries').citations, <String>[
      "Moody's Manual, 1926",
      'Commercial and Financial Chronicle, Oct 1926',
    ]);
    expect(
      group('Encyclopedia Entries').blocks.single.line,
      contains('rest on two records of the trade'),
    );
    expect(group('Company Profiles').citations, <String>[
      "Moody's Manual, 1926",
      'Commercial and Financial Chronicle, Jan 1926',
    ]);
    expect(
      group('Company Profiles').blocks.single.line,
      contains('thirty companies stand on the same pair of records'),
    );
    // The News group spans all nine decks since the Era 9
    // transition build (Dec 18, 2026): the later decks'
    // carriers stand in the record beside the Chronicle,
    // each source cited once with the run of its issues.
    expect(group('News').citations, hasLength(169));
    expect(
      group('News').citations.first,
      'Commercial and Financial Chronicle, Jan 2, 1926 – Jan 4, 2020',
    );
    expect(group('News').citations, contains('Maloney Act, Jun 25, 1938'));
    expect(
      group('News').citations,
      contains('SEC Net Capital Rule, Jan 2, 1943'),
    );
    expect(
      group('News').blocks.single.line,
      contains(
        '530 items from 467 issues of 169 '
        'chronicles of the trade',
      ),
    );
    expect(group('Stock Prices').citations, <String>[
      'The Annalist, 1926',
      'Commercial and Financial Chronicle, 1926',
      'New York Times, 1926',
    ]);
    expect(
      group('Stock Prices').blocks.single.line,
      contains('Three houses trade on the Curb'),
    );
    // No point in the shipped pack carries the cross-verified
    // or benchmark-derived status, so neither family stands.
    expect(group('Stock Prices').blocks, hasLength(1));
    expect(group('The Commission Schedule').citations, <String>['Jones, 2002']);
  });

  // The generation, not a list: a fixture pack shipping a
  // cross-verified point and a benchmark-derived point makes
  // both families appear in the Stock Prices group, named from
  // the citations the points themselves carry; a fixture
  // schedule's note names its own citation the same way.
  testWidgets('Fixture carriers raise the download-era families', (
    WidgetTester tester,
  ) async {
    final Company fixtureCompany = Company(
      id: 'fixture-company',
      name: 'Fixture Company',
      eraAbbreviation: 'FX',
      eraAbbreviationVerification: VerificationStatus.unverified,
      modernSymbol: 'FX',
      modernSymbolVerification: VerificationStatus.unverified,
      industry: 'Steel',
      listingDate: GameDate(year: 2001, month: 1, day: 2),
      delisting: null,
      note: 'A fixture company, for the credits tests alone.',
    );
    CrossVerifiedRoute route(String name) {
      return CrossVerifiedRoute(
        routeName: name,
        manifestEntryID: 'fixture-route',
        pinnedFile: 'fixture.csv',
        sha256: 'fixture-hash',
        vintageDate: '2026-12-08',
        series: 'Fixture close',
      );
    }

    final MarketDataPack fixturePack = MarketDataPack(
      packID: 'fixture-pack',
      packVersion: 1,
      companies: <Company>[fixtureCompany],
      series: <PriceSeries>[
        PriceSeries(
          companyID: 'fixture-company',
          points: <PricePoint>[
            PricePoint(
              date: GameDate(year: 2001, month: 6, day: 30),
              closeEighths: PriceEighths(800),
              verification: VerificationStatus.crossVerified,
              crossVerifiedCitation: CrossVerifiedCitation(
                routeA: route('Stooq'),
                routeB: route('Tiingo'),
                agreementEighths: 1,
                period: '2001-06',
              ),
            ),
            PricePoint(
              date: GameDate(year: 2001, month: 7, day: 31),
              closeEighths: PriceEighths(808),
              verification: VerificationStatus.benchmarkDerived,
              benchmarkCitation: const BenchmarkCitation(
                benchmarkName: 'Ken French Data Library',
                manifestEntryID: 'french-fixture',
                pinnedFile: 'french/fixture.csv',
                sha256: 'fixture-hash',
                series: 'Fixture series',
                period: '2001-07',
              ),
            ),
          ],
        ),
      ],
      events: const <MarketEvent>[],
      dataStatus: VerificationStatus.unverified,
    );
    final CompanyDescriptions fixtureDescriptions = CompanyDescriptions(
      <String, CompanyDescription>{
        'fixture-company': CompanyDescription(
          id: 'fixture-company',
          name: 'Fixture Company',
          asOf: GameDate(year: 2001, month: 1, day: 2),
          text: 'A fixture description.',
          citations: <String>['Fixture Source, 2001'],
        ),
      },
    );
    final NewsDeck fixtureDeck = NewsDeck(<NewsItem>[
      NewsItem(
        date: GameDate(year: 2001, month: 6, day: 30),
        kind: 'market',
        headline: 'A Fixture Headline',
        body: 'A fixture body.',
        companyIDs: const <String>[],
        citations: <String>['Fixture Chronicle, Jun 30, 2001'],
      ),
    ]);
    final CommissionSchedule fixtureSchedule = CommissionSchedule(
      revisions: <CommissionRevision>[
        CommissionRevision(
          effectiveFrom: GameDate(year: 2001, month: 1, day: 2),
          bands: const <CommissionBand>[
            CommissionBand(
              maxPriceEighths: null,
              fixedCents: 100,
              percentBasisPoints: 0,
            ),
          ],
          note: 'A fixture revision. Fixture (1999), Appendix A.',
        ),
      ],
    );
    final CreditsRecord record = buildCreditsRecord(
      descriptions: fixtureDescriptions,
      deck: fixtureDeck,
      pack: fixturePack,
      schedule: fixtureSchedule,
    );
    CreditsGroup group(String heading) {
      return record.groups.firstWhere(
        (CreditsGroup group) => group.heading == heading,
      );
    }

    expect(group('Company Profiles').citations, <String>[
      'Fixture Source, 2001',
    ]);
    expect(group('News').citations, <String>[
      'Fixture Chronicle, Jun 30, 2001',
    ]);
    final CreditsGroup prices = group('Stock Prices');
    expect(prices.citations, contains('The Annalist, 2001'));
    expect(prices.citations, contains('Stooq, 2026'));
    expect(prices.citations, contains('Tiingo, 2026'));
    expect(prices.citations, contains('Ken French Data Library, 2001'));
    expect(
      prices.blocks.map((CreditsBlock block) => block.line),
      contains(contains('cross-verified')),
    );
    expect(
      prices.blocks.map((CreditsBlock block) => block.line),
      contains(contains('benchmark-derived')),
    );
    expect(group('The Commission Schedule').citations, <String>[
      'Fixture, 1999',
    ]);
  });

  // The page itself, reached from the article page's footer —
  // the encyclopedia's own navigation — showing the Era 1 set
  // in the book's dress. A citation renders as a link only
  // where the project holds an address for its source: the
  // Moody's Manual and the Chronicle are links; The Annalist,
  // the New York Times, and Jones stand in plain type, never
  // dressed as links.
  testWidgets(
    'The credits page stands in the book and links only held addresses',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1440, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.runAsync(() async {
        await loadCompanyDescriptions();
        await loadNewsDeck();
        await loadStarterPack();
      });
      late final MarketDataPack pack;
      await tester.runAsync(() async {
        pack = await loadStarterPack();
      });
      final Company steel = pack.companies.firstWhere(
        (Company company) => company.id == 'united-states-steel',
      );

      await tester.pumpWidget(const StocksDynastyApp());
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
      final Finder door = find.byKey(
        const ValueKey<String>('ticket-company-detail'),
      );
      await tester.ensureVisible(door);
      await tester.pumpAndSettle();
      await tester.tap(door);
      await tester.pumpAndSettle();
      final Finder page = find.byType(CompanyDetailPage);
      expect(page, findsOneWidget);
      final Finder dividendLink = find.descendant(
        of: page,
        matching: find.text('Dividend'),
      );
      await tester.ensureVisible(dividendLink);
      await tester.pumpAndSettle();
      await tester.tap(dividendLink);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Read the Full Article'));
      await tester.pumpAndSettle();
      expect(find.byType(EncyclopediaArticlePage), findsOneWidget);

      // The footer's Credits plaque opens the page.
      final Finder articleList = find.descendant(
        of: find.byType(EncyclopediaArticlePage),
        matching: find.byType(ListView),
      );
      final Finder creditsPlaque = find.descendant(
        of: find.byType(EncyclopediaArticlePage),
        matching: find.text('Credits'),
      );
      for (int i = 0; i < 12 && creditsPlaque.evaluate().isEmpty; i++) {
        await tester.drag(articleList, const Offset(0, -420));
        await tester.pumpAndSettle();
      }
      await tester.ensureVisible(creditsPlaque);
      await tester.pumpAndSettle();
      await tester.tap(creditsPlaque);
      await tester.pumpAndSettle();
      expect(find.byType(EncyclopediaCreditsPage), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(EncyclopediaCreditsPage),
          matching: find.text('Credits'),
        ),
        findsOneWidget,
      );

      // The whole page, group by group, scrolled into view.
      final Finder creditsList = find.descendant(
        of: find.byType(EncyclopediaCreditsPage),
        matching: find.byType(ListView),
      );
      Future<void> reveal(Finder target) async {
        for (int i = 0; i < 16 && target.evaluate().isEmpty; i++) {
          await tester.drag(creditsList, const Offset(0, -420));
          await tester.pumpAndSettle();
        }
        // Widgets, not one widget: the Moody's citation stands
        // in two groups of the page, as the record carries it.
        expect(target, findsWidgets);
      }

      // Link and plain, both ways, checked while each citation
      // stands in view: a held destination renders the citation
      // as a button; an unheld source stands as plain text with
      // no button around it.
      void expectLinked(String citation) {
        expect(
          find.ancestor(
            of: find.text(citation).first,
            matching: find.byType(TextButton),
          ),
          findsOneWidget,
          reason: '$citation should render as a link',
        );
      }

      void expectPlain(String citation) {
        expect(
          find.ancestor(
            of: find.text(citation),
            matching: find.byType(TextButton),
          ),
          findsNothing,
          reason: '$citation should stand in plain type',
        );
      }

      await reveal(find.text('Encyclopedia Entries'));
      await reveal(find.text("Moody's Manual, 1926"));
      expectLinked("Moody's Manual, 1926");
      await reveal(find.text('Commercial and Financial Chronicle, Oct 1926'));
      expectLinked('Commercial and Financial Chronicle, Oct 1926');
      await reveal(find.text('Company Profiles'));
      await reveal(find.text('Commercial and Financial Chronicle, Jan 1926'));
      await reveal(find.text('News'));
      await reveal(
        find.text(
          'Commercial and Financial Chronicle, Jan 2, 1926 – Jan 4, 2020',
        ),
      );
      await reveal(find.text('Stock Prices'));
      await reveal(find.text('The Annalist, 1926'));
      expectPlain('The Annalist, 1926');
      await reveal(find.text('Commercial and Financial Chronicle, 1926'));
      expectLinked('Commercial and Financial Chronicle, 1926');
      await reveal(find.text('New York Times, 1926'));
      expectPlain('New York Times, 1926');
      await reveal(find.text('The Commission Schedule'));
      await reveal(find.text('Jones, 2002'));
      expectPlain('Jones, 2002');
    },
  );

  testWidgets('The core trading flow passes the accessibility guidelines', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final SemanticsHandle semantics = tester.ensureSemantics();

    await tester.pumpWidget(const StocksDynastyApp());
    await _foundAndOpenOffice(tester);

    await tester.ensureVisible(find.text('Trading Floor'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Trading Floor'));
    await tester.pumpAndSettle();

    // The mechanical gate of Decision 106 (the audit's
    // finding F12): the floor as it stands — board, firm bar,
    // and advance control — meets the text contrast and
    // labeled tap target guidelines, so a failure of the
    // F1 class fails here from now on, not at the next audit.
    await expectLater(tester, meetsGuideline(textContrastGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));

    // The ticket open on Steel, its figures and plaques
    // standing: the same gate over the flow's working state.
    final Finder steelRow = find.byKey(
      const ValueKey<String>('board-row-united-states-steel'),
    );
    await tester.ensureVisible(steelRow);
    await tester.pumpAndSettle();
    await tester.tap(steelRow);
    await tester.pumpAndSettle();
    await expectLater(tester, meetsGuideline(textContrastGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));

    // A trade made: its outcome stands in a live region, so
    // a screen reader hears the fill (finding F3).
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
    final Finder tradeMessage = find.textContaining('Bought 10 shares');
    expect(tradeMessage, findsOneWidget);
    expect(
      tester
          .getSemantics(tradeMessage)
          .getSemanticsData()
          .flagsCollection
          .isLiveRegion,
      isTrue,
      reason: 'the trade outcome is announced, not only printed',
    );

    // A step taken: the slip that reports it is a live region
    // too (finding F4) — the settle half of the flow speaks
    // its outcome as the trade half does.
    await _tapAdvance(tester);
    Finder slipLine = find.textContaining('touched the firm in this step');
    if (slipLine.evaluate().isEmpty) {
      slipLine = find.textContaining('Dividend Received');
    }
    expect(slipLine, findsOneWidget);
    expect(
      tester
          .getSemantics(slipLine)
          .getSemanticsData()
          .flagsCollection
          .isLiveRegion,
      isTrue,
      reason: 'the step report is announced, not only printed',
    );
    await expectLater(tester, meetsGuideline(textContrastGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    semantics.dispose();
  });

  testWidgets('Reduce Motion makes the page changes instant', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(() {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures();
    });

    await tester.pumpWidget(const StocksDynastyApp());
    await tester.tap(find.text('Settings'));
    await tester.pump();
    await tester.pump();

    // The wiring of Decision 106 (finding F8): with the
    // device's Reduce Motion standing on, the incoming page
    // carries no transition animation at all — no fade, no
    // scale — from its first frame.
    expect(find.byType(SettingsPage), findsOneWidget);
    expect(
      find.ancestor(
        of: find.byType(SettingsPage),
        matching: find.byType(FadeTransition),
      ),
      findsNothing,
    );
    expect(
      find.ancestor(
        of: find.byType(SettingsPage),
        matching: find.byType(ScaleTransition),
      ),
      findsNothing,
    );
    await tester.pumpAndSettle();
    // And the section states the standing facts, promising no
    // control it does not hold.
    expect(
      find.textContaining('Reduce Motion follows your device setting'),
      findsOneWidget,
    );
  });

  // The technology pass (0.4.x; Decision 107): the fixture
  // leases settle monthly beside the payroll — the ticker
  // service at its documented rate, stepping up at the
  // black-box conversion, a leased fixture for the whole
  // months the firm has held it — and a shortfall stands
  // owing in the open, paid first at the next settlement.
  test('The fixture leases settle monthly, and the conversion '
      'steps the ticker rent', () {
    final MarketDataPack pack = const PackLoader().loadFromJsonString(
      File('assets/packs/starter-1926-h1.json').readAsStringSync(),
    );
    final GameEngine engine = _foundingEngine(pack);
    const GameDate opened = GameDate(year: 1926, month: 1, day: 2);
    final HouseState house = seedHouseState(
      openedOn: opened,
      headBrokerName: 'Elias Chen',
    );

    // The founding morning: nothing falls due, and the lease
    // anchor seats at the opening.
    expect(
      settleFixtureLeases(engine: engine, house: house, today: opened),
      isNull,
    );
    expect(house.lastLeaseSettledOn, opened);

    // One month on: the ticker's lease alone, at the dome's
    // documented rate of $25.00.
    final LeaseSettlement first = settleFixtureLeases(
      engine: engine,
      house: house,
      today: const GameDate(year: 1926, month: 2, day: 2),
    )!;
    expect(first.months, 1);
    expect(first.chargedCents, 2500);
    expect(first.paidCents, 2500);
    expect(engine.firmPortfolio.cashCents, 1400000 - 2500);
    expect(
      house.lastLeaseSettledOn,
      const GameDate(year: 1926, month: 2, day: 2),
    );
    // The same morning again: no month is charged twice.
    expect(
      settleFixtureLeases(
        engine: engine,
        house: house,
        today: const GameDate(year: 1926, month: 2, day: 2),
      ),
      isNull,
    );

    // The Trans-Lux lease, taken in its year: nothing is
    // charged on the morning of the taking.
    final FixtureCatalogEntry transLux = fixtureCatalogEntry('trans-lux')!;
    const GameDate luxDay = GameDate(year: 1927, month: 2, day: 2);
    expect(
      buyFixture(engine: engine, house: house, entry: transLux, today: luxDay),
      FixturePurchaseOutcome.bought,
    );
    expect(engine.firmPortfolio.cashCents, 1400000 - 2500);
    expect(house.fixtureFor('trans-lux')?.monthlyLeaseCents, 5000);
    expect(house.fixtureFor('trans-lux')?.pricePaidCents, 0);

    // Twelve months settle together: the ticker at its rate
    // throughout, and the screen not yet charged — its first
    // whole month has not turned.
    final LeaseSettlement year = settleFixtureLeases(
      engine: engine,
      house: house,
      today: luxDay,
    )!;
    expect(year.months, 12);
    expect(year.chargedCents, 12 * 2500);
    expect(engine.firmPortfolio.cashCents, 1400000 - 2500 - 30000);

    // The next month carries both rents.
    final LeaseSettlement both = settleFixtureLeases(
      engine: engine,
      house: house,
      today: const GameDate(year: 1927, month: 3, day: 2),
    )!;
    expect(both.chargedCents, 2500 + 5000);
    expect(engine.firmPortfolio.cashCents, 1400000 - 2500 - 30000 - 7500);

    // The months between settle together at the standing
    // rates — the dome's ticker and the screen's lease.
    final LeaseSettlement span = settleFixtureLeases(
      engine: engine,
      house: house,
      today: const GameDate(year: 1930, month: 1, day: 2),
    )!;
    expect(span.months, 34);
    expect(span.chargedCents, 34 * 2500 + 34 * 5000);
    expect(engine.firmPortfolio.cashCents, 1360000 - 255000);

    // The conversion refuses before its year, and steps the
    // lease by the documented five dollars in it.
    expect(
      convertTickerToBlackBox(
        engine: engine,
        house: house,
        today: const GameDate(year: 1929, month: 6, day: 1),
      ),
      FixturePurchaseOutcome.notYetAvailable,
    );
    expect(house.tickerForm, TickerForm.glassDome);
    expect(
      convertTickerToBlackBox(
        engine: engine,
        house: house,
        today: const GameDate(year: 1930, month: 1, day: 15),
      ),
      FixturePurchaseOutcome.bought,
    );
    expect(house.tickerForm, TickerForm.blackBox);
    expect(tickerMonthlyLeaseCents(house), 3000);
    expect(
      convertTickerToBlackBox(
        engine: engine,
        house: house,
        today: const GameDate(year: 1930, month: 1, day: 16),
      ),
      FixturePurchaseOutcome.alreadyOwned,
    );

    // One month at the stepped rate.
    final int cashBeforeStep = engine.firmPortfolio.cashCents;
    final LeaseSettlement stepped = settleFixtureLeases(
      engine: engine,
      house: house,
      today: const GameDate(year: 1930, month: 2, day: 15),
    )!;
    expect(stepped.months, 1);
    expect(stepped.chargedCents, 3000 + 5000);
    expect(
      stepped.lines.any(
        (String line) => line.contains('at \$30 a month: \$30'),
      ),
      isTrue,
    );
    expect(engine.firmPortfolio.cashCents, cashBeforeStep - 8000);

    // A shortfall stands owing, stated on the household, and
    // the next settlement pays it first.
    engine.firmPortfolio.debitCash(engine.firmPortfolio.cashCents - 1000);
    final LeaseSettlement short = settleFixtureLeases(
      engine: engine,
      house: house,
      today: const GameDate(year: 1930, month: 3, day: 15),
    )!;
    expect(short.chargedCents, 8000);
    expect(short.paidCents, 1000);
    expect(house.leaseOwedCents, 7000);
    engine.firmPortfolio.creditCash(20000);
    final LeaseSettlement cleared = settleFixtureLeases(
      engine: engine,
      house: house,
      today: const GameDate(year: 1930, month: 4, day: 15),
    )!;
    expect(cleared.chargedCents, 7000 + 8000);
    expect(cleared.paidCents, 15000);
    expect(house.leaseOwedCents, 0);
    expect(engine.firmPortfolio.cashCents, 5000);
  });

  // The technology pass's priced catalog: the Trans-Lux on
  // its documented lease, the radio at its documented list
  // price, and the two fixtures the record carries without
  // prices — the Teleregister board and the larger
  // quotations board — standing in the catalog since the
  // tech tree (Decision 227) at the register price file's
  // set figures, marked as register nodes, the board's
  // measure already reading the enlargement's id.
  test('The technology fixtures stand at their researched prices, '
      'and the register nodes stand priced in the catalog', () {
    final FixtureCatalogEntry transLux = fixtureCatalogEntry('trans-lux')!;
    expect(transLux.isLease, isTrue);
    expect(transLux.monthlyLeaseCents, 5000);
    expect(transLux.priceCents, 0);
    expect(
      transLux.availableFrom,
      const GameDate(year: 1927, month: 1, day: 1),
    );
    final FixtureCatalogEntry radio = fixtureCatalogEntry('radio-console')!;
    expect(radio.isLease, isFalse);
    expect(radio.priceCents, 15000);
    expect(radio.availableFrom, const GameDate(year: 1931, month: 1, day: 1));

    // Both register fixtures stand in the catalog at their
    // set figures (Decision 227): the board on its lease,
    // the enlargement bought once.
    final FixtureCatalogEntry teleregister = fixtureCatalogEntry(
      'teleregister-board',
    )!;
    expect(
      teleregister.name,
      'Teleregister Automatic Quotation Board',
    );
    expect(teleregister.registerNode, isTrue);
    expect(teleregister.isLease, isTrue);
    expect(teleregister.monthlyLeaseCents, 7500);
    final FixtureCatalogEntry enlargement = fixtureCatalogEntry(
      'board-enlargement',
    )!;
    expect(enlargement.name, 'A Larger Quotations Board');
    expect(enlargement.registerNode, isTrue);
    expect(enlargement.isLease, isFalse);
    expect(enlargement.priceCents, 10000);

    // The radio refuses before its year and sells in it, at
    // the list price, once.
    final MarketDataPack pack = const PackLoader().loadFromJsonString(
      File('assets/packs/starter-1926-h1.json').readAsStringSync(),
    );
    final GameEngine engine = _foundingEngine(pack);
    final HouseState house = seedHouseState(
      openedOn: const GameDate(year: 1926, month: 1, day: 2),
      headBrokerName: 'Elias Chen',
    );
    expect(
      buyFixture(
        engine: engine,
        house: house,
        entry: radio,
        today: const GameDate(year: 1930, month: 6, day: 1),
      ),
      FixturePurchaseOutcome.notYetAvailable,
    );
    expect(
      buyFixture(
        engine: engine,
        house: house,
        entry: radio,
        today: const GameDate(year: 1931, month: 2, day: 1),
      ),
      FixturePurchaseOutcome.bought,
    );
    expect(engine.firmPortfolio.cashCents, 1400000 - 15000);
    expect(radioStanding(house), isTrue);
    expect(transLuxStanding(house), isFalse);
    expect(blackBoxStanding(house), isFalse);

    // The board's measure: twelve standing, fourteen the day
    // the enlargement is held — its purchase wired ahead of
    // its price.
    expect(boardMeasure(house), kBoardMeasureStanding);
    house.fixtures.add(
      const OwnedFixture(
        fixtureID: 'board-enlargement',
        boughtOn: GameDate(year: 1931, month: 2, day: 1),
        pricePaidCents: 0,
      ),
    );
    expect(boardMeasure(house), kBoardMeasureEnlarged);
  });

  // The television fixture (Decision 138, Dec 16, 2026):
  // the broadcast receiver on the radio's pattern entire —
  // a one-time purchase at the RCA Victor Highland's
  // documented advertised price, standing in the catalog
  // from Era 3's first morning and never before, charged
  // once, and the radio undisplaced beside it.
  test('The television stands at its researched price and '
      'date, charged once', () {
    final FixtureCatalogEntry television = fixtureCatalogEntry(
      'television-console',
    )!;
    expect(television.isLease, isFalse);
    expect(television.priceCents, 37500);
    expect(
      television.availableFrom,
      const GameDate(year: 1950, month: 1, day: 1),
    );
    expect(television.name, 'Television Receiver, Console');

    final MarketDataPack pack = const PackLoader().loadFromJsonString(
      File('assets/packs/starter-1926-h1.json').readAsStringSync(),
    );
    final GameEngine engine = _foundingEngine(pack);
    final HouseState house = seedHouseState(
      openedOn: const GameDate(year: 1926, month: 1, day: 2),
      headBrokerName: 'Elias Chen',
    );
    // The last morning of 1949 refuses: the set's date has
    // not come, and nothing moves anywhere.
    expect(
      buyFixture(
        engine: engine,
        house: house,
        entry: television,
        today: const GameDate(year: 1949, month: 12, day: 31),
      ),
      FixturePurchaseOutcome.notYetAvailable,
    );
    expect(engine.firmPortfolio.cashCents, 1400000);
    expect(televisionStanding(house), isFalse);
    // Era 3's first morning sells it, at the price, once.
    expect(
      buyFixture(
        engine: engine,
        house: house,
        entry: television,
        today: const GameDate(year: 1950, month: 1, day: 1),
      ),
      FixturePurchaseOutcome.bought,
    );
    expect(engine.firmPortfolio.cashCents, 1400000 - 37500);
    expect(house.fixtureFor('television-console')?.pricePaidCents, 37500);
    expect(televisionStanding(house), isTrue);
    expect(
      buyFixture(
        engine: engine,
        house: house,
        entry: television,
        today: const GameDate(year: 1950, month: 1, day: 2),
      ),
      FixturePurchaseOutcome.alreadyOwned,
    );
    expect(engine.firmPortfolio.cashCents, 1400000 - 37500);
    // The radio stands undisplaced beside it: its own
    // price, its own standing, a room carrying both.
    expect(radioStanding(house), isFalse);
    house.fixtures.add(
      const OwnedFixture(
        fixtureID: 'radio-console',
        boughtOn: GameDate(year: 1950, month: 2, day: 1),
        pricePaidCents: 15000,
      ),
    );
    expect(radioStanding(house), isTrue);
    expect(televisionStanding(house), isTrue);
    // The screen's market dressing keys to its documented
    // morning: November 14, 1966, and not a day before.
    expect(
      televisionMarketProgrammingStanding(
        const GameDate(year: 1966, month: 11, day: 13),
      ),
      isFalse,
    );
    expect(
      televisionMarketProgrammingStanding(
        const GameDate(year: 1966, month: 11, day: 14),
      ),
      isTrue,
    );
  });

  // The television through the changeovers (Decision 138):
  // a set bought in Era 3 stands in the house through the
  // turn into Era 4 and the turn into Era 5 whole — the
  // fixtures are the house's own standing, and no
  // changeover reseats them.
  test('The television stands through the Era 3 and Era 4 '
      'changeovers', () async {
    final Directory documents = Directory.systemTemp.createTempSync(
      'stocks-dynasty-television-',
    );
    addTearDown(() {
      if (documents.existsSync()) {
        documents.deleteSync(recursive: true);
      }
    });
    final MarketDataPack pack = const PackLoader().loadFromJsonString(
      File('assets/packs/starter-1926-h1.json').readAsStringSync(),
    );
    final LineBanks banks = parseLineBanks(
      File('assets/text/era1-line-banks.json').readAsStringSync(),
    );
    final SaveServices services = SaveServices.inDirectory(documents);
    final CharacterCustomization brokerLook = CharacterCustomization(
      displayName: 'Elias Chen',
      gender: GenderOption.man,
      ethnicBackground: 'Chinese American',
      hairStyle: 'Side Part',
      hairColor: 'Black',
      ageYears: 30,
      outfit: 'Three-Piece Suit',
    );
    final GameEngine engine = _engineStandingAt(
      pack,
      date: const GameDate(year: 1963, month: 1, day: 2),
      headBroker: OfficeCharacter(
        role: CharacterRole.headBroker,
        customization: brokerLook,
        tenureStartYear: 1950,
      ),
      assistant: _eraAssistant(),
    );
    const GameDate opened = GameDate(year: 1950, month: 1, day: 2);
    final ClientBookState book = ClientBookState(
      openedOn: opened,
      difficulty: 'standard',
      clients: <ClientAccountState>[],
      pooled: PooledBookState(
        clientCount: 20,
        combinedFundsCents: 600000,
        standing: 60,
      ),
    );
    final FirmSession session = FirmSession(
      engine: engine,
      firmName: 'Test and Co.',
      firmID: 'firm-television-changeover',
      services: services,
    );
    session.clientBook = book;
    session.messageTray = seedMessageTray(openedOn: opened);
    session.house = seedHouseState(
      openedOn: opened,
      headBrokerName: 'Elias Chen',
    );
    session.bankruptcy = BankruptcyState();
    session.circle = seedInnerCircle(openedOn: opened);
    // The set, bought in Era 3 on the Highland's own
    // morning, and the radio beside it, undisplaced.
    session.house!.fixtures.add(
      const OwnedFixture(
        fixtureID: 'television-console',
        boughtOn: GameDate(year: 1951, month: 3, day: 6),
        pricePaidCents: 37500,
      ),
    );
    session.house!.fixtures.add(
      const OwnedFixture(
        fixtureID: 'radio-console',
        boughtOn: GameDate(year: 1950, month: 2, day: 1),
        pricePaidCents: 15000,
      ),
    );
    final EraState era = seedEraState(
      engine: engine,
      openedOn: opened,
      book: book,
      circle: session.circle,
    );
    session.era = era;
    expect(era.eraIndex, 3);
    reconcileEraState(
      era: era,
      engine: engine,
      book: book,
      circle: session.circle,
    );
    expect(era.pendingChangeover, isNotNull);
    await completeChangeover(
      session: session,
      result: ChangeoverDesignResult(
        continuingLook: brokerLook,
        assistant: CharacterCustomization(
          displayName: 'Ada Whitfield',
          gender: GenderOption.woman,
          ethnicBackground: 'European American',
          hairStyle: 'Bob',
          hairColor: 'Brown',
          ageYears: 24,
          outfit: 'Day Dress',
        ),
      ),
      banks: banks,
    );
    expect(session.era!.eraIndex, 4);
    expect(televisionStanding(session.house), isTrue);
    expect(radioStanding(session.house), isTrue);
    // The second turn: Era 4 closes at 1975, and the set
    // stands through it whole, at the price it was bought
    // for, on the saved record as on the living house.
    engine.clock.moveTo(const GameDate(year: 1975, month: 1, day: 2));
    reconcileEraState(
      era: session.era!,
      engine: engine,
      book: book,
      circle: session.circle,
    );
    expect(session.era!.pendingChangeover, isNotNull);
    await completeChangeover(
      session: session,
      result: ChangeoverDesignResult(
        continuingLook: brokerLook,
        assistant: CharacterCustomization(
          displayName: 'Ruth Calloway',
          gender: GenderOption.woman,
          ethnicBackground: 'European American',
          hairStyle: 'Bob',
          hairColor: 'Blonde',
          ageYears: 25,
          outfit: 'Day Dress',
        ),
      ),
      banks: banks,
    );
    expect(session.era!.eraIndex, 5);
    expect(televisionStanding(session.house), isTrue);
    expect(
      session.house!.fixtureFor('television-console')?.pricePaidCents,
      37500,
    );
    final HouseState restored = await services.store.loadHouseState(
      'firm-television-changeover',
    );
    expect(restored.ownsFixture('television-console'), isTrue);
    expect(restored.ownsFixture('radio-console'), isTrue);
  });

  // The Era 3 room with the television (Decision 138): the
  // set stands in the old building's room when the firm
  // holds it, and the room stands exactly as it stood when
  // it does not — the radio beside it either way.
  testWidgets('The Era 3 room carries the television when '
      'the set stands', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final Directory documents = _tempSaveFolder(tester);
    final MarketDataPack pack = const PackLoader().loadFromJsonString(
      File('assets/packs/starter-1926-h1.json').readAsStringSync(),
    );
    final SaveServices services = SaveServices.inDirectory(documents);
    final GameEngine engine = _engineStandingAt(
      pack,
      date: const GameDate(year: 1962, month: 10, day: 15),
      headBroker: _eraBroker(ageYears: 30),
      assistant: _eraAssistant(),
    );
    const GameDate opened = GameDate(year: 1926, month: 1, day: 2);
    final FirmSession session = FirmSession(
      engine: engine,
      firmName: 'Test and Co.',
      firmID: 'firm-television-era3-room',
      services: services,
    );
    session.clientBook = ClientBookState(
      openedOn: opened,
      difficulty: 'standard',
      clients: <ClientAccountState>[],
      pooled: PooledBookState(
        clientCount: 20,
        combinedFundsCents: 600000,
        standing: 60,
      ),
    );
    session.messageTray = seedMessageTray(openedOn: opened);
    session.house = seedHouseState(
      openedOn: opened,
      headBrokerName: 'Elias Chen',
    );
    session.bankruptcy = BankruptcyState();
    session.circle = seedInnerCircle(openedOn: opened);
    session.era = EraState(
      eraIndex: 3,
      eraStartedOn: const GameDate(year: 1950, month: 1, day: 2),
      firmCashAtStartCents: 1000000,
      holdingsValueAtStartCents: 0,
    );
    session.house!.fixtures.add(
      const OwnedFixture(
        fixtureID: 'radio-console',
        boughtOn: GameDate(year: 1950, month: 2, day: 1),
        pricePaidCents: 15000,
      ),
    );
    unawaited(session.open());
    await _settleUntilLong(tester, () => _readOnlySavedFirm(documents) != null);
    await tester.pumpWidget(MaterialApp(home: OfficePage(session: session)));
    await tester.pumpAndSettle();
    // No set bought: the room stands as it stood, the
    // radio in its place and no television anywhere.
    expect(
      find.byKey(const ValueKey<String>('room-television-console')),
      findsNothing,
    );
    expect(
      find.byKey(const ValueKey<String>('room-radio-console')),
      findsOneWidget,
    );
    // The set bought: it stands in the room, and the radio
    // stands undisplaced beside it.
    session.house!.fixtures.add(
      const OwnedFixture(
        fixtureID: 'television-console',
        boughtOn: GameDate(year: 1951, month: 3, day: 6),
        pricePaidCents: 37500,
      ),
    );
    await tester.pumpWidget(MaterialApp(home: OfficePage(session: session)));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey<String>('room-television-console')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey<String>('room-radio-console')),
      findsOneWidget,
    );
  });

  // The new building's rooms with the television
  // (Decision 138): the set stands against the great wall
  // in Era 4's room and in Era 5's, from its one purchase
  // in Era 3 — and a firm that never bought it stands in
  // the same rooms with no set anywhere.
  testWidgets('The new building rooms carry the television '
      'from its one purchase', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final Directory documents = _tempSaveFolder(tester);
    final MarketDataPack pack = const PackLoader().loadFromJsonString(
      File('assets/packs/starter-1926-h1.json').readAsStringSync(),
    );
    final SaveServices services = SaveServices.inDirectory(documents);
    const GameDate opened = GameDate(year: 1926, month: 1, day: 2);

    FirmSession sessionAt({
      required GameDate date,
      required int eraIndex,
      required GameDate eraStartedOn,
      required String firmID,
      required bool holdsTelevision,
    }) {
      final GameEngine engine = _engineStandingAt(
        pack,
        date: date,
        headBroker: _eraBroker(ageYears: 30),
        assistant: _eraAssistant(),
      );
      final FirmSession session = FirmSession(
        engine: engine,
        firmName: 'Test and Co.',
        firmID: firmID,
        services: services,
      );
      session.clientBook = ClientBookState(
        openedOn: opened,
        difficulty: 'standard',
        clients: <ClientAccountState>[],
        pooled: PooledBookState(
          clientCount: 20,
          combinedFundsCents: 600000,
          standing: 60,
        ),
      );
      session.messageTray = seedMessageTray(openedOn: opened);
      session.house = seedHouseState(
        openedOn: opened,
        headBrokerName: 'Elias Chen',
      );
      session.bankruptcy = BankruptcyState();
      session.circle = seedInnerCircle(openedOn: opened);
      session.era = EraState(
        eraIndex: eraIndex,
        eraStartedOn: eraStartedOn,
        firmCashAtStartCents: 1000000,
        holdingsValueAtStartCents: 0,
      );
      if (holdsTelevision) {
        session.house!.fixtures.add(
          const OwnedFixture(
            fixtureID: 'television-console',
            boughtOn: GameDate(year: 1951, month: 3, day: 6),
            pricePaidCents: 37500,
          ),
        );
      }
      return session;
    }

    // Era 4, 1970: no set bought — the great wall stands
    // as the Era 4 build left it.
    final FirmSession era4Without = sessionAt(
      date: const GameDate(year: 1970, month: 6, day: 1),
      eraIndex: 4,
      eraStartedOn: const GameDate(year: 1963, month: 1, day: 2),
      firmID: 'firm-television-era4-without',
      holdsTelevision: false,
    );
    unawaited(era4Without.open());
    await _settleUntilLong(tester, () => _readOnlySavedFirm(documents) != null);
    await tester.pumpWidget(
      MaterialApp(home: OfficePage(session: era4Without)),
    );
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey<String>('room-television-console')),
      findsNothing,
    );

    // Era 4, 1970: the set bought in Era 3 stands against
    // the great wall.
    final FirmSession era4With = sessionAt(
      date: const GameDate(year: 1970, month: 6, day: 1),
      eraIndex: 4,
      eraStartedOn: const GameDate(year: 1963, month: 1, day: 2),
      firmID: 'firm-television-era4-with',
      holdsTelevision: true,
    );
    unawaited(era4With.open());
    await _settleUntilLong(tester, () => _readOnlySavedFirm(documents) != null);
    await tester.pumpWidget(MaterialApp(home: OfficePage(session: era4With)));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey<String>('room-television-console')),
      findsOneWidget,
    );

    // Era 5, 1982: the same one purchase, the cable-era
    // face — the set stands in Era 5's room whole.
    final FirmSession era5With = sessionAt(
      date: const GameDate(year: 1982, month: 3, day: 10),
      eraIndex: 5,
      eraStartedOn: const GameDate(year: 1975, month: 1, day: 2),
      firmID: 'firm-television-era5-with',
      holdsTelevision: true,
    );
    unawaited(era5With.open());
    await _settleUntilLong(tester, () => _readOnlySavedFirm(documents) != null);
    await tester.pumpWidget(MaterialApp(home: OfficePage(session: era5With)));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey<String>('room-television-console')),
      findsOneWidget,
    );
  });

  // The board law (ruled Dec 12, 2026): the quotations board
  // chalks only the firm's own names — holdings first in the
  // portfolio's order, then watched names in the order they
  // were marked — to the board's measure, and no more.
  test('The board law chalks holdings first, then watched names, '
      'to the measure', () {
    final MarketDataPack pack = const PackLoader().loadFromJsonString(
      File('assets/packs/starter-1926-h1.json').readAsStringSync(),
    );
    final GameEngine engine = _foundingEngine(pack);
    final HouseState house = seedHouseState(
      openedOn: const GameDate(year: 1926, month: 1, day: 2),
      headBrokerName: 'Elias Chen',
    );
    final List<Company> priced = <Company>[
      for (final Company company in pack.companies)
        if (pack.priceOf(
              company.id,
              asOf: const GameDate(year: 1926, month: 1, day: 1),
            ) !=
            null)
          company,
    ];
    expect(priced.length, greaterThan(14));
    engine.execute(
      Order(side: OrderSide.buy, companyID: priced[0].id, shares: 10),
    );
    engine.execute(
      Order(side: OrderSide.buy, companyID: priced[1].id, shares: 10),
    );
    house.watchedCompanyIDs.addAll(<String>[
      priced[2].id,
      priced[0].id, // Already held: it chalks once, as a holding.
      'no-such-company', // Not in the pack: it does not chalk.
    ]);
    List<BoardEntry> entries = quotationsBoardEntries(
      engine: engine,
      house: house,
    );
    expect(
      entries.map((BoardEntry entry) => entry.companyID).toList(),
      <String>[priced[0].id, priced[1].id, priced[2].id],
    );
    expect(entries[0].held, isTrue);
    expect(entries[1].held, isTrue);
    expect(entries[2].held, isFalse);
    expect(entries[0].priceText, isNotEmpty);
    expect(entries[0].chalkName, isNotEmpty);

    // To the measure: the whole list watched, the board
    // stops at twelve, the holdings still at its head.
    house.watchedCompanyIDs
      ..clear()
      ..addAll(<String>[for (final Company company in priced) company.id]);
    entries = quotationsBoardEntries(engine: engine, house: house);
    expect(entries.length, kBoardMeasureStanding);
    expect(entries[0].companyID, priced[0].id);
    expect(entries[1].companyID, priced[1].id);
  });

  // State 3 of the technology pass: on the documented
  // late-tape days of October 1929, at the daily pace, the
  // only actable prices are the ones the tape has printed —
  // the last completed tape. At the week's pace the lag is
  // inside the step and nothing binds; with the black box
  // standing, nothing binds either.
  test('The tape lag binds on the crash days at the daily pace', () {
    Company company(String id) {
      return Company(
        id: id,
        name: 'Lag Company',
        eraAbbreviation: 'LAG',
        eraAbbreviationVerification: VerificationStatus.placeholder,
        modernSymbol: null,
        modernSymbolVerification: VerificationStatus.placeholder,
        industry: 'Testing',
        listingDate: const GameDate(year: 1929, month: 1, day: 1),
        delisting: null,
        note: 'Test fixture.',
      );
    }

    final MarketDataPack pack = MarketDataPack(
      packID: 'lag-fixture-pack',
      packVersion: 1,
      companies: <Company>[company('lag-co')],
      series: <PriceSeries>[
        PriceSeries(
          companyID: 'lag-co',
          points: <PricePoint>[
            const PricePoint(
              date: GameDate(year: 1929, month: 10, day: 22),
              closeEighths: PriceEighths(800),
              verification: VerificationStatus.placeholder,
            ),
            const PricePoint(
              date: GameDate(year: 1929, month: 10, day: 23),
              closeEighths: PriceEighths(880),
              verification: VerificationStatus.placeholder,
            ),
            const PricePoint(
              date: GameDate(year: 1929, month: 10, day: 24),
              closeEighths: PriceEighths(960),
              verification: VerificationStatus.placeholder,
            ),
            const PricePoint(
              date: GameDate(year: 1929, month: 10, day: 25),
              closeEighths: PriceEighths(900),
              verification: VerificationStatus.placeholder,
            ),
          ],
        ),
      ],
      events: const <MarketEvent>[],
      dataStatus: VerificationStatus.placeholder,
    );
    final GameEngine engine = _foundingEngine(pack);
    final HouseState house = seedHouseState(
      openedOn: const GameDate(year: 1929, month: 10, day: 1),
      headBrokerName: 'Elias Chen',
    );
    engine.clock.moveTo(const GameDate(year: 1929, month: 10, day: 24));

    // At the weekly pace, nothing binds.
    expect(tapeLagOn(engine: engine, house: house), isNull);
    expect(tapeAsOf(engine: engine, house: house), isNull);

    // At the daily pace the day binds: the printed tape is
    // the completed tape of the day before.
    engine.clock.setGranularity(StepGranularity.daily);
    expect(
      tapeLagOn(engine: engine, house: house)?.date,
      const GameDate(year: 1929, month: 10, day: 24),
    );
    expect(
      tapeAsOf(engine: engine, house: house),
      const GameDate(year: 1929, month: 10, day: 23),
    );
    expect(
      tapePriceOf(
        engine: engine,
        companyID: 'lag-co',
        house: house,
      )?.closeEighths.eighths,
      880,
    );
    // And an order worked at the printed tape fills at its
    // price — 880 eighths, not the day's own 960.
    final OrderOutcome outcome = engine.execute(
      const Order(side: OrderSide.buy, companyID: 'lag-co', shares: 10),
      asOf: tapeAsOf(engine: engine, house: house),
    );
    expect(outcome, isA<OrderFilled>());
    expect((outcome as OrderFilled).fill.tradeValueCents, 110000);

    // With the black box standing, the box keeps pace.
    house.tickerForm = TickerForm.blackBox;
    expect(tapeLagOn(engine: engine, house: house), isNull);
    house.tickerForm = TickerForm.glassDome;

    // The morning after is not a documented day.
    engine.clock.moveTo(const GameDate(year: 1929, month: 10, day: 25));
    expect(tapeLagOn(engine: engine, house: house), isNull);
  });

  // The engine learns externalRights (the Data lane's
  // commission, DATA-DECISIONS v49): a pack carrying the
  // entry loads clean through the pack loader, and crossing
  // it is recorded on the step slip with nothing applied —
  // the acceptance the 1929 pack's reissue waits on.
  test('A pack carrying externalRights loads clean and plays '
      'recorded-only', () {
    final MarketDataPack pack = MarketDataPack(
      packID: 'external-rights-fixture-pack',
      packVersion: 1,
      companies: <Company>[
        const Company(
          id: 'rail-co',
          name: 'Rail Company',
          eraAbbreviation: 'RAL',
          eraAbbreviationVerification: VerificationStatus.placeholder,
          modernSymbol: null,
          modernSymbolVerification: VerificationStatus.placeholder,
          industry: 'Railroads',
          listingDate: GameDate(year: 1926, month: 1, day: 1),
          delisting: null,
          note: 'Test fixture.',
        ),
      ],
      series: <PriceSeries>[
        PriceSeries(
          companyID: 'rail-co',
          points: <PricePoint>[
            for (final int month in <int>[1, 2, 3, 4])
              PricePoint(
                date: GameDate(year: 1926, month: month, day: 1),
                closeEighths: const PriceEighths(800),
                verification: VerificationStatus.placeholder,
              ),
          ],
        ),
      ],
      events: const <MarketEvent>[],
      corporateActions: <CorporateActionLog>[
        CorporateActionLog(
          companyID: 'rail-co',
          actions: <CorporateAction>[
            const CorporateAction(
              date: GameDate(year: 1926, month: 3, day: 1),
              kind: CorporateActionKind.externalRights,
              ratioNumerator: 1,
              ratioDenominator: 2,
              verification: VerificationStatus.placeholder,
              note: 'Test fixture: rights to another company.',
            ),
          ],
        ),
      ],
      dataStatus: VerificationStatus.placeholder,
    );

    // The pack as a file loads whole: the token decodes.
    final MarketDataPack loaded = const PackLoader().loadFromJsonString(
      canonicalJsonEncode(pack.toJson()),
    );
    expect(
      loaded.corporateActions.single.actions.single.kind,
      CorporateActionKind.externalRights,
    );

    // And crossing it records it, applying nothing. The
    // founding engine steps at the weekly pace: step until
    // the March morning's action crosses.
    final GameEngine engine = _foundingEngine(loaded);
    engine.execute(
      const Order(side: OrderSide.buy, companyID: 'rail-co', shares: 10),
    );
    StepReport report = engine.step();
    int guard = 0;
    while (report.corporateActions.isEmpty && guard < 16) {
      report = engine.step();
      guard++;
    }
    expect(report.corporateActions.length, 1);
    final AppliedCorporateAction applied = report.corporateActions.single;
    expect(applied.sharesAfter, applied.sharesBefore);
    expect(applied.cashPaidCents, 0);
    expect(applied.realizedGainCents, 0);
    expect(
      stepReportLines(engine, report),
      contains(
        'Subscription Rights — Rail Company issued its holders '
        'rights to shares of another company.',
      ),
    );
  });

  // The engine learns externalDistribution (the Data lane's
  // commission, DATA-DECISIONS v55): a pack carrying the
  // entry loads clean through the pack loader, and crossing
  // it is recorded on the step slip with nothing applied —
  // the acceptance the 1932 pack's reissue waits on. The
  // entry is the first application, in the form the reissue
  // carries it: General Electric, record December 16, 1932,
  // one share of Radio Corporation of America for each six
  // shares held, verified.
  test('A pack carrying externalDistribution loads clean and plays '
      'recorded-only', () {
    final MarketDataPack pack = MarketDataPack(
      packID: 'external-distribution-fixture-pack',
      packVersion: 1,
      companies: <Company>[
        const Company(
          id: 'general-electric',
          name: 'General Electric Company',
          eraAbbreviation: 'GE',
          eraAbbreviationVerification: VerificationStatus.placeholder,
          modernSymbol: null,
          modernSymbolVerification: VerificationStatus.placeholder,
          industry: 'Electrical Manufacturing',
          listingDate: GameDate(year: 1926, month: 1, day: 1),
          delisting: null,
          note: 'Test fixture.',
        ),
        const Company(
          id: 'radio-corporation-of-america',
          name: 'Radio Corporation of America',
          eraAbbreviation: 'RCA',
          eraAbbreviationVerification: VerificationStatus.placeholder,
          modernSymbol: null,
          modernSymbolVerification: VerificationStatus.placeholder,
          industry: 'Radio',
          listingDate: GameDate(year: 1926, month: 1, day: 1),
          delisting: null,
          note: 'Test fixture.',
        ),
      ],
      series: <PriceSeries>[
        PriceSeries(
          companyID: 'general-electric',
          points: <PricePoint>[
            const PricePoint(
              date: GameDate(year: 1926, month: 1, day: 1),
              closeEighths: PriceEighths(800),
              verification: VerificationStatus.placeholder,
            ),
            const PricePoint(
              date: GameDate(year: 1932, month: 12, day: 1),
              closeEighths: PriceEighths(800),
              verification: VerificationStatus.placeholder,
            ),
          ],
        ),
        PriceSeries(
          companyID: 'radio-corporation-of-america',
          points: <PricePoint>[
            const PricePoint(
              date: GameDate(year: 1926, month: 1, day: 1),
              closeEighths: PriceEighths(800),
              verification: VerificationStatus.placeholder,
            ),
          ],
        ),
      ],
      events: const <MarketEvent>[],
      corporateActions: <CorporateActionLog>[
        CorporateActionLog(
          companyID: 'general-electric',
          actions: <CorporateAction>[
            const CorporateAction(
              date: GameDate(year: 1932, month: 12, day: 16),
              kind: CorporateActionKind.externalDistribution,
              ratioNumerator: 1,
              ratioDenominator: 6,
              successorCompanyID: 'radio-corporation-of-america',
              verification: VerificationStatus.verified,
              note: 'Test fixture: the General Electric distribution entry.',
            ),
          ],
        ),
      ],
      dataStatus: VerificationStatus.placeholder,
    );

    // The pack as a file loads whole: the token decodes.
    final MarketDataPack loaded = const PackLoader().loadFromJsonString(
      canonicalJsonEncode(pack.toJson()),
    );
    expect(
      loaded.corporateActions.single.actions.single.kind,
      CorporateActionKind.externalDistribution,
    );

    // And crossing it records it, applying nothing. The
    // founding engine steps at the weekly pace: stand the
    // clock at December 1932 and step until the December 16
    // morning's action crosses.
    final GameEngine engine = _foundingEngine(loaded);
    engine.execute(
      const Order(
        side: OrderSide.buy,
        companyID: 'general-electric',
        shares: 12,
      ),
    );
    engine.clock.moveTo(const GameDate(year: 1932, month: 12, day: 1));
    StepReport report = engine.step();
    int guard = 0;
    while (report.corporateActions.isEmpty && guard < 8) {
      report = engine.step();
      guard++;
    }
    expect(report.corporateActions.length, 1);
    final AppliedCorporateAction applied = report.corporateActions.single;
    expect(applied.sharesAfter, applied.sharesBefore);
    expect(applied.cashPaidCents, 0);
    expect(applied.realizedGainCents, 0);
    expect(
      stepReportLines(engine, report),
      contains(
        'Share Distribution — General Electric Company distributed '
        'shares of Radio Corporation of America to its holders.',
      ),
    );
  });

  // The room under the technology pass: the screen stands
  // when its lease is held, the black box stands in the
  // ticker's place after the conversion, the radio stands
  // beneath a staff board the placement rule has risen, the
  // calendar stands in its ruled form, and the office record
  // states the ticker service.
  testWidgets('The room gains the screen, the box, and the set '
      'as the fixtures stand', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final Directory documents = _tempSaveFolder(tester);
    final MarketDataPack pack = const PackLoader().loadFromJsonString(
      File('assets/packs/starter-1926-h1.json').readAsStringSync(),
    );
    final ClientRoster roster = parseClientRoster(
      File('assets/clients/era1-clients.json').readAsStringSync(),
    );
    final SaveServices services = SaveServices.inDirectory(documents);
    final GameEngine engine = _foundingEngine(pack);
    final FirmSession session = FirmSession(
      engine: engine,
      firmName: 'Test and Co.',
      firmID: 'firm-test00000077',
      services: services,
    );
    const GameDate opened = GameDate(year: 1926, month: 1, day: 2);
    engine.clock.moveTo(opened);
    session.clientBook = seedClientBook(
      roster: roster,
      difficulty: Difficulty.standard,
      openedOn: opened,
    );
    session.messageTray = seedMessageTray(openedOn: opened);
    session.house = seedHouseState(
      openedOn: opened,
      headBrokerName: 'Elias Chen',
    );
    unawaited(session.open());
    await _settleUntilLong(tester, () => _readOnlySavedFirm(documents) != null);
    await tester.pumpWidget(MaterialApp(home: OfficePage(session: session)));
    await tester.pumpAndSettle();

    // The founding room: the dome's machine, no screen, no
    // set — and the calendar in its ruled form, the day large
    // and plain, the weekday with no "the" after it.
    expect(
      find.byKey(const ValueKey<String>('room-trans-lux-screen')),
      findsNothing,
    );
    expect(
      find.byKey(const ValueKey<String>('room-radio-console')),
      findsNothing,
    );
    expect(find.byKey(const ValueKey<String>('room-black-box')), findsNothing);
    final Finder calendar = find.byKey(const ValueKey<String>('room-calendar'));
    expect(
      find.descendant(of: calendar, matching: find.text('2')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: calendar, matching: find.text('Saturday')),
      findsOneWidget,
    );
    expect(find.text('Saturday the 2nd'), findsNothing);
    // The screen's lease taken and the service converted:
    // the room in its drawn form, its staff board at the
    // standing place. (The founding morning itself stands
    // in the room's painted form, Decision 260, where the
    // board's door follows the painting; the board's rise
    // is a standing of the drawn room, and it is measured
    // here, between the drawn standings where it happens.)
    session.house!.fixtures.add(
      const OwnedFixture(
        fixtureID: 'trans-lux',
        boughtOn: GameDate(year: 1927, month: 2, day: 2),
        pricePaidCents: 0,
        monthlyLeaseCents: 5000,
      ),
    );
    session.house!.tickerForm = TickerForm.blackBox;
    await tester.pumpWidget(MaterialApp(home: OfficePage(session: session)));
    await tester.pumpAndSettle();
    final double staffTopStanding = tester
        .getTopLeft(find.byKey(const ValueKey<String>('room-door-staffing')))
        .dy;

    // The set bought: the board rises over it.
    session.house!.fixtures.add(
      const OwnedFixture(
        fixtureID: 'radio-console',
        boughtOn: GameDate(year: 1931, month: 2, day: 1),
        pricePaidCents: 15000,
      ),
    );
    await tester.pumpWidget(MaterialApp(home: OfficePage(session: session)));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey<String>('room-trans-lux-screen')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey<String>('room-radio-console')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey<String>('room-black-box')),
      findsOneWidget,
    );
    // The staff board's door has risen with its board.
    final double staffTopRisen = tester
        .getTopLeft(find.byKey(const ValueKey<String>('room-door-staffing')))
        .dy;
    expect(staffTopRisen, lessThan(staffTopStanding));
    // And the office record states the service in its new
    // form, at its stepped lease.
    expect(find.text('Ticker Service'), findsOneWidget);
    expect(
      find.textContaining('the black box, on its lease of \$30 a month'),
      findsOneWidget,
    );
  });

  // The Era 2 room (Mockup 33, approved Dec 13, 2026): the
  // settled room carried into the era — the screen, the box,
  // and the set standing as they stood, no machine added —
  // and the dress turning with the decade: the standing
  // dress through 1939, the forties ivory, olive, and deep
  // red from January 1, 1940, the calendar in its ruled form
  // at the drawing's own morning, Wednesday, October 15,
  // 1941.
  testWidgets('The room carries into Era 2 and its dress '
      'turns with the decade', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final Directory documents = _tempSaveFolder(tester);
    final MarketDataPack pack = const PackLoader().loadFromJsonString(
      File('assets/packs/starter-1926-h1.json').readAsStringSync(),
    );
    final LineBanks banks = parseLineBanks(
      File('assets/text/era1-line-banks.json').readAsStringSync(),
    );
    final SaveServices services = SaveServices.inDirectory(documents);
    final GameEngine engine = _engineStandingAt(
      pack,
      date: const GameDate(year: 1937, month: 1, day: 4),
      headBroker: _eraBroker(ageYears: 34),
      assistant: _eraAssistant(),
    );
    const GameDate opened = GameDate(year: 1926, month: 1, day: 2);
    final ClientBookState book = ClientBookState(
      openedOn: opened,
      difficulty: 'standard',
      clients: <ClientAccountState>[],
      pooled: PooledBookState(
        clientCount: 20,
        combinedFundsCents: 600000,
        standing: 60,
      ),
    );
    final FirmSession session = FirmSession(
      engine: engine,
      firmName: 'Test and Co.',
      firmID: 'firm-era2-room-01',
      services: services,
    );
    session.clientBook = book;
    session.messageTray = seedMessageTray(openedOn: opened);
    session.house = seedHouseState(
      openedOn: opened,
      headBrokerName: 'Elias Chen',
    );
    session.bankruptcy = BankruptcyState();
    session.circle = seedInnerCircle(openedOn: opened);
    final EraState era = seedEraState(
      engine: engine,
      openedOn: opened,
      book: book,
      circle: session.circle,
    );
    session.era = era;
    reconcileEraState(
      era: era,
      engine: engine,
      book: book,
      circle: session.circle,
    );
    expect(era.pendingChangeover, isNotNull);
    // The changeover saves through the store's real file
    // work, so it runs unawaited and the settle loop below
    // pumps until its future completes — the standing
    // widget-test form for real saves (a bare await would
    // starve it).
    final Future<void> turning = completeChangeover(
      session: session,
      result: ChangeoverDesignResult(
        continuingLook: CharacterCustomization(
          displayName: 'Elias Chen',
          gender: GenderOption.man,
          ethnicBackground: 'Chinese American',
          hairStyle: 'Curly',
          hairColor: 'Black',
          ageYears: 34,
          outfit: 'Three-Piece Suit',
        ),
        assistant: CharacterCustomization(
          displayName: 'Ada Whitfield',
          gender: GenderOption.woman,
          ethnicBackground: 'European American',
          hairStyle: 'Bob / Cloche',
          hairColor: 'Brown',
          ageYears: 22,
          outfit: 'Flapper Dress',
        ),
      ),
      banks: banks,
    );
    // The changeover's own save lands through the store's
    // real file work on a future chained in the test's own
    // zone: a bare await starves it, so the settle loop
    // pumps until the future itself completes — the standing
    // long-form settle, on the completion flag.
    bool turned = false;
    unawaited(
      turning.whenComplete(() {
        turned = true;
      }),
    );
    await _settleUntilLong(tester, () => turned);
    expect(session.era!.eraIndex, 2);

    // The room's technology stands as it stood at the turn:
    // the screen's lease held, the service converted, the
    // set bought.
    session.house!.fixtures.add(
      const OwnedFixture(
        fixtureID: 'trans-lux',
        boughtOn: GameDate(year: 1927, month: 2, day: 2),
        pricePaidCents: 0,
        monthlyLeaseCents: 5000,
      ),
    );
    session.house!.tickerForm = TickerForm.blackBox;
    session.house!.fixtures.add(
      const OwnedFixture(
        fixtureID: 'radio-console',
        boughtOn: GameDate(year: 1931, month: 2, day: 1),
        pricePaidCents: 15000,
      ),
    );
    unawaited(session.open());
    await _settleUntilLong(tester, () => _readOnlySavedFirm(documents) != null);

    // Era 2's first years: the room in its standing dress —
    // the Era 1 paper on the calendar card, the deep rust on
    // its band, the era green on the wainscot.
    engine.clock.moveTo(const GameDate(year: 1939, month: 12, day: 30));
    await tester.pumpWidget(MaterialApp(home: OfficePage(session: session)));
    await tester.pumpAndSettle();
    final Finder calendar = find.byKey(const ValueKey<String>('room-calendar'));
    expect(
      find.descendant(of: calendar, matching: find.text('30')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: calendar, matching: find.text('Saturday')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: calendar, matching: find.text('1939')),
      findsOneWidget,
    );
    final Container standingCard = tester.widget<Container>(calendar);
    expect(
      (standingCard.decoration as BoxDecoration).color,
      const Color(0xFFF3E9D2),
    );
    expect(
      find.descendant(
        of: calendar,
        matching: find.byWidgetPredicate(
          (Widget w) => w is Container && w.color == const Color(0xFF9E3B25),
        ),
      ),
      findsOneWidget,
    );
    expect(
      find.byWidgetPredicate(
        (Widget w) => w is ColoredBox && w.color == const Color(0xFF256D5A),
      ),
      findsOneWidget,
    );
    expect(
      find.byWidgetPredicate(
        (Widget w) => w is ColoredBox && w.color == const Color(0xFF5B6236),
      ),
      findsNothing,
    );

    // The drawing's own morning, Wednesday, October 15,
    // 1941: the room in its forties dress — the ivory card,
    // the deep red band, the olive wainscot — and its
    // technology standing as it stood, no machine added.
    engine.clock.moveTo(const GameDate(year: 1941, month: 10, day: 15));
    await tester.pumpWidget(MaterialApp(home: OfficePage(session: session)));
    await tester.pumpAndSettle();
    expect(
      find.descendant(of: calendar, matching: find.text('15')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: calendar, matching: find.text('Wednesday')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: calendar, matching: find.text('1941')),
      findsOneWidget,
    );
    final Container turnedCard = tester.widget<Container>(calendar);
    expect(
      (turnedCard.decoration as BoxDecoration).color,
      const Color(0xFFEFE9DC),
    );
    expect(
      find.descendant(
        of: calendar,
        matching: find.byWidgetPredicate(
          (Widget w) => w is Container && w.color == const Color(0xFF9E2B25),
        ),
      ),
      findsOneWidget,
    );
    expect(
      find.byWidgetPredicate(
        (Widget w) => w is ColoredBox && w.color == const Color(0xFF5B6236),
      ),
      findsOneWidget,
    );
    expect(
      find.byWidgetPredicate(
        (Widget w) => w is ColoredBox && w.color == const Color(0xFF256D5A),
      ),
      findsNothing,
    );
    expect(
      find.byKey(const ValueKey<String>('room-trans-lux-screen')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey<String>('room-radio-console')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey<String>('room-black-box')),
      findsOneWidget,
    );
  });

  // The drawer eggs (ruled Dec 12, 2026): each desk drawer
  // works, and each conceals its own small surprise, closed
  // by its own plaque and found again on the next opening.
  testWidgets('Each desk drawer opens its egg', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final Directory documents = _tempSaveFolder(tester);
    final MarketDataPack pack = const PackLoader().loadFromJsonString(
      File('assets/packs/starter-1926-h1.json').readAsStringSync(),
    );
    final ClientRoster roster = parseClientRoster(
      File('assets/clients/era1-clients.json').readAsStringSync(),
    );
    final SaveServices services = SaveServices.inDirectory(documents);
    final GameEngine engine = _foundingEngine(pack);
    final FirmSession session = FirmSession(
      engine: engine,
      firmName: 'Test and Co.',
      firmID: 'firm-test00000078',
      services: services,
    );
    const GameDate opened = GameDate(year: 1926, month: 1, day: 2);
    session.clientBook = seedClientBook(
      roster: roster,
      difficulty: Difficulty.standard,
      openedOn: opened,
    );
    session.messageTray = seedMessageTray(openedOn: opened);
    session.house = seedHouseState(
      openedOn: opened,
      headBrokerName: 'Elias Chen',
    );
    unawaited(session.open());
    await _settleUntilLong(tester, () => _readOnlySavedFirm(documents) != null);
    await tester.pumpWidget(MaterialApp(home: OfficePage(session: session)));
    await tester.pumpAndSettle();

    // The top drawer's egg: the ticket stub.
    await tester.tap(find.byKey(const ValueKey<String>('room-drawer-0')));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey<String>('drawer-egg-dialog')),
      findsOneWidget,
    );
    expect(find.text('A Ticket Stub'), findsOneWidget);
    expect(find.textContaining('Winter Garden'), findsOneWidget);
    await tester.tap(find.text('Close the Drawer'));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey<String>('drawer-egg-dialog')),
      findsNothing,
    );

    // The shallow drawer's egg: the assistant's note.
    await tester.tap(find.byKey(const ValueKey<String>('room-drawer-3')));
    await tester.pumpAndSettle();
    expect(find.text("A Note in the Assistant's Hand"), findsOneWidget);
    expect(find.textContaining('Count the tape twice'), findsOneWidget);
    await tester.tap(find.text('Close the Drawer'));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey<String>('drawer-egg-dialog')),
      findsNothing,
    );
  });

  // The catalog page under the technology pass: the ticker
  // service stands at its own panel at the dome's rate, the
  // Trans-Lux does not stand before its year, and the
  // register states the two unpriced fixtures with no
  // control anywhere on them.
  testWidgets('The Supply Catalog states the ticker service '
      'and the tree whole', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    _tempSaveFolder(tester);
    await tester.pumpWidget(const StocksDynastyApp());
    await tester.pumpAndSettle();
    await _foundAndOpenOffice(tester);
    await tester.ensureVisible(find.text('The Supply Catalog'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('The Supply Catalog'));
    await tester.pumpAndSettle();
    expect(find.byType(FixturesPage), findsOneWidget);

    // The service's panel: the dome, at its documented rate.
    expect(find.text('The Ticker Service — the Glass Dome'), findsOneWidget);
    expect(
      find.textContaining(
        'Lease — \$25 a month, settled with the house settlements',
      ),
      findsOneWidget,
    );
    // The tree (Decision 229): every node drawn whole ahead
    // of its morning — the screen is a 1927 service, and in
    // January 1926 it stands named and priced with its
    // opening stated in words.
    expect(find.text('Trans-Lux Projection Service'), findsOneWidget);
    expect(find.textContaining('opens January 1, 1927'), findsOneWidget);
    // The families stand as the tree's headings.
    expect(find.text('The Ticker Chain'), findsOneWidget);
    expect(find.text('The Board Family'), findsOneWidget);
    expect(find.text('The Desk Screens'), findsOneWidget);
    expect(find.text('The Connections'), findsOneWidget);
    expect(find.text('The Standing Guard'), findsOneWidget);
    // The register's nodes stand in their families at their
    // set figures (Decision 227), each carrying the
    // register's standing words — twenty-four of them.
    await tester.ensureVisible(
      find.text('Teleregister Automatic Quotation Board'),
    );
    await tester.pumpAndSettle();
    expect(find.text('Teleregister Automatic Quotation Board'), findsOneWidget);
    expect(find.text('A Larger Quotations Board'), findsOneWidget);
    expect(find.text('Dow Jones Broad Tape'), findsOneWidget);
    expect(find.text('Quotron Desk Quotation System'), findsOneWidget);
    expect(
      find.text('Trans-Lux Trans-Video Closed-Circuit System'),
      findsOneWidget,
    );
    expect(
      find.textContaining('the record carries no price for it'),
      findsNWidgets(24),
    );
    // A future node of the far end stands drawn whole in
    // 1926: the Bloomberg terminal, named and priced.
    await tester.ensureVisible(find.text('Bloomberg Terminal'));
    await tester.pumpAndSettle();
    expect(find.text('Bloomberg Terminal'), findsOneWidget);
    // The board's enlargement stands open in January 1926
    // at its set figure of 100 dollars, and its plaque
    // takes it.
    await tester.ensureVisible(
      find.bySemanticsLabel('Buy the A Larger Quotations Board for \$100'),
    );
    await tester.pumpAndSettle();
    await tester.tap(
      find.bySemanticsLabel('Buy the A Larger Quotations Board for \$100'),
    );
    await tester.pumpAndSettle();
    expect(
      find.textContaining('A Larger Quotations Board stands in the office'),
      findsOneWidget,
    );
    expect(
      find.textContaining('Owned outright — a purchase is permanent'),
      findsOneWidget,
    );
  });

  // ---------------------------------------------------------
  // The tech tree (0.14.x; Decisions 188 to 230, Dec 20,
  // 2026): the catalog whole at its set figures, the
  // qualification law's size measure, the Bloomberg branch
  // and its lock-in, the road back, the per-seat steps, the
  // unpaid run's cut-off, the wire's gate, and the tree
  // page's accessibility gate.
  // ---------------------------------------------------------

  test('The tree catalog stands whole: every node priced, '
      'the families covering the catalog once each', () {
    expect(kEra1FixtureCatalog.length, 55);
    for (final FixtureCatalogEntry entry in kEra1FixtureCatalog) {
      expect(
        entry.priceCents > 0 || entry.monthlyLeaseCents > 0,
        isTrue,
        reason: entry.id,
      );
    }
    final Set<String> familyIDs = <String>{
      for (final TechTreeFamily family in kTechTreeFamilies)
        ...family.nodeIDs,
    };
    expect(familyIDs.length, kEra1FixtureCatalog.length);
    expect(
      familyIDs,
      kEra1FixtureCatalog
          .map((FixtureCatalogEntry entry) => entry.id)
          .toSet(),
    );
    // The register's twenty-four nodes, at the register
    // price file's figures (Decision 227).
    const Map<String, (int, int)> registerFigures =
        <String, (int, int)>{
          'teleregister-board': (0, 7500),
          'board-enlargement': (10000, 0),
          'dow-jones-broad-tape': (0, 3500),
          'quotron-desk-unit': (0, 10000),
          'trans-video': (0, 6000),
          'back-office-processing': (0, 25000),
          'private-wire': (0, 10000),
          'instinet': (0, 10000),
          'dot-superdot': (0, 7500),
          'fix-connectivity': (250000, 0),
          'order-management-system': (0, 20000),
          'algorithmic-trading': (500000, 0),
          'twx': (0, 1500),
          'trading-turrets': (0, 5000),
          'electronic-mail': (0, 2500),
          'recorded-telephone-lines': (50000, 0),
          'firm-computer': (1000000, 0),
          'worm-email-archive': (0, 10000),
          'cloud': (0, 20000),
          'client-portal': (0, 15000),
          'social-media-presence': (0, 5000),
          'research-distribution': (0, 10000),
          'blackberry': (0, 4000),
          'cybersecurity': (0, 15000),
        };
    expect(
      kEra1FixtureCatalog
          .where((FixtureCatalogEntry entry) => entry.registerNode)
          .length,
      24,
    );
    registerFigures.forEach((String id, (int, int) figures) {
      final FixtureCatalogEntry entry = fixtureCatalogEntry(id)!;
      expect(entry.registerNode, isTrue, reason: id);
      expect(entry.priceCents, figures.$1, reason: id);
      expect(entry.monthlyLeaseCents, figures.$2, reason: id);
    });
    // FIX prices the implementation; the protocol stands
    // documented free and royalty-free in its note, and the
    // archive's fine stands in its note as the price of
    // absence.
    expect(
      fixtureCatalogEntry(
        'fix-connectivity',
      )!.sourceNote.contains('free and royalty-free'),
      isTrue,
    );
    expect(
      fixtureCatalogEntry(
        'worm-email-archive',
      )!.sourceNote.contains('1.65 million dollars'),
      isTrue,
    );
    // The prerequisites the walk set beyond the chains.
    expect(
      fixtureCatalogEntry('electronic-mail')!.requiresFixtureID,
      'worm-email-archive',
    );
    expect(
      fixtureCatalogEntry('client-portal')!.requiresFixtureID,
      'firm-website',
    );
    expect(
      fixtureCatalogEntry('order-management-system')!.requiresFixtureID,
      'fix-connectivity',
    );
    expect(
      fixtureCatalogEntry('social-media-presence')!.requiresFixtureID,
      'worm-email-archive',
    );
    expect(
      fixtureCatalogEntry('cybersecurity')!.requiresFixtureID,
      'internet-connection',
    );
  });

  test('The face turns, the T1, the website, and the '
      'per-seat services stand at their ruled figures', () {
    // Decision 226: the faces at 50, 75, 499.95, and 100.
    expect(fixtureCatalogEntry('radio-tabletop-face')!.priceCents, 5000);
    expect(
      fixtureCatalogEntry('radio-tabletop-face')!.requiresFixtureID,
      'radio-console',
    );
    expect(fixtureCatalogEntry('radio-desktop-face')!.priceCents, 7500);
    expect(
      fixtureCatalogEntry('television-color-face')!.priceCents,
      49995,
    );
    expect(
      fixtureCatalogEntry('television-color-face')!.requiresFixtureID,
      'television-console',
    );
    expect(
      fixtureCatalogEntry('television-market-programming')!.priceCents,
      10000,
    );
    // Decision 228: the T1 at 750 a month, keyed April
    // 1989, closed to new purchase at June 30, 2021.
    final FixtureCatalogEntry t1 = fixtureCatalogEntry('t1-line')!;
    expect(t1.monthlyLeaseCents, 75000);
    expect(
      t1.availableOn(const GameDate(year: 1989, month: 3, day: 31)),
      isFalse,
    );
    expect(
      t1.availableOn(const GameDate(year: 1989, month: 4, day: 1)),
      isTrue,
    );
    expect(
      t1.availableOn(const GameDate(year: 2021, month: 6, day: 29)),
      isTrue,
    );
    expect(
      t1.availableOn(const GameDate(year: 2021, month: 6, day: 30)),
      isFalse,
    );
    // Decision 203: the website at the build's point inside
    // the documented small-firm range, 7,500 dollars once.
    final FixtureCatalogEntry website = fixtureCatalogEntry(
      'firm-website',
    )!;
    expect(website.priceCents, 750000);
    expect(
      website.availableFrom,
      const GameDate(year: 1996, month: 1, day: 1),
    );
    // Decisions 190 and 222: the per-seat services.
    final FixtureCatalogEntry reading = fixtureCatalogEntry(
      'reading-machine',
    )!;
    expect(reading.perSeat, isTrue);
    expect(reading.monthlyLeaseCents, 3000);
    final FixtureCatalogEntry crm = fixtureCatalogEntry(
      'client-relationship-system',
    )!;
    expect(crm.perSeat, isTrue);
    expect(crm.monthlyLeaseCents, 6500);
    // Decision 212: co-location at the documented 1,200 a
    // month, under the size measure.
    final FixtureCatalogEntry colo = fixtureCatalogEntry('co-location')!;
    expect(colo.monthlyLeaseCents, 120000);
    expect(colo.netWorthGateCents, kTechTreeNetWorthGateCents);
    expect(kTechTreeNetWorthGateCents, 50000000);
    // Decision 195: the Bloomberg road at its choice point.
    expect(
      bloombergMonthlyLeaseCentsOn(
        const GameDate(year: 1999, month: 1, day: 1),
      ),
      160000,
    );
    expect(
      bloombergMonthlyLeaseCentsOn(
        const GameDate(year: 2003, month: 12, day: 31),
      ),
      160000,
    );
    expect(
      bloombergMonthlyLeaseCentsOn(
        const GameDate(year: 2004, month: 1, day: 1),
      ),
      170000,
    );
    expect(
      bloombergMonthlyLeaseCentsOn(
        const GameDate(year: 2019, month: 1, day: 1),
      ),
      225000,
    );
    expect(
      bloombergMonthlyLeaseCentsOn(
        const GameDate(year: 2023, month: 1, day: 1),
      ),
      250000,
    );
    expect(
      bloombergMonthlyLeaseCentsOn(
        const GameDate(year: 2025, month: 1, day: 1),
      ),
      266500,
    );
  });

  test('The second line\u2019s putting-in charge is charged '
      'at the taking (Decision 192)', () {
    final MarketDataPack pack = const PackLoader().loadFromJsonString(
      File('assets/packs/starter-1926-h1.json').readAsStringSync(),
    );
    final GameEngine engine = _foundingEngine(pack);
    final HouseState house = seedHouseState(
      openedOn: const GameDate(year: 1938, month: 7, day: 1),
      headBrokerName: 'Elias Chen',
    );
    final FixtureCatalogEntry line = fixtureCatalogEntry(
      'second-telephone-line',
    )!;
    expect(
      buyFixture(
        engine: engine,
        house: house,
        entry: line,
        today: const GameDate(year: 1938, month: 7, day: 1),
      ),
      FixturePurchaseOutcome.bought,
    );
    // Five dollars left the cash at the taking; the rent
    // itself waits on the settlement.
    expect(engine.firmPortfolio.cashCents, 1400000 - 500);
    // A firm holding four dollars cannot take the line.
    final GameEngine poor = _foundingEngine(pack);
    poor.firmPortfolio.debitCash(1400000 - 4);
    final HouseState poorHouse = seedHouseState(
      openedOn: const GameDate(year: 1938, month: 7, day: 1),
      headBrokerName: 'Elias Chen',
    );
    expect(
      buyFixture(
        engine: poor,
        house: poorHouse,
        entry: line,
        today: const GameDate(year: 1938, month: 7, day: 1),
      ),
      FixturePurchaseOutcome.insufficientFunds,
    );
    expect(poorHouse.fixtureFor('second-telephone-line'), isNull);
  });

  test('The Bloomberg branch: the stored rate, the keyed '
      'settlement, the term, and the desk form', () {
    final MarketDataPack pack = const PackLoader().loadFromJsonString(
      File('assets/packs/starter-1926-h1.json').readAsStringSync(),
    );
    final FixtureCatalogEntry bloomberg = fixtureCatalogEntry(
      'bloomberg-terminal',
    )!;
    final FixtureCatalogEntry workstation = fixtureCatalogEntry(
      'desk-workstation',
    )!;
    // The taking stores the road's first point, and the
    // settlement splits at the 2004 keying.
    final GameEngine engine = _foundingEngine(pack);
    engine.firmPortfolio.creditCash(20000000);
    final HouseState house = seedHouseState(
      openedOn: const GameDate(year: 1999, month: 1, day: 1),
      headBrokerName: 'Elias Chen',
    );
    expect(
      buyFixture(
        engine: engine,
        house: house,
        entry: bloomberg,
        today: const GameDate(year: 1999, month: 1, day: 1),
      ),
      FixturePurchaseOutcome.bought,
    );
    expect(
      house.fixtureFor('bloomberg-terminal')!.monthlyLeaseCents,
      160000,
    );
    final LeaseSettlement settled = settleFixtureLeases(
      engine: engine,
      house: house,
      today: const GameDate(year: 2004, month: 7, day: 1),
    )!;
    expect(
      settled.lines.any(
        (String line) => line.contains(
          '60 months at \$1,600 a month and 6 months at '
          '\$1,700 a month: \$106,200.',
        ),
      ),
      isTrue,
    );
    // The two-year minimum term holds the road back, and
    // opens it at the term's morning.
    expect(
      returnFixture(
        engine: engine,
        house: house,
        entry: bloomberg,
        today: const GameDate(year: 2000, month: 6, day: 1),
      ),
      FixtureReturnOutcome.termStanding,
    );
    expect(
      returnFixture(
        engine: engine,
        house: house,
        entry: bloomberg,
        today: const GameDate(year: 2001, month: 1, day: 1),
      ),
      FixtureReturnOutcome.returned,
    );
    expect(house.fixtureFor('bloomberg-terminal'), isNull);
    // The desk form refuses both ways, and the returns free
    // it: a workstation standing refuses the terminal.
    final GameEngine engine2 = _foundingEngine(pack);
    final HouseState house2 = seedHouseState(
      openedOn: const GameDate(year: 1988, month: 1, day: 1),
      headBrokerName: 'Elias Chen',
    );
    expect(
      buyFixture(
        engine: engine2,
        house: house2,
        entry: workstation,
        today: const GameDate(year: 1988, month: 1, day: 1),
      ),
      FixturePurchaseOutcome.bought,
    );
    expect(
      buyFixture(
        engine: engine2,
        house: house2,
        entry: bloomberg,
        today: const GameDate(year: 1999, month: 1, day: 1),
      ),
      FixturePurchaseOutcome.deskFormHeld,
    );
    expect(
      returnFixture(
        engine: engine2,
        house: house2,
        entry: workstation,
        today: const GameDate(year: 1999, month: 1, day: 1),
      ),
      FixtureReturnOutcome.returned,
    );
    expect(
      buyFixture(
        engine: engine2,
        house: house2,
        entry: bloomberg,
        today: const GameDate(year: 1999, month: 1, day: 1),
      ),
      FixturePurchaseOutcome.bought,
    );
    expect(
      buyFixture(
        engine: engine2,
        house: house2,
        entry: workstation,
        today: const GameDate(year: 1999, month: 1, day: 1),
      ),
      FixturePurchaseOutcome.deskFormHeld,
    );
  });

  test('The road back: chains unwind from their end, '
      'purchases are permanent, and a return stops the rent', () {
    final MarketDataPack pack = const PackLoader().loadFromJsonString(
      File('assets/packs/starter-1926-h1.json').readAsStringSync(),
    );
    final GameEngine engine = _foundingEngine(pack);
    final HouseState house = seedHouseState(
      openedOn: const GameDate(year: 1988, month: 1, day: 1),
      headBrokerName: 'Elias Chen',
    );
    final FixtureCatalogEntry first = fixtureCatalogEntry(
      'desk-workstation',
    )!;
    final FixtureCatalogEntry second = fixtureCatalogEntry(
      'desk-workstation-second',
    )!;
    buyFixture(
      engine: engine,
      house: house,
      entry: first,
      today: const GameDate(year: 1988, month: 1, day: 1),
    );
    buyFixture(
      engine: engine,
      house: house,
      entry: second,
      today: const GameDate(year: 1988, month: 1, day: 1),
    );
    expect(
      returnFixture(
        engine: engine,
        house: house,
        entry: first,
        today: const GameDate(year: 1988, month: 6, day: 1),
      ),
      FixtureReturnOutcome.chainBlocked,
    );
    expect(
      returnFixture(
        engine: engine,
        house: house,
        entry: second,
        today: const GameDate(year: 1988, month: 6, day: 1),
      ),
      FixtureReturnOutcome.returned,
    );
    expect(
      returnFixture(
        engine: engine,
        house: house,
        entry: first,
        today: const GameDate(year: 1988, month: 6, day: 1),
      ),
      FixtureReturnOutcome.returned,
    );
    // A purchase carries no road back.
    final FixtureCatalogEntry radio = fixtureCatalogEntry('radio-console')!;
    final HouseState house2 = seedHouseState(
      openedOn: const GameDate(year: 1931, month: 1, day: 1),
      headBrokerName: 'Elias Chen',
    );
    buyFixture(
      engine: engine,
      house: house2,
      entry: radio,
      today: const GameDate(year: 1931, month: 1, day: 1),
    );
    expect(
      returnFixture(
        engine: engine,
        house: house2,
        entry: radio,
        today: const GameDate(year: 1931, month: 6, day: 1),
      ),
      FixtureReturnOutcome.notALease,
    );
    // A returned lease stops its rent at the next
    // settlement: the Trans-Lux's 50 dollars stands for
    // the two months held and no further.
    final FixtureCatalogEntry transLux = fixtureCatalogEntry('trans-lux')!;
    final HouseState house3 = seedHouseState(
      openedOn: const GameDate(year: 1927, month: 1, day: 1),
      headBrokerName: 'Elias Chen',
    );
    buyFixture(
      engine: engine,
      house: house3,
      entry: transLux,
      today: const GameDate(year: 1927, month: 1, day: 1),
    );
    final LeaseSettlement held = settleFixtureLeases(
      engine: engine,
      house: house3,
      today: const GameDate(year: 1927, month: 3, day: 1),
    )!;
    expect(held.chargedCents, 2 * 2500 + 2 * 5000);
    expect(
      returnFixture(
        engine: engine,
        house: house3,
        entry: transLux,
        today: const GameDate(year: 1927, month: 3, day: 1),
      ),
      FixtureReturnOutcome.returned,
    );
    final LeaseSettlement after = settleFixtureLeases(
      engine: engine,
      house: house3,
      today: const GameDate(year: 1927, month: 5, day: 1),
    )!;
    expect(after.chargedCents, 2 * 2500);
  });

  test('The per-seat services step by seats, capped by the '
      'desks in the room', () {
    final MarketDataPack pack = const PackLoader().loadFromJsonString(
      File('assets/packs/starter-1926-h1.json').readAsStringSync(),
    );
    final GameEngine engine = _foundingEngine(pack);
    final HouseState house = seedHouseState(
      openedOn: const GameDate(year: 2023, month: 11, day: 1),
      headBrokerName: 'Elias Chen',
    );
    final FixtureCatalogEntry reading = fixtureCatalogEntry(
      'reading-machine',
    )!;
    expect(fixtureSeatCap(house), 1);
    expect(
      buyFixture(
        engine: engine,
        house: house,
        entry: reading,
        today: const GameDate(year: 2023, month: 11, day: 1),
      ),
      FixturePurchaseOutcome.bought,
    );
    expect(house.fixtureFor('reading-machine')!.seats, 1);
    // One desk in the room: the second seat refuses.
    expect(
      buyFixture(
        engine: engine,
        house: house,
        entry: reading,
        today: const GameDate(year: 2023, month: 11, day: 1),
      ),
      FixturePurchaseOutcome.seatLimitReached,
    );
    house.brokers.add(
      StaffBroker(
        brokerID: 'broker-june-park',
        name: 'June Park',
        isHeadBroker: false,
      ),
    );
    expect(fixtureSeatCap(house), 2);
    expect(
      buyFixture(
        engine: engine,
        house: house,
        entry: reading,
        today: const GameDate(year: 2023, month: 11, day: 1),
      ),
      FixturePurchaseOutcome.bought,
    );
    expect(house.fixtureFor('reading-machine')!.seats, 2);
    // The settlement reads the charge once for each seat.
    final LeaseSettlement settled = settleFixtureLeases(
      engine: engine,
      house: house,
      today: const GameDate(year: 2023, month: 12, day: 1),
    )!;
    expect(settled.chargedCents, 2500 + 2 * 3000);
    expect(
      settled.lines.any(
        (String line) => line.contains('for each of 2 seats'),
      ),
      isTrue,
    );
    // The road back steps a seat down, then lets the
    // service go.
    expect(
      returnFixture(
        engine: engine,
        house: house,
        entry: reading,
        today: const GameDate(year: 2023, month: 12, day: 1),
      ),
      FixtureReturnOutcome.returned,
    );
    expect(house.fixtureFor('reading-machine')!.seats, 1);
    expect(
      returnFixture(
        engine: engine,
        house: house,
        entry: reading,
        today: const GameDate(year: 2023, month: 12, day: 1),
      ),
      FixtureReturnOutcome.returned,
    );
    expect(house.fixtureFor('reading-machine'), isNull);
    expect(
      returnFixture(
        engine: engine,
        house: house,
        entry: reading,
        today: const GameDate(year: 2023, month: 12, day: 1),
      ),
      FixtureReturnOutcome.notHeld,
    );
  });

  test('The cut-off ends the taken leases at the third '
      'unpaid settlement, and the owing stands entire', () {
    final MarketDataPack pack = const PackLoader().loadFromJsonString(
      File('assets/packs/starter-1926-h1.json').readAsStringSync(),
    );
    final GameEngine engine = _foundingEngine(pack);
    final HouseState house = seedHouseState(
      openedOn: const GameDate(year: 1927, month: 1, day: 1),
      headBrokerName: 'Elias Chen',
    );
    final FixtureCatalogEntry transLux = fixtureCatalogEntry('trans-lux')!;
    final FixtureCatalogEntry enlargement = fixtureCatalogEntry(
      'board-enlargement',
    )!;
    buyFixture(
      engine: engine,
      house: house,
      entry: transLux,
      today: const GameDate(year: 1927, month: 1, day: 1),
    );
    buyFixture(
      engine: engine,
      house: house,
      entry: enlargement,
      today: const GameDate(year: 1927, month: 1, day: 1),
    );
    expect(boardMeasure(house), 14);
    engine.firmPortfolio.debitCash(engine.firmPortfolio.cashCents);
    expect(engine.firmPortfolio.cashCents, 0);
    final LeaseSettlement first = settleFixtureLeases(
      engine: engine,
      house: house,
      today: const GameDate(year: 1927, month: 2, day: 1),
    )!;
    expect(first.paidCents, 0);
    expect(first.cutOffNames, isEmpty);
    expect(house.leaseUnpaidRun, 1);
    final LeaseSettlement second = settleFixtureLeases(
      engine: engine,
      house: house,
      today: const GameDate(year: 1927, month: 3, day: 1),
    )!;
    expect(second.cutOffNames, isEmpty);
    expect(house.leaseUnpaidRun, 2);
    final LeaseSettlement third = settleFixtureLeases(
      engine: engine,
      house: house,
      today: const GameDate(year: 1927, month: 4, day: 1),
    )!;
    expect(third.cutOffNames, <String>['Trans-Lux Projection Service']);
    expect(house.fixtureFor('trans-lux'), isNull);
    // The purchase stands, the ticker stands, and the
    // owing stands entire in the book.
    expect(house.fixtureFor('board-enlargement'), isNotNull);
    expect(boardMeasure(house), 14);
    expect(house.leaseOwedCents, 3 * 7500);
    expect(house.leaseUnpaidRun, 0);
    // Funded again, the next settlement pays the owing
    // first: the whole of it, ahead of the month's own
    // ticker rent standing in the same charge.
    engine.firmPortfolio.creditCash(100000);
    final LeaseSettlement cleared = settleFixtureLeases(
      engine: engine,
      house: house,
      today: const GameDate(year: 1927, month: 5, day: 1),
    )!;
    expect(cleared.chargedCents, 22500 + 2500);
    expect(cleared.paidCents, 25000);
    expect(house.leaseOwedCents, 0);
  });

  test('Co-location waits on the size measure '
      '(Decisions 212 and 225)', () {
    final MarketDataPack pack = const PackLoader().loadFromJsonString(
      File('assets/packs/starter-1926-h1.json').readAsStringSync(),
    );
    final GameEngine engine = _foundingEngine(pack);
    final HouseState house = seedHouseState(
      openedOn: const GameDate(year: 2010, month: 9, day: 21),
      headBrokerName: 'Elias Chen',
    );
    final FixtureCatalogEntry colo = fixtureCatalogEntry('co-location')!;
    expect(
      buyFixture(
        engine: engine,
        house: house,
        entry: colo,
        today: const GameDate(year: 2010, month: 9, day: 21),
      ),
      FixturePurchaseOutcome.belowNetWorthGate,
    );
    expect(house.fixtureFor('co-location'), isNull);
    engine.firmPortfolio.creditCash(60000000);
    expect(
      buyFixture(
        engine: engine,
        house: house,
        entry: colo,
        today: const GameDate(year: 2010, month: 9, day: 21),
      ),
      FixturePurchaseOutcome.bought,
    );
    expect(house.fixtureFor('co-location'), isNotNull);
  });

  test('The wire refuses before a connection is taken '
      '(Decision 189)', () {
    final ClientAccountState account = ClientAccountState(
      clientID: 'clara-bowtie',
      joinedOn: const GameDate(year: 1996, month: 3, day: 1),
      standing: 78,
    );
    // Before the wire's own morning, connection or none.
    expect(
      openWireAccount(
        account: account,
        today: const GameDate(year: 1996, month: 1, day: 15),
        connectionHeld: true,
      ),
      isNotNull,
    );
    final String? refusal = openWireAccount(
      account: account,
      today: const GameDate(year: 1996, month: 3, day: 1),
      connectionHeld: false,
    );
    expect(refusal, isNotNull);
    expect(refusal, contains('no connection stands in the office'));
    expect(account.wireOpenedOn, isNull);
    expect(
      openWireAccount(
        account: account,
        today: const GameDate(year: 1996, month: 3, day: 1),
        connectionHeld: true,
      ),
      isNull,
    );
    expect(
      account.wireOpenedOn,
      const GameDate(year: 1996, month: 3, day: 1),
    );
    // The gate reads the house's own holdings.
    final HouseState house = seedHouseState(
      openedOn: const GameDate(year: 1996, month: 3, day: 1),
      headBrokerName: 'Elias Chen',
    );
    expect(wireConnectionHeld(house), isFalse);
    house.fixtures.add(
      const OwnedFixture(
        fixtureID: 't1-line',
        boughtOn: GameDate(year: 1996, month: 3, day: 1),
        pricePaidCents: 0,
        monthlyLeaseCents: 75000,
      ),
    );
    expect(wireConnectionHeld(house), isTrue);
  });

  test('The house book round-trips the seats and the '
      'unpaid run', () {
    final HouseState house = seedHouseState(
      openedOn: const GameDate(year: 2023, month: 11, day: 1),
      headBrokerName: 'Elias Chen',
    );
    house.fixtures.add(
      const OwnedFixture(
        fixtureID: 'reading-machine',
        boughtOn: GameDate(year: 2023, month: 11, day: 1),
        pricePaidCents: 0,
        monthlyLeaseCents: 3000,
        seats: 3,
      ),
    );
    house.leaseUnpaidRun = 2;
    final HouseState restored = HouseState.fromJson(
      parseJson(house.encodeCanonical()),
    );
    expect(restored, house);
    expect(restored.fixtureFor('reading-machine')!.seats, 3);
    expect(restored.leaseUnpaidRun, 2);
  });

  testWidgets('The Supply Catalog page passes the '
      'accessibility gate', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    _tempSaveFolder(tester);
    final SemanticsHandle semantics = tester.ensureSemantics();
    await tester.pumpWidget(const StocksDynastyApp());
    await tester.pumpAndSettle();
    await _foundAndOpenOffice(tester);
    await tester.ensureVisible(find.text('The Supply Catalog'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('The Supply Catalog'));
    await tester.pumpAndSettle();
    expect(find.byType(FixturesPage), findsOneWidget);
    await expectLater(tester, meetsGuideline(textContrastGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    semantics.dispose();
  });

  // The watch control (the board law): a name marked at its
  // company page stands in the house book, and the marking
  // reads both ways on the plaque.
  testWidgets('A name is watched at its company page', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    _tempSaveFolder(tester);
    await tester.pumpWidget(const StocksDynastyApp());
    await tester.pumpAndSettle();
    await _foundAndOpenOffice(tester);
    await tester.ensureVisible(find.text('Trading Floor'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Trading Floor'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(
      find.byKey(const ValueKey<String>('board-row-united-states-steel')),
    );
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(const ValueKey<String>('board-row-united-states-steel')),
    );
    await tester.pumpAndSettle();
    final Finder door = find.byKey(
      const ValueKey<String>('ticket-company-detail'),
    );
    await tester.ensureVisible(door);
    await tester.pumpAndSettle();
    await tester.tap(door);
    await tester.pumpAndSettle();
    expect(find.byType(CompanyDetailPage), findsOneWidget);

    await tester.ensureVisible(find.text('Watch This Name'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Watch This Name'));
    await tester.pumpAndSettle();
    expect(find.text('On the Board — Stop Watching'), findsOneWidget);
    await tester.tap(find.text('On the Board — Stop Watching'));
    await tester.pumpAndSettle();
    expect(find.text('Watch This Name'), findsOneWidget);
  });

  // ---------------------------------------------------------
  // The Venture Desk (the 0.5.x opening build, Decisions 49
  // to 77 and Rulings R-1 to R-3): the catalog as ruled, the
  // book's empty opening at the founding and its round trip
  // (the venture opening fix, Dec 24, 2026), the closings
  // called and the stages landed on their dates out of firm
  // cash alone, the owing discipline where the cash cannot
  // cover a call, and the desk page itself — its empty book
  // at the founding, its October 1926 circular, the
  // accessibility gate over the desk, and the book written
  // with the firm and read back whole.
  // Expectations are read from the catalog's own data, never
  // worked out by hand.
  // ---------------------------------------------------------

  test('The venture catalog carries the era as ruled', () {
    // Twenty-seven desk records under the research catalog's
    // twenty-four numbers, four of them the founding year's
    // first offerings (E1-02).
    expect(kEra1VentureCatalog.length, 27);
    expect(
      kEra1VentureCatalog
          .map((VentureRecord record) => record.catalogRef)
          .toSet()
          .length,
      24,
    );
    expect(
      kEra1VentureCatalog
          .where((VentureRecord record) => record.catalogRef == 'E1-02')
          .length,
      4,
    );
    // Ruling R-1: the Young Loan stands at the $5,000
    // standard ticket through the selling group.
    expect(ventureRecordFor('young-loan')!.allottedCents, 500000);
    // Ruling R-2: the famous names as drawn — Kreuger and the
    // Lehman Corporation named; the trading corporation and
    // the leveraged trust stripped of the names that are the
    // trap.
    expect(ventureRecordFor('kreuger-and-toll')!.name, contains('Kreuger'));
    expect(ventureRecordFor('lehman-corporation')!.name, contains('Lehman'));
    expect(
      ventureRecordFor('sponsored-trading-corporation')!.name,
      isNot(contains('Goldman')),
    );
    expect(
      ventureRecordFor('leveraged-investment-trust')!.name,
      isNot(contains('Shenandoah')),
    );
    // The era's drought honored: no circular is dated in
    // 1934.
    expect(
      kEra1VentureCatalog.any(
        (VentureRecord record) => record.offerDate.year == 1934,
      ),
      isFalse,
    );
    // Every record in its own order: the closing never
    // precedes the circular, and the stages stand in date
    // order.
    for (final VentureRecord record in kEra1VentureCatalog) {
      expect(record.closingDate >= record.offerDate, isTrue, reason: record.id);
      for (int i = 1; i < record.stages.length; i++) {
        expect(
          record.stages[i].date >= record.stages[i - 1].date,
          isTrue,
          reason: record.id,
        );
      }
    }
  });

  test('The venture book opens empty at the founding and '
      'round-trips', () {
    final VentureBookState book = seedVentureBook(
      openedOn: const GameDate(year: 1926, month: 1, day: 2),
    );
    // Gregory's ruling (Dec 24, 2026): the firm opens having
    // accepted nothing — no holdings, no totals, no passed
    // offers. The drawing's four ventures stand in the
    // catalog as offerings, not on this book.
    expect(book.holdings, isEmpty);
    expect(book.passedOfferIDs, isEmpty);
    expect(book.totalCommittedCents, 0);
    expect(book.totalValueCents, 0);
    expect(book.totalSettledInCashCents, 0);
    final VentureBookState restored = VentureBookState.fromJson(
      parseJson(book.encodeCanonical()),
    );
    expect(restored, book);
    expect(restored.encodeCanonical(), book.encodeCanonical());
  });

  test('Venture closings call and stages land on their dates', () {
    final GameEngine engine = _foundingEngine(_ventureFixturePack());
    final VentureBookState book = seedVentureBook(
      openedOn: engine.clock.currentDate,
    );
    final int cashAtOpen = engine.firmPortfolio.cashCents;
    // Nothing lands before its date.
    reconcileVentures(
      book: book,
      engine: engine,
      today: const GameDate(year: 1926, month: 1, day: 30),
      firmSeed: 42,
    );
    expect(engine.firmPortfolio.cashCents, cashAtOpen);
    // The Caribbean closing: the commitment is called out of
    // firm cash and the fees land with it — the figures read
    // from the record itself. The venture stands on the book
    // from a taking at its circular (the venture opening
    // fix): the pledge itself moves no money.
    final VentureRecord record = ventureRecordFor('standing-caribbean-sugar')!;
    expect(
      acceptVenture(
        engine: engine,
        book: book,
        record: record,
        today: record.offerDate,
      ),
      VentureAcceptOutcome.accepted,
    );
    expect(engine.firmPortfolio.cashCents, cashAtOpen);
    final VentureStage fees = record.stages.firstWhere(
      (VentureStage stage) => stage.kind == VentureStageKind.feesAtClosing,
    );
    reconcileVentures(
      book: book,
      engine: engine,
      today: record.closingDate,
      firmSeed: 42,
    );
    final VentureHolding holding = book.holdingFor(record.id)!;
    expect(holding.paidCents, record.allottedCents);
    expect(holding.stagesLanded, 1);
    expect(holding.stageReachedLabel, 'Fees Settled');
    expect(
      engine.firmPortfolio.cashCents,
      cashAtOpen - record.allottedCents + fees.feeCents,
    );
    // A second reconcile at the same morning lands nothing
    // twice.
    reconcileVentures(
      book: book,
      engine: engine,
      today: record.closingDate,
      firmSeed: 42,
    );
    expect(
      engine.firmPortfolio.cashCents,
      cashAtOpen - record.allottedCents + fees.feeCents,
    );
    expect(holding.stagesLanded, 1);
  });

  test('A final outcome pays the last value and settles', () {
    final GameEngine engine = _foundingEngine(_ventureFixturePack());
    final VentureBookState book = seedVentureBook(
      openedOn: engine.clock.currentDate,
    );
    final VentureRecord record = ventureRecordFor('standing-midland-aviation')!;
    final VentureStage finalStage = record.stages.last;
    expect(finalStage.kind, VentureStageKind.finalOutcome);
    // The venture stands on the book from a taking at its
    // circular (the venture opening fix).
    expect(
      acceptVenture(
        engine: engine,
        book: book,
        record: record,
        today: record.offerDate,
      ),
      VentureAcceptOutcome.accepted,
    );
    // The morning before the final: every earlier stage of
    // the book has landed, and the holding still stands open.
    reconcileVentures(
      book: book,
      engine: engine,
      today: finalStage.date.addingDays(-1),
      firmSeed: 42,
    );
    final VentureHolding holding = book.holdingFor(record.id)!;
    expect(holding.settled, isFalse);
    final int cashBefore = engine.firmPortfolio.cashCents;
    reconcileVentures(
      book: book,
      engine: engine,
      today: finalStage.date,
      firmSeed: 42,
    );
    expect(holding.settled, isTrue);
    expect(holding.valueCents, finalStage.valueAfterCents);
    expect(holding.stageReachedLabel, 'Final Outcome');
    expect(ventureNextStageLabel(holding), 'Settled');
    expect(
      engine.firmPortfolio.cashCents,
      cashBefore + finalStage.valueAfterCents,
    );
  });

  test('A closing the cash cannot cover stands owing', () {
    final GameEngine engine = _foundingEngine(_ventureFixturePack());
    final VentureBookState book = VentureBookState(
      openedOn: engine.clock.currentDate,
    );
    final VentureRecord record = ventureRecordFor('republic-of-peru')!;
    expect(
      acceptVenture(
        engine: engine,
        book: book,
        record: record,
        today: record.offerDate,
      ),
      VentureAcceptOutcome.accepted,
    );
    // The pledge itself moves no money.
    expect(
      engine.firmPortfolio.cashCents,
      Difficulty.standard.startingCapitalCents,
    );
    // The cash is drained below the commitment before the
    // closing: the call pays what stands, the rest stands
    // owing on the holding, and the fees still land.
    const int leave = 100000;
    engine.firmPortfolio.debitCash(engine.firmPortfolio.cashCents - leave);
    final VentureStage fees = record.stages.firstWhere(
      (VentureStage stage) => stage.kind == VentureStageKind.feesAtClosing,
    );
    reconcileVentures(
      book: book,
      engine: engine,
      today: record.closingDate,
      firmSeed: 42,
    );
    final VentureHolding holding = book.holdingFor(record.id)!;
    expect(holding.paidCents, leave);
    expect(holding.unpaidCents, record.allottedCents - leave);
    expect(engine.firmPortfolio.cashCents, fees.feeCents);
    // Cash restored: the owing is paid at the next reconcile.
    engine.firmPortfolio.creditCash(record.allottedCents);
    reconcileVentures(
      book: book,
      engine: engine,
      today: record.closingDate.addingDays(1),
      firmSeed: 42,
    );
    expect(holding.unpaidCents, 0);
    expect(engine.firmPortfolio.cashCents, fees.feeCents + leave);
  });

  test('The era-boundary holdings stand open at their last marks', () {
    final GameEngine engine = _foundingEngineWithDifficulty(
      _ventureFixturePack(),
      Difficulty.classroom,
    );
    final VentureBookState book = VentureBookState(
      openedOn: engine.clock.currentDate,
    );
    // Ruling R-3's three: Peru and the two German records.
    for (final String id in <String>[
      'republic-of-peru',
      'german-municipal-loan',
      'young-loan',
    ]) {
      final VentureRecord record = ventureRecordFor(id)!;
      expect(
        acceptVenture(
          engine: engine,
          book: book,
          record: record,
          today: record.offerDate,
        ),
        VentureAcceptOutcome.accepted,
        reason: id,
      );
    }
    reconcileVentures(
      book: book,
      engine: engine,
      today: const GameDate(year: 1936, month: 12, day: 31),
      firmSeed: 42,
    );
    for (final String id in <String>[
      'republic-of-peru',
      'german-municipal-loan',
      'young-loan',
    ]) {
      final VentureRecord record = ventureRecordFor(id)!;
      final VentureHolding holding = book.holdingFor(id)!;
      expect(holding.settled, isFalse, reason: id);
      // The records run on into the later eras' books (the
      // Era 3 transition build appended their 1953 stages):
      // at the era's end the holding stands at the last
      // stage landed by December 1936.
      expect(
        holding.valueCents,
        record.stages
            .lastWhere(
              (VentureStage stage) =>
                  stage.date <= const GameDate(year: 1936, month: 12, day: 31),
            )
            .valueAfterCents,
        reason: id,
      );
      // Peru's book runs on into Era 2 (the Era Transition
      // build): its 1947 stage stands next. The two German
      // records carry no stage between 1936 and their 1953
      // settlements (Decision 113): the Young Loan's
      // conversion stands next, in January 1953, and the
      // municipal loan's signing in February.
      expect(ventureNextStageLabel(holding), switch (id) {
        'republic-of-peru' => 'Interim Mark · Jun 1947',
        'german-municipal-loan' => 'Interim Mark · Feb 1953',
        _ => 'Interim Mark · Jan 1953',
      }, reason: id);
    }
  });

  test('Offers stand between their dates and lapse at the closing', () {
    final VentureBookState book = VentureBookState(
      openedOn: const GameDate(year: 1926, month: 1, day: 2),
    );
    final VentureRecord record = ventureRecordFor('great-lakes-shipping')!;
    bool stands(GameDate date) => standingVentureOffers(
      book: book,
      today: date,
    ).any((VentureRecord offer) => offer.id == record.id);
    expect(stands(record.offerDate), isTrue);
    expect(stands(record.closingDate), isTrue);
    expect(stands(record.closingDate.addingDays(1)), isFalse);
    passVenture(book: book, record: record);
    expect(stands(record.offerDate), isFalse);
  });

  testWidgets('The Venture Desk opens from the office with '
      'an empty book', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    _tempSaveFolder(tester);
    await tester.pumpWidget(const StocksDynastyApp());
    await _foundAndOpenOffice(tester);
    await tester.ensureVisible(find.text('The Venture Desk'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('The Venture Desk'));
    await tester.pumpAndSettle();
    expect(find.byType(VentureDeskPage), findsOneWidget);
    expect(find.text('Firm Capital'), findsOneWidget);
    expect(find.text('Venture Holdings'), findsOneWidget);
    // The founding book stands empty (Gregory's ruling,
    // Dec 24, 2026): the firm holds no ventures, and the
    // four of the drawing stand nowhere on the page — they
    // reach the desk as circulars on their own dates, and
    // no circular stands on the founding morning either.
    expect(
      find.text(
        'The firm holds no ventures. A participation taken at '
        'the desk stands here from the morning it is taken.',
      ),
      findsOneWidget,
    );
    expect(find.text('Radio Parts Underwriting'), findsNothing);
    expect(find.text('Midland Aviation Syndicate'), findsNothing);
    expect(find.text('Caribbean Sugar Bonds'), findsNothing);
    expect(find.text('Continental Investment Trust'), findsNothing);
    expect(find.text('\$18,500'), findsNothing);
    expect(find.text('\$19,145'), findsNothing);
    expect(
      find.text(
        'Ventures are carried on the capital of the firm alone. '
        'Client money is never used for a venture.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('The October circular stands on the desk and a '
      'taking pledges it', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final Directory documents = _tempSaveFolder(tester);
    final GameEngine engine = _foundingEngine(_ventureFixturePack());
    // The morning stands after Radio Parts' own closing
    // (Oct 15): since the venture opening fix its circular
    // stands in the first half of October beside this one,
    // and the Great Lakes circular stands alone here.
    engine.clock.moveTo(const GameDate(year: 1926, month: 10, day: 16));
    final FirmSession session = FirmSession(
      engine: engine,
      firmName: 'Chen & Co.',
      firmID: 'firm-test-venture1',
      services: SaveServices.inDirectory(documents),
    );
    session.ventures = seedVentureBook(
      openedOn: const GameDate(year: 1926, month: 1, day: 2),
    );
    await tester.pumpWidget(
      MaterialApp(home: VentureDeskPage(session: session)),
    );
    await tester.pumpAndSettle();
    expect(find.text('Current Offers'), findsOneWidget);
    expect(find.text('Great Lakes Shipping Company'), findsOneWidget);
    expect(find.text('New Issue Offering'), findsOneWidget);
    expect(find.text('Allotted Participation'), findsOneWidget);
    expect(find.text('Participant'), findsOneWidget);
    expect(find.text('Accept Participation'), findsOneWidget);
    final int cashBefore = engine.firmPortfolio.cashCents;
    await tester.ensureVisible(find.text('Accept Participation'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Accept Participation'));
    await tester.pumpAndSettle();
    // A taking pledges the allotment and moves no money: the
    // commitment is called at the closing.
    expect(engine.firmPortfolio.cashCents, cashBefore);
    expect(session.ventures!.holdsRecord('great-lakes-shipping'), isTrue);
    expect(
      find.textContaining('stands behind the Great Lakes Shipping'),
      findsOneWidget,
    );
    // The holding stands in the ledger, Not Yet Closed — the
    // book's only holding, the book having opened empty.
    expect(find.text('Not Yet Closed'), findsOneWidget);
  });

  testWidgets('The Venture Desk passes the accessibility '
      'guidelines', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final SemanticsHandle semantics = tester.ensureSemantics();
    final Directory documents = _tempSaveFolder(tester);
    final GameEngine engine = _foundingEngine(_ventureFixturePack());
    engine.clock.moveTo(const GameDate(year: 1926, month: 10, day: 12));
    final FirmSession session = FirmSession(
      engine: engine,
      firmName: 'Chen & Co.',
      firmID: 'firm-test-venture1',
      services: SaveServices.inDirectory(documents),
    );
    session.ventures = seedVentureBook(
      openedOn: const GameDate(year: 1926, month: 1, day: 2),
    );
    await tester.pumpWidget(
      MaterialApp(home: VentureDeskPage(session: session)),
    );
    await tester.pumpAndSettle();
    // The desk is a core flow of the firm: the same automated
    // gate the trading floor stands under (Decision 106).
    await expectLater(tester, meetsGuideline(textContrastGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    semantics.dispose();
  });

  testWidgets('The venture book is written with the firm and '
      'read back whole', (WidgetTester tester) async {
    final Directory documents = _tempSaveFolder(tester);
    final GameEngine engine = _foundingEngine(_ventureFixturePack());
    final FirmSession session = FirmSession(
      engine: engine,
      firmName: 'Chen & Co.',
      firmID: 'firm-test-venture2',
      services: SaveServices.inDirectory(documents),
    );
    final VentureBookState book = seedVentureBook(
      openedOn: engine.clock.currentDate,
    );
    session.ventures = book;
    await tester.runAsync(() async {
      await session.saveNow();
    });
    final File file = File(
      '${documents.path}/saves/ventures/firm-test-venture2.json',
    );
    await _settleUntilLong(tester, () => file.existsSync());
    late final VentureBookState loaded;
    await tester.runAsync(() async {
      loaded = await FirmSaveStore.inDirectory(documents)
          .loadVentureBook('firm-test-venture2');
    });
    expect(loaded, book);
    expect(loaded.encodeCanonical(), book.encodeCanonical());
  });

  // ---------------------------------------------------------
  // The 0.15.x line — IPOs (Decisions 231 to 240): the
  // offering record stands in the pack, the New Issues Desk
  // states the pipeline by each record's own lead, the
  // allotment is taken in the firm name or a client's own
  // name on the offering morning, a roster taking seats at
  // first trading, an off-roster taking resolves in stages
  // and is never a position, and an offering that never
  // completes returns its takings entire. The fixture pack
  // stands in the Invented Century trial form; no verified
  // offering data stands anywhere in these tests.
  // ---------------------------------------------------------

  test('The New Issues book seeds empty and round-trips', () {
    final OfferingBookState book = seedOfferingBook(
      openedOn: const GameDate(year: 1928, month: 9, day: 28),
    );
    expect(book.participations, isEmpty);
    expect(book.passedKeys, isEmpty);
    book.participations.add(
      OfferingParticipation(
        offeringID: 'offering-meridian-radio',
        clientID: null,
        shares: 200,
        priceCents: 2000,
        takenOn: const GameDate(year: 1928, month: 10, day: 10),
        valueCents: 400000,
      ),
    );
    book.passedKeys.add('offering-klamath-timber@josie-bacon');
    final OfferingBookState restored = OfferingBookState.fromJson(
      book.toJson(),
    );
    expect(restored, book);
    expect(restored.encodeCanonical(), book.encodeCanonical());
    expect(
      restored.participationFor('offering-meridian-radio')!.totalCents,
      400000,
    );
    expect(
      restored.passedOffering(
        'offering-klamath-timber',
        clientID: 'josie-bacon',
      ),
      isTrue,
    );
  });

  test('The pipeline stands visible by the lead each record '
      'carries', () {
    final MarketDataPack pack = _offeringFixturePack();
    // Meridian's lead is twelve days: the morning before its
    // announcement morning it does not stand; on the morning
    // itself it stands ahead.
    expect(
      offeringsStandingAhead(
        pack: pack,
        today: const GameDate(year: 1928, month: 9, day: 27),
      ).map((OfferingRecord o) => o.id),
      isNot(contains('offering-meridian-radio')),
    );
    expect(
      offeringsStandingAhead(
        pack: pack,
        today: const GameDate(year: 1928, month: 9, day: 28),
      ).map((OfferingRecord o) => o.id),
      contains('offering-meridian-radio'),
    );
    // On the mockup morning, Meridian stands open, Allegheny
    // stands ahead, and Interstate — withdrawn on October 5 —
    // stands withdrawn and nowhere else.
    const GameDate mockupMorning = GameDate(
      year: 1928,
      month: 10,
      day: 10,
    );
    expect(
      offeringsOpenToday(pack: pack, today: mockupMorning)
          .map((OfferingRecord o) => o.id),
      containsAll(<String>[
        'offering-meridian-radio',
        'offering-harbor-light',
      ]),
    );
    expect(
      offeringsStandingAhead(pack: pack, today: mockupMorning)
          .map((OfferingRecord o) => o.id),
      contains('offering-allegheny-phonograph'),
    );
    expect(
      offeringsWithdrawn(pack: pack, today: mockupMorning)
          .map((OfferingRecord o) => o.id),
      <String>['offering-interstate-vending'],
    );
  });

  test('A fixed-ticket taking moves firm cash at the taking '
      'and seats at first trading', () {
    final MarketDataPack pack = _offeringFixturePack();
    final GameEngine engine = _foundingEngine(pack);
    final OfferingRecord offering = pack.offering(
      'offering-meridian-radio',
    )!;
    final OfferingBookState book = seedOfferingBook(
      openedOn: const GameDate(year: 1928, month: 9, day: 28),
    );
    // A day early the offering does not stand open.
    expect(
      takeOfferingAllotment(
        engine: engine,
        book: book,
        clientBook: null,
        offering: offering,
        today: const GameDate(year: 1928, month: 10, day: 9),
      ),
      OfferingTakeOutcome.notOpen,
    );
    final int cashBefore = engine.firmPortfolio.cashCents;
    expect(
      takeOfferingAllotment(
        engine: engine,
        book: book,
        clientBook: null,
        offering: offering,
        today: const GameDate(year: 1928, month: 10, day: 10),
      ),
      OfferingTakeOutcome.taken,
    );
    // The money moves at the taking: 200 shares at $20.
    expect(engine.firmPortfolio.cashCents, cashBefore - 400000);
    expect(engine.firmPortfolio.positionFor('meridian-radio'), isNull);
    // Between the mornings the reconciliation seats nothing.
    reconcileOfferings(
      book: book,
      engine: engine,
      clientBook: null,
      today: const GameDate(year: 1928, month: 10, day: 14),
      firmSeed: 42,
    );
    expect(engine.firmPortfolio.positionFor('meridian-radio'), isNull);
    // On the first-trading morning the position seats at its
    // offering cost.
    reconcileOfferings(
      book: book,
      engine: engine,
      clientBook: null,
      today: const GameDate(year: 1928, month: 10, day: 15),
      firmSeed: 42,
    );
    final Position? position = engine.firmPortfolio.positionFor(
      'meridian-radio',
    );
    expect(position, isNotNull);
    expect(position!.shares, 200);
    expect(position.totalCostCents, 400000);
    expect(
      book.participationFor('offering-meridian-radio')!.seated,
      isTrue,
    );
  });

  test('A client taking moves only the client purse, and '
      'seats in the client account', () {
    final MarketDataPack pack = _offeringFixturePack();
    final GameEngine engine = _foundingEngine(pack);
    final OfferingRecord offering = pack.offering(
      'offering-meridian-radio',
    )!;
    final OfferingBookState book = seedOfferingBook(
      openedOn: const GameDate(year: 1928, month: 9, day: 28),
    );
    final ClientBookState clientBook = _offeringClientBook(
      const GameDate(year: 1928, month: 9, day: 28),
    );
    final int firmCashBefore = engine.firmPortfolio.cashCents;
    expect(
      takeOfferingAllotment(
        engine: engine,
        book: book,
        clientBook: clientBook,
        offering: offering,
        today: const GameDate(year: 1928, month: 10, day: 10),
        clientID: 'josie-bacon',
      ),
      OfferingTakeOutcome.taken,
    );
    final ClientAccountState account = clientBook.accountFor(
      'josie-bacon',
    )!;
    // The client's own cash carries the taking; the firm's
    // cash does not move, and the pooled book does not move.
    expect(account.cashCents, 500000 - 400000);
    expect(engine.firmPortfolio.cashCents, firmCashBefore);
    expect(clientBook.pooled.combinedFundsCents, 600000);
    reconcileOfferings(
      book: book,
      engine: engine,
      clientBook: clientBook,
      today: const GameDate(year: 1928, month: 10, day: 15),
      firmSeed: 42,
    );
    // The position seats in the client's own holdings; the
    // firm holds nothing of the name.
    expect(account.holdings['meridian-radio']!.shares, 200);
    expect(account.holdings['meridian-radio']!.totalCostCents, 400000);
    expect(engine.firmPortfolio.positionFor('meridian-radio'), isNull);
  });

  test('A taking is refused where the purse cannot carry it, '
      'and a pass stands for good', () {
    final MarketDataPack pack = _offeringFixturePack();
    final GameEngine engine = _foundingEngine(pack);
    final OfferingRecord offering = pack.offering(
      'offering-meridian-radio',
    )!;
    final OfferingBookState book = seedOfferingBook(
      openedOn: const GameDate(year: 1928, month: 9, day: 28),
    );
    final ClientBookState clientBook = _offeringClientBook(
      const GameDate(year: 1928, month: 9, day: 28),
    );
    clientBook.accountFor('josie-bacon')!.cashCents = 1000;
    expect(
      takeOfferingAllotment(
        engine: engine,
        book: book,
        clientBook: clientBook,
        offering: offering,
        today: const GameDate(year: 1928, month: 10, day: 10),
        clientID: 'josie-bacon',
      ),
      OfferingTakeOutcome.insufficientFunds,
    );
    expect(book.participations, isEmpty);
    // A pass in the firm name stands for good: the morning
    // does not reopen for the purse that passed.
    passOffering(book: book, offering: offering);
    expect(
      takeOfferingAllotment(
        engine: engine,
        book: book,
        clientBook: clientBook,
        offering: offering,
        today: const GameDate(year: 1928, month: 10, day: 10),
      ),
      OfferingTakeOutcome.alreadyPassed,
    );
  });

  test('The offer-range form takes a size inside the range '
      'and refuses one outside it', () {
    final MarketDataPack pack = _offeringFixturePack();
    final GameEngine engine = _foundingEngine(pack);
    final OfferingRecord offering = pack.offering(
      'offering-klamath-timber',
    )!;
    final OfferingBookState book = seedOfferingBook(
      openedOn: const GameDate(year: 1928, month: 10, day: 22),
    );
    const GameDate morning = GameDate(year: 1928, month: 10, day: 31);
    expect(
      takeOfferingAllotment(
        engine: engine,
        book: book,
        clientBook: null,
        offering: offering,
        today: morning,
        shares: 501,
      ),
      OfferingTakeOutcome.outOfRange,
    );
    expect(
      takeOfferingAllotment(
        engine: engine,
        book: book,
        clientBook: null,
        offering: offering,
        today: morning,
        shares: 49,
      ),
      OfferingTakeOutcome.outOfRange,
    );
    final int cashBefore = engine.firmPortfolio.cashCents;
    expect(
      takeOfferingAllotment(
        engine: engine,
        book: book,
        clientBook: null,
        offering: offering,
        today: morning,
        shares: 250,
      ),
      OfferingTakeOutcome.taken,
    );
    expect(engine.firmPortfolio.cashCents, cashBefore - 250000);
    expect(book.participationFor('offering-klamath-timber')!.shares, 250);
  });

  test('An off-roster participation resolves in stages and '
      'is never a position', () {
    final MarketDataPack pack = _offeringFixturePack();
    final GameEngine engine = _foundingEngine(pack);
    final OfferingRecord offering = pack.offering(
      'offering-klamath-timber',
    )!;
    final OfferingBookState book = seedOfferingBook(
      openedOn: const GameDate(year: 1928, month: 10, day: 22),
    );
    takeOfferingAllotment(
      engine: engine,
      book: book,
      clientBook: null,
      offering: offering,
      today: const GameDate(year: 1928, month: 10, day: 31),
      shares: 250,
    );
    final OfferingParticipation taking = book.participationFor(
      'offering-klamath-timber',
    )!;
    // The closing lands its fee in the firm cash.
    final int cashAfterTaking = engine.firmPortfolio.cashCents;
    reconcileOfferings(
      book: book,
      engine: engine,
      clientBook: null,
      today: const GameDate(year: 1928, month: 11, day: 30),
      firmSeed: 42,
    );
    expect(engine.firmPortfolio.cashCents, cashAfterTaking + 750);
    expect(taking.stagesLanded, 1);
    // The mark resets the standing value and moves no money.
    reconcileOfferings(
      book: book,
      engine: engine,
      clientBook: null,
      today: const GameDate(year: 1929, month: 6, day: 28),
      firmSeed: 42,
    );
    expect(engine.firmPortfolio.cashCents, cashAfterTaking + 750);
    expect(taking.valueCents, 28000);
    // The final outcome pays the last value and settles.
    reconcileOfferings(
      book: book,
      engine: engine,
      clientBook: null,
      today: const GameDate(year: 1931, month: 6, day: 30),
      firmSeed: 42,
    );
    expect(
      engine.firmPortfolio.cashCents,
      cashAfterTaking + 750 + 31000,
    );
    expect(taking.settled, isTrue);
    // At no point did a position stand in the firm book.
    expect(engine.firmPortfolio.positions, isEmpty);
  });

  test('An offering that never completes returns its '
      'takings entire', () {
    final MarketDataPack pack = _offeringFixturePack();
    final GameEngine engine = _foundingEngine(pack);
    final OfferingBookState book = seedOfferingBook(
      openedOn: const GameDate(year: 1928, month: 9, day: 18),
    );
    // The off-roster taking: subscribed October 2, withdrawn
    // October 5.
    final OfferingRecord interstate = pack.offering(
      'offering-interstate-vending',
    )!;
    final int cashBefore = engine.firmPortfolio.cashCents;
    expect(
      takeOfferingAllotment(
        engine: engine,
        book: book,
        clientBook: null,
        offering: interstate,
        today: const GameDate(year: 1928, month: 10, day: 2),
      ),
      OfferingTakeOutcome.taken,
    );
    expect(engine.firmPortfolio.cashCents, cashBefore - 250000);
    reconcileOfferings(
      book: book,
      engine: engine,
      clientBook: null,
      today: const GameDate(year: 1928, month: 10, day: 5),
      firmSeed: 42,
    );
    expect(engine.firmPortfolio.cashCents, cashBefore);
    expect(
      book.participationFor('offering-interstate-vending')!.refunded,
      isTrue,
    );
    // The roster taking: subscribed on its morning, withdrawn
    // two mornings later — refunded entire, and its
    // first-trading morning seats nothing.
    final OfferingRecord harbor = pack.offering('offering-harbor-light')!;
    expect(
      takeOfferingAllotment(
        engine: engine,
        book: book,
        clientBook: null,
        offering: harbor,
        today: const GameDate(year: 1928, month: 10, day: 10),
      ),
      OfferingTakeOutcome.taken,
    );
    final int cashAfterHarbor = engine.firmPortfolio.cashCents;
    reconcileOfferings(
      book: book,
      engine: engine,
      clientBook: null,
      today: const GameDate(year: 1928, month: 10, day: 12),
      firmSeed: 42,
    );
    expect(engine.firmPortfolio.cashCents, cashAfterHarbor + 120000);
    reconcileOfferings(
      book: book,
      engine: engine,
      clientBook: null,
      today: const GameDate(year: 1928, month: 10, day: 17),
      firmSeed: 42,
    );
    expect(engine.firmPortfolio.positionFor('harbor-light'), isNull);
  });

  test('The company screen states the offering standing in '
      'words', () {
    final MarketDataPack pack = _offeringFixturePack();
    final Company company = pack.company('meridian-radio')!;
    final OfferingBookState book = seedOfferingBook(
      openedOn: const GameDate(year: 1928, month: 9, day: 28),
    );
    // Before the announcement morning, nothing stands.
    expect(
      companyScreenOfferingLine(
        pack: pack,
        book: book,
        company: company,
        today: const GameDate(year: 1928, month: 9, day: 27),
      ),
      isNull,
    );
    // Announced ahead of its morning.
    expect(
      companyScreenOfferingLine(
        pack: pack,
        book: book,
        company: company,
        today: const GameDate(year: 1928, month: 9, day: 28),
      ),
      contains('stands announced'),
    );
    // Open on its morning.
    expect(
      companyScreenOfferingLine(
        pack: pack,
        book: book,
        company: company,
        today: const GameDate(year: 1928, month: 10, day: 10),
      ),
      contains('stands open this morning'),
    );
    // Held between the mornings, with the firm's allotment
    // stated where one stands.
    book.participations.add(
      OfferingParticipation(
        offeringID: 'offering-meridian-radio',
        clientID: null,
        shares: 200,
        priceCents: 2000,
        takenOn: const GameDate(year: 1928, month: 10, day: 10),
        valueCents: 400000,
      ),
    );
    expect(
      companyScreenOfferingLine(
        pack: pack,
        book: book,
        company: company,
        today: const GameDate(year: 1928, month: 10, day: 12),
      ),
      contains('The firm holds an allotment of 200 shares'),
    );
    // After first trading, the came-to-market words.
    expect(
      companyScreenOfferingLine(
        pack: pack,
        book: book,
        company: company,
        today: const GameDate(year: 1928, month: 10, day: 16),
      ),
      contains('came to market'),
    );
  });

  testWidgets('The New Issues Desk stands as drawn on the '
      'mockup morning', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final Directory documents = _tempSaveFolder(tester);
    final GameEngine engine = _foundingEngine(_offeringFixturePack());
    engine.clock.moveTo(const GameDate(year: 1928, month: 10, day: 10));
    final FirmSession session = FirmSession(
      engine: engine,
      firmName: 'Chen & Co.',
      firmID: 'firm-test-offerings1',
      services: SaveServices.inDirectory(documents),
    );
    session.offerings = seedOfferingBook(
      openedOn: const GameDate(year: 1928, month: 9, day: 28),
    );
    session.clientBook = _offeringClientBook(
      const GameDate(year: 1928, month: 9, day: 28),
    );
    await tester.pumpWidget(
      MaterialApp(home: NewIssuesDeskPage(session: session)),
    );
    await tester.pumpAndSettle();
    expect(find.byType(NewIssuesDeskPage), findsOneWidget);
    expect(find.text('The New Issues Desk'), findsOneWidget);
    expect(find.text('Firm Capital'), findsOneWidget);
    // The legend of standings stands over the panels.
    expect(find.text('Open — Ready to Take'), findsOneWidget);
    expect(
      find.text('Standing Ahead — Announced, Its Morning to Come'),
      findsOneWidget,
    );
    expect(
      find.text('Held — Allotment Taken, Trading to Come'),
      findsOneWidget,
    );
    expect(find.text('Withdrawn — Money Returned Entire'), findsOneWidget);
    // The open panel, with its two mornings apart and its
    // book rows.
    expect(find.text('Open This Morning'), findsOneWidget);
    expect(find.text('Meridian Radio Corporation'), findsWidgets);
    expect(
      find.text('Offering Morning — Wednesday, October 10, 1928 · '
          'This Morning'),
      findsWidgets,
    );
    expect(
      find.text('First Trading — Monday, October 15, 1928'),
      findsOneWidget,
    );
    expect(
      find.text('The Firm Book — Taken in the Firm Name'),
      findsWidgets,
    );
    await _settleUntilLong(
      tester,
      () => find
          .text('The Client Book — Josie Bacon — Taken in the '
              'Client Name')
          .evaluate()
          .isNotEmpty,
    );
    // The pipeline stands ahead, and the withdrawn panel
    // states its offering with no participation standing.
    expect(find.text('Standing Ahead — Announced Offerings'), findsOneWidget);
    expect(find.text('Allegheny Phonograph Company'), findsOneWidget);
    expect(
      find.text('Withdrawn — The Offering Did Not Complete'),
      findsOneWidget,
    );
    expect(find.text('Interstate Vending Machine Company'), findsOneWidget);
    expect(
      find.text('No Participation Stood on This Offering.'),
      findsOneWidget,
    );
    // The firm takes the Meridian allotment at its plaque;
    // the money moves, and the held panel states the
    // standing between the mornings.
    final int cashBefore = engine.firmPortfolio.cashCents;
    await tester.ensureVisible(
      find.bySemanticsLabel(
        'Take the Allotment in the Firm Name — Meridian Radio '
        'Corporation',
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(
      find.bySemanticsLabel(
        'Take the Allotment in the Firm Name — Meridian Radio '
        'Corporation',
      ),
    );
    await tester.pumpAndSettle();
    expect(engine.firmPortfolio.cashCents, cashBefore - 400000);
    expect(find.text('Held — Awaiting First Trading'), findsOneWidget);
    expect(
      find.text('The Board Morning Is Still to Come.'),
      findsOneWidget,
    );
  });

  testWidgets('The New Issues Desk passes the accessibility '
      'guidelines', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final SemanticsHandle semantics = tester.ensureSemantics();
    final Directory documents = _tempSaveFolder(tester);
    final GameEngine engine = _foundingEngine(_offeringFixturePack());
    engine.clock.moveTo(const GameDate(year: 1928, month: 10, day: 10));
    final FirmSession session = FirmSession(
      engine: engine,
      firmName: 'Chen & Co.',
      firmID: 'firm-test-offerings2',
      services: SaveServices.inDirectory(documents),
    );
    session.offerings = seedOfferingBook(
      openedOn: const GameDate(year: 1928, month: 9, day: 28),
    );
    session.clientBook = _offeringClientBook(
      const GameDate(year: 1928, month: 9, day: 28),
    );
    await tester.pumpWidget(
      MaterialApp(home: NewIssuesDeskPage(session: session)),
    );
    await tester.pumpAndSettle();
    // The desk is a core flow of the firm: the same automated
    // gate the trading floor stands under (Decision 106).
    await expectLater(tester, meetsGuideline(textContrastGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    semantics.dispose();
  });

  testWidgets('The New Issues book is written with the firm '
      'and read back whole', (WidgetTester tester) async {
    final Directory documents = _tempSaveFolder(tester);
    final GameEngine engine = _foundingEngine(_offeringFixturePack());
    final FirmSession session = FirmSession(
      engine: engine,
      firmName: 'Chen & Co.',
      firmID: 'firm-test-offerings3',
      services: SaveServices.inDirectory(documents),
    );
    final OfferingBookState book = seedOfferingBook(
      openedOn: engine.clock.currentDate,
    );
    session.offerings = book;
    await tester.runAsync(() async {
      await session.saveNow();
    });
    final File file = File(
      '${documents.path}/saves/offerings/firm-test-offerings3.json',
    );
    await _settleUntilLong(tester, () => file.existsSync());
    late final OfferingBookState loaded;
    await tester.runAsync(() async {
      loaded = await FirmSaveStore.inDirectory(documents)
          .loadOfferingBook('firm-test-offerings3');
    });
    expect(loaded, book);
    expect(loaded.encodeCanonical(), book.encodeCanonical());
  });

  // ---------------------------------------------------------
  // The trial data sync build (0.17.x, Dec 24, 2026): the
  // bundled Invented Century packs stand refreshed from the
  // canonical trial packs entire, and the two offerings the
  // Data lane's format extension landed in them — Varnum
  // Enterprises in the Era 6 pack and MCK Records in the
  // Era 8 pack, each a roster arrival on the fixed ticket —
  // load through the app's own pack loader and stand on the
  // New Issues Desk in their eras: announced ahead by the
  // lead each record carries, open on the offering morning
  // alone, taken or passed in the firm name, and seated as
  // a position at the offering cost on the first-trading
  // morning. The records are the trial set's own invented
  // data, carried at the unverified standing the set states
  // on its face; no verified offering data stands in them.
  // ---------------------------------------------------------

  test('The bundled trial packs load through the loader, '
      'the two new offerings standing in their packs', () {
    MarketDataPack loadTrialPack(int era) =>
        const PackLoader().loadFromJsonString(
          File('assets/packs/pack-trial-era$era.json')
              .readAsStringSync(),
        );
    final Map<int, MarketDataPack> packs = <int, MarketDataPack>{
      for (int era = 1; era <= 9; era++) era: loadTrialPack(era),
    };
    // The loader's validation stands behind every load
    // above: a pack that failed it would have thrown.
    for (int era = 1; era <= 9; era++) {
      expect(packs[era]!.packID, 'pack-trial-era$era');
    }
    // The offering population of the refreshed set: one
    // record in Era 6, one in Era 8, and none elsewhere.
    for (int era = 1; era <= 9; era++) {
      expect(
        packs[era]!.offerings.length,
        (era == 6 || era == 8) ? 1 : 0,
        reason: 'pack-trial-era$era',
      );
    }
    // The two houses stand in the packs their records name,
    // and each carries forward through the later packs.
    for (final int era in <int>[6, 7, 8, 9]) {
      expect(
        packs[era]!.company('varnum-enterprises'),
        isNotNull,
        reason: 'pack-trial-era$era',
      );
    }
    for (final int era in <int>[8, 9]) {
      expect(
        packs[era]!.company('mck-records'),
        isNotNull,
        reason: 'pack-trial-era$era',
      );
    }
    expect(packs[5]!.company('varnum-enterprises'), isNull);
    expect(packs[7]!.company('mck-records'), isNull);
    // Each record's pair stands as the coverage notes carry
    // it: the first-trading morning is the company's own
    // listing morning, as the loader's pairing rule holds.
    final OfferingRecord varnum = packs[6]!.offering(
      'offering-varnum-enterprises',
    )!;
    expect(varnum.companyID, 'varnum-enterprises');
    expect(varnum.kind, OfferingKind.rosterArrival);
    expect(varnum.sizingForm, OfferingSizingForm.fixedTicket);
    expect(varnum.offeringPriceCents, 1300);
    expect(varnum.allottedShares, 1000);
    expect(varnum.ticketCents, 1300000);
    expect(
      varnum.offeringDate,
      const GameDate(year: 1996, month: 6, day: 7),
    );
    expect(
      varnum.firstTradingDate,
      const GameDate(year: 1996, month: 6, day: 8),
    );
    expect(
      varnum.firstTradingDate,
      packs[6]!.company('varnum-enterprises')!.listingDate,
    );
    final OfferingRecord mck = packs[8]!.offering(
      'offering-mck-records',
    )!;
    expect(mck.companyID, 'mck-records');
    expect(mck.kind, OfferingKind.rosterArrival);
    expect(mck.sizingForm, OfferingSizingForm.fixedTicket);
    expect(mck.offeringPriceCents, 2400);
    expect(mck.allottedShares, 1000);
    expect(mck.ticketCents, 2400000);
    expect(
      mck.offeringDate,
      const GameDate(year: 2010, month: 6, day: 18),
    );
    expect(
      mck.firstTradingDate,
      const GameDate(year: 2010, month: 6, day: 19),
    );
    expect(
      mck.firstTradingDate,
      packs[8]!.company('mck-records')!.listingDate,
    );
  });

  test('The Varnum Enterprises offering stands on the desk '
      'in Era 6 and seats at first trading', () {
    final MarketDataPack pack = const PackLoader().loadFromJsonString(
      File('assets/packs/pack-trial-era6.json').readAsStringSync(),
    );
    final OfferingRecord offering = pack.offering(
      'offering-varnum-enterprises',
    )!;
    // The record's lead is twenty days: the morning before
    // its announcement morning it does not stand; on the
    // morning itself (May 18, 1996) it stands ahead.
    expect(
      offeringsStandingAhead(
        pack: pack,
        today: const GameDate(year: 1996, month: 5, day: 17),
      ).map((OfferingRecord o) => o.id),
      isNot(contains('offering-varnum-enterprises')),
    );
    expect(
      offeringsStandingAhead(
        pack: pack,
        today: const GameDate(year: 1996, month: 5, day: 18),
      ).map((OfferingRecord o) => o.id),
      contains('offering-varnum-enterprises'),
    );
    // It opens on its offering morning alone.
    expect(
      offeringsOpenToday(
        pack: pack,
        today: const GameDate(year: 1996, month: 6, day: 6),
      ),
      isEmpty,
    );
    expect(
      offeringsOpenToday(
        pack: pack,
        today: const GameDate(year: 1996, month: 6, day: 7),
      ).map((OfferingRecord o) => o.id),
      <String>['offering-varnum-enterprises'],
    );
    final GameEngine engine = _engineStandingAt(
      pack,
      date: const GameDate(year: 1996, month: 6, day: 7),
      headBroker: _eraBroker(ageYears: 40),
      assistant: _eraAssistant(),
    );
    final OfferingBookState book = seedOfferingBook(
      openedOn: const GameDate(year: 1996, month: 5, day: 18),
    );
    // A day early the offering does not stand open.
    expect(
      takeOfferingAllotment(
        engine: engine,
        book: book,
        clientBook: null,
        offering: offering,
        today: const GameDate(year: 1996, month: 6, day: 6),
      ),
      OfferingTakeOutcome.notOpen,
    );
    // The purse is stood at a sum that carries the ticket,
    // the way the suite stands a purse for the road under
    // proof: 1,000 shares at $13 move at the taking.
    engine.firmPortfolio.creditCash(2000000);
    final int cashBefore = engine.firmPortfolio.cashCents;
    expect(
      takeOfferingAllotment(
        engine: engine,
        book: book,
        clientBook: null,
        offering: offering,
        today: const GameDate(year: 1996, month: 6, day: 7),
      ),
      OfferingTakeOutcome.taken,
    );
    expect(engine.firmPortfolio.cashCents, cashBefore - 1300000);
    expect(
      engine.firmPortfolio.positionFor('varnum-enterprises'),
      isNull,
    );
    // On the first-trading morning the position seats at
    // its offering cost.
    reconcileOfferings(
      book: book,
      engine: engine,
      clientBook: null,
      today: const GameDate(year: 1996, month: 6, day: 8),
      firmSeed: 42,
    );
    final Position? position = engine.firmPortfolio.positionFor(
      'varnum-enterprises',
    );
    expect(position, isNotNull);
    expect(position!.shares, 1000);
    expect(position.totalCostCents, 1300000);
    expect(
      book.participationFor('offering-varnum-enterprises')!.seated,
      isTrue,
    );
  });

  test('The MCK Records offering stands on the desk in '
      'Era 8, and a pass stands for good', () {
    final MarketDataPack pack = const PackLoader().loadFromJsonString(
      File('assets/packs/pack-trial-era8.json').readAsStringSync(),
    );
    final OfferingRecord offering = pack.offering(
      'offering-mck-records',
    )!;
    // The record's lead is twenty days: announced from
    // May 29, 2010, and not the morning before.
    expect(
      offeringsStandingAhead(
        pack: pack,
        today: const GameDate(year: 2010, month: 5, day: 28),
      ).map((OfferingRecord o) => o.id),
      isNot(contains('offering-mck-records')),
    );
    expect(
      offeringsStandingAhead(
        pack: pack,
        today: const GameDate(year: 2010, month: 5, day: 29),
      ).map((OfferingRecord o) => o.id),
      contains('offering-mck-records'),
    );
    // It opens on its offering morning alone.
    expect(
      offeringsOpenToday(
        pack: pack,
        today: const GameDate(year: 2010, month: 6, day: 17),
      ),
      isEmpty,
    );
    expect(
      offeringsOpenToday(
        pack: pack,
        today: const GameDate(year: 2010, month: 6, day: 18),
      ).map((OfferingRecord o) => o.id),
      <String>['offering-mck-records'],
    );
    final GameEngine engine = _engineStandingAt(
      pack,
      date: const GameDate(year: 2010, month: 6, day: 18),
      headBroker: _eraBroker(ageYears: 40),
      assistant: _eraAssistant(),
    );
    final OfferingBookState book = seedOfferingBook(
      openedOn: const GameDate(year: 2010, month: 5, day: 29),
    );
    // The pass road: passed in the firm name, the offering
    // does not reopen for that purse.
    passOffering(book: book, offering: offering);
    expect(
      takeOfferingAllotment(
        engine: engine,
        book: book,
        clientBook: null,
        offering: offering,
        today: const GameDate(year: 2010, month: 6, day: 18),
      ),
      OfferingTakeOutcome.alreadyPassed,
    );
    // The take road, in a book that has not passed: 1,000
    // shares at $24 move at the taking, and the allotment
    // seats at first trading the morning after.
    final OfferingBookState takingBook = seedOfferingBook(
      openedOn: const GameDate(year: 2010, month: 5, day: 29),
    );
    engine.firmPortfolio.creditCash(3000000);
    final int cashBefore = engine.firmPortfolio.cashCents;
    expect(
      takeOfferingAllotment(
        engine: engine,
        book: takingBook,
        clientBook: null,
        offering: offering,
        today: const GameDate(year: 2010, month: 6, day: 18),
      ),
      OfferingTakeOutcome.taken,
    );
    expect(engine.firmPortfolio.cashCents, cashBefore - 2400000);
    expect(engine.firmPortfolio.positionFor('mck-records'), isNull);
    reconcileOfferings(
      book: takingBook,
      engine: engine,
      clientBook: null,
      today: const GameDate(year: 2010, month: 6, day: 19),
      firmSeed: 42,
    );
    final Position? position = engine.firmPortfolio.positionFor(
      'mck-records',
    );
    expect(position, isNotNull);
    expect(position!.shares, 1000);
    expect(position.totalCostCents, 2400000);
    expect(
      takingBook.participationFor('offering-mck-records')!.seated,
      isTrue,
    );
  });

  // ---------------------------------------------------------
  // The descriptions and decks intake (0.17.x, Dec 24,
  // 2026): the trial data sync build carried the two new
  // companies' packs into the app, and the Data lane's
  // canonical folder carries their description entries and
  // their story items in the era decks beside the packs.
  // The app's copies of the descriptions file and the decks
  // are intake transformations — each record carried into
  // the game's own shape under the game's field names — so
  // no byte copy could refresh them; this build re-ran the
  // intake for the two companies alone. The proofs below
  // read the bundled files through the game's own parsers
  // and the detail page itself: both companies' Company
  // Detail descriptions stand, and their story items stand
  // in their eras' decks in the game's own reading. The
  // standing thirty descriptions and the standing deck
  // items stand entry for entry as they stood, verified in
  // the build's own check against the canonical files; the
  // counts below pin the after-standing whole.
  // ---------------------------------------------------------

  test('The Invented Century descriptions carry MCK Records '
      'and Varnum Enterprises in the intake form', () {
    final CompanyDescriptions book = parseCompanyDescriptions(
      File(
        'assets/descriptions/company-descriptions-trial.json',
      ).readAsStringSync(),
    );
    // The whole set stands in the book: the standing thirty
    // and the two carried in by this intake.
    expect(book.records.length, 32);
    // MCK Records: the name as the set's packs carry it, the
    // as-of morning of its first trading, and the text the
    // canonical entry carries — the Michigan label, founded
    // in 2009 by Mckeel, its shop named in the text.
    final CompanyDescription mck = book.forCompany('mck-records')!;
    expect(mck.name, 'MCK Records');
    expect(mck.asOf, const GameDate(year: 2010, month: 6, day: 19));
    expect(
      mck.text,
      startsWith(
        'A Michigan independent record label, founded in 2009 '
        'by Mckeel, who remains its owner, its founder, and '
        'its Artist-in-Charge',
      ),
    );
    expect(mck.text, contains('176 Threads'));
    expect(mck.text, contains('gear.mck176.com'));
    expect(mck.citations, <String>[
      'Invented Century set — build record '
          'TRIAL-DATA-COVERAGE-2026-12-16-v1',
    ]);
    // Varnum Enterprises: the conglomerate house, founded in
    // 1995, its description accurate as of its first trading
    // morning, its undertakings named in the text.
    final CompanyDescription varnum = book.forCompany(
      'varnum-enterprises',
    )!;
    expect(varnum.name, 'Varnum Enterprises');
    expect(
      varnum.asOf,
      const GameDate(year: 1996, month: 6, day: 8),
    );
    expect(
      varnum.text,
      startsWith(
        'A diversified conglomerate house, founded in 1995 '
        'by Gregory Varnum',
      ),
    );
    expect(
      varnum.text,
      contains('Rewind Supplies Company and the work of '
          'Mission Assembled'),
    );
    expect(varnum.citations, <String>[
      'Invented Century set — build record '
          'TRIAL-DATA-COVERAGE-2026-12-16-v1',
    ]);
    // A standing record stands as it stood before the
    // intake: the first name of the set, in its own form.
    final CompanyDescription apex = book.forCompany(
      'apex-lakes-railway',
    )!;
    expect(apex.name, 'Apex and Lakes Railway Company');
    expect(apex.asOf, const GameDate(year: 1926, month: 1, day: 2));
    expect(
      apex.text,
      startsWith('A northern trunk railroad, built to carry '
          'the wealth of the upper lakes country to market.'),
    );
  });

  test('The two companies\u2019 story items stand in the '
      'Invented Century decks in the game\u2019s own reading', () {
    NewsDeck deckOf(int era) => parseNewsDeck(
      File('assets/news/news-deck-trial-era$era.json')
          .readAsStringSync(),
    );
    // The whole paper of the set, era by era: the standing
    // counts with the eight carried-in items standing in
    // Eras 6 through 9 and none elsewhere.
    const Map<int, int> counts = <int, int>{
      1: 14,
      2: 11,
      3: 11,
      4: 10,
      5: 10,
      6: 11,
      7: 13,
      8: 15,
      9: 13,
    };
    final Map<int, NewsDeck> decks = <int, NewsDeck>{
      for (int era = 1; era <= 9; era++) era: deckOf(era),
    };
    for (int era = 1; era <= 9; era++) {
      expect(decks[era]!.items.length, counts[era], reason: 'era$era');
    }
    // Each carried-in item stands on its own morning, under
    // its own headline, touching its own company alone.
    const List<(int, GameDate, String, String)> carriedIn =
        <(int, GameDate, String, String)>[
          (
            6,
            GameDate(year: 1996, month: 6, day: 8),
            'Varnum Enterprises Comes to Market',
            'varnum-enterprises',
          ),
          (
            7,
            GameDate(year: 2003, month: 6, day: 14),
            'Varnum Enterprises Buys Quietly',
            'varnum-enterprises',
          ),
          (
            8,
            GameDate(year: 2009, month: 6, day: 13),
            'Varnum Enterprises Shops in the Wreckage',
            'varnum-enterprises',
          ),
          (
            8,
            GameDate(year: 2010, month: 6, day: 19),
            'MCK Records Comes to Market',
            'mck-records',
          ),
          (
            8,
            GameDate(year: 2017, month: 6, day: 10),
            'MCK Records at the Center of the Streaming Age',
            'mck-records',
          ),
          (
            9,
            GameDate(year: 2023, month: 6, day: 10),
            'Varnum Enterprises Sells a Division',
            'varnum-enterprises',
          ),
          (
            9,
            GameDate(year: 2024, month: 9, day: 14),
            'MCK Records at Fifteen',
            'mck-records',
          ),
          (
            9,
            GameDate(year: 2026, month: 6, day: 13),
            'Varnum Enterprises at Thirty',
            'varnum-enterprises',
          ),
        ];
    for (final (int era, GameDate date, String headline, String id)
        in carriedIn) {
      final NewsItem item = decks[era]!.items.firstWhere(
        (NewsItem candidate) => candidate.headline == headline,
        orElse: () => throw StateError('missing in era$era: $headline'),
      );
      expect(item.date, date, reason: headline);
      expect(item.kind, 'company', reason: headline);
      expect(item.companyIDs, <String>[id], reason: headline);
    }
    // The merged paper, read the way the load reads it —
    // every deck's items in date order — carries all eight
    // among its hundred and eight.
    final List<NewsItem> merged = <NewsItem>[
      for (int era = 1; era <= 9; era++) ...decks[era]!.items,
    ]..sort((NewsItem a, NewsItem b) => a.date.compareTo(b.date));
    expect(merged.length, 108);
    expect(
      merged.where((NewsItem item) => item.companyIDs.contains('mck-records')),
      hasLength(3),
    );
    expect(
      merged.where(
        (NewsItem item) => item.companyIDs.contains('varnum-enterprises'),
      ),
      hasLength(5),
    );
  });

  testWidgets('Company detail carries the two companies\u2019 '
      'descriptions on the Invented Century', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final Directory documents = Directory.systemTemp.createTempSync(
      'stocks-descriptions-intake-',
    );
    addTearDown(() {
      if (documents.existsSync()) {
        documents.deleteSync(recursive: true);
      }
    });
    // The expectations are read from the bundled descriptions
    // file itself, through the game's own parser — never
    // written down by hand.
    final CompanyDescriptions book = parseCompanyDescriptions(
      File(
        'assets/descriptions/company-descriptions-trial.json',
      ).readAsStringSync(),
    );
    final SaveServices services = SaveServices.inDirectory(documents);

    Future<void> openDetail(
      MarketDataPack pack,
      GameDate date,
      String companyID,
    ) async {
      final GameEngine engine = _engineStandingAt(
        pack,
        date: date,
        headBroker: _eraBroker(ageYears: 40),
        assistant: _eraAssistant(),
      );
      final FirmSession session = FirmSession(
        engine: engine,
        firmName: 'Test and Co.',
        firmID: 'firm-descriptions-intake',
        services: services,
      );
      session.dataSet = GameDataSet.inventedCentury;
      await tester.pumpWidget(
        MaterialApp(
          home: CompanyDetailPage(session: session, companyID: companyID),
        ),
      );
      // The description stands on the page as the file
      // carries it, word for word.
      final String text = book.forCompany(companyID)!.text;
      await _settleUntilLong(
        tester,
        () => find.text(text).evaluate().isNotEmpty,
      );
      expect(
        find.descendant(
          of: find.byType(CompanyDetailPage),
          matching: find.text(text),
        ),
        findsOneWidget,
      );
    }

    // The run stands on the Invented Century for these two
    // pages: the descriptions the page reads are the set's
    // own, and no game here mixes sets.
    standOnDataSet(GameDataSet.inventedCentury);
    final MarketDataPack era8 = const PackLoader().loadFromJsonString(
      File('assets/packs/pack-trial-era8.json').readAsStringSync(),
    );
    await openDetail(
      era8,
      const GameDate(year: 2010, month: 6, day: 20),
      'mck-records',
    );
    final MarketDataPack era6 = const PackLoader().loadFromJsonString(
      File('assets/packs/pack-trial-era6.json').readAsStringSync(),
    );
    await openDetail(
      era6,
      const GameDate(year: 1996, month: 6, day: 15),
      'varnum-enterprises',
    );
    // The run stands back on the historical set for the
    // tests that follow.
    standOnDataSet(GameDataSet.realWorld);
  });

  // ---------------------------------------------------------
  // Decision 51 — Hardcore venture randomization: on
  // Classroom and Standard the outcomes land exactly as the
  // catalog records them; on Hardcore each era band's outcome
  // paths are dealt again among the band's own records from
  // the run's seed — deterministic from the seed, Decision
  // 50's counted mix preserved era by era, each record's own
  // calendar and fees untouched, and the run's memoranda
  // stating the dealt values, so the world the run presents
  // is the world it dealt. The desk's page is the same page
  // in every mode: nothing on it telegraphs an outcome, and a
  // player who knows the record cannot know a venture's
  // outcome in the run.
  // ---------------------------------------------------------

  test('Classroom and Standard keep the recorded outcomes', () {
    for (final Difficulty difficulty in <Difficulty>[
      Difficulty.classroom,
      Difficulty.standard,
    ]) {
      for (final int seed in <int>[1, 42, 777]) {
        for (final VentureRecord record in kEra1VentureCatalog) {
          final List<VentureStage> stages = effectiveVentureStages(
            record,
            difficulty: difficulty,
            firmSeed: seed,
          );
          expect(stages.length, record.stages.length, reason: record.id);
          for (int i = 0; i < stages.length; i++) {
            expect(stages[i].kind, record.stages[i].kind, reason: record.id);
            expect(stages[i].date, record.stages[i].date, reason: record.id);
            expect(
              stages[i].valueAfterCents,
              record.stages[i].valueAfterCents,
              reason: record.id,
            );
            expect(
              stages[i].feeCents,
              record.stages[i].feeCents,
              reason: record.id,
            );
            expect(stages[i].note, record.stages[i].note, reason: record.id);
          }
        }
      }
    }
  });

  test('Hardcore keeps each record its own calendar and fees', () {
    for (final int seed in <int>[1, 42, 777]) {
      for (final VentureRecord record in kEra1VentureCatalog) {
        final List<VentureStage> stages = effectiveVentureStages(
          record,
          difficulty: Difficulty.hardcore,
          firmSeed: seed,
        );
        // The deal moves values and statements only: the stage
        // calendar — kinds, real dates, and the fees at the
        // closing — is the record's own in every mode.
        expect(stages.length, record.stages.length, reason: record.id);
        for (int i = 0; i < stages.length; i++) {
          expect(stages[i].kind, record.stages[i].kind, reason: record.id);
          expect(stages[i].date, record.stages[i].date, reason: record.id);
          expect(
            stages[i].feeCents,
            record.stages[i].feeCents,
            reason: record.id,
          );
        }
      }
    }
  });

  test('The Hardcore deal is deterministic from the seed', () {
    String dealOf(int seed) => <String>[
      for (final VentureRecord record in kEra1VentureCatalog)
        '${record.id}>${hardcoreVentureDonor(record, firmSeed: seed).id}',
    ].join(' ');
    // The same seed deals the same run, read as often as asked.
    expect(dealOf(42), dealOf(42));
    // A different seed deals the era again.
    final Set<String> deals = <String>{
      for (int seed = 1; seed <= 24; seed++) dealOf(seed),
    };
    expect(deals.length, greaterThan(1));
    // A deal is a permutation: within each band every outcome
    // path is lent exactly once, and no path leaves its band.
    for (int seed = 1; seed <= 24; seed++) {
      for (final String bandKey in <String>[
        '1926',
        '1927',
        '1928',
        '1929',
        '1930-1932',
        '1933-1936',
      ]) {
        final List<VentureRecord> band = ventureEraBand(bandKey);
        final List<String> donors = <String>[
          for (final VentureRecord record in band)
            hardcoreVentureDonor(record, firmSeed: seed).id,
        ]..sort();
        expect(
          donors,
          <String>[for (final VentureRecord record in band) record.id]..sort(),
          reason: '$bandKey at seed $seed',
        );
      }
    }
    // A shuffle has its fixed points: somewhere in the dealing
    // a venture keeps its own history — and the deal does not
    // even rule the record out, so knowing the record tells a
    // player nothing either way.
    bool anyKept = false;
    bool anyDealt = false;
    for (int seed = 1; seed <= 24; seed++) {
      for (final VentureRecord record in kEra1VentureCatalog) {
        if (hardcoreVentureDonor(record, firmSeed: seed).id == record.id) {
          anyKept = true;
        } else {
          anyDealt = true;
        }
      }
    }
    expect(anyKept, isTrue);
    expect(anyDealt, isTrue);
  });

  test('Hardcore preserves the counted mix, era by era', () {
    // The research catalog's section 5 classification of the
    // desk's records: paid or standing whole, failed or fallen
    // to a fraction, and mixed — fees won and the stake carried
    // through the marks. (The section counts nine whole with
    // the serviced refunding class, which stands in the
    // research as a class and not as a desk record; the desk's
    // own twenty-seven records count eight whole, twelve
    // failed, and seven mixed — E1-02's four among them since
    // the venture opening fix, classed under the section's own
    // definitions from their paths, the research having
    // counted the book aside while it stood seated: Radio
    // Parts and Caribbean Sugar carry their stakes to a small
    // fraction of cost, and Midland Aviation and Continental
    // Trust win their fees and carry their stakes through the
    // marks to a partial recovery.)
    const Map<String, String> countedClass = <String, String>{
      'standing-radio-parts': 'failed',
      'standing-midland-aviation': 'mixed',
      'standing-caribbean-sugar': 'failed',
      'standing-continental-trust': 'mixed',
      'great-lakes-shipping': 'failed',
      'equipment-trust-1926': 'whole',
      'province-of-ontario': 'whole',
      'republic-of-peru': 'failed',
      'german-municipal-loan': 'failed',
      'radio-manufacturer': 'mixed',
      'general-american-investors': 'whole',
      'rko-formation': 'mixed',
      'sponsored-trading-corporation': 'failed',
      'utility-holding-debentures': 'failed',
      'aviation-holding': 'failed',
      'kreuger-and-toll': 'failed',
      'leveraged-investment-trust': 'failed',
      'lehman-corporation': 'whole',
      'foshay-company': 'failed',
      'crash-window-syndicate': 'failed',
      'young-loan': 'mixed',
      'equipment-trust-1931': 'whole',
      'utility-operating-refunding': 'whole',
      'utility-bond-1932': 'whole',
      'registered-issue-1933': 'mixed',
      'refunding-1935': 'whole',
      'industrial-issue-1936': 'mixed',
    };
    const Map<String, Map<String, int>> countedByBand =
        <String, Map<String, int>>{
          '1926': <String, int>{'whole': 2, 'failed': 3, 'mixed': 2},
          '1927': <String, int>{'whole': 1, 'failed': 2, 'mixed': 1},
          '1928': <String, int>{'whole': 0, 'failed': 2, 'mixed': 1},
          '1929': <String, int>{'whole': 1, 'failed': 5, 'mixed': 0},
          '1930-1932': <String, int>{'whole': 3, 'failed': 0, 'mixed': 1},
          '1933-1936': <String, int>{'whole': 1, 'failed': 0, 'mixed': 2},
        };
    // The classification table itself tallies to the counted
    // mix, band by band.
    for (final MapEntry<String, Map<String, int>> band
        in countedByBand.entries) {
      final Map<String, int> tally = <String, int>{
        'whole': 0,
        'failed': 0,
        'mixed': 0,
      };
      for (final VentureRecord record in ventureEraBand(band.key)) {
        tally[countedClass[record.id]!] = tally[countedClass[record.id]!]! + 1;
      }
      expect(tally, band.value, reason: band.key);
    }
    // And the deal preserves it: within each band, at any
    // seed, the dealt paths' terminal standings are the band's
    // own historical standings, re-dealt — the same multiset
    // of outcomes, so the classes stand in their counted
    // proportions whatever the seed.
    double terminalFraction(List<VentureStage> stages, int allotted) {
      final VentureStage last = stages.lastWhere(
        (VentureStage stage) => stage.kind != VentureStageKind.feesAtClosing,
      );
      return last.valueAfterCents / allotted;
    }

    for (final int seed in <int>[1, 7, 42, 777, 20261212]) {
      for (final String bandKey in countedByBand.keys) {
        final List<VentureRecord> band = ventureEraBand(bandKey);
        final List<double> historical = <double>[
          for (final VentureRecord record in band)
            terminalFraction(record.stages, record.allottedCents),
        ]..sort();
        final List<double> dealt = <double>[
          for (final VentureRecord record in band)
            terminalFraction(
              effectiveVentureStages(
                record,
                difficulty: Difficulty.hardcore,
                firmSeed: seed,
              ),
              record.allottedCents,
            ),
        ]..sort();
        expect(dealt.length, historical.length, reason: bandKey);
        for (int i = 0; i < dealt.length; i++) {
          expect(
            dealt[i],
            closeTo(historical[i], 0.002),
            reason: '$bandKey at seed $seed',
          );
        }
      }
    }
  });

  test('On Hardcore a venture settles at its dealt value', () {
    // The Lehman Corporation, the record's documented winner:
    // at seed 42 the deal lends it the Foshay Company's path,
    // and in the run it settles at a fraction of its ticket —
    // a player who knows the history cannot know it.
    final VentureRecord record = ventureRecordFor('lehman-corporation')!;
    expect(hardcoreVentureDonor(record, firmSeed: 42).id, 'foshay-company');
    final List<VentureStage> dealt = effectiveVentureStages(
      record,
      difficulty: Difficulty.hardcore,
      firmSeed: 42,
    );
    expect(
      dealt.last.valueAfterCents,
      isNot(record.stages.last.valueAfterCents),
    );

    VentureBookState dealtBook(GameEngine engine) {
      final VentureBookState book = VentureBookState(
        openedOn: engine.clock.currentDate,
      );
      expect(
        acceptVenture(
          engine: engine,
          book: book,
          record: record,
          today: record.offerDate,
        ),
        VentureAcceptOutcome.accepted,
      );
      return book;
    }

    final GameEngine engine = _foundingEngineWithDifficulty(
      _ventureFixturePack(),
      Difficulty.hardcore,
    );
    final VentureBookState book = dealtBook(engine);
    reconcileVentures(
      book: book,
      engine: engine,
      today: dealt.last.date,
      firmSeed: 42,
    );
    final VentureHolding holding = book.holdingFor(record.id)!;
    expect(holding.settled, isTrue);
    expect(holding.valueCents, dealt.last.valueAfterCents);
    expect(holding.stageReachedLabel, 'Final Outcome');

    // The same run stepped in two reconciliations lands
    // exactly where the one long reconciliation landed: the
    // deal is read fresh each time and deals the same.
    final GameEngine steppedEngine = _foundingEngineWithDifficulty(
      _ventureFixturePack(),
      Difficulty.hardcore,
    );
    final VentureBookState steppedBook = dealtBook(steppedEngine);
    reconcileVentures(
      book: steppedBook,
      engine: steppedEngine,
      today: const GameDate(year: 1933, month: 1, day: 15),
      firmSeed: 42,
    );
    reconcileVentures(
      book: steppedBook,
      engine: steppedEngine,
      today: dealt.last.date,
      firmSeed: 42,
    );
    expect(steppedBook.holdingFor(record.id)!.valueCents, holding.valueCents);
    expect(
      steppedEngine.firmPortfolio.cashCents,
      engine.firmPortfolio.cashCents,
    );

    // On Standard the same venture pays the record's own
    // final value, untouched by any deal.
    final GameEngine standardEngine = _foundingEngine(_ventureFixturePack());
    final VentureBookState standardBook = dealtBook(standardEngine);
    reconcileVentures(
      book: standardBook,
      engine: standardEngine,
      today: record.stages.last.date,
      firmSeed: 42,
    );
    expect(
      standardBook.holdingFor(record.id)!.valueCents,
      record.stages.last.valueAfterCents,
    );
  });

  test('The tray memoranda state the dealt outcome on Hardcore', () {
    final GameEngine engine = _foundingEngineWithDifficulty(
      _ventureFixturePack(),
      Difficulty.hardcore,
    );
    final VentureBookState book = VentureBookState(
      openedOn: engine.clock.currentDate,
    );
    final MessageTrayState tray = MessageTrayState(
      openedOn: engine.clock.currentDate,
      lastMonthlyMemoKey: '',
    );
    final LineBanks banks = parseLineBanks(
      '{"banks":{"memoLead":["Word from the desk:"]}}',
    );
    final VentureRecord record = ventureRecordFor('lehman-corporation')!;
    acceptVenture(
      engine: engine,
      book: book,
      record: record,
      today: record.offerDate,
    );
    reconcileVentures(
      book: book,
      engine: engine,
      today: record.stages.last.date,
      tray: tray,
      banks: banks,
      firmSeed: 42,
    );
    // The run's news speaks of the outcome the run dealt: the
    // settlement memorandum carries the dealt last value, and
    // the historical value stands nowhere in the tray.
    final TrayItem settlement = tray.items.lastWhere(
      (TrayItem item) =>
          item.id == 'memo-venture-${record.id}-${record.stages.length - 1}',
    );
    expect(settlement.subject, 'A Venture Settled');
    expect(settlement.body, contains(formatCents(25000)));
    expect(
      settlement.body,
      isNot(contains(formatCents(record.stages.last.valueAfterCents))),
    );
  });

  test('The era-boundary holdings stand open at dealt marks '
      'on Hardcore', () {
    final GameEngine engine = _foundingEngineWithDifficulty(
      _ventureFixturePack(),
      Difficulty.hardcore,
    );
    final VentureBookState book = VentureBookState(
      openedOn: engine.clock.currentDate,
    );
    // Ruling R-3's three, seated paid in full: the deal moves
    // their marks, never their standing — no ending is
    // invented for them in any mode.
    for (final String id in <String>[
      'republic-of-peru',
      'german-municipal-loan',
      'young-loan',
    ]) {
      final VentureRecord record = ventureRecordFor(id)!;
      book.holdings.add(
        VentureHolding(
          recordID: record.id,
          committedCents: record.allottedCents,
          paidCents: record.allottedCents,
          valueCents: record.allottedCents,
          stagesLanded: 0,
          acceptedOn: record.offerDate,
        ),
      );
    }
    reconcileVentures(
      book: book,
      engine: engine,
      today: const GameDate(year: 1936, month: 12, day: 31),
      firmSeed: 42,
    );
    for (final String id in <String>[
      'republic-of-peru',
      'german-municipal-loan',
      'young-loan',
    ]) {
      final VentureRecord record = ventureRecordFor(id)!;
      final VentureHolding holding = book.holdingFor(id)!;
      final List<VentureStage> dealt = effectiveVentureStages(
        record,
        difficulty: Difficulty.hardcore,
        firmSeed: 42,
      );
      expect(holding.settled, isFalse, reason: id);
      // Peru's dealt path runs one stage past the boundary
      // (its 1947 stage, Era 2's book): at the era's end the
      // holding stands at the dealt value of its last landed
      // stage, the fifth. The German records' dealt paths
      // likewise stand at their last stages landed by the
      // boundary — their 1953 stages stand in the records
      // now (the Era 3 transition build), dealt like the
      // rest, but no stage of 1953 has landed in 1936.
      expect(
        holding.valueCents,
        id == 'republic-of-peru'
            ? dealt[4].valueAfterCents
            : dealt
                  .lastWhere(
                    (VentureStage stage) =>
                        stage.date <=
                        const GameDate(year: 1936, month: 12, day: 31),
                  )
                  .valueAfterCents,
        reason: id,
      );
      expect(ventureNextStageLabel(holding), switch (id) {
        'republic-of-peru' => 'Interim Mark · Jun 1947',
        'german-municipal-loan' => 'Interim Mark · Feb 1953',
        _ => 'Interim Mark · Jan 1953',
      }, reason: id);
    }
    // The deal moved at least one of the three off its
    // recorded mark: at seed 42 the German loan's path is
    // lent by a trust that stood, and it stands at the dealt
    // mark instead of the transfer suspension's.
    final VentureRecord german = ventureRecordFor('german-municipal-loan')!;
    expect(
      book.holdingFor(german.id)!.valueCents,
      isNot(
        german.stages
            .lastWhere(
              (VentureStage stage) =>
                  stage.date <= const GameDate(year: 1936, month: 12, day: 31),
            )
            .valueAfterCents,
      ),
    );
  });

  testWidgets('The Venture Desk on Hardcore shows the same page '
      'as any mode', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final Directory documents = _tempSaveFolder(tester);
    final GameEngine engine = _foundingEngineWithDifficulty(
      _ventureFixturePack(),
      Difficulty.hardcore,
    );
    engine.clock.moveTo(const GameDate(year: 1926, month: 10, day: 12));
    final FirmSession session = FirmSession(
      engine: engine,
      firmName: 'Chen & Co.',
      firmID: 'firm-test-venture-hardcore',
      services: SaveServices.inDirectory(documents),
    );
    session.ventures = seedVentureBook(
      openedOn: const GameDate(year: 1926, month: 1, day: 2),
    );
    await tester.pumpWidget(
      MaterialApp(home: VentureDeskPage(session: session)),
    );
    await tester.pumpAndSettle();
    // Nothing on the page telegraphs: the October circulars
    // stand in their own words — Great Lakes, and Radio
    // Parts beside it since the venture opening fix — and
    // the book behind them stands empty, exactly as on
    // Standard: the deal is in the outcomes, never in the
    // presentation.
    expect(find.text('Current Offers'), findsOneWidget);
    expect(find.text('Great Lakes Shipping Company'), findsOneWidget);
    expect(find.text('Radio Parts Underwriting'), findsOneWidget);
    expect(find.text('Accept Participation'), findsNWidgets(2));
    expect(find.text('\$18,500'), findsNothing);
    expect(find.text('\$19,145'), findsNothing);
  });

  // ---------------------------------------------------------
  // The Venture Ledger (Decision 77a, Mockup 32 as
  // approved): the book of record in the firm book, reading
  // the desk's one data model — each holding at its
  // committed amount, the stage it has reached, what its
  // landed stages settled into the firm's cash, and its
  // standing value, in closing order, under the totals the
  // firm's totals take. The settled-in-cash figure states
  // what landed in play, in every mode: a fee is the
  // record's own figure under any deal, and a settled
  // holding's last value is the dealt one where the deal
  // dealt one. Since the venture opening fix (Gregory's
  // ruling, Dec 24, 2026) every stage a holding counts
  // landed on the firm's own mornings — a holding stands
  // on the book only from a taking — so the figure states
  // the firm's own landings entire, with nothing carried
  // apart from it.
  // Expectations are read from the catalog's own data,
  // never worked out by hand.
  // ---------------------------------------------------------

  test('The Ledger reads settled in cash from the landed '
      'stages', () {
    // The book opens empty (the venture opening fix): no
    // holding, and no figure of any kind.
    final VentureBookState book = seedVentureBook(
      openedOn: const GameDate(year: 1926, month: 1, day: 2),
    );
    expect(book.holdings, isEmpty);
    expect(book.totalSettledInCashCents, 0);
    // A taking seats the venture, and its closing lands its
    // fees into the cash: the Ledger's figure counts what
    // landed in play, read from the record itself.
    final GameEngine engine = _foundingEngine(_ventureFixturePack());
    final VentureBookState liveBook = seedVentureBook(
      openedOn: engine.clock.currentDate,
    );
    final VentureRecord caribbean = ventureRecordFor(
      'standing-caribbean-sugar',
    )!;
    expect(
      acceptVenture(
        engine: engine,
        book: liveBook,
        record: caribbean,
        today: caribbean.offerDate,
      ),
      VentureAcceptOutcome.accepted,
    );
    final VentureHolding holding = liveBook.holdingFor(caribbean.id)!;
    expect(holding.settledInCashCents, 0);
    final VentureStage fees = caribbean.stages.firstWhere(
      (VentureStage stage) => stage.kind == VentureStageKind.feesAtClosing,
    );
    reconcileVentures(
      book: liveBook,
      engine: engine,
      today: caribbean.closingDate,
      firmSeed: 42,
    );
    expect(holding.settledInCashCents, fees.feeCents);
    expect(liveBook.totalSettledInCashCents, fees.feeCents);
  });

  test('The Ledger settles a final outcome into cash at '
      'its last value', () {
    final GameEngine engine = _foundingEngine(_ventureFixturePack());
    final VentureBookState book = seedVentureBook(
      openedOn: engine.clock.currentDate,
    );
    final VentureRecord record = ventureRecordFor('standing-midland-aviation')!;
    final VentureStage fees = record.stages.firstWhere(
      (VentureStage stage) => stage.kind == VentureStageKind.feesAtClosing,
    );
    final VentureStage finalStage = record.stages.last;
    // The venture stands on the book from a taking at its
    // circular (the venture opening fix).
    expect(
      acceptVenture(
        engine: engine,
        book: book,
        record: record,
        today: record.offerDate,
      ),
      VentureAcceptOutcome.accepted,
    );
    reconcileVentures(
      book: book,
      engine: engine,
      today: finalStage.date,
      firmSeed: 42,
    );
    final VentureHolding holding = book.holdingFor(record.id)!;
    expect(holding.settled, isTrue);
    // The two payments the venture ever made: its fees at
    // its closing and its last value at the end — both
    // landed in play, on the firm's own mornings, and the
    // Ledger carries them together in the one figure. The
    // marks between paid nothing, and the Ledger says so
    // by carrying no more than these two.
    expect(
      holding.settledInCashCents,
      fees.feeCents + finalStage.valueAfterCents,
    );
  });

  test('The Ledger states the dealt outcome on Hardcore', () {
    // The Lehman Corporation at seed 42 is dealt the Foshay
    // Company's path: the book of record states the run's
    // own landing — the record's fees, which the deal never
    // moves, and the dealt last value, not the history's.
    final VentureRecord record = ventureRecordFor('lehman-corporation')!;
    final VentureStage fees = record.stages.firstWhere(
      (VentureStage stage) => stage.kind == VentureStageKind.feesAtClosing,
    );
    final List<VentureStage> dealt = effectiveVentureStages(
      record,
      difficulty: Difficulty.hardcore,
      firmSeed: 42,
    );
    final GameEngine engine = _foundingEngineWithDifficulty(
      _ventureFixturePack(),
      Difficulty.hardcore,
    );
    final VentureBookState book = VentureBookState(
      openedOn: engine.clock.currentDate,
    );
    expect(
      acceptVenture(
        engine: engine,
        book: book,
        record: record,
        today: record.offerDate,
      ),
      VentureAcceptOutcome.accepted,
    );
    reconcileVentures(
      book: book,
      engine: engine,
      today: dealt.last.date,
      firmSeed: 42,
    );
    final VentureHolding holding = book.holdingFor(record.id)!;
    expect(holding.settled, isTrue);
    expect(
      holding.settledInCashCents,
      fees.feeCents + dealt.last.valueAfterCents,
    );
    expect(
      holding.settledInCashCents,
      isNot(fees.feeCents + record.stages.last.valueAfterCents),
    );
  });

  test('The Ledger carries the era-boundary holdings open '
      'at their marks', () {
    final GameEngine engine = _foundingEngineWithDifficulty(
      _ventureFixturePack(),
      Difficulty.classroom,
    );
    final VentureBookState book = VentureBookState(
      openedOn: engine.clock.currentDate,
    );
    for (final String id in <String>[
      'republic-of-peru',
      'german-municipal-loan',
      'young-loan',
    ]) {
      final VentureRecord record = ventureRecordFor(id)!;
      expect(
        acceptVenture(
          engine: engine,
          book: book,
          record: record,
          today: record.offerDate,
        ),
        VentureAcceptOutcome.accepted,
        reason: id,
      );
    }
    reconcileVentures(
      book: book,
      engine: engine,
      today: const GameDate(year: 1936, month: 12, day: 31),
      firmSeed: 42,
    );
    // Ruling R-3, read through the book of record: the
    // three stand open at their December 1936 marks, and
    // what has settled into the firm's cash from each is no
    // more than the fees its landed fees stages paid — the
    // resolutions stand in the later eras' books, not in
    // this one.
    for (final String id in <String>[
      'republic-of-peru',
      'german-municipal-loan',
      'young-loan',
    ]) {
      final VentureRecord record = ventureRecordFor(id)!;
      final VentureHolding holding = book.holdingFor(id)!;
      expect(holding.settled, isFalse, reason: id);
      expect(
        holding.valueCents,
        record.stages
            .lastWhere(
              (VentureStage stage) =>
                  stage.date <= const GameDate(year: 1936, month: 12, day: 31),
            )
            .valueAfterCents,
        reason: id,
      );
      int expectedFees = 0;
      for (int i = 0; i < holding.stagesLanded; i++) {
        final VentureStage stage = record.stages[i];
        if (stage.kind == VentureStageKind.feesAtClosing) {
          expectedFees += stage.feeCents;
        }
      }
      expect(holding.settledInCashCents, expectedFees, reason: id);
    }
  });

  test('The Ledger stands its holdings in closing order', () {
    final VentureBookState book = VentureBookState(
      openedOn: const GameDate(year: 1926, month: 1, day: 2),
    );
    // Taken out of closing order, the holdings stand on the
    // Ledger in the order their ventures closed.
    final List<VentureRecord> taken = <VentureRecord>[
      ventureRecordFor('young-loan')!,
      ventureRecordFor('great-lakes-shipping')!,
      ventureRecordFor('republic-of-peru')!,
    ];
    for (final VentureRecord record in taken) {
      book.holdings.add(
        VentureHolding(
          recordID: record.id,
          committedCents: record.allottedCents,
          paidCents: 0,
          valueCents: record.allottedCents,
          stagesLanded: 0,
          acceptedOn: record.offerDate,
        ),
      );
    }
    final List<VentureRecord> byClosing = <VentureRecord>[...taken]
      ..sort(
        (VentureRecord a, VentureRecord b) =>
            a.closingDate.compareTo(b.closingDate),
      );
    expect(
      <String>[
        for (final VentureHolding holding in ventureLedgerOrder(book))
          holding.recordID,
      ],
      <String>[for (final VentureRecord record in byClosing) record.id],
    );
    // The book itself keeps the order taken: the Ledger's
    // order is a reading, not a rearrangement.
    expect(
      <String>[
        for (final VentureHolding holding in book.holdings) holding.recordID,
      ],
      <String>[for (final VentureRecord record in taken) record.id],
    );
  });

  testWidgets('The Venture Ledger opens from the office as '
      'the book of record', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    _tempSaveFolder(tester);
    await tester.pumpWidget(const StocksDynastyApp());
    await _foundAndOpenOffice(tester);
    await tester.ensureVisible(find.text('The Venture Ledger'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('The Venture Ledger'));
    await tester.pumpAndSettle();
    expect(find.byType(VentureLedgerPage), findsOneWidget);
    expect(find.text('Holdings on the Book'), findsOneWidget);
    // The founding book stands empty (Gregory's ruling,
    // Dec 24, 2026): no holding stands on the page, and
    // every figure reads $0 — the plaque and the panel's
    // three rows, four in all.
    expect(
      find.text(
        'The firm holds no ventures. A participation taken '
        'at the desk stands on this book from the morning '
        'it is taken.',
      ),
      findsOneWidget,
    );
    expect(find.text('Radio Parts Underwriting'), findsNothing);
    expect(find.text('Midland Aviation Syndicate'), findsNothing);
    expect(find.text('Caribbean Sugar Bonds'), findsNothing);
    expect(find.text('Continental Investment Trust'), findsNothing);
    expect(find.text('\$0'), findsNWidgets(4));
    // The settled-before-the-founding line stands nowhere:
    // it went away with its cause, the seated book.
    expect(find.text('Settled Before the Founding'), findsNothing);
    expect(find.text('\$180'), findsNothing);
    // The plaque's own label stands alone: the second
    // standing of the old book was the holdings table's
    // totals row, and no table renders over an empty book.
    expect(find.text('Standing Value'), findsOneWidget);
    expect(find.text("Carried to the Firm's Totals"), findsOneWidget);
    expect(find.text('Ventures Committed'), findsOneWidget);
    expect(find.text('Stages Settled in Cash'), findsOneWidget);
    expect(find.text('Ventures at Standing Value'), findsOneWidget);
    // The gloss on the page stands; the dotted term at the
    // Stage Reached column head does not — the column head
    // belongs to the holdings table, which an empty book
    // does not render.
    expect(find.text('What the Columns Mean'), findsOneWidget);
    expect(find.text('Stage Reached'), findsNothing);
    // The era-turn carry and the pairing stand in their
    // settled words, and the footer states the law.
    expect(find.textContaining('carried into the next era'), findsOneWidget);
    expect(
      find.text(
        'The Venture Desk is where ventures are worked; this '
        'Ledger is where they are accounted.',
      ),
      findsOneWidget,
    );
    expect(
      find.text(
        'Ventures are carried on the capital of the firm alone. '
        'Client money is never used for a venture.',
      ),
      findsOneWidget,
    );
    expect(find.text('Back to Office'), findsOneWidget);
  });

  testWidgets('The Venture Ledger passes the accessibility '
      'guidelines', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final SemanticsHandle semantics = tester.ensureSemantics();
    final Directory documents = _tempSaveFolder(tester);
    final GameEngine engine = _foundingEngine(_ventureFixturePack());
    engine.clock.moveTo(const GameDate(year: 1926, month: 10, day: 12));
    final FirmSession session = FirmSession(
      engine: engine,
      firmName: 'Chen & Co.',
      firmID: 'firm-test-venture-ledger',
      services: SaveServices.inDirectory(documents),
    );
    session.ventures = seedVentureBook(
      openedOn: const GameDate(year: 1926, month: 1, day: 2),
    );
    await tester.pumpWidget(
      MaterialApp(home: VentureLedgerPage(session: session)),
    );
    await tester.pumpAndSettle();
    // The Ledger is a core flow of the firm: the same
    // automated gate the trading floor and the desk stand
    // under (Decision 106).
    await expectLater(tester, meetsGuideline(textContrastGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    semantics.dispose();
  });

  // ---------------------------------------------------------
  // The Era Transition (0.6.x, Dec 13, 2026): Era 2's
  // vocabulary over Decision 101's thresholds, the Venture
  // Ledger feed on the closing card, Mockup 34's changeover
  // composition, the date-keyed machinery of 1938, 1943, and
  // Regulation T, and Era 2's content wired — its catalog,
  // its deck, its fixtures, and its rosters.
  // ---------------------------------------------------------

  test('Era 2 stands in its own vocabulary over the settled '
      'thresholds', () {
    final ReportCardVocabulary vocabulary = reportCardVocabularyForEra(2);
    expect(vocabulary.firm.strong, 'Shipshape');
    expect(vocabulary.firm.middle, 'Stretched Thin');
    expect(vocabulary.firm.weak, 'In Trouble');
    expect(vocabulary.clientBook.strong, 'True Blue');
    expect(vocabulary.innerCircle.strong, 'Fast Friends');
    expect(vocabulary.house.strong, 'Full Crew');
    expect(vocabulary.house.weak, 'One Man Band');
    expect(vocabulary.dynasty.strong, 'Still Standing');
    expect(vocabulary.dynasty.middle, 'Knocked Down Once');
    expect(vocabulary.dynasty.weak, 'Knocked Down Often');
    // Era 1's set stands untouched beside it.
    expect(reportCardVocabularyForEra(1).firm.strong, 'Sound');
    // Decision 111's title keying.
    expect(assistantRoleTitle(forYear: 1941), 'Office Clerk');
    expect(assistantRoleTitle(forYear: 1942), 'Office Secretary');
    expect(assistantRoleTitle(forYear: 1945), 'Office Secretary');
    expect(assistantRoleTitle(forYear: 1946), 'Secretary and Analyst');
    expect(assistantRoleTitle(forYear: 1949), 'Secretary and Analyst');
    // Decision 114's keying governs 1950 onward (the Era 3
    // transition build): the research assistant's title
    // resumes in 1963.
    expect(assistantRoleTitle(forYear: 1950), 'Secretary and Analyst');
    expect(assistantRoleTitle(forYear: 1963), 'Secretary and Research Analyst');
  });

  test('The Era 2 catalog stands as researched', () {
    expect(kEra2VentureCatalog.length, 23);
    // No offering is dated 1942: the absence is the record.
    expect(
      kEra2VentureCatalog.any(
        (VentureRecord record) => record.offerDate.year == 1942,
      ),
      isFalse,
    );
    // Ruling R-1: the $5,000 ticket on every record but the
    // zero line.
    for (final VentureRecord record in kEra2VentureCatalog) {
      if (record.catalogRef == 'E2-13') {
        expect(record.allottedCents, 0);
        expect(record.stages, isEmpty);
      } else {
        expect(record.allottedCents, 500000, reason: record.id);
      }
      for (int i = 1; i < record.stages.length; i++) {
        expect(
          record.stages[i].date >= record.stages[i - 1].date,
          isTrue,
          reason: record.id,
        );
      }
    }
    // The combined catalog resolves both eras' records
    // (125 with Era 5's book, the Era 5 transition build).
    expect(kVentureCatalog.length, 240);
    expect(
      ventureRecordFor('philadelphia-electric-refunding')!.catalogRef,
      'E2-01',
    );
    // The bands stand on the Era 2 catalog's own groupings.
    expect(ventureEraBand('1937').length, 3);
    expect(ventureEraBand('1947-1949').length, 6);
    expect(
      ventureEraBand(
        '1937',
      ).any((VentureRecord record) => record.id == 'private-placement-unseen'),
      isFalse,
    );
    // Peru's Era 2 continuation: one stage of substance, in
    // 1947, resolving nothing — the mark stands at $340. The
    // Era 3 transition build carries the record on: the
    // 1951 and 1952 narrative stages and the 1953 election
    // stand after it in the same record.
    final VentureRecord peru = ventureRecordFor('republic-of-peru')!;
    expect(peru.stages.length, 9);
    expect(peru.stages[5].date.year, 1947);
    expect(peru.stages[5].valueAfterCents, 34000);
    expect(peru.stages.last.date.year, 1953);
    expect(peru.stages.last.valueAfterCents, 34000);
  });

  test('Era 2 offers arrive on their dates, and the zero line '
      'never stands', () {
    final VentureBookState book = VentureBookState(
      openedOn: const GameDate(year: 1937, month: 1, day: 4),
    );
    final List<VentureRecord> march = standingVentureOffers(
      book: book,
      today: const GameDate(year: 1937, month: 3, day: 5),
    );
    expect(
      march.any(
        (VentureRecord record) =>
            record.id == 'philadelphia-electric-refunding',
      ),
      isTrue,
    );
    // 1942 carries no Era 2 offering, and no Era 1 circular
    // stands open by then either.
    expect(
      standingVentureOffers(
        book: book,
        today: const GameDate(year: 1942, month: 6, day: 1),
      ),
      isEmpty,
    );
    // The private placement the desk did not see never stands
    // as an offer, on its own morning or any other.
    expect(
      standingVentureOffers(
        book: book,
        today: const GameDate(year: 1944, month: 6, day: 30),
      ).any((VentureRecord record) => record.id == 'private-placement-unseen'),
      isFalse,
    );
  });

  test('The Era 2 deck carries its markings as data', () {
    final NewsDeck deck = parseNewsDeck(
      File('assets/news/news-deck-era2.json').readAsStringSync(),
    );
    expect(deck.items.length, 54);
    expect(deck.items.where((NewsItem item) => item.isAnnouncement).length, 12);
    final List<NewsItem> bigDay = deck.items
        .where((NewsItem item) => item.isBigEventDay)
        .toList();
    expect(bigDay.length, 1);
    expect(bigDay.single.date, const GameDate(year: 1941, month: 12, day: 7));
    // The deck crosses 1937 whole and invents nothing in 1942
    // it does not carry: every item stands inside the era.
    for (final NewsItem item in deck.items) {
      expect(item.date.year, inInclusiveRange(1937, 1949));
    }
  });

  test('The Chandler Act keying and the capital test constants '
      'stand as ruled', () {
    expect(
      bankruptcyWagePriorityCitation(
        const GameDate(year: 1938, month: 9, day: 21),
      ),
      'Section 64(b)',
    );
    expect(
      bankruptcyWagePriorityCitation(
        const GameDate(year: 1938, month: 9, day: 22),
      ),
      'Section 64(a)(2)',
    );
    expect(
      customerFundFormApplies(const GameDate(year: 1938, month: 9, day: 21)),
      isFalse,
    );
    expect(
      customerFundFormApplies(const GameDate(year: 1938, month: 9, day: 22)),
      isTrue,
    );
    // The cap's figure does not move at the line (Decision 110).
    expect(
      bankruptcyWagePriorityCapCents(
        const GameDate(year: 1938, month: 9, day: 21),
      ),
      60000,
    );
    expect(
      bankruptcyWagePriorityCapCents(
        const GameDate(year: 1938, month: 9, day: 22),
      ),
      60000,
    );
    // Regulation T's series as corrected.
    expect(
      regulationTInitialMarginPercent(
        const GameDate(year: 1937, month: 10, day: 31),
      ),
      isNull,
    );
    expect(
      regulationTInitialMarginPercent(
        const GameDate(year: 1937, month: 11, day: 1),
      ),
      40,
    );
    expect(
      regulationTInitialMarginPercent(
        const GameDate(year: 1945, month: 7, day: 5),
      ),
      75,
    );
    expect(
      regulationTInitialMarginPercent(
        const GameDate(year: 1946, month: 1, day: 21),
      ),
      100,
    );
    expect(
      regulationTInitialMarginPercent(
        const GameDate(year: 1949, month: 3, day: 30),
      ),
      75,
    );
    expect(
      regulationTInitialMarginPercent(
        const GameDate(year: 1949, month: 3, day: 31),
      ),
      50,
    );
  });

  test('The capital test judges from 1943 and not before', () {
    final MarketDataPack pack = const PackLoader().loadFromJsonString(
      File('assets/packs/starter-1926-h1.json').readAsStringSync(),
    );
    VentureBookState venturesWithPledge() {
      return VentureBookState(
        openedOn: const GameDate(year: 1926, month: 1, day: 2),
        holdings: <VentureHolding>[
          VentureHolding(
            recordID: 'philadelphia-electric-refunding',
            committedCents: 50000000,
            paidCents: 0,
            valueCents: 50000000,
            stagesLanded: 0,
            acceptedOn: const GameDate(year: 1937, month: 3, day: 5),
            settled: false,
          ),
        ],
      );
    }

    // 1942: the test is not armed; the same standing passes.
    final GameEngine engine1942 = _engineStandingAt(
      pack,
      date: const GameDate(year: 1942, month: 6, day: 1),
      headBroker: _eraBroker(ageYears: 50),
      assistant: _eraAssistant(),
    );
    final BankruptcyState record1942 = BankruptcyState();
    final bool judged1942 = evaluateBankruptcy(
      engine: engine1942,
      house: seedHouseState(
        openedOn: const GameDate(year: 1926, month: 1, day: 2),
        headBrokerName: 'Elias Chen',
      ),
      record: record1942,
      today: const GameDate(year: 1942, month: 6, day: 1),
      ventures: venturesWithPledge(),
    );
    expect(judged1942, isFalse);
    expect(record1942.pendingJudgment, isNull);
    expect(record1942.capitalTestLastComputedYear, 0);

    // 1943: the annual computation reads the pledge as
    // indebtedness beyond any net capital the firm can show,
    // and the judgment lands on the computation morning.
    final GameEngine engine1943 = _engineStandingAt(
      pack,
      date: const GameDate(year: 1943, month: 1, day: 4),
      headBroker: _eraBroker(ageYears: 51),
      assistant: _eraAssistant(),
    );
    final BankruptcyState record1943 = BankruptcyState();
    final bool judged1943 = evaluateBankruptcy(
      engine: engine1943,
      house: seedHouseState(
        openedOn: const GameDate(year: 1926, month: 1, day: 2),
        headBrokerName: 'Elias Chen',
      ),
      record: record1943,
      today: const GameDate(year: 1943, month: 1, day: 4),
      ventures: venturesWithPledge(),
    );
    expect(judged1943, isTrue);
    expect(record1943.pendingJudgment, isNotNull);
    expect(record1943.pendingJudgment!.capitalTest, isTrue);
    expect(record1943.pendingJudgment!.indebtednessCents, 50000000);
    expect(record1943.capitalTestLastComputedYear, 1943);
    // The computation stands once in its year: a second
    // reading in 1943 does not recompute.
    final BankruptcyState second = BankruptcyState(
      capitalTestLastComputedYear: 1943,
    );
    expect(
      evaluateBankruptcy(
        engine: engine1943,
        house: seedHouseState(
          openedOn: const GameDate(year: 1926, month: 1, day: 2),
          headBrokerName: 'Elias Chen',
        ),
        record: second,
        today: const GameDate(year: 1943, month: 6, day: 7),
        ventures: venturesWithPledge(),
      ),
      isFalse,
    );
  });

  test('Era 2 fixtures stand priced and registered as '
      'researched', () {
    final FixtureCatalogEntry burroughs = fixtureCatalogEntry(
      'burroughs-classes-20-30',
    )!;
    expect(burroughs.priceCents, 155700);
    expect(
      burroughs.availableOn(const GameDate(year: 1941, month: 6, day: 30)),
      isFalse,
    );
    expect(
      burroughs.availableOn(const GameDate(year: 1941, month: 7, day: 1)),
      isTrue,
    );
    final FixtureCatalogEntry line = fixtureCatalogEntry(
      'second-telephone-line',
    )!;
    expect(line.isLease, isTrue);
    expect(line.monthlyLeaseCents, 600);
    // The putting-in charge stands charged at the taking
    // (Decision 192).
    expect(line.activationCents, 500);
    expect(fixtureCatalogEntry('burroughs-class-10')!.priceCents, 50000);
    // The broad tape stands in the catalog as a register
    // node at its set figure (Decision 227), with the
    // Teleregister and the larger board.
    final FixtureCatalogEntry broadTape = fixtureCatalogEntry(
      'dow-jones-broad-tape',
    )!;
    expect(broadTape.registerNode, isTrue);
    expect(broadTape.isLease, isTrue);
    expect(broadTape.monthlyLeaseCents, 3500);
    expect(fixtureCatalogEntry('teleregister-board'), isNotNull);
    expect(fixtureCatalogEntry('board-enlargement'), isNotNull);
  });

  test('The room dress turns on the first of January 1940', () {
    // The adopted palette table keys by year, not by era
    // line: Era 2 opens in the room's standing dress, and
    // the forties dress stands from the turn (the Era 2
    // design groundwork, Section 4; Mockup 33).
    expect(kFortiesDressFrom, const GameDate(year: 1940, month: 1, day: 1));
    expect(
      fortiesDressStanding(const GameDate(year: 1937, month: 1, day: 4)),
      isFalse,
    );
    expect(
      fortiesDressStanding(const GameDate(year: 1939, month: 12, day: 31)),
      isFalse,
    );
    expect(
      fortiesDressStanding(const GameDate(year: 1940, month: 1, day: 1)),
      isTrue,
    );
    expect(
      fortiesDressStanding(const GameDate(year: 1941, month: 10, day: 15)),
      isTrue,
    );
    expect(
      fortiesDressStanding(const GameDate(year: 1949, month: 12, day: 31)),
      isTrue,
    );
  });

  testWidgets('The merged rosters carry Era 2 people', (
    WidgetTester tester,
  ) async {
    final ClientRoster clients = (await tester.runAsync(
      () => loadClientRoster(),
    ))!;
    // The carried clients stand under their Era 1 ids with
    // Era 2 spans; the five new clients stand beside them.
    final ClientPerson fjord = clients.forClient('henry-fjord')!;
    expect(fjord.exitDate, const GameDate(year: 1947, month: 4, day: 7));
    expect(clients.forClient('walt-dizney'), isNotNull);
    expect(clients.forClient('howard-hughs'), isNotNull);
    expect(clients.forClient('katharine-hepburne'), isNotNull);
    // 47 with Era 8's book merged (the Era 8 transition
    // build): the five new clients of the smartphone years
    // stand in the same roster.
    expect(clients.people.length, 52);
    final CircleRoster circle = (await tester.runAsync(
      () => loadCircleRoster(),
    ))!;
    expect(circle.forInvestor('ben-grahame'), isNotNull);
    expect(circle.forInvestor('jesse-livermoor-2'), isNotNull);
    expect(circle.forInvestor('jesse-livermoor'), isNotNull);
    final RivalRoster rivals = (await tester.runAsync(
      () => loadRivalRoster(),
    ))!;
    expect(
      rivals.houses.any(
        (RivalHouse house) => house.id == 'merrill-lynch-pierce-fenner-beane',
      ),
      isTrue,
    );
  });

  testWidgets('The changeover stands in Mockup 34\u2019s '
      'composition', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1440, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final Directory documents = _tempSaveFolder(tester);
    final MarketDataPack pack = const PackLoader().loadFromJsonString(
      File('assets/packs/starter-1926-h1.json').readAsStringSync(),
    );
    final SaveServices services = SaveServices.inDirectory(documents);
    final GameEngine engine = _engineStandingAt(
      pack,
      date: const GameDate(year: 1937, month: 1, day: 4),
      headBroker: _eraBroker(ageYears: 34),
      assistant: _eraAssistant(),
    );
    const GameDate opened = GameDate(year: 1926, month: 1, day: 2);
    final FirmSession session = FirmSession(
      engine: engine,
      firmName: 'Test and Co.',
      firmID: 'firm-era2-changeover',
      services: services,
    );
    session.clientBook = ClientBookState(
      openedOn: opened,
      difficulty: 'standard',
      clients: <ClientAccountState>[],
      pooled: PooledBookState(
        clientCount: 20,
        combinedFundsCents: 600000,
        standing: 60,
      ),
    );
    session.messageTray = seedMessageTray(openedOn: opened);
    session.house = seedHouseState(
      openedOn: opened,
      headBrokerName: 'Elias Chen',
    );
    session.bankruptcy = BankruptcyState();
    session.circle = seedInnerCircle(openedOn: opened);
    session.era = EraState(
      eraIndex: 1,
      eraStartedOn: opened,
      firmCashAtStartCents: 1000000,
      holdingsValueAtStartCents: 0,
      pendingChangeover: const EraPending(
        closedEraIndex: 1,
        boundaryOn: GameDate(year: 1937, month: 1, day: 4),
      ),
    );
    // The three carried records stand open at their December
    // 1936 marks, as the Ledger feed states them.
    session.ventures = VentureBookState(
      openedOn: opened,
      holdings: <VentureHolding>[
        VentureHolding(
          recordID: 'republic-of-peru',
          committedCents: 750000,
          paidCents: 750000,
          valueCents: 34000,
          stagesLanded: 5,
          acceptedOn: const GameDate(year: 1927, month: 9, day: 12),
          settled: false,
        ),
        VentureHolding(
          recordID: 'german-municipal-loan',
          committedCents: 500000,
          paidCents: 500000,
          valueCents: 200000,
          stagesLanded: 4,
          acceptedOn: const GameDate(year: 1927, month: 8, day: 8),
          settled: false,
        ),
        VentureHolding(
          recordID: 'young-loan',
          committedCents: 500000,
          paidCents: 500000,
          valueCents: 275000,
          stagesLanded: 4,
          acceptedOn: const GameDate(year: 1930, month: 6, day: 2),
          settled: false,
        ),
      ],
    );
    await tester.pumpWidget(
      MaterialApp(home: EraChangeoverPage(session: session)),
    );
    await _settleUntilLong(
      tester,
      () => find.text('A Voice on the Air').evaluate().isNotEmpty,
    );
    // The header of the approved drawing.
    expect(find.textContaining('In-Game Date'), findsOneWidget);
    expect(find.textContaining('Era 2 Opens'), findsWidgets);
    // The closing card in Era 1's dress, its feed beneath it.
    expect(find.text('Era 1 \u2014 The Report Card Closes'), findsOneWidget);
    expect(find.text('Carried from the Venture Ledger'), findsOneWidget);
    expect(find.text('Republic of Peru'), findsOneWidget);
    expect(find.text('Carried Open'), findsOneWidget);
    expect(find.text('\$17,500'), findsWidgets);
    expect(find.text('\$5,090'), findsWidgets);
    // The turn, and Era 2's opening in its own dress.
    expect(find.text('The Turn of the Era'), findsOneWidget);
    expect(find.text('The Head Broker Carries On'), findsOneWidget);
    expect(find.text('A Voice on the Air'), findsOneWidget);
    expect(find.text('The New Hand at the Desk'), findsOneWidget);
    expect(find.textContaining('Shipshape'), findsOneWidget);
    expect(
      find.textContaining('The record of Era 1 stands closed'),
      findsOneWidget,
    );
    // The feed froze whole: the report of the standing era
    // reads the Ledger's book.
    final EraReport report = computeEraReport(session: session);
    expect(report.ventureFeed.length, 3);
    expect(report.ventureFeedCommittedCents, 1750000);
    expect(report.ventureFeedValueCents, 509000);
    expect(report.ventureFeedSettledInCashCents, 28500);
  });

  // ---------------------------------------------------------
  // The Era 3 Transition (0.7.x, Dec 14, 2026): Decision
  // 115's vocabulary over Decision 101's thresholds, Decision
  // 114's title keying, Decision 113's carried settlements —
  // Peru's election and the German landings — Decision 116's
  // corporate form, Decision 117's clause keying, Regulation
  // T's nine resets, the palette's two turns, and Era 3's
  // content wired: its catalog, its deck, its fixtures, and
  // its rosters.
  // ---------------------------------------------------------

  test('Era 3 stands in its own vocabulary over the settled '
      'thresholds', () {
    final ReportCardVocabulary vocabulary = reportCardVocabularyForEra(3);
    expect(vocabulary.firm.strong, 'In Orbit');
    expect(vocabulary.firm.middle, 'Holding Altitude');
    expect(vocabulary.firm.weak, 'Grounded');
    expect(vocabulary.clientBook.strong, 'Rock Solid');
    expect(vocabulary.clientBook.middle, 'Steady');
    expect(vocabulary.clientBook.weak, 'Shaky');
    expect(vocabulary.innerCircle.strong, 'Close as Kin');
    expect(vocabulary.innerCircle.middle, 'Neighborly');
    expect(vocabulary.innerCircle.weak, 'Cool');
    expect(vocabulary.house.strong, 'Full House');
    expect(vocabulary.house.middle, 'Short a Hand');
    expect(vocabulary.house.weak, 'Solo Act');
    expect(vocabulary.dynasty.strong, 'Still Running');
    expect(vocabulary.dynasty.middle, 'Tripped Once');
    expect(vocabulary.dynasty.weak, 'Out of the Race');
    // Era 2's set stands untouched beside it.
    expect(reportCardVocabularyForEra(2).firm.strong, 'Shipshape');
    // Decision 114's title keying.
    expect(assistantRoleTitle(forYear: 1954), 'Secretary and Analyst');
    expect(
      assistantRoleTitle(forYear: 1955),
      'Executive Secretary and Analyst',
    );
    expect(
      assistantRoleTitle(forYear: 1959),
      'Executive Secretary and Analyst',
    );
    expect(assistantRoleTitle(forYear: 1960), 'Secretary and Research Analyst');
    expect(assistantRoleTitle(forYear: 1962), 'Secretary and Research Analyst');
  });

  test('The Era 3 catalog stands as researched', () {
    expect(kEra3VentureCatalog.length, 23);
    // Ruling R-1: the $5,000 ticket on every record.
    for (final VentureRecord record in kEra3VentureCatalog) {
      expect(record.allottedCents, 500000, reason: record.id);
      // The stages stand in the research's own order — two
      // records carry an event stage dated before a later
      // stage in that order (Sputnik before the Hewlett-
      // Packard closing; the first 914 shipped before the
      // Haloid closing), and the record keeps the order.
      if (record.id != 'hewlett-packard-offering' &&
          record.id != 'haloid-xerox-participation') {
        for (int i = 1; i < record.stages.length; i++) {
          expect(
            record.stages[i].date >= record.stages[i - 1].date,
            isTrue,
            reason: record.id,
          );
        }
      }
    }
    // The bands stand on the Era 3 catalog's own groupings.
    expect(ventureEraBand('1950-1952').length, 4);
    expect(ventureEraBand('1953-1956').length, 6);
    expect(ventureEraBand('1957-1959').length, 6);
    expect(ventureEraBand('1960-1962').length, 7);
    // The era's last record stands open at the era's end:
    // no final outcome closes it in Era 3.
    final VentureRecord trust = ventureRecordFor('equipment-trust-1962')!;
    expect(
      trust.stages.any(
        (VentureStage stage) => stage.kind == VentureStageKind.finalOutcome,
      ),
      isFalse,
    );
    // The carried records' Era 3 stages (Decision 113):
    // Peru's election stands last in its record; the German
    // municipal loan's three landings stand in order; the
    // Young Loan's tail stands in 2010, in Era 9's book.
    final VentureRecord peru = ventureRecordFor('republic-of-peru')!;
    expect(peru.stages.last.election, isNotNull);
    expect(
      peru.stages.last.date,
      const GameDate(year: 1953, month: 1, day: 19),
    );
    final VentureRecord german = ventureRecordFor('german-municipal-loan')!;
    expect(german.stages.length, 8);
    expect(german.stages[4].valueAfterCents, 200000);
    expect(german.stages[5].valueAfterCents, 375000);
    expect(
      german.stages[5].date,
      const GameDate(year: 1953, month: 3, day: 31),
    );
    expect(german.stages[6].valueAfterCents, 375000);
    final VentureRecord young = ventureRecordFor('young-loan')!;
    expect(young.stages.length, 21);
    expect(young.stages[3].valueAfterCents, 400000);
    expect(young.stages[4].valueAfterCents, 425000);
    // The tail's last stage stands since the Era 8 build as
    // the October 3, 2010 last payment in interim form at
    // the carried mark (Decision 166): the record carries
    // no final outcome anywhere, its closing reserved to
    // Era 9's book.
    expect(young.stages[19].kind, VentureStageKind.interimMark);
    expect(
      young.stages[19].date,
      const GameDate(year: 2010, month: 10, day: 3),
    );
    expect(young.stages[19].valueAfterCents, 425000);
    expect(
      young.stages.any(
        (VentureStage stage) => stage.kind == VentureStageKind.finalOutcome,
      ),
      isFalse,
    );
  });

  test('Peru\u2019s election stands at the desk in 1953, and '
      'both branches land', () {
    final GameEngine engine = _foundingEngineWithDifficulty(
      _ventureFixturePack(),
      Difficulty.classroom,
    );
    VentureBookState bookWithPeru() {
      final VentureBookState book = VentureBookState(
        openedOn: const GameDate(year: 1926, month: 1, day: 2),
      );
      book.holdings.add(
        VentureHolding(
          recordID: 'republic-of-peru',
          committedCents: 750000,
          paidCents: 750000,
          valueCents: 34000,
          stagesLanded: 8,
          acceptedOn: const GameDate(year: 1927, month: 9, day: 12),
          settled: false,
        ),
      );
      return book;
    }

    // Undecided, the election stage does not land, and the
    // stages behind it wait with it.
    final VentureBookState book = bookWithPeru();
    reconcileVentures(
      book: book,
      engine: engine,
      today: const GameDate(year: 1953, month: 1, day: 19),
      firmSeed: 42,
    );
    final VentureHolding holding = book.holdingFor('republic-of-peru')!;
    expect(holding.stagesLanded, 8);
    expect(holding.valueCents, 34000);
    expect(holding.pendingElection, isNotNull);
    expect(ventureNextStageLabel(holding), 'An Election Stands · Jan 1953');
    // Taken: the holding continues on the new bonds' terms
    // at the election's value (TUNING T-7), the book open.
    expect(
      decideVentureElection(
        book: book,
        engine: engine,
        holding: holding,
        taken: true,
        today: const GameDate(year: 1953, month: 1, day: 19),
        firmSeed: 42,
      ),
      isTrue,
    );
    expect(holding.stagesLanded, 9);
    expect(holding.valueCents, 450000);
    expect(holding.settled, isFalse);
    expect(holding.pendingElection, isNull);

    // Held out: the old bonds stand at their mark in
    // default, the window passed.
    final VentureBookState book2 = bookWithPeru();
    reconcileVentures(
      book: book2,
      engine: engine,
      today: const GameDate(year: 1953, month: 1, day: 19),
      firmSeed: 42,
    );
    final VentureHolding holding2 = book2.holdingFor('republic-of-peru')!;
    expect(
      decideVentureElection(
        book: book2,
        engine: engine,
        holding: holding2,
        taken: false,
        today: const GameDate(year: 1953, month: 1, day: 19),
        firmSeed: 42,
      ),
      isTrue,
    );
    expect(holding2.stagesLanded, 9);
    expect(holding2.valueCents, 34000);
    expect(holding2.settled, isFalse);
  });

  test('The German settlements land as the London Agreement '
      'lands', () {
    final GameEngine engine = _foundingEngineWithDifficulty(
      _ventureFixturePack(),
      Difficulty.classroom,
    );
    final VentureBookState book = VentureBookState(
      openedOn: const GameDate(year: 1926, month: 1, day: 2),
    );
    book.holdings.addAll(<VentureHolding>[
      VentureHolding(
        recordID: 'german-municipal-loan',
        committedCents: 500000,
        paidCents: 500000,
        valueCents: 200000,
        stagesLanded: 4,
        acceptedOn: const GameDate(year: 1927, month: 8, day: 8),
        settled: false,
      ),
      VentureHolding(
        recordID: 'young-loan',
        committedCents: 500000,
        paidCents: 500000,
        valueCents: 275000,
        stagesLanded: 3,
        acceptedOn: const GameDate(year: 1930, month: 6, day: 2),
        settled: false,
      ),
    ]);
    // By April 1953 the signing and the resumption have
    // landed for the municipal loan, and the conversion
    // and the signing for the Young Loan — no election
    // stands on either.
    reconcileVentures(
      book: book,
      engine: engine,
      today: const GameDate(year: 1953, month: 4, day: 1),
      firmSeed: 42,
    );
    final VentureHolding german = book.holdingFor('german-municipal-loan')!;
    expect(german.stagesLanded, 6);
    expect(german.valueCents, 375000);
    expect(german.pendingElection, isNull);
    final VentureHolding young = book.holdingFor('young-loan')!;
    expect(young.stagesLanded, 5);
    expect(young.valueCents, 425000);
    // The Agreement in force lands the last 1953 stage on
    // both, and neither record closes in Era 3: the Young
    // record expressly runs on to its 2010 tail.
    reconcileVentures(
      book: book,
      engine: engine,
      today: const GameDate(year: 1962, month: 12, day: 31),
      firmSeed: 42,
    );
    expect(german.stagesLanded, 7);
    expect(german.settled, isFalse);
    expect(young.stagesLanded, 6);
    expect(young.settled, isFalse);
  });

  test('The Era 3 deck carries its markings as data', () {
    final NewsDeck deck = parseNewsDeck(
      File('assets/news/news-deck-era3.json').readAsStringSync(),
    );
    expect(deck.items.length, 46);
    expect(deck.items.where((NewsItem item) => item.isAnnouncement).length, 12);
    // Two of the twelve stand conditional in the research's
    // own words: the 1953 incorporation and the 1960
    // Quotron.
    expect(
      deck.items
          .where(
            (NewsItem item) =>
                item.marking != null && item.marking!.contains('Conditional'),
          )
          .length,
      2,
    );
    final List<NewsItem> bigDay = deck.items
        .where((NewsItem item) => item.isBigEventDay)
        .toList();
    expect(bigDay.length, 1);
    expect(bigDay.single.date, const GameDate(year: 1962, month: 10, day: 22));
    for (final NewsItem item in deck.items) {
      expect(item.date.year, inInclusiveRange(1950, 1962));
    }
  });

  test('The 1956 clause keying and Regulation T\u2019s Era 3 '
      'resets stand as ruled', () {
    // Decision 117: the clause widens on July 30, 1956;
    // the cap's figure does not move.
    expect(
      bankruptcyWagePriorityClause(
        const GameDate(year: 1956, month: 7, day: 29),
      ),
      'wages',
    );
    expect(
      bankruptcyWagePriorityClause(
        const GameDate(year: 1956, month: 7, day: 30),
      ),
      'wages and commissions',
    );
    expect(
      bankruptcyWagePriorityCapCents(
        const GameDate(year: 1956, month: 7, day: 30),
      ),
      60000,
    );
    // Regulation T's nine resets of the era, with the
    // entering value standing from March 31, 1949.
    expect(
      regulationTInitialMarginPercent(
        const GameDate(year: 1951, month: 1, day: 16),
      ),
      50,
    );
    expect(
      regulationTInitialMarginPercent(
        const GameDate(year: 1951, month: 1, day: 17),
      ),
      75,
    );
    expect(
      regulationTInitialMarginPercent(
        const GameDate(year: 1953, month: 2, day: 20),
      ),
      50,
    );
    expect(
      regulationTInitialMarginPercent(
        const GameDate(year: 1955, month: 1, day: 4),
      ),
      60,
    );
    expect(
      regulationTInitialMarginPercent(
        const GameDate(year: 1955, month: 4, day: 23),
      ),
      70,
    );
    expect(
      regulationTInitialMarginPercent(
        const GameDate(year: 1958, month: 1, day: 16),
      ),
      50,
    );
    expect(
      regulationTInitialMarginPercent(
        const GameDate(year: 1958, month: 8, day: 5),
      ),
      70,
    );
    expect(
      regulationTInitialMarginPercent(
        const GameDate(year: 1958, month: 10, day: 16),
      ),
      90,
    );
    expect(
      regulationTInitialMarginPercent(
        const GameDate(year: 1960, month: 7, day: 28),
      ),
      70,
    );
    expect(
      regulationTInitialMarginPercent(
        const GameDate(year: 1962, month: 7, day: 10),
      ),
      50,
    );
  });

  test('The incorporation election stands from June 1953, '
      'and the corporate settlement stops at the corporation', () {
    final BankruptcyState partnership = BankruptcyState();
    expect(
      incorporationOfferStanding(
        partnership,
        const GameDate(year: 1953, month: 6, day: 26),
      ),
      isFalse,
    );
    expect(
      incorporationOfferStanding(
        partnership,
        const GameDate(year: 1953, month: 6, day: 27),
      ),
      isTrue,
    );
    // Declined, the offer does not stand again; taken, it
    // does not stand either.
    final BankruptcyState declined = BankruptcyState(
      incorporationDeclined: true,
    );
    expect(
      incorporationOfferStanding(
        declined,
        const GameDate(year: 1953, month: 7, day: 1),
      ),
      isFalse,
    );
    final BankruptcyState incorporated = BankruptcyState(
      incorporatedOn: const GameDate(year: 1953, month: 7, day: 1),
    );
    expect(
      incorporationOfferStanding(
        incorporated,
        const GameDate(year: 1953, month: 7, day: 2),
      ),
      isFalse,
    );
    // The roads: a partnership carries on; a firm judged
    // while incorporated does not; a firm incorporated
    // after the judgment was judged as a partnership.
    BankruptcyJudgment judgment(GameDate judgedOn) {
      return BankruptcyJudgment(
        judgedOn: judgedOn,
        cashCents: 0,
        holdingsValueCents: 0,
        salaryOwedCents: 100000,
        shareOwedCents: 0,
      );
    }

    expect(
      corporateCarryOnStands(
        partnership,
        judgment(const GameDate(year: 1955, month: 1, day: 3)),
      ),
      isTrue,
    );
    expect(
      corporateCarryOnStands(
        incorporated,
        judgment(const GameDate(year: 1955, month: 1, day: 3)),
      ),
      isFalse,
    );
    final BankruptcyState incorporatedLater = BankruptcyState(
      incorporatedOn: const GameDate(year: 1956, month: 1, day: 2),
    );
    expect(
      corporateCarryOnStands(
        incorporatedLater,
        judgment(const GameDate(year: 1955, month: 1, day: 3)),
      ),
      isTrue,
    );
  });

  test('The room dress turns on the first of January 1950 '
      'and again on the first of January 1960', () {
    expect(kFiftiesDressFrom, const GameDate(year: 1950, month: 1, day: 1));
    expect(kSixtiesDressFrom, const GameDate(year: 1960, month: 1, day: 1));
    expect(
      fiftiesDressStanding(const GameDate(year: 1949, month: 12, day: 31)),
      isFalse,
    );
    expect(
      fiftiesDressStanding(const GameDate(year: 1950, month: 1, day: 1)),
      isTrue,
    );
    expect(
      fiftiesDressStanding(const GameDate(year: 1959, month: 12, day: 31)),
      isTrue,
    );
    expect(
      fiftiesDressStanding(const GameDate(year: 1960, month: 1, day: 1)),
      isFalse,
    );
    expect(
      sixtiesDressStanding(const GameDate(year: 1959, month: 12, day: 31)),
      isFalse,
    );
    expect(
      sixtiesDressStanding(const GameDate(year: 1960, month: 1, day: 1)),
      isTrue,
    );
    expect(
      sixtiesDressStanding(const GameDate(year: 1962, month: 12, day: 31)),
      isTrue,
    );
  });

  test('Era 3 fixtures stand priced and registered as '
      'researched', () {
    final FixtureCatalogEntry selectric = fixtureCatalogEntry('ibm-selectric')!;
    expect(selectric.priceCents, 39500);
    expect(
      selectric.availableOn(const GameDate(year: 1961, month: 7, day: 30)),
      isFalse,
    );
    expect(
      selectric.availableOn(const GameDate(year: 1961, month: 7, day: 31)),
      isTrue,
    );
    // The tech tree (Decision 227) seats the desk screens
    // in the catalog as register nodes at their set
    // figures: the Quotron desk unit at 100 dollars a
    // month, the Trans-Video terminal at 60.
    final FixtureCatalogEntry quotron = fixtureCatalogEntry(
      'quotron-desk-unit',
    )!;
    expect(quotron.registerNode, isTrue);
    expect(quotron.isLease, isTrue);
    expect(quotron.monthlyLeaseCents, 10000);
    final FixtureCatalogEntry transVideo = fixtureCatalogEntry(
      'trans-video',
    )!;
    expect(transVideo.registerNode, isTrue);
    expect(transVideo.isLease, isTrue);
    expect(transVideo.monthlyLeaseCents, 6000);
  });

  testWidgets('The merged rosters carry Era 3 people', (
    WidgetTester tester,
  ) async {
    final ClientRoster clients = (await tester.runAsync(
      () => loadClientRoster(),
    ))!;
    // The five new clients of the era stand in the book.
    expect(clients.forClient('marilyn-monrowe'), isNotNull);
    expect(
      clients.forClient('marilyn-monrowe')!.exitDate,
      const GameDate(year: 1962, month: 8, day: 5),
    );
    expect(clients.forClient('elvis-presly'), isNotNull);
    expect(clients.forClient('grace-kellie'), isNotNull);
    expect(clients.forClient('alan-sheperd'), isNotNull);
    expect(clients.forClient('lucille-baul'), isNotNull);
    final CircleRoster circle = (await tester.runAsync(
      () => loadCircleRoster(),
    ))!;
    // The third-era circle: the carried five under their
    // -3 ids, and the two new seats.
    expect(circle.forInvestor('ben-grahame-3'), isNotNull);
    expect(circle.forInvestor('warren-buffitt'), isNotNull);
    expect(circle.forInvestor('philip-fissher'), isNotNull);
    expect(circle.investors.length, 58);
    final RivalRoster rivals = (await tester.runAsync(
      () => loadRivalRoster(),
    ))!;
    expect(rivals.forHouse('dean-witter-company'), isNotNull);
    expect(rivals.forHouse('aw-jones-company'), isNotNull);
    expect(rivals.houses.length, 46);
  });

  // The changeover into Era 3, in Mockup 34's composition
  // on the Era 3 build's terms: the retirement form stands
  // FIRST at this boundary (Decisions 47–48 — a broker of
  // 65 at Era 2's close retires as the era turns, the
  // era's ordinary road), and the carry-on form beside it.
  testWidgets('The Era 3 changeover stands with the '
      'retirement handover', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1440, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final Directory documents = _tempSaveFolder(tester);
    final MarketDataPack pack = const PackLoader().loadFromJsonString(
      File('assets/packs/starter-1926-h1.json').readAsStringSync(),
    );
    final SaveServices services = SaveServices.inDirectory(documents);
    final GameEngine engine = _engineStandingAt(
      pack,
      date: const GameDate(year: 1950, month: 1, day: 2),
      headBroker: _eraBroker(ageYears: 42),
      assistant: _eraAssistant(),
    );
    const GameDate opened = GameDate(year: 1926, month: 1, day: 2);
    final FirmSession session = FirmSession(
      engine: engine,
      firmName: 'Test and Co.',
      firmID: 'firm-era3-changeover-retire',
      services: services,
    );
    session.clientBook = ClientBookState(
      openedOn: opened,
      difficulty: 'standard',
      clients: <ClientAccountState>[],
      pooled: PooledBookState(
        clientCount: 20,
        combinedFundsCents: 600000,
        standing: 60,
      ),
    );
    session.messageTray = seedMessageTray(openedOn: opened);
    session.house = seedHouseState(
      openedOn: opened,
      headBrokerName: 'Elias Chen',
    );
    session.bankruptcy = BankruptcyState();
    session.circle = seedInnerCircle(openedOn: opened);
    session.era = EraState(
      eraIndex: 2,
      eraStartedOn: const GameDate(year: 1937, month: 1, day: 4),
      firmCashAtStartCents: 1000000,
      holdingsValueAtStartCents: 0,
      pendingChangeover: const EraPending(
        closedEraIndex: 2,
        boundaryOn: GameDate(year: 1950, month: 1, day: 2),
      ),
    );
    // The three carried records stand open at their
    // December 1949 marks, Peru's 1947 stage landed.
    session.ventures = VentureBookState(
      openedOn: opened,
      holdings: <VentureHolding>[
        VentureHolding(
          recordID: 'republic-of-peru',
          committedCents: 750000,
          paidCents: 750000,
          valueCents: 34000,
          stagesLanded: 6,
          acceptedOn: const GameDate(year: 1927, month: 9, day: 12),
          settled: false,
        ),
        VentureHolding(
          recordID: 'german-municipal-loan',
          committedCents: 500000,
          paidCents: 500000,
          valueCents: 200000,
          stagesLanded: 4,
          acceptedOn: const GameDate(year: 1927, month: 8, day: 8),
          settled: false,
        ),
        VentureHolding(
          recordID: 'young-loan',
          committedCents: 500000,
          paidCents: 500000,
          valueCents: 275000,
          stagesLanded: 4,
          acceptedOn: const GameDate(year: 1930, month: 6, day: 2),
          settled: false,
        ),
      ],
    );
    await tester.pumpWidget(
      MaterialApp(home: EraChangeoverPage(session: session)),
    );
    await _settleUntilLong(
      tester,
      () => find.text('The New Lights Across Town').evaluate().isNotEmpty,
    );
    // Era 2's card closes in Decision 108's words, its feed
    // beneath it.
    expect(find.text('Era 2 \u2014 The Report Card Closes'), findsOneWidget);
    expect(find.text('Carried from the Venture Ledger'), findsOneWidget);
    expect(find.text('Republic of Peru'), findsOneWidget);
    expect(find.text('Carried Open'), findsOneWidget);
    // The turn: the broker of 65 retires at it, and the
    // assistant leaves for the television studio.
    expect(find.text('The Turn of the Era'), findsOneWidget);
    expect(find.text('A Farewell to the Head Broker'), findsOneWidget);
    expect(find.text('The Head Broker Carries On'), findsNothing);
    expect(find.text('The New Lights Across Town'), findsOneWidget);
    expect(find.text('The New Hand at the Desk'), findsOneWidget);
    // Era 3 opens in the fifties dress, in Decision 115's
    // words, with Decision 114's title line.
    expect(find.textContaining('Era 3 Opens'), findsWidgets);
    expect(find.text('The Postwar Boom, 1950 to 1962'), findsOneWidget);
    expect(find.textContaining('In Orbit'), findsOneWidget);
    expect(
      find.textContaining('Executive Secretary and Analyst through 1959'),
      findsOneWidget,
    );
    // The feed froze whole, as at the first turn.
    final EraReport report = computeEraReport(session: session);
    expect(report.ventureFeed.length, 3);
    expect(report.ventureFeedCommittedCents, 1750000);
    expect(report.ventureFeedValueCents, 509000);
    expect(report.ventureFeedSettledInCashCents, 28500);
  });

  testWidgets('The Era 3 changeover stands with the head '
      'broker carrying on', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1440, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final Directory documents = _tempSaveFolder(tester);
    final MarketDataPack pack = const PackLoader().loadFromJsonString(
      File('assets/packs/starter-1926-h1.json').readAsStringSync(),
    );
    final SaveServices services = SaveServices.inDirectory(documents);
    final GameEngine engine = _engineStandingAt(
      pack,
      date: const GameDate(year: 1950, month: 1, day: 2),
      headBroker: _eraBroker(ageYears: 34),
      assistant: _eraAssistant(),
    );
    const GameDate opened = GameDate(year: 1926, month: 1, day: 2);
    final FirmSession session = FirmSession(
      engine: engine,
      firmName: 'Test and Co.',
      firmID: 'firm-era3-changeover-carryon',
      services: services,
    );
    session.clientBook = ClientBookState(
      openedOn: opened,
      difficulty: 'standard',
      clients: <ClientAccountState>[],
      pooled: PooledBookState(
        clientCount: 20,
        combinedFundsCents: 600000,
        standing: 60,
      ),
    );
    session.messageTray = seedMessageTray(openedOn: opened);
    session.house = seedHouseState(
      openedOn: opened,
      headBrokerName: 'Elias Chen',
    );
    session.bankruptcy = BankruptcyState();
    session.circle = seedInnerCircle(openedOn: opened);
    session.era = EraState(
      eraIndex: 2,
      eraStartedOn: const GameDate(year: 1937, month: 1, day: 4),
      firmCashAtStartCents: 1000000,
      holdingsValueAtStartCents: 0,
      pendingChangeover: const EraPending(
        closedEraIndex: 2,
        boundaryOn: GameDate(year: 1950, month: 1, day: 2),
      ),
    );
    session.ventures = VentureBookState(
      openedOn: opened,
      holdings: <VentureHolding>[],
    );
    await tester.pumpWidget(
      MaterialApp(home: EraChangeoverPage(session: session)),
    );
    await _settleUntilLong(
      tester,
      () => find.text('The New Lights Across Town').evaluate().isNotEmpty,
    );
    expect(find.text('The Head Broker Carries On'), findsOneWidget);
    expect(find.text('A Farewell to the Head Broker'), findsNothing);
    expect(find.text('The New Lights Across Town'), findsOneWidget);
    expect(find.textContaining('Era 3 Opens'), findsWidgets);
  });
  // ----------------------------------------------------------
  // The Era 4 transition build (Dec 14, 2026): Decisions
  // 121–128 — the move's own moment, the new building, the
  // Computer Room, the Era 4 vocabulary, the screen waiting
  // a second era, the widened election, SIPC in words only,
  // and listed options in the era form entire.
  // ----------------------------------------------------------

  test('Era 4 stands in its own vocabulary over the settled '
      'thresholds', () {
    final ReportCardVocabulary vocabulary = reportCardVocabularyForEra(4);
    expect(vocabulary.firm.strong, 'Shooting the Moon');
    expect(vocabulary.firm.middle, 'Holding Its Own');
    expect(vocabulary.firm.weak, 'Down to Earth');
    expect(vocabulary.clientBook.strong, 'Standing Room Only');
    expect(vocabulary.clientBook.middle, 'Steady Crowd');
    expect(vocabulary.clientBook.weak, 'Thinning Out');
    expect(vocabulary.innerCircle.strong, 'Fast Company');
    expect(vocabulary.innerCircle.middle, 'Good Company');
    expect(vocabulary.innerCircle.weak, 'On the Outside');
    expect(vocabulary.house.strong, 'Full Floor');
    expect(vocabulary.house.middle, 'Short a Desk');
    expect(vocabulary.house.weak, 'One Desk Alone');
    expect(vocabulary.dynasty.strong, 'Title Intact');
    expect(vocabulary.dynasty.middle, 'Beaten Once');
    expect(vocabulary.dynasty.weak, 'Beaten Often');
    // Era 3's set stands untouched beside it.
    expect(reportCardVocabularyForEra(3).firm.strong, 'In Orbit');
    // Decision 123's title keying.
    expect(assistantRoleTitle(forYear: 1963), 'Secretary and Research Analyst');
    expect(assistantRoleTitle(forYear: 1966), 'Secretary and Research Analyst');
    expect(
      assistantRoleTitle(forYear: 1967),
      'Administrative Assistant and Research Analyst',
    );
    expect(
      assistantRoleTitle(forYear: 1970),
      'Administrative Assistant and Research Analyst',
    );
    expect(assistantRoleTitle(forYear: 1971), 'Research Analyst');
    expect(assistantRoleTitle(forYear: 1974), 'Research Analyst');
  });

  test('The Era 4 catalog stands as researched', () {
    expect(kEra4VentureCatalog.length, 25);
    expect(kVentureCatalog.length, 240);
    for (final VentureRecord record in kEra4VentureCatalog) {
      expect(record.allottedCents, 500000, reason: record.id);
      for (int i = 1; i < record.stages.length; i++) {
        expect(
          record.stages[i].date >= record.stages[i - 1].date,
          isTrue,
          reason: record.id,
        );
      }
    }
    expect(ventureEraBand('1963-1965').length, 6);
    expect(ventureEraBand('1966-1968').length, 7);
    expect(ventureEraBand('1969-1970').length, 6);
    expect(ventureEraBand('1971-1974').length, 6);
    // The municipal loan's one in-era stage (Decision 113's
    // record read on): the sinking fund's rise of March 31,
    // 1963 stands appended, the mark unchanged, the record
    // NOT closed. The Young Loan stands untouched by the era.
    final VentureRecord german = ventureRecordFor('german-municipal-loan')!;
    expect(german.stages.length, 8);
    expect(
      german.stages[7].date,
      const GameDate(year: 1963, month: 3, day: 31),
    );
    expect(german.stages[7].valueAfterCents, 375000);
    expect(
      german.stages.any(
        (VentureStage stage) => stage.kind == VentureStageKind.finalOutcome,
      ),
      isFalse,
    );
    final VentureRecord young = ventureRecordFor('young-loan')!;
    expect(
      young.stages[19].date,
      const GameDate(year: 2010, month: 10, day: 3),
    );
  });

  test('The Era 4 deck carries its markings as data', () {
    final NewsDeck deck = parseNewsDeck(
      File('assets/news/news-deck-era4.json').readAsStringSync(),
    );
    expect(deck.items.length, 57);
    expect(deck.items.where((NewsItem item) => item.isAnnouncement).length, 12);
    expect(
      deck.items
          .where(
            (NewsItem item) =>
                item.marking != null && item.marking!.contains('Conditional'),
          )
          .length,
      1,
    );
    final List<NewsItem> bigDays = deck.items
        .where((NewsItem item) => item.isBigEventDay)
        .toList();
    expect(bigDays.length, 4);
    expect(
      bigDays.map((NewsItem item) => item.date),
      containsAll(<GameDate>[
        const GameDate(year: 1963, month: 11, day: 22),
        const GameDate(year: 1971, month: 8, day: 15),
        const GameDate(year: 1973, month: 10, day: 20),
        const GameDate(year: 1974, month: 8, day: 10),
      ]),
    );
    for (final NewsItem item in deck.items) {
      expect(item.date.year, inInclusiveRange(1963, 1974));
    }
  });

  test('The new building stands from 1963 and the dress '
      'turns in 1970', () {
    expect(
      newBuildingStanding(const GameDate(year: 1962, month: 12, day: 31)),
      isFalse,
    );
    expect(
      newBuildingStanding(const GameDate(year: 1963, month: 1, day: 1)),
      isTrue,
    );
    expect(
      seventiesDressStanding(const GameDate(year: 1969, month: 12, day: 31)),
      isFalse,
    );
    expect(
      seventiesDressStanding(const GameDate(year: 1970, month: 1, day: 1)),
      isTrue,
    );
    expect(
      sixtiesDressStanding(const GameDate(year: 1970, month: 1, day: 1)),
      isFalse,
    );
  });

  test('The public form stands from 1970 and SIPC speaks '
      'from December 30, 1970', () {
    // Decision 126: the widened election.
    expect(
      publicFormOfferStanding(
        BankruptcyState(),
        const GameDate(year: 1969, month: 12, day: 31),
      ),
      isFalse,
    );
    expect(
      publicFormOfferStanding(
        BankruptcyState(
          incorporatedOn: const GameDate(year: 1955, month: 6, day: 1),
        ),
        const GameDate(year: 1970, month: 6, day: 1),
      ),
      isTrue,
    );
    // A partnership meets the election at its incorporating,
    // not before: unincorporated, the offer does not stand.
    expect(
      publicFormOfferStanding(
        BankruptcyState(),
        const GameDate(year: 1970, month: 6, day: 1),
      ),
      isFalse,
    );
    // Decision 127: language only, from the Act's own date,
    // at full enacted strength; nothing before it.
    expect(
      bankruptcySipcSentence(const GameDate(year: 1970, month: 12, day: 29)),
      isEmpty,
    );
    final String sentence = bankruptcySipcSentence(
      const GameDate(year: 1970, month: 12, day: 30),
    );
    expect(sentence, contains('Public Law 91-598'));
    expect(sentence, contains('\$50,000'));
    expect(sentence, contains('\$20,000'));
    // Decision 122: the cap stands at $600 with no keying
    // point inside the era.
    expect(
      bankruptcyWagePriorityCapCents(
        const GameDate(year: 1963, month: 1, day: 2),
      ),
      60000,
    );
    expect(
      bankruptcyWagePriorityCapCents(
        const GameDate(year: 1974, month: 12, day: 31),
      ),
      60000,
    );
  });

  // The staged inward offering (Gregory's ruling, Dec 16,
  // 2026): the house's own offering runs as a staged record
  // on the venture book — its closing lands the primary
  // proceeds through the venture roads, its listing marks
  // the sold stake, and the holding stands open in the
  // Ledger's feed, in the firm's own name.
  test('The house\u2019s own offering runs staged on the '
      'venture book', () {
    addTearDown(() => seatOwnOfferingRecord(null));
    final GameEngine engine = _foundingEngine(_ventureFixturePack());
    final VentureBookState book = VentureBookState(
      openedOn: engine.clock.currentDate,
    );
    const GameDate takenOn = GameDate(year: 1970, month: 6, day: 1);
    // The Era 4 build's TUNING figures, read through their
    // own computations: nine tenths of $40,000 marked, a
    // quarter of it sold, half of that primary.
    final int proceeds = publicOfferingProceedsCents(4000000);
    final int primary = publicOfferingPrimaryCents(proceeds);
    expect(proceeds, 900000);
    expect(primary, 450000);
    seatOwnOfferingOnBook(
      book: book,
      firmName: 'Test and Co.',
      takenOn: takenOn,
      proceedsCents: proceeds,
      primaryCents: primary,
    );
    // The record: the firm's own name, the documented
    // shape's dates, the figures in their stages.
    final VentureRecord record = ventureRecordFor(kOwnOfferingRecordID)!;
    expect(record.name, 'Test and Co.');
    expect(record.offerDate, takenOn);
    expect(record.closingDate, ownOfferingClosingDate(takenOn));
    expect(record.allottedCents, proceeds);
    expect(record.stages.length, 2);
    expect(record.stages[0].kind, VentureStageKind.feesAtClosing);
    expect(record.stages[0].feeCents, primary);
    expect(record.stages[1].kind, VentureStageKind.interimMark);
    expect(record.stages[1].date, ownOfferingListingDate(takenOn));
    // The holding stands on the book whole, and no money
    // has moved: the subscription is the public's pledge,
    // so no closing call ever stands against the firm.
    final VentureHolding holding = book.holdingFor(kOwnOfferingRecordID)!;
    expect(holding.committedCents, proceeds);
    expect(holding.paidCents, proceeds);
    expect(holding.valueCents, proceeds);
    expect(holding.stagesLanded, 0);
    expect(holding.stageReachedLabel, 'Not Yet Closed');
    expect(ventureNextStageLabel(holding), startsWith('Fees at Closing · '));
    final int cashAtSeat = engine.firmPortfolio.cashCents;
    // Nothing lands before the closing.
    reconcileVentures(
      book: book,
      engine: engine,
      today: ownOfferingClosingDate(takenOn).addingDays(-1),
      firmSeed: 42,
    );
    expect(holding.stagesLanded, 0);
    expect(engine.firmPortfolio.cashCents, cashAtSeat);
    // The closing lands the primary proceeds, once.
    reconcileVentures(
      book: book,
      engine: engine,
      today: ownOfferingClosingDate(takenOn),
      firmSeed: 42,
    );
    expect(holding.stagesLanded, 1);
    expect(engine.firmPortfolio.cashCents, cashAtSeat + primary);
    expect(holding.stageReachedLabel, 'Offering Closed');
    expect(holding.settledInCashCents, primary);
    reconcileVentures(
      book: book,
      engine: engine,
      today: ownOfferingClosingDate(takenOn),
      firmSeed: 42,
    );
    expect(holding.stagesLanded, 1);
    expect(engine.firmPortfolio.cashCents, cashAtSeat + primary);
    // The listing marks the stake at its offering value,
    // and the holding stands open — no final outcome
    // closes a public house's own record.
    reconcileVentures(
      book: book,
      engine: engine,
      today: ownOfferingListingDate(takenOn),
      firmSeed: 42,
    );
    expect(holding.stagesLanded, 2);
    expect(holding.valueCents, proceeds);
    expect(holding.settled, isFalse);
    expect(holding.stageReachedLabel, 'Interim Mark');
    expect(engine.firmPortfolio.cashCents, cashAtSeat + primary);
    // The Ledger's feed carries it, open, in the firm's
    // own name, at the Ledger's own figures.
    final List<VentureFeedRow> feed = ventureFeedForBook(book);
    expect(feed.length, 1);
    expect(feed.single.name, 'Test and Co.');
    expect(feed.single.committedCents, proceeds);
    expect(feed.single.settledInCashCents, primary);
    expect(feed.single.valueCents, proceeds);
    // On Hardcore the record's stages stand as its own:
    // its figures are the run's own already.
    expect(
      effectiveVentureStages(
        record,
        difficulty: Difficulty.hardcore,
        firmSeed: 42,
      ),
      record.stages,
    );
    // The book round-trips with the holding standing on it.
    final VentureBookState restored = VentureBookState.fromJson(
      parseJson(book.encodeCanonical()),
    );
    expect(restored, book);
  });

  test('An offering settled at its taking seats counted '
      'landed, and a raising of nothing seats no holding', () {
    addTearDown(() => seatOwnOfferingRecord(null));
    final GameEngine engine = _foundingEngine(_ventureFixturePack());
    final VentureBookState book = VentureBookState(
      openedOn: engine.clock.currentDate,
    );
    const GameDate takenOn = GameDate(year: 1971, month: 3, day: 8);
    final int proceeds = publicOfferingProceedsCents(4000000);
    final int primary = publicOfferingPrimaryCents(proceeds);
    // A firm whose offering settled whole at its taking
    // under the earlier form: its holding seats with every
    // stage counted landed, its settled-in-cash already
    // stating the primary, and no landing ever moves a
    // figure of it again.
    seatOwnOfferingOnBook(
      book: book,
      firmName: 'Test and Co.',
      takenOn: takenOn,
      proceedsCents: proceeds,
      primaryCents: primary,
      settledAtTaking: true,
    );
    final VentureHolding holding = book.holdingFor(kOwnOfferingRecordID)!;
    expect(holding.stagesLanded, 2);
    expect(holding.settledInCashCents, primary);
    expect(holding.valueCents, proceeds);
    final int cashAtSeat = engine.firmPortfolio.cashCents;
    reconcileVentures(
      book: book,
      engine: engine,
      today: ownOfferingListingDate(takenOn).addingDays(30),
      firmSeed: 42,
    );
    expect(holding.stagesLanded, 2);
    expect(engine.firmPortfolio.cashCents, cashAtSeat);
    // An offering that raised nothing seats no holding.
    final VentureBookState emptyBook = VentureBookState(
      openedOn: engine.clock.currentDate,
    );
    seatOwnOfferingOnBook(
      book: emptyBook,
      firmName: 'Test and Co.',
      takenOn: takenOn,
      proceedsCents: 0,
      primaryCents: 0,
    );
    expect(emptyBook.holdings, isEmpty);
    // The staged flag round-trips on the bankruptcy
    // record, additive as it stands.
    final BankruptcyState staged = BankruptcyState(offeringStaged: true);
    expect(
      BankruptcyState.fromJson(parseJson(staged.encodeCanonical())),
      staged,
    );
    expect(BankruptcyState().offeringStaged, isFalse);
  });

  // The election itself, at its seat: the plaque takes the
  // public form, no money moves on the morning, the
  // holding stands on the book, and the closing lands the
  // primary proceeds as the turns cross it.
  testWidgets('The public form election stages the offering '
      'at the catalog page', (WidgetTester tester) async {
    addTearDown(() => seatOwnOfferingRecord(null));
    tester.view.physicalSize = const Size(1440, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final Directory documents = _tempSaveFolder(tester);
    final MarketDataPack pack = const PackLoader().loadFromJsonString(
      File('assets/packs/starter-1926-h1.json').readAsStringSync(),
    );
    final SaveServices services = SaveServices.inDirectory(documents);
    const GameDate today = GameDate(year: 1970, month: 6, day: 1);
    final GameEngine engine = _engineStandingAt(
      pack,
      date: today,
      headBroker: _eraBroker(ageYears: 42),
      assistant: _eraAssistant(),
    );
    const GameDate opened = GameDate(year: 1926, month: 1, day: 2);
    final FirmSession session = FirmSession(
      engine: engine,
      firmName: 'Test and Co.',
      firmID: 'firm-own-offering-election',
      services: services,
    );
    session.house = seedHouseState(
      openedOn: opened,
      headBrokerName: 'Elias Chen',
    );
    session.messageTray = seedMessageTray(openedOn: opened);
    session.bankruptcy = BankruptcyState(
      incorporatedOn: const GameDate(year: 1955, month: 6, day: 1),
    );
    session.ventures = VentureBookState(openedOn: opened);
    await tester.pumpWidget(MaterialApp(home: FixturesPage(session: session)));
    await tester.pumpAndSettle();
    final int cashBefore = engine.firmPortfolio.cashCents;
    final Finder plaque = find.text('Offer Shares to the Public');
    await tester.ensureVisible(plaque);
    await tester.pumpAndSettle();
    await tester.tap(plaque);
    await tester.pumpAndSettle();
    // The form stands taken, staged: the record carries
    // the offering's figures, and no money moved.
    final BankruptcyState record = session.bankruptcy!;
    expect(record.publicFormOn, today);
    expect(record.offeringStaged, isTrue);
    expect(record.offeringProceedsCents, greaterThan(0));
    expect(engine.firmPortfolio.cashCents, cashBefore);
    final VentureHolding holding = session.ventures!.holdingFor(
      kOwnOfferingRecordID,
    )!;
    expect(holding.committedCents, record.offeringProceedsCents);
    expect(holding.stagesLanded, 0);
    expect(find.textContaining('stands on the venture book'), findsWidgets);
    // The closing lands the primary proceeds through the
    // venture roads, exactly once.
    reconcileVentures(
      book: session.ventures!,
      engine: engine,
      today: ownOfferingClosingDate(today),
      firmSeed: 42,
    );
    expect(holding.stagesLanded, 1);
    expect(
      engine.firmPortfolio.cashCents,
      cashBefore + record.offeringPrimaryCents,
    );
    // The private road stands untouched beside it: a house
    // that holds the private form seats nothing.
    final VentureBookState privateBook = VentureBookState(openedOn: opened);
    expect(privateBook.holdingFor(kOwnOfferingRecordID), isNull);
  });

  test('Listed options stand in the era form entire', () {
    // The desk opens April 26, 1973, and not a day before.
    expect(
      optionsDeskOpen(const GameDate(year: 1973, month: 4, day: 25)),
      isFalse,
    );
    expect(
      optionsDeskOpen(const GameDate(year: 1973, month: 4, day: 26)),
      isTrue,
    );
    // January cycle only, three standing, nine months at the
    // longest.
    expect(
      optionsExpiriesOn(const GameDate(year: 1973, month: 4, day: 26)),
      <GameDate>[
        const GameDate(year: 1973, month: 7, day: 1),
        const GameDate(year: 1973, month: 10, day: 1),
        const GameDate(year: 1974, month: 1, day: 1),
      ],
    );
    // Sommer's bands.
    expect(optionsStrikeIntervalDollars(40), 5);
    expect(optionsStrikeIntervalDollars(75), 10);
    expect(optionsStrikeIntervalDollars(150), 20);
    // The premium: an at-the-money call carries time value
    // above zero; a deep in-the-money call carries at least
    // its intrinsic value.
    final int atm = optionsCallPremiumCentsPerShare(
      spotDollars: 50,
      strikeCents: 5000,
      on: const GameDate(year: 1973, month: 4, day: 26),
      expiryMonth: const GameDate(year: 1973, month: 7, day: 1),
    );
    expect(atm, greaterThan(0));
    final int deep = optionsCallPremiumCentsPerShare(
      spotDollars: 80,
      strikeCents: 5000,
      on: const GameDate(year: 1973, month: 4, day: 26),
      expiryMonth: const GameDate(year: 1973, month: 7, day: 1),
    );
    expect(deep, greaterThanOrEqualTo(3000));
    // The staged lists: sixteen at the opening, thirty-two
    // named through the era, the November 1974 eight withheld.
    expect(kOptionsFirstList.length, 16);
    expect(kOptionsSecondList.length, 16);
    expect(kOptionsWithheldNovember1974Count, 8);
  });

  testWidgets('The merged rosters carry Era 4 people', (
    WidgetTester tester,
  ) async {
    final ClientRoster book = (await tester.runAsync(
      () => loadClientRoster(),
    ))!;
    expect(book.people.length, 52);
    final CircleRoster circle = (await tester.runAsync(
      () => loadCircleRoster(),
    ))!;
    expect(circle.investors.length, 58);
    expect(circle.forInvestor('gerald-tsay'), isNotNull);
    expect(circle.forInvestor('henry-singletown'), isNotNull);
    final RivalRoster rivals = (await tester.runAsync(
      () => loadRivalRoster(),
    ))!;
    expect(rivals.houses.length, 46);
  });

  testWidgets('The Era 4 changeover stands with the '
      'retirement handover and the move', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1440, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final Directory documents = _tempSaveFolder(tester);
    final MarketDataPack pack = const PackLoader().loadFromJsonString(
      File('assets/packs/starter-1926-h1.json').readAsStringSync(),
    );
    final SaveServices services = SaveServices.inDirectory(documents);
    final GameEngine engine = _engineStandingAt(
      pack,
      date: const GameDate(year: 1963, month: 1, day: 2),
      headBroker: _eraBroker(ageYears: 42),
      assistant: _eraAssistant(),
    );
    const GameDate opened = GameDate(year: 1926, month: 1, day: 2);
    final FirmSession session = FirmSession(
      engine: engine,
      firmName: 'Test and Co.',
      firmID: 'firm-era4-changeover-retire',
      services: services,
    );
    session.clientBook = ClientBookState(
      openedOn: opened,
      difficulty: 'standard',
      clients: <ClientAccountState>[],
      pooled: PooledBookState(
        clientCount: 20,
        combinedFundsCents: 600000,
        standing: 60,
      ),
    );
    session.messageTray = seedMessageTray(openedOn: opened);
    session.house = seedHouseState(
      openedOn: opened,
      headBrokerName: 'Elias Chen',
    );
    session.bankruptcy = BankruptcyState();
    session.circle = seedInnerCircle(openedOn: opened);
    session.era = EraState(
      eraIndex: 3,
      eraStartedOn: const GameDate(year: 1950, month: 1, day: 2),
      firmCashAtStartCents: 1000000,
      holdingsValueAtStartCents: 0,
      pendingChangeover: const EraPending(
        closedEraIndex: 3,
        boundaryOn: GameDate(year: 1963, month: 1, day: 2),
      ),
    );
    // Both German records stand open at their December 1962
    // marks (Mockup 36's closing feed).
    session.ventures = VentureBookState(
      openedOn: opened,
      holdings: <VentureHolding>[
        VentureHolding(
          recordID: 'german-municipal-loan',
          committedCents: 500000,
          paidCents: 500000,
          valueCents: 375000,
          stagesLanded: 7,
          acceptedOn: const GameDate(year: 1927, month: 8, day: 8),
          settled: false,
        ),
        VentureHolding(
          recordID: 'young-loan',
          committedCents: 500000,
          paidCents: 500000,
          valueCents: 425000,
          stagesLanded: 6,
          acceptedOn: const GameDate(year: 1930, month: 6, day: 2),
          settled: false,
        ),
      ],
    );
    await tester.pumpWidget(
      MaterialApp(home: EraChangeoverPage(session: session)),
    );
    await _settleUntilLong(
      tester,
      () => find.text('The New Machine Down the Hall').evaluate().isNotEmpty,
    );
    // Era 3's card closes in Decision 115's words, its feed
    // beneath it carrying both holdings open.
    expect(find.text('Era 3 \u2014 The Report Card Closes'), findsOneWidget);
    expect(find.text('Carried from the Venture Ledger'), findsOneWidget);
    expect(find.text('Carried Open'), findsWidgets);
    // The turn: the retirement handover first, the
    // Television Studio departure under its Era 4 heading.
    expect(find.text('A Farewell to the Head Broker'), findsOneWidget);
    expect(find.text('The New Machine Down the Hall'), findsOneWidget);
    // Decision 121: the move stands as its own beat between
    // the handover and the opening.
    expect(find.text('The Move to the New Building'), findsOneWidget);
    // Era 4 opens in Decision 124's words.
    expect(find.textContaining('Era 4 Opens'), findsWidgets);
    expect(
      find.text('The Go-Go Years and the Oil Shock, 1963 to 1974'),
      findsOneWidget,
    );
    expect(find.textContaining('Shooting the Moon'), findsOneWidget);
    // The feed froze whole.
    final EraReport report = computeEraReport(session: session);
    expect(report.ventureFeed.length, 2);
    expect(report.ventureFeedCommittedCents, 1000000);
    expect(report.ventureFeedValueCents, 800000);
    expect(report.ventureFeedSettledInCashCents, 13500);
  });

  testWidgets('The Era 4 changeover stands with the head '
      'broker carrying on', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1440, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final Directory documents = _tempSaveFolder(tester);
    final MarketDataPack pack = const PackLoader().loadFromJsonString(
      File('assets/packs/starter-1926-h1.json').readAsStringSync(),
    );
    final SaveServices services = SaveServices.inDirectory(documents);
    final GameEngine engine = _engineStandingAt(
      pack,
      date: const GameDate(year: 1963, month: 1, day: 2),
      headBroker: _eraBroker(ageYears: 28),
      assistant: _eraAssistant(),
    );
    const GameDate opened = GameDate(year: 1926, month: 1, day: 2);
    final FirmSession session = FirmSession(
      engine: engine,
      firmName: 'Test and Co.',
      firmID: 'firm-era4-changeover-carryon',
      services: services,
    );
    session.clientBook = ClientBookState(
      openedOn: opened,
      difficulty: 'standard',
      clients: <ClientAccountState>[],
      pooled: PooledBookState(
        clientCount: 20,
        combinedFundsCents: 600000,
        standing: 60,
      ),
    );
    session.messageTray = seedMessageTray(openedOn: opened);
    session.house = seedHouseState(
      openedOn: opened,
      headBrokerName: 'Elias Chen',
    );
    session.bankruptcy = BankruptcyState();
    session.circle = seedInnerCircle(openedOn: opened);
    session.era = EraState(
      eraIndex: 3,
      eraStartedOn: const GameDate(year: 1950, month: 1, day: 2),
      firmCashAtStartCents: 1000000,
      holdingsValueAtStartCents: 0,
      pendingChangeover: const EraPending(
        closedEraIndex: 3,
        boundaryOn: GameDate(year: 1963, month: 1, day: 2),
      ),
    );
    session.ventures = VentureBookState(
      openedOn: opened,
      holdings: <VentureHolding>[],
    );
    await tester.pumpWidget(
      MaterialApp(home: EraChangeoverPage(session: session)),
    );
    await _settleUntilLong(
      tester,
      () => find.text('The New Machine Down the Hall').evaluate().isNotEmpty,
    );
    expect(find.text('The Head Broker Carries On'), findsOneWidget);
    expect(find.text('A Farewell to the Head Broker'), findsNothing);
    expect(find.text('The Move to the New Building'), findsOneWidget);
    expect(find.textContaining('Era 4 Opens'), findsWidgets);
  });

  // ----------------------------------------------------------
  // The Era 5 transition build (Dec 14, 2026): Decisions
  // 129–135 — the wage cap rekeyed, the Rock Band, the Era 5
  // vocabulary, the screen waiting a third era, May Day's
  // negotiated rates, Rule 15c3-1, SIPC's two amendments,
  // and the instruments entire.
  // ----------------------------------------------------------

  test('Era 5 stands in its own vocabulary over the settled '
      'thresholds', () {
    final ReportCardVocabulary vocabulary = reportCardVocabularyForEra(5);
    expect(vocabulary.firm.strong, 'Riding the Bull');
    expect(vocabulary.firm.middle, 'Holding the Line');
    expect(vocabulary.firm.weak, 'Caught by the Bear');
    expect(vocabulary.clientBook.strong, 'Line Around the Block');
    expect(vocabulary.clientBook.middle, 'A Steady Line');
    expect(vocabulary.clientBook.weak, 'A Short Line');
    expect(vocabulary.innerCircle.strong, 'Close Counsel');
    expect(vocabulary.innerCircle.middle, 'Kept in Touch');
    expect(vocabulary.innerCircle.weak, 'Lost the Number');
    expect(vocabulary.house.strong, 'Every Desk Full');
    expect(vocabulary.house.middle, 'One Desk Empty');
    expect(vocabulary.house.weak, 'One Desk Only');
    expect(vocabulary.dynasty.strong, 'Open for Business');
    expect(vocabulary.dynasty.middle, 'Closed Once');
    expect(vocabulary.dynasty.weak, 'Closed More Than Once');
    // Era 4's set stands untouched beside it.
    expect(reportCardVocabularyForEra(4).firm.strong, 'Shooting the Moon');
    // Decision 130's title keying.
    expect(assistantRoleTitle(forYear: 1975), 'Research Analyst');
    expect(assistantRoleTitle(forYear: 1979), 'Research Analyst');
    expect(assistantRoleTitle(forYear: 1980), 'Senior Research Analyst');
    expect(assistantRoleTitle(forYear: 1983), 'Senior Research Analyst');
    expect(
      assistantRoleTitle(forYear: 1984),
      'Senior Research Analyst and Computer Coordinator',
    );
    expect(
      assistantRoleTitle(forYear: 1987),
      'Senior Research Analyst and Computer Coordinator',
    );
    expect(
      assistantRoleTitle(forYear: 1988),
      'Senior Research Analyst and Computer Coordinator',
    );
    // The Rock Band's heading and passages stand authored.
    expect(changeoverDepartureHeading(4), 'The Band Needs a Keyboard Player');
    expect(changeoverDeparturePassage(4), kEra5DeparturePassage);
    expect(changeoverArrivalPassage(4), kEra5ArrivalPassage);
    expect(
      kEra5DeparturePassage.first,
      contains('lost its keyboard player to a wedding in Ohio'),
    );
  });

  test('The Era 5 catalog stands as researched', () {
    expect(kEra5VentureCatalog.length, 27);
    expect(kVentureCatalog.length, 240);
    for (final VentureRecord record in kEra5VentureCatalog) {
      for (int i = 1; i < record.stages.length; i++) {
        expect(
          record.stages[i].date >= record.stages[i - 1].date,
          isTrue,
          reason: record.id,
        );
      }
    }
    expect(ventureEraBand('1975-1979').length, 6);
    expect(ventureEraBand('1980-1982').length, 9);
    expect(ventureEraBand('1983-1984').length, 4);
    expect(ventureEraBand('1985-1987').length, 8);
    // The municipal loan takes NO stage in the era and
    // stands open at $3,750, not closed.
    final VentureRecord german = ventureRecordFor('german-municipal-loan')!;
    expect(german.stages.length, 8);
    expect(
      german.stages.any(
        (VentureStage stage) => stage.kind == VentureStageKind.finalOutcome,
      ),
      isFalse,
    );
    // The Young Loan takes its two 1980 stages, both interim
    // marks at the carried $4,250, no cash booked at the
    // maturity (the catalog's U-10), and stands NOT closed —
    // its last stage remains the 2010 tail, standing since
    // the Era 8 build as the last payment in interim form
    // (Decision 166).
    final VentureRecord young = ventureRecordFor('young-loan')!;
    expect(young.stages.length, 21);
    final VentureStage tribunal = young.stages[6];
    expect(tribunal.date, const GameDate(year: 1980, month: 5, day: 16));
    expect(tribunal.kind, VentureStageKind.interimMark);
    expect(tribunal.valueAfterCents, 425000);
    expect(tribunal.feeCents, 0);
    final VentureStage maturity = young.stages[7];
    expect(maturity.date, const GameDate(year: 1980, month: 6, day: 15));
    expect(maturity.kind, VentureStageKind.interimMark);
    expect(maturity.valueAfterCents, 425000);
    expect(maturity.feeCents, 0);
    expect(young.stages[19].kind, VentureStageKind.interimMark);
    expect(
      young.stages[19].date,
      const GameDate(year: 2010, month: 10, day: 3),
    );
    expect(
      young.stages.any(
        (VentureStage stage) => stage.kind == VentureStageKind.finalOutcome,
      ),
      isFalse,
    );
  });

  test('The Era 5 deck carries its markings as data', () {
    final NewsDeck deck = parseNewsDeck(
      File('assets/news/news-deck-era5.json').readAsStringSync(),
    );
    expect(deck.items.length, 57);
    expect(deck.items.where((NewsItem item) => item.isAnnouncement).length, 10);
    expect(
      deck.items
          .where(
            (NewsItem item) =>
                item.marking != null && item.marking!.contains('Conditional'),
          )
          .length,
      1,
    );
    final List<NewsItem> bigDays = deck.items
        .where((NewsItem item) => item.isBigEventDay)
        .toList();
    expect(bigDays.length, 2);
    expect(
      bigDays.map((NewsItem item) => item.date),
      containsAll(<GameDate>[
        const GameDate(year: 1979, month: 10, day: 6),
        const GameDate(year: 1987, month: 10, day: 19),
      ]),
    );
    for (final NewsItem item in deck.items) {
      expect(item.date.year, inInclusiveRange(1975, 1987));
    }
  });

  test('The room turns to the eighties dress in 1980 and '
      'stands in the new building entire', () {
    expect(
      seventiesDressStanding(const GameDate(year: 1979, month: 12, day: 31)),
      isTrue,
    );
    expect(
      seventiesDressStanding(const GameDate(year: 1980, month: 1, day: 1)),
      isFalse,
    );
    expect(
      eightiesDressStanding(const GameDate(year: 1979, month: 12, day: 31)),
      isFalse,
    );
    expect(
      eightiesDressStanding(const GameDate(year: 1980, month: 1, day: 1)),
      isTrue,
    );
    expect(
      newBuildingStanding(const GameDate(year: 1987, month: 12, day: 31)),
      isTrue,
    );
  });

  test('The wage cap keys at October 1, 1979 and the '
      'capital test at September 1, 1975', () {
    // Decision 129: $600 through September 30, 1979,
    // $2,000 from October 1, 1979; the citation, the rank,
    // and the window's words key with it.
    expect(
      bankruptcyWagePriorityCapCents(
        const GameDate(year: 1979, month: 9, day: 30),
      ),
      60000,
    );
    expect(
      bankruptcyWagePriorityCapCents(
        const GameDate(year: 1979, month: 10, day: 1),
      ),
      200000,
    );
    expect(
      bankruptcyWagePriorityCitation(
        const GameDate(year: 1979, month: 9, day: 30),
      ),
      'Section 64(a)(2)',
    );
    expect(
      bankruptcyWagePriorityCitation(
        const GameDate(year: 1979, month: 10, day: 1),
      ),
      'Section 507(a)(3)',
    );
    expect(
      bankruptcyWagePriorityRank(const GameDate(year: 1979, month: 10, day: 1)),
      'third',
    );
    expect(
      bankruptcyWagePriorityWindowWords(
        const GameDate(year: 1979, month: 10, day: 1),
      ),
      'last ninety days',
    );
    // Decision 134: the ceiling, the floor, and the rule's
    // name key at September 1, 1975.
    expect(
      capitalTestMaxIndebtednessPercent(
        const GameDate(year: 1975, month: 8, day: 31),
        firstYearOfBusiness: false,
      ),
      2000,
    );
    expect(
      capitalTestMaxIndebtednessPercent(
        const GameDate(year: 1975, month: 9, day: 1),
        firstYearOfBusiness: false,
      ),
      1500,
    );
    expect(
      capitalTestMaxIndebtednessPercent(
        const GameDate(year: 1975, month: 9, day: 1),
        firstYearOfBusiness: true,
      ),
      800,
    );
    expect(
      capitalTestNetCapitalFloorCents(
        const GameDate(year: 1975, month: 9, day: 1),
      ),
      2500000,
    );
    expect(
      capitalTestRuleName(const GameDate(year: 1975, month: 9, day: 1)),
      'Rule 15c3-1',
    );
    expect(
      capitalTestRuleName(const GameDate(year: 1975, month: 8, day: 31)),
      'Rule X-15C3-1',
    );
    // The alternative standard: the greater of $100,000 or
    // the standing percentage, 4 percent to May 1, 1982 and
    // 2 percent from it.
    expect(
      alternativeStandardRequiredCents(
        const GameDate(year: 1980, month: 1, day: 1),
        aggregateIndebtednessCents: 100000000,
      ),
      10000000,
    );
    expect(
      alternativeStandardRequiredCents(
        const GameDate(year: 1980, month: 1, day: 1),
        aggregateIndebtednessCents: 1000000000,
      ),
      40000000,
    );
    expect(
      alternativeStandardRequiredCents(
        const GameDate(year: 1982, month: 5, day: 1),
        aggregateIndebtednessCents: 1000000000,
      ),
      20000000,
    );
    // SIPC's figures key at their two amendment mornings,
    // named at full enacted strength, no figure moving.
    expect(
      bankruptcySipcSentence(const GameDate(year: 1978, month: 5, day: 20)),
      contains('\$50,000'),
    );
    expect(
      bankruptcySipcSentence(const GameDate(year: 1978, month: 5, day: 21)),
      contains('\$100,000'),
    );
    expect(
      bankruptcySipcSentence(const GameDate(year: 1978, month: 5, day: 21)),
      contains('\$40,000'),
    );
    expect(
      bankruptcySipcSentence(const GameDate(year: 1980, month: 10, day: 10)),
      contains('\$500,000'),
    );
    expect(
      bankruptcySipcSentence(const GameDate(year: 1980, month: 10, day: 10)),
      contains('\$100,000'),
    );
  });

  test('May Day: the fixed form stands entire through '
      'April 30, 1975 and the rate reads from May 1', () {
    final HouseState house = HouseState(
      openedOn: const GameDate(year: 1975, month: 1, day: 1),
      lastSettledOn: const GameDate(year: 1975, month: 1, day: 1),
      brokers: <StaffBroker>[],
      commissionRatePercent: 60,
    );
    final PriceEighths price = PriceEighths(160);
    final int scheduledBefore = CommissionSchedule.nyseFixed.commissionCentsOn(
      const GameDate(year: 1975, month: 4, day: 30),
      priceEighths: price,
      shares: 100,
    );
    expect(
      houseCommissionCentsOn(
        schedule: CommissionSchedule.nyseFixed,
        house: house,
        date: const GameDate(year: 1975, month: 4, day: 30),
        priceEighths: price,
        shares: 100,
      ),
      scheduledBefore,
    );
    final int scheduledAfter = CommissionSchedule.nyseFixed.commissionCentsOn(
      const GameDate(year: 1975, month: 5, day: 1),
      priceEighths: price,
      shares: 100,
    );
    expect(
      houseCommissionCentsOn(
        schedule: CommissionSchedule.nyseFixed,
        house: house,
        date: const GameDate(year: 1975, month: 5, day: 1),
        priceEighths: price,
        shares: 100,
      ),
      (scheduledAfter * 60 + 50) ~/ 100,
    );
    expect(
      negotiatedRatesStanding(const GameDate(year: 1975, month: 4, day: 30)),
      isFalse,
    );
    expect(
      negotiatedRatesStanding(const GameDate(year: 1975, month: 5, day: 1)),
      isTrue,
    );
  });

  test('The Era 5 instruments stand in the record\u2019s form', () {
    // Puts stand in the record from June 3, 1977, and no
    // name carries them: the pilot's names stand withheld.
    expect(
      optionsPutsStanding(const GameDate(year: 1977, month: 6, day: 2)),
      isFalse,
    );
    expect(
      optionsPutsStanding(const GameDate(year: 1977, month: 6, day: 3)),
      isTrue,
    );
    // The put premium prices by the same form in its put
    // reading: an at-the-money put carries time value; a
    // deep in-the-money put carries at least its intrinsic.
    final int atmPut = optionsPutPremiumCentsPerShare(
      spotDollars: 50,
      strikeCents: 5000,
      on: const GameDate(year: 1977, month: 6, day: 3),
      expiryMonth: const GameDate(year: 1977, month: 10, day: 1),
    );
    expect(atmPut, greaterThan(0));
    final int deepPut = optionsPutPremiumCentsPerShare(
      spotDollars: 20,
      strikeCents: 5000,
      on: const GameDate(year: 1977, month: 6, day: 3),
      expiryMonth: const GameDate(year: 1977, month: 10, day: 1),
    );
    expect(deepPut, greaterThanOrEqualTo(3000));
    // The uniform margin from January 1, 1977: 30 percent
    // of the market value, adjusted in the rule's mirror
    // terms, floored at $250 and capped at the market value
    // for a call.
    expect(
      optionsWriterMarginCents(
        spotCentsPerShare: 5000,
        strikeCents: 5000,
        isPut: false,
        on: const GameDate(year: 1976, month: 12, day: 31),
      ),
      150000,
    );
    expect(
      optionsWriterMarginCents(
        spotCentsPerShare: 5000,
        strikeCents: 5000,
        isPut: false,
        on: const GameDate(year: 1977, month: 1, day: 1),
      ),
      150000,
    );
    // An out-of-the-money call: the excess reduces the
    // margin — 30 percent of $50 less $10 a share.
    expect(
      optionsWriterMarginCents(
        spotCentsPerShare: 5000,
        strikeCents: 6000,
        isPut: false,
        on: const GameDate(year: 1977, month: 1, day: 1),
      ),
      50000,
    );
    // A deep out-of-the-money put reads the floor.
    expect(
      optionsWriterMarginCents(
        spotCentsPerShare: 5000,
        strikeCents: 1000,
        isPut: true,
        on: const GameDate(year: 1977, month: 6, day: 3),
      ),
      kOptionsUniformMarginFloorCents,
    );
    // Three cycles as the 1978 standing: before it, every
    // name stands on the January cycle; from it, a name's
    // cycle is its own, and the strike band's middle runs
    // to 200.
    expect(
      optionsExpiriesOn(
        const GameDate(year: 1977, month: 6, day: 3),
        companyKey: 'some-company',
      ).every((GameDate m) => optionsIsCycleMonth(m.month)),
      isTrue,
    );
    expect(
      optionsStrikeIntervalDollars(
        150,
        on: const GameDate(year: 1977, month: 12, day: 31),
      ),
      20,
    );
    expect(
      optionsStrikeIntervalDollars(
        150,
        on: const GameDate(year: 1978, month: 1, day: 1),
      ),
      10,
    );
    expect(
      optionsStrikeIntervalDollars(
        250,
        on: const GameDate(year: 1978, month: 1, day: 1),
      ),
      20,
    );
    // The desk's help restates at its dates: the lapse
    // sentence stands in Era 4's form and not in Era 5's.
    expect(
      optionsDeskHelp(const GameDate(year: 1974, month: 6, day: 1)),
      kOptionsDeskHelp,
    );
    expect(
      optionsDeskHelp(const GameDate(year: 1975, month: 6, day: 1)),
      contains('The Options Clearing Corporation'),
    );
    expect(
      optionsDeskHelp(const GameDate(year: 1977, month: 6, day: 3)),
      contains('stands exercised at its expiry'),
    );
  });

  test('Exercise by Exception settles a held contract at '
      'its Era 5 expiry, and lapses it in Era 4', () {
    // A priced fixture: one name standing at $20 on the
    // fund's first morning and $22 into the fall of 1976
    // and 1977, so a $10 call stands in the money by $10 —
    // beyond the exception's threshold — at both expiries.
    final MarketDataPack pack = MarketDataPack(
      packID: 'era5-options-fixture',
      packVersion: 1,
      companies: <Company>[
        Company(
          id: 'fixture-steel',
          name: 'Fixture Steel',
          eraAbbreviation: 'FXS',
          eraAbbreviationVerification: VerificationStatus.placeholder,
          modernSymbol: null,
          modernSymbolVerification: VerificationStatus.placeholder,
          industry: 'Testing',
          listingDate: const GameDate(year: 1926, month: 1, day: 1),
          delisting: null,
          note: 'Test fixture.',
        ),
      ],
      series: <PriceSeries>[
        PriceSeries(
          companyID: 'fixture-steel',
          points: <PricePoint>[
            const PricePoint(
              date: GameDate(year: 1976, month: 8, day: 31),
              closeEighths: PriceEighths(160),
              verification: VerificationStatus.placeholder,
            ),
            const PricePoint(
              date: GameDate(year: 1976, month: 10, day: 1),
              closeEighths: PriceEighths(176),
              verification: VerificationStatus.placeholder,
            ),
            const PricePoint(
              date: GameDate(year: 1977, month: 10, day: 3),
              closeEighths: PriceEighths(176),
              verification: VerificationStatus.placeholder,
            ),
          ],
        ),
      ],
      events: const <MarketEvent>[],
      dataStatus: VerificationStatus.placeholder,
    );

    OptionsPosition heldCall(GameDate expiry) {
      return OptionsPosition(
        companyID: 'fixture-steel',
        strikeCents: 1000,
        expiryYear: expiry.year,
        expiryMonth: expiry.month,
        side: OptionsSide.longCall,
        contracts: 1,
        premiumCents: 5000,
        openedOn: const GameDate(year: 1976, month: 1, day: 5),
      );
    }

    // Era 4's form: an in-the-money call at a 1976 expiry
    // lapses unexercised.
    final GameEngine engine76 = _foundingEngine(pack);
    engine76.clock.moveTo(const GameDate(year: 1976, month: 11, day: 1));
    final List<OptionsPosition> book76 = <OptionsPosition>[
      heldCall(const GameDate(year: 1976, month: 10, day: 1)),
    ];
    final List<String> endings76 = optionsSettleExpired(
      engine: engine76,
      positions: book76,
      today: const GameDate(year: 1976, month: 11, day: 1),
    );
    expect(book76, isEmpty);
    expect(endings76.single, contains('lapsed unexercised'));
    expect(engine76.firmPortfolio.sharesOf('fixture-steel'), 0);
    // Era 5's form: the same contract at a 1977 expiry
    // stands exercised by exception.
    final GameEngine engine77 = _foundingEngine(pack);
    engine77.clock.moveTo(const GameDate(year: 1977, month: 11, day: 1));
    final List<OptionsPosition> book77 = <OptionsPosition>[
      heldCall(const GameDate(year: 1977, month: 10, day: 1)),
    ];
    final List<String> endings77 = optionsSettleExpired(
      engine: engine77,
      positions: book77,
      today: const GameDate(year: 1977, month: 11, day: 1),
    );
    expect(book77, isEmpty);
    expect(endings77.single, contains('exercised by exception'));
    expect(engine77.firmPortfolio.sharesOf('fixture-steel'), 100);
    // The contrary instruction holds the exception back.
    final GameEngine engineOff = _foundingEngine(pack);
    engineOff.clock.moveTo(const GameDate(year: 1977, month: 11, day: 1));
    final OptionsPosition instructed = heldCall(
      const GameDate(year: 1977, month: 10, day: 1),
    )..exerciseByExceptionOff = true;
    final List<OptionsPosition> bookOff = <OptionsPosition>[instructed];
    final List<String> endingsOff = optionsSettleExpired(
      engine: engineOff,
      positions: bookOff,
      today: const GameDate(year: 1977, month: 11, day: 1),
    );
    expect(endingsOff.single, contains('lapsed unexercised'));
    expect(engineOff.firmPortfolio.sharesOf('fixture-steel'), 0);
  });

  test('The index fund stands in its two seasons', () {
    expect(
      indexFundStanding(const GameDate(year: 1976, month: 8, day: 30)),
      isFalse,
    );
    expect(
      indexFundStanding(const GameDate(year: 1976, month: 8, day: 31)),
      isTrue,
    );
    expect(
      indexFundWindowOpen(const GameDate(year: 1976, month: 12, day: 31)),
      isTrue,
    );
    expect(
      indexFundWindowOpen(const GameDate(year: 1977, month: 2, day: 1)),
      isFalse,
    );
    // A placement inside the window lands in the client's
    // account, the load standing as the firm's revenue.
    final MarketDataPack pack = MarketDataPack(
      packID: 'era5-fund-fixture',
      packVersion: 1,
      companies: <Company>[
        Company(
          id: 'fixture-steel',
          name: 'Fixture Steel',
          eraAbbreviation: 'FXS',
          eraAbbreviationVerification: VerificationStatus.placeholder,
          modernSymbol: null,
          modernSymbolVerification: VerificationStatus.placeholder,
          industry: 'Testing',
          listingDate: const GameDate(year: 1926, month: 1, day: 1),
          delisting: null,
          note: 'Test fixture.',
        ),
      ],
      series: <PriceSeries>[
        PriceSeries(
          companyID: 'fixture-steel',
          points: <PricePoint>[
            const PricePoint(
              date: GameDate(year: 1976, month: 8, day: 31),
              closeEighths: PriceEighths(160),
              verification: VerificationStatus.placeholder,
            ),
            const PricePoint(
              date: GameDate(year: 1976, month: 10, day: 1),
              closeEighths: PriceEighths(176),
              verification: VerificationStatus.placeholder,
            ),
          ],
        ),
      ],
      events: const <MarketEvent>[],
      dataStatus: VerificationStatus.placeholder,
    );
    final GameEngine engine = _foundingEngine(pack);
    engine.clock.moveTo(const GameDate(year: 1976, month: 10, day: 1));
    final int firmCashBefore = engine.firmPortfolio.cashCents;
    final ClientAccountState account = ClientAccountState(
      clientID: 'clara-bowtie',
      joinedOn: const GameDate(year: 1926, month: 1, day: 2),
      standing: 60,
      cashCents: 500000,
    );
    final ClientBookState book = ClientBookState(
      openedOn: const GameDate(year: 1926, month: 1, day: 2),
      difficulty: 'standard',
      clients: <ClientAccountState>[account],
      pooled: PooledBookState(
        clientCount: 20,
        combinedFundsCents: 600000,
        standing: 60,
      ),
    );
    final IndexFundPlacementResult placed = placeClientInIndexFund(
      engine: engine,
      book: book,
      account: account,
      person: null,
      amountCents: 100000,
      today: const GameDate(year: 1976, month: 10, day: 1),
    );
    expect(placed.done, isTrue);
    expect(account.cashCents, 400000);
    expect(account.indexFund.isEmpty, isFalse);
    expect(account.indexFund.costCents, 100000);
    expect(engine.firmPortfolio.cashCents, firmCashBefore + 5000);
    // After the turn the window refuses.
    final IndexFundPlacementResult refused = placeClientInIndexFund(
      engine: engine,
      book: book,
      account: account,
      person: null,
      amountCents: 100000,
      today: const GameDate(year: 1977, month: 3, day: 1),
    );
    expect(refused.done, isFalse);
  });

  testWidgets('The merged rosters carry Era 5 people', (
    WidgetTester tester,
  ) async {
    final ClientRoster book = (await tester.runAsync(
      () => loadClientRoster(),
    ))!;
    expect(book.people.length, 52);
    final CircleRoster circle = (await tester.runAsync(
      () => loadCircleRoster(),
    ))!;
    expect(circle.investors.length, 58);
    final RivalRoster rivals = (await tester.runAsync(
      () => loadRivalRoster(),
    ))!;
    expect(rivals.houses.length, 46);
    expect(rivals.forHouse('charles-schwab-company'), isNotNull);
  });

  testWidgets('The Era 5 changeover stands with the '
      'retirement handover', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1440, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final Directory documents = _tempSaveFolder(tester);
    final MarketDataPack pack = const PackLoader().loadFromJsonString(
      File('assets/packs/starter-1926-h1.json').readAsStringSync(),
    );
    final SaveServices services = SaveServices.inDirectory(documents);
    final GameEngine engine = _engineStandingAt(
      pack,
      date: const GameDate(year: 1975, month: 1, day: 2),
      headBroker: _eraBroker(ageYears: 66),
      assistant: _eraAssistant(),
    );
    const GameDate opened = GameDate(year: 1926, month: 1, day: 2);
    final FirmSession session = FirmSession(
      engine: engine,
      firmName: 'Test and Co.',
      firmID: 'firm-era5-changeover-retire',
      services: services,
    );
    session.clientBook = ClientBookState(
      openedOn: opened,
      difficulty: 'standard',
      clients: <ClientAccountState>[],
      pooled: PooledBookState(
        clientCount: 20,
        combinedFundsCents: 600000,
        standing: 60,
      ),
    );
    session.messageTray = seedMessageTray(openedOn: opened);
    session.house = seedHouseState(
      openedOn: opened,
      headBrokerName: 'Elias Chen',
    );
    session.bankruptcy = BankruptcyState();
    session.circle = seedInnerCircle(openedOn: opened);
    session.era = EraState(
      eraIndex: 4,
      eraStartedOn: const GameDate(year: 1963, month: 1, day: 2),
      firmCashAtStartCents: 1000000,
      holdingsValueAtStartCents: 0,
      pendingChangeover: const EraPending(
        closedEraIndex: 4,
        boundaryOn: GameDate(year: 1975, month: 1, day: 2),
      ),
    );
    // Both German records stand open at their December 1974
    // marks (Mockup 38's closing feed).
    session.ventures = VentureBookState(
      openedOn: opened,
      holdings: <VentureHolding>[
        VentureHolding(
          recordID: 'german-municipal-loan',
          committedCents: 500000,
          paidCents: 500000,
          valueCents: 375000,
          stagesLanded: 7,
          acceptedOn: const GameDate(year: 1927, month: 8, day: 8),
          settled: false,
        ),
        VentureHolding(
          recordID: 'young-loan',
          committedCents: 500000,
          paidCents: 500000,
          valueCents: 425000,
          stagesLanded: 6,
          acceptedOn: const GameDate(year: 1930, month: 6, day: 2),
          settled: false,
        ),
      ],
    );
    await tester.pumpWidget(
      MaterialApp(home: EraChangeoverPage(session: session)),
    );
    await _settleUntilLong(
      tester,
      () => find.text('The Band Needs a Keyboard Player').evaluate().isNotEmpty,
    );
    // Era 4's card closes in Decision 124's words, its feed
    // beneath it carrying both holdings open.
    expect(find.text('Era 4 \u2014 The Report Card Closes'), findsOneWidget);
    expect(find.text('Carried from the Venture Ledger'), findsOneWidget);
    // The turn: the retirement handover first, the Computer
    // Room assistant's departure under its Era 5 heading —
    // the Rock Band. No move beat
    // stands at this turn — Era 5 keeps Era 4's building.
    expect(find.text('A Farewell to the Head Broker'), findsOneWidget);
    expect(find.text('The Band Needs a Keyboard Player'), findsOneWidget);
    expect(find.text('The Move to the New Building'), findsNothing);
    // Era 5 opens in Decision 131's words.
    expect(find.textContaining('Era 5 Opens'), findsWidgets);
    expect(
      find.text('Discount Brokers and the 1987 Crash, 1975 to 1987'),
      findsOneWidget,
    );
    expect(find.textContaining('Riding the Bull'), findsOneWidget);
    // The feed froze whole.
    final EraReport report = computeEraReport(session: session);
    expect(report.ventureFeed.length, 2);
    expect(report.ventureFeedCommittedCents, 1000000);
    expect(report.ventureFeedValueCents, 800000);
    expect(report.ventureFeedSettledInCashCents, 13500);
  });

  testWidgets('The Era 5 changeover stands with the head '
      'broker carrying on', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1440, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final Directory documents = _tempSaveFolder(tester);
    final MarketDataPack pack = const PackLoader().loadFromJsonString(
      File('assets/packs/starter-1926-h1.json').readAsStringSync(),
    );
    final SaveServices services = SaveServices.inDirectory(documents);
    final GameEngine engine = _engineStandingAt(
      pack,
      date: const GameDate(year: 1975, month: 1, day: 2),
      headBroker: _eraBroker(ageYears: 16),
      assistant: _eraAssistant(),
    );
    const GameDate opened = GameDate(year: 1926, month: 1, day: 2);
    final FirmSession session = FirmSession(
      engine: engine,
      firmName: 'Test and Co.',
      firmID: 'firm-era5-changeover-carryon',
      services: services,
    );
    session.clientBook = ClientBookState(
      openedOn: opened,
      difficulty: 'standard',
      clients: <ClientAccountState>[],
      pooled: PooledBookState(
        clientCount: 20,
        combinedFundsCents: 600000,
        standing: 60,
      ),
    );
    session.messageTray = seedMessageTray(openedOn: opened);
    session.house = seedHouseState(
      openedOn: opened,
      headBrokerName: 'Elias Chen',
    );
    session.bankruptcy = BankruptcyState();
    session.circle = seedInnerCircle(openedOn: opened);
    session.era = EraState(
      eraIndex: 4,
      eraStartedOn: const GameDate(year: 1963, month: 1, day: 2),
      firmCashAtStartCents: 1000000,
      holdingsValueAtStartCents: 0,
      pendingChangeover: const EraPending(
        closedEraIndex: 4,
        boundaryOn: GameDate(year: 1975, month: 1, day: 2),
      ),
    );
    session.ventures = VentureBookState(
      openedOn: opened,
      holdings: <VentureHolding>[],
    );
    await tester.pumpWidget(
      MaterialApp(home: EraChangeoverPage(session: session)),
    );
    await _settleUntilLong(
      tester,
      () => find.text('The Band Needs a Keyboard Player').evaluate().isNotEmpty,
    );
    expect(find.text('The Head Broker Carries On'), findsOneWidget);
    expect(find.text('A Farewell to the Head Broker'), findsNothing);
    expect(find.textContaining('Era 5 Opens'), findsWidgets);
  });

  // ----------------------------------------------------------
  // The Era 6 transition build (Dec 16, 2026): Decisions
  // 139–147 — the Astronaut Trainee, the Era 6 vocabulary,
  // the desk workstation, the wage cap's two keyings, the
  // capital floor's phase-in, index options entire from
  // 1983, the exchange-traded funds, the wire, and the
  // retirement account's completed form.
  // ----------------------------------------------------------

  test('Era 6 stands in its own vocabulary over the settled '
      'thresholds', () {
    final ReportCardVocabulary vocabulary = reportCardVocabularyForEra(6);
    expect(vocabulary.firm.strong, 'Surfing the Boom');
    expect(vocabulary.firm.middle, 'Riding the Rise');
    expect(vocabulary.firm.weak, 'Wiped Out');
    expect(vocabulary.clientBook.strong, 'Hits by the Million');
    expect(vocabulary.clientBook.middle, 'A Steady Stream');
    expect(vocabulary.clientBook.weak, 'No Hits at All');
    expect(vocabulary.innerCircle.strong, 'On the Buddy List');
    expect(vocabulary.innerCircle.middle, 'In the Address Book');
    expect(vocabulary.innerCircle.weak, 'Off the List');
    expect(vocabulary.house.strong, 'Every Screen Lit');
    expect(vocabulary.house.middle, 'One Screen Dark');
    expect(vocabulary.house.weak, 'One Screen Only');
    expect(vocabulary.dynasty.strong, 'Open Around the Clock');
    expect(vocabulary.dynasty.middle, 'Closed Once');
    expect(vocabulary.dynasty.weak, 'Closed More Than Once');
    // Era 5's set stands untouched beside it.
    expect(reportCardVocabularyForEra(5).firm.strong, 'Riding the Bull');
    // Decision 139's title keying.
    expect(
      assistantRoleTitle(forYear: 1988),
      'Senior Research Analyst and Computer Coordinator',
    );
    expect(
      assistantRoleTitle(forYear: 1992),
      'Senior Research Analyst and Computer Coordinator',
    );
    expect(
      assistantRoleTitle(forYear: 1993),
      'Senior Research Analyst and Network Coordinator',
    );
    expect(
      assistantRoleTitle(forYear: 1995),
      'Senior Research Analyst and Network Coordinator',
    );
    expect(
      assistantRoleTitle(forYear: 1996),
      'Senior Research Analyst and Online Coordinator',
    );
    expect(
      assistantRoleTitle(forYear: 1999),
      'Senior Research Analyst and Online Coordinator',
    );
    expect(
      assistantRoleTitle(forYear: 2000),
      'Senior Research Analyst and Online Coordinator',
    );
    // The Astronaut Trainee's heading and passages stand
    // authored, and the arrival carries its own heading.
    expect(changeoverDepartureHeading(5), 'A Letter from Houston');
    expect(changeoverDeparturePassage(5), kEra6DeparturePassage);
    expect(changeoverArrivalPassage(5), kEra6ArrivalPassage);
    expect(changeoverArrivalHeading(5), 'The New Hand at the Screen');
    expect(changeoverArrivalHeading(4), 'The New Hand at the Desk');
    expect(
      kEra6DeparturePassage.first,
      contains('an envelope with a government frank'),
    );
  });

  test('The Era 6 catalog stands as researched', () {
    expect(kEra6VentureCatalog.length, 29);
    expect(kVentureCatalog.length, 240);
    for (final VentureRecord record in kEra6VentureCatalog) {
      for (int i = 1; i < record.stages.length; i++) {
        expect(
          record.stages[i].date >= record.stages[i - 1].date,
          isTrue,
          reason: record.id,
        );
      }
    }
    expect(ventureEraBand('1988-1990').length, 7);
    expect(ventureEraBand('1991-1994').length, 8);
    expect(ventureEraBand('1995-1997').length, 5);
    expect(ventureEraBand('1998-1999').length, 9);
    // The municipal loan takes NO stage in the era and
    // stands open at $3,750, not closed.
    final VentureRecord german = ventureRecordFor('german-municipal-loan')!;
    expect(german.stages.length, 8);
    expect(
      german.stages.any(
        (VentureStage stage) =>
            stage.date.year >= 1988 && stage.date.year <= 1999,
      ),
      isFalse,
    );
    expect(
      german.stages.any(
        (VentureStage stage) => stage.kind == VentureStageKind.finalOutcome,
      ),
      isFalse,
    );
    // The Young Loan takes its one stage: October 3, 1990,
    // an interim event of the tail at the carried mark, NO
    // cash booked (the catalog's U-3, on the U-10
    // precedent), its stage word standing as Mockup 42
    // draws it — and the record stands NOT closed, its
    // last stage the 2010 tail, standing since the Era 8
    // build as the last payment in interim form
    // (Decision 166).
    final VentureRecord young = ventureRecordFor('young-loan')!;
    expect(young.stages.length, 21);
    final VentureStage funding = young.stages[8];
    expect(funding.date, const GameDate(year: 1990, month: 10, day: 3));
    expect(funding.kind, VentureStageKind.interimMark);
    expect(funding.stageWord, 'Interest Funded');
    expect(funding.valueAfterCents, 425000);
    expect(funding.feeCents, 0);
    expect(young.stages[19].kind, VentureStageKind.interimMark);
    expect(
      young.stages[19].date,
      const GameDate(year: 2010, month: 10, day: 3),
    );
    expect(
      young.stages.any(
        (VentureStage stage) => stage.kind == VentureStageKind.finalOutcome,
      ),
      isFalse,
    );

    // The ledger states the stage's own word where it has
    // landed.
    final VentureHolding holding = VentureHolding(
      recordID: 'young-loan',
      committedCents: 500000,
      paidCents: 500000,
      valueCents: 425000,
      stagesLanded: 9,
      acceptedOn: const GameDate(year: 1930, month: 6, day: 2),
      settled: false,
    );
    expect(holding.stageReachedLabel, 'Interest Funded');
  });

  test('The Era 6 deck carries its markings as data', () {
    final NewsDeck deck = parseNewsDeck(
      File('assets/news/news-deck-era6.json').readAsStringSync(),
    );
    expect(deck.items.length, 57);
    expect(deck.items.where((NewsItem item) => item.isAnnouncement).length, 8);
    expect(
      deck.items
          .where(
            (NewsItem item) =>
                item.marking != null && item.marking!.contains('Conditional'),
          )
          .length,
      6,
    );
    final List<NewsItem> bigDays = deck.items
        .where((NewsItem item) => item.isBigEventDay)
        .toList();
    expect(bigDays.length, 3);
    expect(
      bigDays.map((NewsItem item) => item.date),
      containsAll(<GameDate>[
        const GameDate(year: 1989, month: 10, day: 13),
        const GameDate(year: 1997, month: 10, day: 27),
        const GameDate(year: 1998, month: 8, day: 31),
      ]),
    );
    for (final NewsItem item in deck.items) {
      expect(item.date.year, inInclusiveRange(1988, 1999));
    }
    // The newspaper's online form stands from April 29,
    // 1996, and not a morning before it.
    expect(
      newspaperFormForDate(const GameDate(year: 1996, month: 4, day: 27)),
      NewspaperForm.broadsheet,
    );
    expect(
      newspaperFormForDate(const GameDate(year: 1996, month: 4, day: 29)),
      NewspaperForm.online,
    );
  });

  test('The room turns to the nineties dress in 1990 and '
      'the Era 6 form stands from 1988', () {
    expect(
      eightiesDressStanding(const GameDate(year: 1989, month: 12, day: 31)),
      isTrue,
    );
    expect(
      eightiesDressStanding(const GameDate(year: 1990, month: 1, day: 1)),
      isFalse,
    );
    expect(
      ninetiesDressStanding(const GameDate(year: 1989, month: 12, day: 31)),
      isFalse,
    );
    expect(
      ninetiesDressStanding(const GameDate(year: 1990, month: 1, day: 1)),
      isTrue,
    );
    expect(
      era6RoomFormStanding(const GameDate(year: 1987, month: 12, day: 31)),
      isFalse,
    );
    expect(
      era6RoomFormStanding(const GameDate(year: 1988, month: 1, day: 1)),
      isTrue,
    );
  });

  test('The desk workstation stands in the catalog as '
      'ruled, and the Selectric\u2019s purchase closes', () {
    final FixtureCatalogEntry workstation = fixtureCatalogEntry(
      'desk-workstation',
    )!;
    expect(workstation.monthlyLeaseCents, 22500);
    expect(
      workstation.availableOn(const GameDate(year: 1987, month: 12, day: 31)),
      isFalse,
    );
    expect(
      workstation.availableOn(const GameDate(year: 1988, month: 1, day: 1)),
      isTrue,
    );
    // The steps stand behind their prerequisites.
    expect(
      fixtureCatalogEntry('desk-workstation-second')!.requiresFixtureID,
      'desk-workstation',
    );
    expect(
      fixtureCatalogEntry('desk-workstation-fourth')!.requiresFixtureID,
      'desk-workstation-third',
    );
    expect(kWorkstationFixtureIDs.length, 4);
    // The internet connection stands from the autumn of
    // 1995 at its documented charge.
    final FixtureCatalogEntry connection = fixtureCatalogEntry(
      'internet-connection',
    )!;
    expect(connection.monthlyLeaseCents, 1995);
    expect(
      connection.availableOn(const GameDate(year: 1995, month: 9, day: 30)),
      isFalse,
    );
    expect(
      connection.availableOn(const GameDate(year: 1995, month: 10, day: 1)),
      isTrue,
    );
    // The Selectric's purchase entry closes at the era's
    // opening; a machine already standing stands.
    final FixtureCatalogEntry selectric = fixtureCatalogEntry(
      'ibm-selectric',
    )!;
    expect(
      selectric.availableOn(const GameDate(year: 1987, month: 12, day: 31)),
      isTrue,
    );
    expect(
      selectric.availableOn(const GameDate(year: 1988, month: 1, day: 1)),
      isFalse,
    );
    // The catalog carries the back office's node (the
    // register emptied into the catalog at the tech tree,
    // Decision 227), at its set figure of 250 dollars a
    // month.
    final FixtureCatalogEntry backOffice = fixtureCatalogEntry(
      'back-office-processing',
    )!;
    expect(backOffice.registerNode, isTrue);
    expect(backOffice.monthlyLeaseCents, 25000);
  });

  test('The wage cap keys twice inside Era 6 and the '
      'capital floors phase in', () {
    // Decision 142: $2,000 through October 21, 1994, $4,000
    // from October 22, 1994, $4,300 from April 1, 1998.
    expect(
      bankruptcyWagePriorityCapCents(
        const GameDate(year: 1994, month: 10, day: 21),
      ),
      200000,
    );
    expect(
      bankruptcyWagePriorityCapCents(
        const GameDate(year: 1994, month: 10, day: 22),
      ),
      400000,
    );
    expect(
      bankruptcyWagePriorityCapCents(
        const GameDate(year: 1998, month: 3, day: 31),
      ),
      400000,
    );
    expect(
      bankruptcyWagePriorityCapCents(
        const GameDate(year: 1998, month: 4, day: 1),
      ),
      430000,
    );
    // Decision 143: the carrying house's basic floor on
    // Appendix E's road.
    expect(
      capitalTestNetCapitalFloorCents(
        const GameDate(year: 1993, month: 6, day: 30),
      ),
      2500000,
    );
    expect(
      capitalTestNetCapitalFloorCents(
        const GameDate(year: 1993, month: 7, day: 1),
      ),
      10000000,
    );
    expect(
      capitalTestNetCapitalFloorCents(
        const GameDate(year: 1994, month: 1, day: 1),
      ),
      17500000,
    );
    expect(
      capitalTestNetCapitalFloorCents(
        const GameDate(year: 1994, month: 7, day: 1),
      ),
      25000000,
    );
    // The alternative standard's floor on its own road.
    expect(
      alternativeStandardFloorCents(
        const GameDate(year: 1993, month: 1, day: 1),
      ),
      10000000,
    );
    expect(
      alternativeStandardFloorCents(
        const GameDate(year: 1993, month: 7, day: 1),
      ),
      15000000,
    );
    expect(
      alternativeStandardFloorCents(
        const GameDate(year: 1994, month: 1, day: 1),
      ),
      20000000,
    );
    expect(
      alternativeStandardFloorCents(
        const GameDate(year: 1994, month: 7, day: 1),
      ),
      25000000,
    );
    // SIPC stands unamended the whole era.
    expect(
      sipcLimitPerCustomerCents(const GameDate(year: 1995, month: 6, day: 1)),
      50000000,
    );
  });

  test('The true series reads as the Data lane shipped it', () {
    final IndexLevels levels = parseIndexLevels(
      File('assets/index/index-levels-v1.json').readAsStringSync(),
    );
    final IndexSeries sp100 = levels.series(kIndexSeriesSP100)!;
    expect(sp100.steps.length, 2260);
    expect(sp100.steps.first.date, const GameDate(year: 1983, month: 3, day: 11));
    expect(sp100.steps.first.levelHundredths, 7651);
    final IndexSeries sp500 = levels.series(kIndexSeriesSP500)!;
    expect(sp500.steps.length, 2279);
    expect(
      sp500.levelHundredthsForWeek(const GameDate(year: 1983, month: 1, day: 7)),
      14518,
    );
    // The named gaps stand named, with no step shipped.
    final IndexSeries midcap = levels.series(kIndexSeriesMidCap400)!;
    expect(midcap.steps, isEmpty);
    expect(midcap.gap, isNotNull);
    final IndexSeries nyse = levels.series(kIndexSeriesNyseComposite)!;
    expect(nyse.steps, isEmpty);
    expect(nyse.gap, isNotNull);
    // The Nasdaq-100 reaches from 1997 only: 1990 reads
    // nothing, and the Dow — the actual Dow — reads nothing
    // before its October 1997 reach.
    final IndexSeries ndx = levels.series(kIndexSeriesNasdaq100)!;
    expect(
      ndx.levelHundredthsForWeek(const GameDate(year: 1990, month: 6, day: 1)),
      isNull,
    );
    final IndexSeries dow = levels.series(kIndexSeriesDow)!;
    expect(
      dow.levelHundredthsForWeek(const GameDate(year: 1990, month: 6, day: 1)),
      isNull,
    );
    expect(
      dow.levelHundredthsForWeek(const GameDate(year: 1997, month: 10, day: 3)),
      803900,
    );
  });

  test('The index desk stands from March 11, 1983, and a '
      'silent week settles nothing', () {
    expect(indexOptionsDeskOpen(const GameDate(year: 1983, month: 3, day: 10)), isFalse);
    expect(indexOptionsDeskOpen(const GameDate(year: 1983, month: 3, day: 11)), isTrue);
    expect(indexContractStanding(kOexSpec, const GameDate(year: 1983, month: 3, day: 11)), isTrue);
    expect(indexContractStanding(kSpxSpec, const GameDate(year: 1983, month: 6, day: 30)), isFalse);
    expect(indexContractStanding(kSpxSpec, const GameDate(year: 1983, month: 7, day: 1)), isTrue);
    expect(indexLeapsStanding(const GameDate(year: 1993, month: 5, day: 5)), isFalse);
    expect(indexLeapsStanding(const GameDate(year: 1993, month: 5, day: 6)), isTrue);
    // A small standing series of the test's own: one carried
    // week, then silence. A contract expiring into the
    // silence closes with no settlement read.
    final IndexLevels levels = parseIndexLevels(
      '{"series":[{"id":"sp-100","name":"Test 100","steps":['
      '{"date":"1997-10-31","level":900.00},'
      '{"date":"1997-11-07","level":950.00}]}]}',
    );
    final MarketDataPack pack = const PackLoader().loadFromJsonString(
      File('assets/packs/starter-1926-h1.json').readAsStringSync(),
    );
    final GameEngine engine = _foundingEngine(pack);
    final List<IndexOptionsPosition> positions = <IndexOptionsPosition>[
      IndexOptionsPosition(
        contractSymbol: 'OEX',
        strikeHundredths: 90000,
        expiryYear: 1997,
        expiryMonth: 12,
        side: OptionsSide.longCall,
        contracts: 1,
        premiumCents: 50000,
        openedOn: const GameDate(year: 1997, month: 11, day: 1),
      ),
    ];
    final int cashBefore = engine.firmPortfolio.cashCents;
    final List<String> endings = indexOptionsSettleExpired(
      engine: engine,
      positions: positions,
      levels: levels,
      today: const GameDate(year: 1997, month: 12, day: 31),
    );
    expect(positions, isEmpty);
    expect(endings.single, contains('settled nothing'));
    expect(engine.firmPortfolio.cashCents, cashBefore);
  });

  test('The funds stand on their record list, priced only '
      'where a measure stands', () {
    expect(etfRecordsStanding(const GameDate(year: 1993, month: 1, day: 28)), isEmpty);
    expect(
      etfRecordsStanding(const GameDate(year: 1993, month: 1, day: 29)).single.id,
      'spy',
    );
    expect(etfRecordsStanding(const GameDate(year: 1999, month: 12, day: 31)).length, 6);
    final IndexLevels levels = parseIndexLevels(
      File('assets/index/index-levels-v1.json').readAsStringSync(),
    );
    // SPY prices at its documented tenth of the S&P 500
    // level standing for the week.
    final IndexSeries sp500 = levels.series(kIndexSeriesSP500)!;
    const GameDate week = GameDate(year: 1993, month: 2, day: 5);
    final int level = sp500.levelHundredthsForWeek(week)!;
    expect(
      etfPriceCents(record: kSpyRecord, levels: levels, date: week),
      level * 100 ~/ 1000,
    );
    // MDY stands named and dated, its measure a named gap:
    // unpriced at every date.
    expect(
      etfPriceCents(
        record: kMdyRecord,
        levels: levels,
        date: const GameDate(year: 1996, month: 6, day: 1),
      ),
      isNull,
    );
    // QQQ stands named from March 10, 1999, priced from the
    // Nasdaq-100 series where the series carries the week.
    expect(kQqqRecord.standingOn(const GameDate(year: 1999, month: 3, day: 9)), isFalse);
    expect(kQqqRecord.standingOn(const GameDate(year: 1999, month: 3, day: 10)), isTrue);
  });

  test('The wire and the retirement segment stand as ruled', () {
    expect(wireStanding(const GameDate(year: 1996, month: 1, day: 31)), isFalse);
    expect(wireStanding(const GameDate(year: 1996, month: 2, day: 1)), isTrue);
    expect(kWireTradeChargeCents, 1495);
    expect(pooledWireSharePercent(const GameDate(year: 1995, month: 6, day: 1)), 0);
    expect(pooledWireSharePercent(const GameDate(year: 1999, month: 6, day: 1)), 28);
    expect(retirementSegmentStanding(const GameDate(year: 1987, month: 12, day: 31)), isFalse);
    expect(retirementSegmentStanding(const GameDate(year: 1988, month: 1, day: 1)), isTrue);
    expect(
      retirementSegmentLine(const GameDate(year: 1997, month: 6, day: 1)),
      isNot(contains('Roth')),
    );
    expect(
      retirementSegmentLine(const GameDate(year: 1998, month: 1, day: 1)),
      contains('Roth'),
    );
    expect(
      retirementSegmentLine(const GameDate(year: 1991, month: 6, day: 1)),
      isNot(contains('risen since')),
    );
    expect(
      retirementSegmentLine(const GameDate(year: 1992, month: 1, day: 1)),
      contains('risen since'),
    );
  });

  testWidgets('The merged rosters carry Era 6 people', (
    WidgetTester tester,
  ) async {
    final ClientRoster book = (await tester.runAsync(
      () => loadClientRoster(),
    ))!;
    expect(book.people.length, 52);
    expect(book.forClient('michael-del'), isNotNull);
    expect(book.forClient('bill-gaites'), isNotNull);
    expect(book.forClient('jeff-bezzos'), isNotNull);
    expect(book.forClient('tiger-woodes'), isNotNull);
    expect(book.forClient('joanne-rowlinge'), isNotNull);
    final CircleRoster circle = (await tester.runAsync(
      () => loadCircleRoster(),
    ))!;
    expect(circle.investors.length, 58);
    final RivalRoster rivals = (await tester.runAsync(
      () => loadRivalRoster(),
    ))!;
    expect(rivals.houses.length, 46);
    expect(rivals.forHouse('etrade-securities'), isNotNull);
    expect(rivals.forHouse('franklin-templeton'), isNotNull);
  });

  testWidgets('The Era 6 room stands in the inherited '
      'building in its own form', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final Directory documents = _tempSaveFolder(tester);
    final MarketDataPack pack = const PackLoader().loadFromJsonString(
      File('assets/packs/starter-1926-h1.json').readAsStringSync(),
    );
    final SaveServices services = SaveServices.inDirectory(documents);
    const GameDate opened = GameDate(year: 1926, month: 1, day: 2);
    final GameEngine engine = _engineStandingAt(
      pack,
      date: const GameDate(year: 1995, month: 6, day: 1),
      headBroker: _eraBroker(ageYears: 40),
      assistant: _eraAssistant(),
    );
    final FirmSession session = FirmSession(
      engine: engine,
      firmName: 'Test and Co.',
      firmID: 'firm-era6-room',
      services: services,
    );
    session.clientBook = ClientBookState(
      openedOn: opened,
      difficulty: 'standard',
      clients: <ClientAccountState>[],
      pooled: PooledBookState(
        clientCount: 20,
        combinedFundsCents: 600000,
        standing: 60,
      ),
    );
    session.messageTray = seedMessageTray(openedOn: opened);
    session.house = seedHouseState(
      openedOn: opened,
      headBrokerName: 'Elias Chen',
    );
    session.house!.tickerForm = TickerForm.blackBox;
    session.house!.fixtures.add(
      const OwnedFixture(
        fixtureID: 'television-console',
        boughtOn: GameDate(year: 1951, month: 3, day: 6),
        pricePaidCents: 37500,
      ),
    );
    session.house!.fixtures.add(
      const OwnedFixture(
        fixtureID: 'desk-workstation',
        boughtOn: GameDate(year: 1988, month: 2, day: 1),
        pricePaidCents: 0,
      ),
    );
    session.bankruptcy = BankruptcyState();
    session.circle = seedInnerCircle(openedOn: opened);
    session.era = EraState(
      eraIndex: 6,
      eraStartedOn: const GameDate(year: 1988, month: 1, day: 2),
      firmCashAtStartCents: 1000000,
      holdingsValueAtStartCents: 0,
    );
    unawaited(session.open());
    await _settleUntilLong(tester, () => _readOnlySavedFirm(documents) != null);
    await tester.pumpWidget(MaterialApp(home: OfficePage(session: session)));
    await tester.pumpAndSettle();
    // The television hangs on its bracket on the great
    // wall; the black box stands at rest on its memorial
    // shelf beneath it, its working form nowhere; the one
    // workstation screen stands on the brokers' row.
    expect(
      find.byKey(const ValueKey<String>('room-television-bracket')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey<String>('room-memorial-shelf')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey<String>('room-workstation-1')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey<String>('room-workstation-2')),
      findsNothing,
    );
  });

  testWidgets('The Era 6 changeover stands with the '
      'retirement handover', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1440, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final Directory documents = _tempSaveFolder(tester);
    final MarketDataPack pack = const PackLoader().loadFromJsonString(
      File('assets/packs/starter-1926-h1.json').readAsStringSync(),
    );
    final SaveServices services = SaveServices.inDirectory(documents);
    final GameEngine engine = _engineStandingAt(
      pack,
      date: const GameDate(year: 1988, month: 1, day: 2),
      headBroker: _eraBroker(ageYears: 66),
      assistant: _eraAssistant(),
    );
    const GameDate opened = GameDate(year: 1926, month: 1, day: 2);
    final FirmSession session = FirmSession(
      engine: engine,
      firmName: 'Test and Co.',
      firmID: 'firm-era6-changeover-retire',
      services: services,
    );
    session.clientBook = ClientBookState(
      openedOn: opened,
      difficulty: 'standard',
      clients: <ClientAccountState>[],
      pooled: PooledBookState(
        clientCount: 20,
        combinedFundsCents: 600000,
        standing: 60,
      ),
    );
    session.messageTray = seedMessageTray(openedOn: opened);
    session.house = seedHouseState(
      openedOn: opened,
      headBrokerName: 'Elias Chen',
    );
    session.bankruptcy = BankruptcyState();
    session.circle = seedInnerCircle(openedOn: opened);
    session.era = EraState(
      eraIndex: 5,
      eraStartedOn: const GameDate(year: 1975, month: 1, day: 2),
      firmCashAtStartCents: 1000000,
      holdingsValueAtStartCents: 0,
      pendingChangeover: const EraPending(
        closedEraIndex: 5,
        boundaryOn: GameDate(year: 1988, month: 1, day: 2),
      ),
    );
    session.ventures = VentureBookState(
      openedOn: opened,
      holdings: <VentureHolding>[
        VentureHolding(
          recordID: 'german-municipal-loan',
          committedCents: 500000,
          paidCents: 500000,
          valueCents: 375000,
          stagesLanded: 7,
          acceptedOn: const GameDate(year: 1927, month: 8, day: 8),
          settled: false,
        ),
        VentureHolding(
          recordID: 'young-loan',
          committedCents: 500000,
          paidCents: 500000,
          valueCents: 425000,
          stagesLanded: 8,
          acceptedOn: const GameDate(year: 1930, month: 6, day: 2),
          settled: false,
        ),
      ],
    );
    await tester.pumpWidget(
      MaterialApp(home: EraChangeoverPage(session: session)),
    );
    await _settleUntilLong(
      tester,
      () => find.text('A Letter from Houston').evaluate().isNotEmpty,
    );
    expect(find.text('Era 5 \u2014 The Report Card Closes'), findsOneWidget);
    expect(find.text('Carried from the Venture Ledger'), findsOneWidget);
    expect(find.text('A Farewell to the Head Broker'), findsOneWidget);
    expect(find.text('A Letter from Houston'), findsOneWidget);
    expect(find.text('The New Hand at the Screen'), findsOneWidget);
    // No move stands at this turn — Era 6 keeps Era 4's
    // building (Decision 120).
    expect(find.text('The Move to the New Building'), findsNothing);
    expect(find.textContaining('Era 6 Opens'), findsWidgets);
    expect(
      find.text('The Internet and the Dot-Com Boom, 1988 to 1999'),
      findsOneWidget,
    );
    expect(find.textContaining('Surfing the Boom'), findsOneWidget);
    final EraReport report = computeEraReport(session: session);
    expect(report.ventureFeed.length, 2);
    expect(report.ventureFeedCommittedCents, 1000000);
    expect(report.ventureFeedValueCents, 800000);
    expect(report.ventureFeedSettledInCashCents, 13500);
  });

  testWidgets('The Era 7 changeover stands with the move '
      'beat and Era 6 closing in its own words', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final Directory documents = _tempSaveFolder(tester);
    final MarketDataPack pack = const PackLoader().loadFromJsonString(
      File('assets/packs/starter-1926-h1.json').readAsStringSync(),
    );
    final SaveServices services = SaveServices.inDirectory(documents);
    final GameEngine engine = _engineStandingAt(
      pack,
      date: const GameDate(year: 2000, month: 1, day: 2),
      headBroker: _eraBroker(ageYears: 66),
      assistant: _eraAssistant(),
    );
    const GameDate opened = GameDate(year: 1926, month: 1, day: 2);
    final FirmSession session = FirmSession(
      engine: engine,
      firmName: 'Test and Co.',
      firmID: 'firm-era7-changeover-retire',
      services: services,
    );
    session.clientBook = ClientBookState(
      openedOn: opened,
      difficulty: 'standard',
      clients: <ClientAccountState>[],
      pooled: PooledBookState(
        clientCount: 20,
        combinedFundsCents: 600000,
        standing: 60,
      ),
    );
    session.messageTray = seedMessageTray(openedOn: opened);
    session.house = seedHouseState(
      openedOn: opened,
      headBrokerName: 'Elias Chen',
    );
    session.bankruptcy = BankruptcyState();
    session.circle = seedInnerCircle(openedOn: opened);
    session.era = EraState(
      eraIndex: 6,
      eraStartedOn: const GameDate(year: 1988, month: 1, day: 2),
      firmCashAtStartCents: 1000000,
      holdingsValueAtStartCents: 0,
      pendingChangeover: const EraPending(
        closedEraIndex: 6,
        boundaryOn: GameDate(year: 2000, month: 1, day: 2),
      ),
    );
    session.ventures = VentureBookState(
      openedOn: opened,
      holdings: <VentureHolding>[
        VentureHolding(
          recordID: 'german-municipal-loan',
          committedCents: 500000,
          paidCents: 500000,
          valueCents: 375000,
          stagesLanded: 7,
          acceptedOn: const GameDate(year: 1927, month: 8, day: 8),
          settled: false,
        ),
        VentureHolding(
          recordID: 'young-loan',
          committedCents: 500000,
          paidCents: 500000,
          valueCents: 425000,
          stagesLanded: 9,
          acceptedOn: const GameDate(year: 1930, month: 6, day: 2),
          settled: false,
        ),
      ],
    );
    await tester.pumpWidget(
      MaterialApp(home: EraChangeoverPage(session: session)),
    );
    await _settleUntilLong(
      tester,
      () => find.text('The Move to the New Building').evaluate().isNotEmpty,
    );
    expect(find.text('Era 6 \u2014 The Report Card Closes'), findsOneWidget);
    expect(find.text('Carried from the Venture Ledger'), findsOneWidget);
    expect(find.text('A Farewell to the Head Broker'), findsOneWidget);
    // The move beat stands as its own section (Decision
    // 121's pattern at Decision 120's second move).
    expect(find.text('The Move to the New Building'), findsOneWidget);
    expect(find.text('A New Building'), findsOneWidget);
    // The Astronaut passage stands at the 1988 turn alone:
    // it is dated to 1987\u201388 in its own words, and the
    // build does not repeat it at the 1999 turn.
    expect(find.text('A Letter from Houston'), findsNothing);
    expect(find.textContaining('Era 7 Opens'), findsWidgets);
    // The feed froze whole, the Young Loan's stage word
    // standing in it.
    final EraReport report = computeEraReport(session: session);
    expect(report.ventureFeed.length, 2);
    expect(report.ventureFeedCommittedCents, 1000000);
    expect(report.ventureFeedValueCents, 800000);
    expect(report.ventureFeedSettledInCashCents, 13500);
  });

  // ----------------------------------------------------------
  // The Era 7 transition build (Dec 17, 2026): Decisions
  // 148–157 — the Reference Hand, the Era 7 vocabulary, the
  // new building, the desk technology's Era 7 form, the
  // wage cap's split 2005 keyings, the fund list's plain
  // index growth, the wire grown up, and the risk
  // instruments as lessons only.
  // ----------------------------------------------------------

  test('Era 7 stands in its own vocabulary over the settled '
      'thresholds', () {
    final ReportCardVocabulary vocabulary = reportCardVocabularyForEra(7);
    expect(vocabulary.firm.strong, 'On Top of the Market');
    expect(vocabulary.firm.middle, 'Holding On');
    expect(vocabulary.firm.weak, 'Underwater');
    expect(vocabulary.clientBook.strong, 'Logged In Every Morning');
    expect(vocabulary.clientBook.middle, 'Checking In');
    expect(vocabulary.clientBook.weak, 'Logged Out for Good');
    expect(vocabulary.innerCircle.strong, 'In the Contacts');
    expect(vocabulary.innerCircle.middle, 'On the Call List');
    expect(vocabulary.innerCircle.weak, 'Number No Longer in Service');
    expect(vocabulary.house.strong, 'Every Desk Online');
    expect(vocabulary.house.middle, 'One Desk Offline');
    expect(vocabulary.house.weak, 'One Desk in a Dark Building');
    expect(vocabulary.dynasty.strong, 'Standing After the Crash');
    expect(vocabulary.dynasty.middle, 'Fallen Once');
    expect(vocabulary.dynasty.weak, 'Fallen for Good');
    // Era 6's set stands untouched beside it.
    expect(reportCardVocabularyForEra(6).firm.strong, 'Surfing the Boom');
    // Decision 148's title keying.
    expect(
      assistantRoleTitle(forYear: 2000),
      'Senior Research Analyst and Online Coordinator',
    );
    expect(
      assistantRoleTitle(forYear: 2002),
      'Senior Research Analyst and Online Coordinator',
    );
    expect(
      assistantRoleTitle(forYear: 2003),
      'Senior Research Analyst and Internet Research Coordinator',
    );
    expect(
      assistantRoleTitle(forYear: 2006),
      'Senior Research Analyst and Internet Research Coordinator',
    );
    expect(
      assistantRoleTitle(forYear: 2007),
      'Senior Research Analyst and Digital Coordinator',
    );
    expect(
      assistantRoleTitle(forYear: 2008),
      'Senior Research Analyst and Digital Coordinator',
    );
    expect(
      assistantRoleTitle(forYear: 2009),
      'Senior Research Analyst and Digital Coordinator',
    );
    // The Reference Hand's arrival stands authored under its
    // own heading, and her departure at the era's end stands
    // authored since the Era 8 build (Decision 158's
    // amendment); the departure at the era's opening end
    // stands on the short built form.
    expect(changeoverArrivalPassage(6), kEra7ArrivalPassage);
    expect(
      changeoverArrivalHeading(6),
      'The New Hand at the Always-On Desk',
    );
    expect(changeoverDeparturePassage(6), isNull);
    expect(changeoverDeparturePassage(7), kEra8DeparturePassage);
    expect(
      changeoverDepartureHeading(7),
      'The Reference Hand Takes Her Leave',
    );
    expect(
      assistantDepartureReason(6),
      'is leaving to found a computer company in a garage',
    );
    expect(
      assistantDepartureReason(7),
      'retired early on one very lucky tip the firm once passed along',
    );
  });

  test('The Era 7 catalog stands as researched', () {
    expect(kEra7VentureCatalog.length, 28);
    expect(kVentureCatalog.length, 240);
    for (final VentureRecord record in kEra7VentureCatalog) {
      for (int i = 1; i < record.stages.length; i++) {
        expect(
          record.stages[i].date >= record.stages[i - 1].date,
          isTrue,
          reason: record.id,
        );
      }
    }
    expect(ventureEraBand('2000-2002').length, 10);
    expect(ventureEraBand('2003-2005').length, 4);
    expect(ventureEraBand('2006-2007').length, 10);
    expect(ventureEraBand('2008').length, 4);
    // The municipal loan takes NO stage in the era and
    // stands carried through performing at $3,750, not
    // closed — its last dated stage still March 31, 1963.
    final VentureRecord german = ventureRecordFor('german-municipal-loan')!;
    expect(german.stages.length, 8);
    expect(
      german.stages.any(
        (VentureStage stage) =>
            stage.date.year >= 2000 && stage.date.year <= 2008,
      ),
      isFalse,
    );
    expect(
      german.stages.any(
        (VentureStage stage) => stage.kind == VentureStageKind.finalOutcome,
      ),
      isFalse,
    );
    // The Young Loan takes its nine instalment stages:
    // October 3 of each year 2000 to 2008, interim events
    // of the tail at the carried mark, NO cash booked (the
    // catalog's U-4, on the U-10 precedent) — and the
    // record stands NOT closed: since the Era 8 build its
    // last stage stands as the October 3, 2010 LAST
    // PAYMENT in interim form (Decision 166), the closing
    // reserved to Era 9's book.
    final VentureRecord young = ventureRecordFor('young-loan')!;
    expect(young.stages.length, 21);
    for (int i = 0; i < 9; i++) {
      final VentureStage instalment = young.stages[9 + i];
      expect(
        instalment.date,
        GameDate(year: 2000 + i, month: 10, day: 3),
      );
      expect(instalment.kind, VentureStageKind.interimMark);
      expect(instalment.stageWord, 'Interest Funded');
      expect(instalment.valueAfterCents, 425000);
      expect(instalment.feeCents, 0);
    }
    expect(young.stages[19].kind, VentureStageKind.interimMark);
    expect(
      young.stages[19].date,
      const GameDate(year: 2010, month: 10, day: 3),
    );
    expect(
      young.stages.any(
        (VentureStage stage) => stage.kind == VentureStageKind.finalOutcome,
      ),
      isFalse,
    );
  });

  test('The Era 7 deck carries its markings as data', () {
    final NewsDeck deck = parseNewsDeck(
      File('assets/news/news-deck-era7.json').readAsStringSync(),
    );
    expect(deck.items.length, 58);
    expect(deck.items.where((NewsItem item) => item.isAnnouncement).length, 8);
    expect(
      deck.items
          .where(
            (NewsItem item) =>
                item.marking != null && item.marking!.contains('Conditional'),
          )
          .length,
      6,
    );
    final List<NewsItem> bigDays = deck.items
        .where((NewsItem item) => item.isBigEventDay)
        .toList();
    expect(bigDays.length, 7);
    expect(
      bigDays.map((NewsItem item) => item.date),
      contains(const GameDate(year: 2001, month: 9, day: 11)),
    );
    for (final NewsItem item in deck.items) {
      expect(item.date.year, inInclusiveRange(2000, 2008));
    }
    // The newspaper holds its online form through the era:
    // the blog-form turn stands unkeyed, its gap named in
    // the research, and no form turns inside the span.
    expect(
      newspaperFormForDate(const GameDate(year: 2008, month: 12, day: 27)),
      NewspaperForm.online,
    );
  });

  test('The room turns to the two-thousands dress in 2000, '
      'the new building stands, and the television face '
      'flattens in 2005', () {
    expect(
      ninetiesDressStanding(const GameDate(year: 1999, month: 12, day: 31)),
      isTrue,
    );
    expect(
      ninetiesDressStanding(const GameDate(year: 2000, month: 1, day: 1)),
      isFalse,
    );
    expect(
      twoThousandsDressStanding(const GameDate(year: 1999, month: 12, day: 31)),
      isFalse,
    );
    expect(
      twoThousandsDressStanding(const GameDate(year: 2000, month: 1, day: 1)),
      isTrue,
    );
    expect(
      era7BuildingStanding(const GameDate(year: 1999, month: 12, day: 31)),
      isFalse,
    );
    expect(
      era7BuildingStanding(const GameDate(year: 2000, month: 1, day: 1)),
      isTrue,
    );
    expect(
      televisionFlatStanding(const GameDate(year: 2004, month: 12, day: 31)),
      isFalse,
    );
    expect(
      televisionFlatStanding(const GameDate(year: 2005, month: 1, day: 1)),
      isTrue,
    );
  });

  test('Broadband stands in the catalog from January 22, '
      '2001, and the dial-up charge keys in June 2001', () {
    final FixtureCatalogEntry broadband = fixtureCatalogEntry(
      'broadband-connection',
    )!;
    expect(broadband.monthlyLeaseCents, 3995);
    expect(
      broadband.availableOn(const GameDate(year: 2001, month: 1, day: 21)),
      isFalse,
    );
    expect(
      broadband.availableOn(const GameDate(year: 2001, month: 1, day: 22)),
      isTrue,
    );
    // The dial-up entry stands at its 1995 figure, and the
    // settlement's rate keys at the one choice point.
    final FixtureCatalogEntry connection = fixtureCatalogEntry(
      'internet-connection',
    )!;
    expect(connection.monthlyLeaseCents, 1995);
    expect(
      internetConnectionMonthlyLeaseCentsOn(
        const GameDate(year: 2001, month: 5, day: 31),
      ),
      1995,
    );
    expect(
      internetConnectionMonthlyLeaseCentsOn(
        const GameDate(year: 2001, month: 6, day: 1),
      ),
      2195,
    );
    // The Teleregister's note carries its seventh pass,
    // closed empty.
    expect(
      fixtureCatalogEntry(
        'teleregister-board',
      )!.sourceNote.contains('seventh pass'),
      isTrue,
    );
  });

  test('The wage cap keys four times inside Era 7, split '
      'in 2005, and SIPC and the capital test stand '
      'unmoved', () {
    // Decision 152: $4,300 standing, $4,650 from April 1,
    // 2001, $4,925 from April 1, 2004, $10,000 from
    // April 20, 2005, $10,950 from April 1, 2007.
    expect(
      bankruptcyWagePriorityCapCents(
        const GameDate(year: 2001, month: 3, day: 31),
      ),
      430000,
    );
    expect(
      bankruptcyWagePriorityCapCents(
        const GameDate(year: 2001, month: 4, day: 1),
      ),
      465000,
    );
    expect(
      bankruptcyWagePriorityCapCents(
        const GameDate(year: 2004, month: 3, day: 31),
      ),
      465000,
    );
    expect(
      bankruptcyWagePriorityCapCents(
        const GameDate(year: 2004, month: 4, day: 1),
      ),
      492500,
    );
    expect(
      bankruptcyWagePriorityCapCents(
        const GameDate(year: 2005, month: 4, day: 19),
      ),
      492500,
    );
    expect(
      bankruptcyWagePriorityCapCents(
        const GameDate(year: 2005, month: 4, day: 20),
      ),
      1000000,
    );
    expect(
      bankruptcyWagePriorityCapCents(
        const GameDate(year: 2007, month: 3, day: 31),
      ),
      1000000,
    );
    expect(
      bankruptcyWagePriorityCapCents(
        const GameDate(year: 2007, month: 4, day: 1),
      ),
      1095000,
    );
    // The period keys on April 20, 2005; the rank keys
    // only on October 17, 2005 — the split keying entire.
    expect(
      bankruptcyWagePriorityWindowWords(
        const GameDate(year: 2005, month: 4, day: 19),
      ),
      'last ninety days',
    );
    expect(
      bankruptcyWagePriorityWindowWords(
        const GameDate(year: 2005, month: 4, day: 20),
      ),
      'last one hundred eighty days',
    );
    expect(
      bankruptcyPriorityWindowWeeks(
        const GameDate(year: 2005, month: 4, day: 19),
      ),
      13,
    );
    expect(
      bankruptcyPriorityWindowWeeks(
        const GameDate(year: 2005, month: 4, day: 20),
      ),
      26,
    );
    expect(
      bankruptcyWagePriorityRank(
        const GameDate(year: 2005, month: 10, day: 16),
      ),
      'third',
    );
    expect(
      bankruptcyWagePriorityCitation(
        const GameDate(year: 2005, month: 10, day: 16),
      ),
      'Section 507(a)(3)',
    );
    expect(
      bankruptcyWagePriorityRank(
        const GameDate(year: 2005, month: 10, day: 17),
      ),
      'fourth',
    );
    expect(
      bankruptcyWagePriorityCitation(
        const GameDate(year: 2005, month: 10, day: 17),
      ),
      'Section 507(a)(4)',
    );
    // Decisions 153 and 154: the capital test and SIPC
    // stand unmoved across the span.
    expect(
      capitalTestNetCapitalFloorCents(
        const GameDate(year: 2005, month: 6, day: 1),
      ),
      25000000,
    );
    expect(
      sipcLimitPerCustomerCents(const GameDate(year: 2005, month: 6, day: 1)),
      50000000,
    );
    expect(
      sipcLimitPerCustomerCents(const GameDate(year: 2000, month: 1, day: 2)),
      50000000,
    );
  });

  test('The fund list grows by the plain index only', () {
    final IndexLevels levels = parseIndexLevels(
      File('assets/index/index-levels-v1.json').readAsStringSync(),
    );
    // IVV stands from May 15, 2000 and prices entire on
    // the S&P 500 series at the desk's TUNING tenth.
    expect(kIvvRecord.standingOn(const GameDate(year: 2000, month: 5, day: 14)), isFalse);
    expect(kIvvRecord.standingOn(const GameDate(year: 2000, month: 5, day: 15)), isTrue);
    final IndexSeries sp500 = levels.series(kIndexSeriesSP500)!;
    const GameDate week = GameDate(year: 2000, month: 6, day: 2);
    final int level = sp500.levelHundredthsForWeek(week)!;
    expect(
      etfPriceCents(record: kIvvRecord, levels: levels, date: week),
      level * 100 ~/ 1000,
    );
    // OEF stands from October 23, 2000 on the S&P 100.
    expect(kOefRecord.standingOn(const GameDate(year: 2000, month: 10, day: 22)), isFalse);
    expect(kOefRecord.standingOn(const GameDate(year: 2000, month: 10, day: 23)), isTrue);
    // IJH stands beside MDY named, dated, and unpriced:
    // the MidCap 400 a named gap whole.
    final EtfRecord ijh = etfRecord('ijh')!;
    expect(
      etfPriceCents(
        record: ijh,
        levels: levels,
        date: const GameDate(year: 2005, month: 6, day: 1),
      ),
      isNull,
    );
    // The bond arrival stands named and dated, unpriced.
    expect(etfRecord('shy')!.standingOn(const GameDate(year: 2002, month: 7, day: 26)), isTrue);
    expect(etfRecord('mbb')!.standingOn(const GameDate(year: 2007, month: 3, day: 1)), isTrue);
    // The WEBS stands renamed from May 2000, its holdings
    // undisplaced under the one id.
    expect(
      kWebsRecord.nameOn(const GameDate(year: 1999, month: 6, day: 1)),
      'World Equity Benchmark Shares',
    );
    expect(
      kWebsRecord.nameOn(const GameDate(year: 2000, month: 6, day: 1)),
      'iShares MSCI Series',
    );
    // The gold trust and the leveraged suite stand off
    // the desk list entire.
    expect(etfRecord('gld'), isNull);
    expect(
      kEtfRecords.any((EtfRecord record) => record.symbol == 'SSO'),
      isFalse,
    );
  });

  test('The wire stands as seated, its charge keyed to '
      'the mid-era cluster', () {
    expect(wireTradeChargeCentsOn(const GameDate(year: 2003, month: 12, day: 31)), 1495);
    expect(wireTradeChargeCentsOn(const GameDate(year: 2004, month: 1, day: 1)), 999);
    expect(
      wireStandingLine(const GameDate(year: 2005, month: 6, day: 1)),
      contains('\$9.99'),
    );
    expect(
      wireStandingLine(const GameDate(year: 1999, month: 6, day: 1)),
      contains('\$14.95'),
    );
    expect(pooledWireSharePercent(const GameDate(year: 2001, month: 6, day: 1)), 30);
    expect(pooledWireSharePercent(const GameDate(year: 2005, month: 6, day: 1)), 35);
  });

  testWidgets('The merged rosters carry Era 8 people', (
    WidgetTester tester,
  ) async {
    final ClientRoster book = (await tester.runAsync(
      () => loadClientRoster(),
    ))!;
    expect(book.people.length, 52);
    expect(book.forClient('steve-jobes'), isNotNull);
    expect(book.forClient('larry-paige'), isNotNull);
    expect(book.forClient('mark-zuckerburg'), isNotNull);
    // Era 8's five new clients stand in the merged book.
    expect(book.forClient('taylor-swifte'), isNotNull);
    expect(book.forClient('elon-muske'), isNotNull);
    expect(book.forClient('sara-blakelye'), isNotNull);
    expect(book.forClient('jack-dorsee'), isNotNull);
    expect(book.forClient('evan-spiegell'), isNotNull);
    final CircleRoster circle = (await tester.runAsync(
      () => loadCircleRoster(),
    ))!;
    expect(circle.investors.length, 58);
    // The circle seats no one new in Era 8: its Era 8
    // records are the six carried seats' own, and both
    // closing seats stand emptied in the era — Bogell's
    // by his death, Grosss's by his retirement.
    expect(circle.forInvestor('john-bogell-3'), isNotNull);
    expect(
      circle.forInvestor('john-bogell-3')!.exitKind,
      CircleExitKind.death,
    );
    expect(circle.forInvestor('bill-grosss-2'), isNotNull);
    expect(
      circle.forInvestor('bill-grosss-2')!.exitKind,
      CircleExitKind.retirement,
    );
    final RivalRoster rivals = (await tester.runAsync(
      () => loadRivalRoster(),
    ))!;
    expect(rivals.houses.length, 46);
    expect(rivals.forHouse('lehman-brothers'), isNotNull);
    expect(rivals.forHouse('du-pont-glore-forgan-and-company'), isNotNull);
    expect(rivals.forHouse('donaldson-lufkin-and-jenrette'), isNotNull);
    // The app age's four houses stand in the merged
    // register in their first forms.
    expect(rivals.forHouse('betterment'), isNotNull);
    expect(rivals.forHouse('wealthfront'), isNotNull);
    expect(rivals.forHouse('acorns'), isNotNull);
    expect(rivals.forHouse('robinhood'), isNotNull);
  });

  testWidgets('The Era 7 room stands in the new building '
      'in its own form', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final Directory documents = _tempSaveFolder(tester);
    final MarketDataPack pack = const PackLoader().loadFromJsonString(
      File('assets/packs/starter-1926-h1.json').readAsStringSync(),
    );
    final SaveServices services = SaveServices.inDirectory(documents);
    const GameDate opened = GameDate(year: 1926, month: 1, day: 2);
    final GameEngine engine = _engineStandingAt(
      pack,
      date: const GameDate(year: 2000, month: 6, day: 1),
      headBroker: _eraBroker(ageYears: 40),
      assistant: _eraAssistant(),
    );
    final FirmSession session = FirmSession(
      engine: engine,
      firmName: 'Test and Co.',
      firmID: 'firm-era7-room',
      services: services,
    );
    session.clientBook = ClientBookState(
      openedOn: opened,
      difficulty: 'standard',
      clients: <ClientAccountState>[],
      pooled: PooledBookState(
        clientCount: 20,
        combinedFundsCents: 600000,
        standing: 60,
      ),
    );
    session.messageTray = seedMessageTray(openedOn: opened);
    session.house = seedHouseState(
      openedOn: opened,
      headBrokerName: 'Elias Chen',
    );
    session.house!.tickerForm = TickerForm.blackBox;
    session.house!.fixtures.add(
      const OwnedFixture(
        fixtureID: 'television-console',
        boughtOn: GameDate(year: 1951, month: 3, day: 6),
        pricePaidCents: 37500,
      ),
    );
    session.house!.fixtures.add(
      const OwnedFixture(
        fixtureID: 'desk-workstation',
        boughtOn: GameDate(year: 1988, month: 2, day: 1),
        pricePaidCents: 0,
      ),
    );
    session.bankruptcy = BankruptcyState();
    session.circle = seedInnerCircle(openedOn: opened);
    session.era = EraState(
      eraIndex: 7,
      eraStartedOn: const GameDate(year: 2000, month: 1, day: 2),
      firmCashAtStartCents: 1000000,
      holdingsValueAtStartCents: 0,
    );
    unawaited(session.open());
    await _settleUntilLong(tester, () => _readOnlySavedFirm(documents) != null);
    await tester.pumpWidget(MaterialApp(home: OfficePage(session: session)));
    await tester.pumpAndSettle();
    // The keepsakes crossed to the new building: the
    // television on its bracket, the black box at rest
    // beneath it, and the workstation's flat panel on the
    // brokers' row.
    expect(
      find.byKey(const ValueKey<String>('room-television-bracket')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey<String>('room-memorial-shelf')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey<String>('room-workstation-1')),
      findsOneWidget,
    );
  });

  testWidgets('The Era 8 changeover stands with no move '
      'beat and Era 7 closing in its own words', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final Directory documents = _tempSaveFolder(tester);
    final MarketDataPack pack = const PackLoader().loadFromJsonString(
      File('assets/packs/starter-1926-h1.json').readAsStringSync(),
    );
    final SaveServices services = SaveServices.inDirectory(documents);
    final GameEngine engine = _engineStandingAt(
      pack,
      date: const GameDate(year: 2009, month: 1, day: 2),
      headBroker: _eraBroker(ageYears: 66),
      assistant: _eraAssistant(),
    );
    const GameDate opened = GameDate(year: 1926, month: 1, day: 2);
    final FirmSession session = FirmSession(
      engine: engine,
      firmName: 'Test and Co.',
      firmID: 'firm-era8-changeover-retire',
      services: services,
    );
    session.clientBook = ClientBookState(
      openedOn: opened,
      difficulty: 'standard',
      clients: <ClientAccountState>[],
      pooled: PooledBookState(
        clientCount: 20,
        combinedFundsCents: 600000,
        standing: 60,
      ),
    );
    session.messageTray = seedMessageTray(openedOn: opened);
    session.house = seedHouseState(
      openedOn: opened,
      headBrokerName: 'Elias Chen',
    );
    session.bankruptcy = BankruptcyState();
    session.circle = seedInnerCircle(openedOn: opened);
    session.era = EraState(
      eraIndex: 7,
      eraStartedOn: const GameDate(year: 2000, month: 1, day: 2),
      firmCashAtStartCents: 1000000,
      holdingsValueAtStartCents: 0,
      pendingChangeover: const EraPending(
        closedEraIndex: 7,
        boundaryOn: GameDate(year: 2009, month: 1, day: 2),
      ),
    );
    session.ventures = VentureBookState(
      openedOn: opened,
      holdings: <VentureHolding>[
        VentureHolding(
          recordID: 'german-municipal-loan',
          committedCents: 500000,
          paidCents: 500000,
          valueCents: 375000,
          stagesLanded: 7,
          acceptedOn: const GameDate(year: 1927, month: 8, day: 8),
          settled: false,
        ),
        VentureHolding(
          recordID: 'young-loan',
          committedCents: 500000,
          paidCents: 500000,
          valueCents: 425000,
          stagesLanded: 18,
          acceptedOn: const GameDate(year: 1930, month: 6, day: 2),
          settled: false,
        ),
      ],
    );
    await tester.pumpWidget(
      MaterialApp(home: EraChangeoverPage(session: session)),
    );
    await _settleUntilLong(
      tester,
      () => find.textContaining('Era 8 Opens').evaluate().isNotEmpty,
    );
    expect(find.text('Era 7 \u2014 The Report Card Closes'), findsOneWidget);
    expect(find.text('Carried from the Venture Ledger'), findsOneWidget);
    expect(find.text('A Farewell to the Head Broker'), findsOneWidget);
    // The Reference Hand's departure stands authored at
    // this turn since the Era 8 build (Decision 158's
    // amendment, the passage adopted entire), and the
    // Application Hand's arrival stands authored under
    // its own heading: neither stands on the short form.
    expect(find.text('The Reference Hand Takes Her Leave'), findsOneWidget);
    expect(
      find.textContaining('The assistant has news, and it is filed'),
      findsOneWidget,
    );
    expect(find.text('The New Hand at the Pocket Desk'), findsOneWidget);
    expect(
      find.textContaining('The new assistant arrives on the first morning'),
      findsOneWidget,
    );
    expect(
      find.textContaining('A new assistant takes the desk as the era opens'),
      findsNothing,
    );
    // No move stands at this turn — Era 8 keeps Era 7's
    // building (Decision 120).
    expect(find.text('The Move to the New Building'), findsNothing);
    expect(find.textContaining('Era 8 Opens'), findsWidgets);
    expect(
      find.text('The Long Recovery and the Smartphone Age, 2009 to 2019'),
      findsOneWidget,
    );
    // Era 8's panel reads its own authored vocabulary
    // (Decision 159) in the standing dress, states the
    // thresholds in the long form — the short form has
    // passed to Era 9's panel — and carries the
    // Application Hand's title line (Decision 158).
    expect(
      find.textContaining(
        'Back Above Water \u00b7 Treading Water \u00b7 Still Underwater',
      ),
      findsOneWidget,
    );
    expect(find.textContaining('Sound \u00b7 Strained \u00b7 Failing'), findsNothing);
    expect(
      find.textContaining('The thresholds beneath the words are the settled'),
      findsNothing,
    );
    expect(
      find.textContaining('The words are new; the thresholds they stand on'),
      findsOneWidget,
    );
    expect(
      find.textContaining('Senior Research Analyst and Digital Coordinator'),
      findsOneWidget,
    );
    // The feed froze whole.
    final EraReport report = computeEraReport(session: session);
    expect(report.ventureFeed.length, 2);
    expect(report.ventureFeedCommittedCents, 1000000);
    expect(report.ventureFeedValueCents, 800000);
    expect(report.ventureFeedSettledInCashCents, 13500);
  });

  test('Era 8 stands in its own vocabulary over the settled '
      'thresholds', () {
    final ReportCardVocabulary vocabulary = reportCardVocabularyForEra(8);
    expect(vocabulary.firm.strong, 'Back Above Water');
    expect(vocabulary.firm.middle, 'Treading Water');
    expect(vocabulary.firm.weak, 'Still Underwater');
    expect(vocabulary.clientBook.strong, 'In Every Pocket');
    expect(vocabulary.clientBook.middle, 'Within Reach');
    expect(vocabulary.clientBook.weak, 'Out of Reach');
    expect(vocabulary.innerCircle.strong, 'The First Call');
    expect(vocabulary.innerCircle.middle, 'On the Call List');
    expect(vocabulary.innerCircle.weak, 'Calls Unreturned');
    expect(vocabulary.house.strong, 'Every Desk Connected');
    expect(vocabulary.house.middle, 'One Desk Disconnected');
    expect(vocabulary.house.weak, 'One Desk and a Telephone');
    expect(vocabulary.dynasty.strong, 'Standing Through the Long Calm');
    expect(vocabulary.dynasty.middle, 'Fallen Once');
    expect(vocabulary.dynasty.weak, 'Fallen for Good');
    // Era 7's set stands untouched beside it.
    expect(reportCardVocabularyForEra(7).firm.strong, 'On Top of the Market');
    // Decision 158's title keying, in the engine's own
    // words: the Digital Coordinator through 2012, the
    // Mobile Coordinator 2013 to 2016, the Applications
    // Coordinator from 2017, and the standing default
    // beyond the era until Era 9's keying is ruled.
    expect(
      assistantRoleTitle(forYear: 2009),
      'Senior Research Analyst and Digital Coordinator',
    );
    expect(
      assistantRoleTitle(forYear: 2012),
      'Senior Research Analyst and Digital Coordinator',
    );
    expect(
      assistantRoleTitle(forYear: 2013),
      'Senior Research Analyst and Mobile Coordinator',
    );
    expect(
      assistantRoleTitle(forYear: 2016),
      'Senior Research Analyst and Mobile Coordinator',
    );
    expect(
      assistantRoleTitle(forYear: 2017),
      'Senior Research Analyst and Applications Coordinator',
    );
    expect(
      assistantRoleTitle(forYear: 2019),
      'Senior Research Analyst and Applications Coordinator',
    );
    // Decision 171's keying (the Era 9 transition build):
    // the Applications Coordinator through 2022, the
    // Machine Research Coordinator 2023 to 2024, the
    // Machine Coordinator from 2025 \u2014 the last title the
    // game's assistants will carry.
    expect(
      assistantRoleTitle(forYear: 2020),
      'Senior Research Analyst and Applications Coordinator',
    );
    expect(
      assistantRoleTitle(forYear: 2022),
      'Senior Research Analyst and Applications Coordinator',
    );
    expect(
      assistantRoleTitle(forYear: 2023),
      'Senior Research Analyst and Machine Research Coordinator',
    );
    expect(
      assistantRoleTitle(forYear: 2024),
      'Senior Research Analyst and Machine Research Coordinator',
    );
    expect(
      assistantRoleTitle(forYear: 2025),
      'Senior Research Analyst and Machine Coordinator',
    );
    expect(
      assistantRoleTitle(forYear: 2026),
      'Senior Research Analyst and Machine Coordinator',
    );
    // The Application Hand's arrival stands authored
    // under its own heading; her 2019 departure stands
    // authored since the Era 9 build (Decision 170's
    // adoption), and the Machine Hand's arrival stands
    // authored under its own heading (Decision 171).
    expect(changeoverArrivalPassage(7), kEra8ArrivalPassage);
    expect(
      changeoverArrivalHeading(7),
      'The New Hand at the Pocket Desk',
    );
    expect(changeoverDeparturePassage(8), kEra9DeparturePassage);
    expect(
      changeoverDepartureHeading(8),
      'The Application Hand Takes Her Leave to Write',
    );
    expect(changeoverArrivalPassage(8), kEra9ArrivalPassage);
    expect(
      changeoverArrivalHeading(8),
      'The New Hand at the Reading Desk',
    );
  });

  test('The Era 8 catalog stands as researched', () {
    expect(kEra8VentureCatalog.length, 28);
    expect(kVentureCatalog.length, 240);
    for (final VentureRecord record in kEra8VentureCatalog) {
      for (int i = 1; i < record.stages.length; i++) {
        expect(
          record.stages[i].date >= record.stages[i - 1].date,
          isTrue,
          reason: record.id,
        );
      }
    }
    expect(ventureEraBand('2009-2012').length, 12);
    expect(ventureEraBand('2013-2016').length, 8);
    expect(ventureEraBand('2017-2019').length, 8);
    // The municipal loan takes NO stage in the era and
    // stands carried through performing at $3,750, not
    // closed — its last dated stage still March 31, 1963.
    final VentureRecord german = ventureRecordFor('german-municipal-loan')!;
    expect(german.stages.length, 8);
    expect(
      german.stages.any(
        (VentureStage stage) =>
            stage.date.year >= 2009 && stage.date.year <= 2019,
      ),
      isFalse,
    );
    expect(
      german.stages.any(
        (VentureStage stage) => stage.kind == VentureStageKind.finalOutcome,
      ),
      isFalse,
    );
    // The Young Loan takes its two Era 8 instalments:
    // October 3, 2009, and the October 3, 2010 LAST
    // PAYMENT, both interim stages at the carried mark
    // with NO cash booked (Decision 166, on the U-10
    // precedent) — and the record stands NOT CLOSED,
    // not even at its last payment, its closing reserved
    // to Era 9's book.
    final VentureRecord young = ventureRecordFor('young-loan')!;
    expect(young.stages.length, 21);
    final VentureStage instalment2009 = young.stages[18];
    expect(
      instalment2009.date,
      const GameDate(year: 2009, month: 10, day: 3),
    );
    expect(instalment2009.kind, VentureStageKind.interimMark);
    expect(instalment2009.stageWord, 'Interest Funded');
    expect(instalment2009.valueAfterCents, 425000);
    expect(instalment2009.feeCents, 0);
    final VentureStage lastPayment = young.stages[19];
    expect(
      lastPayment.date,
      const GameDate(year: 2010, month: 10, day: 3),
    );
    expect(lastPayment.kind, VentureStageKind.interimMark);
    expect(lastPayment.stageWord, 'Interest Funded');
    expect(lastPayment.valueAfterCents, 425000);
    expect(lastPayment.feeCents, 0);
    expect(lastPayment.note, contains('last payment'));
    expect(lastPayment.note, contains('not closed'));
    expect(lastPayment.note, contains('not even at its last payment'));
    expect(
      young.stages.any(
        (VentureStage stage) => stage.kind == VentureStageKind.finalOutcome,
      ),
      isFalse,
    );
  });

  test('The Era 8 deck carries its markings as data', () {
    final NewsDeck deck = parseNewsDeck(
      File('assets/news/news-deck-era8.json').readAsStringSync(),
    );
    expect(deck.items.length, 60);
    expect(deck.items.where((NewsItem item) => item.isAnnouncement).length, 8);
    final List<NewsItem> bigDays = deck.items
        .where((NewsItem item) => item.isBigEventDay)
        .toList();
    expect(bigDays.length, 5);
    expect(
      bigDays.map((NewsItem item) => item.date),
      containsAll(<GameDate>[
        const GameDate(year: 2009, month: 3, day: 9),
        const GameDate(year: 2010, month: 5, day: 6),
        const GameDate(year: 2011, month: 8, day: 8),
        const GameDate(year: 2015, month: 8, day: 24),
        const GameDate(year: 2018, month: 2, day: 5),
      ]),
    );
    for (final NewsItem item in deck.items) {
      expect(item.date.year, inInclusiveRange(2009, 2019));
    }
    expect(deck.items.first.date, const GameDate(year: 2009, month: 1, day: 3));
    expect(deck.items.last.date, const GameDate(year: 2019, month: 12, day: 31));
    // The newspaper holds its online form through the era.
    expect(
      newspaperFormForDate(const GameDate(year: 2019, month: 12, day: 28)),
      NewspaperForm.online,
    );
  });

  test('The wage cap keys four times inside Era 8, and '
      'SIPC keys once, in July 2010', () {
    // Decision 163: $10,950 standing, $11,725 from
    // April 1, 2010, $12,475 from April 1, 2013, $12,850
    // from April 1, 2016, $13,650 from April 1, 2019 —
    // 180 days and the fourth rank throughout.
    expect(
      bankruptcyWagePriorityCapCents(
        const GameDate(year: 2010, month: 3, day: 31),
      ),
      1095000,
    );
    expect(
      bankruptcyWagePriorityCapCents(
        const GameDate(year: 2010, month: 4, day: 1),
      ),
      1172500,
    );
    expect(
      bankruptcyWagePriorityCapCents(
        const GameDate(year: 2013, month: 3, day: 31),
      ),
      1172500,
    );
    expect(
      bankruptcyWagePriorityCapCents(
        const GameDate(year: 2013, month: 4, day: 1),
      ),
      1247500,
    );
    expect(
      bankruptcyWagePriorityCapCents(
        const GameDate(year: 2016, month: 3, day: 31),
      ),
      1247500,
    );
    expect(
      bankruptcyWagePriorityCapCents(
        const GameDate(year: 2016, month: 4, day: 1),
      ),
      1285000,
    );
    expect(
      bankruptcyWagePriorityCapCents(
        const GameDate(year: 2019, month: 3, day: 31),
      ),
      1285000,
    );
    expect(
      bankruptcyWagePriorityCapCents(
        const GameDate(year: 2019, month: 4, day: 1),
      ),
      1365000,
    );
    expect(
      bankruptcyWagePriorityWindowWords(
        const GameDate(year: 2015, month: 6, day: 1),
      ),
      'last one hundred eighty days',
    );
    expect(
      bankruptcyWagePriorityRank(const GameDate(year: 2015, month: 6, day: 1)),
      'fourth',
    );
    // Decision 165: the overall limit stands at $500,000
    // across the era entire; the cash limit keys from
    // $100,000 to $250,000 on July 22, 2010.
    expect(
      sipcLimitPerCustomerCents(const GameDate(year: 2015, month: 6, day: 1)),
      50000000,
    );
    expect(
      sipcCashLimitPerCustomerCents(
        const GameDate(year: 2010, month: 7, day: 21),
      ),
      10000000,
    );
    expect(
      sipcCashLimitPerCustomerCents(
        const GameDate(year: 2010, month: 7, day: 22),
      ),
      25000000,
    );
    expect(
      sipcCashLimitPerCustomerCents(
        const GameDate(year: 2019, month: 12, day: 31),
      ),
      25000000,
    );
    // Decision 164: the capital test stands unmoved.
    expect(
      capitalTestNetCapitalFloorCents(
        const GameDate(year: 2015, month: 6, day: 1),
      ),
      25000000,
    );
  });

  test('The wire takes its application form in 2009, its '
      '2017 tuning point, and zero in October 2019', () {
    // The charge's road (Decision 168): $9.99 standing,
    // the build's TUNING point of $4.95 from March 3,
    // 2017, inside the documented $4.95 to $6.95 cluster,
    // then zero from October 7, 2019, Schwab's own
    // effective morning.
    expect(
      wireTradeChargeCentsOn(const GameDate(year: 2016, month: 12, day: 31)),
      999,
    );
    expect(
      wireTradeChargeCentsOn(const GameDate(year: 2017, month: 3, day: 2)),
      999,
    );
    expect(
      wireTradeChargeCentsOn(const GameDate(year: 2017, month: 3, day: 3)),
      495,
    );
    expect(
      wireTradeChargeCentsOn(const GameDate(year: 2019, month: 10, day: 6)),
      495,
    );
    expect(
      wireTradeChargeCentsOn(const GameDate(year: 2019, month: 10, day: 7)),
      0,
    );
    // The application form stands beside the web form
    // from the era's opening.
    expect(
      wireAppFormStanding(const GameDate(year: 2008, month: 12, day: 31)),
      isFalse,
    );
    expect(
      wireAppFormStanding(const GameDate(year: 2009, month: 1, day: 1)),
      isTrue,
    );
    expect(
      wireStandingLine(const GameDate(year: 2018, month: 6, day: 1)),
      contains('in the application on the client\u2019s own telephone alike'),
    );
    expect(
      wireStandingLine(const GameDate(year: 2018, month: 6, day: 1)),
      contains('\$4.95'),
    );
    expect(
      wireStandingLine(const GameDate(year: 2019, month: 10, day: 7)),
      contains('\$0.00'),
    );
    expect(
      wireStandingLine(const GameDate(year: 2005, month: 6, day: 1)),
      contains('\$9.99'),
    );
    // The pooled share's TUNING road runs on.
    expect(pooledWireSharePercent(const GameDate(year: 2010, month: 6, day: 1)), 40);
    expect(pooledWireSharePercent(const GameDate(year: 2015, month: 6, day: 1)), 45);
    expect(pooledWireSharePercent(const GameDate(year: 2018, month: 6, day: 1)), 50);
  });

  test('The fund list grows by the plain index only, a '
      'second era', () {
    final IndexLevels levels = parseIndexLevels(
      File('assets/index/index-levels-v1.json').readAsStringSync(),
    );
    // VOO stands from September 2010 and prices entire
    // on the S&P 500 series at the desk's TUNING tenth
    // (Decision 167).
    expect(
      kVooRecord.standingOn(const GameDate(year: 2010, month: 8, day: 31)),
      isFalse,
    );
    expect(
      kVooRecord.standingOn(const GameDate(year: 2010, month: 9, day: 1)),
      isTrue,
    );
    final IndexSeries sp500 = levels.series(kIndexSeriesSP500)!;
    const GameDate week = GameDate(year: 2015, month: 6, day: 5);
    final int level = sp500.levelHundredthsForWeek(week)!;
    expect(
      etfPriceCents(record: kVooRecord, levels: levels, date: week),
      level * 100 ~/ 1000,
    );
    // The Nasdaq-100 stands priced whole across the
    // span: QQQ prices at a week late in the era, the
    // first era the series stands delivered entire.
    final EtfRecord qqq = etfRecord('qqq')!;
    expect(
      etfPriceCents(
        record: qqq,
        levels: levels,
        date: const GameDate(year: 2019, month: 6, day: 7),
      ),
      isNotNull,
    );
    // The Schwab family stands named, dated, and
    // unpriced entire: no series stands delivered for
    // its funds, and none is substituted.
    for (final String id in <String>['schb', 'schx', 'scha', 'schf', 'schg', 'schv']) {
      final EtfRecord record = etfRecord(id)!;
      expect(
        record.standingOn(const GameDate(year: 2015, month: 6, day: 1)),
        isTrue,
        reason: id,
      );
      expect(
        etfPriceCents(
          record: record,
          levels: levels,
          date: const GameDate(year: 2015, month: 6, day: 5),
        ),
        isNull,
        reason: id,
      );
    }
    // The MidCap 400 stands a named gap a third era.
    expect(
      etfPriceCents(
        record: etfRecord('ijh')!,
        levels: levels,
        date: const GameDate(year: 2015, month: 6, day: 5),
      ),
      isNull,
    );
    // The commodity trust and the actively managed
    // houses stand off the desk list entire.
    expect(etfRecord('gld'), isNull);
    expect(etfRecord('arkk'), isNull);
  });

  test('The room turns to the twenty-tens dress in 2010, '
      'and the Era 8 room form and the tablet key at '
      'their mornings', () {
    expect(
      twoThousandsDressStanding(const GameDate(year: 2009, month: 12, day: 31)),
      isTrue,
    );
    expect(
      twoThousandsDressStanding(const GameDate(year: 2010, month: 1, day: 1)),
      isFalse,
    );
    expect(
      twentyTensDressStanding(const GameDate(year: 2009, month: 12, day: 31)),
      isFalse,
    );
    expect(
      twentyTensDressStanding(const GameDate(year: 2010, month: 1, day: 1)),
      isTrue,
    );
    expect(
      era8RoomFormStanding(const GameDate(year: 2008, month: 12, day: 31)),
      isFalse,
    );
    expect(
      era8RoomFormStanding(const GameDate(year: 2009, month: 1, day: 1)),
      isTrue,
    );
    expect(
      tabletDressingStanding(const GameDate(year: 2010, month: 4, day: 2)),
      isFalse,
    );
    expect(
      tabletDressingStanding(const GameDate(year: 2010, month: 4, day: 3)),
      isTrue,
    );
    // The Teleregister's note carries its eighth pass,
    // closed empty (Decision 162).
    expect(
      fixtureCatalogEntry(
        'teleregister-board',
      )!.sourceNote.contains('eighth pass'),
      isTrue,
    );
  });

  testWidgets('The Era 9 changeover stands on Mockup 46: '
      'Era 8 closing in its own words, the Young Loan '
      'carried past its last payment', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final Directory documents = _tempSaveFolder(tester);
    final MarketDataPack pack = const PackLoader().loadFromJsonString(
      File('assets/packs/starter-1926-h1.json').readAsStringSync(),
    );
    final SaveServices services = SaveServices.inDirectory(documents);
    final GameEngine engine = _engineStandingAt(
      pack,
      date: const GameDate(year: 2020, month: 1, day: 2),
      headBroker: _eraBroker(ageYears: 77),
      assistant: _eraAssistant(),
    );
    const GameDate opened = GameDate(year: 1926, month: 1, day: 2);
    final FirmSession session = FirmSession(
      engine: engine,
      firmName: 'Test and Co.',
      firmID: 'firm-era9-changeover',
      services: services,
    );
    session.clientBook = ClientBookState(
      openedOn: opened,
      difficulty: 'standard',
      clients: <ClientAccountState>[],
      pooled: PooledBookState(
        clientCount: 20,
        combinedFundsCents: 600000,
        standing: 60,
      ),
    );
    session.messageTray = seedMessageTray(openedOn: opened);
    session.house = seedHouseState(
      openedOn: opened,
      headBrokerName: 'Elias Chen',
    );
    session.bankruptcy = BankruptcyState();
    session.circle = seedInnerCircle(openedOn: opened);
    session.era = EraState(
      eraIndex: 8,
      eraStartedOn: const GameDate(year: 2009, month: 1, day: 2),
      firmCashAtStartCents: 1000000,
      holdingsValueAtStartCents: 0,
      pendingChangeover: const EraPending(
        closedEraIndex: 8,
        boundaryOn: GameDate(year: 2020, month: 1, day: 2),
      ),
    );
    session.ventures = VentureBookState(
      openedOn: opened,
      holdings: <VentureHolding>[
        VentureHolding(
          recordID: 'german-municipal-loan',
          committedCents: 500000,
          paidCents: 500000,
          valueCents: 375000,
          stagesLanded: 7,
          acceptedOn: const GameDate(year: 1927, month: 8, day: 8),
          settled: false,
        ),
        VentureHolding(
          recordID: 'young-loan',
          committedCents: 500000,
          paidCents: 500000,
          valueCents: 425000,
          stagesLanded: 20,
          acceptedOn: const GameDate(year: 1930, month: 6, day: 2),
          settled: false,
        ),
      ],
    );
    await tester.pumpWidget(
      MaterialApp(home: EraChangeoverPage(session: session)),
    );
    await _settleUntilLong(
      tester,
      () => find.textContaining('Era 9 Opens').evaluate().isNotEmpty,
    );
    expect(find.text('Era 8 \u2014 The Report Card Closes'), findsOneWidget);
    expect(find.text('Carried from the Venture Ledger'), findsOneWidget);
    // The Application Hand departs on the adopted
    // passage (Decision 170, the Era 9 build's named
    // amendment of the short form the Era 8 build carried
    // at this turn; Mockup 46 stands as drawn).
    expect(
      find.text('The Application Hand Takes Her Leave to Write'),
      findsOneWidget,
    );
    expect(
      find.textContaining('The book is the recovery\u2019s own story'),
      findsOneWidget,
    );
    expect(
      find.textContaining('is leaving to write the great novel'),
      findsNothing,
    );
    expect(find.text('The New Hand at the Pocket Desk'), findsNothing);
    // No move stands at this turn — Era 9 keeps the
    // building.
    expect(find.text('The Move to the New Building'), findsNothing);
    expect(find.textContaining('Era 9 Opens'), findsWidgets);
    expect(
      find.text('The Pandemic and the AI Era, 2020 to 2026'),
      findsOneWidget,
    );
    // The Machine Hand's arrival stands authored under
    // its own heading (Decision 171), with her opening
    // title on the panel.
    expect(find.text('The New Hand at the Reading Desk'), findsOneWidget);
    expect(
      find.textContaining('A new assistant takes the desk as the era opens'),
      findsNothing,
    );
    // Era 9's panel reads its own authored vocabulary
    // (Decision 173) in the standing dress, and states
    // the thresholds in the long form like every other
    // opening panel.
    expect(
      find.textContaining(
        'Out the Other Side, and Larger \u00b7 Holding From Home \u00b7 '
        'Caught in the Fall',
      ),
      findsOneWidget,
    );
    expect(
      find.textContaining('Sound \u00b7 Strained \u00b7 Failing'),
      findsNothing,
    );
    expect(
      find.textContaining('The words are new; the thresholds they stand on'),
      findsOneWidget,
    );
    expect(
      find.textContaining(
        'The thresholds beneath the words are the settled '
        'thresholds of the card, unmoved.',
      ),
      findsNothing,
    );
    // The feed froze whole, the Young Loan standing at
    // its carried mark past its last payment, NOT closed
    // (Decision 166), and the era's own feed statements
    // standing in the panel.
    final EraReport report = computeEraReport(session: session);
    expect(report.ventureFeed.length, 2);
    expect(report.ventureFeedCommittedCents, 1000000);
    expect(report.ventureFeedValueCents, 800000);
    expect(report.ventureFeedSettledInCashCents, 13500);
    expect(
      find.textContaining(
        'The Young Loan\u2019s record stands carried, not closed',
      ),
      findsOneWidget,
    );
    expect(
      find.textContaining('stands carried through performing, not closed'),
      findsOneWidget,
    );
  });

  testWidgets('The merged rosters carry Era 9 people, and '
      'the circle stands at its final standing', (
    WidgetTester tester,
  ) async {
    final ClientRoster book = (await tester.runAsync(
      () => loadClientRoster(),
    ))!;
    expect(book.people.length, 52);
    // Era 9's five new clients stand in the merged book;
    // none of the nineteen carried names closes inside
    // the era.
    expect(book.forClient('rihannae'), isNotNull);
    expect(book.forClient('kim-kardashiane'), isNotNull);
    expect(book.forClient('ryan-reynoldes'), isNotNull);
    expect(book.forClient('lionel-messie'), isNotNull);
    expect(book.forClient('jensen-huange'), isNotNull);
    expect(book.forClient('taylor-swifte'), isNotNull);
    final CircleRoster circle = (await tester.runAsync(
      () => loadCircleRoster(),
    ))!;
    expect(circle.investors.length, 58);
    // The two empty seats fill at the era's opening
    // standing in Era 8's named order: Tepperr seated,
    // and Simonns seated late and honestly, his seat
    // closing by his death on May 10, 2024.
    expect(circle.forInvestor('david-tepperr'), isNotNull);
    expect(circle.forInvestor('james-simonns'), isNotNull);
    expect(
      circle.forInvestor('james-simonns')!.exitKind,
      CircleExitKind.death,
    );
    expect(
      circle.forInvestor('james-simonns')!.exitDate,
      const GameDate(year: 2024, month: 5, day: 10),
    );
    expect(circle.forInvestor('david-tepperr')!.exitDate, isNull);
    final RivalRoster rivals = (await tester.runAsync(
      () => loadRivalRoster(),
    ))!;
    expect(rivals.houses.length, 46);
    // The era's one arrival stands in the merged
    // register, beside the two houses the era closed.
    expect(rivals.forHouse('coinbase'), isNotNull);
    expect(rivals.forHouse('etrade-securities'), isNotNull);
    expect(rivals.forHouse('ameritrade'), isNotNull);
  });

  test('Era 9 stands in its own vocabulary over the settled '
      'thresholds, and the close stands on its own standing', () {
    final ReportCardVocabulary vocabulary = reportCardVocabularyForEra(9);
    expect(vocabulary.firm.strong, 'Out the Other Side, and Larger');
    expect(vocabulary.firm.middle, 'Holding From Home');
    expect(vocabulary.firm.weak, 'Caught in the Fall');
    expect(vocabulary.clientBook.strong, 'Stayed Through the Fall');
    expect(vocabulary.clientBook.middle, 'Watching From Home');
    expect(vocabulary.clientBook.weak, 'Sold in the Panic');
    expect(vocabulary.innerCircle.strong, 'Heard at Once');
    expect(vocabulary.innerCircle.middle, 'Heard in Time');
    expect(vocabulary.innerCircle.weak, 'No Answer');
    expect(vocabulary.house.strong, 'Every Desk Staffed');
    expect(vocabulary.house.middle, 'Two Desks Staffed');
    expect(vocabulary.house.weak, 'One Desk at the Kitchen Table');
    expect(vocabulary.dynasty.strong, 'Standing at the Century\u2019s Close');
    expect(vocabulary.dynasty.middle, 'Fallen Once, and Standing Again');
    expect(vocabulary.dynasty.weak, 'Fallen Again and Again');
    // Era 8's set stands untouched beside it.
    expect(reportCardVocabularyForEra(8).firm.strong, 'Back Above Water');
    // The century's close (Decision 172): no changeover
    // stands at Era 9's end in either direction of the
    // machinery, and the close stands reached only past
    // December 31, 2026, in Era 9 alone.
    expect(changeoverDeparturePassage(9), isNull);
    expect(changeoverArrivalPassage(9), isNull);
    final EraState era9 = EraState(
      eraIndex: 9,
      eraStartedOn: const GameDate(year: 2020, month: 1, day: 2),
      firmCashAtStartCents: 1000000,
      holdingsValueAtStartCents: 0,
    );
    expect(
      centuryCloseReached(
        era9,
        const GameDate(year: 2026, month: 12, day: 31),
      ),
      isFalse,
    );
    expect(
      centuryCloseReached(era9, const GameDate(year: 2027, month: 1, day: 1)),
      isTrue,
    );
    final EraState era8 = EraState(
      eraIndex: 8,
      eraStartedOn: const GameDate(year: 2009, month: 1, day: 2),
      firmCashAtStartCents: 1000000,
      holdingsValueAtStartCents: 0,
    );
    expect(
      centuryCloseReached(era8, const GameDate(year: 2027, month: 1, day: 1)),
      isFalse,
    );
    expect(
      kCenturyCloseMorning,
      const GameDate(year: 2026, month: 12, day: 31),
    );
    // The closing word stands in its own keeping, apart
    // from the changeover maps entire.
    expect(kCenturyCloseClosingWord.length, 3);
    expect(
      kCenturyCloseClosingWord.first,
      startsWith('The assistant is not leaving'),
    );
  });

  test('The Era 9 catalog stands as researched', () {
    expect(kEra9VentureCatalog.length, 30);
    expect(kVentureCatalog.length, 240);
    for (final VentureRecord record in kEra9VentureCatalog) {
      for (int i = 1; i < record.stages.length; i++) {
        expect(
          record.stages[i].date >= record.stages[i - 1].date,
          isTrue,
          reason: record.id,
        );
      }
    }
    // The era's bands stand on the catalog's own section
    // groupings, keyed on the offer year as every era's
    // bands are: the private rounds record (E9-17) reads
    // in the first band on its 2021 offering, its fall
    // standing in the second section's prose. Era 8's
    // last band stands restored to its own count beside
    // them.
    expect(ventureEraBand('2020-2021').length, 16);
    expect(ventureEraBand('2022-2024').length, 7);
    expect(ventureEraBand('2024-2026').length, 7);
    expect(ventureEraBand('2017-2019').length, 8);
    // The era's last record stands open at its mark at
    // the close: no final outcome stands on it.
    final VentureRecord last = ventureRecordFor('largest-offering-2026')!;
    expect(
      last.stages.any(
        (VentureStage stage) => stage.kind == VentureStageKind.finalOutcome,
      ),
      isFalse,
    );
    // The Young Loan closes in this book at its opening
    // standing (Decision 181): a twenty-first stage at
    // January 1, 2020 whose word reads Closed, at the
    // carried mark, no fee, and NO final outcome anywhere
    // on the record \u2014 the closing books no cash, on the
    // U-10 precedent entire.
    final VentureRecord young = ventureRecordFor('young-loan')!;
    expect(young.stages.length, 21);
    final VentureStage closing = young.stages[20];
    expect(closing.date, const GameDate(year: 2020, month: 1, day: 1));
    expect(closing.kind, VentureStageKind.interimMark);
    expect(closing.stageWord, 'Closed');
    expect(closing.valueAfterCents, 425000);
    expect(closing.feeCents, 0);
    expect(closing.note, contains('The record closes in this book'));
    expect(closing.note, contains('The record stands closed.'));
    expect(
      young.stages.any(
        (VentureStage stage) => stage.kind == VentureStageKind.finalOutcome,
      ),
      isFalse,
    );
    // The municipal loan takes no Era 9 stage and stands
    // at its final standing (Decision 182): carried
    // through performing at $3,750, not closed, its last
    // stage still March 31, 1963.
    final VentureRecord german = ventureRecordFor('german-municipal-loan')!;
    expect(german.stages.length, 8);
    expect(
      german.stages.any((VentureStage stage) => stage.date.year >= 2020),
      isFalse,
    );
    expect(
      german.stages.any(
        (VentureStage stage) => stage.kind == VentureStageKind.finalOutcome,
      ),
      isFalse,
    );
  });

  test('The Era 9 deck carries its markings as data', () {
    final NewsDeck deck = parseNewsDeck(
      File('assets/news/news-deck-era9.json').readAsStringSync(),
    );
    // Sixty-one items since the sweep fix build
    // (Dec 19, 2026): Decision 187's record half — the
    // daily-expirations item of May 7, 2022 — stands in
    // the deck (Bug Sweep M-6).
    expect(deck.items.length, 61);
    expect(
      deck.items.any(
        (NewsItem item) =>
            item.date == const GameDate(year: 2022, month: 5, day: 7) &&
            item.headline.contains('Every Weekday'),
      ),
      isTrue,
    );
    expect(deck.items.where((NewsItem item) => item.isAnnouncement).length, 4);
    final List<NewsItem> bigDays = deck.items
        .where((NewsItem item) => item.isBigEventDay)
        .toList();
    expect(bigDays.length, 5);
    expect(
      bigDays.map((NewsItem item) => item.date),
      containsAll(<GameDate>[
        const GameDate(year: 2020, month: 3, day: 16),
        const GameDate(year: 2020, month: 3, day: 23),
        const GameDate(year: 2021, month: 1, day: 27),
        const GameDate(year: 2024, month: 8, day: 5),
        const GameDate(year: 2025, month: 4, day: 4),
      ]),
    );
    for (final NewsItem item in deck.items) {
      expect(item.date.year, inInclusiveRange(2020, 2026));
    }
    expect(deck.items.first.date, const GameDate(year: 2020, month: 1, day: 4));
    expect(deck.items.last.date, const GameDate(year: 2026, month: 12, day: 31));
    // The newspaper holds its online form through the
    // era's close \u2014 the successor-form question closed
    // for the century.
    expect(
      newspaperFormForDate(const GameDate(year: 2026, month: 12, day: 31)),
      NewspaperForm.online,
    );
  });

  test('The wage cap keys twice inside Era 9, and SIPC '
      'stands unmoved entire', () {
    // Decision 178: $13,650 standing, $15,150 from
    // April 1, 2022, $17,150 from April 1, 2025 \u2014 180
    // days and the fourth rank throughout, and $17,150
    // the last wage figure the game will ever carry.
    expect(
      bankruptcyWagePriorityCapCents(
        const GameDate(year: 2022, month: 3, day: 31),
      ),
      1365000,
    );
    expect(
      bankruptcyWagePriorityCapCents(
        const GameDate(year: 2022, month: 4, day: 1),
      ),
      1515000,
    );
    expect(
      bankruptcyWagePriorityCapCents(
        const GameDate(year: 2025, month: 3, day: 31),
      ),
      1515000,
    );
    expect(
      bankruptcyWagePriorityCapCents(
        const GameDate(year: 2025, month: 4, day: 1),
      ),
      1715000,
    );
    expect(
      bankruptcyWagePriorityCapCents(
        const GameDate(year: 2026, month: 12, day: 31),
      ),
      1715000,
    );
    expect(
      bankruptcyWagePriorityWindowWords(
        const GameDate(year: 2024, month: 6, day: 1),
      ),
      'last one hundred eighty days',
    );
    expect(
      bankruptcyWagePriorityRank(const GameDate(year: 2024, month: 6, day: 1)),
      'fourth',
    );
    // Decision 180: $500,000 and $250,000 cash at every
    // date of the era, no keying point inside it.
    expect(
      sipcLimitPerCustomerCents(const GameDate(year: 2020, month: 1, day: 1)),
      50000000,
    );
    expect(
      sipcCashLimitPerCustomerCents(
        const GameDate(year: 2020, month: 1, day: 1),
      ),
      25000000,
    );
    expect(
      sipcCashLimitPerCustomerCents(
        const GameDate(year: 2026, month: 12, day: 31),
      ),
      25000000,
    );
    // Decision 179: the capital test stands unmoved.
    expect(
      capitalTestNetCapitalFloorCents(
        const GameDate(year: 2025, month: 6, day: 1),
      ),
      25000000,
    );
  });

  test('Dial-up closes to new purchase in October 2025, '
      'the reading machine enters in November 2023, and '
      'the office empties on its dates', () {
    // Decision 174: the dial-up entry stands open to
    // September 30, 2025 and closed from October 1,
    // 2025; holdings stand, the gate being the purchase.
    final FixtureCatalogEntry dialUp = fixtureCatalogEntry(
      'internet-connection',
    )!;
    expect(
      dialUp.availableOn(const GameDate(year: 2025, month: 9, day: 30)),
      isTrue,
    );
    expect(
      dialUp.availableOn(const GameDate(year: 2025, month: 10, day: 1)),
      isFalse,
    );
    // Decision 175: broadband carries at its standing
    // point entire.
    final FixtureCatalogEntry broadband = fixtureCatalogEntry(
      'broadband-connection',
    )!;
    expect(broadband.monthlyLeaseCents, 3995);
    expect(
      broadband.availableOn(const GameDate(year: 2026, month: 12, day: 31)),
      isTrue,
    );
    // Decision 176: the reading machine at the
    // documented point, $30 per user per month from
    // November 1, 2023.
    final FixtureCatalogEntry reading = fixtureCatalogEntry(
      'reading-machine',
    )!;
    expect(reading.monthlyLeaseCents, 3000);
    expect(
      reading.availableOn(const GameDate(year: 2023, month: 10, day: 31)),
      isFalse,
    );
    expect(
      reading.availableOn(const GameDate(year: 2023, month: 11, day: 1)),
      isTrue,
    );
    final HouseState house = seedHouseState(
      openedOn: const GameDate(year: 1926, month: 1, day: 2),
      headBrokerName: 'Elias Chen',
    );
    expect(readingMachineStanding(house), isFalse);
    house.fixtures.add(
      const OwnedFixture(
        fixtureID: 'reading-machine',
        boughtOn: GameDate(year: 2023, month: 11, day: 1),
        pricePaidCents: 0,
      ),
    );
    expect(readingMachineStanding(house), isTrue);
    // The Teleregister's note carries its ninth pass,
    // closed empty \u2014 the register item closes with the
    // century.
    expect(
      fixtureCatalogEntry(
        'teleregister-board',
      )!.sourceNote.contains('ninth pass'),
      isTrue,
    );
    // Decision 177: the emptied office on its documented
    // dates \u2014 emptied from March 23, 2020, the first
    // brokers back from May 26, 2020, and the reduced
    // standing running from that morning to the
    // century's close: the room is never restored whole
    // inside the span (Bug Sweep M-7, Dec 19, 2026 \u2014
    // this test once encoded the June 1, 2021 full
    // return the ruling forbids, and stands corrected
    // at full strength).
    expect(era9RoomFormStanding(const GameDate(year: 2019, month: 12, day: 31)), isFalse);
    expect(era9RoomFormStanding(const GameDate(year: 2020, month: 1, day: 1)), isTrue);
    expect(
      officeEmptiedStanding(const GameDate(year: 2020, month: 3, day: 22)),
      isFalse,
    );
    expect(
      officeEmptiedStanding(const GameDate(year: 2020, month: 3, day: 23)),
      isTrue,
    );
    expect(
      officeEmptiedStanding(const GameDate(year: 2020, month: 5, day: 25)),
      isTrue,
    );
    expect(
      officeEmptiedStanding(const GameDate(year: 2020, month: 5, day: 26)),
      isFalse,
    );
    expect(
      officeReducedStanding(const GameDate(year: 2020, month: 5, day: 26)),
      isTrue,
    );
    expect(
      officeReducedStanding(const GameDate(year: 2021, month: 5, day: 31)),
      isTrue,
    );
    expect(
      officeReducedStanding(const GameDate(year: 2021, month: 6, day: 1)),
      isTrue,
    );
    expect(
      officeReducedStanding(const GameDate(year: 2026, month: 12, day: 31)),
      isTrue,
    );
  });

  test('The wire carries fractional shares from January '
      '2020, zero stands entire, and the fence stands at '
      'its dated forms', () {
    // Decision 184: fractional dealing at the wire only,
    // from January 29, 2020, the Fidelity standing.
    expect(
      wireFractionalStanding(const GameDate(year: 2020, month: 1, day: 28)),
      isFalse,
    );
    expect(
      wireFractionalStanding(const GameDate(year: 2020, month: 1, day: 29)),
      isTrue,
    );
    // Decision 185: zero stands entire through the era;
    // the standing line carries the fractional, the
    // overnight, and the T+1 faces from their mornings.
    expect(wireTradeChargeCentsOn(const GameDate(year: 2024, month: 6, day: 1)), 0);
    expect(
      wireStandingLine(const GameDate(year: 2024, month: 6, day: 1)),
      contains('Fractional shares stand dealt at the wire'),
    );
    expect(
      wireStandingLine(const GameDate(year: 2024, month: 6, day: 1)),
      contains('Settlement stands at T+1 since May 2024'),
    );
    expect(
      wireStandingLine(const GameDate(year: 2019, month: 12, day: 31)),
      isNot(contains('Fractional shares stand dealt at the wire')),
    );
    // Beside the zero (Decision 185; Bug Sweep N-3,
    // Dec 19, 2026): the era's statement carries the
    // per-contract charge and the assisted and telephone
    // figures of the two named houses from 2020, and not
    // before.
    expect(
      wireStandingLine(const GameDate(year: 2024, month: 6, day: 1)),
      contains('Beside the zero stand its companions in the record'),
    );
    expect(
      wireStandingLine(const GameDate(year: 2024, month: 6, day: 1)),
      contains('65 cents the contract'),
    );
    expect(
      wireStandingLine(const GameDate(year: 2024, month: 6, day: 1)),
      contains('32 dollars and 95 cents at the Fidelity house'),
    );
    expect(
      wireStandingLine(const GameDate(year: 2019, month: 12, day: 31)),
      isNot(contains('Beside the zero')),
    );
    // The pooled share's TUNING road runs on.
    expect(pooledWireSharePercent(const GameDate(year: 2021, month: 6, day: 1)), 55);
    expect(pooledWireSharePercent(const GameDate(year: 2024, month: 6, day: 1)), 60);
    // The fractional gates refuse in their order: before
    // the standing, the form does not stand; below the
    // thousandth, the order is too small; on a name the
    // packs do not price, nothing executes.
    final MarketDataPack pack = const PackLoader().loadFromJsonString(
      File('assets/packs/starter-1926-h1.json').readAsStringSync(),
    );
    final GameEngine engine = _engineStandingAt(
      pack,
      date: const GameDate(year: 2020, month: 6, day: 1),
      headBroker: _eraBroker(ageYears: 40),
      assistant: _eraAssistant(),
    );
    final ClientAccountState account = ClientAccountState(
      clientID: 'wire-fractional-test',
      joinedOn: const GameDate(year: 2019, month: 1, day: 2),
      standing: 60,
      cashCents: 1000000,
      wireOpenedOn: const GameDate(year: 2019, month: 6, day: 1),
    );
    final WireTradeResult early = wireBuyFractionalShares(
      engine: engine,
      account: account,
      pack: pack,
      companyID: 'any-name',
      milliShares: 1500,
      today: const GameDate(year: 2020, month: 1, day: 28),
    );
    expect(early.done, isFalse);
    expect(early.message, contains('do not stand at the wire yet'));
    final WireTradeResult small = wireBuyFractionalShares(
      engine: engine,
      account: account,
      pack: pack,
      companyID: 'any-name',
      milliShares: 0,
      today: const GameDate(year: 2020, month: 6, day: 1),
    );
    expect(small.done, isFalse);
    expect(small.message, contains('thousandth of a share'));
    final WireTradeResult unpriced = wireBuyFractionalShares(
      engine: engine,
      account: account,
      pack: pack,
      companyID: 'any-name',
      milliShares: 1500,
      today: const GameDate(year: 2020, month: 6, day: 1),
    );
    expect(unpriced.done, isFalse);
    expect(unpriced.message, contains('No price stands for the name'));
    expect(account.wireFractionalMilliShares, isEmpty);
    // Decision 187: the pattern day trader fence at its
    // dated forms \u2014 the 2001 form through June 3, 2026,
    // the intraday standards named from June 4, 2026.
    expect(
      patternDayTraderFenceStanding(const GameDate(year: 2001, month: 9, day: 27)),
      contains('No pattern day trader fence'),
    );
    expect(
      patternDayTraderFenceStanding(const GameDate(year: 2026, month: 6, day: 3)),
      contains('2001 form'),
    );
    expect(
      patternDayTraderFenceStanding(const GameDate(year: 2026, month: 6, day: 4)),
      contains('intraday margin standards'),
    );
  });

  // The bundled era 8 pack prices at its true values
  // through the Dart engine (Bug Sweep S-1, Dec 19,
  // 2026): the pack declares cents, the declaration
  // survives the canonical round trip entire, and its
  // opening close — counted 3984 in the pack — settles
  // at $39.84 the share, not at the $498.00 the eighths
  // reading gave while the engine dropped the field.
  test('The bundled era 8 pack prices at its true cents '
      'values through the engine (Bug Sweep S-1)', () {
    final MarketDataPack pack = const PackLoader().loadFromJsonString(
      File('assets/packs/pack-trial-era8.json').readAsStringSync(),
    );
    expect(pack.declaredPriceUnit, PriceUnit.cents);
    final String encoded = canonicalJsonEncode(pack.toJson());
    expect(encoded, contains('"priceUnit":"cents"'));
    expect(MarketDataPack.fromJson(parseJson(encoded)), pack);
    final GameEngine engine = _engineStandingAt(
      pack,
      date: const GameDate(year: 2009, month: 1, day: 3),
      headBroker: _eraBroker(ageYears: 40),
      assistant: _eraAssistant(),
    );
    final outcome = engine.execute(
      const Order(
        side: OrderSide.buy,
        companyID: 'apex-lakes-railway',
        shares: 10,
      ),
    );
    expect(outcome, isA<OrderFilled>());
    expect((outcome as OrderFilled).fill.tradeValueCents, 39840);
    expect(
      engine.firmPortfolio.marketValueCents(
        pack: pack,
        asOf: const GameDate(year: 2009, month: 1, day: 3),
      ),
      39840,
    );
  });

  // A client opens a wire account on her own page and
  // places an order on it through the panel's plaques,
  // end to end (Bug Sweep S-2, Dec 19, 2026): the wire
  // order functions stood built with no caller in the
  // app until this build wired the panel.
  testWidgets('A client opens a wire account and places '
      'an order on it end to end (Bug Sweep S-2)', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final Directory documents = _tempSaveFolder(tester);
    final MarketDataPack pack = const PackLoader().loadFromJsonString(
      File('assets/packs/pack-trial-era9.json').readAsStringSync(),
    );
    const GameDate today = GameDate(year: 2024, month: 6, day: 1);
    final GameEngine engine = _engineStandingAt(
      pack,
      date: today,
      headBroker: _eraBroker(ageYears: 40),
      assistant: _eraAssistant(),
    );
    final ClientAccountState account = ClientAccountState(
      clientID: 'barbara-striesand',
      joinedOn: const GameDate(year: 2020, month: 1, day: 4),
      standing: 60,
      cashCents: 100000000,
    );
    final ClientBookState book = ClientBookState(
      openedOn: const GameDate(year: 2020, month: 1, day: 4),
      difficulty: Difficulty.standard.rawValue,
      clients: <ClientAccountState>[account],
      pooled: PooledBookState(
        clientCount: 20,
        combinedFundsCents: 600000,
        standing: 60,
      ),
    );
    final FirmSession session = FirmSession(
      engine: engine,
      firmName: 'Test and Co.',
      firmID: 'firm-test00000009',
      services: SaveServices.inDirectory(documents),
    );
    session.clientBook = book;
    // The wire's gate (Decision 189): the firm's office
    // holds a broadband connection for the wire to run
    // on.
    session.house = seedHouseState(
      openedOn: const GameDate(year: 2020, month: 1, day: 4),
      headBrokerName: 'Elias Chen',
    )..fixtures.add(
      const OwnedFixture(
        fixtureID: 'broadband-connection',
        boughtOn: GameDate(year: 2020, month: 1, day: 4),
        pricePaidCents: 0,
        monthlyLeaseCents: 3995,
      ),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: ClientDetailPage(
          session: session,
          clientID: 'barbara-striesand',
        ),
      ),
    );
    await _settleUntil(
      tester,
      () => find.text('The Wire Account').evaluate().isNotEmpty,
    );
    final Finder detail = find.byType(ClientDetailPage);
    Finder onDetail(Finder matching) =>
        find.descendant(of: detail, matching: matching);
    await _scrollDetailTo(tester, onDetail(find.text('Open the Wire Account')));
    await tester.tap(onDetail(find.text('Open the Wire Account')));
    await tester.pumpAndSettle();
    expect(account.wireOpenedOn, today);

    // The order rows stand with the account open: the
    // first name's Buy plaque places the order through
    // the panel, and the holding and the cash move.
    final int cashBefore = account.cashCents;
    await _scrollDetailTo(tester, onDetail(find.text('Buy 10 Shares')).first);
    await tester.tap(onDetail(find.text('Buy 10 Shares')).first);
    await _settleUntilLong(
      tester,
      () => account.holdings['apex-lakes-railway']?.shares == 10,
    );
    expect(account.holdings['apex-lakes-railway']?.shares, 10);
    expect(account.cashCents, lessThan(cashBefore));
    // The era's zero charge: the cash moved by the trade
    // value alone, at the wire's own settlement — the
    // standing price reading the panel's gate itself
    // computes, read from the pack at the morning.
    final PricePoint point = pack.priceOf(
      'apex-lakes-railway',
      asOf: today,
    )!;
    expect(
      account.cashCents,
      cashBefore - point.closeEighths.settlementCents(shares: 10),
    );
  });

  // The connections charge their documented one-time
  // fees on the taking (Bug Sweep M-8, Dec 19, 2026):
  // broadband's $60 activation and dial-up's $25 setup,
  // once each, the figures the catalog's own source
  // notes carry (Decision 151).
  test('The connections charge their documented one-time '
      'fees on the taking (Bug Sweep M-8)', () {
    final MarketDataPack pack = const PackLoader().loadFromJsonString(
      File('assets/packs/starter-1926-h1.json').readAsStringSync(),
    );
    const GameDate today = GameDate(year: 2001, month: 1, day: 22);
    final GameEngine engine = _engineStandingAt(
      pack,
      date: today,
      headBroker: _eraBroker(ageYears: 40),
      assistant: _eraAssistant(),
    );
    final HouseState house = seedHouseState(
      openedOn: today,
      headBrokerName: 'Elias Chen',
    );
    final int cashBefore = engine.firmPortfolio.cashCents;
    final FixtureCatalogEntry broadband = fixtureCatalogEntry(
      'broadband-connection',
    )!;
    expect(broadband.activationCents, 6000);
    expect(
      buyFixture(engine: engine, house: house, entry: broadband, today: today),
      FixturePurchaseOutcome.bought,
    );
    expect(engine.firmPortfolio.cashCents, cashBefore - 6000);
    // Taken once: a second taking is refused and
    // charges nothing more.
    expect(
      buyFixture(engine: engine, house: house, entry: broadband, today: today),
      FixturePurchaseOutcome.alreadyOwned,
    );
    expect(engine.firmPortfolio.cashCents, cashBefore - 6000);
    final FixtureCatalogEntry dialUp = fixtureCatalogEntry(
      'internet-connection',
    )!;
    expect(dialUp.activationCents, 2500);
    expect(
      buyFixture(engine: engine, house: house, entry: dialUp, today: today),
      FixturePurchaseOutcome.bought,
    );
    expect(engine.firmPortfolio.cashCents, cashBefore - 6000 - 2500);
  });

  testWidgets('The century\u2019s close stands on Mockup 48: '
      'no changeover, the closing word, and the Legacy '
      'Report', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1440, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final Directory documents = _tempSaveFolder(tester);
    final MarketDataPack pack = const PackLoader().loadFromJsonString(
      File('assets/packs/starter-1926-h1.json').readAsStringSync(),
    );
    final SaveServices services = SaveServices.inDirectory(documents);
    final GameEngine engine = _engineStandingAt(
      pack,
      date: const GameDate(year: 2027, month: 1, day: 1),
      headBroker: _eraBroker(ageYears: 84),
      assistant: _eraAssistant(),
    );
    const GameDate opened = GameDate(year: 1926, month: 1, day: 2);
    final FirmSession session = FirmSession(
      engine: engine,
      firmName: 'Test and Co.',
      firmID: 'firm-century-close',
      services: services,
    );
    session.clientBook = ClientBookState(
      openedOn: opened,
      difficulty: 'standard',
      clients: <ClientAccountState>[],
      pooled: PooledBookState(
        clientCount: 20,
        combinedFundsCents: 600000,
        standing: 60,
      ),
    );
    session.messageTray = seedMessageTray(openedOn: opened);
    session.house = seedHouseState(
      openedOn: opened,
      headBrokerName: 'Elias Chen',
    );
    session.bankruptcy = BankruptcyState();
    session.circle = seedInnerCircle(openedOn: opened);
    session.era = EraState(
      eraIndex: 9,
      eraStartedOn: const GameDate(year: 2020, month: 1, day: 2),
      firmCashAtStartCents: 1000000,
      holdingsValueAtStartCents: 0,
    );
    session.ventures = VentureBookState(
      openedOn: opened,
      holdings: <VentureHolding>[
        VentureHolding(
          recordID: 'german-municipal-loan',
          committedCents: 500000,
          paidCents: 500000,
          valueCents: 375000,
          stagesLanded: 7,
          acceptedOn: const GameDate(year: 1927, month: 8, day: 8),
          settled: false,
        ),
        VentureHolding(
          recordID: 'young-loan',
          committedCents: 500000,
          paidCents: 500000,
          valueCents: 425000,
          stagesLanded: 21,
          acceptedOn: const GameDate(year: 1930, month: 6, day: 2),
          settled: false,
        ),
      ],
    );
    await tester.pumpWidget(
      MaterialApp(home: CenturyClosePage(session: session)),
    );
    await _settleUntilLong(
      tester,
      () => find
          .textContaining('The Legacy Report \u2014 The Century\u2019s Account')
          .evaluate()
          .isNotEmpty,
    );
    expect(find.text('The Century\u2019s Close'), findsOneWidget);
    expect(
      find.text('The Century Closes \u2022 December 2026'),
      findsOneWidget,
    );
    // No next-era panel and no move beat stand at this
    // close: the firm stands in its standing hands.
    expect(find.textContaining('Opens'), findsNothing);
    expect(find.text('The Move to the New Building'), findsNothing);
    // The closing word stands under its own heading.
    expect(find.text('The Assistant, at the Close'), findsOneWidget);
    expect(
      find.textContaining('The assistant is not leaving'),
      findsOneWidget,
    );
    // The feed stands at the close in Mockup 48's own
    // form: the totals row in its closing heading, the
    // no-carry-out line beneath it, the Young Loan's
    // stage reading Closed for the first time in the
    // line, and its closing stated in words.
    expect(find.text('Standing at the Close'), findsOneWidget);
    expect(
      find.textContaining('No record carries out of this book'),
      findsOneWidget,
    );
    expect(find.text('Closed'), findsWidgets);
    expect(
      find.textContaining(
        'The Young Loan\u2019s record stands closed in this book',
      ),
      findsOneWidget,
    );
    expect(
      find.textContaining(
        'The municipal loan stands as it has stood since 1963',
      ),
      findsOneWidget,
    );
    expect(
      find.textContaining('a final standing, and not an unfinished one'),
      findsWidgets,
    );
    // The Legacy Report stands beneath the era's card,
    // full width, in Era 9's words.
    expect(
      find.text('The Legacy Report \u2014 The Century\u2019s Account'),
      findsOneWidget,
    );
    expect(
      find.textContaining('Nine eras stand closed in the firm\u2019s book'),
      findsOneWidget,
    );
    // The footer's two plaques stand as drawn.
    expect(find.text('The Era Report Card'), findsOneWidget);
    expect(find.text('Your Firms'), findsOneWidget);
  });

  testWidgets('The Era 8 room stands redressed on Mockup '
      '45 v6, and the radio and television are doors to '
      'the news', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final Directory documents = _tempSaveFolder(tester);
    final MarketDataPack pack = const PackLoader().loadFromJsonString(
      File('assets/packs/starter-1926-h1.json').readAsStringSync(),
    );
    final SaveServices services = SaveServices.inDirectory(documents);
    const GameDate opened = GameDate(year: 1926, month: 1, day: 2);
    final GameEngine engine = _engineStandingAt(
      pack,
      date: const GameDate(year: 2012, month: 10, day: 5),
      headBroker: _eraBroker(ageYears: 40),
      assistant: _eraAssistant(),
    );
    final FirmSession session = FirmSession(
      engine: engine,
      firmName: 'Test and Co.',
      firmID: 'firm-era8-room',
      services: services,
    );
    session.clientBook = ClientBookState(
      openedOn: opened,
      difficulty: 'standard',
      clients: <ClientAccountState>[],
      pooled: PooledBookState(
        clientCount: 20,
        combinedFundsCents: 600000,
        standing: 60,
      ),
    );
    session.messageTray = seedMessageTray(openedOn: opened);
    session.house = seedHouseState(
      openedOn: opened,
      headBrokerName: 'Elias Chen',
    );
    session.house!.tickerForm = TickerForm.blackBox;
    session.house!.fixtures.add(
      const OwnedFixture(
        fixtureID: 'trans-lux',
        boughtOn: GameDate(year: 1926, month: 2, day: 1),
        pricePaidCents: 5000,
      ),
    );
    session.house!.fixtures.add(
      const OwnedFixture(
        fixtureID: 'radio-console',
        boughtOn: GameDate(year: 1950, month: 2, day: 1),
        pricePaidCents: 15000,
      ),
    );
    session.house!.fixtures.add(
      const OwnedFixture(
        fixtureID: 'television-console',
        boughtOn: GameDate(year: 1951, month: 3, day: 6),
        pricePaidCents: 37500,
      ),
    );
    session.house!.fixtures.add(
      const OwnedFixture(
        fixtureID: 'desk-workstation',
        boughtOn: GameDate(year: 1988, month: 2, day: 1),
        pricePaidCents: 0,
      ),
    );
    session.bankruptcy = BankruptcyState();
    session.circle = seedInnerCircle(openedOn: opened);
    session.era = EraState(
      eraIndex: 8,
      eraStartedOn: const GameDate(year: 2009, month: 1, day: 2),
      firmCashAtStartCents: 1000000,
      holdingsValueAtStartCents: 0,
    );
    unawaited(session.open());
    await _settleUntilLong(tester, () => _readOnlySavedFirm(documents) != null);
    await tester.pumpWidget(MaterialApp(home: OfficePage(session: session)));
    await tester.pumpAndSettle();
    // The room redressed (Decision 160): the display
    // board's modern face in the screen's seat, the radio
    // in its 2012 form on its table, and the personal
    // glass standing as dressing on the head desk.
    expect(
      find.byKey(const ValueKey<String>('room-display-board')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey<String>('room-trans-lux-screen')),
      findsNothing,
    );
    expect(
      find.byKey(const ValueKey<String>('room-radio-console')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey<String>('room-smartphone')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey<String>('room-tablet')),
      findsOneWidget,
    );
    // The News-Door Ruling: no door label stands open at
    // rest — the newspaper's label plate stands clear
    // until the hover or the focus raises it.
    final List<Opacity> plates = tester
        .widgetList<Opacity>(
          find.ancestor(
            of: find.text('The Newspaper'),
            matching: find.byType(Opacity),
          ),
        )
        .toList();
    expect(
      plates
          .map((Opacity opacity) => opacity.opacity)
          .reduce((double a, double b) => a < b ? a : b),
      0.0,
    );
    // The radio is a door to the news: pressing its face
    // opens the paper.
    await tester.tapAt(
      tester.getCenter(
        find.byKey(const ValueKey<String>('room-radio-console')),
      ),
    );
    await _settleUntilLong(
      tester,
      () => find.byType(NewspaperPage).evaluate().isNotEmpty,
    );
    expect(find.byType(NewspaperPage), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey<String>('paper-dismiss')));
    await tester.pumpAndSettle();
    expect(find.byType(NewspaperPage), findsNothing);
    // The television is a door to the news on the same
    // terms.
    await tester.tapAt(
      tester.getCenter(
        find.byKey(const ValueKey<String>('room-television-bracket')),
      ),
    );
    await _settleUntilLong(
      tester,
      () => find.byType(NewspaperPage).evaluate().isNotEmpty,
    );
    expect(find.byType(NewspaperPage), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey<String>('paper-dismiss')));
    await tester.pumpAndSettle();
    expect(find.byType(NewspaperPage), findsNothing);
  });

  testWidgets('The radio and the television are doors to '
      'the news in the old building as well', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final Directory documents = _tempSaveFolder(tester);
    final MarketDataPack pack = const PackLoader().loadFromJsonString(
      File('assets/packs/starter-1926-h1.json').readAsStringSync(),
    );
    final SaveServices services = SaveServices.inDirectory(documents);
    const GameDate opened = GameDate(year: 1926, month: 1, day: 2);
    final GameEngine engine = _engineStandingAt(
      pack,
      date: const GameDate(year: 1955, month: 6, day: 3),
      headBroker: _eraBroker(ageYears: 40),
      assistant: _eraAssistant(),
    );
    final FirmSession session = FirmSession(
      engine: engine,
      firmName: 'Test and Co.',
      firmID: 'firm-era3-news-doors',
      services: services,
    );
    session.clientBook = ClientBookState(
      openedOn: opened,
      difficulty: 'standard',
      clients: <ClientAccountState>[],
      pooled: PooledBookState(
        clientCount: 20,
        combinedFundsCents: 600000,
        standing: 60,
      ),
    );
    session.messageTray = seedMessageTray(openedOn: opened);
    session.house = seedHouseState(
      openedOn: opened,
      headBrokerName: 'Elias Chen',
    );
    session.house!.fixtures.add(
      const OwnedFixture(
        fixtureID: 'radio-console',
        boughtOn: GameDate(year: 1950, month: 2, day: 1),
        pricePaidCents: 15000,
      ),
    );
    session.house!.fixtures.add(
      const OwnedFixture(
        fixtureID: 'television-console',
        boughtOn: GameDate(year: 1951, month: 3, day: 6),
        pricePaidCents: 37500,
      ),
    );
    session.bankruptcy = BankruptcyState();
    session.circle = seedInnerCircle(openedOn: opened);
    session.era = EraState(
      eraIndex: 3,
      eraStartedOn: const GameDate(year: 1950, month: 1, day: 2),
      firmCashAtStartCents: 1000000,
      holdingsValueAtStartCents: 0,
    );
    unawaited(session.open());
    await _settleUntilLong(tester, () => _readOnlySavedFirm(documents) != null);
    await tester.pumpWidget(MaterialApp(home: OfficePage(session: session)));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey<String>('room-radio-console')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey<String>('room-television-console')),
      findsOneWidget,
    );
    // The radio opens the paper (the News-Door Ruling,
    // game-wide) — in this room the fifties tabletop set
    // on its stand, on the amendment's form keying.
    await tester.tapAt(
      tester.getCenter(
        find.byKey(const ValueKey<String>('room-radio-console')),
      ),
    );
    await _settleUntilLong(
      tester,
      () => find.byType(NewspaperPage).evaluate().isNotEmpty,
    );
    expect(find.byType(NewspaperPage), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey<String>('paper-dismiss')));
    await tester.pumpAndSettle();
    expect(find.byType(NewspaperPage), findsNothing);
    // The console television opens it on the same terms.
    await tester.tapAt(
      tester.getCenter(
        find.byKey(const ValueKey<String>('room-television-console')),
      ),
    );
    await _settleUntilLong(
      tester,
      () => find.byType(NewspaperPage).evaluate().isNotEmpty,
    );
    expect(find.byType(NewspaperPage), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey<String>('paper-dismiss')));
    await tester.pumpAndSettle();
    expect(find.byType(NewspaperPage), findsNothing);
  });

  // The radio and desk amendment (Dec 18, 2026; Mockup
  // 35 v6, Mockup 37 v9, Mockup 39 v5, Mockup 41 v5,
  // Mockup 43 v6, and Mockup 45 v6, each approved): the
  // one radio purchase takes each era's form in the built
  // rooms — the console in Era 2's room entire, the
  // fifties tabletop set on its stand in Era 3's, the
  // era's own set on the larger head desk through the new
  // building's first three eras, and the two-thousands
  // desktop set on its stand in Era 7's building — and in
  // every form the set stands as a face of the Newspaper
  // door, its press opening the paper from its own seat.
  testWidgets('The radio takes its era\u2019s form and seat '
      'across the rooms', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final Directory documents = _tempSaveFolder(tester);
    final MarketDataPack pack = const PackLoader().loadFromJsonString(
      File('assets/packs/starter-1926-h1.json').readAsStringSync(),
    );
    final SaveServices services = SaveServices.inDirectory(documents);
    const GameDate opened = GameDate(year: 1926, month: 1, day: 2);

    FirmSession sessionAt({
      required GameDate date,
      required int eraIndex,
      required GameDate eraStartedOn,
      required String firmID,
    }) {
      final GameEngine engine = _engineStandingAt(
        pack,
        date: date,
        headBroker: _eraBroker(ageYears: 40),
        assistant: _eraAssistant(),
      );
      final FirmSession session = FirmSession(
        engine: engine,
        firmName: 'Test and Co.',
        firmID: firmID,
        services: services,
      );
      session.clientBook = ClientBookState(
        openedOn: opened,
        difficulty: 'standard',
        clients: <ClientAccountState>[],
        pooled: PooledBookState(
          clientCount: 20,
          combinedFundsCents: 600000,
          standing: 60,
        ),
      );
      session.messageTray = seedMessageTray(openedOn: opened);
      session.house = seedHouseState(
        openedOn: opened,
        headBrokerName: 'Elias Chen',
      );
      session.house!.tickerForm = TickerForm.blackBox;
      session.house!.fixtures.add(
        const OwnedFixture(
          fixtureID: 'radio-console',
          boughtOn: GameDate(year: 1931, month: 2, day: 1),
          pricePaidCents: 15000,
        ),
      );
      session.bankruptcy = BankruptcyState();
      session.circle = seedInnerCircle(openedOn: opened);
      session.era = EraState(
        eraIndex: eraIndex,
        eraStartedOn: eraStartedOn,
        firmCashAtStartCents: 1000000,
        holdingsValueAtStartCents: 0,
      );
      return session;
    }

    bool firmSaved(String firmID) {
      final File file = File('${documents.path}/saves/$firmID.json');
      if (!file.existsSync()) {
        return false;
      }
      try {
        GameSave.fromJson(parseJson(file.readAsStringSync()));
        return true;
      } catch (_) {
        return false;
      }
    }

    // Stands the room of one era's morning, proves the set
    // stands in it and opens the paper from its own seat,
    // and returns the set's center height on the page —
    // the measure its seat is read by: the floor seats
    // stand low, the desk seat high.
    Future<double> roomAt({
      required GameDate date,
      required int eraIndex,
      required GameDate eraStartedOn,
      required String firmID,
    }) async {
      final FirmSession session = sessionAt(
        date: date,
        eraIndex: eraIndex,
        eraStartedOn: eraStartedOn,
        firmID: firmID,
      );
      unawaited(session.open());
      await _settleUntilLong(tester, () => firmSaved(firmID));
      await tester.pumpWidget(MaterialApp(home: OfficePage(session: session)));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey<String>('room-radio-console')),
        findsOneWidget,
      );
      await tester.tapAt(
        tester.getCenter(
          find.byKey(const ValueKey<String>('room-radio-console')),
        ),
      );
      await _settleUntilLong(
        tester,
        () => find.byType(NewspaperPage).evaluate().isNotEmpty,
      );
      expect(find.byType(NewspaperPage), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey<String>('paper-dismiss')));
      await tester.pumpAndSettle();
      expect(find.byType(NewspaperPage), findsNothing);
      return tester
          .getCenter(find.byKey(const ValueKey<String>('room-radio-console')))
          .dy;
    }

    // Era 2, 1941: the console stands in its seat beneath
    // the staff board, as it always stood.
    final double consoleSeat = await roomAt(
      date: const GameDate(year: 1941, month: 10, day: 15),
      eraIndex: 2,
      eraStartedOn: const GameDate(year: 1937, month: 1, day: 2),
      firmID: 'firm-amendment-era2',
    );
    // Era 3, 1955: the fifties tabletop set on its stand,
    // on the console seat's own footprint — the same floor
    // span, standing lower in it, its crown below the
    // console's crown as the seat plan and the final
    // painting stand it (Mockup 35 v12, the Final Office
    // Pass; the conforming build). The footprint's own
    // measures are pinned in the pass test below.
    final double tabletopSeat = await roomAt(
      date: const GameDate(year: 1955, month: 6, day: 3),
      eraIndex: 3,
      eraStartedOn: const GameDate(year: 1950, month: 1, day: 2),
      firmID: 'firm-amendment-era3',
    );
    expect(tabletopSeat, greaterThan(consoleSeat + 20));
    // Era 4, 1963: the set stands on the larger head
    // desk — its center well above the floor seat's, at
    // the desk's height.
    final double deskSeat = await roomAt(
      date: const GameDate(year: 1963, month: 10, day: 16),
      eraIndex: 4,
      eraStartedOn: const GameDate(year: 1963, month: 1, day: 2),
      firmID: 'firm-amendment-era4',
    );
    expect(deskSeat, lessThan(tabletopSeat - 40));
    // The larger desk's drawers work at their new
    // measures, on the Era 4 room standing: the top
    // drawer opens its egg.
    await tester.tap(find.byKey(const ValueKey<String>('room-drawer-0')));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey<String>('drawer-egg-dialog')),
      findsOneWidget,
    );
    expect(find.text('A Ticket Stub'), findsOneWidget);
    await tester.tap(find.text('Close the Drawer'));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey<String>('drawer-egg-dialog')),
      findsNothing,
    );
    // Era 5, 1975, and Era 6, 1995: the desk seat stands
    // at the one height, each era's own set upon it.
    final double era5Seat = await roomAt(
      date: const GameDate(year: 1975, month: 10, day: 15),
      eraIndex: 5,
      eraStartedOn: const GameDate(year: 1975, month: 1, day: 2),
      firmID: 'firm-amendment-era5',
    );
    expect(era5Seat, closeTo(deskSeat, 1.0));
    final double era6Seat = await roomAt(
      date: const GameDate(year: 1995, month: 6, day: 1),
      eraIndex: 6,
      eraStartedOn: const GameDate(year: 1988, month: 1, day: 2),
      firmID: 'firm-amendment-era6',
    );
    expect(era6Seat, closeTo(deskSeat, 1.0));
    // Era 7, 2005: the two-thousands set on its stand in
    // the console's seat — its center back down at the
    // floor seat's height, the desk at its standing
    // measure again.
    final double millenniumSeat = await roomAt(
      date: const GameDate(year: 2005, month: 6, day: 1),
      eraIndex: 7,
      eraStartedOn: const GameDate(year: 2000, month: 1, day: 2),
      firmID: 'firm-amendment-era7',
    );
    expect(millenniumSeat, greaterThan(deskSeat + 40));
  });

  // The Final Office Pass, carried into the built rooms
  // (the conforming build, Dec 20, 2026, on Gregory's
  // ruling of the same day): the five rooms whose final
  // paintings moved from the built standings now stand in
  // the game as the paintings stand them — Era 1's board
  // high beneath a shallow screen cabinet (Mockup 29
  // v13), Era 2's console in the Radio Seat Plan's seat
  // (Mockup 33 v5), Era 3's tabletop set on the same
  // footprint with the television at the board's right
  // edge (Mockup 35 v12), Era 5's back wall at Era 4's
  // built measures entire (Mockup 39 v6), and Era 6's
  // four workstations in the final painting's seats
  // (Mockup 41 v6). The measures are read off the page:
  // the doors' anchors stand on their regions, and the
  // fixtures carry their keys.
  testWidgets('The Final Office Pass standings hold in the '
      'built rooms', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final Directory documents = _tempSaveFolder(tester);
    final MarketDataPack pack = const PackLoader().loadFromJsonString(
      File('assets/packs/starter-1926-h1.json').readAsStringSync(),
    );
    final SaveServices services = SaveServices.inDirectory(documents);
    const GameDate opened = GameDate(year: 1926, month: 1, day: 2);

    bool firmSaved(String firmID) {
      final File file = File('${documents.path}/saves/$firmID.json');
      if (!file.existsSync()) {
        return false;
      }
      try {
        GameSave.fromJson(parseJson(file.readAsStringSync()));
        return true;
      } catch (_) {
        return false;
      }
    }

    Rect rectOf(String key) =>
        tester.getRect(find.byKey(ValueKey<String>(key)));

    // Stands one morning's room and reads the measures of
    // the furniture standing in it, by their keys.
    Future<Map<String, Rect>> roomRects({
      required GameDate date,
      required int eraIndex,
      required GameDate eraStartedOn,
      required String firmID,
      required List<OwnedFixture> fixtures,
      bool blackBox = false,
    }) async {
      final GameEngine engine = _engineStandingAt(
        pack,
        date: date,
        headBroker: _eraBroker(ageYears: 40),
        assistant: _eraAssistant(),
      );
      final FirmSession session = FirmSession(
        engine: engine,
        firmName: 'Test and Co.',
        firmID: firmID,
        services: services,
      );
      session.clientBook = ClientBookState(
        openedOn: opened,
        difficulty: 'standard',
        clients: <ClientAccountState>[],
        pooled: PooledBookState(
          clientCount: 20,
          combinedFundsCents: 600000,
          standing: 60,
        ),
      );
      session.messageTray = seedMessageTray(openedOn: opened);
      session.house = seedHouseState(
        openedOn: opened,
        headBrokerName: 'Elias Chen',
      );
      if (blackBox) {
        session.house!.tickerForm = TickerForm.blackBox;
      }
      session.house!.fixtures.addAll(fixtures);
      session.bankruptcy = BankruptcyState();
      session.circle = seedInnerCircle(openedOn: opened);
      session.era = EraState(
        eraIndex: eraIndex,
        eraStartedOn: eraStartedOn,
        firmCashAtStartCents: 1000000,
        holdingsValueAtStartCents: 0,
      );
      unawaited(session.open());
      await _settleUntilLong(tester, () => firmSaved(firmID));
      await tester.pumpWidget(MaterialApp(home: OfficePage(session: session)));
      await tester.pumpAndSettle();
      final Map<String, Rect> rects = <String, Rect>{};
      for (final String key in <String>[
        'room-door-exit',
        'room-door-staffing',
        'room-trans-lux-screen',
        'room-quotations-board',
        'room-radio-console',
        'room-television-console',
        'room-workstation-1',
        'room-workstation-2',
        'room-workstation-3',
        'room-workstation-4',
      ]) {
        if (find.byKey(ValueKey<String>(key)).evaluate().isNotEmpty) {
          rects[key] = rectOf(key);
        }
      }
      return rects;
    }

    const OwnedFixture transLux = OwnedFixture(
      fixtureID: 'trans-lux',
      boughtOn: GameDate(year: 1927, month: 2, day: 2),
      pricePaidCents: 0,
      monthlyLeaseCents: 5000,
    );
    const OwnedFixture radio = OwnedFixture(
      fixtureID: 'radio-console',
      boughtOn: GameDate(year: 1931, month: 2, day: 1),
      pricePaidCents: 15000,
    );
    const OwnedFixture television = OwnedFixture(
      fixtureID: 'television-console',
      boughtOn: GameDate(year: 1951, month: 3, day: 6),
      pricePaidCents: 37500,
    );

    // Era 1, 1927 (Mockup 29 v13): the cabinet stands as
    // a shallow band over a board hung high, its two
    // lines of print entire inside the glass, and the
    // radio's seat stands empty — no set before 1931.
    final Map<String, Rect> era1 = await roomRects(
      date: const GameDate(year: 1927, month: 10, day: 15),
      eraIndex: 1,
      eraStartedOn: opened,
      firmID: 'firm-pass-era1',
      fixtures: const <OwnedFixture>[transLux],
    );
    final Rect screen1 = era1['room-trans-lux-screen']!;
    final Rect board1 = era1['room-quotations-board']!;
    expect(era1.containsKey('room-radio-console'), isFalse);
    expect(screen1.height, lessThanOrEqualTo(0.65 * board1.height));
    final double gap1 = board1.top - screen1.bottom;
    expect(gap1, greaterThanOrEqualTo(-0.005 * board1.height * 3));
    expect(gap1, lessThanOrEqualTo(0.03 * board1.height));
    for (final Element text in find
        .descendant(
          of: find.byKey(const ValueKey<String>('room-trans-lux-screen')),
          matching: find.byType(Text),
        )
        .evaluate()) {
      final Rect textRect = tester.getRect(find.byWidget(text.widget));
      expect(textRect.left, greaterThanOrEqualTo(screen1.left + 1));
      expect(textRect.right, lessThanOrEqualTo(screen1.right - 1));
      expect(textRect.top, greaterThanOrEqualTo(screen1.top + 1));
      expect(textRect.bottom, lessThanOrEqualTo(screen1.bottom - 1));
    }

    // Era 2, 1941 (Mockup 33 v5): the console in the
    // Radio Seat Plan's seat, on the plan's four-point
    // check — the frame line, the swing, the board's
    // foot, and the floor. The scene's height is read
    // off the exit door's own measure (its 0.90 of the
    // scene), the yardstick the checks are stated in.
    final Map<String, Rect> era2 = await roomRects(
      date: const GameDate(year: 1941, month: 10, day: 15),
      eraIndex: 2,
      eraStartedOn: const GameDate(year: 1937, month: 1, day: 2),
      firmID: 'firm-pass-era2',
      fixtures: const <OwnedFixture>[transLux, radio],
      blackBox: true,
    );
    final Rect exit2 = era2['room-door-exit']!;
    final Rect staff2 = era2['room-door-staffing']!;
    final Rect set2 = era2['room-radio-console']!;
    final double sceneH = exit2.height / 0.90;
    // 1. The frame line: no part of the set stands left
    // of the door frame's outer right edge.
    expect(set2.left, greaterThanOrEqualTo(exit2.right - 1));
    // 2. The swing: the floor strip before the doorway,
    // from the frame to the set's own floor line, stands
    // empty of the set.
    final Rect doorwayStrip = Rect.fromLTRB(
      exit2.left,
      exit2.top,
      exit2.right,
      set2.bottom,
    );
    expect(set2.overlaps(doorwayStrip), isFalse);
    // 3. The board's foot: clean wall between the risen
    // board's foot and the set's crown — the painting's
    // 0.080 of the scene, and never less than 0.05.
    expect(staff2.bottom, lessThanOrEqualTo(set2.top - 0.05 * sceneH));
    // 4. The floor: the set's feet stand on the
    // floorboards, below the doorway's own foot.
    expect(set2.bottom, greaterThanOrEqualTo(exit2.bottom + 0.03 * sceneH));

    // Era 3, 1955 (Mockup 35 v12): the tabletop set on
    // its stand on the console seat's own footprint —
    // the same left edge, the same width, the same floor
    // line — its crown lower in the seat; and the
    // television against the right wall at the board's
    // right edge.
    final Map<String, Rect> era3 = await roomRects(
      date: const GameDate(year: 1955, month: 10, day: 12),
      eraIndex: 3,
      eraStartedOn: const GameDate(year: 1950, month: 1, day: 2),
      firmID: 'firm-pass-era3',
      fixtures: const <OwnedFixture>[transLux, radio, television],
      blackBox: true,
    );
    final Rect set3 = era3['room-radio-console']!;
    final Rect board3 = era3['room-quotations-board']!;
    final Rect tv3 = era3['room-television-console']!;
    expect(set3.left, closeTo(set2.left, 1.0));
    expect(set3.width, closeTo(set2.width, 1.0));
    expect(set3.bottom, closeTo(set2.bottom, 1.0));
    expect(set3.top, greaterThan(set2.top + 0.05 * sceneH));
    final double sceneW = exit2.width / 0.184;
    expect(tv3.left, greaterThanOrEqualTo(board3.right - 0.03 * sceneW));
    expect(tv3.center.dx, greaterThan(board3.center.dx));
    expect(tv3.right, lessThanOrEqualTo(exit2.left + sceneW + 1));

    // Eras 4, 5, and 6 (Mockups 37 v9, 39 v6, 41 v6):
    // one back wall at Era 4's built measures entire —
    // the screen, the board, and the staff board at the
    // same measures on a morning of each era, Era 5
    // standing exactly as Era 4 built it and Era 6
    // carrying Era 5's room.
    Future<Map<String, Rect>> backWall({
      required GameDate date,
      required int eraIndex,
      required GameDate eraStartedOn,
      required String firmID,
      List<OwnedFixture> extra = const <OwnedFixture>[],
    }) {
      return roomRects(
        date: date,
        eraIndex: eraIndex,
        eraStartedOn: eraStartedOn,
        firmID: firmID,
        fixtures: <OwnedFixture>[transLux, radio, television, ...extra],
        blackBox: true,
      );
    }

    final Map<String, Rect> era4 = await backWall(
      date: const GameDate(year: 1970, month: 6, day: 1),
      eraIndex: 4,
      eraStartedOn: const GameDate(year: 1963, month: 1, day: 2),
      firmID: 'firm-pass-era4',
    );
    final Map<String, Rect> era5 = await backWall(
      date: const GameDate(year: 1975, month: 10, day: 15),
      eraIndex: 5,
      eraStartedOn: const GameDate(year: 1975, month: 1, day: 2),
      firmID: 'firm-pass-era5',
    );
    for (final String key in <String>[
      'room-trans-lux-screen',
      'room-quotations-board',
      'room-door-staffing',
    ]) {
      expect(era5[key]!.left, closeTo(era4[key]!.left, 1.0));
      expect(era5[key]!.top, closeTo(era4[key]!.top, 1.0));
      expect(era5[key]!.width, closeTo(era4[key]!.width, 1.0));
      expect(era5[key]!.height, closeTo(era4[key]!.height, 1.0));
    }

    // Era 6, 1995 (Mockup 41 v6): the back wall stands
    // as Era 5's room carries it, and the four
    // workstations stand in the final painting's seats —
    // the first on the second broker's desk, the second
    // and third side by side on the first broker's desk,
    // and the fourth on the head desk at the retired
    // black box's ground.
    final Map<String, Rect> era6 = await backWall(
      date: const GameDate(year: 1995, month: 6, day: 1),
      eraIndex: 6,
      eraStartedOn: const GameDate(year: 1988, month: 1, day: 2),
      firmID: 'firm-pass-era6',
      extra: const <OwnedFixture>[
        OwnedFixture(
          fixtureID: 'desk-workstation',
          boughtOn: GameDate(year: 1988, month: 2, day: 1),
          pricePaidCents: 0,
        ),
        OwnedFixture(
          fixtureID: 'desk-workstation-second',
          boughtOn: GameDate(year: 1989, month: 2, day: 1),
          pricePaidCents: 0,
        ),
        OwnedFixture(
          fixtureID: 'desk-workstation-third',
          boughtOn: GameDate(year: 1990, month: 2, day: 1),
          pricePaidCents: 0,
        ),
        OwnedFixture(
          fixtureID: 'desk-workstation-fourth',
          boughtOn: GameDate(year: 1991, month: 2, day: 1),
          pricePaidCents: 0,
        ),
      ],
    );
    for (final String key in <String>[
      'room-trans-lux-screen',
      'room-quotations-board',
      'room-door-staffing',
    ]) {
      expect(era6[key]!.left, closeTo(era5[key]!.left, 1.0));
      expect(era6[key]!.top, closeTo(era5[key]!.top, 1.0));
      expect(era6[key]!.width, closeTo(era5[key]!.width, 1.0));
      expect(era6[key]!.height, closeTo(era5[key]!.height, 1.0));
    }
    final Rect ws1 = era6['room-workstation-1']!;
    final Rect ws2 = era6['room-workstation-2']!;
    final Rect ws3 = era6['room-workstation-3']!;
    final Rect ws4 = era6['room-workstation-4']!;
    // The brokers' screens stand on their desks' tops,
    // at the one line.
    expect(ws2.bottom, closeTo(ws1.bottom, 1.0));
    expect(ws3.bottom, closeTo(ws1.bottom, 1.0));
    // The pair stands side by side on the first desk,
    // left of the second desk's screen, without overlap.
    expect(ws2.center.dx, lessThan(ws1.center.dx));
    expect(ws3.center.dx, lessThan(ws1.center.dx));
    expect(ws2.right, lessThanOrEqualTo(ws3.left + 1));
    // The fourth stands on the head desk: its feet on
    // the lower surface, at the black box's ground left
    // of the brokers' row.
    expect(ws4.bottom, greaterThan(ws1.bottom + 0.05 * sceneH));
    expect(ws4.center.dx, lessThan(ws2.center.dx));
  });

  // The 0.16.x encyclopedia machinery (Decisions 241 to 252):
  // the book in its content pack, the contents surface in both
  // forms, the wiki form with its history face, the growth of
  // entries, the advantage standing, and the Settings choice
  // that governs it. Fixture books stand in the trial form, as
  // the line's other fixtures do; the seed book test reads the
  // bundled pack itself.
  EncyclopediaEntryRecord encyclopediaFixtureEntry({
    required String term,
    EncyclopediaStanding standing = EncyclopediaStanding.summaryComplete,
    List<List<EncyclopediaTextSpan>>? articleParagraphs,
    List<String> sources = const <String>['Fixture Source, Jan 1930'],
    bool sourcesStandingEmpty = false,
    int era = 1,
    String subject = 'Offerings and Syndicates',
    bool advantageBearing = false,
    List<EncyclopediaGrowthSection> growthSections =
        const <EncyclopediaGrowthSection>[],
  }) {
    return EncyclopediaEntryRecord(
      term: term,
      summary: 'The fixture summary of $term.',
      standing: standing,
      articleParagraphs: articleParagraphs,
      sources: sources,
      sourcesStandingEmpty: sourcesStandingEmpty,
      era: era,
      subject: subject,
      advantageBearing: advantageBearing,
      growthSections: growthSections,
    );
  }

  EncyclopediaEntryRecord growthFixtureEntry() {
    return encyclopediaFixtureEntry(
      term: 'Options',
      subject: 'Instruments and the Trading Desk',
      growthSections: <EncyclopediaGrowthSection>[
        EncyclopediaGrowthSection(
          date: const GameDate(year: 1973, month: 4, day: 26),
          heading: 'Listed Options',
          paragraphs: <List<EncyclopediaTextSpan>>[
            <EncyclopediaTextSpan>[
              EncyclopediaTextSpan.text(
                'The exchange for listed options opened.',
              ),
            ],
          ],
        ),
        EncyclopediaGrowthSection(
          date: const GameDate(year: 2008, month: 9, day: 15),
          heading: 'The Crisis Lesson',
          paragraphs: <List<EncyclopediaTextSpan>>[
            <EncyclopediaTextSpan>[
              EncyclopediaTextSpan.text('The crisis taught its lesson.'),
            ],
          ],
          advantageBearing: true,
        ),
      ],
    );
  }

  testWidgets('The book loads from its own content pack, ten '
      'entries standing', (WidgetTester tester) async {
    await tester.runAsync(() async {
      await reloadStandingEncyclopediaBook();
    });
    expect(standingEncyclopediaEntries(), hasLength(10));
    expect(encyclopediaEntryFor('Employees')!.hasFullArticle, isTrue);
    expect(
      encyclopediaEntryFor('Employees')!.sources,
      <String>[
        "Moody's Manual, 1926",
        'Commercial and Financial Chronicle, Oct 1926',
      ],
    );
    expect(encyclopediaEntryFor('Dividend')!.sourcesStandingEmpty, isTrue);
    expect(encyclopediaEntryFor('Headquarters'), isNull);
    expect(
      standingEncyclopediaEntries()
          .where(
            (EncyclopediaEntry entry) =>
                entry.standing == EncyclopediaStanding.summaryComplete,
          )
          .length,
      9,
    );
  });

  testWidgets('The contents surface stands in the book form with '
      'browse, search, and standings in words', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.runAsync(() async {
      await reloadStandingEncyclopediaBook();
    });

    await tester.pumpWidget(
      MaterialApp(
        home: EncyclopediaContentsPage(
          date: const GameDate(year: 1935, month: 10, day: 9),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Browse by Subject'), findsOneWidget);
    expect(find.text('Browse by Era'), findsOneWidget);
    expect(find.text('Search the Encyclopedia'), findsOneWidget);
    expect(find.text('Search every entry, in every era.'), findsOneWidget);
    expect(
      find.text('Every entry stands open in every era. The book '
          'holds nothing back.'),
      findsOneWidget,
    );
    expect(
      find.byKey(
        const ValueKey<String>('encyclopedia-contents-row-Dividend'),
      ),
      findsOneWidget,
    );
    expect(find.text('Summary Complete'), findsWidgets);
    expect(find.text('Full Article'), findsOneWidget);
    expect(find.textContaining('in preparation'), findsNothing);

    // Search narrows the contents to the word's own entries.
    await tester.enterText(
      find.byKey(const ValueKey<String>('encyclopedia-search-field')),
      'syndicate',
    );
    await tester.pumpAndSettle();
    expect(
      find.byKey(
        const ValueKey<String>('encyclopedia-contents-row-Syndicate'),
      ),
      findsOneWidget,
    );
    expect(
      find.byKey(
        const ValueKey<String>('encyclopedia-contents-row-Dividend'),
      ),
      findsNothing,
    );
  });

  testWidgets('The contents surface stands in the wiki form after '
      'the turn, with the sidebar furniture', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.runAsync(() async {
      await reloadStandingEncyclopediaBook();
    });

    await tester.pumpWidget(
      MaterialApp(
        home: EncyclopediaContentsPage(
          date: const GameDate(year: 2005, month: 10, day: 12),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('The GameWiki'), findsWidgets);
    expect(find.text('Contents A to Z'), findsOneWidget);
    expect(find.text('Credits and Sources'), findsOneWidget);
    expect(
      find.byKey(const ValueKey<String>('gamewiki-search-field')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey<String>('encyclopedia-search-field')),
      findsOneWidget,
    );
  });

  test('The form turns on the in-game date after 2001', () {
    expect(
      encyclopediaFormForDate(
        const GameDate(year: 2001, month: 12, day: 31),
      ),
      EncyclopediaForm.book,
    );
    expect(
      encyclopediaFormForDate(const GameDate(year: 2002, month: 1, day: 1)),
      EncyclopediaForm.wiki,
    );
    expect(
      encyclopediaFormForDate(
        const GameDate(year: 2005, month: 10, day: 12),
      ),
      EncyclopediaForm.wiki,
    );
  });

  test('Growth sections appear as their dates pass, and an '
      'advantage-bearing section rides the standing', () {
    final EncyclopediaEntry entry = EncyclopediaEntry.fromRecord(
      growthFixtureEntry(),
    );
    addTearDown(() {
      standingEncyclopediaForesightMode = EncyclopediaForesightMode.timed;
    });

    standingEncyclopediaForesightMode = EncyclopediaForesightMode.timed;
    expect(
      visibleGrowthSections(
        entry,
        const GameDate(year: 1930, month: 1, day: 5),
      ),
      isEmpty,
    );
    expect(
      visibleGrowthSections(
        entry,
        const GameDate(year: 1980, month: 5, day: 4),
      ).map((EncyclopediaGrowth growth) => growth.heading),
      <String>['Listed Options'],
    );
    // The advantage-bearing section stands back before its
    // date under Timed, and stands open under All at Once.
    expect(
      visibleGrowthSections(
        entry,
        const GameDate(year: 2005, month: 10, day: 12),
      ).map((EncyclopediaGrowth growth) => growth.heading),
      <String>['Listed Options'],
    );
    standingEncyclopediaForesightMode =
        EncyclopediaForesightMode.allAtOnce;
    expect(
      visibleGrowthSections(
        entry,
        const GameDate(year: 2005, month: 10, day: 12),
      ).map((EncyclopediaGrowth growth) => growth.heading),
      <String>['Listed Options', 'The Crisis Lesson'],
    );
    expect(
      visibleGrowthSections(
        entry,
        const GameDate(year: 2010, month: 1, day: 4),
      ).map((EncyclopediaGrowth growth) => growth.heading),
      <String>['Listed Options', 'The Crisis Lesson'],
    );
  });

  testWidgets('An advantage-bearing entry stands back under Timed '
      'and open under All at Once', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    addTearDown(() {
      standingEncyclopediaForesightMode = EncyclopediaForesightMode.timed;
    });
    standEncyclopediaBook(<EncyclopediaEntryRecord>[
      encyclopediaFixtureEntry(term: 'Dividend'),
      encyclopediaFixtureEntry(
        term: 'Credit Default Swap',
        era: 8,
        subject: 'Instruments and the Trading Desk',
        advantageBearing: true,
        sources: const <String>[],
        sourcesStandingEmpty: true,
      ),
    ]);

    standingEncyclopediaForesightMode = EncyclopediaForesightMode.timed;
    await tester.pumpWidget(
      MaterialApp(
        home: EncyclopediaContentsPage(
          date: const GameDate(year: 1930, month: 1, day: 5),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      find.byKey(
        const ValueKey<String>('encyclopedia-contents-row-Dividend'),
      ),
      findsOneWidget,
    );
    expect(
      find.byKey(
        const ValueKey<String>(
          'encyclopedia-contents-row-Credit Default Swap',
        ),
      ),
      findsNothing,
    );
    expect(
      find.textContaining('appear at their era under the Timed standing'),
      findsOneWidget,
    );

    standingEncyclopediaForesightMode =
        EncyclopediaForesightMode.allAtOnce;
    await tester.pumpWidget(
      MaterialApp(
        home: EncyclopediaContentsPage(
          date: const GameDate(year: 1930, month: 1, day: 5),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      find.byKey(
        const ValueKey<String>(
          'encyclopedia-contents-row-Credit Default Swap',
        ),
      ),
      findsOneWidget,
    );
  });

  testWidgets('The book article page carries the growth standing '
      'on the morning', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final EncyclopediaEntry entry = EncyclopediaEntry.fromRecord(
      growthFixtureEntry(),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: EncyclopediaArticlePage(
          entry: entry,
          date: const GameDate(year: 1930, month: 1, day: 5),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('Listed Options'), findsNothing);

    await tester.pumpWidget(
      MaterialApp(
        home: EncyclopediaArticlePage(
          entry: entry,
          date: const GameDate(year: 1980, month: 5, day: 4),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Listed Options (Added 1973)'), findsOneWidget);
  });

  testWidgets('The wiki article page carries its contents box and '
      'its history face', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    standEncyclopediaBook(<EncyclopediaEntryRecord>[growthFixtureEntry()]);
    final EncyclopediaEntry entry = EncyclopediaEntry.fromRecord(
      growthFixtureEntry(),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: EncyclopediaArticlePage(
          entry: entry,
          date: const GameDate(year: 2005, month: 10, day: 12),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(EncyclopediaWikiArticlePage), findsOneWidget);
    expect(
      find.byKey(const ValueKey<String>('gamewiki-contents-box')),
      findsOneWidget,
    );
    expect(find.text('Listed Options (Added 1973)'), findsWidgets);

    await tester.tap(find.text('History'));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey<String>('gamewiki-history-face')),
      findsOneWidget,
    );
    expect(
      find.textContaining('standing on this morning'),
      findsWidgets,
    );
    expect(find.textContaining('Wikipedia'), findsNothing);
  });

  testWidgets('A summary-complete entry states its standing and '
      'its empty source list plainly', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final EncyclopediaEntry entry = EncyclopediaEntry.fromRecord(
      encyclopediaFixtureEntry(
        term: 'Dividend',
        sources: const <String>[],
        sourcesStandingEmpty: true,
      ),
    );

    await tester.pumpWidget(
      MaterialApp(home: EncyclopediaArticlePage(entry: entry, date: const GameDate(year: 1935, month: 10, day: 9))),
    );
    await tester.pumpAndSettle();
    expect(
      find.textContaining('This entry stands complete at summary length'),
      findsOneWidget,
    );
    expect(
      find.textContaining('source list for this entry stands empty'),
      findsOneWidget,
    );
    expect(find.textContaining('in preparation'), findsNothing);
  });

  testWidgets('The Encyclopedia choice on Settings persists in '
      'the preferences', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    addTearDown(() {
      standingEncyclopediaForesightMode = EncyclopediaForesightMode.timed;
    });

    final Directory documents = _tempSaveFolder(tester);

    await tester.pumpWidget(const StocksDynastyApp());
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();

    await tester.drag(find.byType(ListView), const Offset(0, -900));
    await tester.pumpAndSettle();
    expect(find.text('The Encyclopedia'), findsOneWidget);
    expect(find.text('Advantage-Bearing Entries'), findsOneWidget);
    await tester.ensureVisible(find.text('All at Once'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ElevatedButton, 'All at Once'));
    await tester.pumpAndSettle();
    expect(
      standingEncyclopediaForesightMode,
      EncyclopediaForesightMode.allAtOnce,
    );

    final File preferencesFile = File('${documents.path}/preferences.json');
    await _settleUntil(tester, preferencesFile.existsSync);
    await tester.runAsync(() async {
      final EncyclopediaForesightMode mode =
          await AppPreferences.inDirectory(documents)
              .encyclopediaForesightMode();
      expect(mode, EncyclopediaForesightMode.allAtOnce);
    });
  });

  testWidgets('The New Issues Desk carries its dotted link and '
      'its first-layer line', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.runAsync(() async {
      await reloadStandingEncyclopediaBook();
    });
    final Directory documents = _tempSaveFolder(tester);
    final GameEngine engine = _foundingEngine(_offeringFixturePack());
    engine.clock.moveTo(const GameDate(year: 1928, month: 10, day: 10));
    final FirmSession session = FirmSession(
      engine: engine,
      firmName: 'Chen & Co.',
      firmID: 'firm-test-encyclopedia-desk',
      services: SaveServices.inDirectory(documents),
    );
    session.offerings = seedOfferingBook(
      openedOn: const GameDate(year: 1928, month: 9, day: 28),
    );
    session.clientBook = _offeringClientBook(
      const GameDate(year: 1928, month: 9, day: 28),
    );
    await tester.pumpWidget(
      MaterialApp(home: NewIssuesDeskPage(session: session)),
    );
    await tester.pumpAndSettle();
    expect(find.byType(NewIssuesDeskPage), findsOneWidget);
    // The audit's first-layer line stands on the desk
    // (Decision 251).
    expect(find.byType(InMomentHelpLine), findsOneWidget);
    expect(
      find.textContaining('New issues stand here as the record '
          'announces them'),
      findsOneWidget,
    );
    // The fixed ticket's allotment line leads with the covered
    // concept as its dotted link (Decision 246).
    final Finder allotment = find.descendant(
      of: find.byType(NewIssuesDeskPage),
      matching: find.byType(EncyclopediaLink),
    );
    expect(allotment, findsWidgets);
    expect(
      find.descendant(
        of: find.byType(NewIssuesDeskPage),
        matching: find.text('Allotted Participation'),
      ),
      findsWidgets,
    );
  });

  // The Dec 23, 2026 sweep fix build (0.17.x): the seven
  // findings of BUG-SWEEP-2026-12-23-v1, each with its proof.
  // M-1's proofs stand in the data package's offering loader
  // tests; M-3's stands as the whole-tree scan the report
  // names, over the rendered strings of the app tree.

  testWidgets('A founding pack\u2019s entries replace the '
      'standing book\u2019s overrides, never accumulate '
      '(Bug Sweep M-2)', (WidgetTester tester) async {
    await tester.runAsync(() async {
      await reloadStandingEncyclopediaBook();
    });
    // The bundled book stands entire: ten entries, Dividend
    // in the book's own words.
    expect(standingEncyclopediaEntries(), hasLength(10));
    final String bookSummary = encyclopediaEntryFor('Dividend')!.summary;
    // A first pack stands its own Dividend and a term of
    // its own over the book.
    applyPackEntriesToStandingBook(<EncyclopediaEntryRecord>[
      encyclopediaFixtureEntry(term: 'Dividend'),
      encyclopediaFixtureEntry(term: 'Pack Only Term'),
    ]);
    expect(
      encyclopediaEntryFor('Dividend')!.summary,
      'The fixture summary of Dividend.',
    );
    expect(encyclopediaEntryFor('Pack Only Term'), isNotNull);
    // A second founding, on a pack carrying nothing, stands
    // the book from the book pack alone: the first pack's
    // override and its own term are gone entire.
    applyPackEntriesToStandingBook(const <EncyclopediaEntryRecord>[]);
    expect(encyclopediaEntryFor('Pack Only Term'), isNull);
    expect(encyclopediaEntryFor('Dividend')!.summary, bookSummary);
    expect(standingEncyclopediaEntries(), hasLength(10));
  });

  testWidgets('A book that cannot be read states its failure '
      'on the contents surface (Bug Sweep N-3)',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.runAsync(() async {
      await reloadStandingEncyclopediaBook();
    });
    expect(encyclopediaBookLoadFailed(), isFalse);
    // A fresh run's book stands empty before its first
    // load: stand it empty, as a new app's book stands.
    standEncyclopediaBook(const <EncyclopediaEntryRecord>[]);
    // The book asset's read fails: the load completes, the
    // book stands empty, and the failure stands recorded.
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMessageHandler('flutter/assets', (
      ByteData? message,
    ) async {
      final String key = utf8.decode(
        message!.buffer.asUint8List(
          message.offsetInBytes,
          message.lengthInBytes,
        ),
      );
      return key == kEncyclopediaBookAsset ? null : ByteData(0);
    });
    await tester.runAsync(() async {
      await reloadStandingEncyclopediaBook();
    });
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMessageHandler('flutter/assets', null);
    expect(encyclopediaBookLoadFailed(), isTrue);
    expect(standingEncyclopediaEntries(), isEmpty);
    await tester.pumpWidget(
      MaterialApp(
        home: EncyclopediaContentsPage(
          date: const GameDate(year: 1935, month: 10, day: 9),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      find.text('The book could not be read. It will be offered '
          'again at the next founding.'),
      findsOneWidget,
    );
    expect(find.textContaining('holds nothing back'), findsNothing);
    // The book reads again at the next load, and the
    // failure clears with it.
    await tester.runAsync(() async {
      await reloadStandingEncyclopediaBook();
    });
    expect(encyclopediaBookLoadFailed(), isFalse);
    expect(standingEncyclopediaEntries(), hasLength(10));
  });

  test('The options house limit refuses in the desk\u2019s own '
      'words at both sites (Bug Sweep M-4)', () {
    final MarketDataPack pack = MarketDataPack(
      packID: 'sweep-fix-options-fixture',
      packVersion: 1,
      companies: <Company>[
        Company(
          id: 'fixture-xerox',
          name: 'Xerox',
          eraAbbreviation: 'XRX',
          eraAbbreviationVerification: VerificationStatus.placeholder,
          modernSymbol: null,
          modernSymbolVerification: VerificationStatus.placeholder,
          industry: 'Testing',
          listingDate: const GameDate(year: 1926, month: 1, day: 1),
          delisting: null,
          note: 'Test fixture.',
        ),
      ],
      series: <PriceSeries>[
        PriceSeries(
          companyID: 'fixture-xerox',
          points: <PricePoint>[
            for (final GameDate day in <GameDate>[
              const GameDate(year: 1974, month: 5, day: 6),
              const GameDate(year: 1974, month: 5, day: 13),
              const GameDate(year: 1974, month: 5, day: 20),
              const GameDate(year: 1974, month: 5, day: 27),
              const GameDate(year: 1974, month: 6, day: 3),
            ])
              PricePoint(
                date: day,
                closeEighths: const PriceEighths(160),
                verification: VerificationStatus.placeholder,
              ),
          ],
        ),
      ],
      events: const <MarketEvent>[],
      dataStatus: VerificationStatus.placeholder,
    );
    final GameEngine engine = _foundingEngine(pack);
    engine.firmPortfolio.creditCash(50000000);
    const GameDate today = GameDate(year: 1974, month: 6, day: 3);
    final GameDate expiry =
        optionsExpiriesOn(today, companyKey: 'fixture-xerox').first;
    final List<OptionsPosition> positions = <OptionsPosition>[];
    // The fresh-purchase site: more than the limit at once.
    final OptionsTradeResult fresh = optionsBuyCall(
      engine: engine,
      positions: positions,
      companyID: 'fixture-xerox',
      strikeCents: 2000,
      expiryMonth: expiry,
      contracts: kOptionsPositionLimitContracts + 1,
      today: today,
    );
    expect(fresh.done, isFalse);
    expect(
      fresh.message,
      'The house limit on one position stands reached.',
    );
    expect(positions, isEmpty);
    // The standing-position site: a held sixty, sixty more.
    final OptionsTradeResult first = optionsBuyCall(
      engine: engine,
      positions: positions,
      companyID: 'fixture-xerox',
      strikeCents: 2000,
      expiryMonth: expiry,
      contracts: 60,
      today: today,
    );
    expect(first.done, isTrue);
    expect(positions.single.contracts, 60);
    final OptionsTradeResult standing = optionsBuyCall(
      engine: engine,
      positions: positions,
      companyID: 'fixture-xerox',
      strikeCents: 2000,
      expiryMonth: expiry,
      contracts: 60,
      today: today,
    );
    expect(standing.done, isFalse);
    expect(
      standing.message,
      'The house limit on one position stands reached.',
    );
    expect(positions.single.contracts, 60);
  });

  testWidgets('A lease refused for its charge is refused in '
      'the charge\u2019s words (Bug Sweep N-1)',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1440, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final Directory documents = _tempSaveFolder(tester);
    final MarketDataPack pack = const PackLoader().loadFromJsonString(
      File('assets/packs/starter-1926-h1.json').readAsStringSync(),
    );
    const GameDate today = GameDate(year: 2001, month: 1, day: 22);
    final GameEngine engine = _engineStandingAt(
      pack,
      date: today,
      headBroker: _eraBroker(ageYears: 42),
      assistant: _eraAssistant(),
    );
    const GameDate opened = GameDate(year: 1926, month: 1, day: 2);
    final FirmSession session = FirmSession(
      engine: engine,
      firmName: 'Test and Co.',
      firmID: 'firm-sweep-fix-lease-notice',
      services: SaveServices.inDirectory(documents),
    );
    session.house = seedHouseState(
      openedOn: opened,
      headBrokerName: 'Elias Chen',
    );
    session.messageTray = seedMessageTray(openedOn: opened);
    await tester.pumpWidget(MaterialApp(home: FixturesPage(session: session)));
    await tester.pumpAndSettle();
    // The broadband plaque stands while the cash carries
    // its charge; the cash then falls below the charge, and
    // the tap is answered in the charge's own words.
    final Finder plaque = find.text('Take the Lease at \$39.95 a Month');
    await tester.ensureVisible(plaque);
    await tester.pumpAndSettle();
    engine.firmPortfolio.debitCash(engine.firmPortfolio.cashCents - 5000);
    await tester.tap(plaque);
    await tester.pumpAndSettle();
    expect(
      find.textContaining('cannot cover the charge of \$60'),
      findsOneWidget,
    );
    expect(find.textContaining('price of \$0'), findsNothing);
    expect(session.house!.fixtureFor('broadband-connection'), isNull);
  });

  test('The ticker settlement splits a straddling period at '
      'the conversion morning (Bug Sweep N-2)', () {
    final MarketDataPack pack = const PackLoader().loadFromJsonString(
      File('assets/packs/starter-1926-h1.json').readAsStringSync(),
    );
    final GameEngine engine = _foundingEngine(pack);
    const GameDate opened = GameDate(year: 1929, month: 10, day: 2);
    final HouseState house = seedHouseState(
      openedOn: opened,
      headBrokerName: 'Elias Chen',
    );
    // The anchor seats at the opening; nothing falls due.
    expect(
      settleFixtureLeases(engine: engine, house: house, today: opened),
      isNull,
    );
    // The conversion lands on January 2, 1930, and its
    // morning stands kept on the household.
    expect(
      convertTickerToBlackBox(
        engine: engine,
        house: house,
        today: const GameDate(year: 1930, month: 1, day: 2),
      ),
      FixturePurchaseOutcome.bought,
    );
    expect(
      house.tickerConvertedOn,
      const GameDate(year: 1930, month: 1, day: 2),
    );
    // Six months settle together: the three before the
    // conversion at the dome's $25, the three from it at
    // the box's $30 — and the line states both rates.
    final LeaseSettlement split = settleFixtureLeases(
      engine: engine,
      house: house,
      today: const GameDate(year: 1930, month: 4, day: 2),
    )!;
    expect(split.months, 6);
    expect(split.chargedCents, 3 * 2500 + 3 * 3000);
    expect(
      split.lines.any(
        (String line) => line.contains(
          '3 months at \$25 a month and 3 months at \$30 a '
          'month: \$165',
        ),
      ),
      isTrue,
    );
    // The kept morning round-trips with the household.
    final HouseState restored = HouseState.fromJson(
      parseJson(house.encodeCanonical()),
    );
    expect(restored, house);
    expect(
      restored.tickerConvertedOn,
      const GameDate(year: 1930, month: 1, day: 2),
    );
  });

  // ---------------------------------------------------------------------
  // The playthrough fix build (0.17.x): the packs chain at
  // the changeovers, the key-client accounts live, and Carry
  // On has a terminus. The proving run of the build stands
  // in its report; these are the suite's own pins.
  // ---------------------------------------------------------------------

  test('playthrough fix: the era chain names each set\u2019s packs', () {
    // The Invented Century: the founding pack is its Era 1
    // pack, and the chain runs era by era to Era 9.
    expect(
      eraPackAsset(GameDataSet.inventedCentury, 2),
      'assets/packs/pack-trial-era2.json',
    );
    expect(eraPackID(GameDataSet.inventedCentury, 9), 'pack-trial-era9');
    expect(foundingPackID(GameDataSet.inventedCentury), 'pack-trial-era1');
    expect(
      packChainPosition(GameDataSet.inventedCentury, 'pack-trial-era1'),
      1,
    );
    expect(
      packChainPosition(GameDataSet.inventedCentury, 'pack-trial-era5'),
      5,
    );
    // The Real World: the founding slice is Era 1's pack
    // for a firm founded on it, standing at the same place
    // in the chain as the assembled Era 1 pack — the
    // assembled pack does not succeed the slice inside the
    // era (their founding-window boards disagree).
    expect(foundingPackID(GameDataSet.realWorld), 'starter-1926-h1');
    expect(eraPackID(GameDataSet.realWorld, 1), 'starter-era1');
    expect(eraPackAsset(GameDataSet.realWorld, 1),
        'assets/packs/starter-era1.json');
    expect(packChainPosition(GameDataSet.realWorld, 'starter-1926-h1'), 1);
    expect(packChainPosition(GameDataSet.realWorld, 'starter-era1'), 1);
    expect(packChainPosition(GameDataSet.realWorld, 'starter-era9'), 9);
    // A pack of one set is no pack of the other.
    expect(packBelongsToSet(GameDataSet.inventedCentury, 'starter-era1'),
        isFalse);
    expect(packBelongsToSet(GameDataSet.realWorld, 'pack-trial-era2'),
        isFalse);
    expect(packBelongsToSet(GameDataSet.realWorld, 'starter-era1'), isTrue);
    expect(
      packChainPosition(GameDataSet.inventedCentury, 'starter-1926-h1'),
      isNull,
    );
  });

  test('playthrough fix: the pack sequence record round-trips', () async {
    final Directory documents = Directory.systemTemp.createTempSync(
      'stocks-sequences-',
    );
    addTearDown(() {
      if (documents.existsSync()) {
        documents.deleteSync(recursive: true);
      }
    });
    final FirmSaveStore store = SaveServices.inDirectory(documents).store;
    expect(await store.loadPackSequenceRecord('firm-x'), isNull);
    await store.savePackSequenceRecord('firm-x', <String>[
      'pack-trial-era1',
      'pack-trial-era2',
    ]);
    expect(
      await store.loadPackSequenceRecord('firm-x'),
      <String>['pack-trial-era1', 'pack-trial-era2'],
    );
    await store.deletePackSequenceRecord('firm-x');
    expect(await store.loadPackSequenceRecord('firm-x'), isNull);
  });

  testWidgets(
    'playthrough fix: the changeover re-seats the firm on the '
    'incoming era\u2019s pack',
    (WidgetTester tester) async {
      final Directory documents = Directory.systemTemp.createTempSync(
        'stocks-changeover-',
      );
      addTearDown(() {
        if (documents.existsSync()) {
          documents.deleteSync(recursive: true);
        }
      });
      final MarketDataPack era1 = const PackLoader().loadFromJsonString(
        File('assets/packs/pack-trial-era1.json').readAsStringSync(),
      );
      final SaveServices services = SaveServices.inDirectory(documents);
      final GameEngine engine = _engineStandingAt(
        era1,
        date: const GameDate(year: 1937, month: 1, day: 4),
        headBroker: _eraBroker(ageYears: 30),
        assistant: _eraAssistant(),
      );
      // A continuing name, held across the seam.
      final OrderOutcome bought = engine.execute(
        const Order(
          side: OrderSide.buy,
          companyID: 'apex-lakes-railway',
          shares: 10,
        ),
      );
      expect(bought, isA<OrderFilled>());
      const GameDate opened = GameDate(year: 1926, month: 1, day: 2);
      final ClientBookState book = ClientBookState(
        openedOn: opened,
        difficulty: 'standard',
        clients: <ClientAccountState>[],
        pooled: PooledBookState(
          clientCount: 20,
          combinedFundsCents: 600000,
          standing: 60,
        ),
      );
      final InnerCircleState circle = seedInnerCircle(openedOn: opened);
      final FirmSession session = FirmSession(
        engine: engine,
        firmName: 'Test and Co.',
        firmID: 'firm-playthrough-fix-01',
        services: services,
      );
      session.dataSet = GameDataSet.inventedCentury;
      session.packSequence = <String>['pack-trial-era1'];
      session.clientBook = book;
      session.messageTray = seedMessageTray(openedOn: opened);
      session.house = seedHouseState(
        openedOn: opened,
        headBrokerName: 'Elias Chen',
      );
      session.bankruptcy = BankruptcyState();
      session.circle = circle;
      final EraState era = seedEraState(
        engine: engine,
        openedOn: opened,
        book: book,
        circle: circle,
      );
      session.era = era;
      reconcileEraState(era: era, engine: engine, book: book, circle: circle);
      expect(era.pendingChangeover, isNotNull);
      expect(engine.pack.packID, 'pack-trial-era1');

      // The changeover runs on the test's own zone, pumped
      // the suite's way: its pack load rides the bundle, and
      // its closing write chains on the session's own save
      // chain — the two advance together only under pumping.
      unawaited(
        completeChangeover(
          session: session,
          result: ChangeoverDesignResult(
            assistant: CharacterCustomization(
              displayName: 'Ada Whitfield',
              gender: GenderOption.woman,
              ethnicBackground: 'European American',
              hairStyle: 'Bob / Cloche',
              hairColor: 'Brown',
              ageYears: 22,
              outfit: 'Flapper Dress',
            ),
          ),
        ),
      );
      // The wait stands on the written save and its
      // sequence record, not on the reseat: the reseat
      // lands mid-changeover, and the write that carries
      // the new standing is the changeover's own last
      // step, its chain advancing under the pumping.
      await _settleUntilLong(
        tester,
        () =>
            _readOnlySavedFirm(documents)?.packID == 'pack-trial-era2' &&
            File(
              '${documents.path}/saves/pack-sequences/'
              '${session.firmID}.json',
            ).existsSync(),
      );

      // The engine stands on Era 2's pack, the sequence names
      // it, the holding carried across untouched, and the
      // written save and record carry the new standing.
      expect(engine.pack.packID, 'pack-trial-era2');
      expect(session.packSequence, <String>[
        'pack-trial-era1',
        'pack-trial-era2',
      ]);
      expect(engine.firmPortfolio.sharesOf('apex-lakes-railway'), 10);
      expect(engine.pack.company('victory-aircraft'), isNotNull);
      late final GameSave saved;
      late final List<String>? savedSequence;
      await tester.runAsync(() async {
        saved = await services.store.loadFirm(session.firmID);
        savedSequence = await services.store.loadPackSequenceRecord(
          session.firmID,
        );
      });
      expect(saved.packID, 'pack-trial-era2');
      expect(savedSequence, <String>['pack-trial-era1', 'pack-trial-era2']);
    },
  );

  test('m-1 fix: the seam window settles on the incoming pack, '
      'for the firm and the accounts alike', () {
    Company seamCompany(String id, {DelistingRecord? delisting}) {
      return Company(
        id: id,
        name: 'Seam $id',
        eraAbbreviation: 'SM',
        eraAbbreviationVerification: VerificationStatus.placeholder,
        modernSymbol: null,
        modernSymbolVerification: VerificationStatus.placeholder,
        industry: 'Testing',
        listingDate: const GameDate(year: 1974, month: 1, day: 1),
        delisting: delisting,
        note: 'Test fixture.',
      );
    }

    PriceSeries seamSeries(String id, List<GameDate> dates) {
      return PriceSeries(
        companyID: id,
        points: <PricePoint>[
          for (final GameDate date in dates)
            PricePoint(
              date: date,
              closeEighths: const PriceEighths(800),
              verification: VerificationStatus.placeholder,
            ),
        ],
      );
    }

    // The outgoing pack: both names priced into December
    // 1974, and nothing of either dated in the new era.
    final MarketDataPack outgoing = MarketDataPack(
      packID: 'seam-outgoing',
      packVersion: 1,
      companies: <Company>[
        seamCompany('seam-dividend'),
        seamCompany('seam-delisting'),
      ],
      series: <PriceSeries>[
        seamSeries('seam-dividend', const <GameDate>[
          GameDate(year: 1974, month: 12, day: 2),
        ]),
        seamSeries('seam-delisting', const <GameDate>[
          GameDate(year: 1974, month: 12, day: 2),
        ]),
      ],
      events: const <MarketEvent>[],
      dataStatus: VerificationStatus.placeholder,
    );
    // The incoming pack: a cash dividend of a dollar a
    // share on the new era's second morning, and a
    // delisting at $25 a share on its third — the seam
    // window's whole population, standing where no step's
    // window ever opens.
    final MarketDataPack incoming = MarketDataPack(
      packID: 'seam-incoming',
      packVersion: 1,
      companies: <Company>[
        seamCompany('seam-dividend'),
        seamCompany(
          'seam-delisting',
          delisting: DelistingRecord(
            date: const GameDate(year: 1975, month: 1, day: 3),
            cause: DelistingCause.mergerOrAcquisition,
            valuePerShareCents: 2500,
            verification: VerificationStatus.placeholder,
            note: 'Test fixture.',
          ),
        ),
      ],
      series: <PriceSeries>[
        seamSeries('seam-dividend', const <GameDate>[
          GameDate(year: 1975, month: 1, day: 2),
        ]),
        seamSeries('seam-delisting', const <GameDate>[
          GameDate(year: 1975, month: 1, day: 2),
        ]),
      ],
      events: const <MarketEvent>[],
      corporateActions: <CorporateActionLog>[
        CorporateActionLog(
          companyID: 'seam-dividend',
          actions: <CorporateAction>[
            CorporateAction(
              date: const GameDate(year: 1975, month: 1, day: 2),
              kind: CorporateActionKind.cashDividend,
              cashPerShareEighthsOfCent: 800,
              verification: VerificationStatus.placeholder,
              note: 'Test fixture.',
            ),
          ],
        ),
      ],
      dataStatus: VerificationStatus.placeholder,
    );

    final GameEngine engine = _engineStandingAt(
      outgoing,
      date: const GameDate(year: 1974, month: 12, day: 30),
      headBroker: _eraBroker(ageYears: 40),
      assistant: _eraAssistant(),
    );
    expect(
      engine.execute(
        const Order(
          side: OrderSide.buy,
          companyID: 'seam-dividend',
          shares: 10,
        ),
      ),
      isA<OrderFilled>(),
    );
    expect(
      engine.execute(
        const Order(
          side: OrderSide.buy,
          companyID: 'seam-delisting',
          shares: 10,
        ),
      ),
      isA<OrderFilled>(),
    );
    final int cashAfterBuys = engine.firmPortfolio.cashCents;

    // A key account holding both names, its anchor standing
    // at the seam step's landing as the seam turn's settler
    // left it, and a circle member holding the dividend
    // name.
    final ClientAccountState account = ClientAccountState(
      clientID: 'clara-bowtie',
      joinedOn: const GameDate(year: 1974, month: 12, day: 30),
      standing: 50,
      cashCents: 5000,
      holdings: <String, ClientHolding>{
        'seam-dividend': const ClientHolding(
          shares: 100,
          totalCostCents: 10000,
        ),
        'seam-delisting': const ClientHolding(
          shares: 10,
          totalCostCents: 1000,
        ),
      },
    );
    final ClientBookState book = ClientBookState(
      openedOn: const GameDate(year: 1974, month: 12, day: 30),
      difficulty: 'standard',
      clients: <ClientAccountState>[account],
      pooled: PooledBookState(
        clientCount: 20,
        combinedFundsCents: 600000,
        standing: 60,
      ),
      accountsSettledThrough: const GameDate(year: 1975, month: 1, day: 4),
    );
    final CircleMemberState member = CircleMemberState(
      investorID: 'seam-investor',
      metOn: const GameDate(year: 1974, month: 12, day: 30),
      account: ClientAccountState(
        clientID: 'seam-investor',
        joinedOn: const GameDate(year: 1974, month: 12, day: 30),
        standing: 50,
        cashCents: 2000,
        holdings: <String, ClientHolding>{
          'seam-dividend': const ClientHolding(
            shares: 50,
            totalCostCents: 5000,
          ),
        },
      ),
    );
    final InnerCircleState circle = InnerCircleState(
      openedOn: const GameDate(year: 1974, month: 12, day: 30),
      members: <CircleMemberState>[member],
    );

    // The reseat, and the seam window run on the incoming
    // pack in the changeover's own form: the closing era's
    // last morning to the seam step's landing.
    engine.reseatPack(incoming);
    engine.clock.moveTo(const GameDate(year: 1975, month: 1, day: 4));
    final crossed = settleChangeoverSeam(
      engine: engine,
      from: const GameDate(year: 1974, month: 12, day: 31),
      through: const GameDate(year: 1975, month: 1, day: 4),
      book: book,
      circle: circle,
    );

    // The firm's crossings: the dividend paid on its ten
    // shares, and the delisting resolved at its recorded
    // terms.
    expect(crossed.actions, hasLength(1));
    expect(crossed.actions.single.cashPaidCents, 1000);
    expect(crossed.resolutions, hasLength(1));
    expect(crossed.resolutions.single.payoutCents, 25000);
    expect(
      crossed.resolutions.single.date,
      const GameDate(year: 1975, month: 1, day: 3),
    );
    expect(engine.firmPortfolio.cashCents, cashAfterBuys + 26000);
    expect(engine.firmPortfolio.sharesOf('seam-dividend'), 10);
    expect(engine.firmPortfolio.sharesOf('seam-delisting'), 0);

    // The client's crossings over the same window: the
    // dividend on its hundred shares and the delisting's
    // payout stand in its own cash, the delisted holding
    // closed, the closing in its history — and the book's
    // anchor stands exactly where the seam turn left it.
    expect(account.cashCents, 5000 + 10000 + 25000);
    expect(account.holdings['seam-dividend']?.shares, 100);
    expect(account.holdings.containsKey('seam-delisting'), isFalse);
    expect(
      account.history.any(
        (ClientHistoryEntry entry) => entry.text.contains('closed out'),
      ),
      isTrue,
    );
    expect(
      book.accountsSettledThrough,
      const GameDate(year: 1975, month: 1, day: 4),
    );

    // The circle member's account over the same window.
    expect(member.account.cashCents, 2000 + 5000);

    // And the next step opens on the landing: nothing in
    // the seam window crosses a second time, on any book.
    final StepReport report = engine.step();
    expect(report.newDate, const GameDate(year: 1975, month: 1, day: 11));
    expect(report.corporateActions, isEmpty);
    expect(report.resolutions, isEmpty);
    expect(engine.firmPortfolio.cashCents, cashAfterBuys + 26000);
    expect(account.cashCents, 5000 + 10000 + 25000);
  });

  testWidgets(
    'm-1 fix: the changeover itself crosses the incoming '
    'pack\u2019s opening mornings',
    (WidgetTester tester) async {
      final Directory documents = Directory.systemTemp.createTempSync(
        'stocks-seam-changeover-',
      );
      addTearDown(() {
        if (documents.existsSync()) {
          documents.deleteSync(recursive: true);
        }
      });
      final MarketDataPack era4 = const PackLoader().loadFromJsonString(
        File('assets/packs/pack-trial-era4.json').readAsStringSync(),
      );
      final SaveServices services = SaveServices.inDirectory(documents);
      final GameEngine engine = _engineStandingAt(
        era4,
        date: const GameDate(year: 1975, month: 1, day: 4),
        headBroker: _eraBroker(ageYears: 30),
        assistant: _eraAssistant(),
      );
      // Ironclad, held across the 1975 seam: Era 5's pack
      // carries its name change on January 2, 1975, inside
      // the seam window — the one live instance the Dec 24
      // sweep found in the bundled packs.
      final OrderOutcome bought = engine.execute(
        const Order(
          side: OrderSide.buy,
          companyID: 'ironclad-steel',
          shares: 10,
        ),
      );
      expect(bought, isA<OrderFilled>());
      expect(engine.corporateActionHistory, isEmpty);
      const GameDate opened = GameDate(year: 1963, month: 1, day: 2);
      final ClientBookState book = ClientBookState(
        openedOn: opened,
        difficulty: 'standard',
        clients: <ClientAccountState>[],
        pooled: PooledBookState(
          clientCount: 20,
          combinedFundsCents: 600000,
          standing: 60,
        ),
      );
      final InnerCircleState circle = seedInnerCircle(openedOn: opened);
      final FirmSession session = FirmSession(
        engine: engine,
        firmName: 'Test and Co.',
        firmID: 'firm-m1-fix-01',
        services: services,
      );
      session.dataSet = GameDataSet.inventedCentury;
      session.packSequence = <String>['pack-trial-era4'];
      session.clientBook = book;
      session.messageTray = seedMessageTray(openedOn: opened);
      session.house = seedHouseState(
        openedOn: opened,
        headBrokerName: 'Elias Chen',
      );
      session.bankruptcy = BankruptcyState();
      session.circle = circle;
      final EraState era = seedEraState(
        engine: engine,
        openedOn: opened,
        book: book,
        circle: circle,
      );
      session.era = era;
      reconcileEraState(era: era, engine: engine, book: book, circle: circle);
      expect(era.pendingChangeover, isNotNull);

      unawaited(
        completeChangeover(
          session: session,
          result: ChangeoverDesignResult(
            successor: CharacterCustomization(
              displayName: 'Marcus Chen',
              gender: GenderOption.man,
              ethnicBackground: 'Chinese American',
              hairStyle: 'Side Part',
              hairColor: 'Black',
              ageYears: 24,
              outfit: 'Three-Piece Suit',
            ),
            assistant: CharacterCustomization(
              displayName: 'Ada Whitfield',
              gender: GenderOption.woman,
              ethnicBackground: 'European American',
              hairStyle: 'Bob / Cloche',
              hairColor: 'Brown',
              ageYears: 22,
              outfit: 'Flapper Dress',
            ),
          ),
        ),
      );
      await _settleUntilLong(
        tester,
        () =>
            _readOnlySavedFirm(documents)?.packID == 'pack-trial-era5' &&
            File(
              '${documents.path}/saves/pack-sequences/'
              '${session.firmID}.json',
            ).existsSync(),
      );

      // The firm stands on Era 5's pack, and the seam
      // window crossed with the changeover: the name change
      // of January 2 stands in the firm's own history,
      // where before the fix it fell in no window that ran.
      expect(engine.pack.packID, 'pack-trial-era5');
      expect(session.packSequence, <String>[
        'pack-trial-era4',
        'pack-trial-era5',
      ]);
      expect(engine.firmPortfolio.sharesOf('ironclad-steel'), 10);
      expect(engine.corporateActionHistory, hasLength(1));
      final AppliedCorporateAction crossed =
          engine.corporateActionHistory.single;
      expect(crossed.companyID, 'ironclad-steel');
      expect(crossed.action.kind, CorporateActionKind.nameChange);
      expect(
        crossed.action.date,
        const GameDate(year: 1975, month: 1, day: 2),
      );
    },
  );

  testWidgets(
    'playthrough fix: a firm standing on its era pack restores '
    'on it',
    (WidgetTester tester) async {
      // The restore's own composition, at the level the
      // store and the loaders carry it: the office road the
      // restore opens is the suite's standing tests' own
      // (the tour tests walk it whole); what this build
      // changed is what the restore reads and checks, and
      // that is what stands proved here.
      final Directory documents = Directory.systemTemp.createTempSync(
        'stocks-restore-era-',
      );
      addTearDown(() {
        if (documents.existsSync()) {
          documents.deleteSync(recursive: true);
        }
      });
      final SaveServices services = SaveServices.inDirectory(documents);
      final MarketDataPack era2 = const PackLoader().loadFromJsonString(
        File('assets/packs/pack-trial-era2.json').readAsStringSync(),
      );
      final GameEngine standing = _engineStandingAt(
        era2,
        date: const GameDate(year: 1937, month: 3, day: 1),
        headBroker: _eraBroker(ageYears: 41),
        assistant: _eraAssistant(),
      );
      expect(
        standing.execute(
          const Order(
            side: OrderSide.buy,
            companyID: 'apex-lakes-railway',
            shares: 10,
          ),
        ),
        isA<OrderFilled>(),
      );
      final GameSave save = standing.makeSave(
        firmID: 'firm-playthrough-fix-02',
        firmName: 'Test and Co.',
      );
      late final List<String> sequence;
      await tester.runAsync(() async {
        await services.store.saveFirm(save);
        await services.store.saveDataSetRecord(
          save.firmID,
          GameDataSet.inventedCentury,
        );
        await services.store.savePackSequenceRecord(save.firmID, <String>[
          'pack-trial-era1',
          'pack-trial-era2',
        ]);
        sequence =
            (await services.store.loadPackSequenceRecord(save.firmID))!;
      });

      // The restore's reading: the sequence stands beside
      // the save, its last entry is the save's own pack, and
      // every entry belongs to the firm's century.
      expect(sequence.last, save.packID);
      for (final String entry in sequence) {
        expect(packBelongsToSet(GameDataSet.inventedCentury, entry), isTrue);
      }
      // The standing pack loads by its own road — an era
      // pack through the era load — and the firm re-seats
      // on it whole: pack, date, and holdings as they stood.
      late final MarketDataPack pack;
      await tester.runAsync(() async {
        pack = await loadEraPack(
          GameDataSet.inventedCentury,
          eraIndexOfPackID(GameDataSet.inventedCentury, sequence.last)!,
        );
      });
      final GameEngine restored = GameEngine.restoring(
        save: save,
        pack: pack,
      );
      expect(restored.pack.packID, 'pack-trial-era2');
      expect(
        restored.clock.currentDate,
        const GameDate(year: 1937, month: 3, day: 1),
      );
      expect(restored.firmPortfolio.sharesOf('apex-lakes-railway'), 10);
    },
  );

  test(
    'playthrough fix: a sequence naming another set\u2019s pack '
    'fails the restore\u2019s check',
    () {
      // The check the restore has always made, reworked to
      // the sequence: every entry must belong to the firm's
      // century, and the sequence must stand on the save's
      // own pack. A Real World pack in an Invented Century
      // sequence fails the first; a sequence standing on
      // any pack but the save's fails the second.
      expect(
        packBelongsToSet(GameDataSet.inventedCentury, 'starter-era1'),
        isFalse,
      );
      expect(
        packBelongsToSet(GameDataSet.realWorld, 'pack-trial-era2'),
        isFalse,
      );
      expect(
        packBelongsToSet(GameDataSet.inventedCentury, 'pack-trial-era2'),
        isTrue,
      );
    },
  );

  testWidgets(
    'playthrough fix: a Real World firm restores on its '
    'founding slice, the assembled Era 1 pack not succeeding '
    'it inside the era',
    (WidgetTester tester) async {
      final Directory documents = Directory.systemTemp.createTempSync(
        'stocks-restore-h1-',
      );
      addTearDown(() {
        if (documents.existsSync()) {
          documents.deleteSync(recursive: true);
        }
      });
      final SaveServices services = SaveServices.inDirectory(documents);
      final MarketDataPack slice = const PackLoader().loadFromJsonString(
        File('assets/packs/starter-1926-h1.json').readAsStringSync(),
      );
      final GameEngine standing = _engineStandingAt(
        slice,
        date: const GameDate(year: 1926, month: 6, day: 1),
        headBroker: _eraBroker(ageYears: 34),
        assistant: _eraAssistant(),
      );
      final GameSave save = standing.makeSave(
        firmID: 'firm-playthrough-fix-03',
        firmName: 'Test and Co.',
      );
      expect(save.packID, 'starter-1926-h1');
      late final List<String> sequence;
      await tester.runAsync(() async {
        await services.store.saveFirm(save);
        await services.store.saveDataSetRecord(
          save.firmID,
          GameDataSet.realWorld,
        );
        await services.store.savePackSequenceRecord(save.firmID, <String>[
          'starter-1926-h1',
        ]);
        sequence =
            (await services.store.loadPackSequenceRecord(save.firmID))!;
      });
      expect(sequence.last, save.packID);
      // The slice is no era's pack: the standing pack loads
      // by the founding road, and the firm re-seats on it.
      expect(
        eraIndexOfPackID(GameDataSet.realWorld, sequence.last),
        isNull,
      );
      late final MarketDataPack pack;
      await tester.runAsync(() async {
        pack = await loadFoundingPack(GameDataSet.realWorld);
      });
      final GameEngine restored = GameEngine.restoring(
        save: save,
        pack: pack,
      );
      expect(restored.pack.packID, 'starter-1926-h1');
      // And no reseat stands against it: the slice's place
      // in the chain is its own era's, so the restore's
      // forward-only rule leaves the firm on the board it
      // was founded trading — the assembled Era 1 pack,
      // whose companies list on their real dates (United
      // States Steel on January 3, 1928, where the slice
      // lists it from January 2, 1926), does not succeed it
      // inside the era.
      expect(
        packChainPosition(GameDataSet.realWorld, 'starter-1926-h1'),
        eraForYear(1926).index,
      );
    },
  );

  test('playthrough fix: key clients are seated with their own cash', () {
    final ClientRoster roster = parseClientRoster(
      File('assets/clients/era1-clients.json').readAsStringSync(),
    );
    // The book's own scale: $300 stands to one pooled client
    // in the Era 1 seed at every difficulty, and a key
    // account opens with ten times it.
    expect(keyClientSeatCashCents(roster, 'standard'), 300000);
    final ClientBookState book = seedClientBook(
      roster: roster,
      difficulty: Difficulty.standard,
      openedOn: const GameDate(year: 1926, month: 1, day: 2),
    );
    expect(book.clients, hasLength(3));
    for (final ClientAccountState account in book.clients) {
      expect(account.cashCents, 300000);
    }
    expect(
      book.accountsSettledThrough,
      const GameDate(year: 1926, month: 1, day: 2),
    );
    // An arrival seats with the same cash: the fourth face
    // of the roster's order reaches the book a month in.
    reconcileClientBook(
      book,
      roster,
      const GameDate(year: 1926, month: 2, day: 2),
    );
    final ClientAccountState? arrived = book.accountFor('louie-strongarm');
    expect(arrived, isNotNull);
    expect(arrived!.cashCents, 300000);
    expect(book.accountFor('josie-bacon'), isNull);
  });

  test('playthrough fix: a client account\u2019s dividends credit it', () {
    final MarketDataPack era1 = const PackLoader().loadFromJsonString(
      File('assets/packs/pack-trial-era1.json').readAsStringSync(),
    );
    final GameEngine engine = _foundingEngine(era1);
    final ClientAccountState account = ClientAccountState(
      clientID: 'clara-bowtie',
      joinedOn: const GameDate(year: 1926, month: 1, day: 2),
      standing: 50,
      cashCents: 300000,
      holdings: <String, ClientHolding>{
        'apex-lakes-railway': const ClientHolding(
          shares: 100,
          totalCostCents: 500000,
        ),
      },
    );
    final ClientBookState book = ClientBookState(
      openedOn: const GameDate(year: 1926, month: 1, day: 2),
      difficulty: 'standard',
      clients: <ClientAccountState>[account],
      pooled: PooledBookState(
        clientCount: 20,
        combinedFundsCents: 600000,
        standing: 60,
      ),
      accountsSettledThrough: const GameDate(year: 1926, month: 1, day: 2),
    );
    // The March 13 dividend: 298 eighths of a cent a share
    // over 100 shares, converted once, round-half-up — 3725.
    final settled = settleClientBookAccounts(
      engine: engine,
      book: book,
      today: const GameDate(year: 1926, month: 4, day: 1),
    );
    expect(settled, isNotNull);
    expect(account.cashCents, 303725);
    expect(
      book.accountsSettledThrough,
      const GameDate(year: 1926, month: 4, day: 1),
    );
    // The same interval settles nothing twice.
    expect(
      settleClientBookAccounts(
        engine: engine,
        book: book,
        today: const GameDate(year: 1926, month: 4, day: 1),
      ),
      isNull,
    );
    expect(account.cashCents, 303725);
    // The June 12 dividend: 387 over 100 shares is 4837.5,
    // settled round-half-up at 4838.
    settleClientBookAccounts(
      engine: engine,
      book: book,
      today: const GameDate(year: 1926, month: 7, day: 1),
    );
    expect(account.cashCents, 303725 + 4838);
    // Client money throughout: the firm's cash never moved.
    expect(engine.firmPortfolio.cashCents, 1400000);
  });

  test(
    'playthrough fix: a client holding resolves at its delisting',
    () {
      final MarketDataPack era2 = const PackLoader().loadFromJsonString(
        File('assets/packs/pack-trial-era2.json').readAsStringSync(),
      );
      final GameEngine engine = _engineStandingAt(
        era2,
        date: const GameDate(year: 1949, month: 1, day: 1),
        headBroker: _eraBroker(ageYears: 40),
        assistant: _eraAssistant(),
      );
      final ClientPerson person = ClientPerson(
        id: 'clara-bowtie',
        name: 'Clara Bowtie',
        pronoun: 'she',
        investsIn: 'Bakeries',
        controlStyle: ClientControlStyle.discretionary,
        styleLine: 'A careful holder.',
        instructionLine: 'Hold what pays.',
        temperament: ClientTemperament.measured,
        startingStanding: 50,
        spanStart: const GameDate(year: 1926, month: 1, day: 1),
        spanEnd: const GameDate(year: 1960, month: 1, day: 1),
        exitDate: null,
        exitDateIsDay: false,
        exitLine: null,
        bioSegments: const <ClientBioSegment>[],
      );
      final ClientRoster roster = ClientRoster(
        people: <ClientPerson>[person],
        openingCounts: const <String, int>{},
        pooledSeeds: const <String, PooledSeed>{},
        pooledFlavor: '',
      );
      final ClientAccountState account = ClientAccountState(
        clientID: 'clara-bowtie',
        joinedOn: const GameDate(year: 1949, month: 1, day: 1),
        standing: 50,
        cashCents: 1000,
        holdings: <String, ClientHolding>{
          'pioneer-baking': const ClientHolding(
            shares: 10,
            totalCostCents: 20000,
            urgedShares: 10,
            urgedCostCents: 20000,
          ),
        },
      );
      final ClientBookState book = ClientBookState(
        openedOn: const GameDate(year: 1949, month: 1, day: 1),
        difficulty: 'standard',
        clients: <ClientAccountState>[account],
        pooled: PooledBookState(
          clientCount: 20,
          combinedFundsCents: 600000,
          standing: 60,
        ),
        accountsSettledThrough: const GameDate(year: 1949, month: 1, day: 1),
      );
      // Pioneer Baking is wound up on May 2, 1949 at $23.50
      // a share on Era 2's record: the account takes $235,
      // the holding closes, the closing stands in its
      // history, and the urged slice's gain moves standing.
      settleClientBookAccounts(
        engine: engine,
        book: book,
        roster: roster,
        today: const GameDate(year: 1949, month: 6, day: 1),
      );
      expect(account.cashCents, 1000 + 23500);
      expect(account.holdings, isEmpty);
      expect(
        account.history.any(
          (ClientHistoryEntry entry) => entry.text.contains('closed out'),
        ),
        isTrue,
      );
      expect(account.standing, 55);
    },
  );

  test('playthrough fix: a split restates a client holding', () {
    final MarketDataPack era2 = const PackLoader().loadFromJsonString(
      File('assets/packs/pack-trial-era2.json').readAsStringSync(),
    );
    final GameEngine engine = _engineStandingAt(
      era2,
      date: const GameDate(year: 1941, month: 3, day: 10),
      headBroker: _eraBroker(ageYears: 40),
      assistant: _eraAssistant(),
    );
    final ClientAccountState account = ClientAccountState(
      clientID: 'henry-fjord',
      joinedOn: const GameDate(year: 1941, month: 3, day: 10),
      standing: 50,
      cashCents: 5000,
      holdings: <String, ClientHolding>{
        'apex-lakes-railway': const ClientHolding(
          shares: 10,
          totalCostCents: 12000,
          urgedShares: 10,
          urgedCostCents: 12000,
        ),
      },
    );
    final ClientBookState book = ClientBookState(
      openedOn: const GameDate(year: 1941, month: 3, day: 10),
      difficulty: 'standard',
      clients: <ClientAccountState>[account],
      pooled: PooledBookState(
        clientCount: 20,
        combinedFundsCents: 600000,
        standing: 60,
      ),
      accountsSettledThrough: const GameDate(year: 1941, month: 3, day: 10),
    );
    // The two-for-one split of March 15, 1941, in a window
    // carrying no dividend: shares and the urged record
    // double, cost and cash stand.
    settleClientBookAccounts(
      engine: engine,
      book: book,
      today: const GameDate(year: 1941, month: 3, day: 20),
    );
    final ClientHolding holding = account.holdings['apex-lakes-railway']!;
    expect(holding.shares, 20);
    expect(holding.totalCostCents, 12000);
    expect(holding.urgedShares, 20);
    expect(holding.urgedCostCents, 12000);
    expect(account.cashCents, 5000);
  });

  test('playthrough fix: an empty firm\u2019s judgment closes it', () {
    final MarketDataPack era1 = const PackLoader().loadFromJsonString(
      File('assets/packs/pack-trial-era1.json').readAsStringSync(),
    );
    // The empty firm: no cash, no holdings, a payroll owing.
    final GameEngine engine = _foundingEngine(era1);
    engine.firmPortfolio.debitCash(engine.firmPortfolio.cashCents);
    final HouseState house = seedHouseState(
      openedOn: const GameDate(year: 1926, month: 1, day: 2),
      headBrokerName: 'Elias Chen',
    );
    house.headBroker.salaryOwedCents = 5000;
    final BankruptcyState record = BankruptcyState();
    // The first unpayable settlement opens the watch; the
    // judgment waits for a further settlement, as it always
    // has (the grace watch stands entire).
    expect(
      evaluateBankruptcy(
        engine: engine,
        house: house,
        record: record,
        today: const GameDate(year: 1926, month: 2, day: 1),
      ),
      isFalse,
    );
    expect(record.pendingJudgment, isNull);
    house.lastSettledOn = const GameDate(year: 1926, month: 3, day: 1);
    expect(
      evaluateBankruptcy(
        engine: engine,
        house: house,
        record: record,
        today: const GameDate(year: 1926, month: 3, day: 2),
      ),
      isTrue,
    );
    final BankruptcyJudgment judgment = record.pendingJudgment!;
    expect(judgment.cashCents, 0);
    expect(judgment.holdingsValueCents, 0);
    expect(judgment.closesFirm, isTrue);
    // And the closing judgment round-trips with the record.
    final BankruptcyState restored = BankruptcyState.fromJson(
      parseJson(record.encodeCanonical()),
    );
    expect(restored.pendingJudgment, judgment);
    // No Carry On stands from a closing judgment.
    expect(
      () => applyCarryOn(
        engine: engine,
        record: record,
        today: const GameDate(year: 1926, month: 3, day: 2),
      ),
      throwsStateError,
    );

    // The control: a firm holding anything to settle with
    // is judged in the standing form, its roads untouched.
    final GameEngine holding = _foundingEngine(era1);
    final OrderOutcome bought = holding.execute(
      const Order(
        side: OrderSide.buy,
        companyID: 'apex-lakes-railway',
        shares: 10,
      ),
    );
    expect(bought, isA<OrderFilled>());
    holding.firmPortfolio.debitCash(holding.firmPortfolio.cashCents);
    final int holdingsValue = bankruptcyHoldingsRaisableCents(
      engine: holding,
      today: const GameDate(year: 1926, month: 1, day: 2),
    );
    expect(holdingsValue, greaterThan(0));
    final HouseState house2 = seedHouseState(
      openedOn: const GameDate(year: 1926, month: 1, day: 2),
      headBrokerName: 'Elias Chen',
    );
    house2.headBroker.salaryOwedCents = holdingsValue + 5000;
    final BankruptcyState record2 = BankruptcyState();
    evaluateBankruptcy(
      engine: holding,
      house: house2,
      record: record2,
      today: const GameDate(year: 1926, month: 2, day: 1),
    );
    house2.lastSettledOn = const GameDate(year: 1926, month: 3, day: 1);
    evaluateBankruptcy(
      engine: holding,
      house: house2,
      record: record2,
      today: const GameDate(year: 1926, month: 3, day: 2),
    );
    expect(record2.pendingJudgment, isNotNull);
    expect(record2.pendingJudgment!.closesFirm, isFalse);
  });

  testWidgets(
    'playthrough fix: the bankruptcy screen reads the closing '
    'where the judgment closes the firm',
    (WidgetTester tester) async {
      final Directory documents = Directory.systemTemp.createTempSync(
        'stocks-closing-',
      );
      addTearDown(() {
        if (documents.existsSync()) {
          documents.deleteSync(recursive: true);
        }
      });
      final MarketDataPack pack = const PackLoader().loadFromJsonString(
        File('assets/packs/starter-1926-h1.json').readAsStringSync(),
      );
      FirmSession sessionFor(BankruptcyJudgment judgment) {
        final FirmSession session = FirmSession(
          engine: _foundingEngine(pack),
          firmName: 'Test and Co.',
          firmID: 'firm-playthrough-fix-04',
          services: SaveServices.inDirectory(documents),
        );
        session.bankruptcy = BankruptcyState(
          pendingJudgment: judgment,
        );
        return session;
      }

      await tester.pumpWidget(
        MaterialApp(
          home: BankruptcyPage(
            session: sessionFor(
              const BankruptcyJudgment(
                judgedOn: GameDate(year: 1931, month: 10, day: 24),
                cashCents: 0,
                holdingsValueCents: 0,
                salaryOwedCents: 5000,
                shareOwedCents: 0,
                closesFirm: true,
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      expect(find.text('The Firm Is Closed'), findsOneWidget);
      expect(find.text('Carry On'), findsNothing);
      expect(find.text('Begin Again'), findsOneWidget);

      // The control: a standing judgment keeps both roads.
      // (The tree is cleared first: the page reads its
      // judgment once, at its state's creation.)
      await tester.pumpWidget(const MaterialApp(home: SizedBox()));
      await tester.pumpWidget(
        MaterialApp(
          home: BankruptcyPage(
            session: sessionFor(
              const BankruptcyJudgment(
                judgedOn: GameDate(year: 1931, month: 10, day: 24),
                cashCents: 0,
                holdingsValueCents: 12000,
                salaryOwedCents: 5000,
                shareOwedCents: 0,
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      expect(find.text('The Firm Is Closed'), findsNothing);
      expect(find.text('Carry On'), findsOneWidget);
      expect(find.text('Begin Again'), findsOneWidget);
    },
  );

  test(
    'venture opening fix: the founding holds no ventures, '
    'the four stand as offerings, and a taking seats one '
    'from that morning',
    () {
      final VentureBookState book = seedVentureBook(
        openedOn: const GameDate(year: 1926, month: 1, day: 2),
      );
      // Gregory's ruling (Dec 24, 2026): the firm opens
      // having accepted nothing. No holdings stand, nothing
      // is committed, nothing has settled, nothing is
      // passed — the book reads empty entire.
      expect(book.holdings, isEmpty);
      expect(book.passedOfferIDs, isEmpty);
      expect(book.totalCommittedCents, 0);
      expect(book.totalValueCents, 0);
      expect(book.totalSettledInCashCents, 0);
      // The drawing's four ventures stand in the catalog as
      // offerings of the founding year: each stands open at
      // the desk on its own dates, and not the morning
      // before them.
      const List<String> drawingFour = <String>[
        'standing-radio-parts',
        'standing-midland-aviation',
        'standing-caribbean-sugar',
        'standing-continental-trust',
      ];
      for (final String id in drawingFour) {
        final VentureRecord record = ventureRecordFor(id)!;
        expect(record.offerDate.year, 1926, reason: id);
        expect(
          standingVentureOffers(
            book: book,
            today: record.offerDate,
          ).any((VentureRecord offer) => offer.id == id),
          isTrue,
          reason: id,
        );
        expect(
          standingVentureOffers(
            book: book,
            today: record.offerDate.addingDays(-1),
          ).any((VentureRecord offer) => offer.id == id),
          isFalse,
          reason: id,
        );
      }
      // A taking seats the venture on the book from that
      // morning, on the catalog's terms: the pledge stands
      // at the allotted sum, nothing paid, no stage landed —
      // and its closing then calls the commitment and lands
      // the fees into Settled in Cash, in play.
      final GameEngine engine = _foundingEngine(_ventureFixturePack());
      final VentureRecord caribbean = ventureRecordFor(
        'standing-caribbean-sugar',
      )!;
      expect(
        acceptVenture(
          engine: engine,
          book: book,
          record: caribbean,
          today: caribbean.offerDate,
        ),
        VentureAcceptOutcome.accepted,
      );
      final VentureHolding holding = book.holdingFor(caribbean.id)!;
      expect(holding.committedCents, caribbean.allottedCents);
      expect(holding.paidCents, 0);
      expect(holding.stagesLanded, 0);
      expect(holding.acceptedOn, caribbean.offerDate);
      expect(holding.settledInCashCents, 0);
      final VentureStage fees = caribbean.stages.firstWhere(
        (VentureStage stage) => stage.kind == VentureStageKind.feesAtClosing,
      );
      reconcileVentures(
        book: book,
        engine: engine,
        today: caribbean.closingDate,
        firmSeed: 42,
      );
      expect(holding.paidCents, caribbean.allottedCents);
      expect(holding.stagesLanded, 1);
      expect(holding.settledInCashCents, fees.feeCents);
      // A pass closes an offering for good, as it closes
      // any other.
      final VentureRecord midland = ventureRecordFor(
        'standing-midland-aviation',
      )!;
      passVenture(book: book, record: midland);
      expect(
        standingVentureOffers(
          book: book,
          today: midland.offerDate,
        ).any((VentureRecord offer) => offer.id == midland.id),
        isFalse,
      );
      // The empty book round-trips whole; and a book written
      // under the seated standing — its holdings carrying
      // the retired seating count in their written form —
      // reads back whole, the retired field simply no
      // longer read.
      final VentureBookState empty = seedVentureBook(
        openedOn: const GameDate(year: 1926, month: 1, day: 2),
      );
      expect(
        VentureBookState.fromJson(parseJson(empty.encodeCanonical())),
        empty,
      );
      final Map<String, Object?> legacy =
          (parseJson(book.encodeCanonical()) as Map)
              .cast<String, Object?>();
      for (final Object? entry in legacy['holdings'] as List) {
        (entry as Map)['stagesStandingAtSeating'] = 1;
      }
      expect(VentureBookState.fromJson(legacy), book);
    },
  );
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

/// The step name standing in the preferences file's tour-progress
/// record for [firmID], read synchronously, or null when no
/// progress stands against the firm — the settle condition for
/// the resume tests' reads of the record. The progress writes are
/// real file work on the real event loop, like the settling
/// write, so the reads wait for the record itself to stand, the
/// way [_tourSettledOnDisk] waits.
String? _tourProgressStepOnDisk(Directory documents, String firmID) {
  final File file = File(
    '${documents.path}/${AppPreferences.preferencesFileName}',
  );
  if (!file.existsSync()) {
    return null;
  }
  try {
    final Object? json = parseJson(file.readAsStringSync());
    if (json is Map<String, Object?>) {
      final Object? raw = json[AppPreferences.tourProgressByFirmIDKey];
      if (raw is Map<String, Object?>) {
        final Object? record = raw[firmID];
        if (record is Map<String, Object?>) {
          final Object? step = record['step'];
          if (step is String) {
            return step;
          }
        }
      }
    }
  } catch (_) {
    return null;
  }
  return null;
}

/// Gives real file work its time: a fixed round of real delays
/// and pumps, for the assertions that a thing does NOT stand —
/// an absence can only be asserted after the work that could
/// have produced the thing has had its chance to land.
Future<void> _pumpRealRounds(WidgetTester tester, {int rounds = 16}) async {
  for (int i = 0; i < rounds; i++) {
    await tester.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 25));
    });
    await tester.pump(const Duration(milliseconds: 25));
  }
  await tester.pumpAndSettle();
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

/// Opens the Message Tray from the office, by its door — the
/// room's letter tray, named Messages (Mockup 20) — and waits
/// for the tray to stand. Stands in the office when called.
Future<void> _openTray(WidgetTester tester) async {
  final Finder office = find.byType(OfficePage);
  final Finder door = find.descendant(
    of: office,
    matching: find.text('Messages'),
  );
  await tester.ensureVisible(door);
  await tester.pumpAndSettle();
  await tester.tap(door);
  await _settleUntil(
    tester,
    () => find.byType(MessageTrayPage).evaluate().isNotEmpty,
  );
  expect(find.byType(MessageTrayPage), findsOneWidget);
}

/// Reads the one message tray standing in the folder's saves,
/// synchronously, or null when no tray file has landed yet or
/// the folder holds more than one — the companion of
/// [_clientBookOnDisk] for the tray that stands in the saves
/// folder's trays folder beside the firm.
MessageTrayState? _messageTrayOnDisk(Directory documents) {
  final Directory trays = Directory(
    '${documents.path}/saves/${FirmSaveStore.messageTraysFolderName}',
  );
  if (!trays.existsSync()) {
    return null;
  }
  final List<File> files = trays
      .listSync()
      .whereType<File>()
      .where((File file) => file.path.endsWith('.json'))
      .toList();
  if (files.length != 1) {
    return null;
  }
  try {
    return MessageTrayState.fromJson(
      parseJson(files.single.readAsStringSync()),
    );
  } catch (_) {
    return null;
  }
}

/// The small line banks the plain tray test generates from:
/// two lines in every bank the tray's makers touch, so the
/// seeded engine has a choice to make in each.
LineBanks _trayTestBanks() {
  List<String> two(String a, String b) => <String>[a, b];
  return LineBanks(<String, List<String>>{
    'greetingHouse': two('Dear Sirs,', 'Gentlemen,'),
    'closingClient': two('Yours truly,', 'Yours very truly,'),
    'openingThanksBody': two(
      'Thanks body one for {firm}.',
      'Thanks body two for {firm}.',
    ),
    'subjectOpening': two('Opening Subject One', 'Opening Subject Two'),
    'instructionLead': two('Lead one. {proposal}', 'Lead two. {proposal}'),
    'instructionProposal': two('Proposal one stands.', 'Proposal two stands.'),
    'instructionClose': two('Close one.', 'Close two.'),
    'subjectInstruction': two(
      'Instruction Subject One',
      'Instruction Subject Two',
    ),
    'complaintBody': two('Complaint body one.', 'Complaint body two.'),
    'complaintClose': two('Complaint close one.', 'Complaint close two.'),
    'subjectComplaint': two('Complaint Subject One', 'Complaint Subject Two'),
    'meetingBody': two('Meeting body one.', 'Meeting body two.'),
    'meetingClose': two('Meeting close one.', 'Meeting close two.'),
    'subjectMeeting': two('Meeting Subject One', 'Meeting Subject Two'),
    'orderBody': two(
      'Buy {shares} of {company}, one.',
      'Buy {shares} of {company}, two.',
    ),
    'orderClose': two('Order close one.', 'Order close two.'),
    'subjectOrder': two('Order Subject One', 'Order Subject Two'),
    'plainBody': two('Plain body one.', 'Plain body two.'),
    'subjectPlain': two('Plain Subject One', 'Plain Subject Two'),
    'colorWarm': two('Warm body one.', 'Warm body two.'),
    'colorSteady': two('Steady body one.', 'Steady body two.'),
    'colorCool': two('Cool body one.', 'Cool body two.'),
    'subjectColorWarm': two('Warm Subject One', 'Warm Subject Two'),
    'subjectColorSteady': two('Steady Subject One', 'Steady Subject Two'),
    'subjectColorCool': two('Cool Subject One', 'Cool Subject Two'),
    'memoLead': two('House note —', 'Memorandum —'),
  });
}

/// Opens the Client Book from the office, by its door — the
/// room's green book, named Client Book (Mockup 20) — and
/// waits for the desk to stand. Stands in the office when called.
Future<void> _openClientBook(WidgetTester tester) async {
  final Finder office = find.byType(OfficePage);
  final Finder door = find.descendant(
    of: office,
    matching: find.text('Client Book'),
  );
  await tester.ensureVisible(door);
  await tester.pumpAndSettle();
  await tester.tap(door);
  await tester.pumpAndSettle();
  expect(find.byType(ClientBookPage), findsOneWidget);
}

/// Presses the Client Book's own Advance control once at the
/// monthly pace (Decisions 82 and 98): the turning of the month
/// taken from the desk itself, with the search standing on the
/// book page. The morning paper the step prints is dismissed on
/// the way back, as in _tapAdvance.
Future<void> _tapClientBookMonthlyAdvance(WidgetTester tester) async {
  final Finder book = find.byType(ClientBookPage);
  await tester.ensureVisible(
    find.descendant(
      of: book,
      matching: find.widgetWithText(ElevatedButton, 'Monthly'),
    ),
  );
  await tester.pumpAndSettle();
  await tester.tap(
    find.descendant(
      of: book,
      matching: find.widgetWithText(ElevatedButton, 'Monthly'),
    ),
  );
  await tester.pumpAndSettle();
  await tester.ensureVisible(
    find.descendant(
      of: book,
      matching: find.byKey(const ValueKey<String>('advance-control')),
    ),
  );
  await tester.pumpAndSettle();
  await tester.tap(
    find.descendant(
      of: book,
      matching: find.widgetWithText(ElevatedButton, 'Advance One Month'),
    ),
  );
  await tester.pumpAndSettle();
  await _dismissPaperIfStanding(tester);
  expect(find.byType(ClientBookPage), findsOneWidget);
}

/// Scrolls the Client Detail page until [finder] stands in view,
/// the way a player reads down the page.
Future<void> _scrollDetailTo(WidgetTester tester, Finder finder) async {
  await tester.scrollUntilVisible(
    finder,
    250,
    scrollable: find.descendant(
      of: find.byType(ClientDetailPage),
      matching: find.byType(Scrollable),
    ),
  );
  await tester.pumpAndSettle();
}

/// Reads the one house state standing in the folder's saves,
/// synchronously, or null when no house file has landed yet or
/// the folder holds more than one — the companion of
/// [_messageTrayOnDisk] for the household that stands in the
/// saves folder's houses folder beside the firm.
/// The one rival street standing in the documents folder's
/// saves folder's rivals folder beside the firm, read the way
/// [_houseStateOnDisk] reads the household.
RivalsState? _rivalsStateOnDisk(Directory documents) {
  final Directory rivals = Directory(
    '${documents.path}/saves/${FirmSaveStore.rivalStatesFolderName}',
  );
  if (!rivals.existsSync()) {
    return null;
  }
  final List<File> files = rivals
      .listSync()
      .whereType<File>()
      .where((File file) => file.path.endsWith('.json'))
      .toList();
  if (files.length != 1) {
    return null;
  }
  try {
    return RivalsState.fromJson(parseJson(files.single.readAsStringSync()));
  } catch (_) {
    return null;
  }
}

HouseState? _houseStateOnDisk(Directory documents) {
  final Directory houses = Directory(
    '${documents.path}/saves/${FirmSaveStore.houseStatesFolderName}',
  );
  if (!houses.existsSync()) {
    return null;
  }
  final List<File> files = houses
      .listSync()
      .whereType<File>()
      .where((File file) => file.path.endsWith('.json'))
      .toList();
  if (files.length != 1) {
    return null;
  }
  try {
    return HouseState.fromJson(parseJson(files.single.readAsStringSync()));
  } catch (_) {
    return null;
  }
}

/// The one client book standing in the documents folder's
/// saves folder's clients folder beside the firm, read the
/// way [_houseStateOnDisk] reads the household.
ClientBookState? _clientBookStateOnDisk(Directory documents) {
  final Directory books = Directory(
    '${documents.path}/saves/${FirmSaveStore.clientBooksFolderName}',
  );
  if (!books.existsSync()) {
    return null;
  }
  final List<File> files = books
      .listSync()
      .whereType<File>()
      .where((File file) => file.path.endsWith('.json'))
      .toList();
  if (files.length != 1) {
    return null;
  }
  try {
    return ClientBookState.fromJson(parseJson(files.single.readAsStringSync()));
  } catch (_) {
    return null;
  }
}

/// Reads the one bankruptcy record standing in the folder's
/// saves, synchronously, or null when no record file has
/// landed yet or the folder holds more than one — the
/// companion of [_houseStateOnDisk] for the record that
/// stands in the saves folder's bankruptcies folder beside
/// the firm.
BankruptcyState? _bankruptcyStateOnDisk(Directory documents) {
  final Directory records = Directory(
    '${documents.path}/saves/${FirmSaveStore.bankruptcyStatesFolderName}',
  );
  if (!records.existsSync()) {
    return null;
  }
  final List<File> files = records
      .listSync()
      .whereType<File>()
      .where((File file) => file.path.endsWith('.json'))
      .toList();
  if (files.length != 1) {
    return null;
  }
  try {
    return BankruptcyState.fromJson(parseJson(files.single.readAsStringSync()));
  } catch (_) {
    return null;
  }
}

/// Reads the one client book standing in the folder's saves,
/// synchronously, or null when no book file has landed yet or
/// the folder holds more than one. A synchronous read can stand
/// inside [_settleUntil]'s condition, where an awaited one could
/// not — the companion of [_readOnlySavedFirm] for the book that
/// stands in the saves folder's clients folder beside the firm.
ClientBookState? _clientBookOnDisk(Directory documents) {
  final Directory books = Directory(
    '${documents.path}/saves/${FirmSaveStore.clientBooksFolderName}',
  );
  if (!books.existsSync()) {
    return null;
  }
  final List<File> files = books
      .listSync()
      .whereType<File>()
      .where((File file) => file.path.endsWith('.json'))
      .toList();
  if (files.length != 1) {
    return null;
  }
  try {
    return ClientBookState.fromJson(parseJson(files.single.readAsStringSync()));
  } catch (_) {
    return null;
  }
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

/// Waits for the founding load to complete after Open the Office
/// is tapped: the founding morning's paper standing over the
/// office is the load's own completion sign (Decision 83 — every
/// founding presents it). The load is real work — the starter
/// pack's asset reads and their parse — begun in the test's
/// fake-async zone, so it advances only while the real event
/// loop turns; its length is the machine's, not the test's. The
/// founding walks once gave it a fixed 250-millisecond window,
/// which a slow machine outruns while the load itself succeeds:
/// the wait therefore stands on the condition, in the long form,
/// on the standing rule for waits whose chain runs through real
/// file work. It ends when the paper stands, and not before.
Future<void> _awaitFoundingPaper(WidgetTester tester) async {
  await _settleUntilLong(
    tester,
    () => find.byType(NewspaperPage).evaluate().isNotEmpty,
  );
}

/// Stands the founding page on the Real World set by the
/// founding state's own field — the field the set's card
/// wrote before Gregory's ruling of Dec 24, 2026 made the
/// set a coming soon feature at the selection: named and
/// visible on the page, its plaque disabled, its taking
/// refused. The machinery standing under the selection —
/// the set's packs, its era chain, its saves and restores —
/// stands exactly as built, and the walks that exercise it
/// stand the state directly, here. The press of the standing
/// difficulty's card that follows changes nothing — the
/// standing tier stands chosen again — and turns the page,
/// so the office plaque reads the choice as it reads a
/// player's.
Future<void> _standFoundingOnRealWorld(WidgetTester tester) async {
  final FirmNamingPage page = tester.widget<FirmNamingPage>(
    find.byType(FirmNamingPage),
  );
  page.state.dataSet = GameDataSet.realWorld;
  final String difficultyTitle = switch (page.state.difficulty) {
    Difficulty.classroom => 'Classroom',
    Difficulty.standard => 'Standard',
    Difficulty.hardcore => 'Hardcore',
  };
  final Finder standingDifficulty = find.descendant(
    of: find.byType(FirmNamingPage),
    matching: find.widgetWithText(ElevatedButton, difficultyTitle),
  );
  await tester.ensureVisible(standingDifficulty);
  await tester.pumpAndSettle();
  await tester.tap(standingDifficulty);
  await tester.pumpAndSettle();
}

/// Walks the founding flow the way the founding test does and ends
/// standing in the office: New Firm, Done through both creators in
/// order (head broker, then assistant) with the default characters,
/// the founding suggestion as the firm name, and Open the Office,
/// with the real pack load awaited on its completion. The
/// founding morning opens with its paper (Decision 83): it stands
/// over the office as the walk arrives, and the walk dismisses it
/// before the office's business, as a player does.
Future<void> _foundAndOpenOffice(WidgetTester tester) async {
  await tester.tap(find.text('New Firm'));
  await tester.pumpAndSettle();
  await tester.ensureVisible(find.text('Next'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Next'));
  await tester.pumpAndSettle();
  await tester.ensureVisible(find.text('Done'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Done'));
  await tester.pumpAndSettle();
  await tester.tap(find.widgetWithText(ElevatedButton, 'Chen & Co.'));
  await tester.pumpAndSettle();
  // The century choice stands at the head of the naming page
  // (Decisions 136 and 137): nothing is preselected, and the
  // office does not open until a century stands chosen. The
  // walk stands the founding on the historical set by the
  // founding state's own field (see
  // _standFoundingOnRealWorld): the page presents the set as
  // coming soon and refuses its taking, and the machinery
  // under the selection is what the walk exercises.
  await _standFoundingOnRealWorld(tester);
  await tester.ensureVisible(find.text('Open the Office'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Open the Office'));
  await _awaitFoundingPaper(tester);
  expect(find.byType(NewspaperPage), findsOneWidget);
  await _dismissPaperIfStanding(tester);
  expect(find.byType(OfficePage), findsOneWidget);
}

/// Backs out of the office to the title screen, one page at a
/// time — the founding chain: office, firm naming, the assistant
/// creator, the head broker creator, title — the way the decline
/// test walks it. Stands in the office when called.
Future<void> _leaveOfficeToTitle(WidgetTester tester) async {
  await _backFromOffice(tester);
  for (int i = 0; i < 2; i++) {
    await tester.pageBack();
    await tester.pumpAndSettle();
  }
  expect(find.text('Continue'), findsOneWidget);
}

/// Steps back from the office by its route. The room carries
/// no AppBar and no back button (Mockup 20: the screen is the
/// room, and its door is the player's way out), so the
/// harness's pageBack — which presses a back button — cannot
/// stand here; the pop is the same motion the system back
/// makes, and it lands where the office's back step always
/// landed. Stands in the office when called.
Future<void> _backFromOffice(WidgetTester tester) async {
  Navigator.of(tester.element(find.byType(OfficePage))).pop();
  await tester.pumpAndSettle();
}

/// Returns to the firm by the title screen's Continue, and waits
/// for its office to stand.
Future<void> _continueToOffice(WidgetTester tester) async {
  await tester.tap(find.text('Continue'));
  await _settleUntil(
    tester,
    () => find.byType(OfficePage).evaluate().isNotEmpty,
  );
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

/// The long form of [_settleUntil], for the bankruptcy
/// build's chains: the presentation writes the judgment
/// through the whole companion set before it pushes its
/// screen, and the restart writes one firm's files, the
/// dynasty's record, and the other firm's removals in a
/// single passage — either can take more turns of the loop
/// than the eighty the standing waits allow.
///
/// The standing rule since the difficulty wiring build: any
/// wait whose condition reads a saved file takes this long
/// form. A turn's save writes the firm and its eight
/// companion files through the one serialized chain, and a
/// read that polls for the landed file can need more turns
/// of the loop than the eighty the short form allows — the
/// short form stands for waits on the interface alone.
Future<void> _settleUntilLong(
  WidgetTester tester,
  bool Function() condition,
) async {
  for (int i = 0; i < 400 && !condition(); i++) {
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
/// A head broker for the era tests: the founding engine's own
/// Elias Chen, at the age the test names, tenure from 1926.
OfficeCharacter _eraBroker({required int ageYears}) {
  return OfficeCharacter(
    role: CharacterRole.headBroker,
    customization: CharacterCustomization(
      displayName: 'Elias Chen',
      gender: GenderOption.man,
      ethnicBackground: 'Chinese American',
      hairStyle: 'Side Part',
      hairColor: 'Black',
      ageYears: ageYears,
      outfit: 'Three-Piece Suit',
    ),
    tenureStartYear: 1926,
  );
}

/// An assistant for the era tests: the founding engine's own
/// Clara Doyle, tenure from 1926.
OfficeCharacter _eraAssistant() {
  return OfficeCharacter(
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
  );
}

/// Builds an engine standing on a chosen morning, through the
/// save-and-restore door: a founding engine's save re-seated
/// with its clock on [date] and the people the test names. The
/// era tests seat firms at the Era 1 boundary this way, the
/// changeover machinery being built and proven at the boundary
/// without a decade of play to reach it.
GameEngine _engineStandingAt(
  MarketDataPack pack, {
  required GameDate date,
  required OfficeCharacter headBroker,
  required OfficeCharacter assistant,
}) {
  final GameSave base = _foundingEngine(pack)
      .makeSave(firmID: 'firm-era-test', firmName: 'Test and Co.');
  final GameSave save = GameSave(
    firmID: base.firmID,
    firmName: base.firmName,
    packID: base.packID,
    packVersion: base.packVersion,
    config: base.config,
    clock: GameClock(startDate: date, granularity: StepGranularity.weekly),
    firmPortfolio: base.firmPortfolio,
    random: base.random,
    headBroker: headBroker,
    assistant: assistant,
    resolutionHistory: base.resolutionHistory,
    corporateActionHistory: base.corporateActionHistory,
  );
  return GameEngine.restoring(save: save, pack: pack);
}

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

/// The founding engine of [_foundingEngine] under another
/// posture: the same seed, people, and first step, with the
/// difficulty the posture tests seat.
GameEngine _foundingEngineWithDifficulty(
  MarketDataPack pack,
  Difficulty difficulty,
) {
  final GameEngine engine = GameEngine(
    config: GameConfig(seed: 42, difficulty: difficulty, rivalCount: 0),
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

/// A minimal pack for the venture tests: the desk's machinery
/// reads no prices, so the pack carries one placeholder
/// company and no series — the founding engine steps onto
/// January 2, 1926 over it exactly as it does over the lag
/// fixture's pack.
/// A fixture pack in the Invented Century trial form
/// (placeholder standing, invented names, staggered listing
/// dates), carrying the 0.15.x line's offering population in
/// miniature: a roster offering open on the mockup's morning,
/// one standing ahead, an off-roster name resolving in
/// stages, and two offerings that never complete — one of
/// each kind — for the withdrawal road.
MarketDataPack _offeringFixturePack() {
  Company fixtureCompany(String id, String name, GameDate listing) {
    return Company(
      id: id,
      name: name,
      eraAbbreviation: null,
      eraAbbreviationVerification: VerificationStatus.placeholder,
      modernSymbol: null,
      modernSymbolVerification: VerificationStatus.placeholder,
      industry: 'Testing',
      listingDate: listing,
      delisting: null,
      note: 'Test fixture.',
    );
  }

  return MarketDataPack(
    packID: 'offering-fixture-pack',
    packVersion: 1,
    companies: <Company>[
      fixtureCompany(
        'meridian-radio',
        'Meridian Radio Corporation',
        const GameDate(year: 1928, month: 10, day: 15),
      ),
      fixtureCompany(
        'allegheny-phonograph',
        'Allegheny Phonograph Company',
        const GameDate(year: 1928, month: 10, day: 24),
      ),
      fixtureCompany(
        'harbor-light',
        'Harbor Light Electric Company',
        const GameDate(year: 1929, month: 3, day: 1),
      ),
    ],
    series: <PriceSeries>[
      PriceSeries(
        companyID: 'meridian-radio',
        points: const <PricePoint>[
          PricePoint(
            date: GameDate(year: 1928, month: 10, day: 15),
            closeEighths: PriceEighths(168),
            verification: VerificationStatus.placeholder,
          ),
          PricePoint(
            date: GameDate(year: 1928, month: 10, day: 22),
            closeEighths: PriceEighths(176),
            verification: VerificationStatus.placeholder,
          ),
        ],
      ),
      PriceSeries(
        companyID: 'allegheny-phonograph',
        points: const <PricePoint>[
          PricePoint(
            date: GameDate(year: 1928, month: 10, day: 24),
            closeEighths: PriceEighths(128),
            verification: VerificationStatus.placeholder,
          ),
        ],
      ),
    ],
    events: const <MarketEvent>[],
    offerings: <OfferingRecord>[
      OfferingRecord(
        id: 'offering-meridian-radio',
        companyID: 'meridian-radio',
        name: 'Meridian Radio Corporation',
        tradeLine: 'Radio Receivers and Cabinets',
        kind: OfferingKind.rosterArrival,
        offeringDate: const GameDate(year: 1928, month: 10, day: 10),
        firstTradingDate: const GameDate(year: 1928, month: 10, day: 15),
        offeringPriceCents: 2000,
        sizingForm: OfferingSizingForm.fixedTicket,
        allottedShares: 200,
        rangeMinShares: null,
        rangeMaxShares: null,
        role: 'Participant',
        announcementLeadDays: 12,
        dateStanding: OfferingDateStanding.exact,
        dateStandingWords: null,
        completes: true,
        withdrawalDate: null,
        withdrawalWord: null,
        sourceNote: 'Fixture source.',
        verification: VerificationStatus.placeholder,
      ),
      OfferingRecord(
        id: 'offering-allegheny-phonograph',
        companyID: 'allegheny-phonograph',
        name: 'Allegheny Phonograph Company',
        tradeLine: 'Phonographs and Records',
        kind: OfferingKind.rosterArrival,
        offeringDate: const GameDate(year: 1928, month: 10, day: 18),
        firstTradingDate: const GameDate(year: 1928, month: 10, day: 24),
        offeringPriceCents: 1500,
        sizingForm: OfferingSizingForm.fixedTicket,
        allottedShares: 100,
        rangeMinShares: null,
        rangeMaxShares: null,
        role: null,
        announcementLeadDays: 10,
        dateStanding: OfferingDateStanding.exact,
        dateStandingWords: null,
        completes: true,
        withdrawalDate: null,
        withdrawalWord: null,
        sourceNote: 'Fixture source.',
        verification: VerificationStatus.placeholder,
      ),
      OfferingRecord(
        id: 'offering-klamath-timber',
        companyID: null,
        name: 'Klamath Timber and Land Company',
        tradeLine: 'Timber Lands',
        kind: OfferingKind.offRosterStaged,
        offeringDate: const GameDate(year: 1928, month: 10, day: 31),
        firstTradingDate: null,
        offeringPriceCents: 1000,
        sizingForm: OfferingSizingForm.offerRange,
        allottedShares: null,
        rangeMinShares: 50,
        rangeMaxShares: 500,
        role: null,
        announcementLeadDays: 9,
        dateStanding: OfferingDateStanding.boundedClaim,
        dateStandingWords: 'Trading evidenced by November 1928.',
        completes: true,
        withdrawalDate: null,
        withdrawalWord: null,
        stages: const <OfferingStage>[
          OfferingStage(
            kind: OfferingStageKind.feesAtClosing,
            date: GameDate(year: 1928, month: 11, day: 30),
            valueAfterCents: 25000,
            feeCents: 750,
            note: 'The closing lands.',
          ),
          OfferingStage(
            kind: OfferingStageKind.interimMark,
            date: GameDate(year: 1929, month: 6, day: 28),
            valueAfterCents: 28000,
            note: 'The mark lands.',
          ),
          OfferingStage(
            kind: OfferingStageKind.finalOutcome,
            date: GameDate(year: 1931, month: 6, day: 30),
            valueAfterCents: 31000,
            note: 'The outcome lands.',
          ),
        ],
        sourceNote: 'Fixture source.',
        verification: VerificationStatus.placeholder,
      ),
      OfferingRecord(
        id: 'offering-interstate-vending',
        companyID: null,
        name: 'Interstate Vending Machine Company',
        tradeLine: 'Vending Machines',
        kind: OfferingKind.offRosterStaged,
        offeringDate: const GameDate(year: 1928, month: 10, day: 2),
        firstTradingDate: null,
        offeringPriceCents: 2500,
        sizingForm: OfferingSizingForm.fixedTicket,
        allottedShares: 100,
        rangeMinShares: null,
        rangeMaxShares: null,
        role: null,
        announcementLeadDays: 14,
        dateStanding: OfferingDateStanding.exact,
        dateStandingWords: null,
        completes: false,
        withdrawalDate: const GameDate(year: 1928, month: 10, day: 5),
        withdrawalWord: 'Withdrawn',
        sourceNote: 'Fixture source.',
        verification: VerificationStatus.placeholder,
      ),
      OfferingRecord(
        id: 'offering-harbor-light',
        companyID: 'harbor-light',
        name: 'Harbor Light Electric Company',
        tradeLine: 'Electric Lamps and Fixtures',
        kind: OfferingKind.rosterArrival,
        offeringDate: const GameDate(year: 1928, month: 10, day: 10),
        firstTradingDate: const GameDate(year: 1928, month: 10, day: 17),
        offeringPriceCents: 1200,
        sizingForm: OfferingSizingForm.fixedTicket,
        allottedShares: 100,
        rangeMinShares: null,
        rangeMaxShares: null,
        role: null,
        announcementLeadDays: 12,
        dateStanding: OfferingDateStanding.exact,
        dateStandingWords: null,
        completes: false,
        withdrawalDate: const GameDate(year: 1928, month: 10, day: 12),
        withdrawalWord: 'Withdrawn',
        sourceNote: 'Fixture source.',
        verification: VerificationStatus.placeholder,
      ),
    ],
    dataStatus: VerificationStatus.placeholder,
  );
}

/// A client book standing for the offering tests: one key
/// account, Josie Bacon's, with cash of her own, and the
/// pooled book beside it.
ClientBookState _offeringClientBook(GameDate openedOn) {
  return ClientBookState(
    openedOn: openedOn,
    difficulty: Difficulty.standard.rawValue,
    clients: <ClientAccountState>[
      ClientAccountState(
        clientID: 'josie-bacon',
        joinedOn: openedOn,
        standing: 70,
        cashCents: 500000,
      ),
    ],
    pooled: PooledBookState(
      clientCount: 20,
      combinedFundsCents: 600000,
      standing: 60,
    ),
  );
}

MarketDataPack _ventureFixturePack() {
  return MarketDataPack(
    packID: 'venture-fixture-pack',
    packVersion: 1,
    companies: <Company>[
      Company(
        id: 'venture-co',
        name: 'Venture Company',
        eraAbbreviation: 'VEN',
        eraAbbreviationVerification: VerificationStatus.placeholder,
        modernSymbol: null,
        modernSymbolVerification: VerificationStatus.placeholder,
        industry: 'Testing',
        listingDate: const GameDate(year: 1926, month: 1, day: 1),
        delisting: null,
        note: 'Test fixture.',
      ),
    ],
    series: const <PriceSeries>[],
    events: const <MarketEvent>[],
    dataStatus: VerificationStatus.placeholder,
  );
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

/// Presses one of the board sort headers, scrolling it into
/// view first the way a player would.
Future<void> _tapBoardHeader(WidgetTester tester, String key) async {
  final Finder header = find.descendant(
    of: find.byType(TradingFloorPage),
    matching: find.byKey(ValueKey<String>(key)),
  );
  await tester.ensureVisible(header);
  await tester.pumpAndSettle();
  await tester.tap(header);
  await tester.pumpAndSettle();
}

/// Presses one of the holdings grid sort headers, scrolling it
/// into view first the way a player would.
Future<void> _tapPortfolioHeader(WidgetTester tester, String key) async {
  final Finder header = find.descendant(
    of: find.byType(PortfolioPage),
    matching: find.byKey(ValueKey<String>(key)),
  );
  await tester.ensureVisible(header);
  await tester.pumpAndSettle();
  await tester.tap(header);
  await tester.pumpAndSettle();
}

/// The order the board rows stand in, read from the rows own
/// places on the page: company ids from top to bottom.
List<String> _boardOrder(WidgetTester tester, MarketDataPack pack) {
  final List<({String id, double y})> placed = <({String id, double y})>[];
  for (final Company company in pack.companies) {
    final Finder row = find.descendant(
      of: find.byType(TradingFloorPage),
      matching: find.byKey(ValueKey<String>('board-row-${company.id}')),
    );
    placed.add((id: company.id, y: tester.getCenter(row).dy));
  }
  placed.sort((({String id, double y}) a, ({String id, double y}) b) {
    return a.y.compareTo(b.y);
  });
  return <String>[for (final ({String id, double y}) entry in placed) entry.id];
}

/// The order the board should stand in under a sort, worked out
/// from the pack itself at the given date: the visible point and
/// the point before it read from each series, the sink rule laid
/// over the resting pack order. Nothing here is written down by
/// hand — a changed pack changes the expectation with it.
List<String> _expectedBoardOrder(
  MarketDataPack pack,
  GameDate asOf,
  String column,
  bool ascending,
) {
  int? figure(Company company) {
    final PriceSeries? series = pack.seriesFor(company.id);
    if (series == null) {
      return null;
    }
    final List<PricePoint> points = List<PricePoint>.of(series.points)
      ..sort((PricePoint a, PricePoint b) => a.date.compareTo(b.date));
    PricePoint? previous;
    PricePoint? current;
    for (final PricePoint point in points) {
      if (point.date > asOf) {
        break;
      }
      previous = current;
      current = point;
    }
    switch (column) {
      case 'price':
        return current?.closeEighths.eighths;
      case 'change':
        if (current == null || previous == null) {
          return null;
        }
        return current.closeEighths.eighths - previous.closeEighths.eighths;
      default:
        return null;
    }
  }

  final List<Company> companies = List<Company>.of(pack.companies);
  if (column == 'company') {
    companies.sort((Company a, Company b) {
      return ascending ? a.name.compareTo(b.name) : b.name.compareTo(a.name);
    });
    return <String>[for (final Company company in companies) company.id];
  }
  final List<MapEntry<int, Company>> decorated = <MapEntry<int, Company>>[
    for (int i = 0; i < companies.length; i++)
      MapEntry<int, Company>(i, companies[i]),
  ];
  decorated.sort((MapEntry<int, Company> a, MapEntry<int, Company> b) {
    final int? fa = figure(a.value);
    final int? fb = figure(b.value);
    int result;
    if (fa == null && fb == null) {
      result = 0;
    } else if (fa == null) {
      result = 1;
    } else if (fb == null) {
      result = -1;
    } else {
      result = ascending ? fa.compareTo(fb) : fb.compareTo(fa);
    }
    return result != 0 ? result : a.key.compareTo(b.key);
  });
  return <String>[for (final MapEntry<int, Company> e in decorated) e.value.id];
}

/// Buys a holding on the floor the way a player does: the row,
/// the typed quantity, the Buy plaque. Stands on the floor when
/// called, and leaves the floor standing.
Future<void> _buyOnFloor(
  WidgetTester tester,
  String companyID,
  int shares,
) async {
  await tester.ensureVisible(
    find.byKey(ValueKey<String>('board-row-$companyID')),
  );
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(ValueKey<String>('board-row-$companyID')));
  await tester.pumpAndSettle();
  final Finder quantityField = find.byKey(
    const ValueKey<String>('order-quantity'),
  );
  await tester.ensureVisible(quantityField);
  await tester.pumpAndSettle();
  await tester.enterText(quantityField, '$shares');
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
  expect(find.textContaining('Bought $shares shares'), findsOneWidget);
}

/// The order the holdings rows stand in, read from the company
/// names own places in the grid: names from top to bottom.
List<String> _portfolioOrder(WidgetTester tester, List<String> names) {
  final List<({String name, double y})> placed = <({String name, double y})>[];
  for (final String name in names) {
    final Finder cell = find.descendant(
      of: find.byType(PortfolioPage),
      matching: find.text(name),
    );
    placed.add((name: name, y: tester.getCenter(cell).dy));
  }
  placed.sort((({String name, double y}) a, ({String name, double y}) b) {
    return a.y.compareTo(b.y);
  });
  return <String>[
    for (final ({String name, double y}) entry in placed) entry.name,
  ];
}

/// The order the holdings grid should stand in under a sort,
/// worked out from a mirror engine positions and the pack at
/// the given date: the same figures the rows print, the sink
/// rule laid over the resting name order.
List<String> _expectedPortfolioOrder(
  List<Position> positions,
  MarketDataPack pack,
  GameDate asOf,
  String column,
  bool ascending,
) {
  String nameOf(Position position) {
    return pack.company(position.companyID)?.name ?? position.companyID;
  }

  int? figure(Position position) {
    final PricePoint? point = pack.priceOf(position.companyID, asOf: asOf);
    switch (column) {
      case 'shares':
        return position.shares;
      case 'price-paid':
        return position.averageCostCentsPerShare;
      case 'current-price':
        return point?.closeEighths.eighths;
      case 'total-value':
        return point?.closeEighths.settlementCents(shares: position.shares);
      case 'gain-or-loss':
        final int? value = point?.closeEighths.settlementCents(
          shares: position.shares,
        );
        return value == null ? null : value - position.totalCostCents;
      default:
        return null;
    }
  }

  final List<Position> resting = List<Position>.of(positions)
    ..sort((Position a, Position b) => nameOf(a).compareTo(nameOf(b)));
  if (column == 'company') {
    final List<Position> ordered = ascending
        ? resting
        : resting.reversed.toList();
    return <String>[for (final Position position in ordered) nameOf(position)];
  }
  final List<MapEntry<int, Position>> decorated = <MapEntry<int, Position>>[
    for (int i = 0; i < resting.length; i++)
      MapEntry<int, Position>(i, resting[i]),
  ];
  decorated.sort((MapEntry<int, Position> a, MapEntry<int, Position> b) {
    final int? fa = figure(a.value);
    final int? fb = figure(b.value);
    int result;
    if (fa == null && fb == null) {
      result = 0;
    } else if (fa == null) {
      result = 1;
    } else if (fb == null) {
      result = -1;
    } else {
      result = ascending ? fa.compareTo(fb) : fb.compareTo(fa);
    }
    return result != 0 ? result : a.key.compareTo(b.key);
  });
  return <String>[
    for (final MapEntry<int, Position> e in decorated) nameOf(e.value),
  ];
}
