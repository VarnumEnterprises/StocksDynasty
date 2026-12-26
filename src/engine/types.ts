export type PriceUnit = "eighths" | "sixteenths" | "cents";

export interface DateObject {
  year: number;
  month: number;
  day: number;
}

export interface DelistingRecord {
  date: DateObject;
  cause:
    | "mergerOrAcquisition"
    | "bankruptcy"
    | "liquidation"
    | "exchangeMove"
    | "other";
  valuePerShareCents: number;
  verification: string;
  note: string;
}

export interface CompanyRecord {
  id: string;
  name: string;
  eraAbbreviation: string | null;
  eraAbbreviationVerification: string;
  modernSymbol: string | null;
  modernSymbolVerification: string;
  industry: string;
  listingDate: DateObject;
  delisting: DelistingRecord | null;
  note: string;
}

export interface PricePoint {
  date: DateObject;
  closeEighths: number;
  monthHighEighths: number | null;
  monthLowEighths: number | null;
  verification: string;
}

export interface CompanySeries {
  companyID: string;
  points: PricePoint[];
}

export type CorporateActionKind =
  | "split"
  | "stockDividend"
  | "cashDividend"
  | "rights"
  | "externalRights"
  | "externalDistribution"
  | "merger"
  | "nameChange";

export interface CorporateActionEntry {
  date: DateObject;
  kind: CorporateActionKind;
  ratioNumerator: number | null;
  ratioDenominator: number | null;
  cashPerShareEighthsOfCent: number | null;
  successorCompanyID: string | null;
  newName: string | null;
  verification: string;
  note: string;
}

export interface CompanyCorporateActions {
  companyID: string;
  actions: CorporateActionEntry[];
}

export interface MarketEventRecord {
  date: DateObject;
  title: string;
  summary: string;
  sourceNote: string;
  verification: string;
}

export interface MarketPack {
  packID: string;
  packVersion: number;
  priceUnit?: PriceUnit;
  dataStatus: string;
  companies: CompanyRecord[];
  series: CompanySeries[];
  corporateActions: CompanyCorporateActions[];
  events: MarketEventRecord[];
  /** Optional Muse-compiled IPO offering records (Decisions 231–240) */
  offerings?: OfferingRecord[];
}

export interface NewsItem {
  date: DateObject;
  kind: "market" | "company";
  headline: string;
  body: string;
}

export interface NewsDeck {
  packID?: string;
  items: NewsItem[];
}

export interface CompanyDescriptionEntry {
  companyID: string;
  asOf: string; // ISO YYYY-MM-DD
  eraAbbreviation: string;
  text: string;
}

export interface CompanyDescriptionsFile {
  descriptions: CompanyDescriptionEntry[];
}

export interface LoadedEraData {
  pack: MarketPack;
  news: NewsDeck;
  descriptions: CompanyDescriptionsFile;
  /** Sorted union of every trading Saturday date (ISO YYYY-MM-DD) in the pack */
  dates: string[];
  companiesById: Record<string, CompanyRecord>;
  seriesById: Record<string, PricePoint[]>;
  actionsById: Record<string, CorporateActionEntry[]>;
  descriptionsById: Record<string, CompanyDescriptionEntry[]>;
  /** Muse-compiled Era client roster (`stocks-dynasty.era-clients` v1) */
  clientRoster: EraClientRosterFile;
  /** Active era IPO offerings (from pack.offerings when supplied, or era-aligned trial offerings) */
  offerings: OfferingRecord[];
  /** Era venture syndicate circulars (kept strictly separate from IPO offerings per Decision 232) */
  ventureCatalog: VentureCatalogRecord[];
}

export type StartingTier = "Classroom" | "Standard" | "Hardcore";
export type StepMode = "weekly" | "monthly";
export type AssistantId = "mabel" | "elias" | "clara";

export interface BrokerAppearance {
  skinTone: "ivory" | "warm" | "bronze" | "deep";
  hairStyle: "parted" | "waves" | "bob" | "slick";
  hairColor: "espresso" | "chestnut" | "silver" | "raven";
  suitColor: "navy" | "charcoal" | "forest";
  eyewear: "none" | "round" | "pince";
  accent: "bowtie" | "cravat" | "pearl" | "mustache";
}

export interface HoldingPosition {
  shares: number;
  totalCostBasisCents: number;
}

export interface LedgerEntry {
  id: string;
  date: string;
  category:
    | "trade"
    | "dividend"
    | "action"
    | "salary"
    | "delisting"
    | "client"
    | "venture"
    | "technology"
    | "event";
  summary: string;
  cashDeltaCents: number;
}

export interface ClientOrder {
  id: string;
  date: string;
  companyID: string;
  side: "buy" | "sell";
  shares: number;
  note: string;
  status: "pending" | "executed" | "expired";
  weeksOpen: number;
}

export interface ClientAccount {
  name: string;
  title: string;
  /** Strictly segregated from firm cashCents */
  cashCents: number;
  holdings: Record<string, HoldingPosition>;
  /** 0..100 patience standing */
  patience: number;
  ordersExecuted: number;
  commissionEarnedForFirmCents: number;
  activeOrder: ClientOrder | null;
  lastOrderIssuedDate: string | null;
  history: LedgerEntry[];
}

/* ==================== FULL-GAME CLIENT BOOK (Decisions 18–20, 43–44, 90, 94, 98) ==================== */

export type ClientControlStyle = "mandate" | "discretionary" | "advisory";
export type ClientTemperament = "slow" | "measured" | "quick";
export type ConductDriver =
  | "attention"
  | "execution"
  | "urgedGain"
  | "urgedLoss"
  | "neglect";

export interface ClientBioSegment {
  /** YYYY-MM date string from which this biography segment is true */
  from: string;
  text: string;
}

export interface EraClientRosterRecord {
  id: string;
  name: string;
  pronoun: "he" | "she" | "they";
  investsIn: string;
  controlStyle: ClientControlStyle;
  patience: ClientTemperament;
  startingStanding: number;
  spanStart: string; // YYYY-MM
  spanEnd: string; // YYYY-MM
  exitDate: string | null; // YYYY-MM or YYYY-MM-DD
  exitLine: string | null;
  style: string;
  instruction: string;
  bio: ClientBioSegment[];
}

export interface PooledSeedSpec {
  clientCount: number;
  combinedFundsCents: number;
  standing: number;
}

export interface EraClientRosterFile {
  schema: string;
  version: number;
  era: number;
  openingCounts: {
    classroom: number;
    standard: number;
    hardcore: number;
  };
  pooledFlavor: string;
  pooledSeeds: {
    classroom: PooledSeedSpec;
    standard: PooledSeedSpec;
    hardcore: PooledSeedSpec;
  };
  clients: EraClientRosterRecord[];
}

export interface KeyClientBookAccount {
  id: string;
  joinedDate: string;
  closedDate: string | null;
  /** 0..100 relationship standing governed by Decision 94 Conduct Law */
  standing: number;
  /** Strictly segregated client cash — never commingled with firm cashCents */
  cashCents: number;
  holdings: Record<string, HoldingPosition>;
  ordersExecuted: number;
  commissionEarnedForFirmCents: number;
  activeOrder: ClientOrder | null;
  lastOrderIssuedDate: string | null;
  history: LedgerEntry[];
}

export interface PooledBookState {
  clientCount: number;
  combinedFundsCents: number;
  standing: number;
  flavor: string;
}

export interface ClientBookState {
  era: number;
  keyClients: KeyClientBookAccount[];
  pooled: PooledBookState;
  lastReconciledDate: string;
}

/* ==================== NEW ISSUES DESK (Decisions 231–240, Mockup 50) ==================== */

export type OfferingPopulationKind = "roster" | "offRoster" | "withdrawn";

export type OfferingAllotmentTerms =
  | { kind: "fixed"; shares: number }
  | { kind: "range"; minShares: number; maxShares: number; stepShares: number };

export interface OfferingStageRecord {
  id: string;
  date: string; // ISO YYYY-MM-DD
  kind: "fees" | "mark" | "outcome";
  label: string;
  amountCents: number;
}

export interface OfferingRecord {
  id: string;
  name: string;
  tradeLine: string;
  /** Matching pack CompanyRecord.id for roster arrivals; null for off-roster or withdrawn names */
  companyID: string | null;
  populationKind: OfferingPopulationKind;
  completes: boolean;
  offeringPriceCents: number;
  allotment: OfferingAllotmentTerms;
  roleLabel: string;
  announcementLeadDays: number;
  offeringDate: string; // ISO YYYY-MM-DD
  firstTradingDate: string | null; // ISO YYYY-MM-DD (roster arrivals only)
  withdrawalDate: string | null; // ISO YYYY-MM-DD (completes: false only)
  withdrawalNote: string | null;
  dateStanding: "exact" | "bounded";
  dateStandingNote: string | null;
  sourceNote: string;
  stages?: OfferingStageRecord[];
}

export interface OfferingDecisionRecord {
  offeringID: string;
  /** "firm" for the firm book, or a KeyClientBookAccount.id for a segregated client account */
  bookKey: string;
  action: "taken" | "passed";
  decisionDate: string;
  shares: number;
  costCents: number;
  settled: boolean;
  refunded: boolean;
  landedStageIds: string[];
  feesCollectedCents: number;
  standingValueCents: number;
}

export interface NewIssuesBookState {
  decisions: OfferingDecisionRecord[];
  lastReconciledDate: string;
}

/* ==================== VENTURE DESK & LEDGER (Decisions 49–77a, Mockups 23 & 32) ==================== */

export type VentureStageKind = "fees" | "mark" | "outcome";

export interface VentureCatalogStage {
  id: string;
  date: string; // ISO YYYY-MM-DD
  kind: VentureStageKind;
  label: string;
  amountCents: number;
}

export interface VentureCatalogRecord {
  id: string;
  title: string;
  instrumentLine: string;
  era: number;
  offerDate: string; // ISO YYYY-MM-DD
  closingDate: string; // ISO YYYY-MM-DD
  allottedCents: number;
  roleLabel: string;
  summary: string;
  sourceNote: string;
  stages: VentureCatalogStage[];
  carriesIntoNextEra?: boolean;
}

export interface VentureHoldingRecord {
  ventureID: string;
  pledgedDate: string;
  closed: boolean;
  committedCents: number;
  paidCents: number;
  owingCents: number;
  landedStageIds: string[];
  feesCollectedCents: number;
  settledOutcomeCents: number;
  standingValueCents: number;
  settled: boolean;
  carriedForward: boolean;
}

export interface VentureBookState {
  holdings: VentureHoldingRecord[];
  passedIds: string[];
  lastReconciledDate: string;
}

export interface VentureOffering {
  id: string;
  title: string;
  tradeLine: string;
  circularDate: string;
  resolutionDate: string;
  ticketCents: number;
  payoutCents: number;
  summary: string;
  status: "upcoming" | "offered" | "taken" | "passed" | "resolved";
}

export type MarketMood =
  | "Opening Week"
  | "Steady Tape"
  | "Bull Market"
  | "Exchange Panic"
  | "Depression Low"
  | "Bank Holiday"
  | "Measured Recovery";

export interface WeekNotice {
  date: string;
  kind:
    | "listing"
    | "dividend"
    | "action"
    | "delisting"
    | "event"
    | "client"
    | "venture"
    | "offering"
    | "tech";
  text: string;
}

export interface GameState {
  schemaVersion: 1;
  firmName: string;
  tier: StartingTier;
  startingCashCents: number;
  broker: BrokerAppearance;
  assistantId: AssistantId;
  dateIndex: number;
  currentDate: string;
  previousDate: string;
  stepMode: StepMode;
  cashCents: number;
  holdings: Record<string, HoldingPosition>;
  history: LedgerEntry[];
  weekNotices: WeekNotice[];
  cumulativeDividendsCents: number;
  cumulativeCommissionsPaidCents: number;
  cumulativeSalariesPaidCents: number;
  cumulativeClientCommissionsCents: number;
  tradesSettled: number;
  transLuxOwned: boolean;
  transLuxPurchasedDate: string | null;
  client: ClientAccount;
  venture: VentureOffering;
  /** Full-game Client Book (Muse era-clients roster + segregated key accounts + pooled book) */
  clientBook: ClientBookState;
  /** Full-game New Issues Desk book (Mockup 50, Decisions 231–240) */
  newIssuesBook: NewIssuesBookState;
  /** Full-game Staged Venture Desk & Venture Ledger book (opens empty at founding per Dec 24 ruling) */
  ventureBook: VentureBookState;
  lastPaperReadDate: string | null;
  seenEvents: string[];
  insolvent: boolean;
  eraComplete: boolean;
}

export interface TradePreview {
  companyID: string;
  side: "buy" | "sell";
  shares: number;
  priceCount: number;
  principalCents: number;
  commissionCents: number;
  commissionRateLabel: string;
  netCashDeltaCents: number;
  valid: boolean;
  reason: string | null;
}

export interface StepResult {
  state: GameState;
  weeksStepped: number;
  pausedByEvent: MarketEventRecord | null;
  newNewsPublished: boolean;
}
