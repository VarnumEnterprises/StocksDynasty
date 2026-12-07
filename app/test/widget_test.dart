// Widget tests for the Stocks Dynasty title screen and founding flow.
//
// These replace the flutter create counter test, which named a class the
// app no longer carries. They check the title screen's content, that
// the Settings door opens the settings page, that the New Firm door
// founds a firm and opens its office, and that the founding flow's
// back chain steps one page at a time with its entries kept.

import 'dart:ui' show Size;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stocks_dynasty/main.dart';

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
    // carries the chosen name.
    await tester.tap(find.text('Chen & Co.'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Open the Office'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Open the Office'));
    await tester.pumpAndSettle();

    // Step 3: the office, standing at January 1926 with the Standard
    // starting capital. The default head broker is Elias Chen, so the
    // founding suggestion the flow carries is Chen & Co.
    expect(find.text('Chen & Co.'), findsOneWidget);
    expect(find.text('January 1926'), findsOneWidget);
    expect(find.text('\$10,000'), findsOneWidget);
    expect(
      find.text('The trading floor arrives in the next build.'),
      findsOneWidget,
    );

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
}
