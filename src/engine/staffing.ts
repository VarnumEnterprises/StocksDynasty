import {
  ERA1_STAFF_CANDIDATES,
  ERA1_STAFF_POOL_LAST_DATE,
  STAFFING_BOARD_SIZE,
  staffCandidateById,
} from "../data/staffing";
import { formatMoney } from "./formatting";
import { discoveryRoadsStanding } from "./wireWebsite";
import type {
  BrokerActivityRecord,
  BrokerWeekActivity,
  ClientBookState,
  ClientTemperament,
  ConductDriver,
  EraClientRosterFile,
  GameState,
  KeyClientBookAccount,
  LedgerEntry,
  StaffBroker,
  StaffingState,
  WageClaim,
  WeekNotice,
} from "./types";

/**
 * The staffing engine (Step 7 — Staffing and Broker Pay;
 * Decisions 34, 37, 93, 105): the roster, the hiring, the
 * seating of the books, the payroll settlement, and — since
 * the capacity build — the monthly capacity judgment of
 * Decision 34, on the figures Gregory settled on Dec 28,
 * 2026. The population stands as data in src/data/staffing.ts
 * — the settled Era 1 candidate pool ported entire — and this
 * module carries only the law that reads it.
 *
 * The pay law is Decision 93's, in the reference build's own
 * shape: a broker draws a weekly salary and a share of the
 * commissions on his own book — an account names its broker,
 * and a commission follows the account. The settlement pays
 * per broker, in roster order: standing salary owing and the
 * period's salary first, then standing share owing and the
 * period's share — wages before the split, the era's own
 * order. The firm's cash pays what it covers and no more;
 * cash never goes negative for payroll. What it cannot cover
 * stands owing on the broker's own line, in its salary and
 * share parts, paid first at the next settlement. The period's
 * tallies read to zero either way — settled into pay or into
 * owing, never carried twice.
 *
 * Since Decision 262 (Dec 29, 2026) this module also carries
 * the record of the brokers' own work: the firm-book
 * assignment the player sets, and the running activity
 * record the week's work folds into. The work itself — the
 * judgment and the orders — stands in brokerAutonomy.ts;
 * what stands here is the roster's part of it, as the roster
 * stands here entire.
 *
 * Since Gregory's staff-competition directive (Dec 29,
 * 2026) the roster also carries the market's record on each
 * broker — the seasoning, the service clock, the agreed
 * wage a met demand sets, the demand standing where one
 * stands — and the record of the candidates the street has
 * taken out of the pool. The market's law itself — the
 * dealing of demands and takings, the departures, the
 * training — stands in staffMarket.ts; what stands here is
 * the roster's part of it: the fields, the board the market
 * narrows, the capacity the seasoning widens, and the
 * payroll the agreed wage reads.
 */

/** The head broker's roster id: the founding entry of every roster, and the book every account stands in until hires divide it. */
export const HEAD_BROKER_ID = "head-broker";

/** The head broker's roster name. This build takes no broker's name at the founding — the firm name is the player's naming act — so the head broker stands on the roster under his office style, as the staff directory by the door already prints him. */
export const HEAD_BROKER_NAME = "The Head Broker";

/* ==================== THE PAY RULE (Decision 93) ==================== */

/**
 * One dated form of the broker pay rules (Decision 93), in
 * the commission schedule's own shape: the rules in force on
 * a date are the last form whose morning has come. The
 * figures are the balance research's, cited in the form's
 * note; a figure the research does not carry does not stand
 * here.
 */
export interface BrokerPayRule {
  /** The first morning this form governs (ISO YYYY-MM-DD). */
  inForceFrom: string;
  /** The salary one broker draws for one week, in cents. */
  weeklySalaryCents: number;
  /** The broker's share of his book's gross commissions, as an exact fraction. */
  shareNumerator: number;
  shareDenominator: number;
  /** The citation the figures stand on, in the research's own labels. */
  note: string;
}

/**
 * The pay rules across the century. The base wage keys by era
 * on the research's own line (Gregory's ruling, Dec 28, 2026,
 * on the bug sweep's third finding — the wage stood at its
 * 1926 figure for the whole century beside a wage-priority
 * cap table that keys fourteen times). The line, stated
 * entire:
 *
 * Two documented anchors. The first is the record's Era 1
 * instance — a customer's man at $10 per week (Irving M.
 * Weiss's memoir, early 1929; an anecdote, labeled as such) —
 * standing from the line's first morning, as the rule has
 * always read it. The second is the record's 1952 instance —
 * a customer's man at $50 per week, a documented court
 * finding covering his employment from 1952 forward (New
 * York Supreme Court, Special Term, New York County, 1959).
 *
 * Between the anchors the line steps at each era's opening
 * on the straight line between them (TUNING — an
 * interpolation, stated as one): at an era opening in year
 * Y the wage stands at $10 + $40 × (Y − 1926) / 26, settled
 * round-half-up to the cent — Era 2's opening (1937) at
 * $26.92, Era 3's (1950) at $46.92.
 *
 * Past the second anchor the wage follows the wage
 * priority's own cap table (wagePriorityCapCentsOn, in the
 * bankruptcy road): at each morning that table re-keys, the
 * wage takes the 1952 anchor scaled by the cap's movement
 * from the $600 the cap stood at through the whole anchor
 * span — $50 × cap / $600, round-half-up to the cent
 * (TUNING — the extension is drawn on the cap line so pay
 * and cap move together, as the ruling directs; the cap's
 * own figures are its statutes' and its Judicial Conference
 * notices', read there). The share stands at one third in
 * every form, untouched by the ruling: the documented floor
 * of the band the record carries (the SEC Tully Committee
 * report's 33 to 45 percent, April 10, 1995; a period
 * official's "a third to a half," Commissioner A. A.
 * Sommer Jr., May 1975). The band's upper reaches belong
 * to the recruiting market: since Gregory's
 * staff-competition directive (Dec 29, 2026) the market
 * deals its demands on the salary leg of this law — a
 * broker's standing wage under the form in force, raised by
 * the market's premium (staffMarket.ts carries the dealing)
 * — and the share stands at its third through every demand,
 * met or refused.
 */
export const BROKER_PAY_RULES: BrokerPayRule[] = [
  {
    inForceFrom: "1926-01-01",
    weeklySalaryCents: 1000,
    shareNumerator: 1,
    shareDenominator: 3,
    note: "The first anchor: the record's one Era 1 instance, a customer's man at 10 dollars per week (Irving M. Weiss's memoir of a midtown boutique house, early 1929 — an anecdote in the record and labeled as such), standing from the line's first morning.",
  },
  {
    inForceFrom: "1937-01-01",
    weeklySalaryCents: 2692,
    shareNumerator: 1,
    shareDenominator: 3,
    note: "TUNING: Era 2's opening step on the straight line between the two documented anchors — $10 at 1926 rising to $50 at 1952, the 1937 opening standing eleven twenty-sixths along it.",
  },
  {
    inForceFrom: "1950-01-01",
    weeklySalaryCents: 4692,
    shareNumerator: 1,
    shareDenominator: 3,
    note: "TUNING: Era 3's opening step on the same straight line — the 1950 opening standing twenty-four twenty-sixths along it, two years short of the 1952 anchor it approaches.",
  },
  {
    inForceFrom: "1952-01-01",
    weeklySalaryCents: 5000,
    shareNumerator: 1,
    shareDenominator: 3,
    note: "The second anchor: a customer's man at 50 dollars per week, a documented court finding covering his employment from 1952 forward (New York Supreme Court, Special Term, New York County, 1959; the record does not state whether he also shared in commissions, and the share here stands on its own citations, unchanged).",
  },
  {
    inForceFrom: "1979-10-01",
    weeklySalaryCents: 16667,
    shareNumerator: 1,
    shareDenominator: 3,
    note: "TUNING: the wage follows the wage priority's cap line — the 1952 anchor scaled by the cap's movement at the Bankruptcy Code's first morning ($2,000 against the $600 the cap stood at through the anchor span).",
  },
  {
    inForceFrom: "1994-10-22",
    weeklySalaryCents: 33333,
    shareNumerator: 1,
    shareDenominator: 3,
    note: "TUNING: the cap line's 1994 keying ($4,000) carried onto the wage on the same scaling.",
  },
  {
    inForceFrom: "1998-04-01",
    weeklySalaryCents: 35833,
    shareNumerator: 1,
    shareDenominator: 3,
    note: "TUNING: the cap line's first triennial keying ($4,300) carried onto the wage on the same scaling.",
  },
  {
    inForceFrom: "2001-04-01",
    weeklySalaryCents: 38750,
    shareNumerator: 1,
    shareDenominator: 3,
    note: "TUNING: the cap line's 2001 keying ($4,650) carried onto the wage on the same scaling.",
  },
  {
    inForceFrom: "2004-04-01",
    weeklySalaryCents: 41042,
    shareNumerator: 1,
    shareDenominator: 3,
    note: "TUNING: the cap line's 2004 keying ($4,925) carried onto the wage on the same scaling.",
  },
  {
    inForceFrom: "2005-04-20",
    weeklySalaryCents: 83333,
    shareNumerator: 1,
    shareDenominator: 3,
    note: "TUNING: the cap line's 2005 keying ($10,000) carried onto the wage on the same scaling.",
  },
  {
    inForceFrom: "2007-04-01",
    weeklySalaryCents: 91250,
    shareNumerator: 1,
    shareDenominator: 3,
    note: "TUNING: the cap line's 2007 keying ($10,950) carried onto the wage on the same scaling.",
  },
  {
    inForceFrom: "2010-04-01",
    weeklySalaryCents: 97708,
    shareNumerator: 1,
    shareDenominator: 3,
    note: "TUNING: the cap line's 2010 keying ($11,725) carried onto the wage on the same scaling.",
  },
  {
    inForceFrom: "2013-04-01",
    weeklySalaryCents: 103958,
    shareNumerator: 1,
    shareDenominator: 3,
    note: "TUNING: the cap line's 2013 keying ($12,475) carried onto the wage on the same scaling.",
  },
  {
    inForceFrom: "2016-04-01",
    weeklySalaryCents: 107083,
    shareNumerator: 1,
    shareDenominator: 3,
    note: "TUNING: the cap line's 2016 keying ($12,850) carried onto the wage on the same scaling.",
  },
  {
    inForceFrom: "2019-04-01",
    weeklySalaryCents: 113750,
    shareNumerator: 1,
    shareDenominator: 3,
    note: "TUNING: the cap line's 2019 keying ($13,650) carried onto the wage on the same scaling.",
  },
  {
    inForceFrom: "2022-04-01",
    weeklySalaryCents: 126250,
    shareNumerator: 1,
    shareDenominator: 3,
    note: "TUNING: the cap line's 2022 keying ($15,150) carried onto the wage on the same scaling.",
  },
  {
    inForceFrom: "2025-04-01",
    weeklySalaryCents: 142917,
    shareNumerator: 1,
    shareDenominator: 3,
    note: "TUNING: the cap line's 2025 keying ($17,150) carried onto the wage on the same scaling — the line's last form, standing to the century's end.",
  },
];

/** The pay rule in force on a morning: the last form whose morning has come. */
export function brokerPayRuleOn(isoDate: string): BrokerPayRule {
  let rule = BROKER_PAY_RULES[0]!;
  for (const form of BROKER_PAY_RULES) {
    if (form.inForceFrom <= isoDate) rule = form;
  }
  return rule;
}

/**
 * The share of one period's commissions, in cents: the exact
 * fraction of the whole, rounded half-up to the cent once —
 * the schedule's own final-rounding discipline, applied once
 * per broker per settlement.
 */
export function brokerShareOfCents(
  rule: BrokerPayRule,
  commissionCents: number
): number {
  const scaled = commissionCents * rule.shareNumerator;
  return Math.floor(
    (2 * scaled + rule.shareDenominator) / (2 * rule.shareDenominator)
  );
}

/* ==================== THE ROSTER ==================== */

/** A fresh roster for a newly founded firm: the head broker alone, his line clean. */
export function createStaffingState(foundingDate: string): StaffingState {
  return {
    brokers: [
      {
        id: HEAD_BROKER_ID,
        name: HEAD_BROKER_NAME,
        isHeadBroker: true,
        hiredOn: foundingDate,
        periodCommissionCents: 0,
        salaryOwedCents: 0,
        shareOwedCents: 0,
        firmBookAssigned: false,
        activity: createEmptyBrokerActivity(),
        skillLevel: 0,
        serviceWeeks: 0,
        trainedLevels: 0,
        agreedWeeklySalaryCents: null,
        standingDemand: null,
      },
    ],
    marketTaken: [],
  };
}

/**
 * The roster a state carries, seated defensively: a state
 * that reaches a reader without its roster (a save the
 * migration door has not yet passed) reads as the head
 * broker alone with clean lines. The migration door in
 * ensureFullGameBooks is the one road that seats a real
 * roster onto an old save, carrying its standing owing with
 * it; this guard invents nothing and moves no cent.
 */
export function rosterOf(state: GameState): StaffingState {
  return state.staffing ?? createStaffingState(state.currentDate);
}

/** The broker standing against one roster id, or null. */
export function staffBrokerFor(
  staffing: StaffingState,
  brokerId: string
): StaffBroker | null {
  return staffing.brokers.find((b) => b.id === brokerId) ?? null;
}

/** The brokers on staff: the House standing's count (Decision 101), and the desks the room holds for the per-seat services (Decisions 190, 222). */
export function brokerCountOf(state: GameState): number {
  return rosterOf(state).brokers.length;
}

/** All that stands owing on the payroll, by part, read off the roster's own lines. */
export function payrollOwingTotals(staffing: StaffingState): {
  salaryOwedCents: number;
  shareOwedCents: number;
} {
  let salaryOwedCents = 0;
  let shareOwedCents = 0;
  for (const broker of staffing.brokers) {
    salaryOwedCents += broker.salaryOwedCents;
    shareOwedCents += broker.shareOwedCents;
  }
  return { salaryOwedCents, shareOwedCents };
}

/** The broker whose book one key account stands in: its seated broker, or the head broker where no seating stands written. */
export function brokerIdOfAccount(account: {
  brokerId?: string | null;
}): string {
  return account.brokerId ?? HEAD_BROKER_ID;
}

/** The broker whose book the pooled book stands in, under the same discipline. */
export function brokerIdOfPooled(pooled: {
  brokerId?: string | null;
}): string {
  return pooled.brokerId ?? HEAD_BROKER_ID;
}

/**
 * Writes one commission onto the tally of the broker whose
 * book produced it (Decision 93's attribution: an account
 * names its broker, and a commission follows the account).
 * Called at the working of each client order, at the one door
 * every client trade settles through. A commission written
 * against a broker the roster does not hold — no road in the
 * game produces one, brokers never leaving the roster — falls
 * to the head broker's tally rather than vanishing.
 */
export function accrueCommissionToBroker(
  staffing: StaffingState,
  brokerId: string,
  commissionCents: number
): StaffingState {
  const target = staffBrokerFor(staffing, brokerId)
    ? brokerId
    : HEAD_BROKER_ID;
  return {
    ...staffing,
    brokers: staffing.brokers.map((broker) =>
      broker.id === target
        ? {
            ...broker,
            periodCommissionCents:
              broker.periodCommissionCents + commissionCents,
          }
        : broker
    ),
  };
}

/* ==================== THE BOARD AND THE HIRING (Decisions 34, 37) ==================== */

const FNV_OFFSET_BASIS = 0xcbf29ce484222325n;
const FNV_PRIME = 0x100000001b3n;
const MASK_64 = (1n << 64n) - 1n;
const SIGN_64 = 1n << 63n;
const MOD_64 = 1n << 64n;

function toSigned64(value: bigint): bigint {
  return value >= SIGN_64 ? value - MOD_64 : value;
}

/**
 * A stable 64-bit hash of a string, FNV-1a with a SplitMix
 * final mix — the reference build's variation hash, ported
 * arithmetic for arithmetic: pure arithmetic on the string's
 * code units, so the same key hashes the same on every
 * platform and every run, which is the whole of the board's
 * determinism. Returns the signed reading, as the reference's
 * comparison reads it.
 */
export function variationHash(text: string): bigint {
  let hash = FNV_OFFSET_BASIS;
  for (let i = 0; i < text.length; i++) {
    hash ^= BigInt(text.charCodeAt(i));
    hash = (hash * FNV_PRIME) & MASK_64;
  }
  hash = (hash ^ (toSigned64(hash) >> 29n)) & MASK_64;
  hash = (hash * 0xbf58476d1ce4e5b9n) & MASK_64;
  hash = (hash ^ (toSigned64(hash) >> 32n)) & MASK_64;
  return toSigned64(hash);
}

/**
 * The firm's variation seed, derived from the one founding
 * fact every save carries — the firm's own name — so the
 * board a firm sees is the same on every device and in every
 * run, exactly as the record requires of a derived board.
 * The reference build seeds its variation from the founding;
 * this build's founding takes no seed, and the name stands
 * in its place.
 */
export function firmSeedFor(state: GameState): string {
  return variationHash(state.firmName).toString();
}

/**
 * The board of candidates standing in one month for one firm
 * (Decision 37): three of the pool, dealt by the variation
 * hash of the firm's seed, the month, and the candidate —
 * the same board on every morning of the month and on every
 * device, turning over as the months turn, and never offering
 * a broker the firm already holds. The board is derived,
 * never saved: the same firm in the same month is always
 * offered the same board, forever. Outside the pool's own
 * era the board stands empty — the pool is that era's people.
 */
/** Whether any candidate pool stands on the board on a morning: the one pool the build carries is Era 1's, and it stands for Era 1's mornings alone. */
export function staffPoolStandsOn(isoDate: string): boolean {
  return isoDate <= ERA1_STAFF_POOL_LAST_DATE;
}

export function staffingBoard(
  state: GameState,
  isoDate: string
): { id: string; name: string; note: string }[] {
  if (!staffPoolStandsOn(isoDate)) return [];
  const month = isoDate.slice(0, 7);
  const seed = firmSeedFor(state);
  const staffing = rosterOf(state);
  const onStaff = new Set(staffing.brokers.map((b) => b.id));
  // The market's takings (Gregory's directive, Dec 29,
  // 2026): a candidate another house has taken out of the
  // pool is never offered again — the board is what the
  // market leaves standing.
  const taken = new Set(
    (staffing.marketTaken ?? []).map((entry) => entry.candidateId)
  );
  const standing = ERA1_STAFF_CANDIDATES.filter(
    (c) => !onStaff.has(c.id) && !taken.has(c.id)
  );
  standing.sort((a, b) => {
    const hashA = variationHash(`${seed}|staffing-board|${month}|${a.id}`);
    const hashB = variationHash(`${seed}|staffing-board|${month}|${b.id}`);
    if (hashA !== hashB) return hashA < hashB ? -1 : 1;
    return a.id < b.id ? -1 : a.id > b.id ? 1 : 0;
  });
  return standing.slice(0, STAFFING_BOARD_SIZE);
}

/**
 * Hires one candidate at the player's act (Decision 34): the
 * only road from the board to the roster. The broker joins
 * with an empty book and a clean tally — the accounts he
 * serves are seated by the player's hand, never by the
 * hiring — and nothing is charged at the act: a broker is
 * paid as the payroll settles (Decision 93), out of firm
 * cash. A person is hired once; a second hiring is refused
 * as already on staff, and a candidate the street has taken
 * is refused as placed elsewhere. No broker is let go at
 * any control in this build: dismissal stands ruled out
 * (Gregory's ruling, Dec 27, 2026, untouched by the
 * directive that followed it). A broker leaves the roster
 * by the broker's own act alone — taking another house's
 * offer at a demand refused or left unanswered — and that
 * road stands in staffMarket.ts entire.
 */
export function hireBroker(
  state: GameState,
  candidateId: string
): { state: GameState; ok: boolean; message: string } {
  const candidate = staffCandidateById(candidateId);
  if (!candidate) {
    return {
      state,
      ok: false,
      message: "No such candidate stands looking for a place.",
    };
  }
  if (!staffPoolStandsOn(state.currentDate)) {
    return {
      state,
      ok: false,
      message: `${candidate.name} stood on the board in the pool's own era; that pool does not stand in this one.`,
    };
  }
  const staffing = rosterOf(state);
  if (staffBrokerFor(staffing, candidate.id)) {
    return {
      state,
      ok: false,
      message: `${candidate.name} already stands on the roster: a person is hired once.`,
    };
  }
  const taken = (staffing.marketTaken ?? []).find(
    (entry) => entry.candidateId === candidate.id
  );
  if (taken) {
    return {
      state,
      ok: false,
      message: `${candidate.name} has taken a place with ${taken.houseName}: the market reached that desk first.`,
    };
  }
  const today = state.currentDate;
  const entry: LedgerEntry = {
    id: `hire-${candidate.id}-${today}`,
    date: today,
    category: "event",
    summary: `A broker joins the firm: ${candidate.name} takes a desk, at the house pay — ${formatMoney(brokerPayRuleOn(today).weeklySalaryCents)} a week in salary and a third of the commissions on the broker's own book. The new book stands empty until the firm seats its accounts with the broker.`,
    cashDeltaCents: 0,
  };
  const notice: WeekNotice = {
    date: today,
    kind: "event",
    text: `${candidate.name} has joined the firm and taken a desk.`,
  };
  return {
    state: {
      ...state,
      staffing: {
        ...staffing,
        brokers: [
          ...staffing.brokers,
          {
            id: candidate.id,
            name: candidate.name,
            isHeadBroker: false,
            hiredOn: today,
            periodCommissionCents: 0,
            salaryOwedCents: 0,
            shareOwedCents: 0,
            firmBookAssigned: false,
            activity: createEmptyBrokerActivity(),
            skillLevel: 0,
            serviceWeeks: 0,
            trainedLevels: 0,
            agreedWeeklySalaryCents: null,
            standingDemand: null,
          },
        ],
      },
      history: [entry, ...state.history],
      weekNotices: [notice, ...state.weekNotices],
      carriedActNotices: [notice, ...(state.carriedActNotices ?? [])],
    },
    ok: true,
    message: `${candidate.name} has joined the firm and taken a desk.`,
  };
}

/* ==================== THE SEATING OF THE BOOKS (Decision 34) ==================== */

/**
 * Seats one open key account in one broker's book, at the
 * player's hand (Decision 34): the account names its broker
 * from this act, and its commissions follow it from the next
 * working. Seating with the head broker writes the standing
 * null, so a book's shape never changes under the act that
 * returns it home. A closed account's book is history and is
 * not reseated. Nothing reshuffles in silence: an existing
 * firm's accounts keep their standing attribution until the
 * player moves them, and new arrivals keep joining the head
 * broker's book.
 */
export function seatKeyClient(
  state: GameState,
  clientId: string,
  brokerId: string
): { state: GameState; ok: boolean; message: string } {
  const broker = staffBrokerFor(rosterOf(state), brokerId);
  if (!broker) {
    return {
      state,
      ok: false,
      message: "No such broker stands on the roster.",
    };
  }
  const account = state.clientBook.keyClients.find((c) => c.id === clientId);
  if (!account) {
    return {
      state,
      ok: false,
      message: "That client account was not found in the Client Book.",
    };
  }
  if (account.closedDate !== null) {
    return {
      state,
      ok: false,
      message: "That account stands closed; its book is history and is not reseated.",
    };
  }
  return {
    state: {
      ...state,
      clientBook: {
        ...state.clientBook,
        keyClients: state.clientBook.keyClients.map((c) =>
          c.id === clientId
            ? { ...c, brokerId: broker.isHeadBroker ? null : brokerId }
            : c
        ),
      },
    },
    ok: true,
    message: broker.isHeadBroker
      ? "The account stands in the head broker's book."
      : `The account stands in ${broker.name}'s book.`,
  };
}

/** Seats the pooled book in one broker's book, under the same discipline as a key account's seating. */
export function seatPooledBook(
  state: GameState,
  brokerId: string
): { state: GameState; ok: boolean; message: string } {
  const broker = staffBrokerFor(rosterOf(state), brokerId);
  if (!broker) {
    return {
      state,
      ok: false,
      message: "No such broker stands on the roster.",
    };
  }
  return {
    state: {
      ...state,
      clientBook: {
        ...state.clientBook,
        pooled: {
          ...state.clientBook.pooled,
          brokerId: broker.isHeadBroker ? null : brokerId,
        },
      },
    },
    ok: true,
    message: broker.isHeadBroker
      ? "The pooled book stands in the head broker's book."
      : `The pooled book stands in ${broker.name}'s book.`,
  };
}

/* ==================== THE BROKERS' OWN WORK (Decision 262) ==================== */

/**
 * The weeks of a broker's own work the running record keeps
 * (Decision 262): half a year of Mondays' evidence stands on
 * the Staffing tab; the lifetime tallies carry the rest of
 * the century. A record-keeping figure, not a balance
 * figure — TUNING of the shelf, not of the work.
 */
export const BROKER_ACTIVITY_WEEKS_KEPT = 26;

/** An empty activity record: the standing of a broker who has never worked a book, and the default the save door seats on a roster written before the ruling. */
export function createEmptyBrokerActivity(): BrokerActivityRecord {
  return {
    ordersWorked: 0,
    clientOrdersWorked: 0,
    firmOrdersWorked: 0,
    commissionEarnedCents: 0,
    lastWorkedDate: null,
    weeks: [],
  };
}

/**
 * The broker's activity record, read defensively in the
 * roster's standing manner: a roster entry that reaches a
 * reader without its record (a save the door has not yet
 * passed) reads as an empty record. The door in
 * ensureFullGameBooks is the one road that seats a real
 * record onto an old save; this guard invents no work and
 * moves no cent.
 */
export function brokerActivityOf(broker: StaffBroker): BrokerActivityRecord {
  return broker.activity ?? createEmptyBrokerActivity();
}

/** Whether the player has assigned this broker to work the firm book (Decision 262): the written flag, absent reading as unassigned — and never read for the head broker, whose hand on the firm book is the player's own. */
export function brokerWorksFirmBook(broker: StaffBroker): boolean {
  return !broker.isHeadBroker && broker.firmBookAssigned === true;
}

/**
 * Folds one week's work into one broker's running record
 * (Decision 262): the lifetime tallies take the week's
 * orders and commissions entire, the week's line stands at
 * the head of the recent weeks, and the shelf keeps its
 * standing count. A week in which the broker settled
 * nothing writes nothing — the record is a record of work,
 * and an idle week is not work. Called by the autonomy step
 * alone, once per broker per worked week.
 */
export function recordBrokerWork(
  staffing: StaffingState,
  brokerId: string,
  week: BrokerWeekActivity
): StaffingState {
  if (week.ordersWorked <= 0) return staffing;
  return {
    ...staffing,
    brokers: staffing.brokers.map((broker) => {
      if (broker.id !== brokerId) return broker;
      const record = brokerActivityOf(broker);
      return {
        ...broker,
        activity: {
          ordersWorked: record.ordersWorked + week.ordersWorked,
          clientOrdersWorked:
            record.clientOrdersWorked + week.clientOrdersWorked,
          firmOrdersWorked: record.firmOrdersWorked + week.firmOrdersWorked,
          commissionEarnedCents:
            record.commissionEarnedCents + week.commissionEarnedCents,
          lastWorkedDate: week.date,
          weeks: [week, ...record.weeks].slice(
            0,
            BROKER_ACTIVITY_WEEKS_KEPT
          ),
        },
      };
    }),
  };
}

/**
 * Assigns one hired broker to work the firm book, or stands
 * the broker down from it, at the player's hand (Decision
 * 262): the ruling's one control over the brokers' autonomy,
 * seated beside the seating of the client books it stands
 * beside in kind. The assignment moves no money and works
 * no order at the act — the broker's hand falls on the firm
 * book at the week's step, under the same judgment the
 * client books are worked by. The head broker takes no
 * assignment: the firm book is already in the head broker's
 * hand, and that hand is the player's.
 */
export function setBrokerFirmBookAssignment(
  state: GameState,
  brokerId: string,
  assigned: boolean
): { state: GameState; ok: boolean; message: string } {
  const broker = staffBrokerFor(rosterOf(state), brokerId);
  if (!broker) {
    return {
      state,
      ok: false,
      message: "No such broker stands on the roster.",
    };
  }
  if (broker.isHeadBroker) {
    return {
      state,
      ok: false,
      message:
        "The firm book stands in the head broker's own hand already: no assignment is written for it.",
    };
  }
  if (brokerWorksFirmBook(broker) === assigned) {
    return {
      state,
      ok: false,
      message: assigned
        ? `${broker.name} already stands assigned to the firm book.`
        : `${broker.name} does not stand assigned to the firm book.`,
    };
  }
  return {
    state: {
      ...state,
      staffing: {
        ...rosterOf(state),
        brokers: rosterOf(state).brokers.map((entry) =>
          entry.id === brokerId
            ? { ...entry, firmBookAssigned: assigned }
            : entry
        ),
      },
    },
    ok: true,
    message: assigned
      ? `${broker.name} stands assigned to the firm book: the broker will work it at the week's step, beside the broker's own client book.`
      : `${broker.name} stands down from the firm book: the broker's work is the client book alone from here.`,
  };
}

/* ==================== THE PAYROLL SETTLEMENT (Decision 93) ==================== */

export interface PayrollSettlement {
  /** The firm's cash after the settlement: the opening cash less what the settlement paid, never taken below the standing form's floor. */
  cashCents: number;
  /** The roster after the settlement: owing standing in its parts, tallies read to zero. */
  staffing: StaffingState;
  /** All the settlement paid, in cents: salary and share together, the figure the salaries-settled counter carries (Step 1's Carry On adds its whole priority payment to the same counter). */
  paidCents: number;
  /** The salary owing standing after the settlement, summed over the roster: the figure the bankruptcy record's aggregate carries. */
  salaryOwedCents: number;
  /** The share owing standing after the settlement, summed over the roster. */
  shareOwedCents: number;
  /** The settlement's own ledger entry, itemizing the roster where the roster is more than its founding line. */
  entry: LedgerEntry;
}

/**
 * Settles one week's payroll over the whole roster
 * (Decision 93): per broker, in roster order, standing salary
 * owing and the week's salary first, then standing share
 * owing and the period's share of the broker's own book. The
 * standing owing is paid down inside each broker's own turn,
 * so an old line's arrears never wait behind a new line's
 * week. What the cash cannot cover stands owing on the
 * broker's line in its two parts; the settlement never takes
 * the cash below nothing for the payroll's sake. This is the
 * settlement the bankruptcy road reads: the aggregates it
 * returns are the roster's own sums, and the road's watch and
 * judgment stand on them exactly where they stood on the
 * single line this settlement replaces.
 */
export function settleWeeklyPayroll(
  state: GameState,
  toDate: string
): PayrollSettlement {
  const rule = brokerPayRuleOn(toDate);
  const staffing = rosterOf(state);
  let available = Math.max(state.cashCents, 0);
  let paidCents = 0;

  const lines: {
    broker: StaffBroker;
    salaryPaid: number;
    sharePaid: number;
    shareDue: number;
  }[] = [];

  const nextBrokers = staffing.brokers.map((broker) => {
    // A broker standing on an agreed wage (a met demand,
    // Gregory's directive, Dec 29, 2026) is settled at the
    // agreed figure in place of the rule's wage — through
    // this same settlement, in this same order, so the
    // owing it can leave and the aggregates the bankruptcy
    // road reads are this settlement's own, exactly as for
    // any broker on the rule's wage.
    const salaryDue =
      broker.salaryOwedCents +
      (broker.agreedWeeklySalaryCents ?? rule.weeklySalaryCents);
    const salaryPaid = Math.min(available, salaryDue);
    available -= salaryPaid;
    const shareDue =
      broker.shareOwedCents +
      brokerShareOfCents(rule, broker.periodCommissionCents);
    const sharePaid = Math.min(available, shareDue);
    available -= sharePaid;
    paidCents += salaryPaid + sharePaid;
    lines.push({ broker, salaryPaid, sharePaid, shareDue });
    return {
      ...broker,
      periodCommissionCents: 0,
      salaryOwedCents: salaryDue - salaryPaid,
      shareOwedCents: shareDue - sharePaid,
    };
  });

  const nextStaffing: StaffingState = { ...staffing, brokers: nextBrokers };
  const totals = payrollOwingTotals(nextStaffing);
  const owingTotal = totals.salaryOwedCents + totals.shareOwedCents;

  // The founding form is chosen on what this settlement carried,
  // not on what remains owing after it: a share that fell due and
  // was paid in full in the week is part of the week's payment,
  // and the itemized form is the truthful one for it (bug sweep,
  // Dec 28, 2026 — the after-settlement test called a paid share
  // "salary" whenever it happened to clear).
  const shareStoodThisWeek = lines.some((line) => line.shareDue > 0);
  let summary: string;
  if (staffing.brokers.length === 1 && !shareStoodThisWeek) {
    // The founding line's standing forms, kept word for word:
    // a one-broker firm with no share standing reads exactly
    // as the single-line settlement read.
    const salary = rule.weeklySalaryCents;
    summary =
      totals.salaryOwedCents > 0
        ? `Weekly office salary settled in part: ${formatMoney(paidCents)} paid, and ${formatMoney(totals.salaryOwedCents)} stands owing on the payroll.`
        : paidCents > salary
          ? `Weekly office salary settled: ${formatMoney(paidCents)}, clearing the payroll owing in full.`
          : `Weekly office salary settled: ${formatMoney(salary)}.`;
  } else {
    const parts = lines.map(
      (line) =>
        `${line.broker.name}: ${formatMoney(line.salaryPaid)} salary${
          line.shareDue > 0 ? ` and ${formatMoney(line.sharePaid)} share` : ""
        }`
    );
    summary =
      `Weekly payroll settled: ${formatMoney(paidCents)} paid — ${parts.join("; ")}.` +
      (owingTotal > 0
        ? ` ${formatMoney(owingTotal)} stands owing on the payroll.`
        : "");
  }

  return {
    cashCents: state.cashCents - paidCents,
    staffing: nextStaffing,
    paidCents,
    salaryOwedCents: totals.salaryOwedCents,
    shareOwedCents: totals.shareOwedCents,
    entry: {
      id: `salary-${toDate}`,
      date: toDate,
      category: "salary",
      summary,
      cashDeltaCents: -paidCents,
    },
  };
}

/* ==================== THE WAGE PRIORITY'S CLAIMS (Decision 105) ==================== */

/**
 * The roster's claims as a judgment's morning freezes them,
 * in roster order (Decision 105): each broker's salary owing
 * and share owing on his own line. The judgment carries this
 * snapshot, and the Carry On settlement reads the priority
 * from it — the window and the cap applied broker by broker,
 * never to the firm's aggregate.
 */
export function wageClaimsFromRoster(state: GameState): WageClaim[] {
  return rosterOf(state).brokers.map((broker) => ({
    brokerId: broker.id,
    brokerName: broker.name,
    salaryOwedCents: broker.salaryOwedCents,
    shareOwedCents: broker.shareOwedCents,
  }));
}

/**
 * One broker's wage-priority claim, in cents (Decision 105):
 * the owing of the standing window — the window's weekly
 * paydays at the standing wage — with the share owing beside
 * it, the whole capped at the era statute's per-broker
 * figure. The keyed figures (the cap, the window's paydays,
 * the wage) are the caller's to key at their choice points;
 * the arithmetic is the one the road has always run, now read
 * per broker instead of on the single line.
 */
export function wagePriorityClaimCents(
  claim: WageClaim,
  capCents: number,
  windowWeeks: number,
  weeklySalaryCents: number
): number {
  const windowCents = windowWeeks * weeklySalaryCents;
  return Math.min(
    capCents,
    Math.min(claim.salaryOwedCents, windowCents) + claim.shareOwedCents
  );
}

/* ==================== THE CAPACITY JUDGMENT (Decision 34) ==================== */

/**
 * The capacity figures of Decision 34, settled by Gregory on
 * Dec 28, 2026 (the tuning walk, Item 1): no longer the
 * reference build's provisional tuning block, but the figures
 * stand where that block stood, in one place, for any future
 * balance pass to re-rule in one place. The key figure is set
 * against Decision 18's founding postures — Classroom seats
 * five key clients on the opening morning — so a founded firm
 * opens within its one broker's capacity in every difficulty,
 * and the strain arrives only as the book grows: the hiring
 * decision the judgment exists to pose. The pooled figure
 * stands the same way: the largest founding book (Classroom's
 * thirty) stands exactly at one broker's capacity, and growth
 * past it is the second hiring pressure.
 */
/** One broker serves five key clients well. */
export const KEY_CLIENTS_PER_BROKER = 5;
/** The firm serves thirty pooled clients for every broker on staff. */
export const POOLED_CLIENTS_PER_BROKER = 30;
/** The pooled book grows or drifts by two clients in a judged month: a slow leak and a slow filling. */
export const POOLED_MONTHLY_MOVEMENT_CLIENTS = 2;
/**
 * The funds one pooled client carries, in cents — not tuning
 * but the roster's own rate: the seeds carry thirty clients
 * and $9,000, twenty and $6,000, twelve and $3,600 in every
 * difficulty, $300 a client, at which growth adds funds and
 * drift removes them.
 */
export const POOLED_FUNDS_PER_CLIENT_CENTS = 30000;

/**
 * The history line a strained month writes in a key client's
 * own record: the capacity judgment's one line, in the
 * reference build's words, standing beside the unanswered
 * order's line as the record of why the standing moved.
 */
export const CAPACITY_STRAIN_LINE =
  "The book stood larger than its broker could serve well, and the service showed it.";

/**
 * Decision 94's neglect movement before any temperament
 * tempers it: the movement the pooled book takes whole, the
 * pooled book carrying no one temperament to temper by.
 * clientBook's conduct table carries the same figure as its
 * neglect base; the two stand or fall together under the one
 * decision.
 */
const NEGLECT_BASE_MOVEMENT = -3;

/** The month key of a morning, "YYYY-MM": the capacity judgment's whole clock. */
export function capacityMonthKeyOf(isoDate: string): string {
  return isoDate.slice(0, 7);
}

/** The open key accounts standing in one broker's book, in the book's own order: the load his capacity is judged against. */
export function keyAccountsInBook(
  book: ClientBookState,
  brokerId: string
): KeyClientBookAccount[] {
  return book.keyClients.filter(
    (account) =>
      account.closedDate === null &&
      brokerIdOfAccount(account) === brokerId
  );
}

/** How many open key clients stand in one broker's book. */
export function keyLoadForBroker(
  book: ClientBookState,
  brokerId: string
): number {
  return keyAccountsInBook(book, brokerId).length;
}

/** Whether one broker's key book stands over the broker's capacity: the strain's trigger, judged on the broker's own book as the broker's pay is — against the figure the broker's own seasoning sets (keyClientsServedWell), so a seasoned broker's larger book stands unstrained where a green broker's would strain. */
export function brokerOverCapacity(
  book: ClientBookState,
  broker: StaffBroker
): boolean {
  return keyLoadForBroker(book, broker.id) > keyClientsServedWell(broker);
}

/* ==================== SEASONING (Staff Competition and Skills) ==================== */

/**
 * The highest grade of seasoning a broker can stand at
 * (Gregory's directive, Dec 29, 2026): five grades past the
 * first — a record-keeping bound of the market's design,
 * not a balance figure. The market's law — how service and
 * training raise the grade, and what the grade costs —
 * stands in staffMarket.ts; the readings of the grade stand
 * here and in brokerAutonomy.ts, where the game already
 * reads a broker.
 */
export const SKILL_MAX_LEVEL = 5;

/**
 * A broker's grade of seasoning, read defensively in the
 * roster's standing manner: an entry that reaches a reader
 * without its grade (a save the door has not yet passed)
 * reads at the first grade. The door in
 * ensureFullGameBooks seats the written 0; this guard
 * invents no skill.
 */
export function skillLevelOf(broker: StaffBroker): number {
  const level = broker.skillLevel ?? 0;
  if (level < 0) return 0;
  if (level > SKILL_MAX_LEVEL) return SKILL_MAX_LEVEL;
  return Math.floor(level);
}

/** The plain words a grade of seasoning stands under, on the surfaces that print it: the grade's own name, carrying no figure the player must decode. */
export function brokerSkillWord(level: number): string {
  switch (Math.max(0, Math.min(SKILL_MAX_LEVEL, Math.floor(level)))) {
    case 1:
      return "Learning the Book";
    case 2:
      return "Steady";
    case 3:
      return "Seasoned";
    case 4:
      return "A Sure Hand";
    case 5:
      return "A Name on the Street";
    default:
      return "New to the Desk";
  }
}

/**
 * The key clients one broker serves well (Decision 34, as
 * Gregory's directive of Dec 29, 2026 settles its reading):
 * the settled figure of five, and one more for every grade
 * of seasoning the broker stands at — skill shows first in
 * the strain a broker withstands, the book a seasoned hand
 * carries without the service showing it. The head broker
 * stands at the settled figure entire: the head broker's
 * grade never moves, the house itself being the player's
 * own hand.
 */
export function keyClientsServedWell(broker: StaffBroker): number {
  return KEY_CLIENTS_PER_BROKER + skillLevelOf(broker);
}

/** The key clients the whole staff can serve well: each broker's own figure, summed over the roster — a seasoned staff serves a larger book than a green one of the same headcount. */
export function keyCapacityOf(staffing: StaffingState): number {
  return staffing.brokers.reduce(
    (sum, broker) => sum + keyClientsServedWell(broker),
    0
  );
}

/** The pooled clients the whole staff can serve: the per-broker figure, times the headcount — the pooled book is one aggregate, so its capacity is the staff's whole figure. */
export function pooledCapacityOf(staffing: StaffingState): number {
  return POOLED_CLIENTS_PER_BROKER * staffing.brokers.length;
}

/** What one monthly capacity judgment did, for the step that wires it into the week's notices and the street's ledger. */
export interface CapacityJudgment {
  /** The Client Book as judged: strained standings moved and their lines written, the pooled book drifted or grown. The same book, untouched, where no month turned. */
  book: ClientBookState;
  /** The month key the judgment stands seated at after this reading: the month of the morning it read. */
  monthKey: string;
  /**
   * The clients the pooled book lost to drift in this
   * judgment, or zero. The naming of the drift — the house it
   * went to, where a rival stands seated (Decision 88), and
   * the memorandum that carries the warning — stands with the
   * step's own wiring, which holds both books in its hands;
   * this count and the pooled count after are the facts it
   * reads.
   */
  driftedClients: number;
  /** The pooled book's client count after the judgment: the figure the drift memorandum states. */
  pooledCountAfter: number;
}

/**
 * The monthly capacity judgment of Decision 34, ported from
 * the reference build's reconcileStaffing on the settled
 * figures: the books are judged against the staff's capacity
 * once a month, inside the weekly step's chain between the
 * Client Book's own reconciliation and the desks that read
 * the judged book. Idempotent by its month key — the seated
 * month on the state is the judgment's whole clock — and the
 * first sight of a household seats its month silently, as a
 * late-seated tray invents no letters behind itself: a firm
 * founded this month, or restored from a save that predates
 * the judgment, is judged first at the turning of the next
 * month, on the book as it then stands.
 *
 * The judgment itself:
 * - Key strain. A broker whose open key book stands over his
 *   capacity serves it strained: each of his open key clients
 *   takes the conduct law's neglect movement (Decision 94),
 *   tempered by the client's own temperament and recorded in
 *   the account's own history with the judgment's one line.
 *   Strain moves standing only; it closes no account —
 *   closings stay Decision 90's dated business.
 * - Pooled drift. The pooled book over the firm's pooled
 *   capacity loses two clients in the month (fewer where the
 *   excess is fewer) at the roster seeds' own rate of funds,
 *   and its standing takes the neglect whole.
 * - Pooled growth. The pooled book under its capacity gains
 *   two clients in the month (fewer where the room is fewer)
 *   at the same rate — and, since Family 9, one more for each
 *   discovery road standing (the website, the social
 *   presence), a house that can be found filling faster.
 *   Growth lays no memorandum: it is the
 *   quiet benefit, stated in the counts the surfaces carry.
 *
 * The conduct law itself is the Client Book's (applyConduct,
 * Decision 94) and is handed in by the caller, in this
 * build's standing pattern for a reconciliation that reads
 * across the books — the same pattern the Client Book's own
 * reconciliation takes for the firm book's actions.
 */
export function reconcileStaffingCapacity(
  state: GameState,
  book: ClientBookState,
  roster: EraClientRosterFile,
  toDate: string,
  applyConduct: (
    standing: number,
    driver: ConductDriver,
    temperament: ClientTemperament
  ) => number
): CapacityJudgment {
  const monthKey = capacityMonthKeyOf(toDate);
  const seated = state.lastCapacityMonthKey ?? null;
  if (seated === null || seated === monthKey) {
    // The first sight seats the month silently; a month
    // already seated stands judged. Either way, nothing moves.
    return {
      book,
      monthKey,
      driftedClients: 0,
      pooledCountAfter: book.pooled.clientCount,
    };
  }

  const staffing = rosterOf(state);

  // The key strain, broker by broker in roster order: a
  // broker over his capacity serves his whole book strained.
  let nextClients = book.keyClients;
  let clientsCopied = false;
  for (const broker of staffing.brokers) {
    if (!brokerOverCapacity(book, broker)) continue;
    for (const account of keyAccountsInBook(book, broker.id)) {
      const record = roster.clients.find((c) => c.id === account.id);
      if (!record) continue;
      if (!clientsCopied) {
        nextClients = [...book.keyClients];
        clientsCopied = true;
      }
      const index = nextClients.findIndex((c) => c.id === account.id);
      if (index < 0) continue;
      const standing = nextClients[index]!;
      nextClients[index] = {
        ...standing,
        standing: applyConduct(standing.standing, "neglect", record.patience),
        history: [
          {
            id: `cb-strain-${account.id}-${monthKey}`,
            date: toDate,
            category: "client",
            summary: CAPACITY_STRAIN_LINE,
            cashDeltaCents: 0,
          },
          ...standing.history,
        ],
      };
    }
  }

  // The pooled book, against the whole staff's capacity:
  // over it, clients drift away and the book's trust falls;
  // under it, the book grows into the room the staff makes.
  const capacity = pooledCapacityOf(staffing);
  let pooled = book.pooled;
  let driftedClients = 0;
  if (pooled.clientCount > capacity) {
    const drift = Math.min(
      pooled.clientCount - capacity,
      POOLED_MONTHLY_MOVEMENT_CLIENTS
    );
    driftedClients = drift;
    const fundsOut = drift * POOLED_FUNDS_PER_CLIENT_CENTS;
    pooled = {
      ...pooled,
      clientCount: pooled.clientCount - drift,
      combinedFundsCents: Math.max(0, pooled.combinedFundsCents - fundsOut),
      standing: Math.max(
        0,
        Math.min(100, pooled.standing + NEGLECT_BASE_MOVEMENT)
      ),
    };
  } else if (pooled.clientCount < capacity) {
    // The discovery roads (Family 9, Items 1 and 3 — Gregory's
    // rulings, Dec 29, 2026): pooled growth reads the roads a
    // client can find the firm by, and each road standing — the
    // firm's own website from 1996, its social presence from
    // 2010 — adds one client to the month's growth. Drift above
    // is untouched: a house that can be found fills faster, and
    // the rulings promise nothing about losing fewer.
    const growth = Math.min(
      capacity - pooled.clientCount,
      POOLED_MONTHLY_MOVEMENT_CLIENTS + discoveryRoadsStanding(state)
    );
    pooled = {
      ...pooled,
      clientCount: pooled.clientCount + growth,
      combinedFundsCents:
        pooled.combinedFundsCents + growth * POOLED_FUNDS_PER_CLIENT_CENTS,
    };
  }

  const bookMoved = clientsCopied || pooled !== book.pooled;
  return {
    book: bookMoved
      ? { ...book, keyClients: nextClients, pooled }
      : book,
    monthKey,
    driftedClients,
    pooledCountAfter: pooled.clientCount,
  };
}
