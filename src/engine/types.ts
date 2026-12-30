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
  /**
   * The quotation unit this point's counts are denominated in — the
   * priceUnit of the pack segment the point stands in. Present on
   * century-merged data (Step 4 — Era Progression), where one merged
   * series crosses pack segments of different units; absent on a
   * single-era pack, whose points all read in the pack's own unit.
   */
  unit?: PriceUnit;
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
  /**
   * The pack's own benchmark or index series, as the data carries it
   * (Step 5 — Era Close). The nine trial packs carry none; the Era
   * Report Card reads this field and states the comparison the data
   * supports, never an invented one.
   */
  benchmarkSeries?: PackBenchmarkSeries | null;
  /**
   * The pack's own encyclopedia entries, in the content pack's
   * record form (Step 11 — Encyclopedia and Descriptions;
   * Decision 242's second carrier): an era pack can carry
   * entries of its own, standing over the book pack's by term.
   * Carried raw here and parsed by the encyclopedia loader at
   * index time. The nine trial packs carry none; the field
   * stands ready for the Data lane's writing program.
   */
  encyclopediaEntries?: unknown[];
}

export interface PackBenchmarkSeries {
  name: string;
  /** Index levels in hundredths of a point, by ISO date. */
  points: Array<{ date: string; levelHundredths: number }>;
}

export interface NewsItem {
  date: DateObject;
  kind: "market" | "company";
  headline: string;
  body: string;
  /**
   * The companies the dispatch names, as the deck file carries
   * them (Family 7 — the Reading Machine): the loaded type
   * dropped them before this build, as it once dropped the
   * descriptions' citations, and a company dispatch can only be
   * read at the desk whose book carries the name when the name
   * survives the load. Absent or empty reads as a market
   * dispatch, naming no company.
   */
  companies?: string[];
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
  /**
   * The record's citations, each in the standard format of
   * Decisions 55, 56, and 63 (Step 11 — Encyclopedia and
   * Descriptions): the descriptions file carries them on every
   * record, and the company surface states them under the
   * description, as the Flutter reference line's record carries
   * them. Before this step the loaded type dropped them, and
   * the citations the file carries never reached a surface.
   */
  citations: string[];
}

export interface CompanyDescriptionsFile {
  descriptions: CompanyDescriptionEntry[];
}

/**
 * One era's standing inside a loaded data set (Step 4 — Era
 * Progression): the pack segment the era owns, its first and last
 * trading Saturdays, and the quotation unit its price counts are
 * denominated in. A single-era load carries one segment; the
 * century load carries nine, and the changeovers read them.
 */
export interface EraSegment {
  era: number;
  packID: string;
  firstDate: string;
  lastDate: string;
  priceUnit: PriceUnit;
}

export interface LoadedEraData {
  pack: MarketPack;
  news: NewsDeck;
  descriptions: CompanyDescriptionsFile;
  /** Sorted union of every trading Saturday date (ISO YYYY-MM-DD) in the pack */
  dates: string[];
  /** The era segments this data set spans, in era order (Step 4 — Era Progression). */
  eraSegments: EraSegment[];
  companiesById: Record<string, CompanyRecord>;
  seriesById: Record<string, PricePoint[]>;
  actionsById: Record<string, CorporateActionEntry[]>;
  descriptionsById: Record<string, CompanyDescriptionEntry[]>;
  /** Muse-compiled Era client roster (`stocks-dynasty.era-clients` v1) */
  clientRoster: EraClientRosterFile;
  /**
   * The New Issues Desk's population (Step 9 — Population
   * Provenance): the packs' own offering records, converted from
   * the pack schema at load — population is data, and no offering
   * is authored or synthesized in engine code. An era whose pack
   * carries no offering records stands with an empty desk; the
   * verified population fills era by era (Decision 240).
   */
  offerings: OfferingRecord[];
  /**
   * The Venture Desk's population: the settled per-era venture
   * registers (public/data/eraN-ventures.json), normalized at load
   * (Step 9). Kept strictly separate from IPO offerings per
   * Decision 232.
   */
  ventureCatalog: VentureCatalogRecord[];
  /**
   * The loaded data's benchmark or index series (Step 5), read from
   * the pack as the data carries it. Null when no pack in the loaded
   * set carries a benchmark series — the standing of the nine trial
   * packs, and of the Era Report Card built on them.
   */
  benchmarkSeries?: PackBenchmarkSeries | null;
  /**
   * The Inner Circle registers by era (Step 8 — Social Books), loaded from
   * the bundled eraN-circle.json files beside the client rosters. An era
   * the loaded set carries no register for reads as an empty roster.
   */
  circleRosters: Record<number, CircleRosterFile>;
  /** The rival houses' registers by era (Step 8), loaded from the bundled eraN-rivals.json files. */
  rivalRosters: Record<number, RivalRosterFile>;
  /**
   * The true index series set (Step 10 — Instruments; Decisions
   * 136/137, 144, 145): index levels in hundredths of a point, by
   * ISO date, keyed by series id ("sp-500", "sp-100",
   * "nasdaq-100", "dow-jones-industrial-average"). The set belongs
   * to the Real World Data century alone — the century rule: the
   * two data sets never mix — so the Invented Century loaders
   * leave it standing null, and the index desk and the
   * exchange-traded funds stand announced and unpriced in
   * production. Tests inject a fixture set through this field,
   * the way the Era Close proofs inject a fixture benchmark
   * series. A morning reads the step dated on or before it and
   * no earlier than six days before it; a week the series does
   * not carry prices and settles nothing.
   */
  indexSeries?: Record<string, Array<{ date: string; levelHundredths: number }>> | null;
  /**
   * The encyclopedia entries the loaded packs carry of their
   * own (Step 11 — Encyclopedia and Descriptions; Decision
   * 242), parsed and merged in era order — a later era's pack
   * entry stands over an earlier one's by term, as a pack's
   * entries stand over the book pack's. The app layer merges
   * these over the book pack's entries to stand the one book
   * every encyclopedia surface reads. The nine trial packs
   * carry none, so the standing book is the book pack's alone.
   */
  encyclopediaBook: import("./encyclopedia").EncyclopediaEntryRecord[];
}

export type StartingTier = "Classroom" | "Standard" | "Hardcore";
export type StepMode = "weekly" | "monthly";
export type AssistantId = "mabel" | "elias" | "clara";

/* ==================== CHARACTER LIFE (Step 13; Decisions 12, 15, 35–40, 45–48, 89, 97, 111–171) ==================== */

export type CharacterGender = "woman" | "man" | "nonBinary";

/**
 * One character's player-chosen identity and look (Step 13 —
 * Character Life): the Flutter reference engine's
 * CharacterCustomization, carried entire. Background and style
 * fields are open strings so the option lists can grow without
 * a save format change; the curated lists stand in
 * engine/characters.ts. Customization is neither era-locked
 * (Decision 15) nor gender-locked (Decision 35).
 */
export interface CharacterCustomization {
  displayName: string;
  gender: CharacterGender;
  ethnicBackground: string;
  hairStyle: string;
  hairColor: string;
  /** The age the character carried into the tenure; the standing age is read off the calendar (Decision 38), never edited after creation. */
  ageYears: number;
  outfit: string;
}

/** One person in the office: the standing head broker or the standing assistant, with the year the tenure began. */
export interface OfficeCharacter {
  role: "headBroker" | "assistant";
  customization: CharacterCustomization;
  tenureStartYear: number;
}

/** One departed assistant in the dynasty's line: who left, at which era's close, under what heading, and for what happy reason (Decision 39). */
export interface AssistantDepartureRecord {
  closedEra: number;
  departedName: string;
  heading: string | null;
  reason: string;
  successorName: string;
}

/**
 * A changeover standing for the player's hand (Decisions 47,
 * 48): the era turn has seated its default successor people,
 * and the character design page stands open on them — the new
 * assistant to customize in full, and the head broker's seat
 * either retired (a full successor, the family descendant
 * offered first) or continuing (hair and outfit only,
 * Decision 38(b)). Confirming the page clears the standing;
 * the people seated at the turn stand until it is confirmed.
 */
export interface CharacterChangeover {
  closedEra: number;
  openedEra: number;
  date: string;
  brokerRetired: boolean;
  departedAssistantName: string;
  departureHeading: string | null;
  departureReason: string;
  arrivalHeading: string;
  /** True where the seated head broker successor is the family descendant offer of Decision 48. */
  descendantOffered: boolean;
}

export type TourStepId =
  | "enterFloor"
  | "board"
  | "setQuantity"
  | "buy"
  | "afterFill"
  | "portfolio"
  | "advanceWeek"
  | "closing";

/**
 * The first-trade walkthrough's standing for one firm (Step 13;
 * the tutorial build and the Small-Calls Clearance): where the
 * walk stands, and the facts its later lines speak — the
 * company chosen, the first fill and its commission. Settled
 * stands for declined, ended, and finished alike: a settled
 * tour is never offered again. The record rides the firm's own
 * save in this build (one record per firm, as the book keeps
 * them), where the reference keeps it in the app preferences
 * under the firm's id — the same per-firm seat, in this build's
 * storage form.
 */
export interface TourState {
  status: "offered" | "walking" | "settled";
  step: TourStepId;
  chosenCompanyName: string | null;
  filledCompanyName: string | null;
  filledShares: number;
  filledCommissionCents: number;
  /** True where the walk was taken up again on a return visit: the office carries pointer lines for the steps that live on other pages. */
  resumed: boolean;
}

/**
 * The firm's character book (Step 13 — Character Life): the
 * standing head broker and assistant as full characters, the
 * retired head brokers of the dynasty wall (Decision 46), the
 * departed assistants' line, the changeover standing for the
 * design page, and the tour's record. A save written before
 * this book stood carries none of it; the save door seats it
 * from the save's own standing fields — the portrait the save
 * carries and the assistant it names — with no cent moved.
 */
export interface CharacterLifeState {
  headBroker: OfficeCharacter;
  assistant: OfficeCharacter;
  retiredBrokers: OfficeCharacter[];
  departedAssistants: AssistantDepartureRecord[];
  pendingChangeover: CharacterChangeover | null;
  tour: TourState;
}

export interface BrokerAppearance {
  skinTone: "ivory" | "warm" | "bronze" | "deep";
  hairStyle: "parted" | "waves" | "bob" | "slick";
  hairColor: "espresso" | "chestnut" | "silver" | "raven" | "blond" | "red";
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
    | "training"
    | "delisting"
    | "client"
    | "venture"
    | "technology"
    | "bookkeeping"
    | "event";
  summary: string;
  cashDeltaCents: number;
}

/**
 * The last trade settled on a key client's account, in the
 * figures the trade itself settled at (Family 5 — The
 * Telephones; the recorded-lines ruling, Dec 29, 2026):
 * written by the one door every client trade settles
 * through, and read by the dispute step in the weeks after.
 * `basisCents` is the cost basis the trade itself moved —
 * what it added on a buy (principal and commission, as the
 * book carries them together), what it took out on a sale —
 * so an unwinding of part of the trade reads its own
 * figures pro-rata and no others. `disputeSettledOn` stands
 * null until a dispute over this trade has been heard and
 * settled, one way or the other; a settled dispute never
 * fires again.
 */
export interface ClientSettledTradeRecord {
  /** The account history entry the trade wrote (cb-trade-…). */
  id: string;
  /** The morning the trade settled (ISO YYYY-MM-DD). */
  date: string;
  companyID: string;
  side: "buy" | "sell";
  shares: number;
  principalCents: number;
  commissionCents: number;
  /** The cost basis the trade moved, in cents (see above). */
  basisCents: number;
  /** The morning a dispute over this trade was settled, or null where none has been. */
  disputeSettledOn: string | null;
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
  /**
   * The broker whose book this account stands in (Step 7 —
   * Staffing and Broker Pay; Decisions 34, 93): the roster id
   * of the serving broker, written only when the player seats
   * the account away from the head broker. Absent or null
   * reads as the head broker's book, so a book written before
   * the roster stood keeps its shape entire — every account
   * stood in the head broker's book then, and stands there
   * still until the player moves it.
   */
  brokerId?: string | null;
  /** 0..100 relationship standing governed by Decision 94 Conduct Law */
  standing: number;
  /** Strictly segregated client cash — never commingled with firm cashCents */
  cashCents: number;
  holdings: Record<string, HoldingPosition>;
  ordersExecuted: number;
  commissionEarnedForFirmCents: number;
  activeOrder: ClientOrder | null;
  lastOrderIssuedDate: string | null;
  /**
   * The last trade settled on this account, in its own
   * figures (Family 5 — The Telephones): written only when a
   * trade settles through the client door; absent or null
   * reads as no trade standing to be disputed, so a book
   * written before the recorded-lines ruling stood keeps its
   * shape entire — its older trades stand undisputed, as
   * they settled.
   */
  lastSettledTrade?: ClientSettledTradeRecord | null;
  /**
   * The account's settled trades standing inside the dispute
   * window (Bug Sweep 2, Ruling 3 — Gregory's ruling, Dec 29,
   * 2026): the record the dispute step reads, keeping every
   * trade the window still covers, oldest first, so a dispute
   * may reach any settled trade inside its own 28 days and
   * not the last alone. Written by the client door beside
   * `lastSettledTrade` (which stands as the record's latest
   * entry, for its standing readers), pruned as trades age
   * out of the window, and seated at the save door for a book
   * written before the record stood — its standing
   * `lastSettledTrade` becomes the record's single entry, so
   * no trade a save carries loses the window it stands in.
   * Absent reads through the standing `lastSettledTrade`, as
   * a book written before the ruling stood carries it.
   */
  settledTrades?: ClientSettledTradeRecord[];
  history: LedgerEntry[];
  /**
   * The account's exchange-traded fund standings (Step 10 —
   * Instruments; Decision 145): whole shares of a fund, keyed by
   * the fund's record id, at their cost. Written only when a
   * fund trade lands; absent reads as no fund standing, so a
   * book written before the desk stood keeps its shape entire.
   */
  etfHoldings?: Record<string, HoldingPosition>;
  /**
   * The account's standing in the First Index Investment Trust
   * (Step 10; Decision 135, choice 7): units in thousandths and
   * what they cost, written only by a placement at the window.
   * The fund is client-book furniture only — the firm's own
   * book never takes a position in it.
   */
  indexFund?: IndexFundHolding;
  /**
   * The morning the account's wire account opened beside the
   * advised account (Step 10; Decisions 146, 189): null or
   * absent reads as no wire account standing.
   */
  wireOpenedOn?: string | null;
  /**
   * The account's fractional standings at the wire (Step 10;
   * Decision 184): thousandths of a share by company id, dealt
   * at the wire only from January 29, 2020. Fractions never
   * transfer, and no other book reads this field.
   */
  wireFractionalMilliShares?: Record<string, number>;
}

/** One client's standing in the First Index Investment Trust (Step 10 — Instruments): units carried in thousandths, and what the units cost in cents, the window's load included. */
export interface IndexFundHolding {
  unitsMilli: number;
  costCents: number;
}

export interface PooledBookState {
  clientCount: number;
  combinedFundsCents: number;
  standing: number;
  flavor: string;
  /** The broker whose book the pooled book stands in, under the same discipline as a key account's seating (Step 7): written only when set; absent or null reads as the head broker's book. */
  brokerId?: string | null;
}

/**
 * One typed client confirmation standing on the office's desk
 * unsent (Tech Remedy Family 3 — the Selectric ruling; Gregory's
 * ruling, Dec 29, 2026): the confirmation of one client trade,
 * struck when the trade was worked while no machine of the
 * Selectric's class stood in the office, and standing at the
 * hand machines' pace until the weekly reconciliation sends it
 * into the client's own history, dated the Saturday it lands.
 * The trade itself settled entire on its own morning — money,
 * shares, and standing all stand where the trade door left
 * them; only the office's paper waits.
 */
export interface PendingClientConfirmation {
  /** The id the confirmation's history entry carries when it lands in the client's history. */
  id: string;
  /** The account the confirmation is owed to. */
  clientId: string;
  /** The morning the trade was worked and the confirmation struck (ISO YYYY-MM-DD). */
  struckDate: string;
  /** The confirmation's line, as it will stand in the client's history. */
  summary: string;
}

export interface ClientBookState {
  era: number;
  keyClients: KeyClientBookAccount[];
  pooled: PooledBookState;
  lastReconciledDate: string;
  /**
   * The confirmations standing unsent on the office's desk
   * (the Selectric ruling, above). Written only when set — a
   * book written before the ruling stood carries none, reads
   * as an empty desk, and gains the empty queue at the save
   * door, exactly as a key account's broker seating reads
   * absent as the head broker's book.
   */
  pendingConfirmations?: PendingClientConfirmation[];
}

/* ==================== INSTRUMENTS (Step 10; Decisions 121–135, 144–146, 155, 156, 167, 168, 183–185, 187, 189) ==================== */

/** Which side of a listed contract the firm stands on (Decisions 128, 135): the storage names are the reference build's own. */
export type OptionsSide = "long" | "short" | "longPut" | "shortPut";

/**
 * One standing listed-options position on the firm's own book
 * (Step 10 — Instruments; Decision 128): the underlying, the
 * strike in cents per share, the expiration month, the side,
 * and the count of whole contracts — one contract calls for
 * 100 shares. The premium of the whole position stands in
 * cents, as it stands; a written position's margin held and
 * covered standing stand on the record; a holder's contrary
 * instruction against Exercise by Exception stands where set
 * (Decision 135, choice 2).
 */
export interface OptionsPosition {
  companyID: string;
  strikeCents: number;
  expiryYear: number;
  expiryMonth: number;
  side: OptionsSide;
  contracts: number;
  premiumCents: number;
  openedOn: string;
  covered?: boolean;
  marginHeldCents?: number;
  exerciseByExceptionOff?: boolean;
}

/**
 * One standing index-options position on the firm's own book
 * (Step 10; Decision 144): cash-settled entire, the strike in
 * hundredths of an index point, the $100 multiplier standing
 * at settlement. A written position's cover stands as cash
 * escrow in `escrowCents` — never a holding of the underlying,
 * which cannot be held.
 */
export interface IndexOptionsPosition {
  contractSymbol: string;
  strikeHundredths: number;
  expiryYear: number;
  expiryMonth: number;
  side: OptionsSide;
  contracts: number;
  premiumCents: number;
  openedOn: string;
  escrowCents?: number;
  exerciseByExceptionOff?: boolean;
}

/**
 * The firm's instruments book (Step 10 — Instruments): the
 * listed options desk, the index options desk, and the firm's
 * own exchange-traded fund standings, in one book beside the
 * share holdings. Client-side instrument standings live on
 * the client accounts themselves (the index fund, the funds,
 * and the wire), under the Decision 98 wall. A save written
 * before this book stood carries none of it, and the door in
 * `ensureFullGameBooks` seats it empty — no cent moves.
 */
export interface InstrumentsState {
  options: OptionsPosition[];
  indexOptions: IndexOptionsPosition[];
  etfHoldings: Record<string, HoldingPosition>;
}

/* ==================== SOCIAL BOOKS (Step 8; Decisions 23, 84–88, 90, 99, 101) ==================== */

/** One investor of an era's Inner Circle register, as the bundled eraN-circle.json files carry him. */
export interface CircleInvestorRecord {
  id: string;
  name: string;
  pronoun: string;
  knownFor: string;
  connection: string;
  terms: string;
  counselCharacter: string;
  counselTopics: string[];
  affinityCompanies: string[];
  bridgesClients: string[];
  bridgesCircle: string[];
  marketRouteCompanies: string[];
  marketRouteLabel: string | null;
  spanStart: string; // YYYY-MM
  spanEnd: string; // YYYY-MM
  exitDate: string | null; // YYYY-MM-DD or YYYY-MM
  exitKind: string | null;
  exitLine: string;
  bio: Array<{ from: string; text: string }>;
  accountScaleBand: "era_defining" | "firm_shaping";
  temperament: "slow" | "measured" | "quick";
  contraryNote: string | null;
}

export interface CircleRosterFile {
  era: number;
  investors: CircleInvestorRecord[];
}

/** A member's holding, carrying the circle's urged-lot record beside the plain position (Decision 87): the shares bought on his counsel and their cost, settled pro-rata when any part of the position sells. */
export interface CircleHoldingPosition extends HoldingPosition {
  urgedShares: number;
  urgedCostCents: number;
}

/**
 * A circle member's segregated account (Decision 98's wall: the member's
 * cash is his own; only commissions cross to the firm). The `standing`
 * field carries the member's regard, under the client book's discipline.
 */
export interface CircleMemberAccount {
  id: string;
  joinedDate: string;
  closedDate: string | null;
  /** The serving broker, under the same discipline as a key account's seating (Step 7): absent or null reads as the head broker's book. */
  brokerId?: string | null;
  /** The member's regard, 0..100 (Decision 86). */
  standing: number;
  cashCents: number;
  holdings: Record<string, CircleHoldingPosition>;
  ordersExecuted: number;
  commissionEarnedForFirmCents: number;
  history: LedgerEntry[];
}

export type CounselAsk = "market" | "company" | "book";

/** One dealt counsel standing on a member's page (Decision 87): it stands fourteen days; working it or letting it lapse both land on his regard. */
export interface CounselOfferRecord {
  id: string;
  ask: CounselAsk;
  companyID: string;
  companyName: string;
  shares: number;
  priceCount: number;
  /** The price-unit multiplier of the pack the counsel was dealt under (Step 4's display law rides the record, as the key book's orders do). */
  priceUnitMultiplier: number;
  text: string;
  dealtOn: string;
  expiresOn: string;
  followedOn: string | null;
  ignoredOn: string | null;
  /** True where the investor's counsel runs contrary (the record's one ruled inversion): following it is heeding the warning — no ticket, no money moves. */
  inverted: boolean;
}

export interface CircleMemberState {
  investorId: string;
  /** The era register the member was met from. */
  era: number;
  metOn: string;
  account: CircleMemberAccount;
  counsels: CounselOfferRecord[];
}

export interface CircleBookState {
  /** The standing era whose register the book is dealing from. */
  era: number;
  /** The morning the firm's circle book opened — the founding morning of the book that stands; seasons survived read from it. */
  openedOn: string;
  members: CircleMemberState[];
  /** The morning each unmet investor's introduction first stood ready, keyed by investor id (Decision 88's delay watch). */
  meetableSince: Record<string, string>;
  /** The morning each withdrawn investor may be met again, keyed by investor id. */
  withdrawnUntil: Record<string, string>;
  /** The house each withdrawn introduction went to, keyed by investor id, where a rival was seated to name (Decision 88). */
  withdrawnTo: Record<string, string>;
  /** The month (YYYY-MM) last judged by the circle's monthly reconciliation; null until the first sight seats it silently. */
  lastMonthlyKey: string | null;
  /** The warmth this era's circle opened on, handed on by the era before (Decision 90); null where none came in. */
  warmthCarriedIn: number | null;
}

/** One member frozen into an Era Report Card record at the close (Step 8). */
export interface CircleMemberCloseSnapshot {
  name: string;
  regard: number;
  departed: boolean;
}

/** One rival house, as the bundled eraN-rivals.json registers carry it. The standing is the roster's authored repute and does not move in play (moving standings are Roadmap 1.3.x). */
export interface RivalHouseRecord {
  id: string;
  name: string;
  knownFor: string;
  standing: number;
}

export interface RivalRosterFile {
  era: number;
  houses: RivalHouseRecord[];
}

export type RivalInheritanceKind =
  | "circleDeclined"
  | "circleMissed"
  | "circleEmptied"
  | "pooledDrift"
  | "telephoneTurnedAway"
  | "brokerBookFollowed";

/** One inheritance the run has named (Decision 88): the moment an account or introduction went to another house, recorded in the street's own ledger. */
export interface RivalInheritanceRecord {
  date: string;
  kind: RivalInheritanceKind;
  subjectName: string;
  rivalId: string;
  count: number;
}

export interface RivalsState {
  seatedOn: string;
  /** The count chosen at the founding (Decision 23): none, or one through ten. */
  chosenCount: number;
  /** True where the street stands as it does because the save predates the founding choice — no street was called for, and none stands. */
  seatedFromStandingConfig: boolean;
  houses: RivalHouseRecord[];
  inheritances: RivalInheritanceRecord[];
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
  /**
   * The taken offering's own record, seated into the decision at
   * the taking (Step 9 — Population Provenance): a taken standing
   * carries its terms in the save, so it settles on the terms it
   * was taken under even where the desk's population later
   * changes. Absent on decisions recorded before Step 9; the load
   * door seats it for those from the terms of record.
   */
  offering?: OfferingRecord;
}

export interface NewIssuesBookState {
  decisions: OfferingDecisionRecord[];
  lastReconciledDate: string;
}

/* ==================== VENTURE DESK & LEDGER (Decisions 49–77a, Mockups 23 & 32) ==================== */

export type VentureStageKind = "fees" | "mark" | "outcome" | "closing";

/**
 * An election a venture stage presents at the desk (Decision 113):
 * an adjustment offered to the holders of a defaulted claim, to
 * take on its stated terms or to hold out against. Carried in the
 * register data entire (Step 9 — Population Provenance); the
 * desk's election machinery presents it at the Venture Desk and
 * waits for the firm's answer — the stage does not land
 * unanswered. Taking the offer stands the holding at
 * takenValueCents under takenNote's statement; holding out lands
 * the stage itself, at its own value under its own statement.
 */
export interface VentureElectionRecord {
  offerCopy: string;
  takenValueCents: number;
  takenNote: string;
}

export interface VentureCatalogStage {
  id: string;
  date: string; // ISO YYYY-MM-DD
  kind: VentureStageKind;
  label: string;
  amountCents: number;
  /** The stage's own statement in the era's voice, where the settled catalog record carries one (the ported loan records of Step 4 — Era Progression). */
  note?: string;
  /** The stage's own word for the Ledger's Stage Reached column, where the settled record carries one (the Young Loan's funding-bond stages read "Interest Funded"; its last reads "Closed"). */
  stageWord?: string;
  /** The election this stage presents, where the settled record carries one (Peru's, Decision 113) — data entire, presented by the desk's election machinery. */
  election?: VentureElectionRecord;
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
  /** The record's number in the research catalog (E1-01 and its kin), carried from the register (Step 9). */
  catalogRef?: string;
  /** The standing of the offer as the research carries it: "Documented" or "Construction" (Step 9). */
  offerStanding?: string;
  /** The standing of the outcome as the research carries it (Step 9). */
  outcomeStanding?: string;
}

export interface VentureHoldingRecord {
  ventureID: string;
  pledgedDate: string;
  closed: boolean;
  committedCents: number;
  paidCents: number;
  owingCents: number;
  landedStageIds: string[];
  /**
   * The stage whose election stands open on this holding,
   * awaiting the firm's answer at the desk (Decision 113). A
   * stage carrying an election does not land while it stands
   * here: the weekly reconcile raises it on the morning the
   * stage is crossed, and it clears when the firm takes the
   * offer or holds out. Absent on every holding with no
   * election standing — including every holding written before
   * the election machinery stood, whose crossed election stages
   * already landed on their holdout branch and stand as they
   * landed; there is nothing for the save door to seat.
   */
  pendingElectionStageId?: string;
  /**
   * Whether the assistant's announcement of the standing
   * election stands due on this holding (Peru's election
   * announcement — Gregory's ruling, Dec 29, 2026). The weekly
   * reconcile speaks her line in the week the election is
   * raised and records the field false — spoken, and never
   * spoken again for that election. A holding whose election
   * was raised before the announcement stood carries the field
   * absent; the save door seats it true on such a holding, so
   * the next reconcile speaks the line once for that election
   * too. Absent on every holding with no election standing.
   */
  electionAnnouncementDue?: boolean;
  feesCollectedCents: number;
  settledOutcomeCents: number;
  standingValueCents: number;
  settled: boolean;
  carriedForward: boolean;
  /**
   * The taken circular's own record, seated into the holding at
   * the pledge (Step 9 — Population Provenance): a taken standing
   * carries its terms in the save, so it settles on the terms it
   * was taken under even where the desk's population later
   * changes. Absent on holdings recorded before Step 9; the load
   * door seats it for those from the terms of record.
   */
  record?: VentureCatalogRecord;
}

/**
 * A venture pledge in the post (Family 6 — the Messages, Gregory's
 * ruling, Dec 29, 2026): the firm has accepted a venture circular
 * and sent its pledge by post, and the syndicate's written
 * confirmation has not yet reached the desk. The pledge seats as a
 * holding on its confirmation morning — the next Saturday — unless
 * the house holds the TWX teletypewriter, in which case no pledge
 * ever stands here: the confirmation stands written the week it is
 * sent and the participation seats at once. The record's own terms
 * ride the pledge, as a seated holding carries them (Step 9).
 */
export interface VenturePendingPledge {
  ventureID: string;
  /** The morning the firm sent its pledge. */
  pledgedDate: string;
  /** The Saturday morning the syndicate's written confirmation stands on the desk. */
  confirmationDate: string;
  record: VentureCatalogRecord;
}

export interface VentureBookState {
  holdings: VentureHoldingRecord[];
  /** Pledges sent by post whose confirmations have not yet reached the desk (Family 6); empty where every pledge rode the teletypewriter or the post has run out. Seated empty at the save door for saves written before it stood. */
  pendingPledges: VenturePendingPledge[];
  passedIds: string[];
  lastReconciledDate: string;
  /**
   * Lifetime venture totals (Step 5 — Era Close), maintained by the
   * weekly reconcile so an era's venture performance reads as a
   * difference of two standings — and so a Carry On liquidation,
   * which clears the holdings, cannot erase the era's venture
   * account with them.
   */
  cumulativeFeesCollectedCents: number;
  cumulativeOutcomesSettledCents: number;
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
    | "bookkeeping"
    | "tech";
  text: string;
}

/* ==================== BANKRUPTCY ROAD (Decisions 8, 98–106, 253–255) ==================== */

/**
 * One standing judgment of bankruptcy: the facts of the house as the
 * settlement left them on the morning of the judgment — the cash, the
 * firm's own holdings read at their sacrifice realization (Decision 104),
 * and the payroll owing in its two parts. The record keeps them so the
 * statement of the judgment survives the save.
 */
/**
 * One broker's payroll claim as a judgment's morning froze it
 * (Step 7 — Staffing and Broker Pay; Decision 105): the salary
 * owing and the commission-share owing standing on that
 * broker's own payroll line when the judgment landed. The
 * Carry On settlement reads the wage priority from these
 * claims, broker by broker — the window cut and the era cap
 * applied to each broker's own owing, never to the firm's
 * aggregate. A judgment written before the roster stood
 * carries no claims; its settlement reads the judgment's own
 * two owing figures as one claim in the head broker's name,
 * the single-line reading the road was built under.
 */
export interface WageClaim {
  brokerId: string;
  brokerName: string;
  /** Salary standing owing on this broker's line, in cents. */
  salaryOwedCents: number;
  /** Commission share standing owing on this broker's line, in cents. */
  shareOwedCents: number;
}

export interface BankruptcyJudgment {
  /** The morning the judgment landed: a step settlement's own morning. */
  judgedOn: string;
  /** The firm's cash on that morning, in cents. */
  cashCents: number;
  /** The firm's own holdings at that morning's prices, read at their sacrifice realization (Decision 104), in cents. */
  holdingsValueCents: number;
  /** The payroll salary standing owing, in cents. */
  salaryOwedCents: number;
  /** The fixture rent standing owing, in cents (Step 3 — Fixture Economics): the lease charges the settlements could not pay, read by the judgment beside the payroll owing. */
  leaseOwedCents: number;
  /** The payroll commission share standing owing, in cents: the sum of the roster's share owing parts (Step 7 — the share machinery stands on the roster now, and this part reads what it reads). */
  shareOwedCents: number;
  /** The per-broker claims the judgment froze, in roster order (Step 7; Decision 105): the Carry On wage priority reads them broker by broker. Absent on a judgment written before the roster stood. */
  wageClaims?: WageClaim[];
  /** Whether this judgment stands on the capital test (Decision 109, from 1943) rather than the payment test. Era 1 knows the payment test alone, so the reading stands false. */
  capitalTest: boolean;
  /** Whether this judgment CLOSES the firm (Decision 255): it found the firm with nothing left to settle with. */
  closesFirm: boolean;
}

/** One resolved failure in the firm's own record: the judgment and the road taken from it. */
export interface BankruptcyEvent {
  judgment: BankruptcyJudgment;
  resolvedOn: string;
  road: "carryOn" | "beginAgain";
}

/**
 * One firm's record of its failures (Decisions 8, 98–106, 253–255):
 * the payroll owing that stands unpaid, the grace watch the judgment
 * keeps on it (Decision 105's sitting: the one-further-settlement grace
 * watch stands as built — judgment falls at the SECOND unpayable
 * settlement; Decision 103 stands reversed and is no part of this
 * record), the judgment standing awaiting the player's choice, the
 * closing standing of a firm a judgment found empty, and the resolved
 * failures the firm carries.
 */
export interface BankruptcyState {
  /** The payroll salary standing owing, in cents: what the settlements could not pay. Since the roster stood (Step 7) this is the maintained sum of the roster's salary owing parts, kept so the road's reading stands where it always stood; the roster's own lines govern. */
  payrollOwedCents: number;
  /** The payroll commission share standing owing, in cents (Step 7): the maintained sum of the roster's share owing parts, read by the judgment beside the salary owing exactly as the lease owing is read. A record written before the roster stood carries none and reads zero. */
  shareOwedCents?: number;
  /** The morning the grace watch began, or null where no watch stands. */
  owingWatchSince: string | null;
  /** The settlement the watch had run through when it began: a further settlement must run past this morning before judgment can fall. */
  owingWatchSettledThrough: string | null;
  /** The judgment standing awaiting the player's choice of roads, or null. */
  pendingJudgment: BankruptcyJudgment | null;
  /** Whether a judgment has closed the firm (Decision 255): the new book is the only road from it. */
  closed: boolean;
  /** The resolved failures this firm carries, in the order they fell. */
  events: BankruptcyEvent[];
  /** The count of judgments this firm has taken (the Dynasty dimension's figure). */
  judgmentsTaken: number;
  /**
   * The house's standing election under the uniform net capital
   * rule (Decision 109, from September 1, 1975): "basic" reads the
   * rule's own standard — the 1,500 percent ceiling, the 800
   * percent of a house's first twelve months, and the $25,000
   * floor; "alternative" reads the elective standard the rule
   * offers in its place — net capital not less than the greater
   * of $100,000 or the era's percentage of aggregate debit items.
   * Absent on a record written before the election stood, and
   * reads "basic", the standard a house that never elected stands
   * under. The Ledger's capital-rule seat sets it, from the
   * uniform rule's morning (Gregory's ruling, Dec 28, 2026, on
   * the bug sweep's second finding — the field stood read and
   * written nowhere); the election stands until the house
   * changes it, and each January's computation reads the
   * election then standing.
   */
  capitalStandardElection?: "basic" | "alternative";
}

/**
 * The fixture book (Step 3 — Fixture Economics; Decision 107's
 * technology pass settlements, Decisions 193 and 194): the monthly
 * lease settlement's own record. The ticker service stands leased
 * from the founding morning at $25.00 a month, stepping to $30.00
 * at the Western Union black-box conversion of January 1, 1930;
 * a taken fixture lease (the Trans-Lux projection service at
 * $50.00 a month) charges beside it. Charges fall due for whole
 * months after the anchor, settle after the payroll in the era
 * order (wages before rent), and what the cash cannot cover
 * stands owing — stated in the house book, never hidden, never
 * forgiven, and read by the bankruptcy road beside the payroll
 * owing. A run of settlements closing with rent still owing ends
 * the taken leases (Decision 194); the ticker service, a standing
 * service and not a lease the firm took, stands outside the
 * cut-off entire.
 */
export interface FixtureState {
  /** The morning the fixture leases stand settled through (the anchor): charges fall due for the whole months after it, and it advances by exactly the months each settlement covers. */
  leaseSettledThrough: string;
  /** Fixture rent standing owing, in cents: what the settlements charged and the cash could not cover. */
  leaseOwedCents: number;
  /** Consecutive monthly settlements that closed with rent still owing (Decision 194's run toward the cut-off). */
  leaseUnpaidRun: number;
  /** Total fixture rent ever paid, in cents. */
  cumulativeLeasePaidCents: number;
}

/**
 * One taken node of the Technology Tree (Step 6 — Technology
 * Tree; Decisions 188–230): the node's id in the register
 * (src/data/techTree.ts), the morning it was taken, and the
 * seats standing on it — one on every single taking, and the
 * standing count on a per-seat service (Decisions 190, 200,
 * 222), capped by the desks the room holds. The node's terms
 * stand in the register entire; the holding carries only what
 * the taking itself made.
 */
export interface TechHolding {
  nodeId: string;
  /** The morning the node was taken (ISO YYYY-MM-DD). A per-seat service's later seats keep the first seat's morning; the rent reads on the seats that stand. */
  takenDate: string;
  /** The seats standing on the holding: 1 on every single taking. */
  seats: number;
}

/**
 * The firm's standing on the Technology Tree (Step 6): the
 * nodes it has taken, in the order it took them. The fixture
 * book above carries the leases' money (anchor, owing, run,
 * paid); this book carries the takings themselves. The two
 * Era 1 standings the older fields name — the Trans-Lux lease
 * and the radio purchase — stand in this book as the
 * 'trans-lux' and 'radio-console' holdings, and the older
 * fields read as their synced view, kept for the room and
 * the ledger that already read them.
 */
export interface TechTreeState {
  holdings: TechHolding[];
}

/**
 * The firm's Back Office book (Tech Remedy Family 10 —
 * Gregory's rulings, Dec 29, 2026). Settlements are work with
 * a volume: in the strained weeks the record names — the
 * paperwork crisis of 1968–70 above all — a house without
 * processing capacity watches its firm settlements stand over
 * in the backlog, struck on the book but not landed in the
 * cash, until a week the office can clear them. And the
 * regulated eras' records examinations read the firm's books:
 * the settlements' companion record stands here entire.
 */
export interface BackOfficeState {
  /** Firm settlement cash struck on the book but standing over in the backlog, in cents: dividends, cash in lieu, and delisting settlements of the firm's own book. Client money never stands here (Decision 98). */
  pendingSettlementCents: number;
  /** The dividends part of the standing-over settlements, in cents: the lifetime dividends counter reads it only when the money lands. */
  pendingDividendsCents: number;
  /** The realized-gains part of the standing-over settlements, in cents, on the same landing rule. */
  pendingRealizedCents: number;
  /** The morning the standing-over settlements were first struck (ISO YYYY-MM-DD), or null where the backlog stands empty. */
  pendingSettlementSince: string | null;
  /** Every week that closed with settlements standing over, lifetime. */
  backlogWeeks: number;
  /** The last examination year the firm has stood, or null where none has stood. The examination clock: written only when set on a book the door seats. */
  lastExaminationYear?: number | null;
  /** Every records examination the firm has stood, lifetime. */
  examinationsStood: number;
  /** Every examination that closed with no findings, lifetime. */
  examinationsClean: number;
  /** An examination fine assessed and not yet paid, in cents: paid from the house cash as it stands at the weekly settlements, never from client money (Decision 98). */
  examinationFineOwedCents: number;
}

/**
 * One entry standing posted in error in the firm's books (the
 * Bookkeeping Machines remedy; Gregory's ruling, Dec 29, 2026):
 * a real journal entry of the month the closing figured, whose
 * hand-posted figure differs from the figure the cash settled
 * on. The record names the entry and both figures; the journal
 * itself is never rewritten — the entry stands as posted until
 * the house posts the correction the assistant prepared. No
 * cent of the firm's cash ever stands on the posted figure.
 */
export interface PendingMisposting {
  /** The journal entry's own id, as it stands in the history. */
  entryId: string;
  /** The entry's own morning (ISO YYYY-MM-DD). */
  entryDate: string;
  /** The entry's own summary, carried so the Ledger can name it entire. */
  entrySummary: string;
  /** The figure the entry stands posted at, signed cents: the error. */
  postedCents: number;
  /** The figure the cash settled on, signed cents: the truth of the entry. */
  trueCents: number;
  /** The month the closing figured when the error was found, "YYYY-MM". */
  monthKey: string;
  /** The era the figured month stood in: the statement the error can hold back is that era's. */
  era: number;
  /** The closing morning the assistant's figuring found it (ISO YYYY-MM-DD). */
  foundDate: string;
}

/** The standing era's bookkeeping tally: the closings judged in it, and the errors of its months the house has corrected. Reset as the eras turn. */
export interface BookkeepingEraTally {
  era: number;
  /** The monthly closings judged in the era so far. */
  monthsFigured: number;
  /** The mispostings of the era's months the house has posted corrections for. */
  slipsCorrected: number;
}

/**
 * The firm's bookkeeping book (the Bookkeeping Machines remedy;
 * Gregory's ruling, Dec 29, 2026): the monthly closing's whole
 * clock and standing. The closing is figured work — by machine
 * where a bookkeeping machine of the family's register stands
 * in the office, by hand where none does, and a hand-figured
 * closing can find an entry posted in error. Seated at the
 * founding and at the save door for saves written before the
 * book stood, with the seated month the save's own, so no firm
 * is ever figured for a month behind itself.
 */
export interface BookkeepingState {
  /** The month the closing stands seated at, "YYYY-MM": the closing's whole clock, as the capacity judgment's month key is its own. Null only before the door seats it. */
  lastJudgedMonthKey: string | null;
  /** The entry standing posted in error, or null where the books foot. One stands at a time: while one stands, the office watches the books and no second error is found. */
  pendingMisposting: PendingMisposting | null;
  /** Every monthly closing the book has judged, lifetime. */
  closingsFigured: number;
  /** Every misposting the closings have found, lifetime. */
  slipsLanded: number;
  /** Every correction the house has posted, lifetime. */
  slipsCorrected: number;
  /** The standing era's tally, read by the era's figured statement at its close; null where no closing has been judged under this book. */
  eraTally: BookkeepingEraTally | null;
}

/**
 * An era's figured annual statement, frozen with its Era
 * Report Card record (the Bookkeeping Machines remedy): the
 * statement the era's statement machine strikes from the
 * era's books at the close. It stands where the machine stood
 * in the office at the close and the era's books foot; it
 * stands withheld where the machine stood but an entry of the
 * era's months stands posted in error, uncorrected; and no
 * statement stands — the record reads hand-figured — where no
 * statement machine stood. A record frozen before the remedy
 * stood carries no statement field and its card keeps the
 * plain standing it was frozen under.
 */
export interface EraFiguredStatement {
  standing: "stands" | "hand-figured" | "withheld";
  /** The register id of the machine the era's statement is struck by. */
  machineId: string;
  /** That machine's register name, as the card prints it. */
  machineName: string;
  /** The closings judged in the era, where the book's tally covers the era; null where none stands to read. */
  monthsFigured: number | null;
  /** The era's mispostings the house corrected, on the same reading as the months. */
  slipsCorrected: number | null;
  /** Where the statement stands withheld: the uncorrected entry's own summary. */
  withheldEntrySummary: string | null;
  /** Where the statement stands withheld: the month that entry was figured in, "YYYY-MM". */
  withheldMonthKey: string | null;
}

/** One week's work in a broker's own record (Decision 262): the orders the broker settled that week, on the clients' accounts and on the firm book apart, and the gross commissions the client work earned the firm. */
export interface BrokerWeekActivity {
  /** The morning the week's work settled on (ISO YYYY-MM-DD). */
  date: string;
  /** Every order the broker settled that week, client and firm together. */
  ordersWorked: number;
  /** The orders settled on the broker's seated client accounts. */
  clientOrdersWorked: number;
  /** The orders settled on the firm book under the player's assignment. */
  firmOrdersWorked: number;
  /** The gross commissions the broker's client trades earned the firm that week, in cents: the figure the broker's one-third share reads at the payroll. The firm book's trades earn no commission — the firm pays theirs — and stand counted in orders alone. */
  commissionEarnedCents: number;
}

/**
 * A broker's running record of the broker's own work
 * (Decision 262): the lifetime tallies of the autonomy the
 * ruling grants, and the recent weeks' lines the Ledger's
 * Staffing tab carries. Written only when set — a roster
 * entry written before the brokers worked their books
 * carries none, reads as an empty record, and gains the
 * record entire at the save door, exactly as a key
 * account's broker seating reads absent as the head
 * broker's book.
 */
export interface BrokerActivityRecord {
  /** Every order the broker has settled by the broker's own hand, lifetime. */
  ordersWorked: number;
  /** The lifetime orders settled on client accounts. */
  clientOrdersWorked: number;
  /** The lifetime orders settled on the firm book. */
  firmOrdersWorked: number;
  /** The lifetime gross commissions the broker's client trades earned the firm, in cents. Trades the player works on the broker's accounts are the player's work and stand outside this record entire — they accrue to the pay tally, never to the record of the broker's own hand. */
  commissionEarnedCents: number;
  /** The last morning the broker settled an order, or null where the broker has never worked. */
  lastWorkedDate: string | null;
  /** The recent weeks' work, newest first, kept to a standing count of weeks so the record a century carries stays one size. */
  weeks: BrokerWeekActivity[];
}

/**
 * One broker on the firm's roster (Step 7 — Staffing and
 * Broker Pay; Decisions 34, 93, 105): the head broker first,
 * then each broker the firm has hired, in the order they
 * joined. Each broker is a payroll line of their own — the
 * weekly settlement pays every line at the standing wage and
 * the share of its own book, and what the cash cannot cover
 * stands owing on the line, in its salary and share parts.
 */
export interface StaffBroker {
  /** The broker's stable id: "head-broker" for the head broker; a hired broker's candidate id. */
  id: string;
  /** The broker's name, as the office prints it. The head broker stands under his office style — this build takes no broker's name at the founding, the firm name being the player's naming act. */
  name: string;
  /** Whether this entry is the firm's head broker — the founding entry of every roster, and the book every account stands in until hires divide it. */
  isHeadBroker: boolean;
  /** The morning the broker joined the roster: the founding morning for the head broker, the hiring's morning for a hire. */
  hiredOn: string;
  /** The gross commissions this broker's book has produced since the last settlement, in cents: the tally the settlement pays the share on, written at the working of each client order on an account the broker serves, and read to zero at each settlement — settled into pay or into owing, never carried twice. */
  periodCommissionCents: number;
  /** Salary that fell due at settlements the firm's cash could not cover, in cents: carried as owing on this line, and paid first at the next settlement, ahead of the period's own share. */
  salaryOwedCents: number;
  /** Commission share that fell due at settlements the firm's cash could not cover, in cents: carried as owing beside the salary, and paid after salary — wages before the split, the era's own order. */
  shareOwedCents: number;
  /**
   * Whether the player has assigned this broker to work the
   * firm book as well as the broker's own client book
   * (Decision 262): the ruling's one player-set control over
   * the brokers' autonomy. Written only when set — absent
   * or false reads as unassigned, so a roster written before
   * the ruling stood keeps its shape entire, and the save
   * door seats the written false on every broker it finds
   * without one. The head broker never carries the
   * assignment: the firm book is the head broker's own hand,
   * which is the player's.
   */
  firmBookAssigned?: boolean;
  /**
   * The broker's running record of the broker's own work
   * (Decision 262). Written only when set, under the same
   * discipline as the assignment above: absent reads as an
   * empty record, and the save door seats the empty record
   * on every broker it finds without one.
   */
  activity?: BrokerActivityRecord;
  /**
   * The broker's seasoning (Staff Competition and Skills —
   * Gregory's directive, Dec 29, 2026): the grade of skill
   * the broker stands at, 0 through 5, read where the game
   * already reads a broker — the key clients the broker
   * serves well (the capacity judgment) and the orders the
   * broker's own hand works in a week (Decision 262).
   * Written only when set, under the discipline of the
   * fields above: absent reads as the first grade, and the
   * save door seats the written 0 on every broker it finds
   * without one. The head broker's grade never moves: the
   * head broker is the player's own figure, and the market
   * this record serves does not reach the house itself.
   */
  skillLevel?: number;
  /**
   * The weeks the broker has stood on the roster as the
   * staff market's step has counted them (Gregory's
   * directive, Dec 29, 2026): the service road's own clock —
   * seasoning grows out of it, and no demand is dealt to a
   * broker before the street has had time to see the
   * broker's work. Written only when set: absent reads as
   * no weeks counted, and the save door seats the written 0.
   */
  serviceWeeks?: number;
  /**
   * The grades of seasoning the firm has bought for this
   * broker outright (Gregory's directive, Dec 29, 2026):
   * the training road — the player pays to quicken an
   * upgrade, and the grade stands from the purchase,
   * whatever the service clock has reached. The field
   * COUNTS the grades training bought (Bug Sweep 2, B-7):
   * one for each purchase, never the grade the broker
   * stands at, which the service road may have earned in
   * part. The grade itself stands on skillLevel, which the
   * purchase writes at the act. Written only when set:
   * absent reads as none bought, and the save door seats
   * the written 0.
   */
  trainedLevels?: number;
  /**
   * The weekly salary this broker stands engaged at where a
   * demand has been met (Gregory's directive, Dec 29, 2026):
   * the agreed terms, read by the weekly payroll settlement
   * in place of the pay rule's wage for this broker alone —
   * through the standing pay machinery, no side channel, so
   * what falls due, what stands owing, and what the
   * bankruptcy road reads are the settlement's own figures
   * as they always are. Written only when set: absent or
   * null reads as the pay rule's wage, and the save door
   * seats the written null on every broker it finds without
   * one.
   */
  agreedWeeklySalaryCents?: number | null;
  /**
   * The demand standing against this broker, where one
   * stands (Gregory's directive, Dec 29, 2026): another
   * house's offer, and the wage the broker asks this house
   * to meet. Written only when set: absent or null reads as
   * no demand standing, and the save door seats the written
   * null.
   */
  standingDemand?: BrokerDemand | null;
}

/**
 * One demand standing against one broker (Staff Competition
 * and Skills — Gregory's directive, Dec 29, 2026): another
 * house has made the broker an offer, and the broker lays it
 * in front of the player. Meet the wage and the broker stays
 * on the agreed terms; refuse it, or let it stand unanswered
 * past its morning, and the broker takes the offer and goes.
 */
export interface BrokerDemand {
  /** The weekly salary the broker asks the house to meet, in cents: the broker's standing wage under the pay law, raised by the market's premium — the demand's size keyed to the era's wage law, as the directive settles it. */
  demandedWeeklySalaryCents: number;
  /** The offering house's id where a rival stands seated on the street, or null where the offer comes from a house the street has not seated: the departure, where it lands, is named to this house under Decision 88. */
  rivalId: string | null;
  /** The offering house's name as the week's notices print it: the seated house's name, or "another house" where none stands seated. */
  houseName: string;
  /** The morning the demand was laid in front of the player. */
  presentedOn: string;
  /** The morning the demand lapses: unanswered at that morning's staff-market step, the broker takes the offer. */
  deadlineDate: string;
}

/**
 * One candidate the street has taken (Staff Competition and
 * Skills — Gregory's directive, Dec 29, 2026): the hiring
 * pool is a market, not a shelf, and a candidate the player
 * passed on may stand at a rival house when next looked for.
 * The board derives from the pool less the roster and less
 * this record, so a taken candidate is never offered again.
 */
export interface StaffMarketTaking {
  /** The candidate's stable id: the pool's own id, which hiring would have made the roster id. */
  candidateId: string;
  /** The candidate's name, as the office prints it. */
  candidateName: string;
  /** The taking house's id where a rival stands seated, or null where the street seated none. */
  rivalId: string | null;
  /** The taking house's name as the week's notices print it. */
  houseName: string;
  /** The morning the taking was dealt. */
  takenOn: string;
}

/**
 * The firm's roster (Step 7): every broker on staff, in
 * roster order — the head broker first, then the hires in the
 * order they joined. The payroll settles in this order, the
 * wage priority reads in this order, and the House standing
 * counts this book.
 */
export interface StaffingState {
  brokers: StaffBroker[];
  /**
   * The candidates the street has taken out of the pool
   * (Gregory's directive, Dec 29, 2026). Written only when
   * set: absent reads as none taken, and the save door
   * seats the empty record on a roster it finds without
   * one, so no candidate a save's own past took is offered
   * back by the seating.
   */
  marketTaken?: StaffMarketTaking[];
}

/**
 * The founding data-set selection (Decision 257, as amended at the
 * selection surface by Decision 257's own terms): the Invented
 * Century stands selectable; Real World Data stands named and
 * visible, not selectable, until line 0.20.x lands its verified
 * packs on the same chains. The state carries the selection so the
 * machinery underneath stays ready for that landing.
 */
export type DataSetId = "invented-century" | "real-world";

export interface GameState {
  schemaVersion: 1;
  /** The data set the firm was founded on (Decision 257). Saves written before the selection stood read as the Invented Century, the only set that has ever run. */
  dataSetId: DataSetId;
  /**
   * The pack sequence the save carries (Decision 253, its
   * letter built on Gregory's ruling of Dec 28, 2026): the
   * ordered identities of the data set's packs as the game has
   * loaded them along the chain to the save's own morning —
   * every era segment whose first morning has come, in era
   * order. Seated at the founding, kept standing by the weekly
   * step, and seated at the save door for a save written before
   * the field stood, derived there from the save's own date
   * against the standing chain — such a save gains exactly the
   * sequence its date implies. The restore checks the carried
   * sequence against the standing chain (checkPackSequence,
   * at the door's side in marketEngine): a save whose sequence
   * disagrees is refused in the open. Absent only on a save
   * written before this build, and only until the door seats it.
   */
  packSequence?: string[];
  /**
   * The firm's negotiated commission standing, as a percent of the
   * old fixed schedule's last form (Decision 133): 100 stands for
   * the schedule itself. Read only from May 1, 1975, when fixed
   * minimums end and rates are negotiated; before that morning the
   * schedule is the rate and this standing is not read. The
   * documented range runs from 40 (the discount floor) to 120 (the
   * full-service ceiling), both TUNING ends under Decision 133.
   */
  commissionRatePercent: number;
  firmName: string;
  tier: StartingTier;
  startingCashCents: number;
  broker: BrokerAppearance;
  assistantId: AssistantId;
  /**
   * The character book (Step 13 — Character Life): the standing
   * people of the firm as full characters. The two fields above
   * stand as the founding views the older surfaces read — the
   * head broker's portrait bundle and the assistant's sprite
   * seat — kept in step with this book at every seating; the
   * book governs names, ages, succession, and the tour.
   */
  characters: CharacterLifeState;
  dateIndex: number;
  currentDate: string;
  previousDate: string;
  stepMode: StepMode;
  cashCents: number;
  holdings: Record<string, HoldingPosition>;
  history: LedgerEntry[];
  weekNotices: WeekNotice[];
  /**
   * The player-act notices carried into the next Morning
   * Paper (Bug Sweep 2, Ruling 7 — Gregory's ruling, Dec
   * 30, 2026): an act taken between advances — training
   * bought, a demand met or refused, a technology taken or
   * let go — writes its notice here beside the week's
   * store, and the weekly assembly stands the carry at the
   * head of the new week's notices and clears it, so the
   * paper — the store's only reader, opening only at an
   * advance — prints in the next edition a line the act's
   * own week never opened with. Absent on a save written
   * before the carry stood, it reads as an empty carry and
   * seats so at the save door: no notice is invented for an
   * act behind the save.
   */
  carriedActNotices?: WeekNotice[];
  cumulativeDividendsCents: number;
  cumulativeCommissionsPaidCents: number;
  cumulativeSalariesPaidCents: number;
  cumulativeClientCommissionsCents: number;
  tradesSettled: number;
  transLuxOwned: boolean;
  /** The morning the Trans-Lux lease was taken, or null where the service stands unleased. The service is a lease at $50.00 a month (Step 3 — Fixture Economics), never a purchase. */
  transLuxLeasedSince: string | null;
  /** The fixture book: the monthly lease settlement's anchor, owing, unpaid run, and paid totals (Step 3 — Fixture Economics). */
  fixtures: FixtureState;
  /** The Technology Tree book (Step 6 — Technology Tree; Decisions 188–230): every node the firm has taken, in taking order. The Trans-Lux and radio standings above read as this book's synced view of its 'trans-lux' and 'radio-console' holdings. */
  techTree: TechTreeState;
  /** The bookkeeping book (the Bookkeeping Machines remedy; Gregory's ruling, Dec 29, 2026): the monthly closing's clock, the entry standing posted in error where one stands, and the tallies the era's figured statement reads. Seated at the founding and at the save door for saves written before it stood. */
  bookkeeping: BookkeepingState;
  /** Whether the firm holds the radio console: a single purchase of $150.00 from January 1, 1931, permanent once bought (Decision 193). */
  radioOwned: boolean;
  /** The morning the radio console was bought, or null. */
  radioPurchasedDate: string | null;
  /** The firm's roster of brokers (Step 7 — Staffing and Broker Pay; Decisions 34, 93): the head broker and every hire, each a payroll line of their own. */
  staffing: StaffingState;
  /**
   * The month the capacity judgment stands seated at, as
   * "YYYY-MM" (Decision 34): the judgment's whole clock, seated
   * at the founding and read in the weekly step's chain. Written
   * only when set — a save written before the judgment stood
   * carries none, reads as unseated, and seats its standing
   * month silently at the save door, so no firm is ever judged
   * for a month behind itself.
   */
  lastCapacityMonthKey?: string | null;
  /**
   * The morning the brokers last worked their books, as
   * "YYYY-MM-DD" (Decision 262): the autonomy step's whole
   * clock, as the capacity judgment's month key is its own —
   * a morning already worked is never worked twice, however
   * the state reaches the step. Written only when set: a
   * save written before the ruling stood carries none, reads
   * as never worked, and seats the mark at the save door —
   * null, the honest never — so no week behind a save is
   * worked behind its back.
   */
  lastBrokerWorkDate?: string | null;
  /**
   * The standing guard's clock (Family 11 of the tech-remedy
   * walk; Gregory's ruling, Dec 29, 2026): the last morning
   * the weekly step read for one of the era's security
   * attempts, under the same discipline as the brokers'
   * work's clock — a morning already read is never read
   * twice. Written only when set: a save written before the
   * ruling stood carries none, reads as never read, and seats
   * the mark at the save door — null, the honest never — so
   * no week behind a save is read behind its back.
   */
  lastSecurityAttemptDate?: string | null;
  /**
   * The player's standing instructions on the firm book (Family 8 —
   * the Routing Line; the Algorithmic Trading node): the rules the
   * machine works week by week, in the order the player set them.
   * Written only when set — a save written before the routing line
   * stood carries none, reads as no instructions standing, and
   * gains the empty book at the save door, so no rule is invented
   * behind the player's back and no name is worked that the player
   * did not name.
   */
  standingInstructions?: StandingInstruction[];
  /**
   * The morning the machine last worked the standing instructions,
   * as "YYYY-MM-DD" (Family 8): the instruction step's whole clock,
   * as the worked mark is the autonomy step's — a morning already
   * worked is never worked twice. Written only when set: a save
   * written before the routing line stood carries none, reads as
   * never worked, and seats the mark at the save door — null, the
   * honest never.
   */
  lastInstructionWorkDate?: string | null;
  /**
   * The staff market's clock (Staff Competition and Skills —
   * Gregory's directive, Dec 29, 2026): the last morning the
   * weekly step read the market — the brokers' service and
   * seasoning, the demands the street dealt, the departures
   * it settled, and the pool's takings at the month's turn —
   * under the same discipline as the brokers' work's clock:
   * a morning already read is never read twice. Written only
   * when set: a save written before the directive stood
   * carries none, reads as never read, and seats the mark at
   * the save door — null, the honest never — so no week
   * behind a save is read behind its back.
   */
  lastStaffMarketDate?: string | null;
  /** Full-game Client Book (Muse era-clients roster + segregated key accounts + pooled book) */
  clientBook: ClientBookState;
  /** The firm's Inner Circle book (Step 8 — Social Books; Decisions 84–88, 90): one book across the century, its members keyed by their era registers' ids. Member money is segregated under the Decision 98 wall — only commissions cross to the firm. */
  circle: CircleBookState;
  /** The rival houses' book (Step 8; Decisions 23, 88): the street as dealt at the founding, standing for the run, with every inheritance the run has named. */
  rivals: RivalsState;
  /** Full-game New Issues Desk book (Mockup 50, Decisions 231–240) */
  newIssuesBook: NewIssuesBookState;
  /** Full-game Staged Venture Desk & Venture Ledger book (opens empty at founding per Dec 24 ruling) */
  ventureBook: VentureBookState;
  /** The firm's instruments book (Step 10 — Instruments): the listed options desk, the index options desk, and the firm's own fund standings. Seated empty at the founding and at the save door for saves written before it stood. */
  instruments: InstrumentsState;
  /**
   * The firm's Back Office book (Tech Remedy Family 10 —
   * Gregory's rulings, Dec 29, 2026): the settlements standing
   * over in the backlog, the examinations the firm has stood,
   * and any examination fine still owing. Written only when
   * set — a save written before the back office stood carries
   * none, reads as an empty book, and gains the book entire at
   * the save door, its examination clock seated at the last
   * examination year behind its own morning, so no firm is
   * examined for a year behind itself.
   */
  backOffice?: BackOfficeState;
  lastPaperReadDate: string | null;
  seenEvents: string[];
  /** The firm's bankruptcy record (Decisions 8, 98–106, 253–255): owing, grace watch, standing judgment, closing, and resolved failures. */
  bankruptcy: BankruptcyState;
  /** Lifetime realized gains on the firm's own book (Step 5 — Era Close). */
  cumulativeRealizedGainsCents: number;
  /** The standing era's opening snapshot; the era's figures read as differences from it (Step 5 — Era Close). */
  eraBaseline: EraBaseline;
  /** Frozen Era Report Card records, in the order the eras closed (Step 5 — Era Close). */
  eraCloseRecords: EraCloseRecord[];
  eraComplete: boolean;
}

export interface EraPooledSnapshot {
  clientCount: number;
  fundsCents: number;
  standing: number;
}

/**
 * The opening snapshot of the standing era (Step 5 — Era Close),
 * seated at the founding, at each changeover, and at a Begin Again
 * checkpoint. Every era figure on the Era Report Card is a
 * difference between the closing state and this snapshot, so the
 * eras tile exactly and their figures sum to the century's.
 */
export interface EraBaseline {
  era: number;
  openingDate: string;
  cashCents: number;
  holdingsValueCents: number;
  holdingsCostBasisCents: number;
  netWorthCents: number;
  realizedGainsCents: number;
  dividendsReceivedCents: number;
  clientCommissionsEarnedCents: number;
  ventureFeesCollectedCents: number;
  ventureOutcomesSettledCents: number;
  pooled: EraPooledSnapshot;
}

/** The benchmark standing an era's card carries, read from the pack's own series. */
export interface BenchmarkStanding {
  name: string;
  openingLevelHundredths: number;
  closingLevelHundredths: number;
}

/**
 * A closed era's frozen accounting (Step 5 — Era Close). Frozen at
 * the close from the engine's own books and never recomputed;
 * closed eras read their records entire.
 */
export interface EraCloseRecord {
  era: number;
  spanFirstDate: string;
  spanLastDate: string;
  openingDate: string;
  closingDate: string;
  /** True when the era closed because the firm took the Begin Again road at a judgment. */
  closedByJudgment: boolean;
  judgmentDate: string | null;
  openingCashCents: number;
  closingCashCents: number;
  openingHoldingsValueCents: number;
  closingHoldingsValueCents: number;
  openingNetWorthCents: number;
  closingNetWorthCents: number;
  realizedGainsCents: number;
  /** Holdings value over cost basis at the close; may stand negative. */
  unrealizedGainAtCloseCents: number;
  dividendsReceivedCents: number;
  clientCommissionsEarnedCents: number;
  ventureFeesCollectedCents: number;
  ventureOutcomesSettledCents: number;
  /** Value of the open venture book standing at the close, on the net-worth reading. */
  ventureStandingValueCents: number;
  pooledAtOpen: EraPooledSnapshot;
  pooledAtClose: EraPooledSnapshot;
  keyClientsOpenedNames: string[];
  keyClientsClosedNames: string[];
  judgmentsInEra: number;
  carryOnsInEra: number;
  /** The brokers on staff at the era's close (Step 7): the House band reads the roster from this figure, frozen with the record. A record frozen before the roster stood carries none and reads one — the head broker alone, the standing it was frozen under. */
  brokerCountAtClose?: number;
  /**
   * The warmth the era hands on at its close (Step 8 — Social Books;
   * Decisions 90/101 as the circle build settled the reading): the best
   * regard any member of the closing circle holds at the turn, exited or
   * standing, never less than the warmth the era opened on; null only where
   * no member was ever met and no warmth came in. A record frozen before
   * Step 8 carries neither circle field and keeps the Step 5 plain
   * statement on the card.
   */
  circleWarmthAtClose?: number | null;
  /** The closing era's met members frozen at the close: each name, final regard, and whether he had already departed by the closing morning. */
  circleMembersAtClose?: CircleMemberCloseSnapshot[];
  /**
   * The era's figured annual statement (the Bookkeeping
   * Machines remedy; Gregory's ruling, Dec 29, 2026), frozen
   * with the record from the bookkeeping book as the close
   * leaves it. A record frozen before the remedy stood carries
   * none, and its card keeps the plain standing it was frozen
   * under.
   */
  figuredStatement?: EraFiguredStatement;
  /**
   * The assistant changeover frozen with the record (Step 13 —
   * Character Life; Decision 39): who kept the desk through the
   * era, under the title she held at its close, and who takes
   * the desk for the era that opens. A record frozen before this
   * step carries none of the three, and its card reads the
   * standing assistant as before. The final era's record carries
   * none either: no changeover stands at the century's close
   * (Decision 172).
   */
  departedAssistantName?: string;
  departedAssistantRoleTitle?: string;
  successorAssistantName?: string;
  /** Null when the loaded packs carry no benchmark series. */
  benchmark: BenchmarkStanding | null;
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
  /**
   * The execution standing's words for the order's face (Family 8 —
   * the Routing Line): how this order will fill against the week's
   * standing — slipped in a strained week, moved by its own weight
   * as a block, crossed off the floor, or filled at the opening
   * standing — stated before the order goes, and carried onto the
   * trade's own record when it settles. Null where the order fills
   * at the standing entire, the ordinary road. Written by the
   * firm door's preview; absent on a preview written before the
   * routing line stood.
   */
  executionNote?: string | null;
}

/**
 * One standing instruction on the firm book (Family 8 — the
 * Routing Line; the Algorithmic Trading node): the player's own
 * rule, set by the player's hand and worked by the machine week
 * by week at the standing prices — accumulate a name toward a
 * standing, or distribute a name down to one. The machine obeys:
 * it exercises no judgment of its own, works no name but the
 * instructed one, and retires the instruction the week the
 * standing is reached. One instruction stands on a name at a
 * time; setting another for the same name replaces the first.
 */
export interface StandingInstruction {
  /** The instruction's stable id: "standing-" and the company's id — one instruction stands on a name. */
  id: string;
  /** The company the machine works. */
  companyID: string;
  /** The rule's direction: gather toward the target standing, or deal down to it. */
  kind: "accumulate" | "distribute";
  /** The standing in shares the machine works toward: at or above it an accumulation stands complete; at or below it a distribution does. */
  targetShares: number;
  /** The morning the player set the instruction (ISO YYYY-MM-DD). */
  setDate: string;
}

export interface StepResult {
  state: GameState;
  weeksStepped: number;
  pausedByEvent: MarketEventRecord | null;
  newNewsPublished: boolean;
  /** The era this step entered, where the step crossed an era changeover (Step 4 — Era Progression); null where it did not. */
  enteredEra: number | null;
  /** The Era Report Card record frozen by this step, where an era closed (Step 5 — Era Close); null where none did. */
  closedEraRecord: EraCloseRecord | null;
}
