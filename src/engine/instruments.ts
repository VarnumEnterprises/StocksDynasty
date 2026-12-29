import {
  houseCommissionOn,
  wireChargeCentsOn,
} from "./commissions";
import { formatMoney } from "./formatting";
import { websiteHeld } from "./wireWebsite";
import {
  accrueCommissionToBroker,
  brokerIdOfAccount,
  rosterOf,
} from "./staffing";
import type {
  GameState,
  HoldingPosition,
  IndexOptionsPosition,
  InstrumentsState,
  KeyClientBookAccount,
  LedgerEntry,
  LoadedEraData,
  OptionsPosition,
  OptionsSide,
  PriceUnit,
  WeekNotice,
} from "./types";

/**
 * Step 10 — Instruments: the listed options desk (Decisions
 * 121–135), the index options desk (Decision 144), the First
 * Index Investment Trust and the exchange-traded funds
 * (Decisions 135, 145, 155, 167, 183), and the firm's wire
 * channel (Decisions 146, 156, 168, 184, 185, 189). The
 * machinery is a port of the reference build's settled form
 * (the Flutter tree's options.dart, index_options.dart,
 * index_fund.dart, exchange_traded_funds.dart, and
 * online_channel.dart), read onto this build's books: the
 * firm's instruments stand in `state.instruments`, the
 * client-side standings on the client accounts themselves,
 * and every client cent moves inside the client's own
 * account under the Decision 98 wall — only commissions and
 * the index fund's load cross to the firm.
 *
 * THE CENTURY RULE stands over the index machinery entire
 * (Decisions 136/137): the true index series belongs to the
 * Real World Data century alone, and this build runs the
 * Invented Century, whose packs carry no index series. The
 * index desk and the funds therefore stand announced and
 * unpriced in production: they price and settle only where a
 * series stands loaded on the data (`LoadedEraData
 * .indexSeries`, which the production loaders leave null and
 * the proofs inject as a fixture). No series is ported, and
 * no price is ever read from a company pack as if it were an
 * index level.
 *
 * TUNING figures stand labeled in this file and in the step
 * report, and never on a player-facing surface.
 */

/* ==================== DATE ARITHMETIC (ISO, serial days) ==================== */

function isoToSerial(iso: string): number {
  const [y, m, d] = iso.split("-").map(Number);
  return Math.floor(Date.UTC(y!, (m! - 1), d!) / 86400000);
}

function serialToIso(serial: number): string {
  const date = new Date(serial * 86400000);
  const y = date.getUTCFullYear();
  const m = String(date.getUTCMonth() + 1).padStart(2, "0");
  const d = String(date.getUTCDate()).padStart(2, "0");
  return `${y}-${m}-${d}`;
}

function yearOf(iso: string): number {
  return Number(iso.slice(0, 4));
}

function monthOf(iso: string): number {
  return Number(iso.slice(5, 7));
}

/** The weekday of a serial day, Sunday standing at zero (serial day zero, January 1, 1970, was a Thursday). */
function weekdaySundayZero(serial: number): number {
  return (((serial + 4) % 7) + 7) % 7;
}

/** The third Friday of a month: the last trading day of a series expiring in that month. */
export function optionsLastTradingDayIso(year: number, month: number): string {
  const firstSerial = isoToSerial(
    `${year}-${String(month).padStart(2, "0")}-01`
  );
  const weekday = weekdaySundayZero(firstSerial);
  const firstFriday = ((5 - weekday) % 7 + 7) % 7 + 1;
  return serialToIso(firstSerial + firstFriday - 1 + 14);
}

/** The expiration day of a series: the Saturday following the third Friday of its month. */
export function optionsExpiryIso(year: number, month: number): string {
  return serialToIso(isoToSerial(optionsLastTradingDayIso(year, month)) + 1);
}

/* ==================== PRICE READINGS (the packs' own prices, no look-ahead) ==================== */

function unitEighthsOfCent(priceUnit: PriceUnit): number {
  switch (priceUnit) {
    case "eighths":
      return 100;
    case "sixteenths":
      return 50;
    case "cents":
      return 8;
  }
}

function segmentUnitOn(data: LoadedEraData, iso: string): PriceUnit {
  for (const segment of data.eraSegments) {
    if (iso >= segment.firstDate && iso <= segment.lastDate) {
      return segment.priceUnit;
    }
  }
  return data.pack.priceUnit ?? "eighths";
}

/**
 * The settlement value of one share at a price count, in cents:
 * the count carried in eighths of a cent and rounded half-up
 * once, the standing settlement rule (02-DATA-FORMAT.md).
 */
function settlementCentsForOneShare(count: number, unit: PriceUnit): number {
  return Math.floor((count * unitEighthsOfCent(unit) + 4) / 8);
}

/** The latest recorded price point of a company on or before a date, or null where none stands. */
function pointOnOrBefore(
  data: LoadedEraData,
  companyID: string,
  iso: string
): { count: number; unit: PriceUnit } | null {
  const points = data.seriesById[companyID];
  if (!points || points.length === 0) return null;
  let best: (typeof points)[number] | null = null;
  for (const pt of points) {
    const d = `${pt.date.year}-${String(pt.date.month).padStart(2, "0")}-${String(pt.date.day).padStart(2, "0")}`;
    if (d <= iso) {
      best = pt;
    } else {
      break;
    }
  }
  if (!best) return null;
  const unit =
    best.unit ?? segmentUnitOn(data, iso);
  return { count: best.closeEighths, unit };
}

/** The standing price of one share of a company on a morning, in cents, or null where no price stands. */
export function spotCentsPerShare(
  data: LoadedEraData,
  companyID: string,
  iso: string
): number | null {
  const point = pointOnOrBefore(data, companyID, iso);
  if (!point) return null;
  return settlementCentsForOneShare(point.count, point.unit);
}

function isTradableOn(
  data: LoadedEraData,
  companyID: string,
  iso: string
): boolean {
  const company = data.companiesById[companyID];
  if (!company) return false;
  const listing = `${company.listingDate.year}-${String(company.listingDate.month).padStart(2, "0")}-${String(company.listingDate.day).padStart(2, "0")}`;
  if (listing > iso) return false;
  if (company.delisting && company.delisting.cause !== "exchangeMove") {
    const delist = `${company.delisting.date.year}-${String(company.delisting.date.month).padStart(2, "0")}-${String(company.delisting.date.day).padStart(2, "0")}`;
    if (delist <= iso) return false;
  }
  return true;
}

/** A company's standing name on a date, read through the dated nameChange actions the packs carry. */
export function companyNameOnDate(
  data: LoadedEraData,
  companyID: string,
  iso: string
): string {
  const company = data.companiesById[companyID];
  if (!company) return companyID;
  let name = company.name;
  for (const action of data.actionsById[companyID] ?? []) {
    if (action.kind === "nameChange" && action.newName) {
      const actionIso = `${action.date.year}-${String(action.date.month).padStart(2, "0")}-${String(action.date.day).padStart(2, "0")}`;
      if (actionIso <= iso) {
        name = action.newName;
      } else {
        break;
      }
    }
  }
  return name;
}

/* ==================== THE EMPTY BOOK ==================== */

/** The instruments book as it opens: no contract standing, no fund held. */
export function createEmptyInstrumentsState(): InstrumentsState {
  return { options: [], indexOptions: [], etfHoldings: {} };
}

/** The state's instruments book, read whole: a state written before the book stood reads as the empty book. */
export function instrumentsOf(state: GameState): InstrumentsState {
  return state.instruments ?? createEmptyInstrumentsState();
}

export interface InstrumentResult {
  state: GameState;
  ok: boolean;
  message: string;
}

function fail(state: GameState, message: string): InstrumentResult {
  return { state, ok: false, message };
}

let entryCounter = 0;
function entryId(prefix: string, date: string): string {
  entryCounter += 1;
  return `inst-${prefix}-${date}-${entryCounter}`;
}

function firmEntry(
  date: string,
  category: LedgerEntry["category"],
  summary: string,
  cashDeltaCents: number
): LedgerEntry {
  return {
    id: entryId("firm", date),
    date,
    category,
    summary,
    cashDeltaCents,
  };
}

/* ==================== LISTED OPTIONS — THE RECORD LIST (Decision 128) ==================== */

/** The morning the Options Desk opens: April 26, 1973, the Chicago Board Options Exchange's first day. */
export const OPTIONS_DESK_OPENS = "1973-04-26";

/** The morning the second sixteen stand complete on the list: November 14, 1973, on Commissioner Sommer's standing. */
export const OPTIONS_SECOND_LIST_FROM = "1973-11-14";

/** The morning listed puts stand in the record: June 3, 1977 (Decision 135, choice 1). */
export const OPTIONS_PUTS_FROM = "1977-06-03";

/** The morning the uniform Regulation T writer-margin formula takes the desk: January 1, 1977 (Decision 135, choice 4). */
export const OPTIONS_UNIFORM_MARGIN_FROM = "1977-01-01";

/** The morning the three-cycle standing and the widened strike band are read from: January 1, 1978 (Decision 135, choice 5) — TUNING as a keying point. */
export const OPTIONS_THREE_CYCLES_FROM = "1978-01-01";

/** TUNING: the Exercise by Exception threshold, in cents per share — 75 cents (Decision 135, choice 2; the study's T-1). */
export const OPTIONS_EXERCISE_BY_EXCEPTION_THRESHOLD_CENTS = 75;

/** The first morning Exercise by Exception can govern an expiry: January 1, 1977 (Decision 135, choice 2). */
export const OPTIONS_EXERCISE_BY_EXCEPTION_FROM = "1977-01-01";

/** The shares one contract calls for: 100, the era unit of trading. */
export const OPTIONS_SHARES_PER_CONTRACT = 100;

/** TUNING (T-5): the house limit on contracts standing in one position. */
export const OPTIONS_POSITION_LIMIT_CONTRACTS = 100;

/** The writer margin's floor under the uniform formula, in cents per contract: $250 (Regulation T, Section 220.8(j)). */
export const OPTIONS_UNIFORM_MARGIN_FLOOR_CENTS = 25000;

/** TUNING (T-2): the annual volatility read where a name's own history carries too few points. */
export const OPTIONS_FALLBACK_VOLATILITY = 0.25;
/** TUNING (T-2): the floor and ceiling the read volatility is held inside. */
export const OPTIONS_MINIMUM_VOLATILITY = 0.1;
export const OPTIONS_MAXIMUM_VOLATILITY = 0.6;
/** TUNING (T-2): how many of a name's own recorded points the volatility is read from. */
export const OPTIONS_VOLATILITY_LOOKBACK_POINTS = 52;
/** TUNING (T-2): the fewest returns a history must carry before a volatility is read from it at all. */
export const OPTIONS_VOLATILITY_MINIMUM_POINTS = 8;
/** TUNING (T-2): the risk-free rate of the premium model, as an annual fraction. */
export const OPTIONS_RISK_FREE_RATE = 0.07;
/** TUNING: the Era 4 house rule for an uncovered call writing — 30 percent of the underlying's standing value. */
export const OPTIONS_UNCOVERED_MARGIN_PERCENT = 30;

/** Whether the Options Desk stands open on a date: on or after April 26, 1973. */
export function optionsDeskOpen(iso: string): boolean {
  return iso >= OPTIONS_DESK_OPENS;
}

/** Whether listed puts stand in the record on a date: on or after June 3, 1977. */
export function optionsPutsStanding(iso: string): boolean {
  return iso >= OPTIONS_PUTS_FROM;
}

interface OptionsListedName {
  listedName: string;
  packNames: string[];
}

/** The first sixteen, from April 26, 1973 (Decision 128; the study, Section 2.1). IBM is not among them. */
export const OPTIONS_FIRST_LIST: OptionsListedName[] = [
  { listedName: "AT&T", packNames: ["American Telephone and Telegraph Company", "AT&T"] },
  { listedName: "Atlantic Richfield", packNames: ["Atlantic Richfield"] },
  { listedName: "Brunswick", packNames: ["Brunswick"] },
  { listedName: "Eastman Kodak", packNames: ["Eastman Kodak"] },
  { listedName: "Ford", packNames: ["Ford"] },
  { listedName: "Gulf & Western", packNames: ["Gulf and Western", "Gulf & Western"] },
  { listedName: "Loews", packNames: ["Loew, Incorporated", "Loews"] },
  { listedName: "McDonald", packNames: ["McDonald", "McDonalds", "McDonald's"] },
  { listedName: "Merck", packNames: ["Merck"] },
  { listedName: "Northwest Airlines", packNames: ["Northwest Airlines"] },
  { listedName: "Pennzoil", packNames: ["Pennzoil"] },
  { listedName: "Polaroid", packNames: ["Polaroid"] },
  { listedName: "Sperry Rand", packNames: ["Sperry Rand"] },
  { listedName: "Texas Instruments", packNames: ["Texas Instruments"] },
  { listedName: "Upjohn", packNames: ["Upjohn"] },
  { listedName: "Xerox", packNames: ["Xerox"] },
];

/** The second sixteen, from the fall of 1973, complete by November 14, 1973 (the study, Section 2.2). A further eight added in November 1974 stand withheld, unnamed in every source read — no name is invented for any of them. */
export const OPTIONS_SECOND_LIST: OptionsListedName[] = [
  { listedName: "Avon", packNames: ["Avon Products", "Avon"] },
  { listedName: "Bethlehem Steel", packNames: ["Bethlehem Steel"] },
  { listedName: "Citicorp", packNames: ["Citicorp"] },
  {
    listedName: "Exxon",
    packNames: ["Exxon", "Standard Oil Company (New Jersey)"],
  },
  { listedName: "Great Western Financial", packNames: ["Great Western Financial"] },
  { listedName: "INA", packNames: ["INA"] },
  { listedName: "IBM", packNames: ["International Business Machines Corporation", "IBM"] },
  { listedName: "International Harvester", packNames: ["International Harvester"] },
  { listedName: "IT&T", packNames: ["International Telephone and Telegraph Corporation", "IT&T"] },
  { listedName: "Kerr-McGee", packNames: ["Kerr-McGee"] },
  { listedName: "Kresge", packNames: ["S. S. Kresge Company", "Kresge"] },
  { listedName: "Minnesota Mining & Manufacturing", packNames: ["Minnesota Mining and Manufacturing", "Minnesota Mining & Manufacturing"] },
  { listedName: "Monsanto", packNames: ["Monsanto"] },
  { listedName: "RCA", packNames: ["Radio Corporation of America", "RCA"] },
  { listedName: "Sears", packNames: ["Sears, Roebuck and Co.", "Sears"] },
  { listedName: "Weyerhaeuser", packNames: ["Weyerhaeuser"] },
];

/** The count of names added in November 1974 whose names stand withheld: the step and its size are documented, and no source read names the eight. */
export const OPTIONS_WITHHELD_NOVEMBER_1974_COUNT = 8;

function optionsNameKey(name: string): string {
  return name
    .toLowerCase()
    .replaceAll("&", "and")
    .replace(/[^a-z0-9 ]/g, "")
    .replace(/\s+/g, " ")
    .trim();
}

/**
 * The record-list entry a company stands under on a morning, or
 * null where the company carries no listed contracts then: the
 * desk must stand open, the company's own list group must stand
 * reached, and the company must stand tradable in the game's
 * universe on the morning — a contract stands only where its
 * underlying stands in the game universe (Decision 128).
 */
export function optionsListedNameFor(
  data: LoadedEraData,
  companyID: string,
  iso: string
): OptionsListedName | null {
  if (!optionsDeskOpen(iso) || !isTradableOn(data, companyID, iso)) {
    return null;
  }
  const key = optionsNameKey(companyNameOnDate(data, companyID, iso));
  for (const entry of OPTIONS_FIRST_LIST) {
    if (entry.packNames.some((form) => optionsNameKey(form) === key)) {
      return entry;
    }
  }
  if (iso >= OPTIONS_SECOND_LIST_FROM) {
    for (const entry of OPTIONS_SECOND_LIST) {
      if (entry.packNames.some((form) => optionsNameKey(form) === key)) {
        return entry;
      }
    }
  }
  return null;
}

/** Whether a company carries listed call contracts on a morning — the gate every options working reads. */
export function optionsCarriedOn(
  data: LoadedEraData,
  companyID: string,
  iso: string
): boolean {
  return optionsListedNameFor(data, companyID, iso) !== null;
}

/**
 * Whether any name carries listed puts on a date: on this
 * record, NONE — the pilot's twenty-five names stand withheld
 * in every source read (Decision 135, choice 3), so the put
 * gate names no company, and this function stands at the one
 * choice point the list's future evidence would land at.
 */
export function optionsPutCarriedOn(): boolean {
  return false;
}

/* ==================== THE CONTRACT CALENDAR AND THE STRIKE LADDER ==================== */

/** Whether a month is a month of the January cycle: January, April, July, October. */
export function optionsIsCycleMonth(month: number): boolean {
  return month === 1 || month === 4 || month === 7 || month === 10;
}

/**
 * The cycle a listed name stands on, as an offset from January:
 * 0 for the January cycle, 1 for the February cycle, 2 for the
 * March cycle. Before the 1978 standing every name stands on
 * the January cycle; from it, the name's cycle is read from its
 * own key — TUNING (the Era 5 study's T-3: per-class assignments
 * stand in no source read, and a deterministic reading of the
 * name is the desk's construction).
 */
export function optionsCycleOffsetFor(companyKey: string, iso: string): number {
  if (iso < OPTIONS_THREE_CYCLES_FROM) return 0;
  let hash = 0;
  for (let i = 0; i < companyKey.length; i++) {
    hash = (hash * 31 + companyKey.charCodeAt(i)) & 0x7fffffff;
  }
  return hash % 3;
}

/** Whether a month stands in the cycle of the offset. */
export function optionsIsCycleMonthFor(month: number, cycleOffset: number): boolean {
  return (month - 1) % 3 === cycleOffset;
}

/**
 * The expiration months standing open on a date for a name:
 * that name's cycle months whose last trading day has not
 * passed, three standing at a time, no series standing beyond
 * the nine-month maximum life.
 */
export function optionsExpiriesOn(
  iso: string,
  companyKey?: string
): Array<{ year: number; month: number }> {
  const offset =
    companyKey === undefined ? 0 : optionsCycleOffsetFor(companyKey, iso);
  const standing: Array<{ year: number; month: number }> = [];
  let year = yearOf(iso);
  let month = monthOf(iso);
  for (let walked = 0; walked < 16 && standing.length < 3; walked++) {
    if (optionsIsCycleMonthFor(month, offset)) {
      const lastTrading = optionsLastTradingDayIso(year, month);
      if (lastTrading >= iso) {
        const lifeDays = isoToSerial(lastTrading) - isoToSerial(iso);
        if (lifeDays <= 274) {
          standing.push({ year, month });
        }
      }
    }
    month += 1;
    if (month > 12) {
      month = 1;
      year += 1;
    }
  }
  return standing;
}

/**
 * The strike interval, in dollars, at an underlying price:
 * Commissioner Sommer's bands of November 14, 1973 — 5 points
 * below 50, 10 points from 50 to 100, 20 points above 100.
 * From the 1978 standing the middle band runs from 50 to 200.
 */
export function optionsStrikeIntervalDollars(
  spotDollars: number,
  on?: string
): number {
  if (spotDollars < 50) return 5;
  const middleTop =
    on !== undefined && on >= OPTIONS_THREE_CYCLES_FROM ? 200 : 100;
  if (spotDollars <= middleTop) return 10;
  return 20;
}

/**
 * The strike ladder for a series, in cents per share: the two
 * strikes bracketing the market at the series opening, with a
 * further strike added on a side as the standing price reaches
 * the midpoint of the next interval beyond that side (Decision
 * 128, choice 5).
 */
export function optionsStrikeLadderCents(args: {
  spotDollars: number;
  seriesOpenDollars?: number;
  on?: string;
}): number[] {
  const open = args.seriesOpenDollars ?? args.spotDollars;
  const interval = optionsStrikeIntervalDollars(open, args.on);
  let below = Math.floor(open / interval) * interval;
  if (below === open) below -= interval;
  if (below <= 0) below = interval;
  let above = below + interval;
  if (above === open) above += interval;
  while (args.spotDollars >= above + interval / 2) {
    above += interval;
  }
  while (args.spotDollars <= below - interval / 2 && below - interval > 0) {
    below -= interval;
  }
  const strikes: number[] = [];
  for (let strike = below; strike <= above; strike += interval) {
    strikes.push(strike * 100);
  }
  return strikes;
}

/* ==================== THE PREMIUM — TUNING (the study's T-1 and T-2) ==================== */

/**
 * The standard normal cumulative distribution, by the
 * Abramowitz and Stegun approximation (formula 7.1.26) — the
 * arithmetic the premium formula needs.
 */
function normalCdf(x: number): number {
  const sign = x < 0 ? -1 : 1;
  const ax = Math.abs(x) / Math.sqrt(2);
  const t = 1 / (1 + 0.3275911 * ax);
  const erf =
    1 -
    ((((1.061405429 * t - 1.453152027) * t + 1.421413741) * t -
      0.284496736) *
      t +
      0.254829592) *
      t *
      Math.exp(-ax * ax);
  return 0.5 * (1 + sign * erf);
}

/**
 * TUNING (T-1): the modeled premium of one call, in cents per
 * share, by the Black and Scholes form. No premium series for
 * any listed name stands in any source; the model and every
 * input beside the documented contract terms are TUNING,
 * never dressed as record. A contract past its last trading
 * day prices at its intrinsic value alone.
 */
export function optionsCallPremiumCentsPerShare(args: {
  spotDollars: number;
  strikeCents: number;
  on: string;
  expiryYear: number;
  expiryMonth: number;
  volatility?: number;
  riskFreeRate?: number;
}): number {
  const strikeDollars = args.strikeCents / 100;
  const lastTrading = optionsLastTradingDayIso(args.expiryYear, args.expiryMonth);
  const daysLeft = isoToSerial(lastTrading) - isoToSerial(args.on);
  const intrinsic = Math.max(0, args.spotDollars - strikeDollars);
  if (daysLeft <= 0 || args.spotDollars <= 0) {
    return Math.round(intrinsic * 100);
  }
  const volatility = args.volatility ?? OPTIONS_FALLBACK_VOLATILITY;
  const riskFreeRate = args.riskFreeRate ?? OPTIONS_RISK_FREE_RATE;
  const years = daysLeft / 365;
  const sigma = volatility <= 0 ? OPTIONS_FALLBACK_VOLATILITY : volatility;
  const sqrtYears = Math.sqrt(years);
  const d1 =
    (Math.log(args.spotDollars / strikeDollars) +
      (riskFreeRate + (sigma * sigma) / 2) * years) /
    (sigma * sqrtYears);
  const d2 = d1 - sigma * sqrtYears;
  const value =
    args.spotDollars * normalCdf(d1) -
    strikeDollars * Math.exp(-riskFreeRate * years) * normalCdf(d2);
  return Math.round(Math.max(intrinsic, value) * 100);
}

/** TUNING (T-1): the modeled premium of one put, in cents per share, by the same form in its put reading (Decision 135, choice 1). */
export function optionsPutPremiumCentsPerShare(args: {
  spotDollars: number;
  strikeCents: number;
  on: string;
  expiryYear: number;
  expiryMonth: number;
  volatility?: number;
  riskFreeRate?: number;
}): number {
  const strikeDollars = args.strikeCents / 100;
  const lastTrading = optionsLastTradingDayIso(args.expiryYear, args.expiryMonth);
  const daysLeft = isoToSerial(lastTrading) - isoToSerial(args.on);
  const intrinsic = Math.max(0, strikeDollars - args.spotDollars);
  if (daysLeft <= 0 || args.spotDollars <= 0) {
    return Math.round(intrinsic * 100);
  }
  const volatility = args.volatility ?? OPTIONS_FALLBACK_VOLATILITY;
  const riskFreeRate = args.riskFreeRate ?? OPTIONS_RISK_FREE_RATE;
  const years = daysLeft / 365;
  const sigma = volatility <= 0 ? OPTIONS_FALLBACK_VOLATILITY : volatility;
  const sqrtYears = Math.sqrt(years);
  const d1 =
    (Math.log(args.spotDollars / strikeDollars) +
      (riskFreeRate + (sigma * sigma) / 2) * years) /
    (sigma * sqrtYears);
  const d2 = d1 - sigma * sqrtYears;
  const value =
    strikeDollars * Math.exp(-riskFreeRate * years) * normalCdf(-d2) -
    args.spotDollars * normalCdf(-d1);
  return Math.round(Math.max(intrinsic, value) * 100);
}

/**
 * TUNING (T-2): the volatility read from a name's own price
 * history — the recorded points standing on or before the
 * morning priced and no further (Decision 10), the last
 * fifty-two of them, their step-to-step changes read as a year
 * of weekly steps. A history too short or too still to read
 * falls back to the labeled tuning figure, and every reading
 * is held inside the labeled floor and ceiling.
 */
export function optionsVolatilityFor(
  data: LoadedEraData,
  companyID: string,
  asOf: string
): number {
  const points = data.seriesById[companyID] ?? [];
  const closes: number[] = [];
  for (const pt of points) {
    const d = `${pt.date.year}-${String(pt.date.month).padStart(2, "0")}-${String(pt.date.day).padStart(2, "0")}`;
    if (d > asOf) break;
    const unit = pt.unit ?? segmentUnitOn(data, d);
    closes.push((pt.closeEighths * unitEighthsOfCent(unit)) / 8);
  }
  if (closes.length < OPTIONS_VOLATILITY_MINIMUM_POINTS + 1) {
    return OPTIONS_FALLBACK_VOLATILITY;
  }
  const start =
    closes.length > OPTIONS_VOLATILITY_LOOKBACK_POINTS + 1
      ? closes.length - OPTIONS_VOLATILITY_LOOKBACK_POINTS - 1
      : 0;
  const returns: number[] = [];
  for (let i = start + 1; i < closes.length; i++) {
    const before = closes[i - 1]!;
    const after = closes[i]!;
    if (before > 0 && after > 0) {
      returns.push(Math.log(after / before));
    }
  }
  if (returns.length < OPTIONS_VOLATILITY_MINIMUM_POINTS) {
    return OPTIONS_FALLBACK_VOLATILITY;
  }
  const mean = returns.reduce((sum, v) => sum + v, 0) / returns.length;
  const squares = returns.reduce((sum, v) => sum + (v - mean) * (v - mean), 0);
  const weekly = Math.sqrt(squares / (returns.length - 1));
  const annual = weekly * Math.sqrt(52);
  if (annual < OPTIONS_MINIMUM_VOLATILITY) return OPTIONS_MINIMUM_VOLATILITY;
  if (annual > OPTIONS_MAXIMUM_VOLATILITY) return OPTIONS_MAXIMUM_VOLATILITY;
  return annual;
}

/**
 * TUNING (T-3): the commission on one options trade, in cents —
 * the standing equity commission schedule read on the
 * contract's shares at the premium's price, the study carrying
 * no options-specific schedule for the era. The premium's
 * price in eighths is its per-share cents read at the era's
 * eighth (12.5 cents), rounded to the eighth, at a minimum of
 * one. From May 1, 1975 the house's negotiated rate standing
 * reads on it as on every commission the house charges
 * (Decision 133), through `houseCommissionOn`.
 */
export function optionsCommissionCents(args: {
  on: string;
  premiumCentsPerShare: number;
  contracts: number;
  ratePercent: number;
}): number {
  const eighths = Math.round(args.premiumCentsPerShare / 12.5);
  return houseCommissionOn(
    Math.max(1, eighths),
    args.contracts * OPTIONS_SHARES_PER_CONTRACT,
    "eighths",
    args.on,
    args.ratePercent
  ).cents;
}

/**
 * The writer's margin on one uncovered written contract, in
 * cents, keyed by the writing's morning (Decision 135,
 * choice 4). Before January 1, 1977 the Era 4 house rule
 * stands: 30 percent of the underlying's standing value,
 * calls only — TUNING, and not Regulation T, which does not
 * govern writing until that morning. From it the uniform
 * Regulation T formula stands for every written contract, in
 * the rule's own terms (Section 220.8(j)): 30 percent of the
 * current market value, increased by any amount the contract
 * stands in the money, reduced by the out-of-the-money
 * excess, capped at the current market value for a call or
 * the exercise price for a put, and floored at $250 a
 * contract. Covered writings post none.
 */
export function optionsWriterMarginCents(args: {
  spotCentsPerShare: number;
  strikeCents: number;
  isPut: boolean;
  on: string;
}): number {
  if (args.on < OPTIONS_UNIFORM_MARGIN_FROM) {
    return Math.floor(
      (args.spotCentsPerShare *
        OPTIONS_SHARES_PER_CONTRACT *
        OPTIONS_UNCOVERED_MARGIN_PERCENT) /
        100
    );
  }
  const marketCents = args.spotCentsPerShare * OPTIONS_SHARES_PER_CONTRACT;
  const base = Math.floor((marketCents * 30) / 100);
  const adjustmentPerShare = args.isPut
    ? args.strikeCents - args.spotCentsPerShare
    : args.spotCentsPerShare - args.strikeCents;
  let margin = base + adjustmentPerShare * OPTIONS_SHARES_PER_CONTRACT;
  const cap = args.isPut
    ? args.strikeCents * OPTIONS_SHARES_PER_CONTRACT
    : marketCents;
  if (margin > cap) margin = cap;
  if (margin < OPTIONS_UNIFORM_MARGIN_FLOOR_CENTS) {
    margin = OPTIONS_UNIFORM_MARGIN_FLOOR_CENTS;
  }
  return margin;
}

function isPutSide(side: OptionsSide): boolean {
  return side === "longPut" || side === "shortPut";
}

function isLongSide(side: OptionsSide): boolean {
  return side === "long" || side === "longPut";
}

function premiumPerShareFor(
  data: LoadedEraData,
  companyID: string,
  position: { strikeCents: number; expiryYear: number; expiryMonth: number; side: OptionsSide },
  on: string
): number | null {
  const spotCents = spotCentsPerShare(data, companyID, on);
  if (spotCents === null) return null;
  const volatility = optionsVolatilityFor(data, companyID, on);
  const args = {
    spotDollars: spotCents / 100,
    strikeCents: position.strikeCents,
    on,
    expiryYear: position.expiryYear,
    expiryMonth: position.expiryMonth,
    volatility,
  };
  return isPutSide(position.side)
    ? optionsPutPremiumCentsPerShare(args)
    : optionsCallPremiumCentsPerShare(args);
}

/* ==================== LISTED OPTIONS — THE WORKINGS (the firm's money alone, Decision 98) ==================== */

function deskGate(
  data: LoadedEraData,
  state: GameState,
  companyID: string
): string | null {
  const today = state.currentDate;
  if (!optionsDeskOpen(today)) {
    return "The Options Desk does not stand yet: the Chicago Board Options Exchange opens on April 26, 1973.";
  }
  const company = data.companiesById[companyID];
  if (!company) {
    return "That company is not in the records of this pack.";
  }
  if (!optionsCarriedOn(data, companyID, today)) {
    return `No listed contracts stand on ${companyNameOnDate(data, companyID, today)} on this morning: the Exchange lists calls on its record names only, and only where the name stands in the market of the day.`;
  }
  if (spotCentsPerShare(data, companyID, today) === null) {
    return "No price stands recorded for that company yet.";
  }
  return null;
}

function expiryGate(
  state: GameState,
  companyID: string,
  expiryYear: number,
  expiryMonth: number
): string | null {
  const today = state.currentDate;
  // The gate reads the desk's own standing series — the same
  // list the desk's face offers: the name's cycle months, three
  // standing at a time, no series past its last trading day and
  // none beyond the nine-month maximum life (bug sweep, Dec 28,
  // 2026 — the gate formerly read the cycle and the last trading
  // day alone, and took any cycle month however distant).
  const standing = optionsExpiriesOn(today, companyID);
  if (
    !standing.some((e) => e.year === expiryYear && e.month === expiryMonth)
  ) {
    return "That expiry does not stand open: the desk carries the name's own cycle alone, three series at a time, none past its last trading day and none beyond the nine-month maximum life.";
  }
  return null;
}

/** The strike gate: a dealing stands only at a strike on the ladder the desk itself draws for the name on the morning (bug sweep, Dec 28, 2026 — the door formerly took any strike a caller named). */
function strikeGate(
  state: GameState,
  spotCents: number,
  strikeCents: number
): string | null {
  const ladder = optionsStrikeLadderCents({
    spotDollars: spotCents / 100,
    on: state.currentDate,
  });
  if (!ladder.includes(strikeCents)) {
    return "That strike does not stand on the desk's ladder for the name on this morning.";
  }
  return null;
}

/** The index desk's expiry gate: a dealing stands only at an expiry the desk itself carries on the morning — the next three monthlies, and January LEAPS one to five years out from their 1993 standing alone (bug sweep, Dec 28, 2026 — the desk formerly took any expiry named, past or decades out). */
function indexExpiryGate(
  state: GameState,
  expiryYear: number,
  expiryMonth: number
): string | null {
  const standing = indexExpiriesOn(state.currentDate);
  if (
    !standing.some((e) => e.year === expiryYear && e.month === expiryMonth)
  ) {
    return "That expiry does not stand on the index desk on this morning: the desk carries the next three monthlies, and January LEAPS one to five years out from their standing in 1993 alone.";
  }
  return null;
}

function cloneOptions(state: GameState): OptionsPosition[] {
  return instrumentsOf(state).options.map((p) => ({ ...p }));
}

function cloneHoldings(
  holdings: Record<string, HoldingPosition>
): Record<string, HoldingPosition> {
  const next: Record<string, HoldingPosition> = {};
  for (const [k, v] of Object.entries(holdings)) {
    next[k] = { ...v };
  }
  return next;
}

function withInstruments(
  state: GameState,
  instruments: InstrumentsState
): GameState {
  return { ...state, instruments };
}

/**
 * Buys listed calls: the premium paid in full in cash at the
 * purchase, with the standing commission — no loan value
 * taken and none given. A purchase that matches a standing
 * held position on the same company, strike, and expiry
 * joins it.
 */
export function buyOptionCall(
  data: LoadedEraData,
  state: GameState,
  args: {
    companyID: string;
    strikeCents: number;
    expiryYear: number;
    expiryMonth: number;
    contracts: number;
  }
): InstrumentResult {
  const refusal = deskGate(data, state, args.companyID);
  if (refusal) return fail(state, refusal);
  if (!Number.isInteger(args.contracts) || args.contracts <= 0) {
    return fail(state, "A contract is bought whole or not at all.");
  }
  const expiryRefusal = expiryGate(state, args.companyID, args.expiryYear, args.expiryMonth);
  if (expiryRefusal) return fail(state, expiryRefusal);
  const today = state.currentDate;
  const spotCents = spotCentsPerShare(data, args.companyID, today)!;
  const strikeRefusal = strikeGate(state, spotCents, args.strikeCents);
  if (strikeRefusal) return fail(state, strikeRefusal);
  const perShare = optionsCallPremiumCentsPerShare({
    spotDollars: spotCents / 100,
    strikeCents: args.strikeCents,
    on: today,
    expiryYear: args.expiryYear,
    expiryMonth: args.expiryMonth,
    volatility: optionsVolatilityFor(data, args.companyID, today),
  });
  const premium = perShare * OPTIONS_SHARES_PER_CONTRACT * args.contracts;
  const commission = optionsCommissionCents({
    on: today,
    premiumCentsPerShare: perShare,
    contracts: args.contracts,
    ratePercent: state.commissionRatePercent,
  });
  if (state.cashCents < premium + commission) {
    return fail(
      state,
      "The premium is paid in full at the purchase, and the firm's cash does not cover it with the commission."
    );
  }
  const positions = cloneOptions(state);
  const standing = positions.find(
    (p) =>
      p.companyID === args.companyID &&
      p.strikeCents === args.strikeCents &&
      p.expiryYear === args.expiryYear &&
      p.expiryMonth === args.expiryMonth &&
      p.side === "long"
  );
  if (standing) {
    if (standing.contracts + args.contracts > OPTIONS_POSITION_LIMIT_CONTRACTS) {
      return fail(state, "The house limit on one position stands reached.");
    }
    standing.contracts += args.contracts;
    standing.premiumCents += premium;
  } else {
    if (args.contracts > OPTIONS_POSITION_LIMIT_CONTRACTS) {
      return fail(state, "The house limit on one position stands reached.");
    }
    positions.push({
      companyID: args.companyID,
      strikeCents: args.strikeCents,
      expiryYear: args.expiryYear,
      expiryMonth: args.expiryMonth,
      side: "long",
      contracts: args.contracts,
      premiumCents: premium,
      openedOn: today,
    });
  }
  const name = companyNameOnDate(data, args.companyID, today);
  const next: GameState = {
    ...withInstruments(state, {
      ...instrumentsOf(state),
      options: positions,
    }),
    cashCents: state.cashCents - premium - commission,
    cumulativeCommissionsPaidCents:
      state.cumulativeCommissionsPaidCents + commission,
    history: [
      firmEntry(
        today,
        "trade",
        `Bought ${args.contracts} listed call contract${args.contracts === 1 ? "" : "s"} on ${name} at the strike of ${formatMoney(args.strikeCents)} a share: the premium of ${formatMoney(premium)} paid in full, with commission of ${formatMoney(commission)}.`,
        -(premium + commission)
      ),
      ...state.history,
    ],
  };
  return {
    state: next,
    ok: true,
    message: `The firm holds ${args.contracts} contract${args.contracts === 1 ? "" : "s"}: the premium is paid in full, and the contract carries no loan value.`,
  };
}

/**
 * Writes listed calls, covered or uncovered (Decision 128,
 * choice 1 — the full era market): the premium is taken in
 * cash, less the standing commission. Against shares the firm
 * holds — 100 for each contract — the writing stands covered
 * and posts no margin. Beyond the shares, the writing stands
 * uncovered, and the margin of the era's rule is taken from
 * the firm's cash and held against the position until it
 * closes, expires, or is assigned.
 */
export function writeOptionCall(
  data: LoadedEraData,
  state: GameState,
  args: {
    companyID: string;
    strikeCents: number;
    expiryYear: number;
    expiryMonth: number;
    contracts: number;
  }
): InstrumentResult {
  const refusal = deskGate(data, state, args.companyID);
  if (refusal) return fail(state, refusal);
  if (!Number.isInteger(args.contracts) || args.contracts <= 0) {
    return fail(state, "A contract is written whole or not at all.");
  }
  const expiryRefusal = expiryGate(state, args.companyID, args.expiryYear, args.expiryMonth);
  if (expiryRefusal) return fail(state, expiryRefusal);
  const today = state.currentDate;
  const spotCents = spotCentsPerShare(data, args.companyID, today)!;
  const strikeRefusal = strikeGate(state, spotCents, args.strikeCents);
  if (strikeRefusal) return fail(state, strikeRefusal);
  // The house limit binds a writing as it binds a purchase: the
  // contracts standing in the one position — every record of the
  // same company, strike, expiry, and side together, writings
  // standing as separate records — with the new writing counted
  // in (bug sweep, Dec 28, 2026: the limit formerly read
  // purchases alone, and five hundred contracts could be written
  // in one act against a stated limit of one hundred).
  const standingShort = instrumentsOf(state).options.reduce(
    (sum, p) =>
      p.companyID === args.companyID &&
      p.strikeCents === args.strikeCents &&
      p.expiryYear === args.expiryYear &&
      p.expiryMonth === args.expiryMonth &&
      p.side === "short"
        ? sum + p.contracts
        : sum,
    0
  );
  if (standingShort + args.contracts > OPTIONS_POSITION_LIMIT_CONTRACTS) {
    return fail(state, "The house limit on one position stands reached.");
  }
  const perShare = optionsCallPremiumCentsPerShare({
    spotDollars: spotCents / 100,
    strikeCents: args.strikeCents,
    on: today,
    expiryYear: args.expiryYear,
    expiryMonth: args.expiryMonth,
    volatility: optionsVolatilityFor(data, args.companyID, today),
  });
  const premium = perShare * OPTIONS_SHARES_PER_CONTRACT * args.contracts;
  const commission = optionsCommissionCents({
    on: today,
    premiumCentsPerShare: perShare,
    contracts: args.contracts,
    ratePercent: state.commissionRatePercent,
  });
  const heldShares = state.holdings[args.companyID]?.shares ?? 0;
  let alreadyCovering = 0;
  for (const standing of instrumentsOf(state).options) {
    if (
      standing.companyID === args.companyID &&
      standing.side === "short" &&
      standing.covered
    ) {
      alreadyCovering += standing.contracts * OPTIONS_SHARES_PER_CONTRACT;
    }
  }
  const uncoveredContracts =
    args.contracts * OPTIONS_SHARES_PER_CONTRACT + alreadyCovering > heldShares
      ? Math.ceil(
          (args.contracts * OPTIONS_SHARES_PER_CONTRACT +
            alreadyCovering -
            heldShares) /
            OPTIONS_SHARES_PER_CONTRACT
        )
      : 0;
  const covered = uncoveredContracts === 0;
  const marginPerContract = optionsWriterMarginCents({
    spotCentsPerShare: spotCents,
    strikeCents: args.strikeCents,
    isPut: false,
    on: today,
  });
  const margin = marginPerContract * uncoveredContracts;
  if (state.cashCents + premium - commission - margin < 0) {
    return fail(
      state,
      "The firm's cash does not carry the margin an uncovered writing stands under."
    );
  }
  const positions = cloneOptions(state);
  positions.push({
    companyID: args.companyID,
    strikeCents: args.strikeCents,
    expiryYear: args.expiryYear,
    expiryMonth: args.expiryMonth,
    side: "short",
    contracts: args.contracts,
    premiumCents: premium,
    openedOn: today,
    covered,
    marginHeldCents: margin,
  });
  const name = companyNameOnDate(data, args.companyID, today);
  const next: GameState = {
    ...withInstruments(state, {
      ...instrumentsOf(state),
      options: positions,
    }),
    cashCents: state.cashCents + premium - commission - margin,
    cumulativeCommissionsPaidCents:
      state.cumulativeCommissionsPaidCents + commission,
    history: [
      firmEntry(
        today,
        "trade",
        covered
          ? `Wrote ${args.contracts} covered call contract${args.contracts === 1 ? "" : "s"} on ${name} at the strike of ${formatMoney(args.strikeCents)} a share: the premium of ${formatMoney(premium)} taken, less commission of ${formatMoney(commission)}, and the shares stand deliverable on assignment.`
          : `Wrote ${args.contracts} call contract${args.contracts === 1 ? "" : "s"} on ${name} at the strike of ${formatMoney(args.strikeCents)} a share, ${uncoveredContracts} of them uncovered: the premium of ${formatMoney(premium)} taken, less commission of ${formatMoney(commission)}, and margin of ${formatMoney(margin)} stands held against the writing.`,
        premium - commission - margin
      ),
      ...state.history,
    ],
  };
  return {
    state: next,
    ok: true,
    message: covered
      ? `The firm writes ${args.contracts} covered contract${args.contracts === 1 ? "" : "s"}: the premium is taken, and the shares stand deliverable on assignment.`
      : `The firm writes ${args.contracts} contract${args.contracts === 1 ? "" : "s"}, ${uncoveredContracts} of them uncovered: the premium is taken, and the margin stands held against the writing.`,
  };
}

/**
 * The desk's put gate (Decision 135, choices 1 and 3): puts
 * mirror the call desk entire from June 3, 1977 — but the put
 * list stands in record staging with its names withheld, no
 * source read naming any of the pilot's twenty-five, so on
 * this record the gate names no company and every put working
 * refuses here, in plain words, until a source names the
 * pilot names. The machinery below the gate stands built
 * entire — the premium in the put form, the uniform margin,
 * the closings, the exercise, the exception — and the
 * settlement workings read put positions standing in the book
 * exactly as they read calls.
 */
function putGate(state: GameState): string {
  if (!optionsPutsStanding(state.currentDate)) {
    return "Listed puts do not stand yet: the record brings them on June 3, 1977.";
  }
  return "No listed puts stand on any name on this morning: the record stages the put list from a pilot of twenty-five corporations, five to each of five exchanges, and names none of the twenty-five in any source the desk can read — so the put side of the desk names no company until a source names the pilot names.";
}

/** Buys listed puts: on this record the put gate refuses every purchase, the pilot's names standing withheld; the working stands built behind it in the call purchase's own form. */
export function buyOptionPut(
  data: LoadedEraData,
  state: GameState,
  args: {
    companyID: string;
    strikeCents: number;
    expiryYear: number;
    expiryMonth: number;
    contracts: number;
  }
): InstrumentResult {
  void data;
  void args;
  return fail(state, putGate(state));
}

/** Writes listed puts: the mirror of the call writing, on the uniform margin from its first morning. On this record the put gate refuses every writing, as it refuses every purchase. */
export function writeOptionPut(
  data: LoadedEraData,
  state: GameState,
  args: {
    companyID: string;
    strikeCents: number;
    expiryYear: number;
    expiryMonth: number;
    contracts: number;
  }
): InstrumentResult {
  void data;
  void args;
  return fail(state, putGate(state));
}

/**
 * Closes a standing equity options position at the modeled
 * premium of the morning: a held contract sold to close, a
 * written contract bought back — the margin held against a
 * writing returned whole at its closing.
 */
export function closeOptionPosition(
  data: LoadedEraData,
  state: GameState,
  positionIndex: number
): InstrumentResult {
  const book = instrumentsOf(state);
  const position = book.options[positionIndex];
  if (!position) return fail(state, "That position does not stand in the book.");
  const today = state.currentDate;
  const perShare = premiumPerShareFor(data, position.companyID, position, today);
  if (perShare === null) {
    return fail(state, "No price stands recorded for that company yet.");
  }
  const total = perShare * OPTIONS_SHARES_PER_CONTRACT * position.contracts;
  const commission = optionsCommissionCents({
    on: today,
    premiumCentsPerShare: perShare,
    contracts: position.contracts,
    ratePercent: state.commissionRatePercent,
  });
  const name = companyNameOnDate(data, position.companyID, today);
  const positions = cloneOptions(state);
  positions.splice(positionIndex, 1);
  if (isLongSide(position.side)) {
    const proceeds = total - commission;
    const next: GameState = {
      ...withInstruments(state, { ...book, options: positions }),
      cashCents: state.cashCents + proceeds,
      cumulativeCommissionsPaidCents:
        state.cumulativeCommissionsPaidCents + commission,
      cumulativeRealizedGainsCents:
        state.cumulativeRealizedGainsCents + (proceeds - position.premiumCents),
      history: [
        firmEntry(
          today,
          "trade",
          `Sold to close ${position.contracts} contract${position.contracts === 1 ? "" : "s"} on ${name} at the morning's premium of ${formatMoney(total)}, less commission of ${formatMoney(commission)}.`,
          proceeds
        ),
        ...state.history,
      ],
    };
    return {
      state: next,
      ok: true,
      message: "The contract is sold to close at the morning's premium.",
    };
  }
  const margin = position.marginHeldCents ?? 0;
  if (state.cashCents + margin < total + commission) {
    return fail(
      state,
      "The firm's cash, with the margin held against the writing, does not cover buying the contract back."
    );
  }
  const next: GameState = {
    ...withInstruments(state, { ...book, options: positions }),
    cashCents: state.cashCents - total - commission + margin,
    cumulativeCommissionsPaidCents:
      state.cumulativeCommissionsPaidCents + commission,
    cumulativeRealizedGainsCents:
      state.cumulativeRealizedGainsCents +
      (position.premiumCents - total - commission),
    history: [
      firmEntry(
        today,
        "trade",
        `Bought back to close ${position.contracts} written contract${position.contracts === 1 ? "" : "s"} on ${name} at the morning's premium of ${formatMoney(total)}, with commission of ${formatMoney(commission)}${margin > 0 ? `, and the margin of ${formatMoney(margin)} held against the writing is returned` : ""}.`,
        -total - commission + margin
      ),
      ...state.history,
    ],
  };
  return {
    state: next,
    ok: true,
    message:
      "The written contract is bought back to close, and the margin held against it is returned.",
  };
}

/**
 * Exercises a held contract, by the holder's act alone — the
 * only road of exercise the era knows before the exception.
 * The era form is physical settlement: on a call the firm
 * pays the strike for every share the contracts call for and
 * takes delivery, the shares entering the firm's book at the
 * strike as their cost; on a put the firm delivers the shares
 * out of its own book and receives the strike.
 */
export function exerciseOptionPosition(
  data: LoadedEraData,
  state: GameState,
  positionIndex: number
): InstrumentResult {
  const book = instrumentsOf(state);
  const position = book.options[positionIndex];
  if (!position) return fail(state, "That position does not stand in the book.");
  if (!isLongSide(position.side)) {
    return fail(
      state,
      "A written contract is not exercised by its writer: it is assigned, and assignment is the holder's act through the clearing corporation."
    );
  }
  const today = state.currentDate;
  if (today > optionsLastTradingDayIso(position.expiryYear, position.expiryMonth)) {
    return fail(
      state,
      "The contract stands past its last trading day: it can no longer be exercised."
    );
  }
  const shares = position.contracts * OPTIONS_SHARES_PER_CONTRACT;
  const strikeTotal = position.strikeCents * shares;
  const name = companyNameOnDate(data, position.companyID, today);
  const positions = cloneOptions(state);
  positions.splice(positionIndex, 1);
  const holdings = cloneHoldings(state.holdings);
  if (isPutSide(position.side)) {
    const held = holdings[position.companyID];
    if (!held || held.shares < shares) {
      return fail(
        state,
        "Exercise of a put delivers the shares out of the firm's own book, and the book does not hold them: the contract cannot be exercised from an empty hand."
      );
    }
    const basisRemoved = Math.floor(
      (held.totalCostBasisCents * shares * 2 + held.shares) / (held.shares * 2)
    );
    held.shares -= shares;
    held.totalCostBasisCents -= basisRemoved;
    if (held.shares <= 0) {
      delete holdings[position.companyID];
    }
    const next: GameState = {
      ...withInstruments(state, { ...book, options: positions }),
      cashCents: state.cashCents + strikeTotal,
      holdings,
      history: [
        firmEntry(
          today,
          "trade",
          `Exercised a put on ${name}: ${shares} shares stand delivered out of the firm's book at the strike of ${formatMoney(position.strikeCents)} a share.`,
          strikeTotal
        ),
        ...state.history,
      ],
    };
    return {
      state: next,
      ok: true,
      message: `The put is exercised: ${shares} shares stand delivered out of the firm's book at the strike.`,
    };
  }
  if (state.cashCents < strikeTotal) {
    return fail(
      state,
      "Exercise pays the strike in full for every share called for, and the firm's cash does not cover it."
    );
  }
  const existing = holdings[position.companyID] ?? {
    shares: 0,
    totalCostBasisCents: 0,
  };
  existing.shares += shares;
  existing.totalCostBasisCents += strikeTotal;
  holdings[position.companyID] = existing;
  const next: GameState = {
    ...withInstruments(state, { ...book, options: positions }),
    cashCents: state.cashCents - strikeTotal,
    holdings,
    history: [
      firmEntry(
        today,
        "trade",
        `Exercised a call on ${name}: ${shares} shares stand delivered into the firm's book at the strike of ${formatMoney(position.strikeCents)} a share.`,
        -strikeTotal
      ),
      ...state.history,
    ],
  };
  return {
    state: next,
    ok: true,
    message: `The contract is exercised: ${shares} shares stand delivered into the firm's book at the strike.`,
  };
}

/** Sets or clears the holder's contrary instruction against Exercise by Exception on a standing held position (Decision 135, choice 2). */
export function setOptionExerciseByExceptionOff(
  state: GameState,
  positionIndex: number,
  off: boolean
): InstrumentResult {
  const book = instrumentsOf(state);
  const position = book.options[positionIndex];
  if (!position) return fail(state, "That position does not stand in the book.");
  if (!isLongSide(position.side)) {
    return fail(
      state,
      "A contrary instruction stands on a held contract alone: a writing is assigned, never exercised by its holder."
    );
  }
  const positions = cloneOptions(state);
  positions[positionIndex] = {
    ...positions[positionIndex]!,
    exerciseByExceptionOff: off,
  };
  return {
    state: withInstruments(state, { ...book, options: positions }),
    ok: true,
    message: off
      ? "The contrary instruction stands on the contract: at its expiry the exception will not exercise it."
      : "The contrary instruction is cleared: at its expiry the exception reads the contract on its standing terms.",
  };
}

/** The standing mark of one equity position on a morning, in cents: a held contract at the modeled premium, a written contract at the negative of it. Null where no price stands for the underlying. */
export function optionPositionMarkCents(
  data: LoadedEraData,
  position: OptionsPosition,
  on: string
): number | null {
  const perShare = premiumPerShareFor(data, position.companyID, position, on);
  if (perShare === null) return null;
  const total = perShare * OPTIONS_SHARES_PER_CONTRACT * position.contracts;
  return isLongSide(position.side) ? total : -total;
}

/**
 * The desk's help on a morning, in the era's own form: before
 * 1975 the Era 4 sentence stands entire; from 1975 the
 * clearing corporation stands under its standing name, The
 * Options Clearing Corporation (Decision 128 — no Era 4 text
 * names it); from June 3, 1977 the put side and Exercise by
 * Exception stand stated as the record states them.
 */
export function optionsDeskHelp(iso: string): string {
  if (iso < "1975-01-01") {
    return "A listed call is a contract, and not a share: one contract gives its holder the right to buy 100 shares at the strike price, at any time up to the day the contract expires. The premium is paid in full when the firm buys, and the premium is the whole of what the firm can lose on the purchase. Every contract stands endorsed by a member firm, and the Chicago Board Options Exchange Clearing Corporation stands behind it as issuer and guarantor. Attend to the expiry: no one exercises a contract for the firm when its date passes, and a contract that stands unexercised at its expiry is finished, whether it was worth exercising or not.";
  }
  if (!optionsPutsStanding(iso)) {
    return "A listed call is a contract, and not a share: one contract gives its holder the right to buy 100 shares at the strike price, at any time up to the day the contract expires. The premium is paid in full when the firm buys, and the premium is the whole of what the firm can lose on the purchase. Every contract stands endorsed by a member firm, and The Options Clearing Corporation stands behind it as issuer and guarantor. Attend to the expiry: no one exercises a contract for the firm when its date passes, and a contract that stands unexercised at its expiry is finished, whether it was worth exercising or not.";
  }
  return "A listed option is a contract, and not a share: one contract gives its holder the right to buy 100 shares at the strike price (a call), or to sell 100 shares at the strike price (a put), at any time up to the day the contract expires. The premium is paid in full when the firm buys, and the premium is the whole of what the firm can lose on the purchase. Every contract stands endorsed by a member firm, and The Options Clearing Corporation stands behind it as issuer and guarantor. Listed puts stand in the record from June 3, 1977, staged from a pilot of twenty-five corporations whose names no source the desk can read carries — the put side of this desk names no company until a source names the pilot names. Attend to the expiry: since 1977 a contract in the money by more than the exception's threshold stands exercised at its expiry unless the contrary instruction stands on it, and a contract at or below the threshold, or out of the money, stands finished at its expiry unless the firm exercised it in time.";
}

/** The pattern day trader fence's standing on a date, in the record's words (Decision 187): record only — no desk mechanic stands on it, and Era 9 expiries stand unmoved by it. */
export function patternDayTraderFenceStanding(iso: string): string {
  if (iso >= "2026-06-04") {
    return "The intraday margin standards stand named from June 4, 2026, the pattern day trader fence of 2001 replaced in the rule's own terms, its phase-in permitted through October 20, 2027 — past the century's close.";
  }
  if (iso >= "2001-09-28") {
    return "The pattern day trader fence stands in its 2001 form: the $25,000 minimum equity standing and the four-times maintenance excess, at the margin accounts the fence names.";
  }
  return "No pattern day trader fence stands in the record at this date.";
}

/* ==================== THE TRUE INDEX SERIES (Decisions 136/137, 144) ==================== */

/** The series ids of the delivered collection, as the levels dataset names them. */
export const INDEX_SERIES_SP500 = "sp-500";
export const INDEX_SERIES_SP100 = "sp-100";
export const INDEX_SERIES_NASDAQ100 = "nasdaq-100";
export const INDEX_SERIES_DOW = "dow-jones-industrial-average";
/** A named gap in the collection: the S&P MidCap 400 carries no series, and every measure read on it stands unpriced. */
export const INDEX_SERIES_MIDCAP400_GAP = "sp-midcap-400";
/** A named gap in the collection: the NYSE Composite carries no series. */
export const INDEX_SERIES_NYSE_COMPOSITE_GAP = "nyse-composite";

/** Whether a true index series set stands loaded on the data at all: in the Invented Century none stands, and the index machinery stands announced and unpriced. */
export function trueSeriesStands(data: LoadedEraData): boolean {
  return !!data.indexSeries && Object.keys(data.indexSeries).length > 0;
}

/**
 * The level standing for the week of a date, in hundredths of a
 * point: the step dated on or before the date and no earlier
 * than six days before it. Null where the set carries no such
 * series, or the series carries no step for the week — a week
 * the series does not carry prices and settles nothing.
 */
export function indexLevelHundredthsForWeek(
  data: LoadedEraData,
  seriesID: string,
  iso: string
): number | null {
  const steps = data.indexSeries?.[seriesID];
  if (!steps || steps.length === 0) return null;
  let best: { date: string; levelHundredths: number } | null = null;
  for (const step of steps) {
    if (step.date <= iso) {
      best = step;
    } else {
      break;
    }
  }
  if (!best) return null;
  if (isoToSerial(iso) - isoToSerial(best.date) > 6) return null;
  return best.levelHundredths;
}

/** The steps of one series standing on or before a date, in date order. */
function indexStepsThrough(
  data: LoadedEraData,
  seriesID: string,
  asOf: string
): Array<{ date: string; levelHundredths: number }> {
  const steps = data.indexSeries?.[seriesID] ?? [];
  return steps.filter((s) => s.date <= asOf);
}

/** The volatility read from the measure's own history to the morning priced and no further, on the equity desk's TUNING discipline entire (Decision 144). */
export function indexVolatilityFor(
  data: LoadedEraData,
  seriesID: string,
  asOf: string
): number {
  const steps = indexStepsThrough(data, seriesID, asOf);
  if (steps.length < OPTIONS_VOLATILITY_MINIMUM_POINTS + 1) {
    return OPTIONS_FALLBACK_VOLATILITY;
  }
  const start =
    steps.length > OPTIONS_VOLATILITY_LOOKBACK_POINTS + 1
      ? steps.length - OPTIONS_VOLATILITY_LOOKBACK_POINTS - 1
      : 0;
  const returns: number[] = [];
  for (let i = start + 1; i < steps.length; i++) {
    const before = steps[i - 1]!.levelHundredths;
    const after = steps[i]!.levelHundredths;
    if (before > 0 && after > 0) {
      returns.push(Math.log(after / before));
    }
  }
  if (returns.length < OPTIONS_VOLATILITY_MINIMUM_POINTS) {
    return OPTIONS_FALLBACK_VOLATILITY;
  }
  const mean = returns.reduce((sum, v) => sum + v, 0) / returns.length;
  const squares = returns.reduce((sum, v) => sum + (v - mean) * (v - mean), 0);
  const weekly = Math.sqrt(squares / (returns.length - 1));
  const annual = weekly * Math.sqrt(52);
  if (annual < OPTIONS_MINIMUM_VOLATILITY) return OPTIONS_MINIMUM_VOLATILITY;
  if (annual > OPTIONS_MAXIMUM_VOLATILITY) return OPTIONS_MAXIMUM_VOLATILITY;
  return annual;
}

/* ==================== INDEX OPTIONS (Decision 144) ==================== */

/** The morning the index desk opens: March 11, 1983, the OEX's first morning. */
export const INDEX_OPTIONS_FROM = "1983-03-11";
/** The morning the SPX stands on the desk: July 1, 1983. */
export const SPX_FROM = "1983-07-01";
/** The morning index LEAPS stand: May 6, 1993. */
export const INDEX_LEAPS_FROM = "1993-05-06";
/** The index multiplier: one point of difference is $100 a contract. */
export const INDEX_MULTIPLIER = 100;

export interface IndexContractSpec {
  symbol: string;
  seriesID: string;
  americanExercise: boolean;
  from: string;
  name: string;
}

/** OEX: American exercise, cash settlement, P.M.-settled, from March 11, 1983 entire. */
export const OEX_SPEC: IndexContractSpec = {
  symbol: "OEX",
  seriesID: INDEX_SERIES_SP100,
  americanExercise: true,
  from: INDEX_OPTIONS_FROM,
  name: "Options on the S&P 100",
};

/** SPX: European exercise in its documented standing entire in this build, from July 1, 1983. */
export const SPX_SPEC: IndexContractSpec = {
  symbol: "SPX",
  seriesID: INDEX_SERIES_SP500,
  americanExercise: false,
  from: SPX_FROM,
  name: "Options on the S&P 500",
};

export const INDEX_CONTRACT_SPECS: IndexContractSpec[] = [OEX_SPEC, SPX_SPEC];

/** The contract standing against one symbol, or null. */
export function indexContractSpec(symbol: string): IndexContractSpec | null {
  return INDEX_CONTRACT_SPECS.find((s) => s.symbol === symbol) ?? null;
}

/** Whether the index desk stands open on a date: on or after March 11, 1983. */
export function indexOptionsDeskOpen(iso: string): boolean {
  return iso >= INDEX_OPTIONS_FROM;
}

/** Whether index LEAPS stand on a date: from May 6, 1993. */
export function indexLeapsStanding(iso: string): boolean {
  return iso >= INDEX_LEAPS_FROM;
}

/** The strike ladder bracketing a level, in hundredths of an index point: 5-point intervals, four above and four below the interval the level stands in. */
export function indexStrikeLadder(levelHundredths: number): number[] {
  const base = Math.floor(levelHundredths / 500) * 500;
  const ladder: number[] = [];
  for (let i = -4; i <= 4; i++) {
    ladder.push(base + i * 500);
  }
  return ladder;
}

/**
 * The desk's standing expiries on a date: the next three
 * monthly expiries, and — from the LEAPS standing of May 6,
 * 1993 — the January expiries one, two, three, four, and five
 * years out (Decision 144, in the sweep-fix form).
 */
export function indexExpiriesOn(
  iso: string
): Array<{ year: number; month: number }> {
  const expiries: Array<{ year: number; month: number }> = [];
  let year = yearOf(iso);
  let month = monthOf(iso);
  while (expiries.length < 3) {
    if (optionsLastTradingDayIso(year, month) > iso) {
      expiries.push({ year, month });
    }
    month += 1;
    if (month > 12) {
      month = 1;
      year += 1;
    }
  }
  if (indexLeapsStanding(iso)) {
    for (let yearsOut = 1; yearsOut <= 5; yearsOut++) {
      const january = { year: yearOf(iso) + yearsOut, month: 1 };
      if (optionsLastTradingDayIso(january.year, january.month) > iso) {
        expiries.push(january);
      }
    }
  }
  return expiries;
}

/**
 * The modeled premium of one index contract, in cents: the
 * equity desk's Black and Scholes form read on the measure —
 * the level standing as the underlying's price, the $100
 * multiplier standing where the 100-share unit stands on the
 * equity desk (Decision 144). Zero where no level stands.
 */
export function indexPremiumCentsPerContract(args: {
  data: LoadedEraData;
  spec: IndexContractSpec;
  isPut: boolean;
  strikeHundredths: number;
  on: string;
  expiryYear: number;
  expiryMonth: number;
}): number {
  const levelHundredths = indexLevelHundredthsForWeek(
    args.data,
    args.spec.seriesID,
    args.on
  );
  if (levelHundredths === null) return 0;
  const volatility = indexVolatilityFor(args.data, args.spec.seriesID, args.on);
  const bsArgs = {
    spotDollars: levelHundredths / 100,
    strikeCents: args.strikeHundredths,
    on: args.on,
    expiryYear: args.expiryYear,
    expiryMonth: args.expiryMonth,
    volatility,
  };
  const perShare = args.isPut
    ? optionsPutPremiumCentsPerShare(bsArgs)
    : optionsCallPremiumCentsPerShare(bsArgs);
  return perShare * INDEX_MULTIPLIER;
}

/** The desk's standing statement for a morning: what stands, and what does not — the century's silence stated plainly where it stands. */
export function indexDeskStandingLine(data: LoadedEraData, iso: string): string {
  if (!indexOptionsDeskOpen(iso)) {
    return "The index desk does not stand yet: options on the market itself open on March 11, 1983.";
  }
  if (!trueSeriesStands(data)) {
    return "The index desk stands announced in this century, and unpriced: no true index series stands in the Invented Century, and a contract settles against the measure or it does not stand at all.";
  }
  return "The index desk stands open: contracts on the S&P 100 from March 11, 1983, and on the S&P 500 from July 1, 1983, cash-settled against the true index series, with index LEAPS standing from 1993.";
}

function indexDeskGate(
  data: LoadedEraData,
  state: GameState,
  spec: IndexContractSpec
): string | null {
  const today = state.currentDate;
  if (!indexOptionsDeskOpen(today) || today < spec.from) {
    return `The ${spec.symbol} contract does not stand on the desk on this morning.`;
  }
  if (!trueSeriesStands(data)) {
    return "No true index series stands in this century: the desk stands announced and unpriced, and no contract opens.";
  }
  if (
    indexLevelHundredthsForWeek(data, spec.seriesID, today) === null
  ) {
    return "The measure carries no level for this week: a week the series does not carry prices nothing, and no contract opens on silence.";
  }
  return null;
}

function cloneIndexOptions(state: GameState): IndexOptionsPosition[] {
  return instrumentsOf(state).indexOptions.map((p) => ({ ...p }));
}

/** Buys index contracts at the desk (Decision 144): the premium in full at purchase, plus the desk's commission — no credit for the purchase of an option. The standing merges on its identity, as the equity desk's standings merge. */
export function buyIndexOption(
  data: LoadedEraData,
  state: GameState,
  args: {
    symbol: string;
    isPut: boolean;
    strikeHundredths: number;
    expiryYear: number;
    expiryMonth: number;
    contracts: number;
  }
): InstrumentResult {
  const spec = indexContractSpec(args.symbol);
  if (!spec) return fail(state, "That contract does not stand on the desk.");
  const refusal = indexDeskGate(data, state, spec);
  if (refusal) return fail(state, refusal);
  if (!Number.isInteger(args.contracts) || args.contracts <= 0) {
    return fail(state, "A contract count stands at one or more.");
  }
  const expiryRefusal = indexExpiryGate(state, args.expiryYear, args.expiryMonth);
  if (expiryRefusal) return fail(state, expiryRefusal);
  const today = state.currentDate;
  const premiumPerContract = indexPremiumCentsPerContract({
    data,
    spec,
    isPut: args.isPut,
    strikeHundredths: args.strikeHundredths,
    on: today,
    expiryYear: args.expiryYear,
    expiryMonth: args.expiryMonth,
  });
  const premium = premiumPerContract * args.contracts;
  const commission = optionsCommissionCents({
    on: today,
    premiumCentsPerShare: Math.floor(premiumPerContract / INDEX_MULTIPLIER),
    contracts: args.contracts,
    ratePercent: state.commissionRatePercent,
  });
  if (state.cashCents < premium + commission) {
    return fail(
      state,
      "The firm's cash does not carry the premium in full and the commission: no credit stands for the purchase of an option."
    );
  }
  const side: OptionsSide = args.isPut ? "longPut" : "long";
  const positions = cloneIndexOptions(state);
  const standing = positions.find(
    (p) =>
      p.contractSymbol === spec.symbol &&
      p.strikeHundredths === args.strikeHundredths &&
      p.expiryYear === args.expiryYear &&
      p.expiryMonth === args.expiryMonth &&
      p.side === side
  );
  if (standing) {
    standing.contracts += args.contracts;
    standing.premiumCents += premium;
  } else {
    positions.push({
      contractSymbol: spec.symbol,
      strikeHundredths: args.strikeHundredths,
      expiryYear: args.expiryYear,
      expiryMonth: args.expiryMonth,
      side,
      contracts: args.contracts,
      premiumCents: premium,
      openedOn: today,
    });
  }
  const next: GameState = {
    ...withInstruments(state, {
      ...instrumentsOf(state),
      indexOptions: positions,
    }),
    cashCents: state.cashCents - premium - commission,
    cumulativeCommissionsPaidCents:
      state.cumulativeCommissionsPaidCents + commission,
    cumulativeRealizedGainsCents:
      state.cumulativeRealizedGainsCents - commission,
    history: [
      firmEntry(
        today,
        "trade",
        `Bought ${args.contracts} ${spec.symbol} ${args.isPut ? "put" : "call"} contract${args.contracts === 1 ? "" : "s"} at the strike of ${args.strikeHundredths / 100}: the premium of ${formatMoney(premium)} stands paid in full, with commission of ${formatMoney(commission)}.`,
        -(premium + commission)
      ),
      ...state.history,
    ],
  };
  return {
    state: next,
    ok: true,
    message: `Bought ${args.contracts} ${spec.symbol} ${args.isPut ? "put" : "call"} contracts at the strike of ${args.strikeHundredths / 100}: the premium stands paid in full.`,
  };
}

/** Writes index contracts at the desk (Decision 144): the premium taken, the commission charged, and the writer formula's amount standing in cash escrow against the contract — never a holding of the underlying, which cannot be held. */
export function writeIndexOption(
  data: LoadedEraData,
  state: GameState,
  args: {
    symbol: string;
    isPut: boolean;
    strikeHundredths: number;
    expiryYear: number;
    expiryMonth: number;
    contracts: number;
  }
): InstrumentResult {
  const spec = indexContractSpec(args.symbol);
  if (!spec) return fail(state, "That contract does not stand on the desk.");
  const refusal = indexDeskGate(data, state, spec);
  if (refusal) return fail(state, refusal);
  if (!Number.isInteger(args.contracts) || args.contracts <= 0) {
    return fail(state, "A contract count stands at one or more.");
  }
  const expiryRefusal = indexExpiryGate(state, args.expiryYear, args.expiryMonth);
  if (expiryRefusal) return fail(state, expiryRefusal);
  // The house limit binds an index writing as it binds the
  // equity desk's: the contracts standing in the one position,
  // with the new writing counted in.
  const side: OptionsSide = args.isPut ? "shortPut" : "short";
  const standingShort = instrumentsOf(state).indexOptions.reduce(
    (sum, p) =>
      p.contractSymbol === spec.symbol &&
      p.strikeHundredths === args.strikeHundredths &&
      p.expiryYear === args.expiryYear &&
      p.expiryMonth === args.expiryMonth &&
      p.side === side
        ? sum + p.contracts
        : sum,
    0
  );
  if (standingShort + args.contracts > OPTIONS_POSITION_LIMIT_CONTRACTS) {
    return fail(state, "The house limit on one position stands reached.");
  }
  const today = state.currentDate;
  const levelHundredths = indexLevelHundredthsForWeek(data, spec.seriesID, today)!;
  const premiumPerContract = indexPremiumCentsPerContract({
    data,
    spec,
    isPut: args.isPut,
    strikeHundredths: args.strikeHundredths,
    on: today,
    expiryYear: args.expiryYear,
    expiryMonth: args.expiryMonth,
  });
  const premium = premiumPerContract * args.contracts;
  const commission = optionsCommissionCents({
    on: today,
    premiumCentsPerShare: Math.floor(premiumPerContract / INDEX_MULTIPLIER),
    contracts: args.contracts,
    ratePercent: state.commissionRatePercent,
  });
  const escrowPerContract = optionsWriterMarginCents({
    spotCentsPerShare: levelHundredths,
    strikeCents: args.strikeHundredths,
    isPut: args.isPut,
    on: today,
  });
  const escrow = escrowPerContract * args.contracts;
  if (state.cashCents + premium - commission - escrow < 0) {
    return fail(
      state,
      "The firm's cash does not carry the escrow a writing on a cash-settled contract stands under."
    );
  }
  const positions = cloneIndexOptions(state);
  positions.push({
    contractSymbol: spec.symbol,
    strikeHundredths: args.strikeHundredths,
    expiryYear: args.expiryYear,
    expiryMonth: args.expiryMonth,
    side,
    contracts: args.contracts,
    premiumCents: premium,
    openedOn: today,
    escrowCents: escrow,
  });
  const next: GameState = {
    ...withInstruments(state, {
      ...instrumentsOf(state),
      indexOptions: positions,
    }),
    cashCents: state.cashCents + premium - commission - escrow,
    cumulativeCommissionsPaidCents:
      state.cumulativeCommissionsPaidCents + commission,
    // A writing books nothing of its premium at the writing —
    // the position's whole result books once, at its ending, as
    // the equity desk's writings book theirs (bug sweep, Dec 28,
    // 2026: the premium stood booked here entire, and again at
    // the closing or the settlement, overstating every realized
    // figure by the premium). The opening commission books at
    // the opening, as the desk's purchases book theirs.
    cumulativeRealizedGainsCents:
      state.cumulativeRealizedGainsCents - commission,
    history: [
      firmEntry(
        today,
        "trade",
        `Wrote ${args.contracts} ${spec.symbol} ${args.isPut ? "put" : "call"} contract${args.contracts === 1 ? "" : "s"} at the strike of ${args.strikeHundredths / 100}: the premium of ${formatMoney(premium)} stands taken, less commission of ${formatMoney(commission)}, and escrow of ${formatMoney(escrow)} stands held against the writing.`,
        premium - commission - escrow
      ),
      ...state.history,
    ],
  };
  return {
    state: next,
    ok: true,
    message: `Wrote ${args.contracts} ${spec.symbol} ${args.isPut ? "put" : "call"} contracts at the strike of ${args.strikeHundredths / 100}: the premium stands taken, and the escrow stands held against the writing.`,
  };
}

/** The settlement value of one index contract at a level, in cents: the difference between the settlement value and the strike, times the $100 multiplier, on the side the contract profits from; zero where it stands out of the money. */
export function indexSettlementCents(
  position: IndexOptionsPosition,
  levelHundredths: number
): number {
  const difference = isPutSide(position.side)
    ? position.strikeHundredths - levelHundredths
    : levelHundredths - position.strikeHundredths;
  if (difference <= 0) return 0;
  return difference * INDEX_MULTIPLIER;
}

/** Exercises one held American-style index contract early (OEX entire; SPX stands European and refuses, in its documented standing): cash settlement at the current week's level, the whole standing exercised at once. */
export function exerciseIndexOption(
  data: LoadedEraData,
  state: GameState,
  positionIndex: number
): InstrumentResult {
  const book = instrumentsOf(state);
  const position = book.indexOptions[positionIndex];
  if (!position) return fail(state, "That position does not stand in the book.");
  const spec = indexContractSpec(position.contractSymbol);
  if (!spec || !isLongSide(position.side)) {
    return fail(state, "Only a held contract exercises.");
  }
  if (!spec.americanExercise) {
    return fail(
      state,
      `${spec.symbol} exercises at its expiry alone, in its documented standing: no early exercise stands on it.`
    );
  }
  const today = state.currentDate;
  const levelHundredths = indexLevelHundredthsForWeek(data, spec.seriesID, today);
  if (levelHundredths === null) {
    return fail(
      state,
      "The measure carries no level for this week: a week the series does not carry settles nothing."
    );
  }
  const settlement =
    indexSettlementCents(position, levelHundredths) * position.contracts;
  const positions = cloneIndexOptions(state);
  positions.splice(positionIndex, 1);
  if (settlement <= 0) {
    return {
      state: {
        ...withInstruments(state, { ...book, indexOptions: positions }),
        // The position ends worthless, and books its whole
        // result — the premium paid — as every ending of a held
        // index contract books it (bug sweep, Dec 28, 2026).
        cumulativeRealizedGainsCents:
          state.cumulativeRealizedGainsCents - position.premiumCents,
      },
      ok: true,
      message: `The ${spec.symbol} contract stood out of the money at its exercise and settled at nothing: the premium paid stands as the loss entire.`,
    };
  }
  const next: GameState = {
    ...withInstruments(state, { ...book, indexOptions: positions }),
    cashCents: state.cashCents + settlement,
    cumulativeRealizedGainsCents:
      state.cumulativeRealizedGainsCents + (settlement - position.premiumCents),
    history: [
      firmEntry(
        today,
        "trade",
        `Exercised the ${spec.symbol} contract: the settlement of ${formatMoney(settlement)} stands paid in cash at the week's level.`,
        settlement
      ),
      ...state.history,
    ],
  };
  return {
    state: next,
    ok: true,
    message: `Exercised the ${spec.symbol} contract: the settlement stands paid in cash at the week's level.`,
  };
}

/** Closes one standing at the index desk at its modeled premium: a held contract sold, a written contract bought back — the escrow of a writing returned at its closing. */
export function closeIndexOption(
  data: LoadedEraData,
  state: GameState,
  positionIndex: number
): InstrumentResult {
  const book = instrumentsOf(state);
  const position = book.indexOptions[positionIndex];
  if (!position) return fail(state, "That position does not stand in the book.");
  const spec = indexContractSpec(position.contractSymbol);
  const today = state.currentDate;
  if (
    !spec ||
    indexLevelHundredthsForWeek(data, spec.seriesID, today) === null
  ) {
    return fail(
      state,
      "The measure carries no level for this week: a week the series does not carry prices nothing, and the standing cannot close on silence."
    );
  }
  const premiumPerContract = indexPremiumCentsPerContract({
    data,
    spec,
    isPut: isPutSide(position.side),
    strikeHundredths: position.strikeHundredths,
    on: today,
    expiryYear: position.expiryYear,
    expiryMonth: position.expiryMonth,
  });
  const premium = premiumPerContract * position.contracts;
  const commission = optionsCommissionCents({
    on: today,
    premiumCentsPerShare: Math.floor(premiumPerContract / INDEX_MULTIPLIER),
    contracts: position.contracts,
    ratePercent: state.commissionRatePercent,
  });
  const positions = cloneIndexOptions(state);
  positions.splice(positionIndex, 1);
  if (isLongSide(position.side)) {
    const next: GameState = {
      ...withInstruments(state, { ...book, indexOptions: positions }),
      cashCents: state.cashCents + premium - commission,
      cumulativeCommissionsPaidCents:
        state.cumulativeCommissionsPaidCents + commission,
      cumulativeRealizedGainsCents:
        state.cumulativeRealizedGainsCents +
        (premium - commission - position.premiumCents),
      history: [
        firmEntry(
          today,
          "trade",
          `Sold the ${spec.symbol} standing to close: the closing premium of ${formatMoney(premium)} stands in the firm's cash, less commission of ${formatMoney(commission)}.`,
          premium - commission
        ),
        ...state.history,
      ],
    };
    return {
      state: next,
      ok: true,
      message: `Sold the ${spec.symbol} standing: the closing premium stands in the firm's cash.`,
    };
  }
  const escrow = position.escrowCents ?? 0;
  if (state.cashCents + escrow < premium + commission) {
    return fail(
      state,
      "The firm's cash, with the escrow standing against the writing, does not carry the closing premium and the commission."
    );
  }
  const next: GameState = {
    ...withInstruments(state, { ...book, indexOptions: positions }),
    cashCents: state.cashCents - premium - commission + escrow,
    cumulativeCommissionsPaidCents:
      state.cumulativeCommissionsPaidCents + commission,
    cumulativeRealizedGainsCents:
      state.cumulativeRealizedGainsCents +
      (position.premiumCents - premium - commission),
    history: [
      firmEntry(
        today,
        "trade",
        `Bought back the ${spec.symbol} writing at the closing premium of ${formatMoney(premium)}, with commission of ${formatMoney(commission)}: the escrow of ${formatMoney(escrow)} stands returned.`,
        -premium - commission + escrow
      ),
      ...state.history,
    ],
  };
  return {
    state: next,
    ok: true,
    message: `Bought back the ${spec.symbol} writing: the escrow stands returned.`,
  };
}

/** Sets or clears the holder's contrary instruction against Exercise by Exception on a standing held index position (Decision 135, choice 2). */
export function setIndexOptionExerciseByExceptionOff(
  state: GameState,
  positionIndex: number,
  off: boolean
): InstrumentResult {
  const book = instrumentsOf(state);
  const position = book.indexOptions[positionIndex];
  if (!position) return fail(state, "That position does not stand in the book.");
  if (!isLongSide(position.side)) {
    return fail(
      state,
      "A contrary instruction stands on a held contract alone: a writing is assigned, never exercised by its holder."
    );
  }
  const positions = cloneIndexOptions(state);
  positions[positionIndex] = {
    ...positions[positionIndex]!,
    exerciseByExceptionOff: off,
  };
  return {
    state: withInstruments(state, { ...book, indexOptions: positions }),
    ok: true,
    message: off
      ? "The contrary instruction stands on the contract: at its expiry the exception will not exercise it."
      : "The contrary instruction is cleared: at its expiry the exception reads the contract on its standing terms.",
  };
}

/* ==================== THE WEEKLY SETTLEMENT OF EXPIRED CONTRACTS ==================== */

export interface InstrumentsSettlement {
  cashCents: number;
  holdings: Record<string, HoldingPosition>;
  instruments: InstrumentsState;
  realizedGainsDeltaCents: number;
  entries: LedgerEntry[];
  notices: WeekNotice[];
}

function removeSharesAtAverageCost(
  holdings: Record<string, HoldingPosition>,
  companyID: string,
  shares: number
): void {
  const held = holdings[companyID];
  if (!held || shares <= 0) return;
  const removed = Math.min(shares, held.shares);
  const basisRemoved = Math.floor(
    (held.totalCostBasisCents * removed * 2 + held.shares) / (held.shares * 2)
  );
  held.shares -= removed;
  held.totalCostBasisCents -= basisRemoved;
  if (held.shares <= 0) {
    delete holdings[companyID];
  }
}

function addSharesAtCost(
  holdings: Record<string, HoldingPosition>,
  companyID: string,
  shares: number,
  totalCostCents: number
): void {
  const existing = holdings[companyID] ?? {
    shares: 0,
    totalCostBasisCents: 0,
  };
  existing.shares += shares;
  existing.totalCostBasisCents += totalCostCents;
  holdings[companyID] = existing;
}

/**
 * Settles every instruments position whose expiry has passed
 * by the morning, on the settled forms of the two desks, and
 * returns the endings in plain words for the week's notices.
 * The weekly step calls this one door after the firm book's
 * own settlements, so an expiry reads the week's settled
 * cash and holdings.
 *
 * A HELD equity contract at an Era 4 expiry is neither sold
 * nor exercised for the firm: it lapses, in the money or out —
 * no automatic exercise stands in that era — and where it
 * stood in the money the ending says so. From 1977 Exercise
 * by Exception stands in its place (Decision 135, choice 2):
 * in the money by more than the threshold, the contract
 * stands exercised at its expiry unless the holder's contrary
 * instruction stands on it; an exercise the firm cannot fund
 * or cannot deliver on lapses with the ending stating why.
 * A WRITTEN contract at its expiry settles as the era's
 * holders in fact settled the market: a covered call delivers
 * its shares against the strike; an uncovered writing in the
 * money pays the contract's intrinsic value in cash and its
 * margin returns; a written put assigned takes delivery
 * against the strike where the firm's cash with the margin
 * carries it, and settles at the intrinsic value where it
 * cannot. (The clearing corporation's allocation of
 * exercises among writers stands unfound in era sources, and
 * the desk keeps no writer identity to allocate against —
 * the reference build's labeled game construction, carried
 * here entire.)
 *
 * Index contracts settle in cash entire (Decision 144): a
 * held contract in the money by more than the exception's
 * threshold stands exercised by exception; a written contract
 * in the money pays its settlement against the escrow, the
 * remainder returned. A week the series does not carry
 * settles NOTHING: the contract closes with no settlement
 * read — the held contract's premium its loss entire, the
 * written contract's premium kept and its escrow returned,
 * the silence stated in the ending.
 */
export function settleExpiredInstruments(
  data: LoadedEraData,
  snapshot: {
    cashCents: number;
    holdings: Record<string, HoldingPosition>;
    instruments: InstrumentsState;
  },
  today: string
): InstrumentsSettlement {
  let cash = snapshot.cashCents;
  const holdings = cloneHoldings(snapshot.holdings);
  let realizedDelta = 0;
  const entries: LedgerEntry[] = [];
  const notices: WeekNotice[] = [];

  const record = (text: string, delta: number) => {
    notices.push({ date: today, kind: "event", text });
    entries.push(firmEntry(today, "trade", text, delta));
  };

  // ---- The equity desk ----
  const standingOptions: OptionsPosition[] = [];
  for (const position of snapshot.instruments.options) {
    const expiry = optionsExpiryIso(position.expiryYear, position.expiryMonth);
    if (today <= expiry) {
      standingOptions.push({ ...position });
      continue;
    }
    const lastTrading = optionsLastTradingDayIso(
      position.expiryYear,
      position.expiryMonth
    );
    const spot = spotCentsPerShare(data, position.companyID, lastTrading);
    const name = companyNameOnDate(data, position.companyID, lastTrading);
    const isPut = isPutSide(position.side);
    const inBy =
      spot === null
        ? 0
        : isPut
          ? Math.max(0, position.strikeCents - spot)
          : Math.max(0, spot - position.strikeCents);
    const shares = position.contracts * OPTIONS_SHARES_PER_CONTRACT;
    const strikeTotal = position.strikeCents * shares;
    let delta = 0;

    if (isLongSide(position.side)) {
      const exceptionStands = lastTrading >= OPTIONS_EXERCISE_BY_EXCEPTION_FROM;
      if (
        exceptionStands &&
        !position.exerciseByExceptionOff &&
        inBy > OPTIONS_EXERCISE_BY_EXCEPTION_THRESHOLD_CENTS
      ) {
        if (!isPut && cash >= strikeTotal) {
          cash -= strikeTotal;
          delta -= strikeTotal;
          addSharesAtCost(holdings, position.companyID, shares, strikeTotal);
          record(
            `A call on ${name} stood in the money at its expiry by more than the exception's threshold, and stands exercised by exception: the shares stand delivered into the firm's book at the strike.`,
            delta
          );
        } else if (
          isPut &&
          (holdings[position.companyID]?.shares ?? 0) >= shares
        ) {
          removeSharesAtAverageCost(holdings, position.companyID, shares);
          cash += strikeTotal;
          delta += strikeTotal;
          record(
            `A put on ${name} stood in the money at its expiry by more than the exception's threshold, and stands exercised by exception: the shares stand delivered out of the firm's book at the strike.`,
            delta
          );
        } else {
          realizedDelta -= position.premiumCents;
          record(
            `A ${isPut ? "put" : "call"} on ${name} stood in the money at its expiry by more than the exception's threshold, and the exception called for its exercise — but the firm could not ${isPut ? "deliver the shares out of its book" : "fund the strike"}, and the contract lapsed unexercised: the premium paid stands as the loss entire.`,
            0
          );
        }
        continue;
      }
      // A held contract that lapses books its whole result at
      // its ending, as a closing books it: the premium paid
      // stands as the loss (bug sweep, Dec 28, 2026 — a lapse
      // formerly booked nothing, so an option's realized figure
      // depended on whether it was closed on a Tuesday or lived
      // to its Saturday). An exception exercise above books
      // nothing: the contract converts to shares at the strike,
      // as the holder's own exercise converts it, and the
      // shares' own result books at their sale.
      realizedDelta -= position.premiumCents;
      if (spot !== null && inBy > 0) {
        record(
          `A ${isPut ? "put" : "call"} on ${name} stood in the money at its expiry and lapsed unexercised: ${exceptionStands && position.exerciseByExceptionOff ? "the contrary instruction standing on the contract held it back from the exception, and " : ""}no one exercises a contract for the firm, and the premium paid stands as the loss entire.`,
          0
        );
      } else {
        record(
          `A ${isPut ? "put" : "call"} on ${name} expired out of the money and lapsed: the premium paid stands as the loss entire.`,
          0
        );
      }
      continue;
    }

    const margin = position.marginHeldCents ?? 0;
    if (isPut) {
      const intrinsic = inBy * OPTIONS_SHARES_PER_CONTRACT * position.contracts;
      if (intrinsic > 0) {
        if (cash + margin >= strikeTotal) {
          cash -= strikeTotal;
          delta -= strikeTotal;
          addSharesAtCost(holdings, position.companyID, shares, strikeTotal);
          // The writing's result books at its ending: the
          // premium taken. The shares stand in the book at the
          // strike as their cost, and their own result books
          // at their sale, as every delivered share's does.
          realizedDelta += position.premiumCents;
          record(
            `A written put on ${name} stood in the money at its expiry and was assigned: the firm paid the strike and the shares stand delivered into its book, and the margin held against the writing is returned.`,
            delta
          );
        } else {
          cash -= intrinsic;
          delta -= intrinsic;
          realizedDelta += position.premiumCents - intrinsic;
          record(
            `A written put on ${name} stood in the money at its expiry and was assigned: the firm paid the contract's intrinsic value, and the margin held against the writing is returned.`,
            delta
          );
        }
      } else {
        realizedDelta += position.premiumCents;
        record(
          `A written put on ${name} expired out of the money: the premium taken stands kept, and the margin held against the writing is returned.`,
          0
        );
      }
      if (margin > 0) {
        cash += margin;
        // The margin return rides the same ledger line as the
        // settlement's own movement: restate the entry's delta.
        const last = entries[entries.length - 1]!;
        last.cashDeltaCents += margin;
      }
      continue;
    }

    const intrinsic = inBy * OPTIONS_SHARES_PER_CONTRACT * position.contracts;
    if (position.covered && intrinsic > 0 && spot !== null) {
      const heldShares = holdings[position.companyID]?.shares ?? 0;
      const delivered = Math.min(heldShares, shares);
      if (delivered > 0) {
        removeSharesAtAverageCost(holdings, position.companyID, delivered);
        cash += position.strikeCents * delivered;
        delta += position.strikeCents * delivered;
      }
      const shortfallShares = shares - delivered;
      let shortfallValue = 0;
      if (shortfallShares > 0) {
        shortfallValue = (spot - position.strikeCents) * shortfallShares;
        cash -= shortfallValue;
        delta -= shortfallValue;
      }
      // The writing's result books at its ending: the premium
      // taken, less the cash-settled shortfall — the delivered
      // shares' own result books at their sale, as every
      // delivered share's does (the cash-settled branch below
      // books premium less intrinsic entire, there being no
      // share leg to carry it).
      realizedDelta += position.premiumCents - shortfallValue;
      record(
        `A written call on ${name} stood in the money at its expiry and was assigned: the shares were delivered against the strike.`,
        delta
      );
    } else if (intrinsic > 0) {
      cash -= intrinsic;
      delta -= intrinsic;
      realizedDelta += position.premiumCents - intrinsic;
      record(
        `A written call on ${name} stood in the money at its expiry and was assigned: the firm paid the contract's intrinsic value, and the margin held against the writing is returned.`,
        delta
      );
    } else {
      realizedDelta += position.premiumCents;
      record(
        `A written call on ${name} expired out of the money: the premium taken stands kept, and the margin held against the writing is returned.`,
        0
      );
    }
    if (margin > 0) {
      cash += margin;
      const last = entries[entries.length - 1]!;
      last.cashDeltaCents += margin;
    }
  }

  // ---- The index desk ----
  const standingIndexOptions: IndexOptionsPosition[] = [];
  for (const position of snapshot.instruments.indexOptions) {
    const lastTrading = optionsLastTradingDayIso(
      position.expiryYear,
      position.expiryMonth
    );
    if (today <= lastTrading) {
      standingIndexOptions.push({ ...position });
      continue;
    }
    const spec = indexContractSpec(position.contractSymbol);
    const name = spec?.name ?? position.contractSymbol;
    const levelHundredths = spec
      ? indexLevelHundredthsForWeek(data, spec.seriesID, lastTrading)
      : null;
    let delta = 0;
    if (levelHundredths === null) {
      const escrow = position.escrowCents ?? 0;
      if (!isLongSide(position.side) && escrow > 0) {
        cash += escrow;
        delta += escrow;
      }
      // The position ends here all the same, and books its
      // whole result: the held contract's premium lost, the
      // written contract's premium kept (bug sweep, Dec 28,
      // 2026 — the silent week formerly booked nothing).
      realizedDelta += isLongSide(position.side)
        ? -position.premiumCents
        : position.premiumCents;
      record(
        `A ${isPutSide(position.side) ? "put" : "call"} on ${name} reached its expiry in a week the true series does not carry, and settled nothing: ${isLongSide(position.side) ? "the premium paid stands as the loss entire" : "the premium taken stands kept, and the escrow stands returned"}.`,
        delta
      );
      continue;
    }
    const settlementPerContract = indexSettlementCents(position, levelHundredths);
    const settlement = settlementPerContract * position.contracts;
    if (isLongSide(position.side)) {
      const exceptionStands =
        settlementPerContract >
        OPTIONS_EXERCISE_BY_EXCEPTION_THRESHOLD_CENTS * INDEX_MULTIPLIER;
      if (exceptionStands && !position.exerciseByExceptionOff) {
        cash += settlement;
        delta += settlement;
        realizedDelta += settlement - position.premiumCents;
        record(
          `A ${isPutSide(position.side) ? "put" : "call"} on ${name} stood in the money at its expiry by more than the exception's threshold, and stands exercised by exception: the settlement stands paid in cash at the series' level.`,
          delta
        );
      } else if (settlement > 0) {
        realizedDelta -= position.premiumCents;
        record(
          `A ${isPutSide(position.side) ? "put" : "call"} on ${name} stood in the money at its expiry and lapsed unexercised: ${position.exerciseByExceptionOff ? "the contrary instruction standing on the contract held it back from the exception, and " : ""}no one exercises a contract for the firm, and the premium paid stands as the loss entire.`,
          0
        );
      } else {
        realizedDelta -= position.premiumCents;
        record(
          `A ${isPutSide(position.side) ? "put" : "call"} on ${name} expired out of the money and lapsed: the premium paid stands as the loss entire.`,
          0
        );
      }
      continue;
    }
    const escrow = position.escrowCents ?? 0;
    if (settlement > 0) {
      cash -= settlement;
      delta -= settlement;
      realizedDelta += position.premiumCents - settlement;
      record(
        `A written ${isPutSide(position.side) ? "put" : "call"} on ${name} stood in the money at its expiry and was assigned: the firm paid the settlement in cash, and the escrow held against the writing is returned.`,
        delta
      );
    } else {
      realizedDelta += position.premiumCents;
      record(
        `A written ${isPutSide(position.side) ? "put" : "call"} on ${name} expired out of the money: the premium taken stands kept, and the escrow held against the writing is returned.`,
        0
      );
    }
    if (escrow > 0) {
      cash += escrow;
      const last = entries[entries.length - 1]!;
      last.cashDeltaCents += escrow;
    }
  }

  return {
    cashCents: cash,
    holdings,
    instruments: {
      ...snapshot.instruments,
      options: standingOptions,
      indexOptions: standingIndexOptions,
    },
    realizedGainsDeltaCents: realizedDelta,
    entries,
    notices,
  };
}

/* ==================== THE FIRST INDEX INVESTMENT TRUST (Decision 135, choice 7) ==================== */

/** The morning the First Index Investment Trust enters the client book: August 31, 1976. */
export const INDEX_FUND_FROM = "1976-08-31";

/** TUNING: the morning of the no-load turn — February 1, 1977, on the record's "early 1977". Placements stand open from the fund's first morning until this one; from it the desk places no more, and holdings stand directly held. */
export const INDEX_FUND_NO_LOAD_TURN = "1977-02-01";

/** TUNING (the study's T-4): the window's load, as a percent of the amount placed — five percent, standing inside the era's documented load range for broker-sold funds of the kind, no figure for this fund standing in any source read. The load is the firm's revenue in the window's era form. */
export const INDEX_FUND_LOAD_PERCENT = 5;

/** The fund's documented expense charge, in basis points a year: 0.20 percent, the prospectus figure as quoted in 1976. */
export const INDEX_FUND_EXPENSE_BASIS_POINTS = 20;

/** Whether the fund stands in the client book on a date: on or after August 31, 1976. */
export function indexFundStanding(iso: string): boolean {
  return iso >= INDEX_FUND_FROM;
}

/** Whether the placement window stands open on a date: the fund stands, and the no-load turn has not come. */
export function indexFundWindowOpen(iso: string): boolean {
  return indexFundStanding(iso) && iso < INDEX_FUND_NO_LOAD_TURN;
}

/**
 * The fund's unit value on a morning, in cents, on the
 * construction the record leaves: TUNING in its whole
 * construction (the study's T-4) — 100 cents at the fund's
 * first morning, moved by the equal-weighted movement of
 * every name the pack carries priced at both mornings, less
 * the documented expense charge pro-rated by the days run.
 * Null where no name stands priced at both mornings.
 */
export function indexFundUnitValueCents(
  data: LoadedEraData,
  on: string
): number | null {
  if (!indexFundStanding(on)) return null;
  let ratioSum = 0;
  let counted = 0;
  for (const company of data.pack.companies) {
    const first = spotCentsPerShare(data, company.id, INDEX_FUND_FROM);
    const now = spotCentsPerShare(data, company.id, on);
    if (first === null || now === null) continue;
    if (first <= 0 || now <= 0) continue;
    ratioSum += now / first;
    counted += 1;
  }
  if (counted === 0) return null;
  const movement = ratioSum / counted;
  const days = isoToSerial(on) - isoToSerial(INDEX_FUND_FROM);
  const expense =
    1 - (INDEX_FUND_EXPENSE_BASIS_POINTS / 10000) * (days / 365);
  const value = 100 * movement * (expense > 0 ? expense : 0);
  return Math.round(value);
}

/** The standing value of one account's fund holding on a morning, in cents, or null where the unit value cannot be read. */
export function indexFundHoldingValueCents(
  data: LoadedEraData,
  holding: { unitsMilli: number; costCents: number },
  on: string
): number | null {
  if (holding.unitsMilli <= 0) return 0;
  const unit = indexFundUnitValueCents(data, on);
  if (unit === null) return null;
  return Math.floor((holding.unitsMilli * unit + 500) / 1000);
}

function findClient(
  state: GameState,
  clientId: string
): { account: KeyClientBookAccount; index: number } | null {
  const index = state.clientBook.keyClients.findIndex((c) => c.id === clientId);
  if (index < 0) return null;
  return { account: state.clientBook.keyClients[index]!, index };
}

function withClientAccount(
  state: GameState,
  index: number,
  account: KeyClientBookAccount
): GameState {
  const keyClients = [...state.clientBook.keyClients];
  keyClients[index] = account;
  return { ...state, clientBook: { ...state.clientBook, keyClients } };
}

function clientNameOf(data: LoadedEraData, clientId: string): string {
  return (
    data.clientRoster.clients.find((c) => c.id === clientId)?.name ?? clientId
  );
}

/**
 * Places one client in the fund at the window (Decision 135,
 * choice 7, first season): the amount leaves the client's
 * cash — client money, moved inside the client's own account
 * (Decision 98) — the load stands taken as the firm's
 * revenue, and the net amount buys units at the morning's
 * unit value. The firm's own book never takes a position in
 * the fund: it is client-book furniture only.
 */
export function placeClientInIndexFund(
  data: LoadedEraData,
  state: GameState,
  clientId: string,
  amountCents: number
): InstrumentResult {
  const today = state.currentDate;
  if (!indexFundStanding(today)) {
    return fail(
      state,
      "The index fund does not stand yet: the First Index Investment Trust enters the book on August 31, 1976."
    );
  }
  if (!indexFundWindowOpen(today)) {
    return fail(
      state,
      "The window stands closed: since the no-load turn of early 1977 the fund is held directly, and the desk places no client in it. A holding already standing stands as it stands."
    );
  }
  const found = findClient(state, clientId);
  if (!found) return fail(state, "That client account was not found in the Client Book.");
  const { account, index } = found;
  const name = clientNameOf(data, clientId);
  if (account.closedDate !== null) {
    return fail(state, "The account stands closed.");
  }
  if (!Number.isInteger(amountCents) || amountCents <= 0) {
    return fail(state, "A placement is made in whole dollars or not at all.");
  }
  if (account.cashCents < amountCents) {
    return fail(state, "The client's cash does not cover the placement.");
  }
  const unit = indexFundUnitValueCents(data, today);
  if (unit === null || unit <= 0) {
    return fail(state, "No fund value can be read on this morning.");
  }
  const load = Math.floor((amountCents * INDEX_FUND_LOAD_PERCENT + 50) / 100);
  const net = amountCents - load;
  const unitsMilli = Math.floor((net * 1000) / unit);
  if (unitsMilli <= 0) {
    return fail(state, "The placement buys no whole thousandth of a unit.");
  }
  const standing = account.indexFund ?? { unitsMilli: 0, costCents: 0 };
  const clientEntry: LedgerEntry = {
    id: entryId("indexfund-client", today),
    date: today,
    category: "client",
    summary: `${name} was placed in the First Index Investment Trust at the window: ${formatMoney(amountCents)} placed, the load of ${formatMoney(load)} taken, and ${formatMoney(net)} buying units at ${formatMoney(unit)} the unit.`,
    cashDeltaCents: -amountCents,
  };
  const updated: KeyClientBookAccount = {
    ...account,
    cashCents: account.cashCents - amountCents,
    indexFund: {
      unitsMilli: standing.unitsMilli + unitsMilli,
      costCents: standing.costCents + amountCents,
    },
    history: [clientEntry, ...account.history],
  };
  let next = withClientAccount(state, index, updated);
  next = {
    ...next,
    cashCents: next.cashCents + load,
    history: [
      firmEntry(
        today,
        "client",
        `The window's load on ${name}'s placement in the First Index Investment Trust: ${formatMoney(load)} taken as the firm's revenue.`,
        load
      ),
      ...next.history,
    ],
  };
  return {
    state: next,
    ok: true,
    message:
      "Placed in the First Index Investment Trust: the load of the window is taken, and the holding stands in the client's account.",
  };
}

/**
 * Redeems a client's standing in the fund at the desk
 * (Gregory's ruling, Dec 28, 2026, on the bug sweep's eighth
 * finding — placements stood with no road out, in any era):
 * the open-end fund's own term, redemption on demand at the
 * standing mark. The desk that takes placements takes
 * redemptions on the same form — an amount in whole dollars,
 * in part or in whole — and the road stands open on every
 * morning the fund stands, the placement window's closing
 * notwithstanding: the window governed placings-in, never
 * holdings-out. The proceeds land in the client's own cash —
 * client money, returned inside the client's own account
 * (Decision 98) — and no firm money moves at any point: the
 * window's load was the firm's revenue at the placing, and
 * no redemption charge stands in the record, so none is
 * taken. Units retire at the morning's unit value on the
 * holding value's own rounding, and the holding's cost
 * retires in the units' proportion, settled round-half-up
 * once; a redemption of the holding's whole standing value
 * retires every unit and every cent of its cost. Where no
 * unit value can be read on the morning — the fund unpriced
 * on the standing data — the road pays nothing it cannot
 * price, and says so in the placement's own standing words.
 */
export function redeemClientFromIndexFund(
  data: LoadedEraData,
  state: GameState,
  clientId: string,
  amountCents: number
): InstrumentResult {
  const today = state.currentDate;
  if (!indexFundStanding(today)) {
    return fail(
      state,
      "The index fund does not stand yet: the First Index Investment Trust enters the book on August 31, 1976."
    );
  }
  const found = findClient(state, clientId);
  if (!found) return fail(state, "That client account was not found in the Client Book.");
  const { account, index } = found;
  const name = clientNameOf(data, clientId);
  if (account.closedDate !== null) {
    return fail(state, "The account stands closed.");
  }
  const standing = account.indexFund ?? { unitsMilli: 0, costCents: 0 };
  if (standing.unitsMilli <= 0) {
    return fail(state, "No standing in the fund stands in this account.");
  }
  if (!Number.isInteger(amountCents) || amountCents <= 0) {
    return fail(state, "A redemption is made in whole dollars or not at all.");
  }
  const unit = indexFundUnitValueCents(data, today);
  if (unit === null || unit <= 0) {
    return fail(state, "No fund value can be read on this morning.");
  }
  const standingValue = indexFundHoldingValueCents(data, standing, today);
  if (standingValue === null || standingValue <= 0) {
    return fail(state, "No fund value can be read on this morning.");
  }
  if (amountCents > standingValue) {
    return fail(
      state,
      "The holding's standing value does not cover the redemption."
    );
  }
  const whole = amountCents >= standingValue;
  const unitsRedeemed = whole
    ? standing.unitsMilli
    : Math.floor((amountCents * 1000) / unit);
  if (unitsRedeemed <= 0) {
    return fail(state, "The redemption takes no whole thousandth of a unit.");
  }
  const proceeds = Math.floor((unitsRedeemed * unit + 500) / 1000);
  if (proceeds <= 0) {
    return fail(state, "The redemption takes no whole thousandth of a unit.");
  }
  const costRetired = whole
    ? standing.costCents
    : Math.floor(
        (2 * standing.costCents * unitsRedeemed + standing.unitsMilli) /
          (2 * standing.unitsMilli)
      );
  const clientEntry: LedgerEntry = {
    id: entryId("indexfund-redeem", today),
    date: today,
    category: "client",
    summary: `${name} redeemed from the First Index Investment Trust at the desk: ${(unitsRedeemed / 1000).toFixed(3)} units at ${formatMoney(unit)} the unit, and ${formatMoney(proceeds)} returned to the account's cash.`,
    cashDeltaCents: proceeds,
  };
  const updated: KeyClientBookAccount = {
    ...account,
    cashCents: account.cashCents + proceeds,
    indexFund: {
      unitsMilli: standing.unitsMilli - unitsRedeemed,
      costCents: standing.costCents - costRetired,
    },
    history: [clientEntry, ...account.history],
  };
  return {
    state: withClientAccount(state, index, updated),
    ok: true,
    message:
      "Redeemed from the First Index Investment Trust: the money stands in the client's account.",
  };
}

/* ==================== EXCHANGE-TRADED FUNDS (Decisions 145, 155, 167, 183) ==================== */

export interface EtfRecord {
  id: string;
  symbol: string;
  name: string;
  from: string;
  seriesID?: string;
  /** The price's proportion of the measure, in thousandths. TUNING in its whole construction (the study's T-4); SPY's documented tenth stands at 100. */
  proportionMilli?: number;
  laterName?: string;
  laterNameFrom?: string;
}

/** The fund's name as it stands on a date: the later name from its morning, the standing name before it. */
export function etfNameOn(record: EtfRecord, iso: string): string {
  if (record.laterName && record.laterNameFrom && iso >= record.laterNameFrom) {
    return record.laterName;
  }
  return record.name;
}

const UNPRICED_ERA7: EtfRecord[] = [
  { id: "iwb", symbol: "IWB", name: "iShares, on the Russell 1000", from: "2000-05-15" },
  { id: "iwf", symbol: "IWF", name: "iShares, on the Russell 1000 Growth", from: "2000-05-22" },
  { id: "iwd", symbol: "IWD", name: "iShares, on the Russell 1000 Value", from: "2000-05-22" },
  { id: "iwm", symbol: "IWM", name: "iShares, on the Russell 2000", from: "2000-05-22" },
  { id: "iwv", symbol: "IWV", name: "iShares, on the Russell 3000", from: "2000-05-22" },
  { id: "ivw", symbol: "IVW", name: "iShares, on the S&P 500 Growth", from: "2000-05-22" },
  { id: "ive", symbol: "IVE", name: "iShares, on the S&P 500 Value", from: "2000-05-22" },
  { id: "ijh", symbol: "IJH", name: "iShares, on the S&P MidCap 400", from: "2000-05-22" },
  { id: "ijr", symbol: "IJR", name: "iShares, on the S&P SmallCap 600", from: "2000-05-22" },
  { id: "iyy", symbol: "IYY", name: "iShares, on the Dow Jones U.S. Index", from: "2000-06-12" },
  { id: "iwo", symbol: "IWO", name: "iShares, on the Russell 2000 Growth", from: "2000-07-24" },
  { id: "iwn", symbol: "IWN", name: "iShares, on the Russell 2000 Value", from: "2000-07-24" },
  { id: "iwz", symbol: "IWZ", name: "iShares, on the Russell 3000 Growth", from: "2000-07-24" },
  { id: "efa", symbol: "EFA", name: "iShares, on the MSCI EAFE", from: "2001-08-01" },
  { id: "shy", symbol: "SHY", name: "iShares, on the One-to-Three Year Treasury", from: "2002-07-26" },
  { id: "ief", symbol: "IEF", name: "iShares, on the Seven-to-Ten Year Treasury", from: "2002-07-26" },
  { id: "tlt", symbol: "TLT", name: "iShares, on the Twenty-Plus Year Treasury", from: "2002-07-26" },
  { id: "lqd", symbol: "LQD", name: "iShares, on the Investment Grade Corporate Bonds", from: "2002-07-26" },
  { id: "agg", symbol: "AGG", name: "iShares, on the Aggregate Bonds", from: "2003-09-01" },
  { id: "tip", symbol: "TIP", name: "iShares, on the Inflation-Protected Bonds", from: "2003-12-01" },
  { id: "hyg", symbol: "HYG", name: "iShares, on the High Yield Bonds", from: "2007-01-02" },
  { id: "mbb", symbol: "MBB", name: "iShares, on the Agency Mortgage Bonds", from: "2007-03-01" },
  { id: "mub", symbol: "MUB", name: "iShares, on the National Municipal Bonds", from: "2007-09-01" },
];

const UNPRICED_ERA8: EtfRecord[] = [
  { id: "schb", symbol: "SCHB", name: "Schwab, on the Dow Jones U.S. Broad Market", from: "2009-11-03" },
  { id: "schx", symbol: "SCHX", name: "Schwab, on the Dow Jones U.S. Large-Cap", from: "2009-11-03" },
  { id: "scha", symbol: "SCHA", name: "Schwab, on the Dow Jones U.S. Small-Cap", from: "2009-11-03" },
  { id: "schf", symbol: "SCHF", name: "Schwab, on the FTSE Developed ex-U.S.", from: "2009-11-03" },
  { id: "schg", symbol: "SCHG", name: "Schwab, on the Dow Jones U.S. Large-Cap Growth", from: "2009-12-01" },
  { id: "schv", symbol: "SCHV", name: "Schwab, on the Dow Jones U.S. Large-Cap Value", from: "2009-12-01" },
  { id: "schm", symbol: "SCHM", name: "Schwab, on the Dow Jones U.S. Mid-Cap", from: "2011-01-13" },
  { id: "schh", symbol: "SCHH", name: "Schwab, on the Dow Jones Equity All REIT", from: "2011-01-13" },
  { id: "splv", symbol: "SPLV", name: "Invesco, on the S&P 500 Low Volatility", from: "2011-05-01" },
];

/**
 * The record list entire, in its standing order: the Era 6
 * list (Decision 145), the Era 7 growth (Decision 155), and
 * the Era 8 growth (Decision 167) — the plain index growth
 * only, with the gold trust, the leveraged and inverse suite,
 * and the actively managed funds standing off the list
 * (Decision 183: the deck and the encyclopedia carry them,
 * the desk list does not). Era 9 brings no new dated records.
 * A fund with no series id stands named and dated, unpriced:
 * its measure is a named gap or not carried, and no
 * parent-series substitution is ever made.
 */
export const ETF_RECORDS: EtfRecord[] = [
  { id: "spy", symbol: "SPY", name: "SPDRs, on the S&P 500", from: "1993-01-29", seriesID: INDEX_SERIES_SP500, proportionMilli: 100 },
  { id: "mdy", symbol: "MDY", name: "SPDRs, on the S&P MidCap 400", from: "1995-05-04" },
  {
    id: "webs",
    symbol: "WEBS",
    name: "World Equity Benchmark Shares",
    from: "1996-01-02",
    laterName: "iShares MSCI Series",
    laterNameFrom: "2000-05-15",
  },
  { id: "dia", symbol: "DIA", name: "DIAMONDS, on the Dow", from: "1998-01-20", seriesID: INDEX_SERIES_DOW, proportionMilli: 100 },
  { id: "select-sector-spdrs", symbol: "Select Sector SPDRs", name: "The Select Sector SPDRs", from: "1998-12-01" },
  { id: "qqq", symbol: "QQQ", name: "The Nasdaq-100 Index Tracking Stock", from: "1999-03-10", seriesID: INDEX_SERIES_NASDAQ100, proportionMilli: 1000 },
  { id: "ivv", symbol: "IVV", name: "iShares, on the S&P 500", from: "2000-05-15", seriesID: INDEX_SERIES_SP500, proportionMilli: 100 },
  { id: "oef", symbol: "OEF", name: "iShares, on the S&P 100", from: "2000-10-23", seriesID: INDEX_SERIES_SP100, proportionMilli: 100 },
  ...UNPRICED_ERA7,
  { id: "voo", symbol: "VOO", name: "Vanguard, on the S&P 500", from: "2010-09-01", seriesID: INDEX_SERIES_SP500, proportionMilli: 100 },
  ...UNPRICED_ERA8,
];

/** The record standing against one fund id, or null. */
export function etfRecord(fundId: string): EtfRecord | null {
  return ETF_RECORDS.find((r) => r.id === fundId) ?? null;
}

/** The funds standing on the desk on a date, in the record list's order. */
export function etfRecordsStanding(iso: string): EtfRecord[] {
  return ETF_RECORDS.filter((r) => iso >= r.from);
}

/**
 * One fund's computed price for the week of a date, in cents:
 * the measure's standing level read at the fund's proportion,
 * TUNING in its whole construction (the study's T-4) — the
 * game never states a computed fund price as the exchange
 * price of that date. Null where the fund carries no measure,
 * where the century carries no series, or where the series
 * carries no level for the week: the fund stands named and
 * dated, unpriced, and nothing trades on silence. No fund
 * distribution is paid anywhere in this build — the record
 * carries none, and a build that pays one before a source
 * carries one invents it.
 */
export function etfPriceCents(
  data: LoadedEraData,
  record: EtfRecord,
  iso: string
): number | null {
  if (!trueSeriesStands(data)) return null;
  if (!record.seriesID) return null;
  const levelHundredths = indexLevelHundredthsForWeek(data, record.seriesID, iso);
  if (levelHundredths === null) return null;
  return Math.floor(
    (levelHundredths * (record.proportionMilli ?? 0)) / 1000
  );
}

/** The fund's standing statement in the desk's words: what it is, when it stands from, and whether a price stands. */
export function etfStandingLine(
  data: LoadedEraData,
  record: EtfRecord,
  iso: string
): string {
  const price = etfPriceCents(data, record, iso);
  const name = etfNameOn(record, iso);
  const year = record.from.slice(0, 4);
  if (price !== null) {
    return `${name} — trading since ${year}, priced under label from the measure it tracks.`;
  }
  if (!record.seriesID) {
    return `${name} — trading since ${year}, named and dated in the record; its measure stands a named gap, and the fund stands unpriced.`;
  }
  return `${name} — trading since ${year}, named and dated in the record; its measure does not reach this week, and the fund stands unpriced until a measure stands.`;
}

/** The commission on one fund trade, in cents: the standing commission treatment read on the trade entire, the price's cents read into the schedule's eighths at the house's own settlement rounding. */
export function etfCommissionCents(args: {
  on: string;
  priceCents: number;
  shares: number;
  ratePercent: number;
}): number {
  const priceEighths = Math.floor((args.priceCents * 8 + 50) / 100);
  return houseCommissionOn(
    priceEighths,
    args.shares,
    "eighths",
    args.on,
    args.ratePercent
  ).cents;
}

function etfGate(
  data: LoadedEraData,
  state: GameState,
  record: EtfRecord
): { price: number } | { refusal: string } {
  const today = state.currentDate;
  if (today < record.from) {
    return {
      refusal: `${record.symbol} does not stand on the desk yet: its first trading morning stands ahead.`,
    };
  }
  const price = etfPriceCents(data, record, today);
  if (price === null) {
    return {
      refusal: `${record.symbol} stands named and dated, and unpriced: no measure stands for this week, and nothing trades on silence.`,
    };
  }
  return { price };
}

/** Buys whole shares of one fund for the firm's book at the week's computed standing: the price under label, the commission under the standing treatment (Decision 145). */
export function buyEtfForFirm(
  data: LoadedEraData,
  state: GameState,
  fundId: string,
  shares: number
): InstrumentResult {
  const record = etfRecord(fundId);
  if (!record) return fail(state, "That fund does not stand on the desk's list.");
  if (!Number.isInteger(shares) || shares <= 0) {
    return fail(state, "A share count stands at one or more.");
  }
  const gate = etfGate(data, state, record);
  if ("refusal" in gate) return fail(state, gate.refusal);
  const today = state.currentDate;
  const commission = etfCommissionCents({
    on: today,
    priceCents: gate.price,
    shares,
    ratePercent: state.commissionRatePercent,
  });
  const cost = gate.price * shares + commission;
  if (state.cashCents < cost) {
    return fail(state, "The firm's cash does not carry the shares and the commission.");
  }
  const holdings = { ...instrumentsOf(state).etfHoldings };
  const standing = holdings[record.id] ?? { shares: 0, totalCostBasisCents: 0 };
  holdings[record.id] = {
    shares: standing.shares + shares,
    totalCostBasisCents: standing.totalCostBasisCents + cost,
  };
  const next: GameState = {
    ...withInstruments(state, { ...instrumentsOf(state), etfHoldings: holdings }),
    cashCents: state.cashCents - cost,
    cumulativeCommissionsPaidCents:
      state.cumulativeCommissionsPaidCents + commission,
    history: [
      firmEntry(
        today,
        "trade",
        `Bought ${shares} shares of ${record.symbol} for the firm's book at the computed standing of ${formatMoney(gate.price)} a share, with commission of ${formatMoney(commission)}.`,
        -cost
      ),
      ...state.history,
    ],
  };
  return {
    state: next,
    ok: true,
    message: `Bought ${shares} shares of ${record.symbol} for the firm's book at the computed standing, under label.`,
  };
}

/** Sells whole shares of one fund from the firm's book at the week's computed standing (Decision 145). */
export function sellEtfForFirm(
  data: LoadedEraData,
  state: GameState,
  fundId: string,
  shares: number
): InstrumentResult {
  const record = etfRecord(fundId);
  if (!record) return fail(state, "That fund does not stand on the desk's list.");
  if (!Number.isInteger(shares) || shares <= 0) {
    return fail(state, "A share count stands at one or more.");
  }
  const book = instrumentsOf(state);
  const standing = book.etfHoldings[record.id];
  if (!standing || standing.shares < shares) {
    return fail(state, "The firm's book does not hold that many shares of the fund.");
  }
  const gate = etfGate(data, state, record);
  if ("refusal" in gate) return fail(state, gate.refusal);
  const today = state.currentDate;
  const commission = etfCommissionCents({
    on: today,
    priceCents: gate.price,
    shares,
    ratePercent: state.commissionRatePercent,
  });
  const proceeds = gate.price * shares - commission;
  const basisRemoved = Math.floor(
    (standing.totalCostBasisCents * shares * 2 + standing.shares) /
      (standing.shares * 2)
  );
  const holdings = { ...book.etfHoldings };
  if (standing.shares - shares <= 0) {
    delete holdings[record.id];
  } else {
    holdings[record.id] = {
      shares: standing.shares - shares,
      totalCostBasisCents: standing.totalCostBasisCents - basisRemoved,
    };
  }
  const next: GameState = {
    ...withInstruments(state, { ...book, etfHoldings: holdings }),
    cashCents: state.cashCents + proceeds,
    cumulativeCommissionsPaidCents:
      state.cumulativeCommissionsPaidCents + commission,
    cumulativeRealizedGainsCents:
      state.cumulativeRealizedGainsCents + (proceeds - basisRemoved),
    history: [
      firmEntry(
        today,
        "trade",
        `Sold ${shares} shares of ${record.symbol} at the computed standing of ${formatMoney(gate.price)} a share, less commission of ${formatMoney(commission)}.`,
        proceeds
      ),
      ...state.history,
    ],
  };
  return {
    state: next,
    ok: true,
    message: `Sold ${shares} shares of ${record.symbol} at the computed standing, under label.`,
  };
}

/** The firm's book value of one fund standing at the week's computed price, in cents: unpriced standings carry no value. */
export function etfStandingValueCents(
  data: LoadedEraData,
  fundId: string,
  iso: string
): number {
  const record = etfRecord(fundId);
  if (!record) return 0;
  const price = etfPriceCents(data, record, iso);
  return price ?? 0;
}

/**
 * The firm's whole fund book at a morning's computed standings,
 * in cents: every fund holding at its week's price, unpriced
 * standings carrying no value. Net worth and the capital test
 * read the firm through this door (bug sweep, Dec 28, 2026 —
 * the fund book formerly stood invisible to both, so buying a
 * fund read as losing its whole cost until the morning it was
 * sold).
 */
export function getFirmEtfHoldingsValueCents(
  data: LoadedEraData,
  state: GameState,
  iso: string
): number {
  let total = 0;
  for (const [fundId, standing] of Object.entries(
    instrumentsOf(state).etfHoldings
  )) {
    if (standing.shares <= 0) continue;
    const record = etfRecord(fundId);
    if (!record) continue;
    const price = etfPriceCents(data, record, iso);
    if (price === null) continue;
    total += price * standing.shares;
  }
  return total;
}

function creditFirmClientCommission(
  state: GameState,
  account: KeyClientBookAccount,
  commissionCents: number,
  entry: LedgerEntry
): GameState {
  return {
    ...state,
    cashCents: state.cashCents + commissionCents,
    cumulativeClientCommissionsCents:
      state.cumulativeClientCommissionsCents + commissionCents,
    staffing: accrueCommissionToBroker(
      rosterOf(state),
      brokerIdOfAccount(account),
      commissionCents
    ),
    history: [entry, ...state.history],
  };
}

/** Buys whole shares of one fund for a client's account at the week's computed standing: the client's own money moves inside the client's own account (Decision 98), the commission the firm's earnings on the trade (Decision 145). */
export function buyEtfForClient(
  data: LoadedEraData,
  state: GameState,
  clientId: string,
  fundId: string,
  shares: number
): InstrumentResult {
  const record = etfRecord(fundId);
  if (!record) return fail(state, "That fund does not stand on the desk's list.");
  if (!Number.isInteger(shares) || shares <= 0) {
    return fail(state, "A share count stands at one or more.");
  }
  const found = findClient(state, clientId);
  if (!found) return fail(state, "That client account was not found in the Client Book.");
  const { account, index } = found;
  if (account.closedDate !== null) {
    return fail(state, "The account stands closed.");
  }
  const gate = etfGate(data, state, record);
  if ("refusal" in gate) return fail(state, gate.refusal);
  const today = state.currentDate;
  const commission = etfCommissionCents({
    on: today,
    priceCents: gate.price,
    shares,
    ratePercent: state.commissionRatePercent,
  });
  const cost = gate.price * shares + commission;
  if (account.cashCents < cost) {
    return fail(state, "The client's cash does not carry the shares and the commission.");
  }
  const name = clientNameOf(data, clientId);
  const etfHoldings = { ...(account.etfHoldings ?? {}) };
  const standing = etfHoldings[record.id] ?? { shares: 0, totalCostBasisCents: 0 };
  etfHoldings[record.id] = {
    shares: standing.shares + shares,
    totalCostBasisCents: standing.totalCostBasisCents + cost,
  };
  const clientEntry: LedgerEntry = {
    id: entryId("etf-client", today),
    date: today,
    category: "client",
    summary: `Bought ${shares} shares of ${record.symbol} in ${name}'s segregated account at the computed standing of ${formatMoney(gate.price)} a share (commission ${formatMoney(commission)} paid to firm).`,
    cashDeltaCents: -cost,
  };
  const updated: KeyClientBookAccount = {
    ...account,
    cashCents: account.cashCents - cost,
    etfHoldings,
    ordersExecuted: account.ordersExecuted + 1,
    commissionEarnedForFirmCents:
      account.commissionEarnedForFirmCents + commission,
    history: [clientEntry, ...account.history],
  };
  let next = withClientAccount(state, index, updated);
  next = creditFirmClientCommission(
    next,
    account,
    commission,
    firmEntry(
      today,
      "client",
      `Brokerage commission earned on ${name}'s account (Buy ${shares} ${record.symbol}): ${formatMoney(commission)}.`,
      commission
    )
  );
  return {
    state: next,
    ok: true,
    message: `Bought ${shares} shares of ${record.symbol} in the client's account at the computed standing, under label.`,
  };
}

/** Sells whole shares of one fund from a client's account at the week's computed standing (Decision 145). */
export function sellEtfForClient(
  data: LoadedEraData,
  state: GameState,
  clientId: string,
  fundId: string,
  shares: number
): InstrumentResult {
  const record = etfRecord(fundId);
  if (!record) return fail(state, "That fund does not stand on the desk's list.");
  if (!Number.isInteger(shares) || shares <= 0) {
    return fail(state, "A share count stands at one or more.");
  }
  const found = findClient(state, clientId);
  if (!found) return fail(state, "That client account was not found in the Client Book.");
  const { account, index } = found;
  if (account.closedDate !== null) {
    return fail(state, "The account stands closed.");
  }
  const standing = (account.etfHoldings ?? {})[record.id];
  if (!standing || standing.shares < shares) {
    return fail(state, "The client's account does not hold that many shares of the fund.");
  }
  const gate = etfGate(data, state, record);
  if ("refusal" in gate) return fail(state, gate.refusal);
  const today = state.currentDate;
  const commission = etfCommissionCents({
    on: today,
    priceCents: gate.price,
    shares,
    ratePercent: state.commissionRatePercent,
  });
  const proceeds = gate.price * shares - commission;
  const basisRemoved = Math.floor(
    (standing.totalCostBasisCents * shares * 2 + standing.shares) /
      (standing.shares * 2)
  );
  const name = clientNameOf(data, clientId);
  const etfHoldings = { ...(account.etfHoldings ?? {}) };
  if (standing.shares - shares <= 0) {
    delete etfHoldings[record.id];
  } else {
    etfHoldings[record.id] = {
      shares: standing.shares - shares,
      totalCostBasisCents: standing.totalCostBasisCents - basisRemoved,
    };
  }
  const clientEntry: LedgerEntry = {
    id: entryId("etf-client", today),
    date: today,
    category: "client",
    summary: `Sold ${shares} shares of ${record.symbol} in ${name}'s segregated account at the computed standing of ${formatMoney(gate.price)} a share (commission ${formatMoney(commission)} paid to firm).`,
    cashDeltaCents: proceeds,
  };
  const updated: KeyClientBookAccount = {
    ...account,
    cashCents: account.cashCents + proceeds,
    etfHoldings,
    ordersExecuted: account.ordersExecuted + 1,
    commissionEarnedForFirmCents:
      account.commissionEarnedForFirmCents + commission,
    history: [clientEntry, ...account.history],
  };
  let next = withClientAccount(state, index, updated);
  next = creditFirmClientCommission(
    next,
    account,
    commission,
    firmEntry(
      today,
      "client",
      `Brokerage commission earned on ${name}'s account (Sell ${shares} ${record.symbol}): ${formatMoney(commission)}.`,
      commission
    )
  );
  return {
    state: next,
    ok: true,
    message: `Sold ${shares} shares of ${record.symbol} in the client's account at the computed standing, under label.`,
  };
}

/* ==================== THE WIRE (Decisions 146, 156, 168, 184, 185, 189) ==================== */

/** The morning the firm's wire stands: February 1, 1996 (Decision 146) — the web form; the application form's face stands from January 1, 2009, face only. */
export const WIRE_OPENS = "1996-02-01";
/** The morning the wire's second face stands: January 1, 2009 (Decision 168). */
export const WIRE_APP_FORM_FROM = "2009-01-01";
/** The morning fractional shares stand dealt at the wire: January 29, 2020 (Decision 184). */
export const WIRE_FRACTIONAL_FROM = "2020-01-29";
/** The smallest fractional standing: a thousandth of a share (Decision 184). */
export const WIRE_FRACTIONAL_MINIMUM_MILLI_SHARES = 1;
/** The morning the overnight session stands in the wire's face at the application houses: May 1, 2023 (Decision 184, record only). */
export const WIRE_OVERNIGHT_FROM = "2023-05-01";
/** The morning the overnight session stands in the face at the field's houses: February 12, 2025 (Decision 184, record only). */
export const WIRE_OVERNIGHT_FIELD_FROM = "2025-02-12";
/** The morning settlement stands at T+1: May 28, 2024 (Decision 184, record only). */
export const WIRE_T1_FROM = "2024-05-28";

/** The technology nodes whose standing carries the wire (Decisions 189, 196, 228): the three connections stand parallel, and the wire runs over whichever one the house holds. */
export const WIRE_CONNECTION_NODE_IDS = [
  "internet-connection",
  "t1-line",
  "broadband-connection",
] as const;

/** Whether the wire stands on a date: on or after February 1, 1996. */
export function wireStanding(iso: string): boolean {
  return iso >= WIRE_OPENS;
}

/** Whether the wire's application form face stands on a date: from January 1, 2009. */
export function wireAppFormStanding(iso: string): boolean {
  return iso >= WIRE_APP_FORM_FROM;
}

/** Whether fractional shares stand dealt at the wire on a date: from January 29, 2020. */
export function wireFractionalStanding(iso: string): boolean {
  return iso >= WIRE_FRACTIONAL_FROM;
}

/** Whether the overnight session stands in the wire's face on a date (record only). */
export function wireOvernightStanding(iso: string): boolean {
  return iso >= WIRE_OVERNIGHT_FROM;
}

/** Whether settlement stands at T+1 on a date (record only). */
export function wireT1Standing(iso: string): boolean {
  return iso >= WIRE_T1_FROM;
}

/**
 * Whether a connection stands in the office for the wire to
 * run on (Decision 189): any of the tree's three parallel
 * connections — and a connection let go closes the wire's
 * running until one stands again (Decision 193).
 */
export function wireConnectionHeld(state: GameState): boolean {
  const holdings = state.techTree?.holdings ?? [];
  return holdings.some((h) =>
    (WIRE_CONNECTION_NODE_IDS as readonly string[]).includes(h.nodeId)
  );
}

/**
 * Whether one client's wire account stands open: the wire
 * stands, the connection stands, the firm's own website stands
 * (Family 9, Item 1 — Gregory's ruling, Dec 29, 2026: the
 * website is the root under the client-facing branch, and the
 * channel stands behind the firm's own presence as well as its
 * connection), and the account carries its opening morning. An
 * account opened under the old gate keeps its opening morning
 * untouched: while no website stands the channel reads closed
 * for it, by the same standing rule that closes the wire when
 * its connection goes (Decision 193), and it opens again the
 * morning a website stands — nothing stranded, no cent moved.
 */
export function wireAccountOpen(
  state: GameState,
  account: KeyClientBookAccount
): boolean {
  return (
    wireStanding(state.currentDate) &&
    wireConnectionHeld(state) &&
    websiteHeld(state) &&
    account.wireOpenedOn != null
  );
}

/**
 * Opens the wire account for one client, beside the advised
 * account: the opening morning stands on the account, and the
 * advised account stands undisplaced. A wire opened before
 * its morning does not stand, and the wire refuses before a
 * connection is taken (Decision 189) — the gate deferred by
 * Step 6 lands here, with the wire form itself.
 */
export function openWireAccount(
  data: LoadedEraData,
  state: GameState,
  clientId: string
): InstrumentResult {
  const today = state.currentDate;
  if (!wireStanding(today)) {
    return fail(state, "The firm's wire does not stand yet: the web form opens in 1996.");
  }
  if (!wireConnectionHeld(state)) {
    return fail(
      state,
      "The wire runs on the firm's connection, and no connection stands in the office: take the Internet Connection, the T1 Line, or the Broadband Connection at the Supply Catalog first."
    );
  }
  if (!websiteHeld(state)) {
    return fail(
      state,
      "The wire is the firm's own presence on the web, and no website stands for the firm: take the Firm's Own Website at the Supply Catalog first — the channel stands behind the firm's presence as well as its connection."
    );
  }
  const found = findClient(state, clientId);
  if (!found) return fail(state, "That client account was not found in the Client Book.");
  const { account, index } = found;
  if (account.closedDate !== null) {
    return fail(state, "The account stands closed.");
  }
  if (account.wireOpenedOn != null) {
    return {
      state,
      ok: true,
      message: "The wire account already stands open beside the advised account.",
    };
  }
  const name = clientNameOf(data, clientId);
  const updated: KeyClientBookAccount = { ...account, wireOpenedOn: today };
  const next = withClientAccount(state, index, updated);
  return {
    state: next,
    ok: true,
    message: `The wire account stands open for ${name}, beside the advised account: the orders there are the client's own.`,
  };
}

/**
 * The pooled book's wire share, in percent, standing on a
 * date: client-book mechanics, TUNING under label (the
 * study's T-6 and its era extensions), on the documented
 * direction — nothing before the wire opens, a first season's
 * foothold, and the share rising era by era to sixty percent
 * from 2023.
 */
export function pooledWireSharePercent(iso: string): number {
  if (!wireStanding(iso)) return 0;
  const year = yearOf(iso);
  if (year < 1997) return 5;
  if (year < 1998) return 12;
  if (year < 1999) return 20;
  if (year < 2000) return 28;
  if (year < 2003) return 30;
  if (year < 2009) return 35;
  if (year < 2013) return 40;
  if (year < 2017) return 45;
  if (year < 2020) return 50;
  if (year < 2023) return 55;
  return 60;
}

function wireChargeWords(iso: string): string {
  const charge = wireChargeCentsOn(iso);
  if (charge === null) return "no charge";
  if (charge === 0) return "nothing";
  return formatMoney(charge);
}

/**
 * The wire's standing statement for the Client Book, in the
 * book's own words, or null before the wire stands. From the
 * application form's morning the statement names the wire's
 * second face; the Era 9 clauses (Decisions 184 and 185)
 * stand only from their own dates — fractional dealing, the
 * overnight session, settlement at T+1, and beside the zero
 * the charges that stand beside it in the record.
 */
export function wireStandingLine(iso: string): string | null {
  if (!wireStanding(iso)) return null;
  const share = pooledWireSharePercent(iso);
  const faces = wireAppFormStanding(iso)
    ? "on the wire and in the application on the client's own telephone alike"
    : "there";
  let line =
    `The firm's wire stands open since 1996: clients enter their own orders ${faces} at a flat charge of ${wireChargeWords(iso)} the trade, no recommendation given inside it, and the advised desk stands undisplaced beside it. About ${share} percent of the book's trading stands on the wire.`;
  if (wireFractionalStanding(iso)) {
    line +=
      " Fractional shares stand dealt at the wire since January 2020, to a thousandth of a share, and fractions do not travel between houses.";
  }
  if (wireOvernightStanding(iso)) {
    line +=
      iso >= WIRE_OVERNIGHT_FIELD_FROM
        ? " The overnight session stands open at the field's houses as at the application houses."
        : " The overnight session stands open at the application houses.";
  }
  if (wireT1Standing(iso)) {
    line += " Settlement stands at T+1 since May 2024.";
  }
  if (iso >= "2020-01-01") {
    line +=
      " Beside the zero stand its companions in the record: a charge of 65 cents the contract on listed options; a broker-assisted trade at 25 dollars at the Schwab house and 32 dollars and 95 cents at the Fidelity house; and an automated telephone trade at 5 dollars at the Schwab house and 12 dollars and 95 cents at the Fidelity house.";
  }
  return line;
}

interface WireGate {
  account: KeyClientBookAccount;
  index: number;
  priceCents: number;
}

function wireGate(
  data: LoadedEraData,
  state: GameState,
  clientId: string,
  companyID: string
): WireGate | { refusal: string } {
  const found = findClient(state, clientId);
  if (!found) {
    return { refusal: "That client account was not found in the Client Book." };
  }
  const { account, index } = found;
  if (account.closedDate !== null) {
    return { refusal: "The account stands closed." };
  }
  if (!wireStanding(state.currentDate) || account.wireOpenedOn == null) {
    return {
      refusal:
        "No wire account stands open for this client: the wire account opens beside the advised account, and the order is the client's own to place there.",
    };
  }
  if (!wireConnectionHeld(state)) {
    return {
      refusal:
        "The wire's running stands closed: no connection stands in the office for it to run on, and a connection let go closes the wire until one stands again.",
    };
  }
  if (!websiteHeld(state)) {
    return {
      refusal:
        "The wire's running stands closed: the firm's own website does not stand, and the channel stands behind the firm's presence as well as its connection — a website let go closes the wire until one stands again.",
    };
  }
  const company = data.companiesById[companyID];
  if (!company || !isTradableOn(data, companyID, state.currentDate)) {
    return { refusal: "That issue is not listed on the board today." };
  }
  const priceCents = spotCentsPerShare(data, companyID, state.currentDate);
  if (priceCents === null) {
    return {
      refusal:
        "No price stands for the name at this step: the wire executes at the prices the packs carry, and on silence nothing executes.",
    };
  }
  return { account, index, priceCents };
}

function settleWireTrade(
  data: LoadedEraData,
  state: GameState,
  found: { account: KeyClientBookAccount; index: number },
  updated: KeyClientBookAccount,
  charge: number,
  summary: string
): GameState {
  const name = clientNameOf(data, found.account.id);
  let next = withClientAccount(state, found.index, updated);
  next = creditFirmClientCommission(
    next,
    found.account,
    charge,
    firmEntry(
      state.currentDate,
      "client",
      `Wire charge earned on ${name}'s wire account (${summary}): ${formatMoney(charge)}.`,
      charge
    )
  );
  return next;
}

/**
 * Buys shares for one client's wire account at the price
 * standing at the step: the client's own order, entered by
 * the client, executed on the standing trading rules at the
 * pack's standing price (Decision 146) — the flat charge the
 * trade's whole commission, credited to the firm as its wire
 * earnings, the client's money moving inside the client's own
 * account (Decision 98). No recommendation stands behind a
 * wire order, and no conduct of the advised desk's law moves
 * on one: the order is the client's own, and the account's
 * standing does not move.
 */
export function wireBuyShares(
  data: LoadedEraData,
  state: GameState,
  clientId: string,
  companyID: string,
  shares: number
): InstrumentResult {
  if (!Number.isInteger(shares) || shares <= 0) {
    return fail(state, "A share count stands at one or more.");
  }
  const gate = wireGate(data, state, clientId, companyID);
  if ("refusal" in gate) return fail(state, gate.refusal);
  const today = state.currentDate;
  const charge = wireChargeCentsOn(today) ?? 0;
  const value = gate.priceCents * shares;
  const cost = value + charge;
  if (gate.account.cashCents < cost) {
    return fail(state, "The client's cash does not carry the shares and the wire's flat charge.");
  }
  const holdings = cloneHoldings(gate.account.holdings);
  const standing = holdings[companyID] ?? { shares: 0, totalCostBasisCents: 0 };
  holdings[companyID] = {
    shares: standing.shares + shares,
    totalCostBasisCents: standing.totalCostBasisCents + cost,
  };
  const name = clientNameOf(data, clientId);
  const label = companyNameOnDate(data, companyID, today);
  const clientEntry: LedgerEntry = {
    id: entryId("wire-client", today),
    date: today,
    category: "client",
    summary: `Wire order, the client's own: bought ${shares} ${label} at ${formatMoney(gate.priceCents)} inside ${name}'s wire account (flat charge ${formatMoney(charge)} paid to firm).`,
    cashDeltaCents: -cost,
  };
  const updated: KeyClientBookAccount = {
    ...gate.account,
    cashCents: gate.account.cashCents - cost,
    holdings,
    ordersExecuted: gate.account.ordersExecuted + 1,
    commissionEarnedForFirmCents:
      gate.account.commissionEarnedForFirmCents + charge,
    history: [clientEntry, ...gate.account.history],
  };
  const next = settleWireTrade(
    data,
    state,
    { account: gate.account, index: gate.index },
    updated,
    charge,
    `Buy ${shares} ${label}`
  );
  return {
    state: next,
    ok: true,
    message: "The wire order stands filled at the step's price, at the flat charge.",
  };
}

/** Sells shares from one client's wire account at the price standing at the step, on the same terms entire (Decision 146). */
export function wireSellShares(
  data: LoadedEraData,
  state: GameState,
  clientId: string,
  companyID: string,
  shares: number
): InstrumentResult {
  if (!Number.isInteger(shares) || shares <= 0) {
    return fail(state, "A share count stands at one or more.");
  }
  const gate = wireGate(data, state, clientId, companyID);
  if ("refusal" in gate) return fail(state, gate.refusal);
  const standing = gate.account.holdings[companyID];
  if (!standing || standing.shares < shares) {
    return fail(state, "The account does not hold that many shares of the name.");
  }
  const today = state.currentDate;
  const charge = wireChargeCentsOn(today) ?? 0;
  const value = gate.priceCents * shares;
  const proceeds = value - charge;
  const basisRemoved = Math.floor(
    (standing.totalCostBasisCents * shares * 2 + standing.shares) /
      (standing.shares * 2)
  );
  const holdings = cloneHoldings(gate.account.holdings);
  if (standing.shares - shares <= 0) {
    delete holdings[companyID];
  } else {
    holdings[companyID] = {
      shares: standing.shares - shares,
      totalCostBasisCents: standing.totalCostBasisCents - basisRemoved,
    };
  }
  const name = clientNameOf(data, clientId);
  const label = companyNameOnDate(data, companyID, today);
  const clientEntry: LedgerEntry = {
    id: entryId("wire-client", today),
    date: today,
    category: "client",
    summary: `Wire order, the client's own: sold ${shares} ${label} at ${formatMoney(gate.priceCents)} inside ${name}'s wire account (flat charge ${formatMoney(charge)} paid to firm).`,
    cashDeltaCents: proceeds,
  };
  const updated: KeyClientBookAccount = {
    ...gate.account,
    cashCents: gate.account.cashCents + proceeds,
    holdings,
    ordersExecuted: gate.account.ordersExecuted + 1,
    commissionEarnedForFirmCents:
      gate.account.commissionEarnedForFirmCents + charge,
    history: [clientEntry, ...gate.account.history],
  };
  const next = settleWireTrade(
    data,
    state,
    { account: gate.account, index: gate.index },
    updated,
    charge,
    `Sell ${shares} ${label}`
  );
  return {
    state: next,
    ok: true,
    message: "The wire order stands filled at the step's price, at the flat charge.",
  };
}

/**
 * The value of a fractional standing, in cents: the whole
 * share's price at the step, taken in thousandths and settled
 * half-up once per order (Decision 184). The fraction is
 * priced from the whole share at the order's moment, in the
 * record's own mechanics.
 */
export function wireFractionalValueCents(
  perShareCents: number,
  milliShares: number
): number {
  return Math.floor((perShareCents * milliShares + 500) / 1000);
}

/** Buys a fractional standing for one client's wire account (Decision 184): at the wire only, from the fractional keying of January 29, 2020, the flat charge the trade's whole commission. Fractions do not travel: no transfer of a fraction stands in the game, in the houses' own terms. */
export function wireBuyFractionalShares(
  data: LoadedEraData,
  state: GameState,
  clientId: string,
  companyID: string,
  milliShares: number
): InstrumentResult {
  const gate = wireGate(data, state, clientId, companyID);
  if ("refusal" in gate) return fail(state, gate.refusal);
  if (!wireFractionalStanding(state.currentDate)) {
    return fail(
      state,
      "Fractional shares do not stand at the wire yet: the form opens in January 2020."
    );
  }
  if (
    !Number.isInteger(milliShares) ||
    milliShares < WIRE_FRACTIONAL_MINIMUM_MILLI_SHARES
  ) {
    return fail(state, "A fractional standing stands at a thousandth of a share or more.");
  }
  const today = state.currentDate;
  const charge = wireChargeCentsOn(today) ?? 0;
  const value = wireFractionalValueCents(gate.priceCents, milliShares);
  const cost = value + charge;
  if (gate.account.cashCents < cost) {
    return fail(state, "The client's cash does not carry the fraction and the wire's flat charge.");
  }
  const name = clientNameOf(data, clientId);
  const label = companyNameOnDate(data, companyID, today);
  const fractions = { ...(gate.account.wireFractionalMilliShares ?? {}) };
  fractions[companyID] = (fractions[companyID] ?? 0) + milliShares;
  const clientEntry: LedgerEntry = {
    id: entryId("wire-client", today),
    date: today,
    category: "client",
    summary: `Wire order, the client's own: bought ${milliShares / 1000} shares of ${label} as a fractional standing inside ${name}'s wire account (flat charge ${formatMoney(charge)} paid to firm).`,
    cashDeltaCents: -cost,
  };
  const updated: KeyClientBookAccount = {
    ...gate.account,
    cashCents: gate.account.cashCents - cost,
    wireFractionalMilliShares: fractions,
    ordersExecuted: gate.account.ordersExecuted + 1,
    commissionEarnedForFirmCents:
      gate.account.commissionEarnedForFirmCents + charge,
    history: [clientEntry, ...gate.account.history],
  };
  const next = settleWireTrade(
    data,
    state,
    { account: gate.account, index: gate.index },
    updated,
    charge,
    `Buy ${milliShares / 1000} ${label}`
  );
  return {
    state: next,
    ok: true,
    message: "The fractional order stands filled at the step's price, at the flat charge.",
  };
}

/** Sells a fractional standing from one client's wire account, on the same terms entire (Decision 184). */
export function wireSellFractionalShares(
  data: LoadedEraData,
  state: GameState,
  clientId: string,
  companyID: string,
  milliShares: number
): InstrumentResult {
  const gate = wireGate(data, state, clientId, companyID);
  if ("refusal" in gate) return fail(state, gate.refusal);
  const standing = (gate.account.wireFractionalMilliShares ?? {})[companyID] ?? 0;
  if (
    !Number.isInteger(milliShares) ||
    milliShares < WIRE_FRACTIONAL_MINIMUM_MILLI_SHARES ||
    standing < milliShares
  ) {
    return fail(state, "The account does not hold that fractional standing in the name.");
  }
  const today = state.currentDate;
  const charge = wireChargeCentsOn(today) ?? 0;
  const value = wireFractionalValueCents(gate.priceCents, milliShares);
  const proceeds = value - charge;
  const name = clientNameOf(data, clientId);
  const label = companyNameOnDate(data, companyID, today);
  const fractions = { ...(gate.account.wireFractionalMilliShares ?? {}) };
  if (standing - milliShares <= 0) {
    delete fractions[companyID];
  } else {
    fractions[companyID] = standing - milliShares;
  }
  const clientEntry: LedgerEntry = {
    id: entryId("wire-client", today),
    date: today,
    category: "client",
    summary: `Wire order, the client's own: sold ${milliShares / 1000} shares of ${label} as a fractional standing inside ${name}'s wire account (flat charge ${formatMoney(charge)} paid to firm).`,
    cashDeltaCents: proceeds,
  };
  const updated: KeyClientBookAccount = {
    ...gate.account,
    cashCents: gate.account.cashCents + proceeds,
    wireFractionalMilliShares: fractions,
    ordersExecuted: gate.account.ordersExecuted + 1,
    commissionEarnedForFirmCents:
      gate.account.commissionEarnedForFirmCents + charge,
    history: [clientEntry, ...gate.account.history],
  };
  const next = settleWireTrade(
    data,
    state,
    { account: gate.account, index: gate.index },
    updated,
    charge,
    `Sell ${milliShares / 1000} ${label}`
  );
  return {
    state: next,
    ok: true,
    message: "The fractional order stands filled at the step's price, at the flat charge.",
  };
}
