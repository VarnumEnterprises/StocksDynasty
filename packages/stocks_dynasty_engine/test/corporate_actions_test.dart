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
      // 10 shares at 800 eighths settle at 100000 cents; the 1924
      // schedule charges $25.00 per 100 shares in the $100 band,
      // so the commission is 250 and the total basis is 100250.
      expect(engine.firmPortfolio.cashCents, 1299750);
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
          100250);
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
      expect(engine.firmPortfolio.cashCents, 1300250);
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
          100250);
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
      // 5 shares at 800 eighths settle at 50000 cents; the 1924
      // schedule charges $25.00 per 100 shares in the $100 band,
      // so the commission is 125 and the total basis is 50125.
      expect(engine.firmPortfolio.cashCents, 1349875);
      final report = engine.step();
      expect(report.corporateActions.length, 1);
      final applied = report.corporateActions[0];
      // 3-for-2 on 5 shares is 7 whole shares plus a half share.
      // The half share at 100 dollars pays 5000 cents in lieu. The
      // basis carried out is one fifteenth of 50125, which is 3341,
      // so the recorded gain is 1659.
      expect(applied.sharesBefore, 5);
      expect(applied.sharesAfter, 7);
      expect(applied.cashPaidCents, 5000);
      expect(applied.realizedGainCents, 1659);
      expect(engine.firmPortfolio.sharesOf('frac-co'), 7);
      expect(
          engine.firmPortfolio.positionFor('frac-co')?.totalCostCents, 46784);
      expect(engine.firmPortfolio.cashCents, 1354875);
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

    /// A pack carrying Gulf Oil's verified dividend terms as a
    /// fixture (Post-Walk Ruling 7): a cash dividend of 300 eighths
    /// of a cent (37 1/2 cents) per share dated 1926-06-20 — the
    /// record date, the date the pack applies.
    MarketDataPack fractionalDividendPack() {
      final series = [
        PriceSeries(
            companyID: 'gulf-fixture',
            points: Fixtures.points([
              (1, 1, 800),
              (2, 1, 800),
              (3, 1, 800),
              (4, 1, 800),
              (5, 1, 800),
              (6, 1, 800),
              (7, 1, 800)
            ]))
      ];
      final log = CorporateActionLog(companyID: 'gulf-fixture', actions: [
        CorporateAction(
            date: const GameDate(year: 1926, month: 6, day: 20),
            kind: CorporateActionKind.cashDividend,
            cashPerShareEighthsOfCent: 300,
            verification: VerificationStatus.placeholder,
            note:
                "Test fixture: Gulf Oil's verified 37 1/2-cent dividend, payable 1926-07-01 to holders of record 1926-06-20; no ex-dividend date established."),
      ]);
      return MarketDataPack(
        packID: 'fixture-fractional-dividend-pack',
        packVersion: 2,
        companies: [Fixtures.company(id: 'gulf-fixture')],
        series: series,
        events: [],
        corporateActions: [log],
        dataStatus: VerificationStatus.placeholder,
      );
    }

    /// Steps a fresh engine holding [shares] of gulf-fixture through
    /// the six monthly steps to July 1, 1926 and returns the July
    /// step's report: the step that crosses the June 20 dividend.
    StepReport stepAcrossFractionalDividend(int shares) {
      final engine = Fixtures.engine(pack: fractionalDividendPack());
      engine.execute(Order(
          side: OrderSide.buy, companyID: 'gulf-fixture', shares: shares));
      StepReport? report;
      for (var i = 0; i < 6; i++) {
        report = engine.step();
      }
      expect(report!.newDate, const GameDate(year: 1926, month: 7, day: 1));
      expect(report.corporateActions.length, 1);
      expect(report.corporateActions[0].action.kind,
          CorporateActionKind.cashDividend);
      return report;
    }

    test('testFractionalDividendPaysExactlyAtTenShares', () {
      // 10 shares at 300 eighths of a cent is exactly 375 cents:
      // the conversion happens once per payment.
      final report = stepAcrossFractionalDividend(10);
      expect(report.corporateActions[0].cashPaidCents, 375);
    });

    test('testFractionalDividendRoundsHalfUpOncePerPayment', () {
      // 3 shares at 300 is exactly 112.5 cents and pays 113: the
      // half cent rounds up once, for the whole payment, never per
      // share (per-share rounding would pay 114).
      final report = stepAcrossFractionalDividend(3);
      expect(report.corporateActions[0].cashPaidCents, 113);
    });

    test('testFractionalDividendPaysThirtyEightCentsOnOneShare', () {
      // 1 share at 300 is exactly 37.5 cents and pays 38.
      final report = stepAcrossFractionalDividend(1);
      expect(report.corporateActions[0].cashPaidCents, 38);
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

    // The externalRights kind (DATA-DECISIONS-2026-12-12-v49,
    // commissioned by the Data lane): subscription rights for
    // the shares of a DIFFERENT company, recorded-only exactly
    // as rights are. The Pennroad form: the issuer's holders
    // receive rights at one share of the other company for
    // each two shares held.
    MarketDataPack externalRightsPack() {
      final companies = [Fixtures.company(id: 'rail-co')];
      final series = [
        PriceSeries(
            companyID: 'rail-co',
            points: Fixtures.points(
                [(1, 1, 800), (2, 1, 800), (3, 1, 800), (4, 1, 800)]))
      ];
      final log = CorporateActionLog(companyID: 'rail-co', actions: [
        CorporateAction(
            date: const GameDate(year: 1926, month: 3, day: 1),
            kind: CorporateActionKind.externalRights,
            ratioNumerator: 1,
            ratioDenominator: 2,
            verification: VerificationStatus.placeholder,
            note: 'Test fixture: rights to another company.'),
      ]);
      return MarketDataPack(
        packID: 'fixture-external-rights-pack',
        packVersion: 1,
        companies: companies,
        series: series,
        events: [],
        corporateActions: [log],
        dataStatus: VerificationStatus.placeholder,
      );
    }

    test('testExternalRightsPackDecodesFromJson', () {
      // The acceptance the Data lane's reissue waits on: a pack
      // whose JSON carries the token decodes whole, the kind
      // reads back as externalRights, and the entry round-trips.
      final pack = externalRightsPack();
      final decoded = MarketDataPack.fromJson(pack.toJson());
      expect(decoded, pack);
      final action = decoded.corporateActions.single.actions.single;
      expect(action.kind, CorporateActionKind.externalRights);
      expect(action.kind.rawValue, 'externalRights');
      expect(action.ratioNumerator, 1);
      expect(action.ratioDenominator, 2);
      expect(action.isMechanicallyApplied, isFalse);
    });

    test('testExternalRightsCrossingIsRecordedOnly', () {
      final engine = Fixtures.engine(pack: externalRightsPack());
      engine.execute(const Order(
          side: OrderSide.buy, companyID: 'rail-co', shares: 10));
      final cashBefore = engine.firmPortfolio.cashCents;
      final basisBefore =
          engine.firmPortfolio.positionFor('rail-co')?.totalCostCents;
      engine.step(); // February: nothing crosses.
      final report = engine.step(); // March: the rights cross.
      expect(report.corporateActions.length, 1);
      final applied = report.corporateActions[0];
      expect(applied.action.kind, CorporateActionKind.externalRights);
      // Recorded-only, in the standing rights shape: shares,
      // cash, and cost basis all stand exactly as they stood.
      expect(applied.sharesBefore, 10);
      expect(applied.sharesAfter, 10);
      expect(applied.cashPaidCents, 0);
      expect(applied.realizedGainCents, 0);
      expect(engine.firmPortfolio.sharesOf('rail-co'), 10);
      expect(engine.firmPortfolio.cashCents, cashBefore);
      expect(engine.firmPortfolio.positionFor('rail-co')?.totalCostCents,
          basisBefore);
      expect(engine.corporateActionHistory.length, 1);
    });

    // The externalDistribution kind (DATA-DECISIONS-2026-12-13
    // -v55, commissioned by the Data lane): an outright
    // distribution of a DIFFERENT company's shares to the
    // issuer's holders — no consideration, no subscription —
    // recorded-only exactly as external rights are. The test
    // entry is the first application, carried as the reissued
    // 1932 pack will carry it: General Electric, record
    // December 16, 1932, one share of Radio Corporation of
    // America for each six shares held, verified.
    MarketDataPack externalDistributionPack() {
      final companies = [
        Fixtures.company(id: 'general-electric'),
        Fixtures.company(id: 'radio-corporation-of-america'),
      ];
      final series = [
        PriceSeries(
            companyID: 'general-electric',
            points: Fixtures.points([(1, 1, 800)])),
        PriceSeries(
            companyID: 'radio-corporation-of-america',
            points: Fixtures.points([(1, 1, 800)])),
      ];
      final log = CorporateActionLog(companyID: 'general-electric', actions: [
        CorporateAction(
            date: const GameDate(year: 1932, month: 12, day: 16),
            kind: CorporateActionKind.externalDistribution,
            ratioNumerator: 1,
            ratioDenominator: 6,
            successorCompanyID: 'radio-corporation-of-america',
            verification: VerificationStatus.verified,
            note: 'Test fixture: the General Electric distribution entry.'),
      ]);
      return MarketDataPack(
        packID: 'fixture-external-distribution-pack',
        packVersion: 1,
        companies: companies,
        series: series,
        events: [],
        corporateActions: [log],
        dataStatus: VerificationStatus.placeholder,
      );
    }

    test('testExternalDistributionPackDecodesFromJson', () {
      // The acceptance the Data lane's 1932 reissue waits on: a
      // pack whose JSON carries the token decodes whole, the
      // kind reads back as externalDistribution with the
      // entry's own fields intact, and the entry round-trips.
      final pack = externalDistributionPack();
      final decoded = MarketDataPack.fromJson(pack.toJson());
      expect(decoded, pack);
      final action = decoded.corporateActions.single.actions.single;
      expect(action.kind, CorporateActionKind.externalDistribution);
      expect(action.kind.rawValue, 'externalDistribution');
      expect(action.date, const GameDate(year: 1932, month: 12, day: 16));
      expect(action.ratioNumerator, 1);
      expect(action.ratioDenominator, 6);
      expect(action.successorCompanyID, 'radio-corporation-of-america');
      expect(action.verification, VerificationStatus.verified);
      expect(action.isMechanicallyApplied, isFalse);
    });

    test('testExternalDistributionCrossingIsRecordedOnly', () {
      final engine = Fixtures.engine(pack: externalDistributionPack());
      engine.execute(const Order(
          side: OrderSide.buy, companyID: 'general-electric', shares: 12));
      final cashBefore = engine.firmPortfolio.cashCents;
      final basisBefore =
          engine.firmPortfolio.positionFor('general-electric')?.totalCostCents;
      // Monthly steps from January 1926: the step into January
      // 1933 is the one that crosses December 16, 1932.
      StepReport? report;
      for (var i = 0; i < 100 && (report?.corporateActions.isEmpty ?? true);
          i++) {
        report = engine.step();
      }
      expect(report!.newDate, const GameDate(year: 1933, month: 1, day: 1));
      expect(report.corporateActions.length, 1);
      final applied = report.corporateActions[0];
      expect(applied.action.kind, CorporateActionKind.externalDistribution);
      // Recorded-only, in the standing external rights shape:
      // shares, cash, and cost basis all stand exactly as they
      // stood — and no Radio Corporation of America position
      // appears on the issuer's line or anywhere else.
      expect(applied.sharesBefore, 12);
      expect(applied.sharesAfter, 12);
      expect(applied.cashPaidCents, 0);
      expect(applied.realizedGainCents, 0);
      expect(engine.firmPortfolio.sharesOf('general-electric'), 12);
      expect(engine.firmPortfolio.sharesOf('radio-corporation-of-america'), 0);
      expect(engine.firmPortfolio.cashCents, cashBefore);
      expect(
          engine.firmPortfolio.positionFor('general-electric')?.totalCostCents,
          basisBefore);
      expect(engine.corporateActionHistory.length, 1);
    });
  });
}
