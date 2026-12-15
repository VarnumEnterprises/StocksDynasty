// Stocks Dynasty — listed options: the Options Desk of
// Era 4 (Decision 128, Dec 14, 2026), built on the Era 4
// options design study (ERA4-OPTIONS-DESIGN-2026-12-14-v1
// .md). This file is the desk entire: the era contract's
// terms as the record states them, the premium model, the
// position book's own record, and the workings — buying,
// writing, closing, exercising, and the settling of expired
// contracts. The surfaces stand in lib/trading.dart (the
// desk on the Trading Floor) and lib/company.dart (the
// listed contracts a company's page states).
//
// THE ERA FORM, AS DOCUMENTED IN THE STUDY:
//   * The Chicago Board Options Exchange opened on April
//     26, 1973, trading standardized CALL options only.
//     Listed puts stand on June 3, 1977, in Era 5, and are
//     handed forward expressly: this desk trades calls and
//     calls only, and no put of any form stands here.
//   * One contract calls for 100 shares. The premium is
//     quoted per share, paid by the buyer IN FULL at the
//     purchase — a purchase may not be margined — and from
//     the Board of Governors' amendments announced May 15,
//     1973, a held call carries NO LOAN VALUE under
//     Regulations G, T, and U. The desk therefore needs no
//     margin machinery for a buyer, and none stands here.
//   * Expiries run on the January cycle alone (January,
//     April, July, October), three expiration months
//     outstanding, a maximum life of nine months; expiration
//     is the Saturday following the third Friday of the
//     month, the third Friday standing as the last trading
//     day.
//   * Strikes are set in Commissioner Sommer's intervals of
//     November 14, 1973 — 5 points below 50, 10 points from
//     50 to 100, 20 points above 100 — opening bracketing
//     the market, with new strikes added as the price
//     reaches the next interval midpoint.
//   * Exercise is the American form — at any time during
//     the contract's life, by the holder's act alone. There
//     is NO AUTOMATIC EXERCISE in this era: Exercise by
//     Exception stands in 1977, in Era 5. A contract in the
//     money at its expiry that its holder neither sold nor
//     exercised LAPSES, its premium the loss entire.
//   * Every contract is endorsed by a member firm and the
//     Exchange clearing corporation stands behind it as
//     issuer and guarantor, so the desk carries no writer
//     identity and no counterparty default state. Game text
//     of this era names the Chicago Board Options Exchange
//     Clearing Corporation; the name Options Clearing
//     Corporation stands in 1975, in Era 5, and does not
//     appear in Era 4 text.
//   * Writing stands in the full era form (Decision 128,
//     choice 1): covered and uncovered alike. Regulation T
//     did NOT govern the writing of options before January
//     1, 1977 (Drasner v. Thomson McKinnon Securities, 433
//     F. Supp. 485); what governed a writer was the margin
//     of the exchanges and the house — see the TUNING block
//     for the figure this desk carries, and Register U-9 in
//     the study for the Exchange rule text that stands
//     unfound.
//
// THE LIST: sixteen names at the opening (April 26, 1973);
// a second sixteen in the fall of 1973, complete by
// November 14, 1973 on Commissioner Sommer's standing, the
// list at thirty-two; a further eight added in November
// 1974 whose names NO source read names (the study's
// Register U-1) — those eight are WITHHELD here, unnamed,
// and the desk stands at thirty-two named underlyings
// through the era's end. Every contract is further gated
// by the universe standing: a name carries listed contracts
// only where the game's pack carries that name as tradable
// on the morning in question — the record governs which
// contracts exist, and the universe governs which names
// the game carries. The study's mapping discipline stands
// here whole: Atlantic Richfield is NOT mapped onto the
// population's Atlantic Refining Company, and no debut is
// invented for any name; Exxon is carried by its documented
// rename of January 1, 1973 from Standard Oil Company
// (New Jersey), and stands or falls with the pack carrying
// either name.
//
// POSITIONS PERSIST in the house state (lib/house_state
// .dart), as an additive field of the household's own file
// in the session's standing save chain — the position
// record itself, its book discipline, and every working
// stand in this file, so no field in any other state file
// was needed for the desk.

import 'dart:math' as math;

import 'package:stocks_dynasty_engine/stocks_dynasty_engine.dart';

// ---------------------------------------------------------------------------
// TUNING — every figure of this desk that is TUNING, not
// record (the study's Tuning Register, T-1 through T-6).
// No premium series for any listed name in 1973–1974 stands
// in any source; the premium is modeled, and every figure
// of the model stands labeled here.
// ---------------------------------------------------------------------------

/// T-2: the annual volatility the model reads where a
/// name's own price history to the step being priced
/// carries too few points to read one from (fewer than
/// [kOptionsVolatilityMinimumPoints] returns): a flat
/// quarter, stated as tuning and nothing more.
const double kOptionsFallbackVolatility = 0.25;

/// T-2: the floor and the ceiling the read volatility is
/// held inside, so a quiet or a wild short history cannot
/// price a contract at nothing or at everything.
const double kOptionsMinimumVolatility = 0.10;
const double kOptionsMaximumVolatility = 0.60;

/// T-2: how many of a name's own recorded points, counting
/// back from the step being priced and no further, the
/// volatility is read from: fifty-two of the pack's weekly
/// points, a year of the name's own trading (Decision 10:
/// no look-ahead — a point after the morning being priced
/// is never read).
const int kOptionsVolatilityLookbackPoints = 52;

/// T-2: the fewest returns a history must carry before a
/// volatility is read from it at all; below this the
/// fallback above stands.
const int kOptionsVolatilityMinimumPoints = 8;

/// T-2: the risk-free rate of the premium model, as an
/// annual fraction. The study directs the interest input
/// to the game's cash rate standing at the step; the game
/// carries no standing cash rate, so the rate stands here
/// as a labeled tuning figure in the era's own range.
const double kOptionsRiskFreeRate = 0.07;

/// The writer's margin on an UNCOVERED call, as a share of
/// the underlying's standing value for the contract: the
/// Board of Governors' release of May 15, 1973 states the
/// New York Stock Exchange standing generally at 30 percent
/// for a call, and the Chicago Board Options Exchange's own
/// writer margin rule text stands unfound in era sources
/// (the study's Register U-9) — so the desk carries the
/// stated 30 percent under this TUNING label, as the house
/// rule of this desk, and NOT under Regulation T, which
/// does not govern writing until January 1, 1977, in Era 5.
/// A covered writer posts no margin: the shares themselves
/// stand deliverable.
const int kOptionsUncoveredMarginPercent = 30;

/// T-5: the house limit on contracts standing in one
/// position — one company, one strike, one expiry, one
/// side. No position limit figure for a customer account
/// stands in the era sources read; any ceiling is tuning,
/// set for the game's balance and labeled as such.
const int kOptionsPositionLimitContracts = 100;

/// T-3 stands in the workings, not in a figure here: the
/// commission on an options trade is the standing equity
/// commission schedule (CommissionSchedule.nyseFixed) read
/// on the contract's shares at the premium's price — the
/// study read no options-specific commission schedule for
/// 1973–1974 (Register U-10), and applying the standing
/// form is TUNING.

// ---------------------------------------------------------------------------
// THE ERA DATES AND THE LIST
// ---------------------------------------------------------------------------

/// The morning the desk opens: April 26, 1973, the Chicago
/// Board Options Exchange's first day (911 contracts on
/// sixteen names). Before this morning no options surface
/// exists anywhere in the game (Decision 10).
const GameDate kOptionsDeskOpens = GameDate(year: 1973, month: 4, day: 26);

/// The morning the second sixteen stand complete on the
/// list: Commissioner Sommer, on November 14, 1973, already
/// speaks of an exchange dealing in 32 underlying stocks.
/// The group was added in two stages in the fall of 1973;
/// which names stood in which stage was not found (the
/// study's Register U-7), so the desk stages the group
/// whole at the date the record fixes its completion.
const GameDate kOptionsSecondListFrom = GameDate(
  year: 1973,
  month: 11,
  day: 14,
);

/// The count of names added in November 1974 whose names
/// stand WITHHELD: the step and its size are documented
/// (McMillan), and no source read names the eight (the
/// study's Register U-1). They are recorded here as a count
/// and nothing more — no name is invented for any of them,
/// and the desk offers the thirty-two named underlyings
/// through the era's end.
const int kOptionsWithheldNovember1974Count = 8;

/// Whether the Options Desk stands open on [date]: on or
/// after April 26, 1973. Before that morning the desk does
/// not exist, on any surface.
bool optionsDeskOpen(GameDate date) {
  return date.compareTo(kOptionsDeskOpens) >= 0;
}

/// One name of the record list: the name as the history
/// lists it, and the pack company names it may stand under
/// — the mapping is by company, not by spelling (the
/// study, Section 2.4), and a name with no pack company
/// carrying one of its forms carries no contracts.
class OptionsListedName {
  const OptionsListedName(this.listedName, this.packNames);

  /// The name as listed in the record (McMillan).
  final String listedName;

  /// The company names the pack may carry this house under:
  /// its population name form where the record carries one,
  /// its documented rename where the record carries one,
  /// and its listed form. No other mapping is made.
  final List<String> packNames;
}

/// The first sixteen, from April 26, 1973 (the study,
/// Section 2.1). IBM is not among them; it enters with the
/// second group.
const List<OptionsListedName> kOptionsFirstList = <OptionsListedName>[
  OptionsListedName('AT&T', <String>[
    'American Telephone and Telegraph Company',
    'AT&T',
  ]),
  OptionsListedName('Atlantic Richfield', <String>['Atlantic Richfield']),
  OptionsListedName('Brunswick', <String>['Brunswick']),
  OptionsListedName('Eastman Kodak', <String>['Eastman Kodak']),
  OptionsListedName('Ford', <String>['Ford']),
  OptionsListedName('Gulf & Western', <String>[
    'Gulf and Western',
    'Gulf & Western',
  ]),
  OptionsListedName('Loews', <String>['Loew, Incorporated', 'Loews']),
  OptionsListedName('McDonald', <String>[
    'McDonald',
    'McDonalds',
    "McDonald's",
  ]),
  OptionsListedName('Merck', <String>['Merck']),
  OptionsListedName('Northwest Airlines', <String>['Northwest Airlines']),
  OptionsListedName('Pennzoil', <String>['Pennzoil']),
  OptionsListedName('Polaroid', <String>['Polaroid']),
  OptionsListedName('Sperry Rand', <String>['Sperry Rand']),
  OptionsListedName('Texas Instruments', <String>['Texas Instruments']),
  OptionsListedName('Upjohn', <String>['Upjohn']),
  OptionsListedName('Xerox', <String>['Xerox']),
];

/// The second sixteen, from the fall of 1973, complete by
/// November 14, 1973 (the study, Section 2.2).
const List<OptionsListedName> kOptionsSecondList = <OptionsListedName>[
  OptionsListedName('Avon', <String>['Avon Products', 'Avon']),
  OptionsListedName('Bethlehem Steel', <String>['Bethlehem Steel']),
  OptionsListedName('Citicorp', <String>['Citicorp']),
  OptionsListedName('Exxon', <String>[
    'Exxon',
    // The documented rename of January 1, 1973: the
    // population's Standard Oil Company (New Jersey) took
    // the name Exxon. The mapping stands or falls with the
    // pack carrying the name in either form.
    'Standard Oil Company (New Jersey)',
  ]),
  OptionsListedName('Great Western Financial', <String>[
    'Great Western Financial',
  ]),
  OptionsListedName('INA', <String>['INA']),
  OptionsListedName('IBM', <String>[
    'International Business Machines Corporation',
    'IBM',
  ]),
  OptionsListedName('International Harvester', <String>[
    'International Harvester',
  ]),
  OptionsListedName('IT&T', <String>[
    'International Telephone and Telegraph Corporation',
    'IT&T',
  ]),
  OptionsListedName('Kerr-McGee', <String>['Kerr-McGee']),
  OptionsListedName('Kresge', <String>['S. S. Kresge Company', 'Kresge']),
  OptionsListedName('Minnesota Mining & Manufacturing', <String>[
    'Minnesota Mining and Manufacturing',
    'Minnesota Mining & Manufacturing',
  ]),
  OptionsListedName('Monsanto', <String>['Monsanto']),
  OptionsListedName('RCA', <String>['Radio Corporation of America', 'RCA']),
  OptionsListedName('Sears', <String>['Sears, Roebuck and Co.', 'Sears']),
  OptionsListedName('Weyerhaeuser', <String>['Weyerhaeuser']),
];

String _optionsNameKey(String name) {
  return name
      .toLowerCase()
      .replaceAll('&', 'and')
      .replaceAll(RegExp(r'[^a-z0-9 ]'), '')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
}

/// The record-list entry a pack company stands under on
/// [date], or null where the company carries no listed
/// contracts on that morning: the desk must stand open, the
/// company's own list group must stand reached, and the
/// company must stand tradable in the game's universe on
/// the morning — its debut behind it and no delisting
/// before it (Company.isTradable, the universe standing the
/// whole game reads).
OptionsListedName? optionsListedNameFor(Company company, GameDate date) {
  if (!optionsDeskOpen(date) || !company.isTradable(on: date)) {
    return null;
  }
  final String key = _optionsNameKey(company.name);
  for (final OptionsListedName entry in kOptionsFirstList) {
    for (final String form in entry.packNames) {
      if (_optionsNameKey(form) == key) {
        return entry;
      }
    }
  }
  if (date.compareTo(kOptionsSecondListFrom) >= 0) {
    for (final OptionsListedName entry in kOptionsSecondList) {
      for (final String form in entry.packNames) {
        if (_optionsNameKey(form) == key) {
          return entry;
        }
      }
    }
  }
  return null;
}

/// Whether a pack company carries listed call contracts on
/// [date] — the gate every options surface reads.
bool optionsCarriedOn(Company company, GameDate date) {
  return optionsListedNameFor(company, date) != null;
}

// ---------------------------------------------------------------------------
// THE CONTRACT CALENDAR AND THE STRIKE LADDER (documented
// form, computed from the pack prices the game carries —
// the one element of the desk that needs no modeled
// figure at all, the study, Section 5.2).
// ---------------------------------------------------------------------------

/// The shares one contract calls for: 100, the era unit of
/// trading, without exception in this era.
const int kOptionsSharesPerContract = 100;

/// The weekday of a date, Sunday standing at zero. The
/// engine's serial day zero is January 1, 1970, a Thursday.
int _weekdaySundayZero(GameDate date) {
  return ((date.serialDay + 4) % 7 + 7) % 7;
}

/// The third Friday of a month: the last trading day of a
/// series expiring in that month.
GameDate optionsLastTradingDay(int year, int month) {
  final GameDate first = GameDate(year: year, month: month, day: 1);
  final int weekday = _weekdaySundayZero(first);
  final int firstFriday = ((5 - weekday) % 7 + 7) % 7 + 1;
  return GameDate(year: year, month: month, day: firstFriday + 14);
}

/// The expiration day of a series: the Saturday following
/// the third Friday of its month, at 11:59 in the evening,
/// Eastern time — read onto the game's weekly steps under
/// T-4: the last step on or before the third Friday is the
/// last step at which the contract can be sold or
/// exercised, and at the first step past the Saturday the
/// contract is gone.
GameDate optionsExpiryDate(int year, int month) {
  return optionsLastTradingDay(year, month).addingDays(1);
}

/// Whether [month] is a month of the January cycle — the
/// one cycle every name carries in this era: January,
/// April, July, October.
bool optionsIsCycleMonth(int month) {
  return month == 1 || month == 4 || month == 7 || month == 10;
}

/// The expiration months standing open on [date]: the
/// January cycle's months whose last trading day has not
/// passed, three standing at a time, no series standing
/// beyond the nine-month maximum life. Returned as the
/// first days of their months, in the order they expire.
List<GameDate> optionsExpiriesOn(GameDate date) {
  final List<GameDate> standing = <GameDate>[];
  int year = date.year;
  int month = date.month;
  // Walk forward over the cycle months of the coming year:
  // a month stands while its last trading day has not
  // passed, and the walk stops at three standing or at the
  // nine-month life, whichever the calendar reaches first.
  for (int walked = 0; walked < 16 && standing.length < 3; walked++) {
    if (optionsIsCycleMonth(month)) {
      final GameDate lastTrading = optionsLastTradingDay(year, month);
      if (lastTrading.compareTo(date) >= 0) {
        final int lifeDays = lastTrading.serialDay - date.serialDay;
        if (lifeDays <= 274) {
          standing.add(GameDate(year: year, month: month, day: 1));
        }
      }
    }
    month++;
    if (month > 12) {
      month = 1;
      year++;
    }
  }
  return standing;
}

/// The strike interval, in dollars, at an underlying price
/// (Commissioner Sommer, November 14, 1973): 5 points below
/// 50, 10 points from 50 to 100, 20 points above 100. The
/// 1978 statement's middle band to 200 is the later
/// standing and is not read back into this era (the study,
/// Register U-4).
int optionsStrikeIntervalDollars(double spotDollars) {
  if (spotDollars < 50) {
    return 5;
  }
  if (spotDollars <= 100) {
    return 10;
  }
  return 20;
}

/// The strike ladder for a series, in cents per share: the
/// two strikes bracketing the market at the series opening
/// (a stock at 27 opens at 25 and 30), with a further strike
/// added on a side as the standing price reaches the
/// midpoint of the next interval beyond that side — the
/// documented bracketing form (Decision 128, choice 5),
/// computed from the pack prices the game already carries.
/// [seriesOpenDollars] is the price the series opened at;
/// it defaults to the standing price, in which case the
/// ladder is the bracketing pair alone.
List<int> optionsStrikeLadderCents({
  required double spotDollars,
  double? seriesOpenDollars,
}) {
  final double open = seriesOpenDollars ?? spotDollars;
  final int interval = optionsStrikeIntervalDollars(open);
  int below = (open / interval).floor() * interval;
  if (below.toDouble() == open) {
    below -= interval;
  }
  if (below <= 0) {
    below = interval;
  }
  int above = below + interval;
  if (above.toDouble() == open) {
    above += interval;
  }
  // New strikes as the price travels to the next interval
  // midpoint on either side of the opening bracket.
  while (spotDollars >= above + interval / 2) {
    above += interval;
  }
  while (spotDollars <= below - interval / 2 && below - interval > 0) {
    below -= interval;
  }
  final List<int> strikes = <int>[];
  for (int strike = below; strike <= above; strike += interval) {
    strikes.add(strike * 100);
  }
  return strikes;
}

// ---------------------------------------------------------------------------
// THE PREMIUM — T-1: a formula in the Black and Scholes
// form, the era's own artifact (Black and Scholes, "The
// Pricing of Options and Corporate Liabilities," Journal of
// Political Economy, May–June 1973, weeks after the
// opening). No premium, premium series, or premium table
// stands documented for any listed name in 1973–1974; the
// model and every input beside the documented contract
// terms are TUNING (the study, T-1 and T-2), never dressed
// as record.
// ---------------------------------------------------------------------------

/// The standard normal cumulative distribution, by the
/// Abramowitz and Stegun approximation (formula 7.1.26) —
/// the arithmetic the formula needs, carried in code
/// because the platform's mathematics library carries no
/// error function.
double _normalCdf(double x) {
  final double sign = x < 0 ? -1.0 : 1.0;
  final double ax = x.abs() / math.sqrt(2.0);
  final double t = 1.0 / (1.0 + 0.3275911 * ax);
  final double erf = 1.0 -
      (((((1.061405429 * t - 1.453152027) * t) + 1.421413741) * t -
                  0.284496736) *
              t +
          0.254829592) *
          t *
          math.exp(-ax * ax);
  return 0.5 * (1.0 + sign * erf);
}

/// The modeled premium of one call, in cents PER SHARE, by
/// the Black and Scholes form: from the underlying's
/// standing price, the strike, and the time remaining to
/// expiry, with [volatility] and [riskFreeRate] the TUNING
/// inputs of the register above. A contract past its last
/// trading day prices at its intrinsic value alone, and a
/// contract at its expiry prices at nothing beyond it.
int optionsCallPremiumCentsPerShare({
  required double spotDollars,
  required int strikeCents,
  required GameDate on,
  required GameDate expiryMonth,
  double volatility = kOptionsFallbackVolatility,
  double riskFreeRate = kOptionsRiskFreeRate,
}) {
  final double strikeDollars = strikeCents / 100.0;
  final GameDate lastTrading = optionsLastTradingDay(
    expiryMonth.year,
    expiryMonth.month,
  );
  final int daysLeft = lastTrading.serialDay - on.serialDay;
  final double intrinsic = math.max(0.0, spotDollars - strikeDollars);
  if (daysLeft <= 0 || spotDollars <= 0) {
    return (intrinsic * 100).round();
  }
  final double years = daysLeft / 365.0;
  final double sigma = volatility <= 0 ? kOptionsFallbackVolatility : volatility;
  final double sqrtYears = math.sqrt(years);
  final double d1 = (math.log(spotDollars / strikeDollars) +
          (riskFreeRate + sigma * sigma / 2) * years) /
      (sigma * sqrtYears);
  final double d2 = d1 - sigma * sqrtYears;
  final double value = spotDollars * _normalCdf(d1) -
      strikeDollars * math.exp(-riskFreeRate * years) * _normalCdf(d2);
  return (math.max(intrinsic, value) * 100).round();
}

/// The modeled premium of one whole contract, in cents:
/// the per-share premium against the 100-share unit.
int optionsCallPremiumCentsPerContract({
  required double spotDollars,
  required int strikeCents,
  required GameDate on,
  required GameDate expiryMonth,
  double volatility = kOptionsFallbackVolatility,
  double riskFreeRate = kOptionsRiskFreeRate,
}) {
  return optionsCallPremiumCentsPerShare(
        spotDollars: spotDollars,
        strikeCents: strikeCents,
        on: on,
        expiryMonth: expiryMonth,
        volatility: volatility,
        riskFreeRate: riskFreeRate,
      ) *
      kOptionsSharesPerContract;
}

/// T-2: the volatility read from a name's own price history
/// — the recorded points standing on or before [asOf] and
/// no further (Decision 10), the last [lookback] of them,
/// their step-to-step changes read as a year of weekly
/// steps. A history too short or too still to read falls
/// back to the labeled tuning figure, and every reading is
/// held inside the labeled floor and ceiling.
double optionsVolatilityFor(PriceSeries? series, GameDate asOf) {
  if (series == null) {
    return kOptionsFallbackVolatility;
  }
  final List<PricePoint> points = <PricePoint>[
    for (final PricePoint point in series.points)
      if (point.date.compareTo(asOf) <= 0) point,
  ];
  if (points.length < kOptionsVolatilityMinimumPoints + 1) {
    return kOptionsFallbackVolatility;
  }
  final int start = points.length > kOptionsVolatilityLookbackPoints + 1
      ? points.length - kOptionsVolatilityLookbackPoints - 1
      : 0;
  final List<double> returns = <double>[];
  for (int i = start + 1; i < points.length; i++) {
    final double before = points[i - 1].closeEighths.eighths.toDouble();
    final double after = points[i].closeEighths.eighths.toDouble();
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

/// T-3: the commission on one options trade, in cents — the
/// standing equity commission schedule read on the
/// contract's shares at the premium's price, the study
/// carrying no options-specific schedule for the era. The
/// premium's price in eighths is its per-share cents read at
/// the era's eighth (12.5 cents), rounded to the eighth.
int optionsCommissionCents({
  required GameDate on,
  required int premiumCentsPerShare,
  required int contracts,
}) {
  final int eighths = (premiumCentsPerShare / 12.5).round();
  return CommissionSchedule.nyseFixed.commissionCentsOn(
    on,
    priceEighths: PriceEighths(eighths < 1 ? 1 : eighths),
    shares: contracts * kOptionsSharesPerContract,
  );
}

// ---------------------------------------------------------------------------
// THE POSITION — a contract, not a share (Decision 128): a
// third kind of holding beside the share and the venture
// record. It pays no dividend, casts no vote, and stands in
// no ranking. Its life ends by one of the three era roads:
// closing sale, exercise, or lapse.
// ---------------------------------------------------------------------------

/// Which side of a contract the firm stands on.
enum OptionsSide {
  /// The firm holds the contract: it paid the premium in
  /// full and may sell, exercise, or let the contract lapse.
  longCall('long'),

  /// The firm wrote the contract: it took the premium and
  /// stands deliverable on assignment — against its own
  /// shares where the position stands covered, against the
  /// margin it posted where it stands uncovered.
  shortCall('short');

  const OptionsSide(this.storageName);

  final String storageName;

  static OptionsSide fromStorageName(String name) {
    for (final OptionsSide side in OptionsSide.values) {
      if (side.storageName == name) {
        return side;
      }
    }
    throw FormatException('Unknown options side: $name');
  }
}

/// One standing options position: the underlying, the
/// strike, the expiry, the side, and the count of whole
/// contracts — there is no fractional contract and no
/// odd-lot form in the record. The record stands in the
/// house state (lib/house_state.dart) in the household's
/// own canonical form.
class OptionsPosition {
  OptionsPosition({
    required this.companyID,
    required this.strikeCents,
    required this.expiryYear,
    required this.expiryMonth,
    required this.side,
    required this.contracts,
    required this.premiumCents,
    required this.openedOn,
    this.covered = false,
    this.marginHeldCents = 0,
  });

  /// The pack id of the underlying company.
  final String companyID;

  /// The strike, in cents per share.
  final int strikeCents;

  /// The expiration month of the series: a month of the
  /// January cycle, in the year it expires.
  final int expiryYear;
  final int expiryMonth;

  /// The side of the contract the firm stands on.
  final OptionsSide side;

  /// The whole contracts standing in the position. A
  /// position worked in parts keeps its count here, and a
  /// position worked to zero leaves the book.
  int contracts;

  /// The premium of the whole position as it stands, in
  /// cents: what the firm paid for a held contract, what it
  /// took for a written one, restated as contracts are
  /// added to the position.
  int premiumCents;

  /// The morning the position opened.
  final GameDate openedOn;

  /// Whether a written position stands covered: the firm
  /// holds at least 100 shares of the underlying for each
  /// contract written, and those shares stand deliverable
  /// on assignment. Always false on a held contract.
  bool covered;

  /// The margin standing held against an uncovered written
  /// position, in cents: taken from the firm's cash at the
  /// writing under the TUNING figure above, and returned
  /// whole when the position closes, expires, or is
  /// assigned. Zero on a held contract and on a covered
  /// writing.
  int marginHeldCents;

  /// The first day of the expiration month, in the form the
  /// premium model and the calendar read.
  GameDate get expiryMonthStart =>
      GameDate(year: expiryYear, month: expiryMonth, day: 1);

  /// The last trading day of the series.
  GameDate get lastTradingDay => optionsLastTradingDay(expiryYear, expiryMonth);

  /// The expiration day of the series.
  GameDate get expiryDate => optionsExpiryDate(expiryYear, expiryMonth);

  /// Whether the contract stands gone on [date]: the first
  /// step past its expiration Saturday (T-4's reading of
  /// the documented calendar onto the weekly steps).
  bool expiredOn(GameDate date) {
    return date.compareTo(expiryDate) > 0;
  }

  /// Whether the contract stands in the money at a standing
  /// price, in cents per share.
  bool inTheMoneyAt(int spotCentsPerShare) {
    return spotCentsPerShare > strikeCents;
  }

  factory OptionsPosition.fromJson(Object? json) {
    final Map<String, Object?> map = asObject(json, 'OptionsPosition');
    return OptionsPosition(
      companyID: asString(map['companyID'], 'companyID'),
      strikeCents: asInt(map['strikeCents'], 'strikeCents'),
      expiryYear: asInt(map['expiryYear'], 'expiryYear'),
      expiryMonth: asInt(map['expiryMonth'], 'expiryMonth'),
      side: OptionsSide.fromStorageName(
        asString(map['side'], 'side'),
      ),
      contracts: asInt(map['contracts'], 'contracts'),
      premiumCents: asInt(map['premiumCents'], 'premiumCents'),
      openedOn: GameDate.fromJson(map['openedOn']),
      covered: map['covered'] == true,
      marginHeldCents: map['marginHeldCents'] is int
          ? map['marginHeldCents'] as int
          : 0,
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
        'companyID': companyID,
        'contracts': contracts,
        if (covered) 'covered': true,
        'expiryMonth': expiryMonth,
        'expiryYear': expiryYear,
        if (marginHeldCents != 0) 'marginHeldCents': marginHeldCents,
        'openedOn': openedOn.toJson(),
        'premiumCents': premiumCents,
        'side': side.storageName,
        'strikeCents': strikeCents,
      };

  @override
  bool operator ==(Object other) =>
      other is OptionsPosition &&
      other.companyID == companyID &&
      other.strikeCents == strikeCents &&
      other.expiryYear == expiryYear &&
      other.expiryMonth == expiryMonth &&
      other.side == side &&
      other.contracts == contracts &&
      other.premiumCents == premiumCents &&
      other.openedOn == openedOn &&
      other.covered == covered &&
      other.marginHeldCents == marginHeldCents;

  @override
  int get hashCode => Object.hash(
        companyID,
        strikeCents,
        expiryYear,
        expiryMonth,
        side,
        contracts,
        premiumCents,
        openedOn,
        covered,
        marginHeldCents,
      );
}

/// Whether two position lists stand equal, position by
/// position — the house state's own equality reads the
/// desk's book by this, as it reads its brokers and its
/// fixtures by theirs.
bool optionsPositionsEqual(List<OptionsPosition> a, List<OptionsPosition> b) {
  if (a.length != b.length) {
    return false;
  }
  for (int i = 0; i < a.length; i++) {
    if (a[i] != b[i]) {
      return false;
    }
  }
  return true;
}

// ---------------------------------------------------------------------------
// THE WORKINGS — every working moves the FIRM's money
// alone, through the firm portfolio's standing mutation
// points (Decision 98: client money is never read here),
// and states its ending in plain words for the surface
// that called it.
// ---------------------------------------------------------------------------

/// How one working at the desk ended: whether anything
/// moved, and the words the surface states for it.
class OptionsTradeResult {
  const OptionsTradeResult({required this.done, required this.message});

  /// Whether the working moved money or a position.
  final bool done;

  /// The ending in plain words, for the desk's notice line.
  final String message;
}

/// The standing price of one underlying on a morning, in
/// cents per share and in dollars, read from the pack at
/// the morning and no later — or null where the pack
/// carries no price the morning can know.
({int centsPerShare, double dollars})? _spotOf(
  GameEngine engine,
  String companyID,
  GameDate on,
) {
  final PricePoint? point = engine.pack.priceOf(companyID, asOf: on);
  if (point == null) {
    return null;
  }
  return (
    centsPerShare: point.closeEighths.settlementCents(shares: 1),
    dollars: point.closeEighths.eighths / 8.0,
  );
}

/// The desk's gate, read whole by every working: the desk
/// stands open, the company stands in the pack, the company
/// carries listed contracts on the morning, and a price
/// stands for it. The refusal names the first failing of
/// these, in plain words.
OptionsTradeResult? _deskGate(
  GameEngine engine,
  String companyID,
  GameDate today,
) {
  if (!optionsDeskOpen(today)) {
    return const OptionsTradeResult(
      done: false,
      message: 'The Options Desk does not stand yet: the '
          'Chicago Board Options Exchange opens on April 26, '
          '1973.',
    );
  }
  final Company? company = engine.pack.company(companyID);
  if (company == null) {
    return const OptionsTradeResult(
      done: false,
      message: 'That company is not in the records of this pack.',
    );
  }
  if (!optionsCarriedOn(company, today)) {
    return OptionsTradeResult(
      done: false,
      message: 'No listed contracts stand on ${company.name} '
          'on this morning: the Exchange lists calls on its '
          'record names only, and only where the name stands '
          'in the market of the day.',
    );
  }
  if (_spotOf(engine, companyID, today) == null) {
    return const OptionsTradeResult(
      done: false,
      message: 'No price stands recorded for that company yet.',
    );
  }
  return null;
}

/// Buys listed calls: the premium paid IN FULL in cash at
/// the purchase, with the standing commission — the era
/// form entire, no loan value taken and none given. A
/// purchase that matches a standing held position on the
/// same company, strike, and expiry joins it.
OptionsTradeResult optionsBuyCall({
  required GameEngine engine,
  required List<OptionsPosition> positions,
  required String companyID,
  required int strikeCents,
  required GameDate expiryMonth,
  required int contracts,
  required GameDate today,
}) {
  final OptionsTradeResult? refusal = _deskGate(engine, companyID, today);
  if (refusal != null) {
    return refusal;
  }
  if (contracts <= 0) {
    return const OptionsTradeResult(
      done: false,
      message: 'A contract is bought whole or not at all.',
    );
  }
  if (!optionsIsCycleMonth(expiryMonth.month) ||
      optionsLastTradingDay(expiryMonth.year, expiryMonth.month)
              .compareTo(today) <
          0) {
    return const OptionsTradeResult(
      done: false,
      message: 'That expiry does not stand open: the desk '
          'carries the January cycle alone, and no series '
          'past its last trading day.',
    );
  }
  final spot = _spotOf(engine, companyID, today)!;
  final double volatility = optionsVolatilityFor(
    engine.pack.seriesFor(companyID),
    today,
  );
  final int perShare = optionsCallPremiumCentsPerShare(
    spotDollars: spot.dollars,
    strikeCents: strikeCents,
    on: today,
    expiryMonth: expiryMonth,
    volatility: volatility,
  );
  final int premium = perShare * kOptionsSharesPerContract * contracts;
  final int commission = optionsCommissionCents(
    on: today,
    premiumCentsPerShare: perShare,
    contracts: contracts,
  );
  final Portfolio firm = engine.firmPortfolio;
  if (firm.cashCents < premium + commission) {
    return const OptionsTradeResult(
      done: false,
      message: 'The premium is paid in full at the purchase, '
          'and the firm\u2019s cash does not cover it with the '
          'commission.',
    );
  }
  for (final OptionsPosition standing in positions) {
    if (standing.companyID == companyID &&
        standing.strikeCents == strikeCents &&
        standing.expiryYear == expiryMonth.year &&
        standing.expiryMonth == expiryMonth.month &&
        standing.side == OptionsSide.longCall) {
      if (standing.contracts + contracts >
          kOptionsPositionLimitContracts) {
        return const OptionsTradeResult(
          done: false,
          message: 'The house limit on one position stands '
              'reached (TUNING: the study carries no era '
              'position limit).',
        );
      }
      firm.debitCash(premium + commission);
      standing.contracts += contracts;
      standing.premiumCents += premium;
      return OptionsTradeResult(
        done: true,
        message: 'The firm holds $contracts more contract'
            '${contracts == 1 ? '' : 's'} on the standing '
            'position, the premium paid in full.',
      );
    }
  }
  if (contracts > kOptionsPositionLimitContracts) {
    return const OptionsTradeResult(
      done: false,
      message: 'The house limit on one position stands '
          'reached (TUNING: the study carries no era '
          'position limit).',
    );
  }
  firm.debitCash(premium + commission);
  positions.add(
    OptionsPosition(
      companyID: companyID,
      strikeCents: strikeCents,
      expiryYear: expiryMonth.year,
      expiryMonth: expiryMonth.month,
      side: OptionsSide.longCall,
      contracts: contracts,
      premiumCents: premium,
      openedOn: today,
    ),
  );
  return OptionsTradeResult(
    done: true,
    message: 'The firm holds $contracts contract'
        '${contracts == 1 ? '' : 's'}: the premium is paid '
        'in full, and the contract carries no loan value.',
  );
}

/// Writes listed calls, covered or uncovered (Decision 128,
/// choice 1 — the full era market): the premium is taken in
/// cash, less the standing commission. Against shares the
/// firm holds — 100 for each contract — the writing stands
/// covered and posts no margin, the shares standing
/// deliverable on assignment. Beyond the shares, the
/// writing stands uncovered, and the margin of the TUNING
/// figure above is taken from the firm's cash and held
/// against the position until it closes, expires, or is
/// assigned. Regulation T does not govern the writing in
/// this era; the margin here is the house rule of this
/// desk, labeled as such.
OptionsTradeResult optionsWriteCall({
  required GameEngine engine,
  required List<OptionsPosition> positions,
  required String companyID,
  required int strikeCents,
  required GameDate expiryMonth,
  required int contracts,
  required GameDate today,
}) {
  final OptionsTradeResult? refusal = _deskGate(engine, companyID, today);
  if (refusal != null) {
    return refusal;
  }
  if (contracts <= 0) {
    return const OptionsTradeResult(
      done: false,
      message: 'A contract is written whole or not at all.',
    );
  }
  if (!optionsIsCycleMonth(expiryMonth.month) ||
      optionsLastTradingDay(expiryMonth.year, expiryMonth.month)
              .compareTo(today) <
          0) {
    return const OptionsTradeResult(
      done: false,
      message: 'That expiry does not stand open: the desk '
          'carries the January cycle alone, and no series '
          'past its last trading day.',
    );
  }
  final spot = _spotOf(engine, companyID, today)!;
  final double volatility = optionsVolatilityFor(
    engine.pack.seriesFor(companyID),
    today,
  );
  final int perShare = optionsCallPremiumCentsPerShare(
    spotDollars: spot.dollars,
    strikeCents: strikeCents,
    on: today,
    expiryMonth: expiryMonth,
    volatility: volatility,
  );
  final int premium = perShare * kOptionsSharesPerContract * contracts;
  final int commission = optionsCommissionCents(
    on: today,
    premiumCentsPerShare: perShare,
    contracts: contracts,
  );
  final Portfolio firm = engine.firmPortfolio;
  final int heldShares = firm.sharesOf(companyID);
  int alreadyCovering = 0;
  for (final OptionsPosition standing in positions) {
    if (standing.companyID == companyID &&
        standing.side == OptionsSide.shortCall &&
        standing.covered) {
      alreadyCovering += standing.contracts * kOptionsSharesPerContract;
    }
  }
  final int uncoveredContracts =
      contracts * kOptionsSharesPerContract + alreadyCovering > heldShares
          ? ((contracts * kOptionsSharesPerContract +
                      alreadyCovering -
                      heldShares) +
                  kOptionsSharesPerContract -
                  1) ~/
              kOptionsSharesPerContract
          : 0;
  final bool covered = uncoveredContracts == 0;
  final int marginPerContract = spot.centsPerShare *
      kOptionsSharesPerContract *
      kOptionsUncoveredMarginPercent ~/
      100;
  final int margin = marginPerContract * uncoveredContracts;
  if (firm.cashCents + premium - commission - margin < 0) {
    return const OptionsTradeResult(
      done: false,
      message: 'The firm\u2019s cash does not carry the '
          'margin an uncovered writing stands under.',
    );
  }
  firm.creditCash(premium);
  firm.debitCash(commission + margin);
  positions.add(
    OptionsPosition(
      companyID: companyID,
      strikeCents: strikeCents,
      expiryYear: expiryMonth.year,
      expiryMonth: expiryMonth.month,
      side: OptionsSide.shortCall,
      contracts: contracts,
      premiumCents: premium,
      openedOn: today,
      covered: covered,
      marginHeldCents: margin,
    ),
  );
  return OptionsTradeResult(
    done: true,
    message: covered
        ? 'The firm writes $contracts covered contract'
            '${contracts == 1 ? '' : 's'}: the premium is '
            'taken, and the shares stand deliverable on '
            'assignment.'
        : 'The firm writes $contracts contract'
            '${contracts == 1 ? '' : 's'}, $uncoveredContracts '
            'of them uncovered: the premium is taken, and '
            'the margin stands held against the writing.',
  );
}

/// Sells a held contract to close, at the modeled premium
/// of the morning (T-6: a closing sale in the era realized
/// what the floor auction gave; here it realizes the T-1
/// model premium at the step, less the standing
/// commission). The era's ordinary road out — some 68
/// percent of call purchases closed by sale across the
/// study's run.
OptionsTradeResult optionsSellToClose({
  required GameEngine engine,
  required List<OptionsPosition> positions,
  required OptionsPosition position,
  required GameDate today,
}) {
  if (position.side != OptionsSide.longCall) {
    return const OptionsTradeResult(
      done: false,
      message: 'A written contract is closed by buying it '
          'back, not by a sale.',
    );
  }
  final spot = _spotOf(engine, position.companyID, today);
  if (spot == null) {
    return const OptionsTradeResult(
      done: false,
      message: 'No price stands recorded for that company yet.',
    );
  }
  final double volatility = optionsVolatilityFor(
    engine.pack.seriesFor(position.companyID),
    today,
  );
  final int perShare = optionsCallPremiumCentsPerShare(
    spotDollars: spot.dollars,
    strikeCents: position.strikeCents,
    on: today,
    expiryMonth: position.expiryMonthStart,
    volatility: volatility,
  );
  final int proceeds =
      perShare * kOptionsSharesPerContract * position.contracts;
  final int commission = optionsCommissionCents(
    on: today,
    premiumCentsPerShare: perShare,
    contracts: position.contracts,
  );
  final Portfolio firm = engine.firmPortfolio;
  firm.creditCash(proceeds - commission);
  firm.recordRealizedGain(proceeds - commission - position.premiumCents);
  positions.remove(position);
  return const OptionsTradeResult(
    done: true,
    message: 'The contract is sold to close at the '
        'morning\u2019s premium.',
  );
}

/// Buys a written contract back to close: the modeled
/// premium of the morning is paid, the standing commission
/// charged, and the margin held against the writing is
/// returned whole.
OptionsTradeResult optionsBuyToClose({
  required GameEngine engine,
  required List<OptionsPosition> positions,
  required OptionsPosition position,
  required GameDate today,
}) {
  if (position.side != OptionsSide.shortCall) {
    return const OptionsTradeResult(
      done: false,
      message: 'A held contract is closed by a sale, not by '
          'a purchase.',
    );
  }
  final spot = _spotOf(engine, position.companyID, today);
  if (spot == null) {
    return const OptionsTradeResult(
      done: false,
      message: 'No price stands recorded for that company yet.',
    );
  }
  final double volatility = optionsVolatilityFor(
    engine.pack.seriesFor(position.companyID),
    today,
  );
  final int perShare = optionsCallPremiumCentsPerShare(
    spotDollars: spot.dollars,
    strikeCents: position.strikeCents,
    on: today,
    expiryMonth: position.expiryMonthStart,
    volatility: volatility,
  );
  final int cost = perShare * kOptionsSharesPerContract * position.contracts;
  final int commission = optionsCommissionCents(
    on: today,
    premiumCentsPerShare: perShare,
    contracts: position.contracts,
  );
  final Portfolio firm = engine.firmPortfolio;
  if (firm.cashCents + position.marginHeldCents < cost + commission) {
    return const OptionsTradeResult(
      done: false,
      message: 'The firm\u2019s cash, with the margin held '
          'against the writing, does not cover buying the '
          'contract back.',
    );
  }
  firm.debitCash(cost + commission);
  firm.creditCash(position.marginHeldCents);
  firm.recordRealizedGain(position.premiumCents - cost - commission);
  positions.remove(position);
  return const OptionsTradeResult(
    done: true,
    message: 'The written contract is bought back to close, '
        'and the margin held against it is returned.',
  );
}

/// Exercises a held contract, by the holder's act alone —
/// the only road of exercise this era knows. The era form
/// is physical settlement: the firm pays the strike for
/// every share the contracts call for, and takes delivery
/// of the shares, which enter the firm's book at the strike
/// as their cost, under the standing trading rules from
/// this step.
OptionsTradeResult optionsExercise({
  required GameEngine engine,
  required List<OptionsPosition> positions,
  required OptionsPosition position,
  required GameDate today,
}) {
  if (position.side != OptionsSide.longCall) {
    return const OptionsTradeResult(
      done: false,
      message: 'A written contract is not exercised by its '
          'writer: it is assigned, and assignment is the '
          'holder\u2019s act through the clearing '
          'corporation.',
    );
  }
  if (today.compareTo(position.lastTradingDay) > 0) {
    return const OptionsTradeResult(
      done: false,
      message: 'The contract stands past its last trading '
          'day: it can no longer be exercised.',
    );
  }
  final int shares = position.contracts * kOptionsSharesPerContract;
  final int cost = position.strikeCents * shares;
  final Portfolio firm = engine.firmPortfolio;
  if (firm.cashCents < cost) {
    return const OptionsTradeResult(
      done: false,
      message: 'Exercise pays the strike in full for every '
          'share called for, and the firm\u2019s cash does '
          'not cover it.',
    );
  }
  firm.debitCash(cost);
  firm.applyPurchase(
    companyID: position.companyID,
    shares: shares,
    totalCostCents: cost,
  );
  positions.remove(position);
  return OptionsTradeResult(
    done: true,
    message: 'The contract is exercised: $shares shares '
        'stand delivered into the firm\u2019s book at the '
        'strike.',
  );
}

/// Settles every position whose expiry has passed by
/// [today], and returns the endings in plain words for the
/// surface to state. A HELD contract is neither sold nor
/// exercised for the firm: it LAPSES, in the money or out —
/// no automatic exercise stands in this era — and where it
/// stood in the money the ending says so, the era's
/// sharpest lesson stated plain. A WRITTEN contract at its
/// expiry is settled as the era's holders in fact settled
/// the market: where the contract stands in the money at
/// its last trading day's price, the writer pays the
/// contract's intrinsic value in cash and the margin held
/// is returned (a game construction on the documented
/// form, labeled here: the clearing corporation's
/// allocation of exercises among writers stands unfound in
/// era sources, the study's Register U-2, and the desk
/// keeps no writer identity to allocate against); where it
/// stands out of the money, the writing simply ends and
/// the margin is returned whole.
List<String> optionsSettleExpired({
  required GameEngine engine,
  required List<OptionsPosition> positions,
  required GameDate today,
}) {
  final List<String> endings = <String>[];
  final List<OptionsPosition> expired = <OptionsPosition>[
    for (final OptionsPosition position in positions)
      if (position.expiredOn(today)) position,
  ];
  for (final OptionsPosition position in expired) {
    final spot = _spotOf(engine, position.companyID, position.lastTradingDay);
    final String name =
        engine.pack.company(position.companyID)?.name ?? position.companyID;
    if (position.side == OptionsSide.longCall) {
      positions.remove(position);
      if (spot != null && position.inTheMoneyAt(spot.centsPerShare)) {
        endings.add(
          'A call on $name stood in the money at its expiry '
          'and lapsed unexercised: no one exercises a '
          'contract for the firm, and the premium paid '
          'stands as the loss entire.',
        );
      } else {
        endings.add(
          'A call on $name expired out of the money and '
          'lapsed: the premium paid stands as the loss '
          'entire.',
        );
      }
      continue;
    }
    final Portfolio firm = engine.firmPortfolio;
    int intrinsic = 0;
    if (spot != null && position.inTheMoneyAt(spot.centsPerShare)) {
      intrinsic = (spot.centsPerShare - position.strikeCents) *
          kOptionsSharesPerContract *
          position.contracts;
    }
    if (position.covered && intrinsic > 0) {
      // A covered writing assigned at its expiry settles in
      // the era's physical form: the shares are delivered
      // against the strike, which the firm receives.
      final int shares = position.contracts * kOptionsSharesPerContract;
      final int delivered = firm.sharesOf(position.companyID) < shares
          ? firm.sharesOf(position.companyID)
          : shares;
      if (delivered > 0) {
        firm.applySale(companyID: position.companyID, shares: delivered);
        firm.creditCash(position.strikeCents * delivered);
      }
      final int shortfallShares = shares - delivered;
      if (shortfallShares > 0) {
        // Shares the book no longer holds settle in cash at
        // the intrinsic value of the shares missing — the
        // same game construction as the uncovered road.
        firm.debitCash(
          (spot!.centsPerShare - position.strikeCents) * shortfallShares,
        );
      }
      endings.add(
        'A written call on $name stood in the money at its '
        'expiry and was assigned: the shares were delivered '
        'against the strike.',
      );
    } else if (intrinsic > 0) {
      firm.debitCash(intrinsic);
      firm.recordRealizedGain(position.premiumCents - intrinsic);
      endings.add(
        'A written call on $name stood in the money at its '
        'expiry and was assigned: the firm paid the '
        'contract\u2019s intrinsic value, and the margin '
        'held against the writing is returned.',
      );
    } else {
      endings.add(
        'A written call on $name expired out of the money: '
        'the premium taken stands kept, and the margin held '
        'against the writing is returned.',
      );
    }
    if (position.marginHeldCents > 0) {
      firm.creditCash(position.marginHeldCents);
    }
    positions.remove(position);
  }
  return endings;
}

/// The standing mark of one position on a morning, in
/// cents: a held contract at the modeled premium of the
/// morning, a written contract at the negative of it, the
/// margin held against a writing standing apart in the
/// position's own record. Null where no price stands for
/// the underlying.
int? optionsPositionMarkCents({
  required GameEngine engine,
  required OptionsPosition position,
  required GameDate today,
}) {
  final spot = _spotOf(engine, position.companyID, today);
  if (spot == null) {
    return null;
  }
  final double volatility = optionsVolatilityFor(
    engine.pack.seriesFor(position.companyID),
    today,
  );
  final int perContract = optionsCallPremiumCentsPerContract(
    spotDollars: spot.dollars,
    strikeCents: position.strikeCents,
    on: today,
    expiryMonth: position.expiryMonthStart,
    volatility: volatility,
  );
  final int total = perContract * position.contracts;
  return position.side == OptionsSide.longCall ? total : -total;
}

/// The desk's help, in the two-layer form the surfaces
/// carry: a sentence or two of in-the-moment help standing
/// on the surface itself, in plain words and full forms.
/// The fuller teaching is the assistant's tutorial at the
/// unlock, under the standing rule for instrument arrivals;
/// this is the layer that stands where the dealing stands.
const String kOptionsDeskHelp =
    'A listed call is a contract, and not a share: one '
    'contract gives its holder the right to buy 100 shares '
    'at the strike price, at any time up to the day the '
    'contract expires. The premium is paid in full when the '
    'firm buys, and the premium is the whole of what the '
    'firm can lose on the purchase. Attend to the expiry: '
    'no one exercises a contract for the firm when its date '
    'passes, and a contract that stands unexercised at its '
    'expiry is finished, whether it was worth exercising or '
    'not.';
