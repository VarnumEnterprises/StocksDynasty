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

import 'commission.dart';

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
/// form is TUNING. From May 1, 1975 the house's negotiated
/// rate standing reads on it as on every commission the
/// house charges (Decision 133; lib/commission.dart).

// ---------------------------------------------------------------------------
// ERA 5 — THE DESK EXTENDED (Decision 135, Dec 14, 2026),
// on ERA5-INSTRUMENTS-DESIGN-2026-12-14-v1. Each choice
// stands at its most historically accurate form:
//   * Listed PUTS mirror the call desk entire from June 3,
//     1977 — buying, covered writing, uncovered writing —
//     but the put list stands in record staging with its
//     names WITHHELD: the pilot was twenty-five
//     corporations, five allotted to each of five
//     exchanges, and no source read names any of the
//     twenty-five (the study's U-1), so the desk's put
//     side names no company until a source names the
//     pilot names — the machinery stands built entire,
//     the surface states the standing honestly, and the
//     desk's put gate names no name. The moratorium fence
//     of July 1977 to May 1980 and the documented
//     post-moratorium counts govern the list's growth in
//     the record; per-name staging of that growth stands
//     unfound (U-4), and no name is staged here without it.
//   * EXERCISE BY EXCEPTION from 1977: an expiring
//     contract in the money by more than the threshold
//     stands exercised at expiry unless the holder
//     instructs otherwise; at or below the threshold, or
//     out of the money, it lapses unless exercised by
//     instruction. The threshold stands at TUNING below.
//   * The uniform REGULATION T writer-margin formula from
//     January 1, 1977, for every written contract, call or
//     put, in the rule's own terms; the Era 4 house rule
//     ends at that date, and positions written before it
//     keep the margin they stand under.
//   * THREE EXPIRY CYCLES as the 1978 standing (the
//     Special Study of December 22, 1978): each listed
//     name stands on one of the January, February, or
//     March cycles, the assignment TUNING, and the strike
//     band's middle runs to 200 in the same statement.
//   * The clearing corporation's name in Era 5 text: The
//     Options Clearing Corporation, from 1975. No Era 4
//     text is touched.
// ---------------------------------------------------------------------------

/// The morning listed puts stand in the record: June 3,
/// 1977 (Decision 135, choice 1).
const GameDate kOptionsPutsFrom = GameDate(year: 1977, month: 6, day: 3);

/// The morning the uniform Regulation T writer-margin
/// formula takes the desk: January 1, 1977 (Decision 135,
/// choice 4; adopted September 27, 1976, 41 Fed. Reg.
/// 43895). Writings before this morning stand under the
/// Era 4 house rule; writings from it stand under the
/// formula at [optionsWriterMarginCents].
const GameDate kOptionsUniformMarginFrom = GameDate(
  year: 1977,
  month: 1,
  day: 1,
);

/// The morning the three-cycle standing and the widened
/// strike band are read from: January 1, 1978 (Decision
/// 135, choice 5) — TUNING as a keying point: the standing
/// is the Special Study's of December 22, 1978, no date
/// for the widening stands in any source (the study's
/// U-3), and the era's last year opens under it whole.
const GameDate kOptionsThreeCyclesFrom = GameDate(
  year: 1978,
  month: 1,
  day: 1,
);

/// TUNING (the Era 5 study's T-1): the Exercise by
/// Exception threshold, in cents per share — 75 cents,
/// the customer-account standing and the earliest figure
/// the record carries (the long-standing pre-2005 figure;
/// the 1977 figure itself stands unfound, the study's
/// U-2). An expiring contract in the money by MORE than
/// this stands exercised at expiry from 1977, unless the
/// holder's contrary instruction stands on the position.
const int kOptionsExerciseByExceptionThresholdCents = 75;

/// The first morning Exercise by Exception can govern an
/// expiry: January 1, 1977 (Decision 135, choice 2 — the
/// introduction's in-year date stands unfound, and the
/// year is the keying the record supports).
const GameDate kOptionsExerciseByExceptionFrom = GameDate(
  year: 1977,
  month: 1,
  day: 1,
);

/// The writer margin's floor under the uniform formula,
/// in cents per contract: $250 (Regulation T, Section
/// 220.8(j)).
const int kOptionsUniformMarginFloorCents = 25000;

/// The morning the pattern day trader fence's first form
/// took effect: September 28, 2001 (the 2001 amendments
/// to the margin rules) — the $25,000 minimum equity
/// standing and the four-times maintenance excess, in
/// the form the fence kept for a quarter century.
const GameDate kPatternDayTraderFenceFrom = GameDate(
  year: 2001,
  month: 9,
  day: 28,
);

/// The morning the fence's replacement stands named:
/// June 4, 2026, the intraday margin standards' effective
/// morning (filed December 29, 2025; approved April 14,
/// 2026), with the phase-in permitted through October
/// 20, 2027 stated past the close (Decision 187).
const GameDate kIntradayMarginStandardsFrom = GameDate(
  year: 2026,
  month: 6,
  day: 4,
);

/// The pattern day trader fence's standing on [date], in
/// the record's words (Decision 187): the fence carried
/// at its dated forms — unnamed before its first form,
/// the 2001 form through June 3, 2026, and the intraday
/// margin standards named from June 4, 2026, their
/// phase-in running past the century's close. The fence
/// stands in the record and the encyclopedia; no desk
/// mechanic stands on it, the desk's own margin standing
/// being the uniform formula above.
String patternDayTraderFenceStanding(GameDate date) {
  if (date.compareTo(kIntradayMarginStandardsFrom) >= 0) {
    return 'The intraday margin standards stand named '
        'from June 4, 2026, the pattern day trader fence '
        'of 2001 replaced in the rule\u2019s own terms, '
        'its phase-in permitted through October 20, '
        '2027 \u2014 past the century\u2019s close.';
  }
  if (date.compareTo(kPatternDayTraderFenceFrom) >= 0) {
    return 'The pattern day trader fence stands in its '
        '2001 form: the \$25,000 minimum equity standing '
        'and the four-times maintenance excess, at the '
        'margin accounts the fence names.';
  }
  return 'No pattern day trader fence stands in the '
      'record at this date.';
}

/// Whether listed puts stand in the record on [date]: on
/// or after June 3, 1977.
bool optionsPutsStanding(GameDate date) {
  return date.compareTo(kOptionsPutsFrom) >= 0;
}

/// Whether any name carries listed puts on [date]: on
/// this record, NONE — the pilot's twenty-five names stand
/// withheld in every source read (Decision 135, choice
/// 3), so the desk's put gate names no company, and this
/// gate stands at the one choice point the list's future
/// evidence would land at.
bool optionsPutCarriedOn(Company company, GameDate date) {
  return false;
}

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

/// The cycle a listed name stands on, as an offset from
/// January: 0 for the January cycle, 1 for the February
/// cycle (February, May, August, November), 2 for the
/// March cycle (March, June, September, December). Before
/// the 1978 standing every name stands on the January
/// cycle; from it, the name's cycle is read from its own
/// letters — TUNING (the Era 5 study's T-3: per-class
/// assignments stand in no source read, and a
/// deterministic reading of the name is the desk's
/// construction, labeled here).
int optionsCycleOffsetFor(String companyKey, GameDate date) {
  if (date.compareTo(kOptionsThreeCyclesFrom) < 0) {
    return 0;
  }
  int hash = 0;
  for (final int unit in companyKey.codeUnits) {
    hash = (hash * 31 + unit) & 0x7fffffff;
  }
  return hash % 3;
}

/// Whether [month] stands in the cycle of the offset:
/// the month's own place in the year, read against the
/// cycle's first month.
bool optionsIsCycleMonthFor(int month, int cycleOffset) {
  return (month - 1) % 3 == cycleOffset;
}

/// The expiration months standing open on [date] for the
/// name keyed [companyKey]: that name's cycle months whose
/// last trading day has not passed, three standing at a
/// time, no series standing beyond the nine-month maximum
/// life. Returned as the first days of their months, in
/// the order they expire. With no key, the January cycle
/// stands — the Era 4 form entire, and the standing every
/// date before the 1978 widening reads.
List<GameDate> optionsExpiriesOn(GameDate date, {String? companyKey}) {
  final int offset = companyKey == null
      ? 0
      : optionsCycleOffsetFor(companyKey, date);
  final List<GameDate> standing = <GameDate>[];
  int year = date.year;
  int month = date.month;
  // Walk forward over the cycle months of the coming year:
  // a month stands while its last trading day has not
  // passed, and the walk stops at three standing or at the
  // nine-month life, whichever the calendar reaches first.
  for (int walked = 0; walked < 16 && standing.length < 3; walked++) {
    if (optionsIsCycleMonthFor(month, offset)) {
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
/// on a morning: Commissioner Sommer's bands of November
/// 14, 1973 — 5 points below 50, 10 points from 50 to 100,
/// 20 points above 100. From the 1978 standing (the
/// Special Study of December 22, 1978) the middle band
/// runs from 50 to 200; the change's own date stands
/// unfound (the study's U-3) and keys with the cycles at
/// [kOptionsThreeCyclesFrom]. A morning before it reads
/// the 1973 bands entire.
int optionsStrikeIntervalDollars(double spotDollars, {GameDate? on}) {
  if (spotDollars < 50) {
    return 5;
  }
  final int middleTop =
      on != null && on.compareTo(kOptionsThreeCyclesFrom) >= 0
          ? 200
          : 100;
  if (spotDollars <= middleTop) {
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
  GameDate? on,
}) {
  final double open = seriesOpenDollars ?? spotDollars;
  final int interval = optionsStrikeIntervalDollars(open, on: on);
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

/// The modeled premium of one put, in cents PER SHARE, by
/// the same Black and Scholes form in its put reading
/// (Decision 135, choice 1: puts mirror the call desk
/// entire): the right to sell at the strike prices as the
/// discounted strike's claim less the stock's, and a
/// contract past its last trading day prices at its
/// intrinsic value alone, as a call does.
int optionsPutPremiumCentsPerShare({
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
  final double intrinsic = math.max(0.0, strikeDollars - spotDollars);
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
  final double value = strikeDollars *
          math.exp(-riskFreeRate * years) *
          _normalCdf(-d2) -
      spotDollars * _normalCdf(-d1);
  return (math.max(intrinsic, value) * 100).round();
}

/// The modeled premium of one whole put contract, in
/// cents: the per-share premium against the 100-share
/// unit.
int optionsPutPremiumCentsPerContract({
  required double spotDollars,
  required int strikeCents,
  required GameDate on,
  required GameDate expiryMonth,
  double volatility = kOptionsFallbackVolatility,
  double riskFreeRate = kOptionsRiskFreeRate,
}) {
  return optionsPutPremiumCentsPerShare(
        spotDollars: spotDollars,
        strikeCents: strikeCents,
        on: on,
        expiryMonth: expiryMonth,
        volatility: volatility,
        riskFreeRate: riskFreeRate,
      ) *
      kOptionsSharesPerContract;
}

/// The writer's margin on one UNCOVERED written contract,
/// in cents, keyed by the writing's morning (Decision
/// 135, choice 4). Before January 1, 1977 the Era 4 house
/// rule stands: 30 percent of the underlying's standing
/// value, calls only — puts do not stand in that era. From
/// January 1, 1977 the uniform Regulation T formula
/// stands for every written contract, call or put, in the
/// rule's own terms (Section 220.8(j)): 30 percent of the
/// current market value of the underlying, increased by
/// any amount the contract stands in the money, reduced
/// by the out-of-the-money excess in the rule's mirror
/// terms — for a call, the excess of the exercise price
/// over the market; for a put, the excess of the market
/// over the exercise price — capped at the current market
/// value for a call or the exercise price for a put, and
/// floored at $250 a contract. The premium is no term of
/// the formula. Covered writings post none, on the forms
/// the rule enumerates.
int optionsWriterMarginCents({
  required int spotCentsPerShare,
  required int strikeCents,
  required bool isPut,
  required GameDate on,
}) {
  if (on.compareTo(kOptionsUniformMarginFrom) < 0) {
    return spotCentsPerShare *
        kOptionsSharesPerContract *
        kOptionsUncoveredMarginPercent ~/
        100;
  }
  final int marketCents = spotCentsPerShare * kOptionsSharesPerContract;
  final int base = marketCents * 30 ~/ 100;
  final int adjustmentPerShare = isPut
      ? (strikeCents - spotCentsPerShare)
      : (spotCentsPerShare - strikeCents);
  int margin = base + adjustmentPerShare * kOptionsSharesPerContract;
  final int cap = isPut
      ? strikeCents * kOptionsSharesPerContract
      : marketCents;
  if (margin > cap) {
    margin = cap;
  }
  if (margin < kOptionsUniformMarginFloorCents) {
    margin = kOptionsUniformMarginFloorCents;
  }
  return margin;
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
  int ratePercent = 100,
}) {
  final int eighths = (premiumCentsPerShare / 12.5).round();
  final int scheduled = CommissionSchedule.nyseFixed.commissionCentsOn(
    on,
    priceEighths: PriceEighths(eighths < 1 ? 1 : eighths),
    shares: contracts * kOptionsSharesPerContract,
  );
  // From May Day the house's negotiated rate standing
  // reads on the desk's commission as on every commission
  // the house charges (Decision 133).
  return negotiatedCommissionCents(
    scheduledCents: scheduled,
    date: on,
    ratePercent: ratePercent,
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
  shortCall('short'),

  /// The firm holds a put (Era 5, Decision 135): it paid
  /// the premium in full and may sell, exercise, or let
  /// the contract lapse — or stand exercised by exception
  /// at its expiry, on the Era 5 terms.
  longPut('longPut'),

  /// The firm wrote a put (Era 5, Decision 135): it took
  /// the premium and stands to take delivery against the
  /// strike on assignment, against the margin it posted —
  /// a put's covered form, a short position in the
  /// underlying, stands nowhere in this game's book, so
  /// every written put stands uncovered in the rule's
  /// terms.
  shortPut('shortPut');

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
    this.exerciseByExceptionOff = false,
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

  /// The holder's contrary instruction standing against
  /// Exercise by Exception (Era 5, Decision 135, choice
  /// 2): where it stands, an expiring contract the
  /// exception would exercise LAPSES instead, the
  /// instruction being the holder's act as exercise
  /// itself is. Set at the desk while the contract stands.
  /// False on every position written before the exception
  /// was built, and on every position where no instruction
  /// stands.
  bool exerciseByExceptionOff;

  /// Whether this position stands on the put side of the
  /// desk (Era 5): a held or written put.
  bool get isPut =>
      side == OptionsSide.longPut || side == OptionsSide.shortPut;

  /// Whether the firm holds this contract, on either side
  /// of the desk.
  bool get isLong =>
      side == OptionsSide.longCall || side == OptionsSide.longPut;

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
  /// price, in cents per share: a call where the price
  /// stands above the strike, a put where it stands below.
  bool inTheMoneyAt(int spotCentsPerShare) {
    return isPut
        ? spotCentsPerShare < strikeCents
        : spotCentsPerShare > strikeCents;
  }

  /// How far the contract stands in the money at a standing
  /// price, in cents per share: nothing where it stands out.
  int inTheMoneyByCents(int spotCentsPerShare) {
    final int by = isPut
        ? strikeCents - spotCentsPerShare
        : spotCentsPerShare - strikeCents;
    return by > 0 ? by : 0;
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
      exerciseByExceptionOff: map['exerciseByExceptionOff'] == true,
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
        'companyID': companyID,
        'contracts': contracts,
        if (covered) 'covered': true,
        'expiryMonth': expiryMonth,
        'expiryYear': expiryYear,
        if (marginHeldCents != 0) 'marginHeldCents': marginHeldCents,
        if (exerciseByExceptionOff) 'exerciseByExceptionOff': true,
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
      other.marginHeldCents == marginHeldCents &&
      other.exerciseByExceptionOff == exerciseByExceptionOff;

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
        exerciseByExceptionOff,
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
  int ratePercent = 100,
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
  if (!optionsIsCycleMonthFor(
        expiryMonth.month,
        optionsCycleOffsetFor(companyID, today),
      ) ||
      optionsLastTradingDay(expiryMonth.year, expiryMonth.month)
              .compareTo(today) <
          0) {
    return const OptionsTradeResult(
      done: false,
      message: 'That expiry does not stand open: the desk '
          'carries the name\u2019s own cycle alone, and no '
          'series past its last trading day.',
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
    ratePercent: ratePercent,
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
  int ratePercent = 100,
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
  if (!optionsIsCycleMonthFor(
        expiryMonth.month,
        optionsCycleOffsetFor(companyID, today),
      ) ||
      optionsLastTradingDay(expiryMonth.year, expiryMonth.month)
              .compareTo(today) <
          0) {
    return const OptionsTradeResult(
      done: false,
      message: 'That expiry does not stand open: the desk '
          'carries the name\u2019s own cycle alone, and no '
          'series past its last trading day.',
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
    ratePercent: ratePercent,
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
  // The margin on the uncovered part, at the one choice
  // point: the Era 4 house rule before January 1, 1977,
  // the uniform Regulation T formula from it (Decision
  // 135, choice 4).
  final int marginPerContract = optionsWriterMarginCents(
    spotCentsPerShare: spot.centsPerShare,
    strikeCents: strikeCents,
    isPut: false,
    on: today,
  );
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

/// The desk's put gate (Decision 135, choices 1 and 3):
/// puts mirror the call desk entire from June 3, 1977 —
/// but the put list stands in record staging with its
/// names withheld, no source read naming any of the
/// pilot's twenty-five, so on this record the gate names
/// no company and every put working refuses here, in
/// plain words, until a source names the pilot names.
/// The machinery below the gate stands built entire — the
/// premium in the put form, the uniform margin, the
/// closings, the exercise, the exception — and the
/// position book's workings read put positions standing
/// in it exactly as they read calls.
OptionsTradeResult? _putGate(
  GameEngine engine,
  String companyID,
  GameDate today,
) {
  if (!optionsPutsStanding(today)) {
    return const OptionsTradeResult(
      done: false,
      message: 'Listed puts do not stand yet: the record '
          'brings them on June 3, 1977.',
    );
  }
  final Company? company = engine.pack.company(companyID);
  if (company == null) {
    return const OptionsTradeResult(
      done: false,
      message: 'That company is not in the records of this pack.',
    );
  }
  if (!optionsPutCarriedOn(company, today)) {
    return OptionsTradeResult(
      done: false,
      message: 'No listed puts stand on ${company.name} on '
          'this morning: the record stages the put list '
          'from a pilot of twenty-five corporations, five '
          'to each of five exchanges, and names none of '
          'the twenty-five in any source the desk can '
          'read — so the put side of the desk names no '
          'company until a source names the pilot names.',
    );
  }
  return null;
}

/// Buys listed puts: the mirror of the call purchase
/// entire (Decision 135, choice 1) — the premium paid in
/// full at the purchase, no loan value, the standing
/// commission. On this record the put gate refuses every
/// purchase, the pilot's names standing withheld; the
/// working stands built behind it in the call purchase's
/// own form.
OptionsTradeResult optionsBuyPut({
  required GameEngine engine,
  required List<OptionsPosition> positions,
  required String companyID,
  required int strikeCents,
  required GameDate expiryMonth,
  required int contracts,
  required GameDate today,
  int ratePercent = 100,
}) {
  final OptionsTradeResult? refusal = _putGate(engine, companyID, today);
  if (refusal != null) {
    return refusal;
  }
  if (contracts <= 0) {
    return const OptionsTradeResult(
      done: false,
      message: 'A contract is bought whole or not at all.',
    );
  }
  if (!optionsIsCycleMonthFor(
        expiryMonth.month,
        optionsCycleOffsetFor(companyID, today),
      ) ||
      optionsLastTradingDay(expiryMonth.year, expiryMonth.month)
              .compareTo(today) <
          0) {
    return const OptionsTradeResult(
      done: false,
      message: 'That expiry does not stand open: the desk '
          'carries the name\u2019s own cycle alone, and no '
          'series past its last trading day.',
    );
  }
  final spot = _spotOf(engine, companyID, today)!;
  final double volatility = optionsVolatilityFor(
    engine.pack.seriesFor(companyID),
    today,
  );
  final int perShare = optionsPutPremiumCentsPerShare(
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
    ratePercent: ratePercent,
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
  firm.debitCash(premium + commission);
  positions.add(
    OptionsPosition(
      companyID: companyID,
      strikeCents: strikeCents,
      expiryYear: expiryMonth.year,
      expiryMonth: expiryMonth.month,
      side: OptionsSide.longPut,
      contracts: contracts,
      premiumCents: premium,
      openedOn: today,
    ),
  );
  return OptionsTradeResult(
    done: true,
    message: 'The firm holds $contracts put contract'
        '${contracts == 1 ? '' : 's'}: the premium is paid '
        'in full, and the contract carries no loan value.',
  );
}

/// Writes listed puts: the mirror of the call writing
/// (Decision 135, choice 1), on the uniform margin from
/// its first morning — a put's covered form, a short
/// position in the underlying, stands nowhere in this
/// game's book, so every written put stands uncovered and
/// posts the formula's margin. On this record the put
/// gate refuses every writing, as it refuses every
/// purchase.
OptionsTradeResult optionsWritePut({
  required GameEngine engine,
  required List<OptionsPosition> positions,
  required String companyID,
  required int strikeCents,
  required GameDate expiryMonth,
  required int contracts,
  required GameDate today,
  int ratePercent = 100,
}) {
  final OptionsTradeResult? refusal = _putGate(engine, companyID, today);
  if (refusal != null) {
    return refusal;
  }
  if (contracts <= 0) {
    return const OptionsTradeResult(
      done: false,
      message: 'A contract is written whole or not at all.',
    );
  }
  if (!optionsIsCycleMonthFor(
        expiryMonth.month,
        optionsCycleOffsetFor(companyID, today),
      ) ||
      optionsLastTradingDay(expiryMonth.year, expiryMonth.month)
              .compareTo(today) <
          0) {
    return const OptionsTradeResult(
      done: false,
      message: 'That expiry does not stand open: the desk '
          'carries the name\u2019s own cycle alone, and no '
          'series past its last trading day.',
    );
  }
  final spot = _spotOf(engine, companyID, today)!;
  final double volatility = optionsVolatilityFor(
    engine.pack.seriesFor(companyID),
    today,
  );
  final int perShare = optionsPutPremiumCentsPerShare(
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
    ratePercent: ratePercent,
  );
  final int margin = optionsWriterMarginCents(
        spotCentsPerShare: spot.centsPerShare,
        strikeCents: strikeCents,
        isPut: true,
        on: today,
      ) *
      contracts;
  final Portfolio firm = engine.firmPortfolio;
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
      side: OptionsSide.shortPut,
      contracts: contracts,
      premiumCents: premium,
      openedOn: today,
      marginHeldCents: margin,
    ),
  );
  return OptionsTradeResult(
    done: true,
    message: 'The firm writes $contracts put contract'
        '${contracts == 1 ? '' : 's'}: the premium is '
        'taken, and the margin stands held against the '
        'writing.',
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
  int ratePercent = 100,
}) {
  if (!position.isLong) {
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
  final int perShare = position.isPut
      ? optionsPutPremiumCentsPerShare(
          spotDollars: spot.dollars,
          strikeCents: position.strikeCents,
          on: today,
          expiryMonth: position.expiryMonthStart,
          volatility: volatility,
        )
      : optionsCallPremiumCentsPerShare(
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
    ratePercent: ratePercent,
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
  int ratePercent = 100,
}) {
  if (position.isLong) {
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
  final int perShare = position.isPut
      ? optionsPutPremiumCentsPerShare(
          spotDollars: spot.dollars,
          strikeCents: position.strikeCents,
          on: today,
          expiryMonth: position.expiryMonthStart,
          volatility: volatility,
        )
      : optionsCallPremiumCentsPerShare(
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
    ratePercent: ratePercent,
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
  if (!position.isLong) {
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
  if (position.isPut) {
    // A put exercised (Era 5): the firm delivers the shares
    // the contracts stand on out of its own book and
    // receives the strike for them, in the era's physical
    // form. The book must hold the shares — the delivery
    // obligation is the record's, and no funding mechanic
    // stands behind it.
    if (firm.sharesOf(position.companyID) < shares) {
      return const OptionsTradeResult(
        done: false,
        message: 'Exercise of a put delivers the shares out '
            'of the firm\u2019s own book, and the book does '
            'not hold them: the contract cannot be '
            'exercised from an empty hand.',
      );
    }
    firm.applySale(companyID: position.companyID, shares: shares);
    firm.creditCash(cost);
    positions.remove(position);
    return OptionsTradeResult(
      done: true,
      message: 'The put is exercised: $shares shares stand '
          'delivered out of the firm\u2019s book at the '
          'strike.',
    );
  }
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
/// surface to state. A HELD contract at an Era 4 expiry is
/// neither sold nor exercised for the firm: it LAPSES, in
/// the money or out — no automatic exercise stands in that
/// era — and where it stood in the money the ending says
/// so, the era's sharpest lesson stated plain. At an Era 5
/// expiry (its last trading day on or after January 1,
/// 1977) Exercise by Exception stands in its place
/// (Decision 135, choice 2), on the terms stated in the
/// working below. A WRITTEN contract at its expiry is
/// settled as the era's holders in fact settled the
/// market: where the contract stands in the money at its
/// last trading day's price, the writer pays the
/// contract's intrinsic value in cash and the margin held
/// is returned (a game construction on the documented
/// form, labeled here: the clearing corporation's
/// allocation of exercises among writers stands unfound in
/// era sources, the study's Register U-2, and the desk
/// keeps no writer identity to allocate against); a
/// written put assigned at its expiry settles in the
/// physical form where the firm's cash carries the
/// strike; where a contract stands out of the money, the
/// writing simply ends and the margin is returned whole.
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
    final Portfolio firm = engine.firmPortfolio;
    if (position.isLong) {
      // Exercise by Exception (Era 5, Decision 135, choice
      // 2): at an expiry standing under the exception — its
      // last trading day on or after January 1, 1977 — a
      // held contract in the money by more than the
      // threshold stands EXERCISED at its expiry, unless
      // the holder's contrary instruction stands on the
      // position; at or below the threshold, or out of the
      // money, it lapses as the Era 4 form lapses it. An
      // exercise the firm cannot fund (a call) or cannot
      // deliver on (a put) lapses with the ending stating
      // why, the premium the loss entire either way.
      final bool exceptionStands = position.lastTradingDay
              .compareTo(kOptionsExerciseByExceptionFrom) >=
          0;
      final int inBy = spot == null
          ? 0
          : position.inTheMoneyByCents(spot.centsPerShare);
      positions.remove(position);
      if (exceptionStands &&
          !position.exerciseByExceptionOff &&
          inBy > kOptionsExerciseByExceptionThresholdCents) {
        final int shares =
            position.contracts * kOptionsSharesPerContract;
        final int strikeTotal = position.strikeCents * shares;
        if (!position.isPut && firm.cashCents >= strikeTotal) {
          firm.debitCash(strikeTotal);
          firm.applyPurchase(
            companyID: position.companyID,
            shares: shares,
            totalCostCents: strikeTotal,
          );
          endings.add(
            'A call on $name stood in the money at its expiry '
            'by more than the exception\u2019s threshold, and '
            'stands exercised by exception: the shares stand '
            'delivered into the firm\u2019s book at the strike.',
          );
        } else if (position.isPut &&
            firm.sharesOf(position.companyID) >= shares) {
          firm.applySale(companyID: position.companyID, shares: shares);
          firm.creditCash(strikeTotal);
          endings.add(
            'A put on $name stood in the money at its expiry '
            'by more than the exception\u2019s threshold, and '
            'stands exercised by exception: the shares stand '
            'delivered out of the firm\u2019s book at the strike.',
          );
        } else {
          endings.add(
            'A ${position.isPut ? 'put' : 'call'} on $name stood '
            'in the money at its expiry by more than the '
            'exception\u2019s threshold, and the exception '
            'called for its exercise — but the firm could not '
            '${position.isPut ? 'deliver the shares out of its book' : 'fund the strike'}, '
            'and the contract lapsed unexercised: the premium '
            'paid stands as the loss entire.',
          );
        }
        continue;
      }
      if (spot != null && position.inTheMoneyAt(spot.centsPerShare)) {
        endings.add(
          'A ${position.isPut ? 'put' : 'call'} on $name stood in '
          'the money at its expiry and lapsed unexercised: '
          '${exceptionStands && position.exerciseByExceptionOff ? 'the contrary instruction standing on the contract held it back from the exception, and ' : ''}'
          'no one exercises a contract for the firm, and the '
          'premium paid stands as the loss entire.',
        );
      } else {
        endings.add(
          'A ${position.isPut ? 'put' : 'call'} on $name expired out '
          'of the money and lapsed: the premium paid stands '
          'as the loss entire.',
        );
      }
      continue;
    }
    if (position.isPut) {
      // A written put at its expiry (Era 5): where it stands
      // in the money, the writer is assigned — the firm pays
      // the strike and takes delivery of the shares at the
      // strike as their cost, the era's physical form, the
      // margin held returned against it. Where the firm's
      // cash with the margin cannot carry the strike, the
      // assignment settles in cash at the intrinsic value —
      // the same game construction the uncovered call road
      // carries, labeled there. Out of the money, the
      // writing simply ends and the margin is returned.
      final int intrinsic = spot == null
          ? 0
          : position.inTheMoneyByCents(spot.centsPerShare) *
              kOptionsSharesPerContract *
              position.contracts;
      if (intrinsic > 0) {
        final int shares =
            position.contracts * kOptionsSharesPerContract;
        final int strikeTotal = position.strikeCents * shares;
        if (firm.cashCents + position.marginHeldCents >= strikeTotal) {
          firm.debitCash(strikeTotal);
          firm.applyPurchase(
            companyID: position.companyID,
            shares: shares,
            totalCostCents: strikeTotal,
          );
          endings.add(
            'A written put on $name stood in the money at its '
            'expiry and was assigned: the firm paid the strike '
            'and the shares stand delivered into its book, '
            'and the margin held against the writing is '
            'returned.',
          );
        } else {
          firm.debitCash(intrinsic);
          firm.recordRealizedGain(position.premiumCents - intrinsic);
          endings.add(
            'A written put on $name stood in the money at its '
            'expiry and was assigned: the firm paid the '
            'contract\u2019s intrinsic value, and the margin '
            'held against the writing is returned.',
          );
        }
      } else {
        endings.add(
          'A written put on $name expired out of the money: '
          'the premium taken stands kept, and the margin held '
          'against the writing is returned.',
        );
      }
      if (position.marginHeldCents > 0) {
        firm.creditCash(position.marginHeldCents);
      }
      positions.remove(position);
      continue;
    }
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
  final int perContract = position.isPut
      ? optionsPutPremiumCentsPerContract(
          spotDollars: spot.dollars,
          strikeCents: position.strikeCents,
          on: today,
          expiryMonth: position.expiryMonthStart,
          volatility: volatility,
        )
      : optionsCallPremiumCentsPerContract(
          spotDollars: spot.dollars,
          strikeCents: position.strikeCents,
          on: today,
          expiryMonth: position.expiryMonthStart,
          volatility: volatility,
        );
  final int total = perContract * position.contracts;
  return position.isLong ? total : -total;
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

/// The desk's help on a morning (the Era 5 form): before
/// 1975 the Era 4 sentence stands entire; from 1975 the
/// clearing corporation stands under its standing name,
/// The Options Clearing Corporation; from June 3, 1977
/// the put side and Exercise by Exception stand stated as
/// the record states them — the put list's names withheld,
/// the exception's threshold the desk's tuning. The lapse
/// sentence of the Era 4 form is not carried past its
/// dates: from 1977 the exception, not the lapse, is the
/// expiry's standing road for a contract in the money by
/// more than the threshold.
String optionsDeskHelp(GameDate date) {
  if (date.compareTo(const GameDate(year: 1975, month: 1, day: 1)) < 0) {
    return kOptionsDeskHelp;
  }
  if (!optionsPutsStanding(date)) {
    return 'A listed call is a contract, and not a share: '
        'one contract gives its holder the right to buy 100 '
        'shares at the strike price, at any time up to the '
        'day the contract expires. The premium is paid in '
        'full when the firm buys, and the premium is the '
        'whole of what the firm can lose on the purchase. '
        'Every contract stands endorsed by a member firm, '
        'and The Options Clearing Corporation stands behind '
        'it as issuer and guarantor. Attend to the expiry: '
        'no one exercises a contract for the firm when its '
        'date passes, and a contract that stands unexercised '
        'at its expiry is finished, whether it was worth '
        'exercising or not.';
  }
  return 'A listed option is a contract, and not a share: '
      'one contract gives its holder the right to buy 100 '
      'shares at the strike price (a call), or to sell 100 '
      'shares at the strike price (a put), at any time up '
      'to the day the contract expires. The premium is paid '
      'in full when the firm buys, and the premium is the '
      'whole of what the firm can lose on the purchase. '
      'Every contract stands endorsed by a member firm, and '
      'The Options Clearing Corporation stands behind it '
      'as issuer and guarantor. Listed puts stand in the '
      'record from June 3, 1977, staged from a pilot of '
      'twenty-five corporations whose names no source the '
      'desk can read carries — the put side of this desk '
      'names no company until a source names the pilot '
      'names. Attend to the expiry: since 1977 a contract '
      'in the money by more than the exception\u2019s '
      'threshold (75 cents a share, the desk\u2019s tuning) '
      'stands exercised at its expiry unless the contrary '
      'instruction stands on it, and a contract at or below '
      'the threshold, or out of the money, stands finished '
      'at its expiry unless the firm exercised it in time.';
}
