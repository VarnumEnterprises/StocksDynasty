import 'package:stocks_dynasty_engine/stocks_dynasty_engine.dart';
import 'package:test/test.dart';

import 'fixtures.dart';

/// Transcribed from the Swift suite's CorporateActionTests
/// (FormatV2Tests.swift).
void main() {
  group('CorporateActionTests', () {
    test('testSplitDoublesSharesAndKeepsTotalBasis', () {
      final engine = Fixtures.engine(pack: Fixtures.actionPack());
      engine.execute(const Order(
          side: OrderSide.buy, companyID: 'action-co', shares: 10));
      // 10 shares at 800 eighths settle at 100000 cents; the 1926
      // prototype commission at 100 basis points is 1000; the total
      // basis is 101000.
      expect(engine.firmPortfolio.cashCents, 899000);
      final report = engine.step();
      expect(report.newDate, const GameDate(year: 1926, month: 2, day: 1));
      expect(report.corporateActions.length, 1);
      final applied = report.corporateActions[0];
      expect(applied.action.kind, CorporateActionKind.split);
      expect(applied.sharesBefore, 10);
      expect(applied.sharesAfter, 20);
      expect(applied.cashPaidCents, 0);
      expect(engine.firmPortfolio.sharesOf('action-co'), 20);
      expect(engine.firmPortfolio.positionFor('action-co')?.totalCostCents,
          101000);
    });

    test('testCashDividendPaysPerShareInCents', () {
      final engine = Fixtures.engine(pack: Fixtures.actionPack());
      engine.execute(const Order(
          side: OrderSide.buy, companyID: 'action-co', shares: 10));
      engine.step(); // February: the split takes the holding to 20 shares.
      final report = engine.step(); // March: the cash dividend.
      expect(report.corporateActions.length, 1);
      final applied = report.corporateActions[0];
      expect(applied.action.kind, CorporateActionKind.cashDividend);
      // 25 cents per share on 20 shares is 500 cents.
      expect(applied.cashPaidCents, 500);
      expect(engine.firmPortfolio.cashCents, 899500);
      expect(engine.firmPortfolio.dividendIncomeCents, 500);
      // A dividend is income, not a sale: no realized gain.
      expect(engine.firmPortfolio.realizedGainCents, 0);
    });

    test('testStockDividendAddsSharesAtSameTotalBasis', () {
      final engine = Fixtures.engine(pack: Fixtures.actionPack());
      engine.execute(const Order(
          side: OrderSide.buy, companyID: 'action-co', shares: 10));
      engine.step(); // Split: 20 shares.
      engine.step(); // Cash dividend.
      final report = engine.step(); // April: 11-for-10 stock dividend.
      expect(report.corporateActions.length, 1);
      expect(report.corporateActions[0].action.kind,
          CorporateActionKind.stockDividend);
      expect(report.corporateActions[0].sharesAfter, 22);
      expect(engine.firmPortfolio.sharesOf('action-co'), 22);
      expect(engine.firmPortfolio.positionFor('action-co')?.totalCostCents,
          101000);
      expect(engine.corporateActionHistory.length, 3);
    });

    /// A pack whose only company splits 3-for-2 on 1926-02-01 and
    /// changes its name on 1926-03-01.
    MarketDataPack fractionalPack() {
      final series = [
        PriceSeries(
            companyID: 'frac-co',
            points: Fixtures.points([(1, 1, 800), (2, 1, 800), (3, 1, 800)]))
      ];
      final log = CorporateActionLog(companyID: 'frac-co', actions: [
        CorporateAction(
            date: const GameDate(year: 1926, month: 2, day: 1),
            kind: CorporateActionKind.split,
            ratioNumerator: 3,
            ratioDenominator: 2,
            verification: VerificationStatus.placeholder,
            note: 'Test fixture.'),
        CorporateAction(
            date: const GameDate(year: 1926, month: 3, day: 1),
            kind: CorporateActionKind.nameChange,
            newName: 'Frac Co Renamed',
            verification: VerificationStatus.placeholder,
            note: 'Test fixture.'),
      ]);
      return MarketDataPack(
        packID: 'fixture-frac-pack',
        packVersion: 2,
        companies: [Fixtures.company(id: 'frac-co')],
        series: series,
        events: [],
        corporateActions: [log],
        dataStatus: VerificationStatus.placeholder,
      );
    }

    test('testFractionalSplitPaysCashInLieu', () {
      final engine = Fixtures.engine(pack: fractionalPack());
      engine.execute(const Order(
          side: OrderSide.buy, companyID: 'frac-co', shares: 5));
      // 5 shares at 800 eighths settle at 50000 cents; commission is
      // the 500 minimum against 500 by value; total basis 50500.
      expect(engine.firmPortfolio.cashCents, 949500);
      final report = engine.step();
      expect(report.corporateActions.length, 1);
      final applied = report.corporateActions[0];
      // 3-for-2 on 5 shares is 7 whole shares plus a half share.
      // The half share at 100 dollars pays 5000 cents in lieu. The
      // basis carried out is one fifteenth of 50500, which is 3366,
      // so the recorded gain is 1634.
      expect(applied.sharesBefore, 5);
      expect(applied.sharesAfter, 7);
      expect(applied.cashPaidCents, 5000);
      expect(applied.realizedGainCents, 1634);
      expect(engine.firmPortfolio.sharesOf('frac-co'), 7);
      expect(
          engine.firmPortfolio.positionFor('frac-co')?.totalCostCents, 47134);
      expect(engine.firmPortfolio.cashCents, 954500);
    });

    test('testRecordedOnlyActionChangesNothingMechanical', () {
      final engine = Fixtures.engine(pack: fractionalPack());
      engine.execute(const Order(
          side: OrderSide.buy, companyID: 'frac-co', shares: 5));
      engine.step(); // The split.
      final cashBefore = engine.firmPortfolio.cashCents;
      final report = engine.step(); // The name change.
      expect(report.corporateActions.length, 1);
      expect(report.corporateActions[0].action.kind,
          CorporateActionKind.nameChange);
      expect(report.corporateActions[0].cashPaidCents, 0);
      expect(engine.firmPortfolio.sharesOf('frac-co'), 7);
      expect(engine.firmPortfolio.cashCents, cashBefore);
    });

    test('testActionsAreNotAppliedTwiceAfterRestore', () {
      final engine = Fixtures.engine(pack: Fixtures.actionPack());
      engine.execute(const Order(
          side: OrderSide.buy, companyID: 'action-co', shares: 10));
      engine.step(); // Split applied: 20 shares.
      final save = engine.makeSave(firmID: 'firm-1', firmName: 'Firm');
      final restored =
          GameEngine.restoring(save: save, pack: Fixtures.actionPack());
      expect(restored.corporateActionHistory.length, 1);
      final report = restored.step(); // March: only the dividend is new.
      expect(report.corporateActions.length, 1);
      expect(report.corporateActions[0].action.kind,
          CorporateActionKind.cashDividend);
      expect(restored.firmPortfolio.sharesOf('action-co'), 20);
    });
  });
}
