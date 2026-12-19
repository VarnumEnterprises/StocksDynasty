// Stocks Dynasty — index options: the desk on the market
// itself (Decision 144, Dec 16, 2026), on
// ERA6-INSTRUMENTS-DESIGN-2026-12-16-v1, Sections 1 and 7.
//
// THE SEAT: the desk sits in Era 5's book, reopened for
// this item alone — from March 11, 1983, the morning
// options on the S&P 100 opened. Era 5 play before this
// build stands unbroken except this item's addition, as
// ruled.
//
// THE CONTRACTS: OEX, on the S&P 100, from March 11, 1983
// — American-style exercise, cash settlement, P.M.-settled
// from 1983, the settlement value read from the closing
// prices of the exercise day, the $100 multiplier (the
// exercise amount is the difference between the index
// settlement value and the strike, times $100). SPX, on
// the S&P 500, from July 1, 1983 — European-style exercise
// in the era's second half, its documented standing; its
// introduction-years form stands in disagreement in the
// accounts read (the study's U-3), and the desk takes the
// documented standing and names it: SPX exercises at its
// expiry alone, in this build entire. Index LEAPS stand
// from their 1993 standing (Commission approval May 6,
// 1993; contracts expiring twelve to sixty months from
// issuance) — the desk's LEAPS form stands at the January
// monthly expiry one, two, and three years out, inside
// that documented span, a game form on the documented
// span and labeled here. XMI and the NYSE Composite
// options stand as market structure and news, not as desk
// contracts (the study's U-5).
//
// THE MEASURE: settlement reads the TRUE index series
// (lib/index_levels.dart) — a week the series does not
// carry settles nothing: the contract closes at its expiry
// with no settlement read, the premium its whole story.
// The 1997 halving of the S&P 100 stands inside the
// published series at the post-split basis; no reading
// here halves it a second time. The weekly-step reading
// of the closing-price settlement basis is a game
// construction on the documented basis, TUNING in form.
//
// THE TERMS CARRIED: strikes at 5-point intervals
// bracketing the current level (the documented standing
// methodology adopted in 1992, carried from the seat as
// TUNING for the years before it, the study's U-1);
// expiries in the monthly form entire (expiration the
// Saturday following the third Friday, the Friday the last
// trading day, on the equity desk's standing calendar);
// the premium by Decision 128's Black-and-Scholes form
// priced per step, its volatility read from the measure's
// own history to the step priced and no further, its
// inputs TUNING (no premium series for these contracts
// stands in any source); Exercise by Exception (Decision
// 135) at its standing threshold; the premium discipline
// whole (premium paid in full at purchase, no credit for
// the purchase of an option, no option carries loan
// value); commissions on Decision 128's standing options
// treatment (its Register T-3), the house's negotiated
// rate reading on them from May Day as on every desk
// commission. THE WRITER stands under Decision 135's
// uniform Regulation T formula carried over under label,
// with the cover half restated for a cash-settled
// underlying: cover standing as cash escrow — the formula's
// amount leaves the firm's cash at the writing and stands
// held against the contract, returned at its ending, the
// settlement paid against it — never as a holding of the
// underlying, which cannot be held. The era's customer
// writer margin formula for index contracts stands unfound
// (the study's U-4); its figures are TUNING for index
// contracts under that label.

import 'dart:math' as math;

import 'package:stocks_dynasty_engine/stocks_dynasty_engine.dart';

import 'index_levels.dart';
import 'options.dart';

/// The morning the index desk opens: March 11, 1983, the
/// morning options on the S&P 100 opened (Decision 144).
const GameDate kIndexOptionsFrom = GameDate(year: 1983, month: 3, day: 11);

/// The morning SPX stands on the desk: July 1, 1983, its
/// documented first trading day (350 contracts).
const GameDate kSpxFrom = GameDate(year: 1983, month: 7, day: 1);

/// The morning index LEAPS stand from: May 6, 1993, the
/// Commission's approval (Decision 144).
const GameDate kIndexLeapsFrom = GameDate(year: 1993, month: 5, day: 6);

/// The index multiplier: the exercise amount is the
/// difference between the settlement value and the strike,
/// times $100.
const int kIndexMultiplier = 100;

/// Whether the index desk stands open on [date]: on or
/// after March 11, 1983 — in Era 5's book from that
/// morning, as ruled. The series' standing for the run's
/// century is a separate question (lib/index_levels.dart):
/// on the Invented Century the desk stands announced and
/// unpriced, and no contract opens there.
bool indexOptionsDeskOpen(GameDate date) =>
    date.compareTo(kIndexOptionsFrom) >= 0;

/// Whether index LEAPS stand on [date]: from May 6, 1993.
bool indexLeapsStanding(GameDate date) =>
    date.compareTo(kIndexLeapsFrom) >= 0;

/// One index contract of the desk: its symbol, its measure,
/// and its exercise form.
class IndexContractSpec {
  const IndexContractSpec({
    required this.symbol,
    required this.seriesID,
    required this.americanExercise,
    required this.from,
    required this.name,
  });

  /// The contract's symbol, as the floor names it.
  final String symbol;

  /// The measure's series id in the levels dataset.
  final String seriesID;

  /// Whether the contract exercises American-style (any
  /// step to its expiry) or European-style (at its expiry
  /// alone).
  final bool americanExercise;

  /// The first morning the contract stands on the desk.
  final GameDate from;

  /// The contract's name in the desk's words.
  final String name;
}

/// OEX: American exercise, cash settlement, P.M.-settled,
/// from March 11, 1983 entire.
const IndexContractSpec kOexSpec = IndexContractSpec(
  symbol: 'OEX',
  seriesID: kIndexSeriesSP100,
  americanExercise: true,
  from: kIndexOptionsFrom,
  name: 'Options on the S&P 100',
);

/// SPX: European exercise in its documented standing, from
/// July 1, 1983 (see the header on U-3).
const IndexContractSpec kSpxSpec = IndexContractSpec(
  symbol: 'SPX',
  seriesID: kIndexSeriesSP500,
  americanExercise: false,
  from: kSpxFrom,
  name: 'Options on the S&P 500',
);

/// The desk's contracts, in their standing order.
const List<IndexContractSpec> kIndexContractSpecs = <IndexContractSpec>[
  kOexSpec,
  kSpxSpec,
];

/// The contract standing against one symbol, or null.
IndexContractSpec? indexContractSpec(String symbol) {
  for (final IndexContractSpec spec in kIndexContractSpecs) {
    if (spec.symbol == symbol) {
      return spec;
    }
  }
  return null;
}

/// Whether one contract stands on the desk on [date].
bool indexContractStanding(IndexContractSpec spec, GameDate date) =>
    date.compareTo(spec.from) >= 0;

/// One standing index options position: the contract, the
/// strike, the expiry, the side, and the count of whole
/// contracts. Cash-settled entire: no shares stand behind
/// it, no delivery stands at its ending — the difference
/// between the settlement value and the strike, times the
/// $100 multiplier, is its whole settlement. The record
/// stands in the house state (lib/house_state.dart) in the
/// household's own canonical form, beside the equity desk's
/// positions.
class IndexOptionsPosition {
  IndexOptionsPosition({
    required this.contractSymbol,
    required this.strikeHundredths,
    required this.expiryYear,
    required this.expiryMonth,
    required this.side,
    required this.contracts,
    required this.premiumCents,
    required this.openedOn,
    this.escrowCents = 0,
    this.exerciseByExceptionOff = false,
  });

  /// The contract's symbol ('OEX' or 'SPX').
  final String contractSymbol;

  /// The strike, in hundredths of an index point: strikes
  /// stand at 5-point intervals (500 hundredths).
  final int strikeHundredths;

  /// The expiry's year and month: the contract expires in
  /// the monthly form — the Saturday following the third
  /// Friday, the Friday its last trading day.
  final int expiryYear;
  final int expiryMonth;

  /// The side of the contract the firm stands on (the
  /// equity desk's sides, Decision 128's form).
  final OptionsSide side;

  /// The count of whole contracts standing.
  int contracts;

  /// The whole premium of the standing, in cents: paid by
  /// the firm where it holds, taken where it wrote.
  int premiumCents;

  /// The morning the standing was opened.
  final GameDate openedOn;

  /// The escrow standing against a written contract, in
  /// cents: the writer formula's amount, held from the
  /// writing to the ending (Decision 144's restated cover).
  int escrowCents;

  /// The holder's contrary instruction (Decision 135):
  /// where it stands, Exercise by Exception does not
  /// exercise this contract at its expiry.
  bool exerciseByExceptionOff;

  /// Whether the firm holds the contract.
  bool get isLong =>
      side == OptionsSide.longCall || side == OptionsSide.longPut;

  /// Whether the contract is a put.
  bool get isPut =>
      side == OptionsSide.longPut || side == OptionsSide.shortPut;

  /// The expiry month as a date (its first morning): the
  /// form the premium and calendar functions read.
  GameDate get expiryMonthDate =>
      GameDate(year: expiryYear, month: expiryMonth, day: 1);

  /// The contract's last trading day: the Friday of its
  /// expiry, on the equity desk's standing calendar.
  GameDate get lastTradingDay => optionsLastTradingDay(expiryYear, expiryMonth);

  /// Whether the contract stands expired on [today]: its
  /// last trading day has passed.
  bool expiredOn(GameDate today) => today.compareTo(lastTradingDay) > 0;

  /// The strike in index points.
  double get strikePoints => strikeHundredths / 100.0;

  factory IndexOptionsPosition.fromJson(Object? json) {
    final Map<String, Object?> map = asObject(json, 'IndexOptionsPosition');
    return IndexOptionsPosition(
      contractSymbol: asString(map['contractSymbol'], 'contractSymbol'),
      strikeHundredths: asInt(map['strikeHundredths'], 'strikeHundredths'),
      expiryYear: asInt(map['expiryYear'], 'expiryYear'),
      expiryMonth: asInt(map['expiryMonth'], 'expiryMonth'),
      side: OptionsSide.fromStorageName(
        asString(map['side'], 'side'),
      ),
      contracts: asInt(map['contracts'], 'contracts'),
      premiumCents: asInt(map['premiumCents'], 'premiumCents'),
      openedOn: GameDate.fromJson(map['openedOn']),
      escrowCents: map['escrowCents'] == null
          ? 0
          : asInt(map['escrowCents'], 'escrowCents'),
      exerciseByExceptionOff: map['exerciseByExceptionOff'] == true,
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'contractSymbol': contractSymbol,
    'contracts': contracts,
    'escrowCents': escrowCents,
    if (exerciseByExceptionOff) 'exerciseByExceptionOff': true,
    'expiryMonth': expiryMonth,
    'expiryYear': expiryYear,
    'openedOn': openedOn.toJson(),
    'premiumCents': premiumCents,
    'side': side.storageName,
    'strikeHundredths': strikeHundredths,
  };

  @override
  bool operator ==(Object other) =>
      other is IndexOptionsPosition &&
      other.contractSymbol == contractSymbol &&
      other.strikeHundredths == strikeHundredths &&
      other.expiryYear == expiryYear &&
      other.expiryMonth == expiryMonth &&
      other.side == side &&
      other.contracts == contracts &&
      other.premiumCents == premiumCents &&
      other.openedOn == openedOn &&
      other.escrowCents == escrowCents &&
      other.exerciseByExceptionOff == exerciseByExceptionOff;

  @override
  int get hashCode => Object.hash(
    contractSymbol,
    strikeHundredths,
    expiryYear,
    expiryMonth,
    side,
    contracts,
    premiumCents,
    openedOn,
    escrowCents,
    exerciseByExceptionOff,
  );
}

/// The volatility read from the measure's own history to
/// the morning priced and no further (Decision 144): the
/// step-to-step changes of the series' shipped steps, read
/// on the equity desk's T-2 discipline entire — the same
/// lookback, the same minimum, the same labeled floor,
/// ceiling, and fallback (lib/options.dart).
double indexVolatilityFor(IndexSeries series, GameDate asOf) {
  final List<IndexStep> steps = series.stepsThrough(asOf);
  if (steps.length < kOptionsVolatilityMinimumPoints + 1) {
    return kOptionsFallbackVolatility;
  }
  final int start = steps.length > kOptionsVolatilityLookbackPoints + 1
      ? steps.length - kOptionsVolatilityLookbackPoints - 1
      : 0;
  final List<double> returns = <double>[];
  for (int i = start + 1; i < steps.length; i++) {
    final double before = steps[i - 1].level;
    final double after = steps[i].level;
    if (before > 0 && after > 0) {
      returns.add(math.log(after / before));
    }
  }
  if (returns.length < kOptionsVolatilityMinimumPoints) {
    return kOptionsFallbackVolatility;
  }
  double mean = 0;
  for (final double value in returns) {
    mean += value;
  }
  mean /= returns.length;
  double squares = 0;
  for (final double value in returns) {
    squares += (value - mean) * (value - mean);
  }
  final double weekly = math.sqrt(squares / (returns.length - 1));
  final double annual = weekly * math.sqrt(52);
  if (annual < kOptionsMinimumVolatility) {
    return kOptionsMinimumVolatility;
  }
  if (annual > kOptionsMaximumVolatility) {
    return kOptionsMaximumVolatility;
  }
  return annual;
}

/// The strike ladder bracketing a level, in hundredths of
/// an index point: 5-point intervals, four above and four
/// below the interval the level stands in (the documented
/// standing methodology; TUNING before 1992, U-1).
List<int> indexStrikeLadder(int levelHundredths) {
  final int base = (levelHundredths ~/ 500) * 500;
  return <int>[for (int i = -4; i <= 4; i++) base + i * 500];
}

/// The desk's standing expiries on [today]: the next three
/// monthly expiries, and — from the LEAPS standing of May
/// 6, 1993 — the January monthly expiries across the ruled
/// LEAPS span of twelve to sixty months (Decision 144):
/// one, two, three, four, and five years out (the desk's
/// LEAPS form, labeled in the header). The offer once
/// stopped at three years against the ruled span; the
/// sweep fix build carries it entire (Bug Sweep N-2,
/// Dec 19, 2026). Each stands as its month's first
/// morning, the form the calendar functions read.
List<GameDate> indexExpiriesOn(GameDate today) {
  final List<GameDate> expiries = <GameDate>[];
  GameDate month = GameDate(year: today.year, month: today.month, day: 1);
  while (expiries.length < 3) {
    if (optionsLastTradingDay(month.year, month.month).compareTo(today) > 0) {
      expiries.add(month);
    }
    month = GameDate(
      year: month.month == 12 ? month.year + 1 : month.year,
      month: month.month == 12 ? 1 : month.month + 1,
      day: 1,
    );
  }
  if (indexLeapsStanding(today)) {
    for (int yearsOut = 1; yearsOut <= 5; yearsOut++) {
      final GameDate january = GameDate(
        year: today.year + yearsOut,
        month: 1,
        day: 1,
      );
      if (optionsLastTradingDay(january.year, january.month)
              .compareTo(today) >
          0) {
        expiries.add(january);
      }
    }
  }
  return expiries;
}

/// The modeled premium of one index contract, in cents: the
/// equity desk's Black-and-Scholes form read on the measure
/// — the level standing as the underlying's price, the
/// $100 multiplier standing where the 100-share unit stands
/// on the equity desk, so the per-contract reading carries
/// entire (Decision 144).
int indexPremiumCentsPerContract({
  required IndexContractSpec spec,
  required IndexSeries series,
  required bool isPut,
  required int strikeHundredths,
  required GameDate on,
  required GameDate expiryMonth,
}) {
  final double? level = series.levelForWeek(on);
  if (level == null) {
    return 0;
  }
  final double volatility = indexVolatilityFor(series, on);
  return isPut
      ? optionsPutPremiumCentsPerContract(
          spotDollars: level,
          strikeCents: strikeHundredths,
          on: on,
          expiryMonth: expiryMonth,
          volatility: volatility,
        )
      : optionsCallPremiumCentsPerContract(
          spotDollars: level,
          strikeCents: strikeHundredths,
          on: on,
          expiryMonth: expiryMonth,
          volatility: volatility,
        );
}

/// How an index desk trade ended, in plain words for the
/// surface that called it.
class IndexOptionsResult {
  const IndexOptionsResult({required this.done, required this.message});

  final bool done;
  final String message;
}

/// The desk's standing statement for a morning, in the
/// desk's own words: what stands, and what does not — the
/// century's silence stated plainly where it stands.
String indexDeskStandingLine(GameDate today) {
  if (!indexOptionsDeskOpen(today)) {
    return 'The index desk does not stand yet: options on '
        'the market itself open on March 11, 1983.';
  }
  if (!trueSeriesStands()) {
    return 'The index desk stands announced in this '
        'century, and unpriced: no true index series stands '
        'in the Invented Century, and a contract settles '
        'against the measure or it does not stand at all.';
  }
  return 'The index desk stands open: contracts on the '
      'S&P 100 from March 11, 1983, and on the S&P 500 '
      'from July 1, 1983, cash-settled against the true '
      'index series, with index LEAPS standing from 1993.';
}

/// Buys contracts at the desk (Decision 144): the premium
/// in full at purchase, plus the desk's commission — no
/// credit for the purchase of an option, on the premium
/// discipline entire. The standing merges on its identity,
/// as the equity desk's standings merge.
IndexOptionsResult buyIndexOption({
  required GameEngine engine,
  required List<IndexOptionsPosition> positions,
  required IndexLevels levels,
  required IndexContractSpec spec,
  required bool isPut,
  required int strikeHundredths,
  required GameDate expiryMonth,
  required int contracts,
  required GameDate today,
  required int ratePercent,
}) {
  if (!indexOptionsDeskOpen(today) ||
      !indexContractStanding(spec, today)) {
    return IndexOptionsResult(
      done: false,
      message: 'The ${spec.symbol} contract does not stand '
          'on the desk on this morning.',
    );
  }
  if (!trueSeriesStands()) {
    return const IndexOptionsResult(
      done: false,
      message: 'No true index series stands in this '
          'century: the desk stands announced and unpriced, '
          'and no contract opens.',
    );
  }
  final IndexSeries? series = levels.series(spec.seriesID);
  final double? level = series?.levelForWeek(today);
  if (series == null || level == null) {
    return const IndexOptionsResult(
      done: false,
      message: 'The measure carries no level for this '
          'week: a week the series does not carry prices '
          'nothing, and no contract opens on silence.',
    );
  }
  if (contracts <= 0) {
    return const IndexOptionsResult(
      done: false,
      message: 'A contract count stands at one or more.',
    );
  }
  final int premiumPerContract = indexPremiumCentsPerContract(
    spec: spec,
    series: series,
    isPut: isPut,
    strikeHundredths: strikeHundredths,
    on: today,
    expiryMonth: expiryMonth,
  );
  final int premium = premiumPerContract * contracts;
  final int commission = optionsCommissionCents(
    on: today,
    premiumCentsPerShare: premiumPerContract ~/ kIndexMultiplier,
    contracts: contracts,
    ratePercent: ratePercent,
  );
  final Portfolio firm = engine.firmPortfolio;
  if (firm.cashCents < premium + commission) {
    return const IndexOptionsResult(
      done: false,
      message: 'The firm\u2019s cash does not carry the '
          'premium in full and the commission: no credit '
          'stands for the purchase of an option.',
    );
  }
  firm.debitCash(premium + commission);
  firm.recordRealizedGain(-commission);
  final OptionsSide side = isPut
      ? OptionsSide.longPut
      : OptionsSide.longCall;
  for (final IndexOptionsPosition standing in positions) {
    if (standing.contractSymbol == spec.symbol &&
        standing.strikeHundredths == strikeHundredths &&
        standing.expiryYear == expiryMonth.year &&
        standing.expiryMonth == expiryMonth.month &&
        standing.side == side) {
      standing.contracts += contracts;
      standing.premiumCents += premium;
      return IndexOptionsResult(
        done: true,
        message: 'Bought $contracts ${spec.symbol} '
            '${isPut ? 'put' : 'call'} contracts at the '
            'strike of ${strikeHundredths ~/ 100}: the '
            'premium stands paid in full.',
      );
    }
  }
  positions.add(
    IndexOptionsPosition(
      contractSymbol: spec.symbol,
      strikeHundredths: strikeHundredths,
      expiryYear: expiryMonth.year,
      expiryMonth: expiryMonth.month,
      side: side,
      contracts: contracts,
      premiumCents: premium,
      openedOn: today,
    ),
  );
  return IndexOptionsResult(
    done: true,
    message: 'Bought $contracts ${spec.symbol} '
        '${isPut ? 'put' : 'call'} contracts at the strike '
        'of ${strikeHundredths ~/ 100}: the premium stands '
        'paid in full.',
  );
}

/// Writes contracts at the desk (Decision 144): the
/// premium taken, the commission charged, and the writer
/// formula's amount standing in escrow against the
/// contract — cash or securities escrow in the documented
/// arrangement form, never a holding of the underlying,
/// which cannot be held.
IndexOptionsResult writeIndexOption({
  required GameEngine engine,
  required List<IndexOptionsPosition> positions,
  required IndexLevels levels,
  required IndexContractSpec spec,
  required bool isPut,
  required int strikeHundredths,
  required GameDate expiryMonth,
  required int contracts,
  required GameDate today,
  required int ratePercent,
}) {
  if (!indexOptionsDeskOpen(today) ||
      !indexContractStanding(spec, today)) {
    return IndexOptionsResult(
      done: false,
      message: 'The ${spec.symbol} contract does not stand '
          'on the desk on this morning.',
    );
  }
  if (!trueSeriesStands()) {
    return const IndexOptionsResult(
      done: false,
      message: 'No true index series stands in this '
          'century: the desk stands announced and unpriced, '
          'and no contract opens.',
    );
  }
  final IndexSeries? series = levels.series(spec.seriesID);
  final int? levelHundredths = series?.levelHundredthsForWeek(today);
  if (series == null || levelHundredths == null) {
    return const IndexOptionsResult(
      done: false,
      message: 'The measure carries no level for this '
          'week: a week the series does not carry prices '
          'nothing, and no contract opens on silence.',
    );
  }
  if (contracts <= 0) {
    return const IndexOptionsResult(
      done: false,
      message: 'A contract count stands at one or more.',
    );
  }
  final int premiumPerContract = indexPremiumCentsPerContract(
    spec: spec,
    series: series,
    isPut: isPut,
    strikeHundredths: strikeHundredths,
    on: today,
    expiryMonth: expiryMonth,
  );
  final int premium = premiumPerContract * contracts;
  final int commission = optionsCommissionCents(
    on: today,
    premiumCentsPerShare: premiumPerContract ~/ kIndexMultiplier,
    contracts: contracts,
    ratePercent: ratePercent,
  );
  final int escrowPerContract = optionsWriterMarginCents(
    spotCentsPerShare: levelHundredths,
    strikeCents: strikeHundredths,
    isPut: isPut,
    on: today,
  );
  final int escrow = escrowPerContract * contracts;
  final Portfolio firm = engine.firmPortfolio;
  if (firm.cashCents + premium - commission - escrow < 0) {
    return const IndexOptionsResult(
      done: false,
      message: 'The firm\u2019s cash does not carry the '
          'escrow a writing on a cash-settled contract '
          'stands under.',
    );
  }
  firm.creditCash(premium);
  firm.debitCash(commission + escrow);
  firm.recordRealizedGain(premium - commission);
  positions.add(
    IndexOptionsPosition(
      contractSymbol: spec.symbol,
      strikeHundredths: strikeHundredths,
      expiryYear: expiryMonth.year,
      expiryMonth: expiryMonth.month,
      side: isPut ? OptionsSide.shortPut : OptionsSide.shortCall,
      contracts: contracts,
      premiumCents: premium,
      openedOn: today,
      escrowCents: escrow,
    ),
  );
  return IndexOptionsResult(
    done: true,
    message: 'Wrote $contracts ${spec.symbol} '
        '${isPut ? 'put' : 'call'} contracts at the strike '
        'of ${strikeHundredths ~/ 100}: the premium stands '
        'taken, and the escrow stands held against the '
        'writing.',
  );
}

/// The settlement value of one contract at a level, in
/// cents: the difference between the settlement value and
/// the strike, times the $100 multiplier, on the side the
/// contract profits from; zero where it stands out of the
/// money.
int indexSettlementCents({
  required IndexOptionsPosition position,
  required int levelHundredths,
}) {
  final int difference = position.isPut
      ? position.strikeHundredths - levelHundredths
      : levelHundredths - position.strikeHundredths;
  if (difference <= 0) {
    return 0;
  }
  // Hundredths of a point of difference, times the $100
  // multiplier: one point of difference is $100 a contract.
  return difference * kIndexMultiplier;
}

/// Exercises one held American-style contract early (OEX
/// entire; SPX stands European and refuses, in its
/// documented standing): cash settlement at the current
/// week's level, the whole standing of the position
/// exercised at once, as the desk's form runs.
IndexOptionsResult exerciseIndexOption({
  required GameEngine engine,
  required List<IndexOptionsPosition> positions,
  required IndexLevels levels,
  required IndexOptionsPosition position,
  required GameDate today,
}) {
  final IndexContractSpec? spec = indexContractSpec(position.contractSymbol);
  if (spec == null || !position.isLong) {
    return const IndexOptionsResult(
      done: false,
      message: 'Only a held contract exercises.',
    );
  }
  if (!spec.americanExercise) {
    return IndexOptionsResult(
      done: false,
      message: '${spec.symbol} exercises at its expiry '
          'alone, in its documented standing: no early '
          'exercise stands on it.',
    );
  }
  final IndexSeries? series = levels.series(spec.seriesID);
  final int? levelHundredths = series?.levelHundredthsForWeek(today);
  if (levelHundredths == null) {
    return const IndexOptionsResult(
      done: false,
      message: 'The measure carries no level for this '
          'week: a week the series does not carry settles '
          'nothing.',
    );
  }
  final int settlement =
      indexSettlementCents(position: position, levelHundredths: levelHundredths) *
      position.contracts;
  positions.remove(position);
  if (settlement <= 0) {
    return IndexOptionsResult(
      done: true,
      message: 'The ${spec.symbol} contract stood out of '
          'the money at its exercise and settled at '
          'nothing: the premium paid stands as the loss '
          'entire.',
    );
  }
  engine.firmPortfolio.creditCash(settlement);
  engine.firmPortfolio.recordRealizedGain(settlement - position.premiumCents);
  return IndexOptionsResult(
    done: true,
    message: 'Exercised the ${spec.symbol} contract: the '
        'settlement stands paid in cash at the week\u2019s '
        'level.',
  );
}

/// Closes one standing at the desk at its modeled premium:
/// a held contract sold, a written contract bought back —
/// the escrow of a writing returned at its closing, as the
/// equity desk's closings run.
IndexOptionsResult closeIndexOption({
  required GameEngine engine,
  required List<IndexOptionsPosition> positions,
  required IndexLevels levels,
  required IndexOptionsPosition position,
  required GameDate today,
  required int ratePercent,
}) {
  final IndexContractSpec? spec = indexContractSpec(position.contractSymbol);
  final IndexSeries? series = spec == null ? null : levels.series(spec.seriesID);
  if (spec == null || series == null || series.levelForWeek(today) == null) {
    return const IndexOptionsResult(
      done: false,
      message: 'The measure carries no level for this '
          'week: a week the series does not carry prices '
          'nothing, and the standing cannot close on '
          'silence.',
    );
  }
  final int premiumPerContract = indexPremiumCentsPerContract(
    spec: spec,
    series: series,
    isPut: position.isPut,
    strikeHundredths: position.strikeHundredths,
    on: today,
    expiryMonth: position.expiryMonthDate,
  );
  final int premium = premiumPerContract * position.contracts;
  final int commission = optionsCommissionCents(
    on: today,
    premiumCentsPerShare: premiumPerContract ~/ kIndexMultiplier,
    contracts: position.contracts,
    ratePercent: ratePercent,
  );
  final Portfolio firm = engine.firmPortfolio;
  positions.remove(position);
  if (position.isLong) {
    firm.creditCash(premium);
    firm.debitCash(commission);
    firm.recordRealizedGain(premium - commission - position.premiumCents);
    return IndexOptionsResult(
      done: true,
      message: 'Sold the ${spec.symbol} standing: the '
          'closing premium stands in the firm\u2019s cash.',
    );
  }
  if (firm.cashCents + position.escrowCents < premium + commission) {
    positions.add(position);
    return const IndexOptionsResult(
      done: false,
      message: 'The firm\u2019s cash, with the escrow '
          'standing against the writing, does not carry '
          'the closing premium and the commission.',
    );
  }
  firm.debitCash(premium + commission);
  firm.creditCash(position.escrowCents);
  firm.recordRealizedGain(
    position.premiumCents - premium - commission,
  );
  return IndexOptionsResult(
    done: true,
    message: 'Bought back the ${spec.symbol} writing: the '
        'escrow stands returned.',
  );
}

/// Settles the desk's expired contracts at a morning: cash
/// settlement entire, on the equity desk's expiry workings
/// carried to a cash-settled underlying. A held contract
/// in the money by more than the exception's threshold
/// stands exercised by exception (Decision 135, its
/// threshold TUNING as it stands); at or below it, the
/// contract lapses as the Era 4 form lapses it. A written
/// contract in the money pays its settlement against the
/// escrow, the remainder returned; out of the money, the
/// escrow returns whole. A week the series does not carry
/// settles NOTHING (Decision 144): the contract closes with
/// no settlement read — the held contract's premium its
/// loss entire, the written contract's premium kept and
/// its escrow returned, the silence stated in the ending.
List<String> indexOptionsSettleExpired({
  required GameEngine engine,
  required List<IndexOptionsPosition> positions,
  required IndexLevels levels,
  required GameDate today,
}) {
  final List<String> endings = <String>[];
  final List<IndexOptionsPosition> expired = <IndexOptionsPosition>[
    for (final IndexOptionsPosition position in positions)
      if (position.expiredOn(today)) position,
  ];
  for (final IndexOptionsPosition position in expired) {
    final IndexContractSpec? spec = indexContractSpec(position.contractSymbol);
    final IndexSeries? series = spec == null
        ? null
        : levels.series(spec.seriesID);
    final int? levelHundredths = series?.levelHundredthsForWeek(
      position.lastTradingDay,
    );
    final Portfolio firm = engine.firmPortfolio;
    positions.remove(position);
    final String name = spec?.name ?? position.contractSymbol;
    if (levelHundredths == null) {
      if (!position.isLong && position.escrowCents > 0) {
        firm.creditCash(position.escrowCents);
      }
      endings.add(
        'A ${position.isPut ? 'put' : 'call'} on $name '
        'reached its expiry in a week the true series does '
        'not carry, and settled nothing: '
        '${position.isLong ? 'the premium paid stands as the loss entire' : 'the premium taken stands kept, and the escrow stands returned'}.',
      );
      continue;
    }
    final int settlementPerContract = indexSettlementCents(
      position: position,
      levelHundredths: levelHundredths,
    );
    final int settlement = settlementPerContract * position.contracts;
    if (position.isLong) {
      // Exercise by Exception, in its standing form: the
      // threshold reads per contract as the equity desk
      // reads it per share of its unit — in the money by
      // more than 75 cents of a point, $75 a contract.
      final bool exceptionStands =
          settlementPerContract >
          kOptionsExerciseByExceptionThresholdCents * kIndexMultiplier;
      if (exceptionStands && !position.exerciseByExceptionOff) {
        firm.creditCash(settlement);
        firm.recordRealizedGain(settlement - position.premiumCents);
        endings.add(
          'A ${position.isPut ? 'put' : 'call'} on $name '
          'stood in the money at its expiry by more than '
          'the exception\u2019s threshold, and stands '
          'exercised by exception: the settlement stands '
          'paid in cash at the series\u2019 level.',
        );
      } else if (settlement > 0) {
        endings.add(
          'A ${position.isPut ? 'put' : 'call'} on $name '
          'stood in the money at its expiry and lapsed '
          'unexercised: '
          '${position.exerciseByExceptionOff ? 'the contrary instruction standing on the contract held it back from the exception, and ' : ''}'
          'no one exercises a contract for the firm, and '
          'the premium paid stands as the loss entire.',
        );
      } else {
        endings.add(
          'A ${position.isPut ? 'put' : 'call'} on $name '
          'expired out of the money and lapsed: the premium '
          'paid stands as the loss entire.',
        );
      }
      continue;
    }
    // A written contract at its expiry: the settlement
    // paid against the escrow, the remainder returned; out
    // of the money, the escrow returned whole.
    if (settlement > 0) {
      firm.debitCash(settlement);
      firm.recordRealizedGain(position.premiumCents - settlement);
      endings.add(
        'A written ${position.isPut ? 'put' : 'call'} on '
        '$name stood in the money at its expiry and was '
        'assigned: the firm paid the settlement in cash, '
        'and the escrow held against the writing is '
        'returned.',
      );
    } else {
      endings.add(
        'A written ${position.isPut ? 'put' : 'call'} on '
        '$name expired out of the money: the premium taken '
        'stands kept, and the escrow held against the '
        'writing is returned.',
      );
    }
    if (position.escrowCents > 0) {
      firm.creditCash(position.escrowCents);
    }
  }
  return endings;
}
