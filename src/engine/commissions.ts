import type { PriceUnit } from "./types";

/**
 * The commission law of the century (Step 4 — Era Progression;
 * Decisions 92, 133, 146, 156, and 168).
 *
 * Until May 1, 1975 the firm charges the Exchange's actual
 * published minimum commission schedule, in the dated revisions
 * the record carries — Jones (2002), Appendix A, as transcribed
 * in the reference build's engine (orders.dart) on December 8,
 * 2026, and ported here entire: every revision from the pre-war
 * form of 1902 through the last fixed minimums of November 19,
 * 1974, computed in exact rational arithmetic with the cap and
 * the uplifts applied and one round-half-up to the cent per
 * order. This module replaces the Era 1 build's per-share
 * simplification of the 1924 revision (which the adaptation
 * intake read as conforming bracket-for-bracket for round lots):
 * the researched schedule is the record, and it governs every
 * era alike. One consequence is named plainly: the 1924 revision
 * carries no per-order minimum — minima stand inside the bands
 * only from 1959 — so the $1.00 minimum the demo charged on
 * small orders is removed entire.
 *
 * From May 1, 1975, fixed minimums end under SEC Rule 19b-3 and
 * rates are negotiated (Decision 92). The November 19, 1974 form
 * stands as the firm's rate card — the reference card the era's
 * own participants priced from — and the house charges its
 * negotiated standing against it (Decision 133): a percent of
 * the card's figure, settled round-half-up to the cent, standing
 * at 100 (the card itself) until a desk surface moves it, inside
 * the documented range whose ends are TUNING under that ruling:
 * the floor at 40, the discount floor's shallow end, and the
 * ceiling at 120, about a fifth above the schedule on small
 * orders.
 *
 * The wire channel's own charge stands on its own keyings
 * (Decisions 146, 156, and 168) at the foot of this file, ready
 * for the wire form itself in Step 10: the charge is not the
 * advised desk's commission, and the two never mix.
 *
 * All price inputs arrive as a count in a stated quotation unit
 * and are carried through eighths of a cent, so a price in any
 * era's unit reads the same schedule: the schedule's bands are
 * stated in eighths of a dollar, and the conversion is exact —
 * the percent term runs on the price in eighths of a cent, which
 * is the band's own arithmetic scaled by one hundred, with no
 * rounding anywhere inside the computation.
 */

export interface CommissionBand {
  /** The highest price the band covers, in eighths of a dollar. Null: the band runs to any price. */
  maxPriceEighths: number | null;
  /** The band's fixed charge per 100 shares, in cents. */
  fixedCents: number;
  /** The band's percent of the amount for 100 shares, in basis points. */
  percentBasisPoints: number;
  /** Where the band rounds its per-100 figure down, the step in cents. Zero: no rounding. */
  roundingDownCents?: number;
  /** The band's minimum per-100 charge, in cents, where it states one. */
  minimumCents?: number;
  /** The band's maximum per-100 charge, in cents, where it states one. */
  maximumCents?: number;
}

export interface CommissionMoneyBand {
  /** The highest amount the band covers, in cents. Null: the band runs to any amount. */
  maxAmountCents: number | null;
  /** The band's fixed charge for the order, in cents. */
  fixedCents: number;
  /** The band's percent of the amount traded, in basis points. */
  percentBasisPoints: number;
}

export interface CommissionRevision {
  /** The morning the revision takes force, ISO YYYY-MM-DD. */
  from: string;
  bands: CommissionBand[];
  /** The bands for shares beyond the first 1,000, where the revision carries a volume discount. */
  excessBands?: CommissionBand[];
  /** The most one order may be charged, in cents, where the revision states one. */
  orderCapCents?: number;
  /** The money-involved bands for multiple round-lot orders, from March 24, 1972. */
  moneyBands?: CommissionMoneyBand[];
  /** The fee per round lot for the first through tenth lots on the money basis, in cents. */
  lotFeeFirstCents?: number;
  /** The fee per round lot from the eleventh lot on, in cents. */
  lotFeeLaterCents?: number;
  /** The percentage the revision raises minimums on orders of $5,000 or less. */
  upliftPercentTo5000?: number;
  /** The percentage the revision raises minimums on orders over $5,000. */
  upliftPercentOver5000?: number;
  /** A further percentage on orders over $5,000, on top of the uplift. */
  extraPercentOver5000?: number;
  /** The revision in words, with its source. */
  note: string;
}

const BANDS_1959: CommissionBand[] = [
  { maxPriceEighths: 32, fixedCents: 300, percentBasisPoints: 200, minimumCents: 600 },
  { maxPriceEighths: 192, fixedCents: 700, percentBasisPoints: 100 },
  { maxPriceEighths: 400, fixedCents: 1900, percentBasisPoints: 50 },
  { maxPriceEighths: null, fixedCents: 3900, percentBasisPoints: 10, maximumCents: 7500 },
];

const EXCESS_BANDS_1968: CommissionBand[] = [
  { maxPriceEighths: 224, fixedCents: 400, percentBasisPoints: 50 },
  { maxPriceEighths: 240, fixedCents: 1800, percentBasisPoints: 0 },
  { maxPriceEighths: 720, fixedCents: 300, percentBasisPoints: 50 },
  { maxPriceEighths: null, fixedCents: 3900, percentBasisPoints: 10 },
];

const BANDS_1972: CommissionBand[] = [
  { maxPriceEighths: 64, fixedCents: 640, percentBasisPoints: 200 },
  { maxPriceEighths: 200, fixedCents: 1200, percentBasisPoints: 130 },
  { maxPriceEighths: null, fixedCents: 2200, percentBasisPoints: 90, maximumCents: 6500 },
];

const MONEY_BANDS_1972: CommissionMoneyBand[] = [
  { maxAmountCents: 250000, fixedCents: 1200, percentBasisPoints: 130 },
  { maxAmountCents: 2000000, fixedCents: 2200, percentBasisPoints: 90 },
  { maxAmountCents: 3000000, fixedCents: 8200, percentBasisPoints: 60 },
  { maxAmountCents: 30000000, fixedCents: 14200, percentBasisPoints: 40 },
  // The portion of an order over $300,000 stood negotiable from
  // April 24, 1972; the card extends the last stated band over it.
  { maxAmountCents: null, fixedCents: 14200, percentBasisPoints: 40 },
];

/** The fixed schedule entire, in its dated revisions (Jones (2002), Appendix A). */
export const NYSE_FIXED_SCHEDULE: CommissionRevision[] = [
  {
    from: "1902-01-01",
    bands: [
      { maxPriceEighths: 79, fixedCents: 625, percentBasisPoints: 0 },
      { maxPriceEighths: null, fixedCents: 1250, percentBasisPoints: 0 },
    ],
    note: "The pre-war form: $6.25 per 100 shares under $10, $12.50 at $10 and over.",
  },
  {
    from: "1919-05-08",
    bands: [
      { maxPriceEighths: 79, fixedCents: 750, percentBasisPoints: 0 },
      { maxPriceEighths: 999, fixedCents: 1500, percentBasisPoints: 0 },
      { maxPriceEighths: null, fixedCents: 2000, percentBasisPoints: 0 },
    ],
    note: "May 8, 1919: $7.50 under $10, $15.00 to $124.875, $20.00 at $125 and over.",
  },
  {
    from: "1924-10-30",
    bands: [
      { maxPriceEighths: 79, fixedCents: 750, percentBasisPoints: 0 },
      { maxPriceEighths: 799, fixedCents: 1250, percentBasisPoints: 10, roundingDownCents: 250 },
      { maxPriceEighths: 1599, fixedCents: 2500, percentBasisPoints: 0 },
      { maxPriceEighths: null, fixedCents: 1000, percentBasisPoints: 10, roundingDownCents: 500 },
    ],
    note: "October 30, 1924, the schedule in force in 1926: $7.50 flat under $10; $12.50 plus 0.1 percent, rounded down to the nearest $2.50, from $10 to $99.875; $25.00 flat to $199.875; $10.00 plus 0.1 percent, rounded down to the nearest $5.00, at $200 and over.",
  },
  {
    from: "1938-01-03",
    bands: [
      { maxPriceEighths: 80, fixedCents: 400, percentBasisPoints: 100 },
      { maxPriceEighths: null, fixedCents: 1300, percentBasisPoints: 10, roundingDownCents: 100 },
    ],
    note: "January 3, 1938: $4.00 plus 1 percent to $10; $13.00 plus 0.1 percent, rounded down to the nearest $1.00, over $10.",
  },
  {
    from: "1942-03-16",
    bands: [
      { maxPriceEighths: 80, fixedCents: 500, percentBasisPoints: 100 },
      { maxPriceEighths: 720, fixedCents: 1275, percentBasisPoints: 25, roundingDownCents: 25 },
      { maxPriceEighths: null, fixedCents: 3500, percentBasisPoints: 0 },
    ],
    note: "March 16, 1942, the wartime revision: $5.00 plus 1 percent to $10; $12.75 plus 0.25 percent, rounded down to the nearest $0.25, to $90; $35.00 flat over $90.",
  },
  {
    from: "1947-11-03",
    bands: [
      { maxPriceEighths: 80, fixedCents: 500, percentBasisPoints: 100 },
      { maxPriceEighths: 320, fixedCents: 1000, percentBasisPoints: 50 },
      { maxPriceEighths: null, fixedCents: 2600, percentBasisPoints: 10, maximumCents: 5000 },
    ],
    note: "November 3, 1947: $5.00 plus 1 percent to $10; $10.00 plus 0.5 percent to $40; $26.00 plus 0.1 percent over $40, maximum $50.00.",
  },
  {
    from: "1953-11-09",
    bands: [
      { maxPriceEighths: 160, fixedCents: 500, percentBasisPoints: 100 },
      { maxPriceEighths: 400, fixedCents: 1500, percentBasisPoints: 50 },
      { maxPriceEighths: null, fixedCents: 3500, percentBasisPoints: 10, maximumCents: 5000 },
    ],
    note: "November 9, 1953: $5.00 plus 1 percent to $20; $15.00 plus 0.5 percent to $50; $35.00 plus 0.1 percent over $50, maximum $50.00.",
  },
  {
    from: "1958-05-01",
    bands: [
      { maxPriceEighths: 32, fixedCents: 400, percentBasisPoints: 200 },
      { maxPriceEighths: 176, fixedCents: 800, percentBasisPoints: 100 },
      { maxPriceEighths: 400, fixedCents: 1900, percentBasisPoints: 50 },
      { maxPriceEighths: null, fixedCents: 3900, percentBasisPoints: 10, maximumCents: 7500 },
    ],
    note: "May 1, 1958: $4.00 plus 2 percent to $4; $8.00 plus 1 percent to $22; $19.00 plus 0.5 percent to $50; $39.00 plus 0.1 percent over $50, maximum $75.00.",
  },
  {
    from: "1959-03-30",
    bands: BANDS_1959,
    note: "March 30, 1959: $3.00 plus 2 percent, $6.00 minimum, to $4; $7.00 plus 1 percent to $24; $19.00 plus 0.5 percent to $50; $39.00 plus 0.1 percent over $50, maximum $75.00.",
  },
  {
    from: "1968-12-05",
    bands: BANDS_1959,
    excessBands: EXCESS_BANDS_1968,
    orderCapCents: 10000000,
    note: "December 5, 1968, the volume discount: the first 1,000 shares pay the 1959 schedule; shares beyond pay the excess bands; one order never pays over $100,000.",
  },
  {
    from: "1970-04-06",
    bands: [
      { maxPriceEighths: 32, fixedCents: 450, percentBasisPoints: 300 },
      { maxPriceEighths: 184, fixedCents: 1050, percentBasisPoints: 150 },
      { maxPriceEighths: 192, fixedCents: 2200, percentBasisPoints: 100 },
      { maxPriceEighths: 400, fixedCents: 3400, percentBasisPoints: 50 },
      { maxPriceEighths: null, fixedCents: 5400, percentBasisPoints: 10, maximumCents: 7500 },
    ],
    excessBands: EXCESS_BANDS_1968,
    note: "April 6, 1970, the surcharge era: the first 1,000 shares pay the surcharged bands; shares beyond pay the December 1968 excess schedule.",
  },
  {
    from: "1972-03-24",
    bands: BANDS_1972,
    moneyBands: MONEY_BANDS_1972,
    lotFeeFirstCents: 600,
    lotFeeLaterCents: 400,
    note: "March 24, 1972: a 100-share order pays the price bands ($6.40 plus 2 percent to $8; $12.00 plus 1.3 percent to $25; $22.00 plus 0.9 percent over $25, maximum $65.00); a multiple round-lot order pays by money involved, plus $6.00 per round lot for the first through tenth lots and $4.00 beyond, each lot capped at the 100-share minimum.",
  },
  {
    from: "1973-09-25",
    bands: BANDS_1972,
    moneyBands: MONEY_BANDS_1972,
    lotFeeFirstCents: 600,
    lotFeeLaterCents: 400,
    upliftPercentTo5000: 10,
    upliftPercentOver5000: 15,
    note: "September 25, 1973: the March 1972 minimums rose 10 percent on orders up to $5,000 and 15 percent on orders over $5,000.",
  },
  {
    from: "1974-11-19",
    bands: BANDS_1972,
    moneyBands: MONEY_BANDS_1972,
    lotFeeFirstCents: 600,
    lotFeeLaterCents: 400,
    upliftPercentTo5000: 10,
    upliftPercentOver5000: 15,
    extraPercentOver5000: 8,
    note: "November 19, 1974: the September 1973 minimums rose an additional 8 percent on orders over $5,000. The last fixed minimums.",
  },
  {
    from: "1975-05-01",
    bands: BANDS_1972,
    moneyBands: MONEY_BANDS_1972,
    lotFeeFirstCents: 600,
    lotFeeLaterCents: 400,
    upliftPercentTo5000: 10,
    upliftPercentOver5000: 15,
    extraPercentOver5000: 8,
    note: "May 1, 1975: fixed minimums end for public orders under SEC Rule 19b-3, and rates are negotiated (Decision 92). The November 19, 1974 form stands as the firm's rate card, and the negotiated rate stands in the house's own standing (Decision 133).",
  },
];

/** The first morning of negotiated rates: May 1, 1975 (Decision 133). Before this morning the fixed schedule is the rate, entire. */
export const NEGOTIATED_RATES_FROM = "1975-05-01";

/** Whether negotiated rates stand on a date: on or after May 1, 1975. */
export function negotiatedRatesStanding(isoDate: string): boolean {
  return isoDate >= NEGOTIATED_RATES_FROM;
}

/** TUNING — the documented range's floor, as a percent of the old schedule (Decision 133): the discount floor's shallow end. */
export const COMMISSION_RATE_FLOOR_PERCENT = 40;

/** TUNING — the documented range's ceiling, as a percent of the old schedule (Decision 133): the full-service stand of about a fifth above the schedule on small orders. */
export const COMMISSION_RATE_CEILING_PERCENT = 120;

/** The revision of the fixed schedule in force on a date: the latest whose morning is not after the date; dates before the first revision use the first. */
export function commissionRevisionOn(isoDate: string): CommissionRevision {
  let result = NYSE_FIXED_SCHEDULE[0]!;
  for (const revision of NYSE_FIXED_SCHEDULE) {
    if (revision.from <= isoDate) {
      result = revision;
    }
  }
  return result;
}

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

/** The band a price falls in: the first whose ceiling the price does not pass. The price arrives in eighths of a cent (the schedule's eighths scaled by one hundred). */
function bandForPrice(
  priceEoC: number,
  bands: CommissionBand[]
): CommissionBand {
  for (const band of bands) {
    if (
      band.maxPriceEighths === null ||
      priceEoC <= band.maxPriceEighths * 100
    ) {
      return band;
    }
  }
  return bands[bands.length - 1]!;
}

/**
 * The band's per-100-share commission numerator, over 80,000: the
 * reference computation's over-8 numerator scaled by one hundred
 * for the price's scale and by one hundred again for the order
 * scaling to come, so the whole order's arithmetic stays in exact
 * integers. The percent part for 100 shares is the price in
 * eighths of a cent times the basis points, exactly; the minimum,
 * the maximum, and the rounding down apply inside the band, as
 * the reference computation applies them.
 */
function per100Numerator80000(band: CommissionBand, priceEoC: number): number {
  let numerator = band.fixedCents * 80000 + priceEoC * band.percentBasisPoints * 100;
  const minimum = band.minimumCents;
  if (minimum !== undefined && numerator < minimum * 80000) {
    numerator = minimum * 80000;
  }
  const maximum = band.maximumCents;
  if (maximum !== undefined && numerator > maximum * 80000) {
    numerator = maximum * 80000;
  }
  const roundingDown = band.roundingDownCents ?? 0;
  if (roundingDown > 0) {
    const unit = 80000 * roundingDown;
    numerator = Math.floor(numerator / unit) * unit;
  }
  return numerator;
}

/**
 * The scheduled commission for one order, in cents, under the
 * revision in force on the date: the exact rational total, the
 * revision's cap and uplifts applied, rounded half-up to the
 * cent once — the reference computation's own order of
 * operations, carried on a price in any era's unit.
 */
export function scheduledCommissionCents(
  priceCount: number,
  shares: number,
  priceUnit: PriceUnit,
  isoDate: string
): number {
  if (shares <= 0) return 0;
  const revision = commissionRevisionOn(isoDate);
  const priceEoC = priceCount * unitEighthsOfCent(priceUnit);
  // The order's amount scaled: the amount in eighths of a dollar
  // is priceEoC times shares over 100, so $5,000 (40,000 eighths)
  // stands at 4,000,000 on this scale — the uplift boundary.
  const amountScaled = priceEoC * shares;

  let numerator: number;
  let denominator = 80000;
  const money = revision.moneyBands;
  if (money && shares > 100 && shares % 100 === 0) {
    // The money basis (March 24, 1972): a multiple round-lot
    // order is charged on its amount, plus a fee per round lot
    // capped at the 100-share minimum.
    let moneyBand = money[money.length - 1]!;
    for (const band of money) {
      // The reference test: the amount in eighths times 25 does
      // not pass twice the band's amount ceiling in cents — on
      // this scale (amountEighths times 100), the amount does not
      // pass eight times the ceiling.
      if (
        band.maxAmountCents === null ||
        amountScaled <= band.maxAmountCents * 8
      ) {
        moneyBand = band;
        break;
      }
    }
    numerator =
      moneyBand.fixedCents * 80000 +
      amountScaled * moneyBand.percentBasisPoints;
    const per100 = per100Numerator80000(
      bandForPrice(priceEoC, revision.bands),
      priceEoC
    );
    const lots = shares / 100;
    const firstLots = Math.min(lots, 10);
    const laterLots = lots - firstLots;
    const firstFee = revision.lotFeeFirstCents ?? 0;
    const laterFee = revision.lotFeeLaterCents ?? 0;
    numerator +=
      firstLots * Math.min(firstFee * 80000, per100) +
      laterLots * Math.min(laterFee * 80000, per100);
  } else {
    // The price basis: the per-100 figure scaled by the shares
    // it covers — the whole order before the volume discount,
    // the first 1,000 shares under it, with the shares beyond at
    // the excess bands.
    const excess = revision.excessBands;
    const firstShares = excess ? Math.min(shares, 1000) : shares;
    numerator =
      per100Numerator80000(bandForPrice(priceEoC, revision.bands), priceEoC) *
      firstShares;
    if (excess && shares > firstShares) {
      numerator +=
        per100Numerator80000(bandForPrice(priceEoC, excess), priceEoC) *
        (shares - firstShares);
    }
    // The total runs over 8,000,000 on this path: the per-100
    // numerator over 80,000 scales by shares over 100.
    denominator = 8000000;
  }

  const cap = revision.orderCapCents;
  if (cap !== undefined && numerator > cap * denominator) {
    numerator = cap * denominator;
  }
  if (amountScaled <= 4000000) {
    const uplift = revision.upliftPercentTo5000 ?? 0;
    if (uplift > 0) {
      numerator *= 100 + uplift;
      denominator *= 100;
    }
  } else {
    const uplift = revision.upliftPercentOver5000 ?? 0;
    if (uplift > 0) {
      numerator *= 100 + uplift;
      denominator *= 100;
    }
    const extra = revision.extraPercentOver5000 ?? 0;
    if (extra > 0) {
      numerator *= 100 + extra;
      denominator *= 100;
    }
  }
  // Rounded half-up to the cent, once per order.
  return Math.floor((numerator + Math.floor(denominator / 2)) / denominator);
}

/**
 * The commission the house charges on one order, in cents, with
 * its label: the fixed schedule's figure before May 1, 1975, and
 * from that morning the rate card's figure at the house's
 * negotiated standing (Decision 133), settled round-half-up to
 * the cent. A standing of 100 charges the card itself.
 */
export function houseCommissionOn(
  priceCount: number,
  shares: number,
  priceUnit: PriceUnit,
  isoDate: string,
  ratePercent: number
): { cents: number; rateLabel: string; negotiated: boolean } {
  const scheduled = scheduledCommissionCents(
    priceCount,
    shares,
    priceUnit,
    isoDate
  );
  if (!negotiatedRatesStanding(isoDate)) {
    const revision = commissionRevisionOn(isoDate);
    return {
      cents: scheduled,
      rateLabel: `NYSE fixed schedule — the form of ${revision.from}`,
      negotiated: false,
    };
  }
  const percent = Math.max(
    COMMISSION_RATE_FLOOR_PERCENT,
    Math.min(COMMISSION_RATE_CEILING_PERCENT, Math.trunc(ratePercent) || 100)
  );
  const cents =
    percent === 100
      ? scheduled
      : Math.floor((scheduled * percent + 50) / 100);
  return {
    cents,
    rateLabel:
      percent === 100
        ? "Negotiated rate — the 1974 rate card itself (100 percent)"
        : `Negotiated rate — ${percent} percent of the 1974 rate card`,
    negotiated: true,
  };
}

/* ==================== THE WIRE CHANNEL CHARGE (Decisions 146, 156, 168) ==================== */

/** The morning the wire form stands available to take: February 1, 1996 (Decision 146). Before it, no wire stands and the charge reads null. */
export const WIRE_AVAILABLE_FROM = "1996-02-01";

/** TUNING — the wire charge at its taking: $14.95 an order (Decision 146). */
export const WIRE_CHARGE_TUNING_CENTS = 1495;

/** The wire charge from January 1, 2004: $9.99 an order (Decision 156). */
export const WIRE_CHARGE_2004_CENTS = 999;

/** The wire charge from March 3, 2017: $4.95 an order (Decision 168 — the Fidelity and Schwab point of that movement). */
export const WIRE_CHARGE_2017_CENTS = 495;

/** The morning the wire charge reaches zero: October 7, 2019 (Decision 168 — Schwab's keying date for the zero-commission movement). */
export const WIRE_CHARGE_ZERO_FROM = "2019-10-07";

/**
 * The wire channel's own charge on a date, in cents, or null
 * where no wire stands to take. The keyings are the era
 * rulings': $14.95 TUNING from February 1, 1996 (Decision 146),
 * $9.99 from January 1, 2004 (Decision 156), $4.95 from March 3,
 * 2017, and zero from October 7, 2019 (Decision 168). The charge
 * belongs to the wire form (Step 10 builds the form); it stands
 * here so the keyings land on their dates in this step's proof,
 * and it never mixes with the advised desk's commission above.
 */
export function wireChargeCentsOn(isoDate: string): number | null {
  if (isoDate < WIRE_AVAILABLE_FROM) return null;
  if (isoDate >= WIRE_CHARGE_ZERO_FROM) return 0;
  if (isoDate >= "2017-03-03") return WIRE_CHARGE_2017_CENTS;
  if (isoDate >= "2004-01-01") return WIRE_CHARGE_2004_CENTS;
  return WIRE_CHARGE_TUNING_CENTS;
}
