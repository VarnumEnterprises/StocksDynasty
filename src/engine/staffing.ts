import {
  ERA1_STAFF_CANDIDATES,
  STAFFING_BOARD_SIZE,
  staffCandidateById,
} from "../data/staffing";
import { formatMoney } from "./formatting";
import type {
  GameState,
  LedgerEntry,
  StaffBroker,
  StaffingState,
  WageClaim,
  WeekNotice,
} from "./types";

/**
 * The staffing engine (Step 7 — Staffing and Broker Pay;
 * Decisions 34, 37, 93, 105): the roster, the hiring, the
 * seating of the books, and the payroll settlement. The
 * population stands as data in src/data/staffing.ts — the
 * settled Era 1 candidate pool ported entire — and this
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
 * The pay rules across the century, as the research carries
 * them. Era 1 stands alone for now; a later era's form joins
 * the list when its era builds, on its own research — the
 * 1952 salary instance in the record (a customer's man at
 * $50 per week, a documented court finding) is Era 3's
 * anchor, and it does not stand here ahead of its era.
 */
export const BROKER_PAY_RULES: BrokerPayRule[] = [
  {
    inForceFrom: "1926-01-01",
    weeklySalaryCents: 1000,
    shareNumerator: 1,
    shareDenominator: 3,
    note: "The salary stands at the record's one Era 1 instance: a customer's man at 10 dollars per week (Irving M. Weiss's memoir of a midtown boutique house, early 1929 — an anecdote in the record and labeled as such). The share stands at one third of the commissions on the broker's own book, the documented floor of the band the record carries (the SEC Tully Committee report's 33 to 45 percent, April 10, 1995; a period official's \"a third to a half,\" Commissioner A. A. Sommer Jr., May 1975). The band's upper reaches belong to the recruiting market, and stand for the poaching build.",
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
      },
    ],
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
 * offered the same board, forever.
 */
export function staffingBoard(
  state: GameState,
  isoDate: string
): { id: string; name: string; note: string }[] {
  const month = isoDate.slice(0, 7);
  const seed = firmSeedFor(state);
  const onStaff = new Set(rosterOf(state).brokers.map((b) => b.id));
  const standing = ERA1_STAFF_CANDIDATES.filter((c) => !onStaff.has(c.id));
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
 * as already on staff. No broker is let go at any control in
 * this build: the record rules no departure terms for a hired
 * broker — what he would be owed, where his book would go —
 * and a dismissal mechanic waits for its own ruling, exactly
 * where the reference build left it.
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
  const staffing = rosterOf(state);
  if (staffBrokerFor(staffing, candidate.id)) {
    return {
      state,
      ok: false,
      message: `${candidate.name} already stands on the roster: a person is hired once.`,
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
          },
        ],
      },
      history: [entry, ...state.history],
      weekNotices: [notice, ...state.weekNotices],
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
    const salaryDue = broker.salaryOwedCents + rule.weeklySalaryCents;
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

  const nextStaffing: StaffingState = { brokers: nextBrokers };
  const totals = payrollOwingTotals(nextStaffing);
  const owingTotal = totals.salaryOwedCents + totals.shareOwedCents;

  let summary: string;
  if (staffing.brokers.length === 1 && totals.shareOwedCents === 0) {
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
