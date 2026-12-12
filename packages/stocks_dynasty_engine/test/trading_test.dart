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
      // Trade value 10 shares at 10000 cents = 100000. The 1924
      // schedule charges $25.00 per 100 shares in the $100 band,
      // so 10 shares pay 250. Total cost 100250.
      expect(fill.tradeValueCents, 100000);
      expect(fill.commissionCents, 250);
      expect(fill.cashDeltaCents, -100250);
      expect(engine.firmPortfolio.cashCents, 1000000 - 100250);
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
      // February price is 11000. Trade value 110000, commission
      // 250 (the same $100 band), proceeds 109750, basis 100250,
      // gain 9500.
      expect(fill.cashDeltaCents, 109750);
      expect(fill.realizedGainCents, 9500);
      expect(engine.firmPortfolio.realizedGainCents, 9500);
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

    test('testCommissionStandsOnTheRateCardAfterMayDay', () {
      final schedule = CommissionSchedule.nyseFixed;
      // The November 1974 form, uplifted, stands as the firm's
      // rate card in the negotiated era: 100 shares of a $40
      // stock pay the 1973-uplifted figure in 1980 and in 2020
      // alike, until the negotiated-rates mechanic is built.
      final modern = const GameDate(year: 2020, month: 6, day: 1);
      expect(
          schedule.commissionCentsOn(modern,
              priceEighths: PriceEighths(320), shares: 100),
          6380);
      final early = const GameDate(year: 1926, month: 6, day: 1);
      expect(
          schedule.commissionCentsOn(early,
              priceEighths: PriceEighths(800), shares: 10),
          250);
    });

    test('testExecuteOnClientPortfolioKeepsThePursesApart', () {
      final engine = Fixtures.engine();
      final client = Portfolio(cashCents: 500000);
      final outcome = engine.executeOn(
          const Order(
              side: OrderSide.buy, companyID: 'steady-rail', shares: 10),
          client);
      expect(outcome, isA<OrderFilled>());
      final fill = (outcome as OrderFilled).fill;
      expect(fill.commissionCents, 250);
      expect(client.cashCents, 500000 - 100250);
      expect(client.sharesOf('steady-rail'), 10);
      expect(engine.firmPortfolio.cashCents, 1000000);
      expect(engine.firmPortfolio.sharesOf('steady-rail'), 0);
    });

    test('testExecuteOnClientPortfolioRefusesBeyondItsCash', () {
      final engine = Fixtures.engine();
      final client = Portfolio(cashCents: 100000);
      final outcome = engine.executeOn(
          const Order(
              side: OrderSide.buy, companyID: 'steady-rail', shares: 10),
          client);
      expect(outcome, const OrderRejected(OrderRejection.insufficientCash));
      expect(client.cashCents, 100000);
    });

    test('testExecuteAsOfPricesAtTheEarlierTape', () {
      // The tape-lag execution (the technology pass, 0.4.x): an
      // order priced as of an earlier date fills at that date's
      // latest known price — February's 11000-cent point is the
      // standing price in February, but an order worked as of
      // January fills at January's 10000.
      final engine = Fixtures.engine();
      engine.step(); // February: the standing price is 11000.
      final outcome = engine.execute(
        const Order(side: OrderSide.buy, companyID: 'steady-rail', shares: 10),
        asOf: const GameDate(year: 1926, month: 1, day: 1),
      );
      expect(outcome, isA<OrderFilled>());
      final fill = (outcome as OrderFilled).fill;
      expect(fill.tradeValueCents, 100000);
      expect(fill.commissionCents, 250);
      expect(engine.firmPortfolio.cashCents, 1000000 - 100250);
      // The standing execution on the same morning prices at
      // February, unchanged: the asOf road is taken only when a
      // caller names it.
      final standing = engine.execute(const Order(
          side: OrderSide.buy, companyID: 'steady-rail', shares: 10));
      expect((standing as OrderFilled).fill.tradeValueCents, 110000);
    });
  });
}
