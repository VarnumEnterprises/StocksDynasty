import 'package:stocks_dynasty_engine/stocks_dynasty_engine.dart';
import 'package:test/test.dart';

import 'fixtures.dart';

/// Transcribed from the Swift suite's DelistingTests.swift.
/// Delisting rules from the design brief: a company stays tradable
/// until the day it is actually delisted, and holdings resolve by the
/// real cause and value of the delisting.
void main() {
  group('DelistingTests', () {
    test('testCompanyTradableUntilDelistingDay', () {
      final pack = Fixtures.pack();
      final target = pack.company('takeover-target');
      expect(
          target?.isTradable(on: const GameDate(year: 1926, month: 3, day: 14)),
          isTrue);
      expect(
          target?.isTradable(on: const GameDate(year: 1926, month: 3, day: 15)),
          isFalse);
      expect(
          target?.isTradable(on: const GameDate(year: 1926, month: 4, day: 1)),
          isFalse);
    });

    test('testTakeoverPaysDealTerms', () {
      final engine = Fixtures.engine();
      engine.execute(const Order(
          side: OrderSide.buy, companyID: 'takeover-target', shares: 10));
      final cashBefore = engine.firmPortfolio.cashCents;
      engine.step();
      engine.step();
      final report = engine.step();
      expect(report.newDate, const GameDate(year: 1926, month: 4, day: 1));
      expect(report.resolutions.length, 1);
      final resolution = report.resolutions[0];
      expect(resolution.cause, DelistingCause.mergerOrAcquisition);
      expect(resolution.shares, 10);
      expect(resolution.payoutCents, 150000);
      expect(engine.firmPortfolio.cashCents, cashBefore + 150000);
      expect(engine.firmPortfolio.sharesOf('takeover-target'), 0);
    });

    test('testBankruptcyPaysRecordedDelistingValue', () {
      final engine = Fixtures.engine();
      engine.execute(const Order(
          side: OrderSide.buy, companyID: 'doomed-bank', shares: 10));
      final cashBefore = engine.firmPortfolio.cashCents;
      engine.step();
      engine.step();
      final report = engine.step();
      final resolution = report.resolutions
          .where((r) => r.companyID == 'doomed-bank')
          .firstOrNull;
      expect(resolution, isNotNull);
      expect(resolution?.cause, DelistingCause.bankruptcy);
      expect(resolution?.payoutCents, 0);
      expect(engine.firmPortfolio.cashCents, cashBefore);
      expect(engine.firmPortfolio.sharesOf('doomed-bank'), 0);
      // The loss lands in realized gain: cost was 10 shares at 5000
      // plus the 175 commission (the 1924 schedule's $10 to
      // $99.875 band at $50, per 100 shares $17.50), for a basis
      // of 50175.
      expect(resolution?.realizedGainCents, -50175);
    });

    test('testExchangeMoveKeepsHoldingOpen', () {
      final engine = Fixtures.engine();
      engine.execute(const Order(
          side: OrderSide.buy, companyID: 'mover-line', shares: 10));
      engine.step();
      engine.step();
      final report = engine.step();
      expect(report.resolutions, isEmpty);
      expect(engine.firmPortfolio.sharesOf('mover-line'), 10);
      // Trading continues after the move.
      final outcome = engine.execute(const Order(
          side: OrderSide.sell, companyID: 'mover-line', shares: 5));
      expect(outcome, isA<OrderFilled>(),
          reason: 'Sale after an exchange move should fill');
    });

    test('testOrderAfterDelistingIsRejected', () {
      final engine = Fixtures.engine();
      engine.step();
      engine.step();
      engine.step();
      final outcome = engine.execute(const Order(
          side: OrderSide.buy, companyID: 'takeover-target', shares: 1));
      expect(outcome, const OrderRejected(OrderRejection.notTradableOnDate));
    });
  });
}
