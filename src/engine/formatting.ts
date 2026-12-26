import type { DateObject, PriceUnit } from "./types";

const EIGHTH_GLYPHS = ["", "⅛", "¼", "⅜", "½", "⅝", "¾", "⅞"] as const;

const MONTH_NAMES = [
  "January",
  "February",
  "March",
  "April",
  "May",
  "June",
  "July",
  "August",
  "September",
  "October",
  "November",
  "December",
] as const;

const MONTH_SHORT = [
  "Jan",
  "Feb",
  "Mar",
  "Apr",
  "May",
  "Jun",
  "Jul",
  "Aug",
  "Sep",
  "Oct",
  "Nov",
  "Dec",
] as const;

const WEEKDAYS = [
  "Sunday",
  "Monday",
  "Tuesday",
  "Wednesday",
  "Thursday",
  "Friday",
  "Saturday",
] as const;

export function dateObjectToIso(d: DateObject): string {
  const y = String(d.year).padStart(4, "0");
  const m = String(d.month).padStart(2, "0");
  const day = String(d.day).padStart(2, "0");
  return `${y}-${m}-${day}`;
}

export function parseIsoDate(iso: string): DateObject {
  const parts = iso.split("-");
  return {
    year: Number(parts[0] ?? 1926),
    month: Number(parts[1] ?? 1),
    day: Number(parts[2] ?? 2),
  };
}

/** The number of days in the given month (month is 1-based). */
function daysInMonth(year: number, month: number): number {
  return new Date(Date.UTC(year, month, 0)).getUTCDate();
}

/**
 * The ISO date `months` calendar months after `iso`, with the day
 * clamped to the target month where the target month is shorter.
 * The fixture lease settlements read their anchors through this
 * one computation (Step 3 — Fixture Economics).
 */
export function addMonthsToIso(iso: string, months: number): string {
  const { year, month, day } = parseIsoDate(iso);
  const total = year * 12 + (month - 1) + months;
  const nextYear = Math.floor(total / 12);
  const nextMonth = (total % 12) + 1;
  const nextDay = Math.min(day, daysInMonth(nextYear, nextMonth));
  return dateObjectToIso({ year: nextYear, month: nextMonth, day: nextDay });
}

/**
 * The whole calendar months standing between two ISO dates: the
 * count of monthly anniversaries of `fromIso` that fall on or
 * before `toIso`. Zero where `toIso` stands before the first
 * anniversary, and never negative.
 */
export function wholeMonthsBetweenIso(fromIso: string, toIso: string): number {
  if (toIso <= fromIso) return 0;
  const from = parseIsoDate(fromIso);
  const to = parseIsoDate(toIso);
  let months = (to.year - from.year) * 12 + (to.month - from.month);
  if (months <= 0) return 0;
  if (addMonthsToIso(fromIso, months) > toIso) {
    months -= 1;
  }
  return Math.max(0, months);
}

export function getWeekdayName(iso: string): string {
  const { year, month, day } = parseIsoDate(iso);
  const utc = new Date(Date.UTC(year, month - 1, day));
  return WEEKDAYS[utc.getUTCDay()] ?? "Saturday";
}

export function formatDateLong(iso: string): string {
  const { year, month, day } = parseIsoDate(iso);
  const weekday = getWeekdayName(iso);
  const monthName = MONTH_NAMES[month - 1] ?? "January";
  return `${weekday}, ${monthName} ${day}, ${year}`;
}

export function formatDateMedium(iso: string): string {
  const { year, month, day } = parseIsoDate(iso);
  const monthName = MONTH_NAMES[month - 1] ?? "January";
  return `${monthName} ${day}, ${year}`;
}

export function formatDateShort(iso: string): string {
  const { year, month, day } = parseIsoDate(iso);
  const short = MONTH_SHORT[month - 1] ?? "Jan";
  return `${short} ${day}, ${year}`;
}

export function getCalendarParts(iso: string): {
  monthUpper: string;
  monthName: string;
  year: number;
  day: number;
  weekday: string;
} {
  const { year, month, day } = parseIsoDate(iso);
  const monthName = MONTH_NAMES[month - 1] ?? "January";
  return {
    monthUpper: monthName.toUpperCase(),
    monthName,
    year,
    day,
    weekday: getWeekdayName(iso),
  };
}

export function formatMoney(cents: number): string {
  const negative = cents < 0;
  const abs = Math.abs(Math.trunc(cents));
  const dollars = Math.floor(abs / 100);
  const rem = abs % 100;
  const grouped = dollars.toString().replace(/\B(?=(\d{3})+(?!\d))/g, ",");
  const remStr = String(rem).padStart(2, "0");
  return `${negative ? "-" : ""}$${grouped}.${remStr}`;
}

export function formatSignedMoney(cents: number): string {
  if (cents === 0) return "$0.00";
  return cents > 0 ? `+${formatMoney(cents)}` : formatMoney(cents);
}

/**
 * Formats an integer price count in the pack's declared unit.
 * In Era 1 ("eighths"), renders authentic period quotations such as 42⅜ or 86.
 */
export function formatQuotation(
  priceCount: number,
  priceUnit: PriceUnit = "eighths",
  includeDollarSign = false
): string {
  const negative = priceCount < 0;
  const abs = Math.abs(Math.trunc(priceCount));
  const sign = negative ? "-" : "";
  const prefix = includeDollarSign ? "$" : "";

  if (priceUnit === "cents") {
    const dollars = Math.floor(abs / 100);
    const cents = String(abs % 100).padStart(2, "0");
    return `${sign}${prefix}${dollars}.${cents}`;
  }

  if (priceUnit === "sixteenths") {
    const whole = Math.floor(abs / 16);
    const frac = abs % 16;
    if (frac === 0) return `${sign}${prefix}${whole}`;
    if (frac % 2 === 0) {
      return `${sign}${prefix}${whole}${EIGHTH_GLYPHS[frac / 2] ?? ""}`;
    }
    return `${sign}${prefix}${whole} ${frac}/16`;
  }

  const whole = Math.floor(abs / 8);
  const frac = abs % 8;
  const glyph = EIGHTH_GLYPHS[frac] ?? "";
  if (whole === 0 && glyph !== "") {
    return `${sign}${prefix}${glyph}`;
  }
  return `${sign}${prefix}${whole}${glyph}`;
}

/** The morning sixteenths take over the board: June 24, 1997 (the quotation-unit law of the design record, Century Ruling 5). */
export const SIXTEENTHS_START_DATE = "1997-06-24";

/** The morning cents take over the board: January 29, 2001, the decimalization morning. */
export const CENTS_START_DATE = "2001-01-29";

/**
 * The quotation unit in force on a date, by the date law alone:
 * eighths before June 24, 1997, sixteenths from that morning,
 * cents from January 29, 2001. A price's VALUE never reads this
 * law — value is carried exactly in eighths of a cent from the
 * count and the unit of the pack segment the count stands in —
 * but every DISPLAY of a price reads it: the board, the trade
 * ticket, the ticker, and the ledger all quote in the unit the
 * morning's market quoted in (Step 4 — Era Progression).
 */
export function unitInForceOn(isoDate: string): PriceUnit {
  if (isoDate < SIXTEENTHS_START_DATE) return "eighths";
  if (isoDate < CENTS_START_DATE) return "sixteenths";
  return "cents";
}

/** One unit of each quotation form, in eighths of a cent: the exact common measure every conversion runs through. */
function unitEighthsOfCentValue(priceUnit: PriceUnit): number {
  switch (priceUnit) {
    case "eighths":
      return 100;
    case "sixteenths":
      return 50;
    case "cents":
      return 8;
  }
}

/**
 * Formats a price count for display on a given morning: the count
 * is converted from the unit it stands denominated in to the unit
 * in force on the date, exactly, through eighths of a cent. Every
 * conversion the century's packs require is whole in the display
 * unit but one: an odd sixteenth read after decimalization, whose
 * exact value carries a quarter cent (238 5/16 reads $238.3125).
 * That value renders in exact decimal form rather than rounding a
 * figure the record carries whole — the trial packs denominate
 * their Era 7 counts in sixteenths across the 2001 line, where the
 * verified packs of line 0.20.x split at the switch and never
 * produce the case (Step 4 — Era Progression, judgment call).
 */
export function formatQuotationOnDate(
  priceCount: number,
  countUnit: PriceUnit,
  isoDate: string,
  includeDollarSign = false
): string {
  const displayUnit = unitInForceOn(isoDate);
  if (displayUnit === countUnit) {
    return formatQuotation(priceCount, countUnit, includeDollarSign);
  }
  const valueEoc = priceCount * unitEighthsOfCentValue(countUnit);
  const displayDivisor = unitEighthsOfCentValue(displayUnit);
  if (valueEoc % displayDivisor === 0) {
    return formatQuotation(
      valueEoc / displayDivisor,
      displayUnit,
      includeDollarSign
    );
  }
  // The one inexact case: an odd sixteenth after decimalization.
  // The value in cents is exact at two decimal places (a sixteenth
  // is 6.25 cents), so the full decimal rendering loses nothing:
  // 3813 sixteenths reads $238.3125, never a rounded $238.31.
  const centsValue = valueEoc / 8;
  const negative = centsValue < 0;
  const abs = Math.abs(centsValue);
  const dollars = Math.floor(abs / 100);
  const fracDollars = (abs - dollars * 100) / 100;
  const fracStr = fracDollars
    .toFixed(4)
    .slice(2)
    .replace(/0+$/, "");
  return `${negative ? "-" : ""}${includeDollarSign ? "$" : ""}${dollars}.${fracStr}`;
}

/**
 * Converts a price count from one quotation unit to another
 * through eighths of a cent. The result is whole for every
 * conversion the packs require except reading a sixteenth in
 * cents (6.25 cents); callers that need a whole count round at
 * their own door and say so.
 */
export function convertCountToUnit(
  priceCount: number,
  fromUnit: PriceUnit,
  toUnit: PriceUnit
): number {
  if (fromUnit === toUnit) return priceCount;
  return (
    (priceCount * unitEighthsOfCentValue(fromUnit)) /
    unitEighthsOfCentValue(toUnit)
  );
}

/** The signed change of a count, rendered under the unit in force on the given morning. */
export function formatSignedQuotationChangeOnDate(
  deltaCount: number,
  countUnit: PriceUnit,
  isoDate: string
): { symbol: string; text: string; direction: "up" | "down" | "flat" } {
  if (deltaCount === 0) {
    return { symbol: "—", text: "Unchanged", direction: "flat" };
  }
  if (deltaCount > 0) {
    return {
      symbol: "▲",
      text: `+${formatQuotationOnDate(deltaCount, countUnit, isoDate, false)}`,
      direction: "up",
    };
  }
  return {
    symbol: "▼",
    text: formatQuotationOnDate(deltaCount, countUnit, isoDate, false),
    direction: "down",
  };
}

export function formatSignedQuotationChange(
  deltaCount: number,
  priceUnit: PriceUnit = "eighths"
): { symbol: string; text: string; direction: "up" | "down" | "flat" } {
  if (deltaCount === 0) {
    return { symbol: "—", text: "Unchanged", direction: "flat" };
  }
  if (deltaCount > 0) {
    return {
      symbol: "▲",
      text: `+${formatQuotation(deltaCount, priceUnit, false)}`,
      direction: "up",
    };
  }
  return {
    symbol: "▼",
    text: formatQuotation(deltaCount, priceUnit, false),
    direction: "down",
  };
}

export function formatPercent(numerator: number, denominator: number): string {
  if (denominator === 0) return "0.0%";
  const pct = (numerator / denominator) * 100;
  const sign = pct > 0 ? "+" : "";
  return `${sign}${pct.toFixed(1)}%`;
}
