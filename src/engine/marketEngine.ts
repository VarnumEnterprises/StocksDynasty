import {
  dateObjectToIso,
  formatDateMedium,
  formatMoney,
  formatQuotation,
} from "./formatting";
import {
  DEFAULT_ERA1_CLIENT_ROSTER,
  executeKeyClientTrade,
  getPendingKeyClientOrdersCount,
  reconcileClientBookStep,
  seedClientBook,
} from "./clientBook";
import {
  ERA1_VENTURE_CATALOG,
  createEmptyNewIssuesBook,
  createEmptyVentureBook,
  decideOfferingAllotment,
  decideVentureCatalogCircular,
  getOfferingStandingOnDate,
  getOpenVentureCirculars,
  reconcileNewIssuesStep,
  reconcileVentureBookStep,
  resolvePackOfferings,
} from "./offeringsAndVentures";
import type {
  AssistantId,
  BrokerAppearance,
  ClientAccount,
  ClientOrder,
  CompanyCorporateActions,
  CompanyDescriptionEntry,
  CompanyDescriptionsFile,
  CompanyRecord,
  CorporateActionEntry,
  EraClientRosterFile,
  GameState,
  HoldingPosition,
  LedgerEntry,
  LoadedEraData,
  MarketEventRecord,
  MarketMood,
  MarketPack,
  NewsDeck,
  NewsItem,
  PricePoint,
  PriceUnit,
  StartingTier,
  StepMode,
  StepResult,
  TradePreview,
  VentureOffering,
  WeekNotice,
} from "./types";

export const WEEKLY_BROKER_SALARY_CENTS = 1000; // $10.00 per week
export const TRANS_LUX_UNLOCK_DATE = "1927-01-08";
export const TRANS_LUX_PRICE_CENTS = 120000; // $1,200.00
export const MINIMUM_COMMISSION_CENTS = 100; // $1.00 minimum

export const TIER_CONFIG: Record<
  StartingTier,
  {
    startingCashCents: number;
    label: string;
    subtitle: string;
  }
> = {
  Classroom: {
    startingCashCents: 2500000,
    label: "Classroom",
    subtitle: "Generous reserve for classroom exploration and steady study.",
  },
  Standard: {
    startingCashCents: 1400000,
    label: "Standard",
    subtitle: "Balanced Era 1 capital built for careful brokerage discipline.",
  },
  Hardcore: {
    startingCashCents: 1400000,
    label: "Hardcore",
    subtitle: "Strict capital discipline. Insolvency closes the doors immediately.",
  },
};

export interface AssistantProfile {
  id: AssistantId;
  fullName: string;
  shortName: string;
  tagline: string;
  roleTitle: string;
}

export const ASSISTANTS: Record<AssistantId, AssistantProfile> = {
  mabel: {
    id: "mabel",
    fullName: "Mabel Finch",
    shortName: "Mabel",
    tagline: "Careful and quick — keeps the quotation board spotless.",
    roleTitle: "Senior Floor Clerk",
  },
  elias: {
    id: "elias",
    fullName: "Elias Reed",
    shortName: "Elias",
    tagline: "Patient and exact — checks every eighth before ink dries.",
    roleTitle: "Head Bookkeeper",
  },
  clara: {
    id: "clara",
    fullName: "Clara Bell",
    shortName: "Clara",
    tagline: "Bold and observant — reads the ticker tape ahead of the room.",
    roleTitle: "Wire Desk Associate",
  },
};

export const DEFAULT_BROKER_APPEARANCE: BrokerAppearance = {
  skinTone: "ivory",
  hairStyle: "parted",
  hairColor: "espresso",
  suitColor: "navy",
  eyewear: "round",
  accent: "mustache",
};

interface ScheduledClientOrderSpec {
  date: string;
  companyID: string;
  side: "buy" | "sell";
  shares: number;
  note: string;
}

/**
 * Dated orders from key client Arthur Pendelton.
 * Every order uses only companies already listed on that Saturday in pack-trial-era1.json.
 */
const CLIENT_ORDER_SCHEDULE: ScheduledClientOrderSpec[] = [
  {
    date: "1926-01-16",
    companyID: "dunmore-telephone",
    side: "buy",
    shares: 25,
    note: "Good morning. Please purchase twenty-five shares of Dunmore Telephone for my personal account at the market close.",
  },
  {
    date: "1926-05-01",
    companyID: "atlantic-railroad",
    side: "buy",
    shares: 20,
    note: "Freight loadings along the seaboard look sound. Kindly buy twenty shares of Atlantic Seaboard Railroad for my account.",
  },
  {
    date: "1927-02-05",
    companyID: "american-foundry",
    side: "buy",
    shares: 15,
    note: "With the new year underway, please add fifteen shares of American Foundry and Machine to my personal holdings.",
  },
  {
    date: "1928-07-07",
    companyID: "liberty-radio",
    side: "buy",
    shares: 20,
    note: "Every parlor on my street owns a receiver now. Please buy twenty shares of Liberty Radio for my account.",
  },
  {
    date: "1929-10-26",
    companyID: "atlantic-railroad",
    side: "sell",
    shares: 15,
    note: "The exchange is in uproar. Please sell fifteen shares of my Atlantic Seaboard Railroad at once and hold the proceeds in cash.",
  },
  {
    date: "1931-03-07",
    companyID: "pioneer-baking",
    side: "buy",
    shares: 30,
    note: "People still purchase bread in hard times. Please buy thirty shares of Pioneer Baking for my account.",
  },
  {
    date: "1934-06-02",
    companyID: "skylark-airways",
    side: "buy",
    shares: 15,
    note: "Air mail is no longer a curiosity. Kindly purchase fifteen shares of Skylark Airways for my personal ledger.",
  },
];

export function createInitialVenture(): VentureOffering {
  return {
    id: "hudson-bridge-1926",
    title: "Hudson River Bridge Syndicate",
    tradeLine: "6% First-Mortgage Toll Bridge Participation",
    circularDate: "1926-04-03",
    resolutionDate: "1927-10-01",
    ticketCents: 250000, // $2,500.00 fixed participation
    payoutCents: 292500, // $2,925.00 settled principal + underwriting coupon
    summary:
      "A private syndicate circular offering a fixed $2,500.00 participation in first-mortgage construction notes for the Hudson River crossing. Principal and syndicate coupon settle on October 1, 1927.",
    status: "upcoming",
  };
}

export function createInitialClient(): ClientAccount {
  return {
    name: "Arthur Pendelton",
    title: "Retired Textile Merchant",
    cashCents: 800000, // $8,000.00 strictly segregated client funds
    holdings: {},
    patience: 82,
    ordersExecuted: 0,
    commissionEarnedForFirmCents: 0,
    activeOrder: null,
    lastOrderIssuedDate: null,
    history: [
      {
        id: "client-open",
        date: "1926-01-02",
        category: "client",
        summary: "Segregated client account opened with $8,000.00 deposited.",
        cashDeltaCents: 800000,
      },
    ],
  };
}

export function indexEraData(
  pack: MarketPack,
  news: NewsDeck,
  descriptions: CompanyDescriptionsFile,
  clientRoster: EraClientRosterFile = DEFAULT_ERA1_CLIENT_ROSTER
): LoadedEraData {
  const companiesById: Record<string, CompanyRecord> = {};
  for (const c of pack.companies) {
    companiesById[c.id] = c;
  }

  const seriesById: Record<string, PricePoint[]> = {};
  const dateSet = new Set<string>();
  for (const s of pack.series) {
    const sorted = [...s.points].sort((a, b) =>
      dateObjectToIso(a.date).localeCompare(dateObjectToIso(b.date))
    );
    seriesById[s.companyID] = sorted;
    for (const pt of sorted) {
      dateSet.add(dateObjectToIso(pt.date));
    }
  }

  const dates = Array.from(dateSet).sort();

  const actionsById: Record<string, CorporateActionEntry[]> = {};
  for (const rec of pack.corporateActions as CompanyCorporateActions[]) {
    actionsById[rec.companyID] = [...rec.actions].sort((a, b) =>
      dateObjectToIso(a.date).localeCompare(dateObjectToIso(b.date))
    );
  }

  const descriptionsById: Record<string, CompanyDescriptionEntry[]> = {};
  for (const entry of descriptions.descriptions) {
    if (!companiesById[entry.companyID]) continue; // Never expose companies outside the active pack
    const list = descriptionsById[entry.companyID] ?? [];
    list.push(entry);
    descriptionsById[entry.companyID] = list;
  }
  for (const key of Object.keys(descriptionsById)) {
    descriptionsById[key]?.sort((a, b) => a.asOf.localeCompare(b.asOf));
  }

  return {
    pack,
    news,
    descriptions,
    dates,
    companiesById,
    seriesById,
    actionsById,
    descriptionsById,
    clientRoster,
    offerings: resolvePackOfferings(pack),
    ventureCatalog: ERA1_VENTURE_CATALOG,
  };
}

export function getPackPriceUnit(data: LoadedEraData): PriceUnit {
  return data.pack.priceUnit ?? "eighths";
}

export function unitEighthsOfCent(priceUnit: PriceUnit): number {
  switch (priceUnit) {
    case "eighths":
      return 100; // 1/8 dollar = 12.5 cents = 100 eighths of a cent
    case "sixteenths":
      return 50; // 1/16 dollar = 6.25 cents = 50 eighths of a cent
    case "cents":
      return 8; // 1 cent = 8 eighths of a cent
  }
}

/**
 * Exact settlement rounding rule from 02-DATA-FORMAT.md (Specification v12):
 * Carried in eighths of a cent and rounded half-up ONCE for the whole transaction.
 */
export function settleWholeTransactionCents(
  priceCount: number,
  shares: number,
  priceUnit: PriceUnit = "eighths"
): number {
  const exactEoc = priceCount * unitEighthsOfCent(priceUnit) * shares;
  return Math.floor((exactEoc + 4) / 8);
}

/**
 * Exact cash dividend rounding rule from 02-DATA-FORMAT.md:
 * cashPerShareEighthsOfCent * shares, converted to cents ONCE, round-half-up.
 */
export function settleCashDividendCents(
  cashPerShareEighthsOfCent: number,
  shares: number
): number {
  const exactEoc = cashPerShareEighthsOfCent * shares;
  return Math.floor((exactEoc + 4) / 8);
}

/**
 * Historically grounded 1924–1937 NYSE Fixed Minimum Commission Schedule
 * (Constitution amendment of October 30, 1924), computed in exact eighths of a cent
 * with single round-half-up per transaction and a $1.00 minimum.
 */
export function computeFixedNyseCommission(
  priceCount: number,
  shares: number,
  priceUnit: PriceUnit = "eighths"
): { cents: number; rateLabel: string } {
  const unitsPerDollar =
    priceUnit === "eighths" ? 8 : priceUnit === "sixteenths" ? 16 : 100;
  const priceDollars = priceCount / unitsPerDollar;

  let rateEoc: number;
  let rateLabel: string;

  if (priceDollars < 10) {
    rateEoc = 60; // 7 1/2 cents
    rateLabel = "$0.075/share (under $10)";
  } else if (priceDollars < 25) {
    rateEoc = 100; // 12 1/2 cents
    rateLabel = "$0.125/share ($10 to $24⅞)";
  } else if (priceDollars < 50) {
    rateEoc = 120; // 15 cents
    rateLabel = "$0.15/share ($25 to $49⅞)";
  } else if (priceDollars < 75) {
    rateEoc = 140; // 17 1/2 cents
    rateLabel = "$0.175/share ($50 to $74⅞)";
  } else if (priceDollars < 100) {
    rateEoc = 160; // 20 cents
    rateLabel = "$0.20/share ($75 to $99⅞)";
  } else if (priceDollars < 200) {
    rateEoc = 200; // 25 cents
    rateLabel = "$0.25/share ($100 to $199⅞)";
  } else {
    const extraBrackets = Math.floor((priceDollars - 200) / 50);
    rateEoc = 240 + extraBrackets * 40;
    const dollarsRate = (rateEoc / 800).toFixed(2);
    rateLabel = `$${dollarsRate}/share ($200 and above)`;
  }

  const calculated = Math.floor((rateEoc * shares + 4) / 8);
  const cents = Math.max(MINIMUM_COMMISSION_CENTS, calculated);
  return { cents, rateLabel };
}

export function isCompanyDelistedOn(
  company: CompanyRecord,
  date: string
): boolean {
  if (!company.delisting) return false;
  if (company.delisting.cause === "exchangeMove") return false;
  return dateObjectToIso(company.delisting.date) <= date;
}

export function isCompanyTradableOn(
  company: CompanyRecord,
  date: string
): boolean {
  const listingIso = dateObjectToIso(company.listingDate);
  if (listingIso > date) return false;
  if (isCompanyDelistedOn(company, date)) return false;
  return true;
}

/**
 * Returns the latest verified price count strictly on or before `date`,
 * or null if the company is not yet listed, already delisted, or unpriced.
 */
export function getPriceOnDate(
  data: LoadedEraData,
  companyID: string,
  date: string,
  allowDelistedLookup = false
): number | null {
  const company = data.companiesById[companyID];
  if (!company) return null;
  if (dateObjectToIso(company.listingDate) > date) return null;
  if (!allowDelistedLookup && isCompanyDelistedOn(company, date)) return null;

  const points = data.seriesById[companyID];
  if (!points || points.length === 0) return null;

  // Binary search for latest point with point.date <= date
  let lo = 0;
  let hi = points.length - 1;
  let best = -1;
  while (lo <= hi) {
    const mid = (lo + hi) >> 1;
    const pt = points[mid];
    if (!pt) break;
    const ptDate = dateObjectToIso(pt.date);
    if (ptDate <= date) {
      best = mid;
      lo = mid + 1;
    } else {
      hi = mid - 1;
    }
  }

  if (best < 0) return null;
  const chosen = points[best];
  return chosen ? chosen.closeEighths : null;
}

export function getPreviousPriceBeforeDate(
  data: LoadedEraData,
  companyID: string,
  date: string
): number | null {
  const points = data.seriesById[companyID];
  if (!points || points.length === 0) return null;

  let prev: number | null = null;
  for (const pt of points) {
    const d = dateObjectToIso(pt.date);
    if (d < date) {
      prev = pt.closeEighths;
    } else {
      break;
    }
  }
  return prev;
}

/**
 * Strictly era-truthful price history up to and including `currentDate`.
 * Never returns any price point from after `currentDate`.
 */
export function getVisiblePriceHistory(
  data: LoadedEraData,
  companyID: string,
  currentDate: string
): Array<{ date: string; close: number }> {
  const company = data.companiesById[companyID];
  if (!company) return [];
  if (dateObjectToIso(company.listingDate) > currentDate) return [];

  const points = data.seriesById[companyID] ?? [];
  const result: Array<{ date: string; close: number }> = [];
  for (const pt of points) {
    const d = dateObjectToIso(pt.date);
    if (d > currentDate) break;
    result.push({ date: d, close: pt.closeEighths });
  }
  return result;
}

/**
 * Strictly era-truthful list of companies currently trading on `date`.
 */
export function getListedCompanies(
  data: LoadedEraData,
  date: string
): CompanyRecord[] {
  return data.pack.companies.filter(
    (c) => isCompanyTradableOn(c, date) && getPriceOnDate(data, c.id, date) !== null
  );
}

/**
 * Strictly era-truthful company description (`asOf <= currentDate`),
 * returning null if no description is dated on or before `currentDate`.
 */
export function getCompanyDescriptionOnDate(
  data: LoadedEraData,
  companyID: string,
  date: string
): CompanyDescriptionEntry | null {
  const company = data.companiesById[companyID];
  if (!company || dateObjectToIso(company.listingDate) > date) return null;
  const list = data.descriptionsById[companyID];
  if (!list || list.length === 0) return null;

  let best: CompanyDescriptionEntry | null = null;
  for (const entry of list) {
    if (entry.asOf <= date) {
      best = entry;
    } else {
      break;
    }
  }
  return best;
}

/**
 * Strictly era-truthful news items dated on or before `currentDate`.
 */
export function getPublishedNews(
  data: LoadedEraData,
  currentDate: string
): Array<NewsItem & { isoDate: string }> {
  const items: Array<NewsItem & { isoDate: string }> = [];
  for (const item of data.news.items) {
    const isoDate = dateObjectToIso(item.date);
    if (isoDate <= currentDate) {
      items.push({ ...item, isoDate });
    }
  }
  items.sort((a, b) => b.isoDate.localeCompare(a.isoDate));
  return items;
}

export function getActivePackEvents(
  data: LoadedEraData,
  currentDate: string
): Array<MarketEventRecord & { isoDate: string }> {
  return data.pack.events
    .map((ev) => ({ ...ev, isoDate: dateObjectToIso(ev.date) }))
    .filter((ev) => ev.isoDate <= currentDate)
    .sort((a, b) => b.isoDate.localeCompare(a.isoDate));
}

export function isCrashPeriod(date: string): boolean {
  return date >= "1929-10-26" && date <= "1929-11-30";
}

export function getMarketMood(date: string): MarketMood {
  if (date === "1926-01-02") return "Opening Week";
  if (isCrashPeriod(date)) return "Exchange Panic";
  if (date >= "1933-03-04" && date <= "1933-03-25") return "Bank Holiday";
  if (date >= "1932-06-18" && date <= "1932-08-27") return "Depression Low";
  if (date >= "1928-01-01" && date < "1929-10-26") return "Bull Market";
  if (date >= "1934-01-01") return "Measured Recovery";
  return "Steady Tape";
}

export function getHoldingsMarketValueCents(
  data: LoadedEraData,
  holdings: Record<string, HoldingPosition>,
  date: string
): number {
  const unit = getPackPriceUnit(data);
  let total = 0;
  for (const [companyID, pos] of Object.entries(holdings)) {
    if (pos.shares <= 0) continue;
    const price = getPriceOnDate(data, companyID, date);
    if (price === null) continue;
    total += settleWholeTransactionCents(price, pos.shares, unit);
  }
  return total;
}

export function getNetWorthCents(data: LoadedEraData, state: GameState): number {
  const holdingsValue = getHoldingsMarketValueCents(
    data,
    state.holdings,
    state.currentDate
  );
  const activeVenture =
    state.venture.status === "taken" ? state.venture.ticketCents : 0;
  const openFirmOfferingsValue = (state.newIssuesBook?.decisions ?? []).reduce(
    (sum, dec) =>
      dec.bookKey === "firm" && dec.action === "taken" && !dec.settled
        ? sum + dec.standingValueCents
        : sum,
    0
  );
  const openVentureHoldingsValue = (state.ventureBook?.holdings ?? []).reduce(
    (sum, h) =>
      h.closed && !h.settled
        ? sum + Math.max(0, h.standingValueCents - h.owingCents)
        : sum,
    0
  );
  return (
    state.cashCents +
    holdingsValue +
    activeVenture +
    openFirmOfferingsValue +
    openVentureHoldingsValue
  );
}

export function createNewGame(
  data: LoadedEraData,
  options: {
    firmName: string;
    tier: StartingTier;
    broker: BrokerAppearance;
    assistantId: AssistantId;
  }
): GameState {
  const firstDate = data.dates[0] ?? "1926-01-02";
  const cleanName = options.firmName.trim() || "Varnum & Company";
  const startingCash = TIER_CONFIG[options.tier].startingCashCents;

  return {
    schemaVersion: 1,
    firmName: cleanName,
    tier: options.tier,
    startingCashCents: startingCash,
    broker: { ...options.broker },
    assistantId: options.assistantId,
    dateIndex: 0,
    currentDate: firstDate,
    previousDate: firstDate,
    stepMode: "weekly",
    cashCents: startingCash,
    holdings: {},
    history: [
      {
        id: "open-firm",
        date: firstDate,
        category: "event",
        summary: `${cleanName} opened its doors under the ${options.tier} tier with ${formatMoney(startingCash)} capital.`,
        cashDeltaCents: startingCash,
      },
    ],
    weekNotices: [
      {
        date: firstDate,
        kind: "event",
        text: `Eight listed companies open on the quotation board for ${formatDateMedium(firstDate)}.`,
      },
    ],
    cumulativeDividendsCents: 0,
    cumulativeCommissionsPaidCents: 0,
    cumulativeSalariesPaidCents: 0,
    cumulativeClientCommissionsCents: 0,
    tradesSettled: 0,
    transLuxOwned: false,
    transLuxPurchasedDate: null,
    client: createInitialClient(),
    venture: createInitialVenture(),
    clientBook: seedClientBook(data.clientRoster, options.tier, firstDate),
    newIssuesBook: createEmptyNewIssuesBook(firstDate),
    ventureBook: createEmptyVentureBook(firstDate),
    lastPaperReadDate: null,
    seenEvents: [],
    insolvent: false,
    eraComplete: false,
  };
}

export function previewFirmTrade(
  data: LoadedEraData,
  state: GameState,
  companyID: string,
  side: "buy" | "sell",
  shares: number
): TradePreview {
  const company = data.companiesById[companyID];
  const unit = getPackPriceUnit(data);

  if (!company || !isCompanyTradableOn(company, state.currentDate)) {
    return {
      companyID,
      side,
      shares,
      priceCount: 0,
      principalCents: 0,
      commissionCents: 0,
      commissionRateLabel: "Not quoted",
      netCashDeltaCents: 0,
      valid: false,
      reason: "That company is not listed on the board today.",
    };
  }

  const priceCount = getPriceOnDate(data, companyID, state.currentDate);
  if (priceCount === null) {
    return {
      companyID,
      side,
      shares,
      priceCount: 0,
      principalCents: 0,
      commissionCents: 0,
      commissionRateLabel: "Unpriced",
      netCashDeltaCents: 0,
      valid: false,
      reason: "No verified quotation stands for this company today.",
    };
  }

  if (!Number.isInteger(shares) || shares <= 0) {
    return {
      companyID,
      side,
      shares: 0,
      priceCount,
      principalCents: 0,
      commissionCents: 0,
      commissionRateLabel: "Minimum 1 share",
      netCashDeltaCents: 0,
      valid: false,
      reason: "Enter a whole number of shares greater than zero.",
    };
  }

  const principalCents = settleWholeTransactionCents(priceCount, shares, unit);
  const { cents: commissionCents, rateLabel } = computeFixedNyseCommission(
    priceCount,
    shares,
    unit
  );

  if (side === "buy") {
    const totalCost = principalCents + commissionCents;
    const valid = state.cashCents >= totalCost && !state.insolvent;
    return {
      companyID,
      side,
      shares,
      priceCount,
      principalCents,
      commissionCents,
      commissionRateLabel: rateLabel,
      netCashDeltaCents: -totalCost,
      valid,
      reason: valid
        ? null
        : state.insolvent
          ? "The firm is insolvent and cannot place new purchase orders."
          : "The cashier cannot clear an order above cash on hand.",
    };
  }

  const held = state.holdings[companyID]?.shares ?? 0;
  const netProceeds = principalCents - commissionCents;
  const valid = held >= shares && !state.insolvent;
  return {
    companyID,
    side,
    shares,
    priceCount,
    principalCents,
    commissionCents,
    commissionRateLabel: rateLabel,
    netCashDeltaCents: netProceeds,
    valid,
    reason: valid
      ? null
      : state.insolvent
        ? "The firm is closed under insolvency."
        : "The ledger holds fewer shares than that order requests.",
  };
}

export function getMaxAffordableShares(
  data: LoadedEraData,
  state: GameState,
  companyID: string
): number {
  const priceCount = getPriceOnDate(data, companyID, state.currentDate);
  if (priceCount === null || priceCount <= 0 || state.cashCents <= 0) return 0;
  const unit = getPackPriceUnit(data);

  // Upper bound without commission
  const roughPerShareCents = Math.max(
    1,
    Math.floor((priceCount * unitEighthsOfCent(unit)) / 8)
  );
  let hi = Math.floor(state.cashCents / roughPerShareCents) + 1;
  let lo = 0;
  while (lo < hi) {
    const mid = Math.ceil((lo + hi) / 2);
    const preview = previewFirmTrade(data, state, companyID, "buy", mid);
    if (preview.valid) {
      lo = mid;
    } else {
      hi = mid - 1;
    }
  }
  return lo;
}

export function executeFirmTrade(
  data: LoadedEraData,
  state: GameState,
  companyID: string,
  side: "buy" | "sell",
  shares: number
): { state: GameState; ok: boolean; message: string } {
  const preview = previewFirmTrade(data, state, companyID, side, shares);
  if (!preview.valid) {
    return {
      state,
      ok: false,
      message: preview.reason ?? "The order could not be settled.",
    };
  }

  const company = data.companiesById[companyID];
  const label = company?.eraAbbreviation ?? company?.name ?? companyID;
  const unit = getPackPriceUnit(data);
  const priceDisplay = formatQuotation(preview.priceCount, unit, false);

  const nextHoldings: Record<string, HoldingPosition> = {};
  for (const [k, v] of Object.entries(state.holdings)) {
    nextHoldings[k] = { ...v };
  }

  const current = nextHoldings[companyID] ?? {
    shares: 0,
    totalCostBasisCents: 0,
  };

  let entrySummary: string;
  if (side === "buy") {
    current.shares += shares;
    current.totalCostBasisCents +=
      preview.principalCents + preview.commissionCents;
    nextHoldings[companyID] = current;
    entrySummary = `Bought ${shares} ${label} at ${priceDisplay} (commission ${formatMoney(preview.commissionCents)}).`;
  } else {
    // Proportional cost basis removal (round-half-up)
    const basisRemoved = Math.floor(
      (current.totalCostBasisCents * shares * 2 + current.shares) /
        (current.shares * 2)
    );
    const realized =
      preview.principalCents - preview.commissionCents - basisRemoved;
    current.shares -= shares;
    current.totalCostBasisCents -= basisRemoved;
    if (current.shares <= 0) {
      delete nextHoldings[companyID];
    } else {
      nextHoldings[companyID] = current;
    }
    const gainNote =
      realized >= 0
        ? `realized gain ${formatMoney(realized)}`
        : `realized loss ${formatMoney(Math.abs(realized))}`;
    entrySummary = `Sold ${shares} ${label} at ${priceDisplay} (commission ${formatMoney(preview.commissionCents)}; ${gainNote}).`;
  }

  const entry: LedgerEntry = {
    id: `trade-${state.currentDate}-${state.tradesSettled + 1}`,
    date: state.currentDate,
    category: "trade",
    summary: entrySummary,
    cashDeltaCents: preview.netCashDeltaCents,
  };

  const nextState: GameState = {
    ...state,
    cashCents: state.cashCents + preview.netCashDeltaCents,
    holdings: nextHoldings,
    history: [entry, ...state.history],
    cumulativeCommissionsPaidCents:
      state.cumulativeCommissionsPaidCents + preview.commissionCents,
    tradesSettled: state.tradesSettled + 1,
  };

  return {
    state: nextState,
    ok: true,
    message: `Order settled in the firm ledger: ${entrySummary}`,
  };
}

/**
 * Executes Arthur Pendelton's active order strictly inside his segregated client account.
 * Client funds never touch firm cash; the firm earns only the fixed NYSE commission.
 */
export function executeClientOrder(
  data: LoadedEraData,
  state: GameState
): { state: GameState; ok: boolean; message: string } {
  const order = state.client.activeOrder;
  if (!order || order.status !== "pending") {
    return {
      state,
      ok: false,
      message: "There is no pending client order on the desk.",
    };
  }

  const company = data.companiesById[order.companyID];
  const priceCount = getPriceOnDate(data, order.companyID, state.currentDate);
  if (!company || priceCount === null) {
    return {
      state,
      ok: false,
      message: "That company is not currently quoted on the board.",
    };
  }

  const unit = getPackPriceUnit(data);
  const principalCents = settleWholeTransactionCents(
    priceCount,
    order.shares,
    unit
  );
  const { cents: commissionCents } = computeFixedNyseCommission(
    priceCount,
    order.shares,
    unit
  );

  const clientHoldings: Record<string, HoldingPosition> = {};
  for (const [k, v] of Object.entries(state.client.holdings)) {
    clientHoldings[k] = { ...v };
  }
  const existing = clientHoldings[order.companyID] ?? {
    shares: 0,
    totalCostBasisCents: 0,
  };

  let nextClientCash = state.client.cashCents;
  const label = company.eraAbbreviation ?? company.name;
  const priceStr = formatQuotation(priceCount, unit, false);

  if (order.side === "buy") {
    const totalNeeded = principalCents + commissionCents;
    if (nextClientCash < totalNeeded) {
      return {
        state,
        ok: false,
        message:
          "Arthur Pendelton's segregated account holds insufficient cash for this order.",
      };
    }
    nextClientCash -= totalNeeded;
    existing.shares += order.shares;
    existing.totalCostBasisCents += totalNeeded;
    clientHoldings[order.companyID] = existing;
  } else {
    if (existing.shares < order.shares) {
      return {
        state,
        ok: false,
        message:
          "Arthur Pendelton's account holds fewer shares than this sell ticket requests.",
      };
    }
    const basisRemoved = Math.floor(
      (existing.totalCostBasisCents * order.shares * 2 + existing.shares) /
        (existing.shares * 2)
    );
    nextClientCash += principalCents - commissionCents;
    existing.shares -= order.shares;
    existing.totalCostBasisCents -= basisRemoved;
    if (existing.shares <= 0) {
      delete clientHoldings[order.companyID];
    } else {
      clientHoldings[order.companyID] = existing;
    }
  }

  const clientEntry: LedgerEntry = {
    id: `client-exec-${order.id}`,
    date: state.currentDate,
    category: "client",
    summary: `${order.side === "buy" ? "Bought" : "Sold"} ${order.shares} ${label} at ${priceStr} for Arthur Pendelton (commission ${formatMoney(commissionCents)} paid to firm).`,
    cashDeltaCents:
      order.side === "buy"
        ? -(principalCents + commissionCents)
        : principalCents - commissionCents,
  };

  const firmEntry: LedgerEntry = {
    id: `firm-comm-${order.id}`,
    date: state.currentDate,
    category: "client",
    summary: `Brokerage commission earned on Arthur Pendelton's order (${order.shares} ${label}): ${formatMoney(commissionCents)}.`,
    cashDeltaCents: commissionCents,
  };

  const nextState: GameState = {
    ...state,
    cashCents: state.cashCents + commissionCents,
    cumulativeClientCommissionsCents:
      state.cumulativeClientCommissionsCents + commissionCents,
    history: [firmEntry, ...state.history],
    client: {
      ...state.client,
      cashCents: nextClientCash,
      holdings: clientHoldings,
      patience: Math.min(100, state.client.patience + 8),
      ordersExecuted: state.client.ordersExecuted + 1,
      commissionEarnedForFirmCents:
        state.client.commissionEarnedForFirmCents + commissionCents,
      activeOrder: { ...order, status: "executed" },
      history: [clientEntry, ...state.client.history],
    },
  };

  return {
    state: nextState,
    ok: true,
    message: `Client order settled cleanly. Your firm earned ${formatMoney(commissionCents)} in commission.`,
  };
}

export function decideVenture(
  state: GameState,
  take: boolean
): { state: GameState; ok: boolean; message: string } {
  if (state.venture.status !== "offered") {
    return {
      state,
      ok: false,
      message: "No syndicate circular is currently open on the desk.",
    };
  }

  if (!take) {
    const entry: LedgerEntry = {
      id: `venture-pass-${state.currentDate}`,
      date: state.currentDate,
      category: "venture",
      summary: `Passed on the ${state.venture.title} circular.`,
      cashDeltaCents: 0,
    };
    return {
      state: {
        ...state,
        venture: { ...state.venture, status: "passed" },
        history: [entry, ...state.history],
      },
      ok: true,
      message: `Circular declined: ${state.venture.title}.`,
    };
  }

  if (state.cashCents < state.venture.ticketCents) {
    return {
      state,
      ok: false,
      message: `Firm cash is below the ${formatMoney(state.venture.ticketCents)} syndicate participation ticket.`,
    };
  }

  const entry: LedgerEntry = {
    id: `venture-take-${state.currentDate}`,
    date: state.currentDate,
    category: "venture",
    summary: `Subscribed ${formatMoney(state.venture.ticketCents)} to ${state.venture.title} (matures ${formatDateMedium(state.venture.resolutionDate)}).`,
    cashDeltaCents: -state.venture.ticketCents,
  };

  return {
    state: {
      ...state,
      cashCents: state.cashCents - state.venture.ticketCents,
      venture: { ...state.venture, status: "taken" },
      history: [entry, ...state.history],
    },
    ok: true,
    message: `Syndicate participation subscribed for ${formatMoney(state.venture.ticketCents)}.`,
  };
}

export function isTransLuxAvailable(state: GameState): boolean {
  return state.currentDate >= TRANS_LUX_UNLOCK_DATE && !state.transLuxOwned;
}

export function purchaseTransLux(state: GameState): {
  state: GameState;
  ok: boolean;
  message: string;
} {
  if (state.transLuxOwned) {
    return {
      state,
      ok: false,
      message: "The Trans-Lux Daylight Ticker Projector is already installed.",
    };
  }
  if (state.currentDate < TRANS_LUX_UNLOCK_DATE) {
    return {
      state,
      ok: false,
      message:
        "The Trans-Lux Daylight Ticker Projector is not available in the supply catalog until 1927.",
    };
  }
  if (state.cashCents < TRANS_LUX_PRICE_CENTS) {
    return {
      state,
      ok: false,
      message: `The supply house requires ${formatMoney(TRANS_LUX_PRICE_CENTS)} cash on delivery.`,
    };
  }

  const entry: LedgerEntry = {
    id: `tech-translux-${state.currentDate}`,
    date: state.currentDate,
    category: "technology",
    summary: `Installed Trans-Lux Daylight Ticker Projector (${formatMoney(TRANS_LUX_PRICE_CENTS)}).`,
    cashDeltaCents: -TRANS_LUX_PRICE_CENTS,
  };

  return {
    state: {
      ...state,
      cashCents: state.cashCents - TRANS_LUX_PRICE_CENTS,
      transLuxOwned: true,
      transLuxPurchasedDate: state.currentDate,
      history: [entry, ...state.history],
      weekNotices: [
        {
          date: state.currentDate,
          kind: "tech",
          text: "The Trans-Lux Daylight Ticker Projector now illuminates the upper wall with live quotations.",
        },
        ...state.weekNotices,
      ],
    },
    ok: true,
    message:
      "The Trans-Lux Daylight Ticker Projector is installed and glowing across the room.",
  };
}

/**
 * Applies crossed corporate actions and delistings to a book (firm OR client)
 * between `fromDate` (exclusive) and `toDate` (inclusive).
 */
function applyActionsToBook(
  data: LoadedEraData,
  bookName: "firm" | "client",
  holdingsIn: Record<string, HoldingPosition>,
  cashInCents: number,
  fromDate: string,
  toDate: string
): {
  holdings: Record<string, HoldingPosition>;
  cashCents: number;
  dividendsCents: number;
  entries: LedgerEntry[];
  notices: WeekNotice[];
} {
  const unit = getPackPriceUnit(data);
  const holdings: Record<string, HoldingPosition> = {};
  for (const [k, v] of Object.entries(holdingsIn)) {
    holdings[k] = { ...v };
  }

  let cashCents = cashInCents;
  let dividendsCents = 0;
  const entries: LedgerEntry[] = [];
  const notices: WeekNotice[] = [];

  // 1. Corporate actions (chronological per company)
  for (const company of data.pack.companies) {
    const actions = data.actionsById[company.id];
    if (!actions || actions.length === 0) continue;

    const label = company.eraAbbreviation ?? company.name;
    for (const action of actions) {
      const actionDate = dateObjectToIso(action.date);
      if (actionDate <= fromDate || actionDate > toDate) continue;

      const pos = holdings[company.id];
      if (!pos || pos.shares <= 0) continue;

      if (
        action.kind === "cashDividend" &&
        action.cashPerShareEighthsOfCent !== null
      ) {
        const payout = settleCashDividendCents(
          action.cashPerShareEighthsOfCent,
          pos.shares
        );
        cashCents += payout;
        dividendsCents += payout;
        const text = `Cash dividend from ${label} on ${pos.shares} shares: ${formatMoney(payout)}.`;
        entries.push({
          id: `${bookName}-div-${company.id}-${actionDate}`,
          date: actionDate,
          category: "dividend",
          summary: text,
          cashDeltaCents: payout,
        });
        if (bookName === "firm") {
          notices.push({ date: actionDate, kind: "dividend", text });
        }
      } else if (
        (action.kind === "split" || action.kind === "stockDividend") &&
        action.ratioNumerator !== null &&
        action.ratioDenominator !== null &&
        action.ratioDenominator > 0
      ) {
        const oldShares = pos.shares;
        const totalNum = oldShares * action.ratioNumerator;
        const newShares = Math.floor(totalNum / action.ratioDenominator);
        const remNum = totalNum % action.ratioDenominator;

        let cashInLieuCents = 0;
        let basisRemoved = 0;
        let realizedGain = 0;

        if (remNum > 0) {
          const priceOnDate =
            getPriceOnDate(data, company.id, actionDate, true) ?? 0;
          const unitEoc = unitEighthsOfCent(unit);
          cashInLieuCents = Math.floor(
            (remNum * priceOnDate * unitEoc * 2 +
              action.ratioDenominator * 8) /
              (action.ratioDenominator * 16)
          );
          basisRemoved = Math.floor(
            (pos.totalCostBasisCents * remNum * 2 + totalNum) / (totalNum * 2)
          );
          realizedGain = cashInLieuCents - basisRemoved;
          cashCents += cashInLieuCents;
          pos.totalCostBasisCents -= basisRemoved;
        }

        pos.shares = newShares;
        if (pos.shares <= 0) {
          delete holdings[company.id];
        } else {
          holdings[company.id] = pos;
        }

        const kindWord =
          action.kind === "split" ? "Stock split" : "Stock dividend";
        const lieuPart =
          remNum > 0
            ? ` Plus ${formatMoney(cashInLieuCents)} cash in lieu (${realizedGain >= 0 ? "gain" : "loss"} ${formatMoney(Math.abs(realizedGain))}).`
            : "";
        const text = `${kindWord} on ${label} (${action.ratioNumerator}:${action.ratioDenominator}): ${oldShares} shares became ${newShares} shares.${lieuPart}`;
        entries.push({
          id: `${bookName}-act-${company.id}-${actionDate}`,
          date: actionDate,
          category: "action",
          summary: text,
          cashDeltaCents: cashInLieuCents,
        });
        if (bookName === "firm") {
          notices.push({ date: actionDate, kind: "action", text });
        }
      } else {
        // rights, externalRights, externalDistribution, merger, nameChange — recorded only
        const text = `Corporate notice for ${label} (${action.kind}): ${action.note || "Recorded on the register."}`;
        entries.push({
          id: `${bookName}-notice-${company.id}-${actionDate}-${action.kind}`,
          date: actionDate,
          category: "action",
          summary: text,
          cashDeltaCents: 0,
        });
        if (bookName === "firm") {
          notices.push({ date: actionDate, kind: "action", text });
        }
      }
    }
  }

  // 2. Delistings crossed between fromDate and toDate
  for (const company of data.pack.companies) {
    if (!company.delisting) continue;
    const delistDate = dateObjectToIso(company.delisting.date);
    if (delistDate <= fromDate || delistDate > toDate) continue;

    const label = company.eraAbbreviation ?? company.name;
    if (company.delisting.cause === "exchangeMove") {
      if (bookName === "firm") {
        notices.push({
          date: delistDate,
          kind: "delisting",
          text: `${label} moved exchanges; holdings remain open and tradable.`,
        });
      }
      continue;
    }

    const pos = holdings[company.id];
    if (pos && pos.shares > 0) {
      const payout = pos.shares * company.delisting.valuePerShareCents;
      const realized = payout - pos.totalCostBasisCents;
      cashCents += payout;
      delete holdings[company.id];

      const causeWord =
        company.delisting.cause === "bankruptcy"
          ? "bankruptcy"
          : company.delisting.cause === "mergerOrAcquisition"
            ? "merger settlement"
            : company.delisting.cause;

      const text = `Delisting of ${label} (${causeWord}): ${pos.shares} shares settled at ${formatMoney(company.delisting.valuePerShareCents)} per share for ${formatMoney(payout)} (${realized >= 0 ? "gain" : "loss"} ${formatMoney(Math.abs(realized))}).`;
      entries.push({
        id: `${bookName}-delist-${company.id}-${delistDate}`,
        date: delistDate,
        category: "delisting",
        summary: text,
        cashDeltaCents: payout,
      });
      if (bookName === "firm") {
        notices.push({ date: delistDate, kind: "delisting", text });
      }
    } else if (bookName === "firm") {
      notices.push({
        date: delistDate,
        kind: "delisting",
        text: `${company.name} (${label}) left the quotation board (${company.delisting.cause}).`,
      });
    }
  }

  return { holdings, cashCents, dividendsCents, entries, notices };
}

/**
 * Advances the simulation strictly ONE trading week (one Saturday in the pack).
 */
export function advanceOneWeek(
  data: LoadedEraData,
  state: GameState
): StepResult {
  if (state.insolvent || state.dateIndex >= data.dates.length - 1) {
    return {
      state:
        state.dateIndex >= data.dates.length - 1
          ? { ...state, eraComplete: true }
          : state,
      weeksStepped: 0,
      pausedByEvent: null,
      newNewsPublished: false,
    };
  }

  const fromDate = state.currentDate;
  const nextIndex = state.dateIndex + 1;
  const toDate = data.dates[nextIndex] ?? fromDate;

  const newNotices: WeekNotice[] = [];
  const newFirmEntries: LedgerEntry[] = [];

  // 1. Weekly $10.00 broker salary
  let nextCash = state.cashCents - WEEKLY_BROKER_SALARY_CENTS;
  const nextSalaries =
    state.cumulativeSalariesPaidCents + WEEKLY_BROKER_SALARY_CENTS;
  newFirmEntries.push({
    id: `salary-${toDate}`,
    date: toDate,
    category: "salary",
    summary: `Weekly office salary settled: ${formatMoney(WEEKLY_BROKER_SALARY_CENTS)}.`,
    cashDeltaCents: -WEEKLY_BROKER_SALARY_CENTS,
  });

  // 2. New company listings crossed this week
  for (const c of data.pack.companies) {
    const listIso = dateObjectToIso(c.listingDate);
    if (listIso > fromDate && listIso <= toDate) {
      newNotices.push({
        date: listIso,
        kind: "listing",
        text: `New listing joins the board: ${c.name} (${c.eraAbbreviation ?? c.modernSymbol ?? c.id}) in ${c.industry}.`,
      });
    }
  }

  // 3. Apply corporate actions & delistings to the FIRM book
  const firmBook = applyActionsToBook(
    data,
    "firm",
    state.holdings,
    nextCash,
    fromDate,
    toDate
  );
  nextCash = firmBook.cashCents;
  const nextHoldings = firmBook.holdings;
  const nextDividends =
    state.cumulativeDividendsCents + firmBook.dividendsCents;
  newFirmEntries.push(...firmBook.entries);
  newNotices.push(...firmBook.notices);

  // 4. Apply corporate actions & delistings to ARTHUR PENDELTON'S SEGREGATED CLIENT book
  const clientBook = applyActionsToBook(
    data,
    "client",
    state.client.holdings,
    state.client.cashCents,
    fromDate,
    toDate
  );

  let nextClient: ClientAccount = {
    ...state.client,
    cashCents: clientBook.cashCents,
    holdings: clientBook.holdings,
    history: [...clientBook.entries, ...state.client.history],
  };

  // Age existing pending client order (if left unattended for 4 weeks, expires & costs patience)
  if (nextClient.activeOrder && nextClient.activeOrder.status === "pending") {
    const aged = nextClient.activeOrder.weeksOpen + 1;
    if (aged >= 4) {
      nextClient = {
        ...nextClient,
        patience: Math.max(10, nextClient.patience - 14),
        activeOrder: {
          ...nextClient.activeOrder,
          status: "expired",
          weeksOpen: aged,
        },
        history: [
          {
            id: `client-exp-${nextClient.activeOrder.id}`,
            date: toDate,
            category: "client",
            summary:
              "Arthur Pendelton withdrew his unanswered order after four weeks.",
            cashDeltaCents: 0,
          },
          ...nextClient.history,
        ],
      };
      newNotices.push({
        date: toDate,
        kind: "client",
        text: "Arthur Pendelton withdrew his unattended order. Client patience declined.",
      });
    } else {
      nextClient = {
        ...nextClient,
        activeOrder: { ...nextClient.activeOrder, weeksOpen: aged },
      };
    }
  }

  // Issue newly scheduled client order if date crossed
  for (const spec of CLIENT_ORDER_SCHEDULE) {
    if (spec.date > fromDate && spec.date <= toDate) {
      // Confirm company is tradable and client can fulfill sell orders
      const company = data.companiesById[spec.companyID];
      const canIssue =
        company &&
        isCompanyTradableOn(company, toDate) &&
        (spec.side === "buy" ||
          (nextClient.holdings[spec.companyID]?.shares ?? 0) >= spec.shares);
      if (canIssue) {
        const issued: ClientOrder = {
          id: `order-${spec.date}`,
          date: spec.date,
          companyID: spec.companyID,
          side: spec.side,
          shares: spec.shares,
          note: spec.note,
          status: "pending",
          weeksOpen: 0,
        };
        nextClient = {
          ...nextClient,
          activeOrder: issued,
          lastOrderIssuedDate: spec.date,
        };
        newNotices.push({
          date: spec.date,
          kind: "client",
          text: `New client order on the desk tray from ${nextClient.name} (${spec.side === "buy" ? "Buy" : "Sell"} ${spec.shares} ${company.eraAbbreviation ?? company.name}).`,
        });
      }
    }
  }

  // 5. Venture circular lifecycle (offer on circularDate; settle if taken on resolutionDate)
  let nextVenture = { ...state.venture };
  if (
    nextVenture.status === "upcoming" &&
    nextVenture.circularDate > fromDate &&
    nextVenture.circularDate <= toDate
  ) {
    nextVenture.status = "offered";
    newNotices.push({
      date: nextVenture.circularDate,
      kind: "venture",
      text: `Private syndicate circular arrived on the desk tray: ${nextVenture.title}.`,
    });
  } else if (
    nextVenture.status === "taken" &&
    nextVenture.resolutionDate > fromDate &&
    nextVenture.resolutionDate <= toDate
  ) {
    nextVenture.status = "resolved";
    nextCash += nextVenture.payoutCents;
    const profit = nextVenture.payoutCents - nextVenture.ticketCents;
    const text = `${nextVenture.title} matured and paid ${formatMoney(nextVenture.payoutCents)} (net gain ${formatMoney(profit)}).`;
    newFirmEntries.push({
      id: `venture-res-${toDate}`,
      date: toDate,
      category: "venture",
      summary: text,
      cashDeltaCents: nextVenture.payoutCents,
    });
    newNotices.push({ date: toDate, kind: "venture", text });
  }

  // 5b. Full-game Client Book reconciliation (Muse era-clients roster, arrivals, exits, corporate actions, signed orders)
  const openingDate = data.dates[0] ?? "1926-01-02";
  const clientBookStep = reconcileClientBookStep(
    data,
    state.clientBook ?? seedClientBook(data.clientRoster, state.tier, openingDate),
    state.tier,
    openingDate,
    fromDate,
    toDate,
    applyActionsToBook
  );
  let nextClientBook = clientBookStep.book;
  newNotices.push(...clientBookStep.notices);

  // 5c. Full-game New Issues Desk reconciliation (withdrawn refunds, roster seating, off-roster stages)
  const newIssuesStep = reconcileNewIssuesStep(
    data,
    state.newIssuesBook ?? createEmptyNewIssuesBook(openingDate),
    nextCash,
    nextHoldings,
    nextClientBook.keyClients,
    fromDate,
    toDate
  );
  const nextNewIssuesBook = newIssuesStep.book;
  nextCash = newIssuesStep.firmCashCents;
  const nextHoldingsAfterIpo = newIssuesStep.firmHoldings;
  nextClientBook = {
    ...nextClientBook,
    keyClients: newIssuesStep.keyClients,
  };
  newFirmEntries.push(...newIssuesStep.firmEntries);
  newNotices.push(...newIssuesStep.notices);

  // 5d. Full-game Staged Venture Desk & Ledger reconciliation (closing calls, owing repayments, dated stages)
  const ventureBookStep = reconcileVentureBookStep(
    data,
    state.ventureBook ?? createEmptyVentureBook(openingDate),
    nextCash,
    fromDate,
    toDate
  );
  const nextVentureBook = ventureBookStep.book;
  nextCash = ventureBookStep.firmCashCents;
  newFirmEntries.push(...ventureBookStep.firmEntries);
  newNotices.push(...ventureBookStep.notices);

  // 6. 1927 Trans-Lux technology beat notice
  if (
    !state.transLuxOwned &&
    TRANS_LUX_UNLOCK_DATE > fromDate &&
    TRANS_LUX_UNLOCK_DATE <= toDate
  ) {
    newNotices.push({
      date: TRANS_LUX_UNLOCK_DATE,
      kind: "tech",
      text: "The Trans-Lux Daylight Ticker Projector is now available in the Office Supply Catalog ($1,200.00).",
    });
  }

  // 7. Pack market events (pause clock per 02-DATA-FORMAT.md)
  let pausedByEvent: MarketEventRecord | null = null;
  const nextSeenEvents = [...state.seenEvents];
  for (const ev of data.pack.events) {
    const evDate = dateObjectToIso(ev.date);
    if (evDate > fromDate && evDate <= toDate) {
      pausedByEvent = ev;
      if (!nextSeenEvents.includes(evDate)) {
        nextSeenEvents.push(evDate);
      }
      const text = `SPECIAL EDITION — ${ev.title}: ${ev.summary}`;
      newFirmEntries.push({
        id: `event-${evDate}`,
        date: evDate,
        category: "event",
        summary: text,
        cashDeltaCents: 0,
      });
      newNotices.push({ date: evDate, kind: "event", text });
    }
  }

  // 8. Check if a new Morning Paper issue arrived this week
  let newNewsPublished = pausedByEvent !== null;
  for (const item of data.news.items) {
    const d = dateObjectToIso(item.date);
    if (d > fromDate && d <= toDate) {
      newNewsPublished = true;
      break;
    }
  }

  // 9. Insolvency & Era Complete evaluation
  const holdingsValueAfter = getHoldingsMarketValueCents(
    data,
    nextHoldingsAfterIpo,
    toDate
  );
  const netWorthAfter =
    nextCash +
    holdingsValueAfter +
    (nextVenture.status === "taken" ? nextVenture.ticketCents : 0);

  const insolvent =
    state.tier === "Hardcore"
      ? netWorthAfter <= 0
      : nextCash < 0 && holdingsValueAfter === 0 && nextVenture.status !== "taken";

  const eraComplete = nextIndex >= data.dates.length - 1;

  const nextState: GameState = {
    ...state,
    dateIndex: nextIndex,
    previousDate: fromDate,
    currentDate: toDate,
    cashCents: nextCash,
    holdings: nextHoldingsAfterIpo,
    history: [...newFirmEntries.reverse(), ...state.history],
    weekNotices: newNotices,
    cumulativeDividendsCents: nextDividends,
    cumulativeSalariesPaidCents: nextSalaries,
    client: nextClient,
    venture: nextVenture,
    clientBook: nextClientBook,
    newIssuesBook: nextNewIssuesBook,
    ventureBook: nextVentureBook,
    seenEvents: nextSeenEvents,
    insolvent,
    eraComplete,
  };

  return {
    state: nextState,
    weeksStepped: 1,
    pausedByEvent,
    newNewsPublished,
  };
}

/**
 * Advances time according to `state.stepMode`:
 * - "weekly": steps exactly 1 Saturday.
 * - "monthly" (02-DATA-FORMAT.md fast speed): steps week-by-week through every
 *   intermediate Saturday up to the last Saturday of the target month so all
 *   $10 salaries, dividends, stock dividends, and delistings settle identically,
 *   and pauses immediately on any pack market event (such as October 26, 1929).
 */
export function advanceByStepMode(
  data: LoadedEraData,
  state: GameState,
  overrideMode?: StepMode
): StepResult {
  const mode = overrideMode ?? state.stepMode;
  if (mode === "weekly") {
    return advanceOneWeek(data, state);
  }

  if (state.insolvent || state.dateIndex >= data.dates.length - 1) {
    return advanceOneWeek(data, state);
  }

  // Determine the target month-end Saturday index:
  // If more Saturdays remain in the current month, land on the last Saturday of this month;
  // otherwise land on the last Saturday of the next month.
  const currentMonth = state.currentDate.slice(0, 7);
  let targetIndex = state.dateIndex;

  // Check if there is a later Saturday in the current month
  let probe = state.dateIndex + 1;
  while (
    probe < data.dates.length &&
    data.dates[probe]?.slice(0, 7) === currentMonth
  ) {
    targetIndex = probe;
    probe += 1;
  }

  if (targetIndex === state.dateIndex && probe < data.dates.length) {
    const nextMonth = data.dates[probe]?.slice(0, 7) ?? "";
    while (
      probe < data.dates.length &&
      data.dates[probe]?.slice(0, 7) === nextMonth
    ) {
      targetIndex = probe;
      probe += 1;
    }
  }

  let working = state;
  let totalWeeks = 0;
  let pausedByEvent: MarketEventRecord | null = null;
  let anyNewNews = false;
  const aggregatedNotices: WeekNotice[] = [];

  while (
    working.dateIndex < targetIndex &&
    !working.insolvent &&
    !working.eraComplete
  ) {
    const step = advanceOneWeek(data, working);
    if (step.weeksStepped === 0) break;
    working = step.state;
    totalWeeks += step.weeksStepped;
    aggregatedNotices.push(...working.weekNotices);
    if (step.newNewsPublished) anyNewNews = true;
    if (step.pausedByEvent) {
      pausedByEvent = step.pausedByEvent;
      break; // Market events pause the clock per 02-DATA-FORMAT.md
    }
  }

  return {
    state: {
      ...working,
      weekNotices: aggregatedNotices,
    },
    weeksStepped: totalWeeks,
    pausedByEvent,
    newNewsPublished: anyNewNews,
  };
}

/**
 * Era-aware Assistant commentary in character.
 * Full forms only, zero contractions.
 */
export function getAssistantBriefing(
  data: LoadedEraData,
  state: GameState
): string {
  const mood = getMarketMood(state.currentDate);
  const hasPendingClient = state.client.activeOrder?.status === "pending";
  const pendingBookOrders = state.clientBook
    ? getPendingKeyClientOrdersCount(state.clientBook)
    : 0;
  const hasOpenVenture = state.venture.status === "offered";
  const openIpoCount = data.offerings.filter(
    (o) =>
      getOfferingStandingOnDate(o, state.newIssuesBook, state.currentDate) ===
      "open"
  ).length;
  const openVentureCirculars = state.ventureBook
    ? getOpenVentureCirculars(
        data.ventureCatalog,
        state.ventureBook,
        state.currentDate
      ).length
    : 0;
  const transLuxReady = isTransLuxAvailable(state);

  if (state.insolvent) {
    return "The cash drawer is empty and the clearing house has closed our ledger. You may review the final book or found a new firm.";
  }

  if (state.eraComplete) {
    return "December 1936 has closed, and this firm has weathered the full opening decade. Open the ledger to review the house record.";
  }

  if (mood === "Exchange Panic") {
    switch (state.assistantId) {
      case "mabel":
        return "The ticker is running forty-eight minutes behind the floor, and telephones will not stop ringing. Keep cash close and read the Extra Edition at once.";
      case "elias":
        return "Panic has seized the quotation board. Check every position in the ledger before acting, and do not neglect Arthur Pendelton's account.";
      case "clara":
        return "The tape is a blur of red eighths from wall to wall. Steady hands survive weeks like this — verify our cash reserve before touching the board.";
    }
  }

  if (mood === "Bank Holiday") {
    return "The banks have closed across the country, and the exchange has shut its doors. Read the Morning Paper and guard the house cash carefully.";
  }

  if (mood === "Depression Low") {
    return "Quotations stand at the lowest ebb of the decade. Companies with thin reserves are failing; watch the ledger and every delisting notice.";
  }

  if (hasPendingClient && state.client.activeOrder) {
    const c = data.companiesById[state.client.activeOrder.companyID];
    const name = c?.eraAbbreviation ?? c?.name ?? "a listed issue";
    return `Arthur Pendelton sent a signed slip to the desk tray for ${state.client.activeOrder.shares} shares of ${name}. Client funds stay separate, and executing the order earns brokerage commission for the firm.`;
  }

  if (pendingBookOrders > 0) {
    return `${pendingBookOrders === 1 ? "One signed key-client order awaits" : `${pendingBookOrders} signed key-client orders await`} execution in the Client Book. Pick up the desk telephone to settle inside segregated client funds.`;
  }

  if (openIpoCount > 0 && state.dateIndex > 0) {
    return `${openIpoCount === 1 ? "A new issue stands open" : `${openIpoCount} new issues stand open`} this morning on the New Issues Desk. Open the syndicate folder before advancing the calendar.`;
  }

  if (hasOpenVenture) {
    return `A private circular for the ${state.venture.title} sits in the desk tray. Review the terms and decide whether the house will subscribe or pass.`;
  }

  if (openVentureCirculars > 0 && state.dateIndex > 0) {
    return `${openVentureCirculars === 1 ? "A private venture circular awaits" : `${openVentureCirculars} private venture circulars await`} your pledge or pass on the Venture Desk inside the syndicate folder.`;
  }

  if (transLuxReady) {
    return "Word from the supply house: the new Trans-Lux Daylight Ticker Projector is ready for 1927. Open the brass ticker to inspect the catalog.";
  }

  if (state.transLuxOwned && state.transLuxPurchasedDate === state.currentDate) {
    return "Look at that amber ribbon moving across the upper wall. Every clerk in the corridor can read the tape without leaving the desk.";
  }

  if (state.dateIndex === 0) {
    switch (state.assistantId) {
      case "mabel":
        return "The chalk is fresh, eight companies stand on the quotation board, and the first Morning Paper is on your desk. Click the wall calendar when you are ready for next Saturday.";
      case "elias":
        return "Every ledger page is ruled and balanced. Remember that office salaries settle at ten dollars each week, and every quotation trades in exact eighths.";
      case "clara":
        return "The opening bell is minutes away. Inspect the Morning Paper, place your first trade from the desk plaque, and turn the wall calendar to advance the week.";
    }
  }

  if (mood === "Bull Market") {
    return state.transLuxOwned
      ? "The Trans-Lux ribbon is racing and new listings are drawing crowds to the board. Prosperity feels effortless right now — that is when prudence pays."
      : "Volumes are rising across the board and new industrial issues are arriving. Keep an eye on valuation and cash reserves.";
  }

  if (mood === "Measured Recovery") {
    return "The room is steadier now, and new industries such as aviation are joining the list. Keep building the house capital toward the close of Era 1.";
  }

  return "The quotation board is current to Saturday's close, with zero figures from the future. Turn the wall calendar whenever you are ready to step forward.";
}


/**
 * Full-game Client Book trade execution wrapper (Decision 98 segregated wall).
 */
export function placeKeyClientTrade(
  data: LoadedEraData,
  state: GameState,
  clientId: string,
  companyID: string,
  side: "buy" | "sell",
  shares: number,
  fromPendingOrder = false
): { state: GameState; ok: boolean; message: string } {
  const company = data.companiesById[companyID];
  if (!company || !isCompanyTradableOn(company, state.currentDate)) {
    return {
      state,
      ok: false,
      message: "That company is not currently quoted on the board.",
    };
  }
  const priceCount = getPriceOnDate(data, companyID, state.currentDate);
  if (priceCount === null) {
    return {
      state,
      ok: false,
      message: "No verified quotation stands for this company today.",
    };
  }
  const unit = getPackPriceUnit(data);
  const principalCents = settleWholeTransactionCents(priceCount, shares, unit);
  const { cents: commissionCents } = computeFixedNyseCommission(
    priceCount,
    shares,
    unit
  );
  return executeKeyClientTrade(
    data,
    state,
    clientId,
    companyID,
    side,
    shares,
    priceCount,
    principalCents,
    commissionCents,
    fromPendingOrder
  );
}

export function executeKeyClientPendingOrder(
  data: LoadedEraData,
  state: GameState,
  clientId: string
): { state: GameState; ok: boolean; message: string } {
  const acct = state.clientBook.keyClients.find((c) => c.id === clientId);
  if (!acct || !acct.activeOrder || acct.activeOrder.status !== "pending") {
    return {
      state,
      ok: false,
      message: "No pending order slip stands for that client today.",
    };
  }
  return placeKeyClientTrade(
    data,
    state,
    clientId,
    acct.activeOrder.companyID,
    acct.activeOrder.side,
    acct.activeOrder.shares,
    true
  );
}

export function decideNewIssue(
  data: LoadedEraData,
  state: GameState,
  offeringID: string,
  bookKey: string,
  take: boolean,
  requestedShares?: number
): { state: GameState; ok: boolean; message: string } {
  return decideOfferingAllotment(
    data,
    state,
    offeringID,
    bookKey,
    take,
    requestedShares
  );
}

export function decideVentureCircular(
  data: LoadedEraData,
  state: GameState,
  ventureID: string,
  accept: boolean
): { state: GameState; ok: boolean; message: string } {
  return decideVentureCatalogCircular(data, state, ventureID, accept);
}

/**
 * Ensures saves created prior to the Client Book / New Issues / Venture Desk build
 * hydrate cleanly without refusing the firm or inventing past history.
 */
export function ensureFullGameBooks(
  data: LoadedEraData,
  state: GameState
): GameState {
  const openingDate = data.dates[0] ?? "1926-01-02";
  let next = state;
  if (!next.clientBook) {
    const seeded = seedClientBook(data.clientRoster, next.tier, openingDate);
    const reconciled =
      next.currentDate > openingDate
        ? reconcileClientBookStep(
            data,
            seeded,
            next.tier,
            openingDate,
            openingDate,
            next.currentDate,
            applyActionsToBook
          ).book
        : seeded;
    next = { ...next, clientBook: reconciled };
  }
  if (!next.newIssuesBook) {
    next = { ...next, newIssuesBook: createEmptyNewIssuesBook(next.currentDate) };
  }
  if (!next.ventureBook) {
    next = { ...next, ventureBook: createEmptyVentureBook(next.currentDate) };
  }
  return next;
}

const SAVE_STORAGE_KEY = "stocks_dynasty_era1_save_v1";

export function saveGameToStorage(state: GameState): void {
  try {
    localStorage.setItem(SAVE_STORAGE_KEY, JSON.stringify(state));
  } catch {
    // Ignore storage quota errors in restricted contexts
  }
}

export function loadGameFromStorage(): GameState | null {
  try {
    const raw = localStorage.getItem(SAVE_STORAGE_KEY);
    if (!raw) return null;
    const parsed = JSON.parse(raw) as Partial<GameState>;
    if (
      parsed &&
      parsed.schemaVersion === 1 &&
      typeof parsed.firmName === "string" &&
      typeof parsed.currentDate === "string" &&
      typeof parsed.cashCents === "number"
    ) {
      return parsed as GameState;
    }
    return null;
  } catch {
    return null;
  }
}

export function clearSavedGame(): void {
  try {
    localStorage.removeItem(SAVE_STORAGE_KEY);
  } catch {
    // Ignore storage errors
  }
}
