import 'package:stocks_dynasty_engine/stocks_dynasty_engine.dart';

/// Small hand-built data packs for tests. Every price here is a test
/// fixture value, chosen for arithmetic clarity. No value in this file
/// is historical data.
///
/// Transcribed from the Swift suite's `Fixtures.swift`.
abstract final class Fixtures {
  static OfficeCharacter broker({required String name}) => OfficeCharacter(
        role: CharacterRole.headBroker,
        customization: CharacterCustomization(
          displayName: name,
          gender: GenderOption.woman,
          ethnicBackground: 'Fixture',
          hairStyle: 'Bob',
          hairColor: 'Black',
          ageYears: 34,
          outfit: 'Suit',
        ),
        tenureStartYear: 1926,
      );

  static OfficeCharacter assistant({required String name}) => OfficeCharacter(
        role: CharacterRole.assistant,
        customization: CharacterCustomization(
          displayName: name,
          gender: GenderOption.man,
          ethnicBackground: 'Fixture',
          hairStyle: 'Parted',
          hairColor: 'Brown',
          ageYears: 26,
          outfit: 'Vest',
        ),
        tenureStartYear: 1926,
      );

  static Company company({required String id, DelistingRecord? delisting}) =>
      Company(
        id: id,
        name: 'Fixture $id',
        eraAbbreviation: null,
        eraAbbreviationVerification: VerificationStatus.placeholder,
        modernSymbol: null,
        modernSymbolVerification: VerificationStatus.placeholder,
        industry: 'Fixture',
        listingDate: const GameDate(year: 1926, month: 1, day: 1),
        delisting: delisting,
        note: 'Test fixture.',
      );

  /// Price points from (month, day, eighths) triples. Fixture prices
  /// are whole dollars, so the eighths values are multiples of 8 and
  /// the cent settlements match the cent figures the older fixtures
  /// used: 800 eighths is 100 dollars, settling at 10000 cents.
  static List<PricePoint> points(List<(int, int, int)> values) => [
        for (final (month, day, eighths) in values)
          PricePoint(
            date: GameDate(year: 1926, month: month, day: day),
            closeEighths: PriceEighths(eighths),
            verification: VerificationStatus.placeholder,
          )
      ];

  /// A pack with four companies:
  /// - steady-rail: trades all year, price rises each month.
  /// - takeover-target: delisted 1926-03-15 by acquisition at 15000.
  /// - doomed-bank: delisted 1926-03-20 by bankruptcy at 0.
  /// - mover-line: exchange move on 1926-03-10, trading continues.
  static MarketDataPack pack({bool withEvent = false}) {
    final takeover = DelistingRecord(
      date: const GameDate(year: 1926, month: 3, day: 15),
      cause: DelistingCause.mergerOrAcquisition,
      valuePerShareCents: 15000,
      verification: VerificationStatus.placeholder,
      note: 'Test fixture.',
    );
    final bankruptcy = DelistingRecord(
      date: const GameDate(year: 1926, month: 3, day: 20),
      cause: DelistingCause.bankruptcy,
      valuePerShareCents: 0,
      verification: VerificationStatus.placeholder,
      note: 'Test fixture.',
    );
    final move = DelistingRecord(
      date: const GameDate(year: 1926, month: 3, day: 10),
      cause: DelistingCause.exchangeMove,
      valuePerShareCents: 0,
      verification: VerificationStatus.placeholder,
      note: 'Test fixture.',
    );
    final companies = [
      company(id: 'steady-rail'),
      company(id: 'takeover-target', delisting: takeover),
      company(id: 'doomed-bank', delisting: bankruptcy),
      company(id: 'mover-line', delisting: move),
    ];
    final series = [
      PriceSeries(companyID: 'steady-rail', points: points([(1, 1, 800), (2, 1, 880), (3, 1, 960), (4, 1, 1040)])),
      PriceSeries(companyID: 'takeover-target', points: points([(1, 1, 800), (2, 1, 800), (3, 1, 800)])),
      PriceSeries(companyID: 'doomed-bank', points: points([(1, 1, 400), (2, 1, 320), (3, 1, 80)])),
      PriceSeries(companyID: 'mover-line', points: points([(1, 1, 640), (2, 1, 640), (3, 1, 640), (4, 1, 640)])),
    ];
    final events = <MarketEvent>[];
    if (withEvent) {
      events.add(MarketEvent(
        date: const GameDate(year: 1926, month: 2, day: 14),
        title: 'Fixture Event',
        summary: 'A test event that pauses the clock.',
        sourceNote: 'Test fixture.',
        verification: VerificationStatus.placeholder,
      ));
    }
    return MarketDataPack(
      packID: 'fixture-pack',
      packVersion: 1,
      companies: companies,
      series: series,
      events: events,
      dataStatus: VerificationStatus.placeholder,
    );
  }

  /// A pack with one company, action-co, priced at 800 eighths
  /// (100 dollars) through 1926, carrying a corporate-action log:
  /// a 2-for-1 split on 1926-02-01, a cash dividend of 25 cents
  /// per share on 1926-03-01, and a 10 percent stock dividend
  /// (11-for-10) on 1926-04-01.
  static MarketDataPack actionPack() {
    final companies = [company(id: 'action-co')];
    final series = [
      PriceSeries(companyID: 'action-co', points: points([(1, 1, 800), (2, 1, 800), (3, 1, 800), (4, 1, 800), (5, 1, 800)]))
    ];
    final log = CorporateActionLog(companyID: 'action-co', actions: [
      CorporateAction(
          date: const GameDate(year: 1926, month: 2, day: 1),
          kind: CorporateActionKind.split,
          ratioNumerator: 2,
          ratioDenominator: 1,
          verification: VerificationStatus.placeholder,
          note: 'Test fixture.'),
      CorporateAction(
          date: const GameDate(year: 1926, month: 3, day: 1),
          kind: CorporateActionKind.cashDividend,
          cashPerShareEighthsOfCent: 200,
          verification: VerificationStatus.placeholder,
          note: 'Test fixture.'),
      CorporateAction(
          date: const GameDate(year: 1926, month: 4, day: 1),
          kind: CorporateActionKind.stockDividend,
          ratioNumerator: 11,
          ratioDenominator: 10,
          verification: VerificationStatus.placeholder,
          note: 'Test fixture.'),
    ]);
    return MarketDataPack(
      packID: 'fixture-action-pack',
      packVersion: 2,
      companies: companies,
      series: series,
      events: [],
      corporateActions: [log],
      dataStatus: VerificationStatus.placeholder,
    );
  }

  static GameEngine engine({int seed = 42, MarketDataPack? pack}) {
    final engine = GameEngine(
      config: GameConfig(seed: seed, difficulty: Difficulty.standard, rivalCount: 0),
      pack: pack ?? Fixtures.pack(),
      headBroker: broker(name: 'Ada'),
      assistant: assistant(name: 'Sam'),
    );
    // The engine's normal speed is weekly (Decision 41). The
    // long-standing fixtures were written against monthly steps,
    // so fixture engines switch to monthly fast speed; weekly
    // behavior has its own tests.
    engine.setGranularity(StepGranularity.monthly);
    return engine;
  }
}
