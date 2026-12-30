import { ERA1_COUNSEL_BANKS } from "../data/counselBanks";
import { blackberryCoversBroker, isEventWeek } from "./wireWebsite";
import { getClientClosingIsoDate, getStandingWord } from "./clientBook";
import type { BookActionApplier } from "./clientBook";
import {
  dateObjectToIso,
  formatDateMedium,
  formatMoney,
  formatQuotationOnDate,
} from "./formatting";
import {
  accrueCommissionToBroker,
  brokerIdOfAccount,
  firmSeedFor,
  rosterOf,
  variationHash,
} from "./staffing";
import type {
  CircleBookState,
  CircleHoldingPosition,
  CircleInvestorRecord,
  CircleMemberAccount,
  CircleMemberState,
  CircleRosterFile,
  CounselAsk,
  CounselOfferRecord,
  GameState,
  HoldingPosition,
  LedgerEntry,
  LoadedEraData,
  PriceUnit,
  RivalHouseRecord,
  RivalInheritanceKind,
  RivalRosterFile,
  RivalsState,
  WeekNotice,
} from "./types";

/**
 * The Social Books (Step 8 — Social Books; Decisions 23, 84–88, 90,
 * 99, 101): the firm's Inner Circle and the rival houses of the
 * street, kept as the settled record builds them. The circle's law
 * ports the reference build's circle book entire — the regard
 * arithmetic, the introduction roads, the counsel dealing, the
 * monthly judgment, the exits and the warmth an era hands on — and
 * the rivals port its seating and inheritance law, with this build's
 * one standing divergence named where it stands: the street is dealt
 * from the founding era's own register, not from a merged century
 * pool, so no house of a later age can stand on an earlier street.
 *
 * Member money is segregated under the wall of Decision 98, exactly
 * as a key client's is: a member's cash and holdings are his own,
 * and only commissions cross to the firm. Members are not seated in
 * the client book — no tray letter, capacity count, or client page
 * meets them by accident; the circle keeps its own folio, and its
 * own capacity reading counts them separately, as the strain law
 * directs.
 */

/* ==================== TUNING (the record's own figures, labeled) ==================== */

/** Regard seats at 45 on the meeting (the reference build's seating figure). */
export const CIRCLE_REGARD_SEATED = 45;
/** A Confidant: regard at or past 70 — counsel opens only here (Decision 86, at the client book's 35/70 cuts). */
export const CIRCLE_CONFIDANT_REGARD = 70;
/** A Trusted House: regard at or past 35; below it, A New Account (Decision 86). */
export const CIRCLE_TRUSTED_REGARD = 35;
/** The ceiling a bankruptcy judgment caps every standing member's regard at (Decision 86; the client book's ceiling figure). */
export const CIRCLE_JUDGMENT_CEILING = 20;
/** The purse a member places on joining, by his register scale band (TUNING, the reference build's seat purses). */
export const CIRCLE_SEAT_CASH_CENTS: Record<
  CircleInvestorRecord["accountScaleBand"],
  number
> = {
  era_defining: 2_500_000,
  firm_shaping: 1_000_000,
};
/** The standing a bridging key client must hold for his word to carry an introduction (TUNING, the reference build's bridge figure). */
export const CIRCLE_BRIDGE_STANDING = 60;
/** The days a dealt counsel stands before it lapses (Decision 87). */
export const CIRCLE_COUNSEL_STAND_DAYS = 14;
/** The days an introduction may stand ready untaken before it withdraws (Decision 88). */
export const CIRCLE_DELAY_GRACE_DAYS = 90;
/** The days a withdrawn introduction stands withdrawn (Decision 88). */
export const CIRCLE_WITHDRAWAL_DAYS = 90;
/** The round lots counsel is dealt in (Decision 87). */
export const CIRCLE_COUNSEL_LOTS = [10, 20, 25, 50];
/** A confidant with no counsel standing may volunteer counsel one month in two (the reference build's dealing). */
export const CIRCLE_VOLUNTEER_MONTHS_IN = 2;
/** The book one broker may carry before it strains: open key accounts and open circle accounts together, past five (Decisions 34/86 as the circle build read them). */
export const CIRCLE_BOOK_CAPACITY_PER_BROKER = 5;
/** The founding choice's top count (Decision 23: none, or one through ten). */
export const RIVAL_MAX_COUNT = 10;

/**
 * Standing-alone thresholds (TUNING): the net worth the firm must
 * stand at, and the whole seasons its circle book must have stood
 * open, before the man will be met on the firm's own standing.
 * Era 1's six are the reference build's figures, standing as the
 * pattern. The later eras' figures are DERIVED under Gregory's
 * ruling (Dec 28, 2026, tuning walk Item 2): one derivation rule
 * from Era 1's ladder, scaled by era. Each era's investors are
 * runged by prominence in their own era's register — the
 * account-scale band first, then the span's length in the era,
 * then file order — a method that reproduces Era 1's standing
 * ladder exactly; the six rungs deal from the top, and a
 * seven-name register's seventh name shares the floor pair, as
 * Era 1's floor is already shared in net worth. Net worth scales
 * by the era's price level against 1926 (Era 2 ×1.4, Era 3 ×1.9,
 * Era 4 ×2.4, Era 5 ×4.6, Era 6 ×7.4, Era 7 ×10.4, Era 8 ×12.4,
 * Era 9 ×14.6), rounded to the nearest $5,000; seasons carry
 * unscaled. Every derived figure stands in this record where it
 * can be read and struck by name; the derivation's table stands
 * in the build report (STANDING-ALONE-DERIVATION-2026-12-28).
 */
export const CIRCLE_STANDING_THRESHOLDS: Record<
  string,
  { netWorthCents: number; seasons: number }
> = {
  "jesse-livermoor": { netWorthCents: 4_000_000, seasons: 2 },
  "bernard-barook": { netWorthCents: 5_000_000, seasons: 3 },
  "mickey-meenan": { netWorthCents: 1_500_000, seasons: 1 },
  "billy-durand": { netWorthCents: 2_000_000, seasons: 1 },
  "joe-kenneday": { netWorthCents: 1_500_000, seasons: 0 },
  "art-cotton": { netWorthCents: 3_000_000, seasons: 2 },
  // Era 2 (derived, ×1.4)
  "bernard-barook-2": { netWorthCents: 7_000_000, seasons: 3 },
  "charles-merryll": { netWorthCents: 5_500_000, seasons: 2 },
  "jesse-livermoor-2": { netWorthCents: 4_000_000, seasons: 2 },
  "ben-grahame": { netWorthCents: 3_000_000, seasons: 1 },
  "t-rowe-pryce": { netWorthCents: 2_000_000, seasons: 1 },
  "john-templetown": { netWorthCents: 2_000_000, seasons: 0 },
  // Era 3 (derived, ×1.9)
  "bernard-barook-3": { netWorthCents: 9_500_000, seasons: 3 },
  "t-rowe-pryce-3": { netWorthCents: 7_500_000, seasons: 2 },
  "john-templetown-3": { netWorthCents: 5_500_000, seasons: 2 },
  "charles-merryll-3": { netWorthCents: 4_000_000, seasons: 1 },
  // Struck by name (Gregory, Dec 29, 2026): net worth stepped up one $5,000 step; seasons stand.
  "ben-grahame-3": { netWorthCents: 3_500_000, seasons: 1 },
  "warren-buffitt": { netWorthCents: 3_000_000, seasons: 0 },
  "philip-fissher": { netWorthCents: 3_000_000, seasons: 0 },
  // Era 4 (derived, ×2.4)
  "john-templetown-4": { netWorthCents: 12_000_000, seasons: 3 },
  "warren-buffitt-2": { netWorthCents: 9_500_000, seasons: 2 },
  "philip-fissher-2": { netWorthCents: 7_000_000, seasons: 2 },
  "t-rowe-pryce-4": { netWorthCents: 5_000_000, seasons: 1 },
  "gerald-tsay": { netWorthCents: 3_500_000, seasons: 1 },
  // Struck by name (Gregory, Dec 29, 2026): net worth stepped up one $5,000 step; seasons stand.
  "bernard-barook-4": { netWorthCents: 4_000_000, seasons: 0 },
  "henry-singletown": { netWorthCents: 3_500_000, seasons: 0 },
  // Era 5 (derived, ×4.6)
  "john-templetown-5": { netWorthCents: 23_000_000, seasons: 3 },
  "warren-buffitt-3": { netWorthCents: 18_500_000, seasons: 2 },
  "philip-fissher-3": { netWorthCents: 14_000_000, seasons: 2 },
  "charles-schwabb": { netWorthCents: 9_000_000, seasons: 1 },
  "henry-singletown-2": { netWorthCents: 7_000_000, seasons: 1 },
  "peter-lynche": { netWorthCents: 7_000_000, seasons: 0 },
  // Era 6 (derived, ×7.4)
  "warren-buffitt-4": { netWorthCents: 37_000_000, seasons: 3 },
  "philip-fissher-4": { netWorthCents: 29_500_000, seasons: 2 },
  "charles-schwabb-2": { netWorthCents: 22_000_000, seasons: 2 },
  "george-soross": { netWorthCents: 15_000_000, seasons: 1 },
  "john-templetown-6": { netWorthCents: 11_000_000, seasons: 1 },
  "john-bogell": { netWorthCents: 11_000_000, seasons: 0 },
  "peter-lynche-2": { netWorthCents: 11_000_000, seasons: 0 },
  // Era 7 (derived, ×10.4)
  "warren-buffitt-5": { netWorthCents: 52_000_000, seasons: 3 },
  "charles-schwabb-3": { netWorthCents: 41_500_000, seasons: 2 },
  "george-soross-2": { netWorthCents: 31_000_000, seasons: 2 },
  "john-bogell-2": { netWorthCents: 21_000_000, seasons: 1 },
  "bill-grosss": { netWorthCents: 15_500_000, seasons: 1 },
  "philip-fissher-5": { netWorthCents: 15_500_000, seasons: 0 },
  "john-paulsenn": { netWorthCents: 15_500_000, seasons: 0 },
  // Era 8 (derived, ×12.4)
  "warren-buffitt-6": { netWorthCents: 62_000_000, seasons: 3 },
  "charles-schwabb-4": { netWorthCents: 49_500_000, seasons: 2 },
  "george-soross-3": { netWorthCents: 37_000_000, seasons: 2 },
  "john-paulsenn-2": { netWorthCents: 25_000_000, seasons: 1 },
  "bill-grosss-2": { netWorthCents: 18_500_000, seasons: 1 },
  "john-bogell-3": { netWorthCents: 18_500_000, seasons: 0 },
  // Era 9 (derived, ×14.6)
  "warren-buffitt-7": { netWorthCents: 73_000_000, seasons: 3 },
  "charles-schwabb-5": { netWorthCents: 58_500_000, seasons: 2 },
  "george-soross-4": { netWorthCents: 44_000_000, seasons: 2 },
  "john-paulsenn-3": { netWorthCents: 29_000_000, seasons: 1 },
  "david-tepperr": { netWorthCents: 22_000_000, seasons: 1 },
  "james-simonns": { netWorthCents: 22_000_000, seasons: 0 },
};

/* ==================== SMALL DATE AND HASH HELPERS ==================== */

function addDaysIso(iso: string, days: number): string {
  const [y, m, d] = iso.split("-").map(Number);
  const ms = Date.UTC(y!, m! - 1, d!) + days * 86_400_000;
  const next = new Date(ms);
  const yy = next.getUTCFullYear();
  const mm = String(next.getUTCMonth() + 1).padStart(2, "0");
  const dd = String(next.getUTCDate()).padStart(2, "0");
  return `${yy}-${mm}-${dd}`;
}

function monthKeyOf(iso: string): string {
  return iso.slice(0, 7);
}

/** Whole years between two mornings, on the anniversary rule. */
export function wholeYearsBetween(fromIso: string, toIso: string): number {
  const fy = Number(fromIso.slice(0, 4));
  const fm = Number(fromIso.slice(5, 7));
  const fd = Number(fromIso.slice(8, 10));
  const ty = Number(toIso.slice(0, 4));
  const tm = Number(toIso.slice(5, 7));
  const td = Number(toIso.slice(8, 10));
  let years = ty - fy;
  if (tm < fm || (tm === fm && td < fd)) years -= 1;
  return Math.max(0, years);
}

/** A deterministic index into `count` places from a variation key, in [0, count). */
function variationIndex(key: string, count: number): number {
  if (count <= 0) return 0;
  const n = BigInt(count);
  const h = variationHash(key);
  return Number(((h % n) + n) % n);
}

/** Orders items by their variation hash under a key prefix, the build's standing dealing (the staffing board's own form). */
function orderByVariationHash<T>(
  items: readonly T[],
  keyOf: (item: T) => string
): T[] {
  return [...items].sort((a, b) => {
    const ha = variationHash(keyOf(a));
    const hb = variationHash(keyOf(b));
    return ha < hb ? -1 : ha > hb ? 1 : 0;
  });
}

/* ==================== THE REGISTERS (data in hand) ==================== */

function asString(value: unknown, fallback = ""): string {
  return typeof value === "string" ? value : fallback;
}

function asStringList(value: unknown): string[] {
  return Array.isArray(value)
    ? value.filter((v): v is string => typeof v === "string")
    : [];
}

/**
 * Reads one era's bundled circle register (eraN-circle.json) into
 * the build's shape. The files are the record's own; the reading is
 * defensive in the build's manner — a field the file does not carry
 * reads at its plain default, never an invented one.
 */
export function normalizeCircleRoster(
  raw: unknown,
  era: number
): CircleRosterFile {
  const file = (raw ?? {}) as { investors?: unknown[] };
  const investors: CircleInvestorRecord[] = [];
  for (const entry of file.investors ?? []) {
    const inv = (entry ?? {}) as Record<string, unknown>;
    const id = asString(inv.id);
    if (!id) continue;
    const temperament =
      inv.temperament === "slow" ||
      inv.temperament === "measured" ||
      inv.temperament === "quick"
        ? inv.temperament
        : "measured";
    const bioRaw = Array.isArray(inv.bio) ? inv.bio : [];
    investors.push({
      id,
      name: asString(inv.name, id),
      pronoun: asString(inv.pronoun, "he"),
      knownFor: asString(inv.knownFor),
      connection: asString(inv.connection),
      terms: asString(inv.terms),
      counselCharacter: asString(inv.counselCharacter),
      counselTopics: asStringList(inv.counselTopics),
      affinityCompanies: asStringList(inv.affinityCompanies),
      bridgesClients: asStringList(inv.bridgesClients),
      bridgesCircle: asStringList(inv.bridgesCircle),
      marketRouteCompanies: asStringList(inv.marketRouteCompanies),
      marketRouteLabel:
        typeof inv.marketRouteLabel === "string" ? inv.marketRouteLabel : null,
      spanStart: asString(inv.spanStart, "1926-01"),
      spanEnd: asString(inv.spanEnd, "9999-12"),
      exitDate: typeof inv.exitDate === "string" ? inv.exitDate : null,
      exitKind: typeof inv.exitKind === "string" ? inv.exitKind : null,
      exitLine: asString(inv.exitLine),
      bio: bioRaw
        .map((seg) => {
          const s = (seg ?? {}) as Record<string, unknown>;
          return { from: asString(s.from), text: asString(s.text) };
        })
        .filter((seg) => seg.from !== "" && seg.text !== ""),
      accountScaleBand:
        inv.accountScaleBand === "era_defining"
          ? "era_defining"
          : "firm_shaping",
      temperament,
      contraryNote:
        typeof inv.contraryNote === "string" ? inv.contraryNote : null,
    });
  }
  return { era, investors };
}

/** Reads one era's bundled rivals register (eraN-rivals.json) into the build's shape. */
export function normalizeRivalRoster(
  raw: unknown,
  era: number
): RivalRosterFile {
  const file = (raw ?? {}) as { houses?: unknown[] };
  const houses: RivalHouseRecord[] = [];
  for (const entry of file.houses ?? []) {
    const house = (entry ?? {}) as Record<string, unknown>;
    const id = asString(house.id);
    if (!id) continue;
    houses.push({
      id,
      name: asString(house.name, id),
      knownFor: asString(house.knownFor),
      standing: typeof house.standing === "number" ? house.standing : 0,
    });
  }
  return { era, houses };
}

/** The circle register of one era in the loaded data; an era the set carries no register for reads empty. */
export function circleRosterForEra(
  data: LoadedEraData,
  era: number
): CircleRosterFile {
  return data.circleRosters?.[era] ?? { era, investors: [] };
}

/** The rivals register of one era in the loaded data; an era the set carries no register for reads empty. */
export function rivalRosterForEra(
  data: LoadedEraData,
  era: number
): RivalRosterFile {
  return data.rivalRosters?.[era] ?? { era, houses: [] };
}

/** One investor by id, searched across every loaded era register; null where no register carries him. */
export function circleInvestorById(
  data: LoadedEraData,
  investorId: string
): CircleInvestorRecord | null {
  for (const roster of Object.values(data.circleRosters ?? {})) {
    const found = roster.investors.find((inv) => inv.id === investorId);
    if (found) return found;
  }
  return null;
}

/** The register's own record of one investor of the standing era. */
export function circleInvestorInEra(
  data: LoadedEraData,
  era: number,
  investorId: string
): CircleInvestorRecord | null {
  return (
    circleRosterForEra(data, era).investors.find(
      (inv) => inv.id === investorId
    ) ?? null
  );
}

/* ==================== THE EMPTY BOOKS ==================== */

export function createEmptyCircleBook(
  era: number,
  openedOn: string,
  warmthCarriedIn: number | null
): CircleBookState {
  return {
    era,
    openedOn,
    members: [],
    meetableSince: {},
    withdrawnUntil: {},
    withdrawnTo: {},
    lastMonthlyKey: null,
    warmthCarriedIn,
  };
}

export function createEmptyRivalsState(seatedOn: string): RivalsState {
  return {
    seatedOn,
    chosenCount: 0,
    seatedFromStandingConfig: false,
    houses: [],
    inheritances: [],
  };
}

/**
 * Turns the circle book to a new era at a changeover: the standing
 * register changes, the warmth the closed era handed on comes in,
 * and the introduction dealings of the old era close with it. The
 * members stand as they stood — the closing era's own members have
 * already closed by their records' terms in the crossing week, and
 * the book is one book across the century.
 */
export function turnCircleBookToEra(
  circle: CircleBookState,
  era: number,
  warmthCarriedIn: number | null
): CircleBookState {
  return {
    ...circle,
    era,
    warmthCarriedIn,
    meetableSince: {},
    withdrawnUntil: {},
    withdrawnTo: {},
  };
}

/* ==================== REGARD (Decision 86) ==================== */

export type CircleRegardDriver =
  | "attention"
  | "execution"
  | "urgedGain"
  | "urgedLoss"
  | "neglect";

/** Decision 94's conduct figures, as the circle build carries them. */
const REGARD_BASE_DELTAS: Record<CircleRegardDriver, number> = {
  attention: 4,
  execution: 6,
  urgedGain: 5,
  urgedLoss: -9,
  neglect: -3,
};

/** Temperament's tempering (Decision 86): the movement is the base figure scaled by the man's factor over four — a slow man feels a quarter of it, a measured man half, a quick man three quarters — and a movement that would land at nothing lands as one point in its own direction, so no conduct passes unfelt. */
const TEMPERAMENT_FACTORS: Record<
  CircleInvestorRecord["temperament"],
  number
> = {
  slow: 1,
  measured: 2,
  quick: 3,
};

export function circleRegardMovement(
  driver: CircleRegardDriver,
  temperament: CircleInvestorRecord["temperament"]
): number {
  const base = REGARD_BASE_DELTAS[driver];
  const raw = Math.trunc((base * TEMPERAMENT_FACTORS[temperament]) / 4);
  if (raw === 0 && base !== 0) return base > 0 ? 1 : -1;
  return raw;
}

export function clampRegard(value: number): number {
  return Math.max(0, Math.min(100, value));
}

/** The circle's standing words (Decision 86), at the client book's settled cuts. */
export function circleRegardWord(
  regard: number
): "A Confidant" | "A Trusted House" | "A New Account" {
  if (regard >= CIRCLE_CONFIDANT_REGARD) return "A Confidant";
  if (regard >= CIRCLE_TRUSTED_REGARD) return "A Trusted House";
  return "A New Account";
}

function withMemberHistory(
  account: CircleMemberAccount,
  entry: LedgerEntry
): CircleMemberAccount {
  return { ...account, history: [entry, ...account.history] };
}

/**
 * Lands one regard movement on a member, in the circle's tempering,
 * with its line in his account history. Returns the member entire.
 */
export function applyCircleRegard(
  member: CircleMemberState,
  investor: CircleInvestorRecord,
  driver: CircleRegardDriver,
  date: string,
  line: string
): CircleMemberState {
  const movement = circleRegardMovement(driver, investor.temperament);
  const next = clampRegard(member.account.standing + movement);
  const account = withMemberHistory(
    { ...member.account, standing: next },
    {
      id: `circle-regard-${member.investorId}-${date}-${member.account.history.length}`,
      date,
      category: "client",
      summary: line,
      cashDeltaCents: 0,
    }
  );
  return { ...member, account };
}

/** The member standing in the book under an investor id, open or closed; null where he was never met. */
export function circleMemberOf(
  circle: CircleBookState,
  investorId: string
): CircleMemberState | null {
  return circle.members.find((m) => m.investorId === investorId) ?? null;
}

/**
 * Whether the house holds Electronic Mail and Messaging (Family
 * 6 — the Messages, Gregory's ruling, Dec 29, 2026): the written
 * word at the speed of the telephone, with a record attached
 * (Decision 218). Read off the tree's holdings directly, as the
 * wire's connection standing is read in the instruments book. The
 * node's chain standing behind the records gate stands as the
 * tree has it; nothing here re-gates it.
 */
export function electronicMailHeld(state: GameState): boolean {
  return (state.techTree?.holdings ?? []).some(
    (h) => h.nodeId === "electronic-mail"
  );
}

/** The counsel standing unfollowed and unexpired on a member's page, where one stands. */
export function standingCounselOf(
  member: CircleMemberState
): CounselOfferRecord | null {
  return (
    member.counsels.find((c) => c.followedOn === null && c.ignoredOn === null) ??
    null
  );
}

/* ==================== WARMTH (Decisions 90, 101) ==================== */

/**
 * The warmth standing in the circle now (Decision 90): the highest
 * final regard among the members who have left it. Null where no
 * member has left — the reading the era card's carried figure
 * stands on.
 */
export function circleWarmthCarried(circle: CircleBookState): number | null {
  let best: number | null = null;
  for (const member of circle.members) {
    if (member.account.closedDate !== null) {
      best =
        best === null
          ? member.account.standing
          : Math.max(best, member.account.standing);
    }
  }
  return best;
}

/**
 * The warmth an era hands on at its close (Decision 101, in the
 * circle build's settled reading): the best regard any member of
 * the circle holds at the turn, exited or standing — and never less
 * than the warmth the era opened on, so a name once warmed is not
 * handed on colder for one era's quiet. Null only where no member
 * was ever met and no warmth came in: the card then reads its
 * weakest word, the Step 5 standing for a circle that never stood.
 */
export function circleWarmthHandedOn(circle: CircleBookState): number | null {
  let best: number | null = circle.warmthCarriedIn ?? null;
  for (const member of circle.members) {
    best =
      best === null
        ? member.account.standing
        : Math.max(best, member.account.standing);
  }
  return best;
}

/* ==================== EXITS (Decision 90) ==================== */

/**
 * The morning a member's record closes his account: a day-precise
 * exit closes that day, a month-precise exit the first morning
 * after the month (the client book's own rule), and a record
 * carrying no exit date closes on the first morning after its span
 * ends. An era_transition record's span ends with its era, so the
 * changeover closes it on the same terms.
 */
export function circleClosingIsoDate(
  investor: CircleInvestorRecord
): string | null {
  if (investor.exitDate) return getClientClosingIsoDate(investor.exitDate);
  return getClientClosingIsoDate(investor.spanEnd);
}

/** The memorandum subject of a member's leaving, by the manner of it (Decision 90's subjects, as the circle build carried them). */
export function circleExitSubject(exitKind: string | null): string {
  switch (exitKind) {
    case "ruin_bankruptcy":
      return "A Fall in the Circle";
    case "death":
      return "A Death in the Circle";
    case "public_office":
      return "A Chair in Washington";
    case "regulatory_ruin":
      return "A Ruin in the Circle";
    case "retirement":
      return "A Retirement in the Circle";
    case "era_transition":
      return "The Era Turns";
    default:
      return "A Departure in the Circle";
  }
}

/** The biography segments standing open on a morning, gated by their months as the client book gates its own. */
export function getVisibleCircleBio(
  investor: CircleInvestorRecord,
  currentDate: string
): string[] {
  const monthPrefix = currentDate.slice(0, 7);
  return investor.bio
    .filter((seg) => seg.from <= monthPrefix)
    .map((seg) => seg.text);
}

/* ==================== THE STREET (Decisions 23, 88) ==================== */

/** A rival's standing word: the client book's standing words, as the record reads the street's repute. */
export function rivalStandingWord(
  standing: number
): "High" | "Steady" | "Shaky" {
  return getStandingWord(standing);
}

/**
 * Deals the street at a founding (Decision 23): the register's
 * houses ordered by the variation hash of the firm's seed, the
 * house, and the dealing — the first `count` seated, the count
 * clamped to the choice's own bounds and the register's size. The
 * same seed seats the same street forever. The register dealt from
 * is the founding era's own (this build's named divergence from the
 * reference's merged pool: era truth over a century pool, so no
 * house of a later age stands on an earlier street).
 */
export function seatRivals(
  roster: RivalRosterFile,
  seedKey: string,
  count: number,
  seatedOn: string,
  seatedFromStandingConfig: boolean
): RivalsState {
  const clamped = Math.max(
    0,
    Math.min(RIVAL_MAX_COUNT, Math.min(count, roster.houses.length))
  );
  const ordered = orderByVariationHash(
    roster.houses,
    (house) => `${seedKey}|rival-seat|${house.id}`
  );
  return {
    seatedOn,
    chosenCount: count,
    seatedFromStandingConfig,
    houses: ordered.slice(0, clamped).map((house) => ({ ...house })),
    inheritances: [],
  };
}

/**
 * The house an inheritance goes to (Decision 88): a variation pick
 * among the seated houses, keyed on the departure itself, so the
 * same departure in the same run names the same house. Null where
 * no rival stands seated — and then nothing is named or recorded
 * anywhere, and the departure stands in the old words.
 */
export function inheritingHouse(
  rivals: RivalsState,
  seedKey: string,
  departureKey: string
): RivalHouseRecord | null {
  if (rivals.houses.length === 0) return null;
  const ordered = orderByVariationHash(
    rivals.houses,
    (house) => `${seedKey}|rival-inherit|${departureKey}|${house.id}`
  );
  return ordered[0] ?? null;
}

/** The occasion of one inheritance in the street's own words, as the inheritance ledger prints it — the one phrasing every surface that names an occasion reads (the rivals folio's table and the Bloomberg wire's notes alike). */
export function rivalInheritanceOccasionLine(kind: RivalInheritanceKind): string {
  switch (kind) {
    case "circleDeclined":
      return "A Meeting Declined";
    case "circleMissed":
      return "An Introduction Missed";
    case "circleEmptied":
      return "A Circle Account Emptied";
    case "pooledDrift":
      return "Pooled Custom Drifted";
    case "telephoneTurnedAway":
      return "A Telephone Order Turned Away";
    case "brokerBookFollowed":
      return "A Book Followed Its Broker";
  }
}

/** Writes one inheritance into the street's ledger, the third of the three records every naming makes (Decision 88). */
export function recordRivalInheritance(
  rivals: RivalsState,
  entry: {
    date: string;
    kind: RivalInheritanceKind;
    subjectName: string;
    rivalId: string;
    count: number;
  }
): RivalsState {
  return { ...rivals, inheritances: [...rivals.inheritances, entry] };
}

/* ==================== INTRODUCTIONS (Decision 88) ==================== */

const MARKET_LABEL_STOPWORDS = new Set([
  "shares",
  "share",
  "trades",
  "trade",
  "with",
]);

/**
 * The companies of the market an investor is known for, read
 * against the loaded data: the companies his register names, where
 * they stand in the data, and — where the register names a market
 * in words — the loaded companies whose industry or name carries
 * the market's own words (radio, automobile, grain, railroad, read
 * against the packs' industry names and company names). The named
 * road stands ready for the Real World set, whose companies the
 * registers name outright; on the Invented Century the same markets
 * stand under invented names, and the route reads the market by its
 * label. No company is invented by either road.
 */
export function circleMarketRouteCompanyIds(
  data: LoadedEraData,
  investor: CircleInvestorRecord
): string[] {
  const ids = new Set<string>();
  for (const id of investor.marketRouteCompanies) {
    if (data.companiesById[id]) ids.add(id);
  }
  const label = investor.marketRouteLabel;
  if (label) {
    const words = label
      .toLowerCase()
      .split(/[^a-z]+/)
      .filter((w) => w.length >= 4 && !MARKET_LABEL_STOPWORDS.has(w));
    if (words.length > 0) {
      for (const company of Object.values(data.companiesById)) {
        const haystack = `${company.industry} ${company.name}`
          .toLowerCase()
          .split(/[^a-z]+/);
        if (words.some((w) => haystack.some((h) => h.startsWith(w)))) {
          ids.add(company.id);
        }
      }
    }
  }
  return [...ids];
}

/**
 * The field an investor's counsel ranges over (Decision 87): the
 * companies his register names as his affinity, where they stand in
 * the loaded data; where none stand, the market he is known for;
 * where that too is empty, the whole board of the loaded data.
 */
export function circleCounselFieldIds(
  data: LoadedEraData,
  investor: CircleInvestorRecord
): string[] {
  const affinity = investor.affinityCompanies.filter(
    (id) => data.companiesById[id]
  );
  if (affinity.length > 0) return affinity;
  const market = circleMarketRouteCompanyIds(data, investor);
  if (market.length > 0) return market;
  return Object.keys(data.companiesById);
}

export interface CircleIntroductionStanding {
  /** His span stands open on this morning. */
  spanOpen: boolean;
  /** A withdrawal stands against him until the named morning. */
  withdrawn: boolean;
  withdrawnUntilDate: string | null;
  /** The house his introduction went to, where one was named. */
  withdrawnToHouse: string | null;
  /** The key client whose standing bridges him in, where one stands ready. */
  bridgeClientName: string | null;
  /** The seated circle member whose acquaintance bridges him in, where one stands. */
  bridgeMemberName: string | null;
  /** The standing-alone road stands ready. */
  standingReady: boolean;
  /** The standing-alone threshold the record carries for him; null where the record carries none (the later eras' population gap). */
  standingThreshold: { netWorthCents: number; seasons: number } | null;
  /** The firm holds a share of the market he is known for. */
  marketReady: boolean;
  /** The names of that market's companies standing in the loaded data. */
  marketCompanyNames: string[];
  /** Any road stands ready and no bar stands: he may be met. */
  meetable: boolean;
}

/**
 * Reads one unmet investor's introduction standing from the facts
 * the game holds: the client book's bridges and their standings,
 * the circle's own seated bridges, the firm's net worth against
 * his threshold and the seasons the circle book has stood open,
 * the bankruptcy stain on the firm's record, and the firm's own
 * holdings against the market he is known for.
 */
export function introductionStanding(
  data: LoadedEraData,
  state: GameState,
  investor: CircleInvestorRecord,
  netWorthCents: number
): CircleIntroductionStanding {
  const today = state.currentDate;
  const month = monthKeyOf(today);
  const circle = state.circle;
  const spanOpen = investor.spanStart <= month && investor.spanEnd >= month;
  const withdrawnUntilDate = circle?.withdrawnUntil[investor.id] ?? null;
  const withdrawn =
    withdrawnUntilDate !== null && withdrawnUntilDate > today;

  let bridgeClientName: string | null = null;
  for (const clientId of investor.bridgesClients) {
    const account = state.clientBook?.keyClients.find(
      (c) => c.id === clientId
    );
    if (
      account &&
      account.closedDate === null &&
      account.standing >= CIRCLE_BRIDGE_STANDING
    ) {
      bridgeClientName =
        data.clientRoster.clients.find((c) => c.id === clientId)?.name ??
        clientId;
      break;
    }
  }

  let bridgeMemberName: string | null = null;
  if (circle) {
    for (const memberId of investor.bridgesCircle) {
      const member = circleMemberOf(circle, memberId);
      if (member && member.account.closedDate === null) {
        bridgeMemberName =
          circleInvestorById(data, memberId)?.name ?? memberId;
        break;
      }
    }
  }

  const threshold = CIRCLE_STANDING_THRESHOLDS[investor.id] ?? null;
  const seasons = circle
    ? wholeYearsBetween(circle.openedOn, today)
    : 0;
  const hasStain = (state.bankruptcy?.events.length ?? 0) > 0;
  const standingReady =
    threshold !== null &&
    !hasStain &&
    netWorthCents >= threshold.netWorthCents &&
    seasons >= threshold.seasons;

  const marketIds = circleMarketRouteCompanyIds(data, investor);
  const marketReady = marketIds.some(
    (id) => (state.holdings[id]?.shares ?? 0) > 0
  );

  return {
    spanOpen,
    withdrawn,
    withdrawnUntilDate,
    withdrawnToHouse: circle?.withdrawnTo[investor.id] ?? null,
    bridgeClientName,
    bridgeMemberName,
    standingReady,
    standingThreshold: threshold,
    marketReady,
    marketCompanyNames: marketIds
      .map((id) => data.companiesById[id]?.name ?? id)
      .filter((name) => name !== ""),
    meetable:
      spanOpen &&
      !withdrawn &&
      (bridgeClientName !== null ||
        bridgeMemberName !== null ||
        standingReady ||
        marketReady),
  };
}

/* ==================== THE MEETING (Decisions 86, 88) ==================== */

function withoutKey<T>(record: Record<string, T>, key: string): Record<string, T> {
  if (!(key in record)) return record;
  const next = { ...record };
  delete next[key];
  return next;
}

/**
 * Accepts an investor's terms and seats him in the circle: his
 * purse placed by his register's scale band, his regard seated at
 * the meeting figure and warmed at once by the attention of being
 * met, his terms standing on his page. The meeting clears any
 * introduction stamp or withdrawal standing against him.
 */
export function acceptCircleMeeting(
  data: LoadedEraData,
  state: GameState,
  investorId: string,
  netWorthCents: number
): { state: GameState; ok: boolean; message: string } {
  const circle = state.circle;
  if (!circle) {
    return { state, ok: false, message: "No circle book stands." };
  }
  const investor = circleInvestorInEra(data, circle.era, investorId);
  if (!investor) {
    return {
      state,
      ok: false,
      message: "That investor does not stand in this era's circle register.",
    };
  }
  const existing = circleMemberOf(circle, investorId);
  if (existing && existing.account.closedDate === null) {
    return {
      state,
      ok: false,
      message: `${investor.name} already stands in the Inner Circle.`,
    };
  }
  if (existing && circleClosingIsoDate(investor) !== null) {
    const closing = circleClosingIsoDate(investor)!;
    if (closing <= state.currentDate) {
      return {
        state,
        ok: false,
        message: `${investor.name}'s time in the circle has run its course.`,
      };
    }
  }
  const standing = introductionStanding(data, state, investor, netWorthCents);
  if (standing.withdrawn) {
    return {
      state,
      ok: false,
      message: `${investor.name} stands withdrawn until ${formatDateMedium(standing.withdrawnUntilDate!)} and cannot be met before then.`,
    };
  }
  if (!standing.meetable) {
    return {
      state,
      ok: false,
      message: `${investor.name} cannot be met yet: no introduction road stands ready for him. His page states what each road is wanting.`,
    };
  }

  const today = state.currentDate;
  const purseCents = CIRCLE_SEAT_CASH_CENTS[investor.accountScaleBand];
  const seatedRegard = clampRegard(
    CIRCLE_REGARD_SEATED +
      circleRegardMovement("attention", investor.temperament)
  );
  const account: CircleMemberAccount = {
    id: investorId,
    joinedDate: today,
    closedDate: null,
    brokerId: null,
    standing: seatedRegard,
    cashCents: purseCents,
    holdings: {},
    ordersExecuted: 0,
    commissionEarnedForFirmCents: 0,
    history: [
      {
        id: `circle-terms-${investorId}-${today}`,
        date: today,
        category: "client",
        summary: `His terms stand on the record: ${investor.terms}`,
        cashDeltaCents: 0,
      },
      {
        id: `circle-met-${investorId}-${today}`,
        date: today,
        category: "client",
        summary: `${investor.name} was met and taken into the Inner Circle, placing ${formatMoney(purseCents)} in a segregated account under the house's hand. His regard stands at ${seatedRegard} — ${circleRegardWord(seatedRegard)}.`,
        cashDeltaCents: purseCents,
      },
    ],
  };
  const member: CircleMemberState = {
    investorId,
    era: circle.era,
    metOn: today,
    account,
    counsels: existing?.counsels ?? [],
  };
  const nextCircle: CircleBookState = {
    ...circle,
    members: existing
      ? circle.members.map((m) => (m.investorId === investorId ? member : m))
      : [...circle.members, member],
    meetableSince: withoutKey(circle.meetableSince, investorId),
    withdrawnUntil: withoutKey(circle.withdrawnUntil, investorId),
    withdrawnTo: withoutKey(circle.withdrawnTo, investorId),
  };
  return {
    state: {
      ...state,
      circle: nextCircle,
      history: [
        {
          id: `circle-met-firm-${investorId}-${today}`,
          date: today,
          category: "client",
          summary: `${investor.name} was met and taken into the Inner Circle on his stated terms. His money stands segregated; only commissions cross to the firm.`,
          cashDeltaCents: 0,
        },
        ...state.history,
      ],
    },
    ok: true,
    message: `Terms accepted: ${investor.name} joins the Inner Circle with ${formatMoney(purseCents)} placed, his regard standing at ${seatedRegard} — ${circleRegardWord(seatedRegard)}.`,
  };
}

/**
 * The shared withdrawal of Decision 88: an introduction declined,
 * missed, or emptied goes elsewhere for ninety days, and where a
 * rival stands seated the departure is named to that house at the
 * same moment in three places — the departing record, the circle's
 * withdrawal book, and the street's inheritance ledger. With no
 * rival seated, nothing is named or recorded anywhere, and the
 * departure stands in the old words.
 */
function withdrawIntroduction(
  circle: CircleBookState,
  rivals: RivalsState,
  seedKey: string,
  investor: CircleInvestorRecord,
  kind: RivalInheritanceKind,
  departureKey: string,
  date: string
): { circle: CircleBookState; rivals: RivalsState; houseName: string | null } {
  const until = addDaysIso(date, CIRCLE_WITHDRAWAL_DAYS);
  const house = inheritingHouse(rivals, seedKey, departureKey);
  let nextRivals = rivals;
  const withdrawnTo = { ...circle.withdrawnTo };
  if (house) {
    withdrawnTo[investor.id] = house.name;
    nextRivals = recordRivalInheritance(rivals, {
      date,
      kind,
      subjectName: investor.name,
      rivalId: house.id,
      count: 1,
    });
  } else {
    delete withdrawnTo[investor.id];
  }
  return {
    circle: {
      ...circle,
      meetableSince: withoutKey(circle.meetableSince, investor.id),
      withdrawnUntil: { ...circle.withdrawnUntil, [investor.id]: until },
      withdrawnTo,
    },
    rivals: nextRivals,
    houseName: house?.name ?? null,
  };
}

/** Declines a meeting: the investor withdraws for ninety days, named to a rival house where one stands seated (Decision 88). */
export function declineCircleMeeting(
  data: LoadedEraData,
  state: GameState,
  investorId: string
): { state: GameState; ok: boolean; message: string } {
  const circle = state.circle;
  const rivals = state.rivals;
  if (!circle || !rivals) {
    return { state, ok: false, message: "No circle book stands." };
  }
  const investor = circleInvestorInEra(data, circle.era, investorId);
  if (!investor) {
    return {
      state,
      ok: false,
      message: "That investor does not stand in this era's circle register.",
    };
  }
  const existing = circleMemberOf(circle, investorId);
  if (existing && existing.account.closedDate === null) {
    return {
      state,
      ok: false,
      message: `${investor.name} already stands in the Inner Circle; a meeting cannot be declined for a member.`,
    };
  }
  const withdrawn = withdrawIntroduction(
    circle,
    rivals,
    firmSeedFor(state),
    investor,
    "circleDeclined",
    `decline|${investorId}|${state.currentDate}`,
    state.currentDate
  );
  const until = withdrawn.circle.withdrawnUntil[investorId]!;
  const naming = withdrawn.houseName
    ? `The introduction goes to ${withdrawn.houseName}, and the street's ledger records it.`
    : "The introduction goes to another house.";
  return {
    state: {
      ...state,
      circle: withdrawn.circle,
      rivals: withdrawn.rivals,
      history: [
        {
          id: `circle-declined-${investorId}-${state.currentDate}`,
          date: state.currentDate,
          category: "client",
          summary: `The meeting with ${investor.name} was declined. He withdraws until ${formatDateMedium(until)}. ${naming}`,
          cashDeltaCents: 0,
        },
        ...state.history,
      ],
    },
    ok: true,
    message: `The meeting is declined: ${investor.name} withdraws until ${formatDateMedium(until)}. ${naming}`,
  };
}

/** Seats a member's account in a broker's book, under the client book's discipline (Step 7): the head broker reads where no seating stands written. */
export function seatCircleMember(
  state: GameState,
  investorId: string,
  brokerId: string | null
): { state: GameState; ok: boolean; message: string } {
  const circle = state.circle;
  if (!circle) {
    return { state, ok: false, message: "No circle book stands." };
  }
  const member = circleMemberOf(circle, investorId);
  if (!member || member.account.closedDate !== null) {
    return {
      state,
      ok: false,
      message: "That member does not stand open in the Inner Circle.",
    };
  }
  const nextCircle: CircleBookState = {
    ...circle,
    members: circle.members.map((m) =>
      m.investorId === investorId
        ? { ...m, account: { ...m.account, brokerId } }
        : m
    ),
  };
  return {
    state: { ...state, circle: nextCircle },
    ok: true,
    message:
      brokerId === null
        ? "The account stands in the head broker's book."
        : "The account stands in the named broker's book.",
  };
}

/* ==================== CAPACITY (Decisions 34, 86) ==================== */

/**
 * The strain reading of one broker's book: the open key accounts
 * seated in it and the open circle accounts seated in it, counted
 * together, strain it past the settled figure. The circle counts
 * its own members here and nowhere else in the client book's
 * arithmetic.
 */
export function circleBookStrainForBroker(
  state: GameState,
  brokerId: string
): { keyAccounts: number; circleAccounts: number; total: number; strained: boolean } {
  let keyAccounts = 0;
  for (const account of state.clientBook?.keyClients ?? []) {
    if (
      account.closedDate === null &&
      brokerIdOfAccount(account) === brokerId
    ) {
      keyAccounts += 1;
    }
  }
  let circleAccounts = 0;
  for (const member of state.circle?.members ?? []) {
    if (
      member.account.closedDate === null &&
      brokerIdOfAccount(member.account) === brokerId
    ) {
      circleAccounts += 1;
    }
  }
  const total = keyAccounts + circleAccounts;
  return {
    keyAccounts,
    circleAccounts,
    total,
    strained: total > CIRCLE_BOOK_CAPACITY_PER_BROKER,
  };
}

/* ==================== MEMBER TRADES AND THE URGED SETTLEMENT (Decisions 86, 87, 98) ==================== */

function memberBuy(
  account: CircleMemberAccount,
  companyID: string,
  shares: number,
  principalCents: number,
  commissionCents: number,
  markUrged: boolean
): CircleMemberAccount | null {
  const totalNeeded = principalCents + commissionCents;
  if (account.cashCents < totalNeeded) return null;
  const existing = account.holdings[companyID] ?? {
    shares: 0,
    totalCostBasisCents: 0,
    urgedShares: 0,
    urgedCostCents: 0,
  };
  const holdings = {
    ...account.holdings,
    [companyID]: {
      shares: existing.shares + shares,
      totalCostBasisCents: existing.totalCostBasisCents + totalNeeded,
      urgedShares: existing.urgedShares + (markUrged ? shares : 0),
      urgedCostCents:
        existing.urgedCostCents + (markUrged ? principalCents : 0),
    },
  };
  return {
    ...account,
    cashCents: account.cashCents - totalNeeded,
    holdings,
    ordersExecuted: account.ordersExecuted + 1,
    commissionEarnedForFirmCents:
      account.commissionEarnedForFirmCents + commissionCents,
  };
}

function memberSell(
  account: CircleMemberAccount,
  companyID: string,
  shares: number,
  principalCents: number,
  commissionCents: number
): CircleMemberAccount | null {
  const existing = account.holdings[companyID];
  if (!existing || existing.shares < shares) return null;
  // The client book's own basis rounding, mirrored: the basis
  // leaving with the shares sold, rounded half-up once.
  const basisRemoved = Math.floor(
    (existing.totalCostBasisCents * shares * 2 + existing.shares) /
      (existing.shares * 2)
  );
  const holdings = { ...account.holdings };
  const remaining = existing.shares - shares;
  if (remaining <= 0) {
    delete holdings[companyID];
  } else {
    holdings[companyID] = {
      ...existing,
      shares: remaining,
      totalCostBasisCents: existing.totalCostBasisCents - basisRemoved,
    };
  }
  return {
    ...account,
    cashCents: account.cashCents + principalCents - commissionCents,
    holdings,
    ordersExecuted: account.ordersExecuted + 1,
    commissionEarnedForFirmCents:
      account.commissionEarnedForFirmCents + commissionCents,
  };
}

/**
 * Settles the urged slice of a member sale (Decision 87, in the
 * circle's own tempering): the part of the sale that was the lot
 * his counsel named is judged on its own figures — its pro-rata
 * share of the cost against its pro-rata share of the proceeds —
 * and lands urgedGain or urgedLoss on his regard. Works from the
 * holding as it stood before the sale, so a sale that empties the
 * position settles entire.
 */
export function settleCircleUrgedSale(
  member: CircleMemberState,
  investor: CircleInvestorRecord,
  companyID: string,
  companyName: string,
  preHolding: CircleHoldingPosition,
  soldShares: number,
  proceedsCents: number,
  date: string
): { member: CircleMemberState; urgedSold: number; urgedProceedsCents: number } {
  if (preHolding.urgedShares <= 0 || soldShares <= 0) {
    return { member, urgedSold: 0, urgedProceedsCents: 0 };
  }
  const urgedSold = Math.min(soldShares, preHolding.urgedShares);
  const urgedBasis = Math.floor(
    (preHolding.urgedCostCents * urgedSold) / preHolding.urgedShares
  );
  const urgedProceeds = Math.floor(
    (proceedsCents * urgedSold) / soldShares
  );
  let next = member;
  const surviving = member.account.holdings[companyID];
  if (surviving) {
    next = {
      ...member,
      account: {
        ...member.account,
        holdings: {
          ...member.account.holdings,
          [companyID]: {
            ...surviving,
            urgedShares: preHolding.urgedShares - urgedSold,
            urgedCostCents: preHolding.urgedCostCents - urgedBasis,
          },
        },
      },
    };
  }
  const driver: CircleRegardDriver | null =
    urgedProceeds > urgedBasis
      ? "urgedGain"
      : urgedProceeds < urgedBasis
        ? "urgedLoss"
        : null;
  const line =
    driver === "urgedGain"
      ? `Of the ${companyName} sale, ${urgedSold} shares were the lot his counsel named: they realized ${formatMoney(urgedProceeds)} against ${formatMoney(urgedBasis)} of cost, and his regard warmed on counsel that paid.`
      : driver === "urgedLoss"
        ? `Of the ${companyName} sale, ${urgedSold} shares were the lot his counsel named: they realized ${formatMoney(urgedProceeds)} against ${formatMoney(urgedBasis)} of cost, and his regard cooled on counsel that cost him.`
        : `Of the ${companyName} sale, ${urgedSold} shares were the lot his counsel named: they realized ${formatMoney(urgedProceeds)} against ${formatMoney(urgedBasis)} of cost, neither gain nor loss to judge.`;
  if (driver) {
    next = applyCircleRegard(next, investor, driver, date, line);
  } else {
    next = {
      ...next,
      account: withMemberHistory(next.account, {
        id: `circle-urged-${member.investorId}-${companyID}-${date}-${next.account.history.length}`,
        date,
        category: "client",
        summary: line,
        cashDeltaCents: 0,
      }),
    };
  }
  return { member: next, urgedSold, urgedProceedsCents: urgedProceeds };
}

/** Assembles the firm side of a settled member trade: the commission crosses the wall, the serving broker's tally takes it, and the firm's journal carries the line (Decisions 93, 98). */
function withMemberSettlement(
  state: GameState,
  member: CircleMemberState,
  commissionCents: number,
  firmEntry: LedgerEntry
): GameState {
  const circle = state.circle!;
  return {
    ...state,
    cashCents: state.cashCents + commissionCents,
    cumulativeClientCommissionsCents:
      state.cumulativeClientCommissionsCents + commissionCents,
    staffing: accrueCommissionToBroker(
      rosterOf(state),
      brokerIdOfAccount(member.account),
      commissionCents
    ),
    history: [firmEntry, ...state.history],
    circle: {
      ...circle,
      members: circle.members.map((m) =>
        m.investorId === member.investorId ? member : m
      ),
    },
  };
}

function priceUnitOf(data: LoadedEraData, date: string): PriceUnit {
  const segment = data.eraSegments.find(
    (s) => date >= s.firstDate && date <= s.lastDate
  );
  return segment?.priceUnit ?? data.pack.priceUnit ?? "eighths";
}

/**
 * Executes one trade inside a member's segregated account, at
 * figures the caller has priced (the market engine's wrapper
 * prices them at the one door, as the client book's trades are
 * priced). Every settled trade lands the execution driver; a
 * sale's urged slice settles on its own figures beside it.
 */
export function executeCircleMemberTrade(
  data: LoadedEraData,
  state: GameState,
  investorId: string,
  companyID: string,
  side: "buy" | "sell",
  shares: number,
  priceCount: number,
  principalCents: number,
  commissionCents: number,
  executionNote: string | null = null
): { state: GameState; ok: boolean; message: string } {
  const circle = state.circle;
  if (!circle) {
    return { state, ok: false, message: "No circle book stands." };
  }
  const member = circleMemberOf(circle, investorId);
  const investor = circleInvestorById(data, investorId);
  if (!member || !investor) {
    return {
      state,
      ok: false,
      message: "That investor does not stand in the Inner Circle.",
    };
  }
  if (member.account.closedDate !== null) {
    return {
      state,
      ok: false,
      message: `${investor.name}'s account is closed and cannot accept new trades.`,
    };
  }
  const company = data.companiesById[companyID];
  if (!company) {
    return { state, ok: false, message: "That issue is not listed on the board." };
  }
  if (!Number.isInteger(shares) || shares <= 0) {
    return {
      state,
      ok: false,
      message: "Enter a whole number of shares greater than zero.",
    };
  }
  const label = company.eraAbbreviation ?? company.name;
  const priceStr = formatQuotationOnDate(
    priceCount,
    priceUnitOf(data, state.currentDate),
    state.currentDate,
    false
  );
  const date = state.currentDate;
  const orderNumber = member.account.ordersExecuted + 1;

  let nextMember: CircleMemberState;
  if (side === "buy") {
    const bought = memberBuy(
      member.account,
      companyID,
      shares,
      principalCents,
      commissionCents,
      false
    );
    if (!bought) {
      return {
        state,
        ok: false,
        message: `${investor.name}'s segregated account holds ${formatMoney(member.account.cashCents)}, which is below the ${formatMoney(principalCents + commissionCents)} needed for this purchase.`,
      };
    }
    nextMember = {
      ...member,
      account: withMemberHistory(bought, {
        id: `circle-trade-${investorId}-${date}-${orderNumber}`,
        date,
        category: "client",
        summary: `Bought ${shares} ${label} at ${priceStr} inside ${investor.name}'s segregated account (commission ${formatMoney(commissionCents)} paid to firm).${executionNote ? ` ${executionNote}` : ""}`,
        cashDeltaCents: -(principalCents + commissionCents),
      }),
    };
  } else {
    const preHolding = member.account.holdings[companyID];
    const sold = memberSell(
      member.account,
      companyID,
      shares,
      principalCents,
      commissionCents
    );
    if (!sold || !preHolding) {
      return {
        state,
        ok: false,
        message: `${investor.name}'s account holds ${preHolding?.shares ?? 0} shares of ${label}, fewer than the ${shares} requested.`,
      };
    }
    nextMember = {
      ...member,
      account: withMemberHistory(sold, {
        id: `circle-trade-${investorId}-${date}-${orderNumber}`,
        date,
        category: "client",
        summary: `Sold ${shares} ${label} at ${priceStr} inside ${investor.name}'s segregated account (commission ${formatMoney(commissionCents)} paid to firm).${executionNote ? ` ${executionNote}` : ""}`,
        cashDeltaCents: principalCents - commissionCents,
      }),
    };
    nextMember = applyCircleRegard(
      nextMember,
      investor,
      "execution",
      date,
      `The firm executed his sale of ${shares} ${label} at ${priceStr}, and he marked the execution.`
    );
    nextMember = settleCircleUrgedSale(
      nextMember,
      investor,
      companyID,
      label,
      preHolding,
      shares,
      principalCents,
      date
    ).member;
  }
  if (side === "buy") {
    nextMember = applyCircleRegard(
      nextMember,
      investor,
      "execution",
      date,
      `The firm executed his purchase of ${shares} ${label} at ${priceStr}, and he marked the execution.`
    );
  }

  const firmEntry: LedgerEntry = {
    id: `firm-circle-comm-${investorId}-${date}-${orderNumber}`,
    date,
    category: "client",
    summary: `Brokerage commission earned on ${investor.name}'s Inner Circle account (${side === "buy" ? "Buy" : "Sell"} ${shares} ${label}): ${formatMoney(commissionCents)}.`,
    cashDeltaCents: commissionCents,
  };
  return {
    state: withMemberSettlement(state, nextMember, commissionCents, firmEntry),
    ok: true,
    message: `Settled ${side === "buy" ? "purchase" : "sale"} of ${shares} ${label} for ${investor.name}. Firm earned ${formatMoney(commissionCents)} in commission.`,
  };
}

/* ==================== COUNSEL (Decision 87) ==================== */

export interface CircleQuote {
  count: number;
  unit: PriceUnit;
}

function unitValueCents(unit: PriceUnit): number {
  return unit === "eighths" ? 12.5 : unit === "sixteenths" ? 6.25 : 1;
}

/**
 * The record's one ruled inversion: the Era 1 register's contrary
 * note on Mickey Meenan is counsel law — where he enthuses over a
 * name, the name is being made, and following his counsel is
 * heeding the warning. Other investors' contrary notes stand as
 * text on their pages, not as counsel law; the record rules no
 * second inversion.
 */
export function circleCounselInverted(investor: CircleInvestorRecord): boolean {
  return investor.id === "mickey-meenan" && investor.contraryNote !== null;
}

/**
 * Deals one counsel from a confidant (Decision 87): the ask names
 * its field — the market, a company he knows, or the firm book —
 * and the dealing names a priced company from the field and a
 * round lot from the era's lots, by the variation hash of the
 * firm's seed, so the same morning deals the same counsel in every
 * run. His words are dealt from his own line bank where one stands
 * (Era 1's six, in src/data/counselBanks.ts), its company and lot
 * slots filled from the dealt facts; a member with no bank speaks
 * in the composed form, from the register's own counsel character
 * and topics with the dealt facts. The counsel stands fourteen
 * days.
 */
export function dealCircleCounsel(
  data: LoadedEraData,
  state: GameState,
  investorId: string,
  ask: CounselAsk,
  companyID: string | undefined,
  quoteFor: (companyID: string) => CircleQuote | null,
  valueOf: (companyID: string, shares: number) => number | null
): {
  state: GameState;
  ok: boolean;
  message: string;
  offer: CounselOfferRecord | null;
} {
  const circle = state.circle;
  if (!circle) {
    return { state, ok: false, message: "No circle book stands.", offer: null };
  }
  const member = circleMemberOf(circle, investorId);
  const investor = circleInvestorById(data, investorId);
  if (!member || !investor) {
    return {
      state,
      ok: false,
      message: "That investor does not stand in the Inner Circle.",
      offer: null,
    };
  }
  if (member.account.closedDate !== null) {
    return {
      state,
      ok: false,
      message: `${investor.name}'s account is closed; no counsel stands there.`,
      offer: null,
    };
  }
  if (member.account.standing < CIRCLE_CONFIDANT_REGARD) {
    return {
      state,
      ok: false,
      message: `Counsel opens only at A Confidant: ${investor.name} stands at ${member.account.standing} — ${circleRegardWord(member.account.standing)}. Raise his regard first.`,
      offer: null,
    };
  }
  if (standingCounselOf(member)) {
    return {
      state,
      ok: false,
      message: `Counsel already stands on ${investor.name}'s page, unfollowed. Work it or let its fortnight run before asking again.`,
      offer: null,
    };
  }

  const seedKey = firmSeedFor(state);
  const date = state.currentDate;
  let company: string | null = null;
  if (ask === "book") {
    if (companyID && quoteFor(companyID)) {
      company = companyID;
    } else {
      let bestValue = -1;
      for (const id of Object.keys(state.holdings).sort()) {
        const held = state.holdings[id];
        if (!held || held.shares <= 0) continue;
        const value = valueOf(id, held.shares);
        if (value !== null && value > bestValue) {
          bestValue = value;
          company = id;
        }
      }
    }
    if (!company) {
      return {
        state,
        ok: false,
        message: "The firm holds nothing he can speak to this morning.",
        offer: null,
      };
    }
  } else {
    const field = circleCounselFieldIds(data, investor);
    if (
      ask === "company" &&
      companyID &&
      field.includes(companyID) &&
      quoteFor(companyID)
    ) {
      company = companyID;
    } else {
      const quoted = field.filter((id) => quoteFor(id) !== null);
      if (quoted.length === 0) {
        return {
          state,
          ok: false,
          message: "No name in his field stands priced this morning.",
          offer: null,
        };
      }
      const ordered = orderByVariationHash(
        quoted,
        (id) => `${seedKey}|counsel-name|${investorId}|${date}|${ask}|${id}`
      );
      company = ordered[0] ?? null;
    }
  }
  if (!company) {
    return {
      state,
      ok: false,
      message: "No name in his field stands priced this morning.",
      offer: null,
    };
  }
  const quote = quoteFor(company)!;
  const companyName = data.companiesById[company]?.name ?? company;
  const shares =
    CIRCLE_COUNSEL_LOTS[
      variationIndex(
        `${seedKey}|counsel-lot|${investorId}|${date}|${ask}`,
        CIRCLE_COUNSEL_LOTS.length
      )
    ]!;
  const priceStr = formatQuotationOnDate(quote.count, quote.unit, date, false);
  const inverted = circleCounselInverted(investor);
  const bank = ERA1_COUNSEL_BANKS[investorId]?.[ask];
  let text: string;
  if (bank) {
    // His authored words (Decisions 84 to 90): a line dealt from
    // his own bank for this ask by the variation hash, its
    // company and lot slots filled from the dealt facts. For
    // Meenan the bank line is itself the warning his inverted
    // counsel gives — the inversion stands in the following,
    // not in the text.
    const line =
      bank[
        variationIndex(
          `${seedKey}|counsel-text|${investorId}|${date}|${ask}`,
          bank.length
        )
      ]!;
    text = line
      .replaceAll("{company}", companyName)
      .replaceAll("{shares}", String(shares));
  } else if (inverted) {
    // The composed form for an inverted member with no bank of
    // his own (none stands in the population today: the one
    // ruled inversion speaks from his banks above).
    text = `${investor.contraryNote} The name he enthuses over this morning is ${companyName} — ${shares} shares at ${priceStr}. Heeding the warning is the whole of the trade.`;
  } else {
    const topics = investor.counselTopics;
    const topic =
      topics.length > 0
        ? topics[
            variationIndex(
              `${seedKey}|counsel-topic|${investorId}|${date}|${ask}`,
              topics.length
            )
          ]!
        : "the market";
    text = `${investor.counselCharacter} On ${topic}, ${investor.pronoun === "she" ? "she" : "he"} names ${companyName}: ${shares} shares at ${priceStr} stand behind the word.`;
  }
  const offer: CounselOfferRecord = {
    id: `counsel-${investorId}-${date}-${member.counsels.length + 1}`,
    ask,
    companyID: company,
    companyName,
    shares,
    priceCount: quote.count,
    priceUnitMultiplier: unitValueCents(quote.unit),
    text,
    dealtOn: date,
    expiresOn: addDaysIso(date, CIRCLE_COUNSEL_STAND_DAYS),
    followedOn: null,
    ignoredOn: null,
    inverted,
  };
  const nextMember: CircleMemberState = {
    ...member,
    counsels: [...member.counsels, offer],
  };
  return {
    state: {
      ...state,
      circle: {
        ...circle,
        members: circle.members.map((m) =>
          m.investorId === investorId ? nextMember : m
        ),
      },
    },
    ok: true,
    message: text,
    offer,
  };
}

/**
 * Works the counsel standing on a member's page, at figures the
 * caller has priced for this morning. A plain counsel buys its lot
 * into his segregated account against the morning price, the lot
 * marked urged with its source, the commission crossing to the
 * firm and the execution landing on his regard. An inverted
 * counsel is heeded instead: no ticket, no lot marked, no money
 * moves — the attention driver lands for a warning heeded.
 */
export function followCircleCounsel(
  data: LoadedEraData,
  state: GameState,
  investorId: string,
  priceCount: number,
  principalCents: number,
  commissionCents: number
): { state: GameState; ok: boolean; message: string } {
  const circle = state.circle;
  if (!circle) {
    return { state, ok: false, message: "No circle book stands." };
  }
  const member = circleMemberOf(circle, investorId);
  const investor = circleInvestorById(data, investorId);
  if (!member || !investor) {
    return {
      state,
      ok: false,
      message: "That investor does not stand in the Inner Circle.",
    };
  }
  if (member.account.closedDate !== null) {
    return {
      state,
      ok: false,
      message: `${investor.name}'s account is closed; the counsel has lapsed with it.`,
    };
  }
  const offer = standingCounselOf(member);
  if (!offer) {
    return {
      state,
      ok: false,
      message: `No counsel stands on ${investor.name}'s page.`,
    };
  }
  const date = state.currentDate;
  const markedCounsels = member.counsels.map((c) =>
    c.id === offer.id ? { ...c, followedOn: date } : c
  );

  if (offer.inverted) {
    const nextMember = applyCircleRegard(
      { ...member, counsels: markedCounsels },
      investor,
      "attention",
      date,
      `His warning was heeded: the house kept its money out of ${offer.companyName}, the name he praised, and he marked the attention.`
    );
    return {
      state: {
        ...state,
        circle: {
          ...circle,
          members: circle.members.map((m) =>
            m.investorId === investorId ? nextMember : m
          ),
        },
      },
      ok: true,
      message: `The warning was heeded: no money moved on ${offer.companyName}, and ${investor.name} marked the attention.`,
    };
  }

  const company = data.companiesById[offer.companyID];
  const label = company?.eraAbbreviation ?? offer.companyName;
  const priceStr = formatQuotationOnDate(
    priceCount,
    priceUnitOf(data, date),
    date,
    false
  );
  const bought = memberBuy(
    member.account,
    offer.companyID,
    offer.shares,
    principalCents,
    commissionCents,
    true
  );
  if (!bought) {
    return {
      state,
      ok: false,
      message: `${investor.name}'s segregated account holds ${formatMoney(member.account.cashCents)}, below the ${formatMoney(principalCents + commissionCents)} the lot his counsel named requires. The counsel stands until its fortnight runs.`,
    };
  }
  let nextMember: CircleMemberState = {
    ...member,
    counsels: markedCounsels,
    account: withMemberHistory(bought, {
      id: `circle-counsel-${investorId}-${date}-${member.account.ordersExecuted + 1}`,
      date,
      category: "client",
      summary: `Worked on his counsel: bought ${offer.shares} ${label} at ${priceStr} inside his segregated account (commission ${formatMoney(commissionCents)} paid to firm). The lot stands marked as urged on his word.`,
      cashDeltaCents: -(principalCents + commissionCents),
    }),
  };
  nextMember = applyCircleRegard(
    nextMember,
    investor,
    "execution",
    date,
    `The firm worked his counsel in ${label} within the fortnight, and he marked the execution.`
  );
  const firmEntry: LedgerEntry = {
    id: `firm-circle-counsel-comm-${investorId}-${date}-${member.account.ordersExecuted + 1}`,
    date,
    category: "client",
    summary: `Brokerage commission earned on ${investor.name}'s Inner Circle account (counsel worked: Buy ${offer.shares} ${label}): ${formatMoney(commissionCents)}.`,
    cashDeltaCents: commissionCents,
  };
  return {
    state: withMemberSettlement(state, nextMember, commissionCents, firmEntry),
    ok: true,
    message: `His counsel was worked: ${offer.shares} ${label} bought into ${investor.name}'s account at ${priceStr}, the lot marked urged. Firm earned ${formatMoney(commissionCents)} in commission.`,
  };
}

/* ==================== THE WEEKLY RECONCILIATION ==================== */

function cloneCircle(circle: CircleBookState): CircleBookState {
  return {
    ...circle,
    members: circle.members.map((m) => ({
      ...m,
      account: {
        ...m.account,
        holdings: Object.fromEntries(
          Object.entries(m.account.holdings).map(([k, v]) => [k, { ...v }])
        ),
        history: [...m.account.history],
      },
      counsels: m.counsels.map((c) => ({ ...c })),
    })),
    meetableSince: { ...circle.meetableSince },
    withdrawnUntil: { ...circle.withdrawnUntil },
    withdrawnTo: { ...circle.withdrawnTo },
  };
}

function cloneRivals(rivals: RivalsState): RivalsState {
  return {
    ...rivals,
    houses: rivals.houses.map((h) => ({ ...h })),
    inheritances: [...rivals.inheritances],
  };
}

/**
 * Reconciles the social books across one weekly step, in the
 * reference build's own order: member accounts settle the week's
 * crossed actions first (with their urged lots settled at a
 * delisting's recorded terms and rescaled across a split), then
 * the record's exits close their accounts, then standing counsel
 * lapses past its fortnight, then the monthly judgment warms the
 * kept and cools the strained and closes the emptied, and last the
 * introduction watch stamps the newly meetable and withdraws the
 * long-untaken. The bankruptcy ceiling is not read here: in this
 * build the Carry On road itself caps the circle, once per
 * judgment, at the moment the road is taken.
 */
export function reconcileCircleStep(
  data: LoadedEraData,
  state: GameState,
  fromDate: string,
  toDate: string,
  netWorthCents: number,
  applyActions: BookActionApplier,
  quoteFor: (companyID: string) => CircleQuote | null,
  valueOf: (companyID: string, shares: number) => number | null
): { circle: CircleBookState; rivals: RivalsState; notices: WeekNotice[] } {
  const notices: WeekNotice[] = [];
  const seedKey = firmSeedFor(state);
  let circle: CircleBookState = state.circle
    ? cloneCircle(state.circle)
    : createEmptyCircleBook(1, state.currentDate, null);
  let rivals: RivalsState = state.rivals
    ? cloneRivals(state.rivals)
    : createEmptyRivalsState(state.currentDate);

  const replaceMember = (next: CircleMemberState) => {
    circle = {
      ...circle,
      members: circle.members.map((m) =>
        m.investorId === next.investorId ? next : m
      ),
    };
  };

  // 1. Member account crossings: crossed actions and delistings
  // settle inside each open member's segregated account, exactly
  // as a key client's settle inside his.
  for (const member of [...circle.members]) {
    if (member.account.closedDate !== null) continue;
    const investor = circleInvestorById(data, member.investorId);
    const preHoldings = member.account.holdings;
    const applied = applyActions(
      data,
      "client",
      preHoldings as Record<string, HoldingPosition>,
      member.account.cashCents,
      fromDate,
      toDate
    );
    const nextHoldings: Record<string, CircleHoldingPosition> = {};
    for (const [id, pos] of Object.entries(applied.holdings)) {
      const carried = pos as CircleHoldingPosition;
      nextHoldings[id] = {
        shares: pos.shares,
        totalCostBasisCents: pos.totalCostBasisCents,
        urgedShares: carried.urgedShares ?? 0,
        urgedCostCents: carried.urgedCostCents ?? 0,
      };
    }
    // A split or stock dividend rescales the urged lot with the
    // position: the urged shares take the position's own ratio,
    // and the urged cost stands entire, a split changing no basis.
    for (const [id, pre] of Object.entries(preHoldings)) {
      if (pre.urgedShares <= 0 || pre.shares <= 0) continue;
      const post = nextHoldings[id];
      if (post && post.shares !== pre.shares) {
        post.urgedShares = Math.floor(
          (pre.urgedShares * post.shares) / pre.shares
        );
      }
    }
    let nextMember: CircleMemberState = {
      ...member,
      account: {
        ...member.account,
        cashCents: applied.cashCents,
        holdings: nextHoldings,
        history: [...applied.entries, ...member.account.history],
      },
    };
    // A delisting settles the urged slice at the delisting's own
    // recorded terms, read from the member's urged record as it
    // stood before the crossing removed the position.
    if (investor) {
      for (const [id, pre] of Object.entries(preHoldings)) {
        if (pre.urgedShares <= 0 || nextHoldings[id]) continue;
        const company = data.companiesById[id];
        if (!company?.delisting) continue;
        const delistingDate = dateObjectToIso(company.delisting.date);
        if (delistingDate <= fromDate || delistingDate > toDate) continue;
        if (company.delisting.cause === "exchangeMove") continue;
        nextMember = settleCircleUrgedSale(
          nextMember,
          investor,
          id,
          company.name,
          pre,
          pre.shares,
          pre.shares * company.delisting.valuePerShareCents,
          delistingDate
        ).member;
      }
    }
    replaceMember(nextMember);
  }

  // 2. Exits: the record's own closings, day-precise or
  // month-precise on the client book's rule. The exit line stands
  // in his history in the record's own words, and his final regard
  // is kept.
  for (const member of [...circle.members]) {
    if (member.account.closedDate !== null) continue;
    const investor = circleInvestorById(data, member.investorId);
    if (!investor) continue;
    const closing = circleClosingIsoDate(investor);
    if (closing === null || closing > toDate) continue;
    const possessive = investor.pronoun === "she" ? "Her" : "His";
    const closed: CircleMemberState = {
      ...member,
      account: {
        ...member.account,
        closedDate: toDate,
        history: [
          {
            id: `circle-exit-${member.investorId}-${toDate}`,
            date: toDate,
            category: "client",
            summary: `${investor.exitLine} ${possessive} final standing with the house: ${member.account.standing} (${circleRegardWord(member.account.standing)}).`,
            cashDeltaCents: 0,
          },
          ...member.account.history,
        ],
      },
    };
    replaceMember(closed);
    notices.push({
      date: toDate,
      kind: "client",
      text: `${circleExitSubject(investor.exitKind)} — ${investor.name}: ${investor.exitLine} ${possessive} final standing with the house: ${member.account.standing} (${circleRegardWord(member.account.standing)}).`,
    });
  }

  // 3. Counsel expiry: a counsel unfollowed past its fortnight
  // lapses at its expiry morning, and the neglect lands there.
  // One stay stands against the lapse (Family 9, Item 6 —
  // Gregory's ruling, Dec 29, 2026): in an event week, a member
  // whose serving broker carries a BlackBerry is answered
  // inside the week, so a counsel whose fortnight would run out
  // in that week does not lapse in it — its expiry morning
  // moves out one week and is judged again on the next. The
  // counsel's own record carries the moved morning, which is
  // where the stay reads.
  const eventWeek = isEventWeek(data, fromDate, toDate);
  const staffBrokerIds = rosterOf(state).brokers.map((b) => b.id);
  for (const member of [...circle.members]) {
    if (member.account.closedDate !== null) continue;
    const investor = circleInvestorById(data, member.investorId);
    if (!investor) continue;
    let nextMember = member;
    for (const offer of member.counsels) {
      if (offer.followedOn !== null || offer.ignoredOn !== null) continue;
      if (offer.expiresOn > toDate) continue;
      if (
        eventWeek &&
        blackberryCoversBroker(
          state,
          brokerIdOfAccount(member.account),
          staffBrokerIds
        )
      ) {
        nextMember = {
          ...nextMember,
          counsels: nextMember.counsels.map((c) =>
            c.id === offer.id
              ? { ...c, expiresOn: addDaysIso(toDate, 7) }
              : c
          ),
        };
        continue;
      }
      nextMember = {
        ...nextMember,
        counsels: nextMember.counsels.map((c) =>
          c.id === offer.id ? { ...c, ignoredOn: offer.expiresOn } : c
        ),
      };
      nextMember = applyCircleRegard(
        nextMember,
        investor,
        "neglect",
        offer.expiresOn,
        `His counsel on ${offer.companyName}, dealt ${formatDateMedium(offer.dealtOn)}, stood unfollowed past its fortnight and lapsed unworked.`
      );
    }
    if (nextMember !== member) replaceMember(nextMember);
  }

  // 4. The monthly judgment: the first sight of the field seats
  // the month key silently, so no month is judged for time before
  // the circle stood. After that, each new month judges every open
  // member once: an emptied regard closes its account and the
  // custom goes elsewhere; a strained book cools him; a kept book
  // warms him. A confidant with no counsel standing may then
  // volunteer counsel, one month in two.
  const monthKey = monthKeyOf(toDate);
  if (circle.lastMonthlyKey === null) {
    circle = { ...circle, lastMonthlyKey: monthKey };
  } else if (circle.lastMonthlyKey !== monthKey) {
    for (const member of [...circle.members]) {
      if (member.account.closedDate !== null) continue;
      const investor = circleInvestorById(data, member.investorId);
      if (!investor) continue;
      if (member.account.standing <= 0) {
        replaceMember({
          ...member,
          account: {
            ...member.account,
            closedDate: toDate,
          },
        });
        const withdrawn = withdrawIntroduction(
          circle,
          rivals,
          seedKey,
          investor,
          "circleEmptied",
          `emptied|${member.investorId}|${toDate}`,
          toDate
        );
        circle = withdrawn.circle;
        rivals = withdrawn.rivals;
        const closedNow = circleMemberOf(circle, member.investorId)!;
        replaceMember({
          ...closedNow,
          account: withMemberHistory(closedNow.account, {
            id: `circle-emptied-${member.investorId}-${toDate}`,
            date: toDate,
            category: "client",
            summary: withdrawn.houseName
              ? `His regard emptied, and his account closed at the monthly judgment. His custom went to ${withdrawn.houseName}, and the street's ledger records it.`
              : "His regard emptied, and his account closed at the monthly judgment. His custom went to another house.",
            cashDeltaCents: 0,
          }),
        });
        notices.push({
          date: toDate,
          kind: "client",
          text: withdrawn.houseName
            ? `An Account Closed in the Circle — ${investor.name}: his regard emptied at the monthly judgment, and his account closed. His custom went to ${withdrawn.houseName}.`
            : `An Account Closed in the Circle — ${investor.name}: his regard emptied at the monthly judgment, and his account closed. His custom went to another house.`,
        });
        continue;
      }
      const strain = circleBookStrainForBroker(
        { ...state, circle, currentDate: toDate },
        brokerIdOfAccount(member.account)
      );
      replaceMember(
        applyCircleRegard(
          member,
          investor,
          strain.strained ? "neglect" : "attention",
          toDate,
          strain.strained
            ? `The monthly judgment found his broker's book strained — ${strain.total} open accounts stand in it — and his regard cooled for the crowding.`
            : "The monthly judgment found his account kept and his broker's book within its measure, and his regard warmed for the attention."
        )
      );
    }
    // Volunteer counsel, dealt after the judgment.
    for (const member of [...circle.members]) {
      if (member.account.closedDate !== null) continue;
      if (member.account.standing < CIRCLE_CONFIDANT_REGARD) continue;
      if (standingCounselOf(member)) continue;
      if (
        variationIndex(
          `${seedKey}|volunteer|${member.investorId}|${monthKey}`,
          CIRCLE_VOLUNTEER_MONTHS_IN
        ) !== 0
      ) {
        continue;
      }
      const investor = circleInvestorById(data, member.investorId);
      if (!investor) continue;
      const asks: CounselAsk[] = ["market", "company", "book"];
      const ask = asks[member.counsels.length % asks.length]!;
      const dealt = dealCircleCounsel(
        data,
        { ...state, circle, rivals, currentDate: toDate },
        member.investorId,
        ask,
        undefined,
        quoteFor,
        valueOf
      );
      if (dealt.ok && dealt.offer) {
        circle = dealt.state.circle;
        notices.push({
          date: toDate,
          kind: "client",
          text: `${investor.name} sends counsel of his own motion. ${dealt.offer.text}`,
        });
      }
    }
    circle = { ...circle, lastMonthlyKey: monthKey };
  }

  // 4a. The electronic mail road (Family 6 — the Messages,
  // Gregory's ruling, Dec 29, 2026): where the house holds
  // electronic mail, a confidant's volunteered counsel no longer
  // waits for the month's settlement to reach the desk — it is
  // dealt in the week's own reconcile, on the standing volunteer
  // rate (one in two) re-keyed to the week, so a reply lands
  // inside the week's play and, once the firm has worked the
  // counsel it was sent, a second exchange can follow inside the
  // same month. The guards stand as the monthly road's do — an
  // open account, a confidant's standing, and no counsel already
  // standing on his page — and the words dealt are the dealing's
  // own, from his bank or his character, as at the settlement.
  // The asked counsel is a desk conversation, dealt at the door
  // in every era, and stands unmoved by this road; the monthly
  // road above stands unmoved beside it.
  if (electronicMailHeld(state)) {
    for (const member of [...circle.members]) {
      if (member.account.closedDate !== null) continue;
      if (member.account.standing < CIRCLE_CONFIDANT_REGARD) continue;
      if (standingCounselOf(member)) continue;
      if (
        variationIndex(
          `${seedKey}|volunteer-week|${member.investorId}|${toDate}`,
          CIRCLE_VOLUNTEER_MONTHS_IN
        ) !== 0
      ) {
        continue;
      }
      const investor = circleInvestorById(data, member.investorId);
      if (!investor) continue;
      const asks: CounselAsk[] = ["market", "company", "book"];
      const ask = asks[member.counsels.length % asks.length]!;
      const dealt = dealCircleCounsel(
        data,
        { ...state, circle, rivals, currentDate: toDate },
        member.investorId,
        ask,
        undefined,
        quoteFor,
        valueOf
      );
      if (dealt.ok && dealt.offer) {
        circle = dealt.state.circle;
        notices.push({
          date: toDate,
          kind: "client",
          text: `${investor.name} sends counsel of his own motion. ${dealt.offer.text}`,
        });
      }
    }
  }

  // 5. Introductions: stamp the newly meetable, and withdraw the
  // introduction that has stood ready ninety days untaken.
  const roster = circleRosterForEra(data, circle.era);
  for (const investor of roster.investors) {
    const member = circleMemberOf(circle, investor.id);
    if (member && member.account.closedDate === null) continue;
    if (member && member.account.closedDate !== null) {
      const closing = circleClosingIsoDate(investor);
      if (closing !== null && closing <= toDate) continue;
    }
    const until = circle.withdrawnUntil[investor.id];
    if (until) {
      if (until > toDate) continue;
      // The season ran out: the withdrawal falls, and he may be
      // met again on whatever road stands ready now.
      circle = {
        ...circle,
        withdrawnUntil: withoutKey(circle.withdrawnUntil, investor.id),
        withdrawnTo: withoutKey(circle.withdrawnTo, investor.id),
      };
    }
    const standing = introductionStanding(
      data,
      { ...state, circle, rivals, currentDate: toDate },
      investor,
      netWorthCents
    );
    if (!standing.spanOpen) continue;
    const closing = circleClosingIsoDate(investor);
    if (closing !== null && closing <= toDate) continue;
    if (!standing.meetable) continue;
    const since = circle.meetableSince[investor.id];
    if (!since) {
      circle = {
        ...circle,
        meetableSince: { ...circle.meetableSince, [investor.id]: toDate },
      };
    } else if (addDaysIso(since, CIRCLE_DELAY_GRACE_DAYS) <= toDate) {
      const withdrawn = withdrawIntroduction(
        circle,
        rivals,
        seedKey,
        investor,
        "circleMissed",
        `missed|${investor.id}|${since}`,
        toDate
      );
      circle = withdrawn.circle;
      rivals = withdrawn.rivals;
      notices.push({
        date: toDate,
        kind: "client",
        text: withdrawn.houseName
          ? `A Missed Introduction — ${investor.name}: the introduction stood ready ninety days untaken, and he has gone to ${withdrawn.houseName} for ninety days. The street's ledger records it.`
          : `A Missed Introduction — ${investor.name}: the introduction stood ready ninety days untaken, and he has gone to another house for ninety days.`,
      });
    }
  }

  return { circle, rivals, notices };
}
