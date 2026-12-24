import 'package:stocks_dynasty_engine/stocks_dynasty_engine.dart';
import 'package:test/test.dart';

import 'fixtures.dart';

/// The era reseat (the playthrough fix build): the app layer
/// re-seats the engine on the incoming era's pack at a
/// changeover, and from that moment the engine reads the new
/// pack entire — its prices, its companies, its delisting
/// terms — while the firm's own standing (cash, positions,
/// clock) carries across the seam untouched. The Swift
/// reference carries no reseat; these tests pin the Dart
/// engine's one documented divergence.
void main() {
  group('ReseatTests', () {
    MarketDataPack eraB() {
      final takeover = DelistingRecord(
        date: const GameDate(year: 1926, month: 4, day: 15),
        cause: DelistingCause.mergerOrAcquisition,
        valuePerShareCents: 21000,
        verification: VerificationStatus.placeholder,
        note: 'Test fixture.',
      );
      return MarketDataPack(
        packID: 'fixture-era-b',
        packVersion: 3,
        companies: [
          Fixtures.company(id: 'steady-rail'),
          Fixtures.company(id: 'takeover-target', delisting: takeover),
          Fixtures.company(id: 'new-era-co'),
        ],
        series: [
          PriceSeries(
            companyID: 'steady-rail',
            points: Fixtures.points([(1, 1, 800), (4, 1, 1600)]),
          ),
          PriceSeries(
            companyID: 'takeover-target',
            points: Fixtures.points([(1, 1, 800), (4, 1, 800)]),
          ),
          PriceSeries(
            companyID: 'new-era-co',
            points: Fixtures.points([(4, 1, 400)]),
          ),
        ],
        events: const [],
        dataStatus: VerificationStatus.placeholder,
      );
    }

    test('testReseatStandsTheEngineOnTheNewPack', () {
      final engine = Fixtures.engine();
      expect(engine.pack.packID, 'fixture-pack');
      engine.reseatPack(eraB());
      expect(engine.pack.packID, 'fixture-era-b');
      expect(engine.pack.packVersion, 3);
      // A save taken after the reseat names the new pack, as
      // a save has always named the pack it was made against.
      final save = engine.makeSave(firmID: 'firm-1', firmName: 'Test');
      expect(save.packID, 'fixture-era-b');
      expect(save.packVersion, 3);
    });

    test('testHoldingsAndCashCarryAcrossTheSeam', () {
      final engine = Fixtures.engine();
      final outcome = engine.execute(const Order(
          side: OrderSide.buy, companyID: 'steady-rail', shares: 10));
      expect(outcome, isA<OrderFilled>());
      final cashBefore = engine.firmPortfolio.cashCents;
      engine.reseatPack(eraB());
      expect(engine.firmPortfolio.cashCents, cashBefore);
      expect(engine.firmPortfolio.sharesOf('steady-rail'), 10);
      // The new pack's record prices the holding from the
      // reseat forward: its April point stands at 1600
      // eighths where the old pack read 1040.
      engine.step();
      final report = engine.step();
      expect(report.newDate, const GameDate(year: 1926, month: 3, day: 1));
      final point = engine.pack.priceOf('steady-rail',
          asOf: const GameDate(year: 1926, month: 4, day: 1));
      expect(point?.closeEighths.eighths, 1600);
    });

    test('testDelistingResolvesOnTheNewPacksTerms', () {
      final engine = Fixtures.engine();
      engine.execute(const Order(
          side: OrderSide.buy, companyID: 'takeover-target', shares: 10));
      // On the founding pack the name delisted March 15 at
      // 15000; the reseat lands before that morning, and the
      // new pack's record — April 15 at 21000 — governs.
      engine.reseatPack(eraB());
      engine.step();
      engine.step();
      final report = engine.step();
      expect(report.newDate, const GameDate(year: 1926, month: 4, day: 1));
      expect(report.resolutions, isEmpty);
      final crossed = engine.step();
      expect(crossed.resolutions.length, 1);
      expect(crossed.resolutions.single.payoutCents, 210000);
      expect(engine.firmPortfolio.sharesOf('takeover-target'), 0);
    });

    test('testNewNamesEnterOnTheNewPack', () {
      final engine = Fixtures.engine();
      expect(engine.pack.company('new-era-co'), isNull);
      engine.reseatPack(eraB());
      expect(engine.pack.company('new-era-co'), isNotNull);
    });
  });
}
