import 'package:stocks_dynasty_engine/stocks_dynasty_engine.dart';
import 'package:test/test.dart';

import 'fixtures.dart';

/// Transcribed from the Swift suite's TradingTests.swift.
void main() {
  group('TradingTests', () {
    test('testBuyDebitsCashWithCommissionAndOpensPosition', () {
      final engine = Fixtures.engine();
      final outcome = engine.execute(const Order(
          side: OrderSide.buy, companyID: 'steady-rail', shares: 10));
      expect(outcome, isA<OrderFilled>());
      final fill = (outcome as OrderFilled).fill;
      // Trade value 10 shares at 10000 cents = 100000. Prototype 1926
      // commission at 100 basis points = 1000. Total cost 101000.
      expect(fill.tradeValueCents, 100000);
      expect(fill.commissionCents, 1000);
      expect(fill.cashDeltaCents, -101000);
      expect(engine.firmPortfolio.cashCents, 1000000 - 101000);
      expect(engine.firmPortfolio.sharesOf('steady-rail'), 10);
    });

    test('testSellCreditsProceedsAndRecordsGain', () {
      final engine = Fixtures.engine();
      engine.execute(const Order(
          side: OrderSide.buy, companyID: 'steady-rail', shares: 10));
      engine.step();
      final outcome = engine.execute(const Order(
          side: OrderSide.sell, companyID: 'steady-rail', shares: 10));
      expect(outcome, isA<OrderFilled>());
      final fill = (outcome as OrderFilled).fill;
      // February price is 11000. Trade value 110000, commission 1100,
      // proceeds 108900, basis 101000, gain 7900.
      expect(fill.cashDeltaCents, 108900);
      expect(fill.realizedGainCents, 7900);
      expect(engine.firmPortfolio.realizedGainCents, 7900);
      expect(engine.firmPortfolio.sharesOf('steady-rail'), 0);
    });

    test('testBuyBeyondCashIsRejected', () {
      final engine = Fixtures.engine();
      // Standard capital is 1000000 cents. Two hundred shares at
      // 10000 cents is 2000000 before commission.
      final outcome = engine.execute(const Order(
          side: OrderSide.buy, companyID: 'steady-rail', shares: 200));
      expect(outcome, const OrderRejected(OrderRejection.insufficientCash));
    });

    test('testSellBeyondHoldingsIsRejected', () {
      final engine = Fixtures.engine();
      final outcome = engine.execute(const Order(
          side: OrderSide.sell, companyID: 'steady-rail', shares: 1));
      expect(outcome, const OrderRejected(OrderRejection.insufficientShares));
    });

    test('testUnknownCompanyIsRejected', () {
      final engine = Fixtures.engine();
      final outcome = engine.execute(const Order(
          side: OrderSide.buy, companyID: 'no-such-company', shares: 1));
      expect(outcome, const OrderRejected(OrderRejection.unknownCompany));
    });

    test('testPriceLookupNeverLooksAhead', () {
      final pack = Fixtures.pack();
      final midJanuary = pack.priceOf('steady-rail',
          asOf: const GameDate(year: 1926, month: 1, day: 15));
      expect(midJanuary?.closeEighths, PriceEighths(800));
      final beforeListing = pack.priceOf('steady-rail',
          asOf: const GameDate(year: 1925, month: 12, day: 31));
      expect(beforeListing, isNull);
    });

    test('testCommissionFallsToZeroInZeroCommissionEra', () {
      final schedule = CommissionSchedule.prototype;
      final modern = const GameDate(year: 2020, month: 6, day: 1);
      expect(
          schedule.commissionCentsOn(modern,
              tradeValueCents: 100000, shares: 10),
          0);
      final early = const GameDate(year: 1926, month: 6, day: 1);
      expect(
          schedule.commissionCentsOn(early,
              tradeValueCents: 100000, shares: 10),
          1000);
    });
  });
}
