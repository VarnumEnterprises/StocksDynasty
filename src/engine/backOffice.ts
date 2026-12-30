import { techNodeById } from "../data/techTree";
import { formatMoney } from "./formatting";
import { firmSeedFor, variationHash } from "./staffing";
import { techHoldingFor } from "./techTree";
import type {
  BackOfficeState,
  GameState,
  LedgerEntry,
  WeekNotice,
} from "./types";

/**
 * The Back Office (Tech Remedy Family 10 — Gregory's rulings,
 * Dec 29, 2026, on the tech principle he settled the same day:
 * buying new tech should enable new features or benefits in
 * the game and not just be a cost). Two rulings build here.
 *
 * 1. Processing capacity — one shape, three forms. Settlements
 * are work, and the work has a volume. In the strained weeks
 * the record names — the paperwork crisis of 1968–70, which
 * the Firm's Own Computer's own register description invokes,
 * and the panic windows the market mood already reads from
 * the packs' own record — a house meets the work with the
 * back office it holds: its own machine (the Firm's Own
 * Computer, a purchase from 1930), the bureau's service (the
 * Back Office Processing Service, a lease from 1988), or the
 * cloud's capacity (The Cloud, a subscription from 2012),
 * each in its era and on its register terms — capital against
 * rent against subscription over the same capability. A house
 * holding none of them in a strained week watches the week's
 * firm settlements stand over in the backlog: the money is
 * struck on the book by the standing settlement door (the
 * weekly step's own corporate-action settlements on the firm
 * book), stated plainly in the week's notices, and lands in
 * the house cash the first week the office can clear it — an
 * unstrained week, or any week with capacity held. No parallel
 * settlement economy stands here: the backlog holds only what
 * the standing door struck, and releases it whole. Client
 * money never stands in the backlog and is never delayed by
 * it (Decision 98): the Client Book's settlements are the
 * clients' own and run on their own road, exactly as before.
 *
 * 2. The records archive and the examinations. Examinations
 * enter the game: the Commission's and the Exchange's records
 * examinations of the regulated eras read the firm's books on
 * a seeded calendar standing in the archive's own era (the
 * WORM node stands in the register from April 14, 1997 — an
 * examination cannot read an archive that cannot yet be held,
 * so the calendar opens in 1999). With WORM Storage and the
 * Email Archive held on the examination morning, the firm's
 * records stand as kept and the examination closes clean.
 * Without it, the examination finds the paper road's gaps:
 * findings stated plainly in the week's notices and a fine,
 * paid from the house cash as it stands and carried as owing
 * where the cash cannot cover it — firm money only, never
 * client money (Decision 98). The node's standing gate in the
 * tree (Electronic Mail and the Social Media Presence behind
 * it) stands as the tree has it, untouched.
 *
 * TUNING (named here and in the build report, never on a
 * player surface): the examination fine stands at $2,500.00.
 * No fine figure stands in the game's record for a records
 * examination; the sum is this build's judgment, set as one
 * month's rent on a substantial back office — a finding that
 * costs, not a judgment that closes.
 */

/** The paperwork crisis's first morning: the crisis the computer's own description names, 1968–70. */
export const PAPERWORK_CRISIS_FIRST_DATE = "1968-01-01";
/** The paperwork crisis's last morning. */
export const PAPERWORK_CRISIS_LAST_DATE = "1970-12-31";

/**
 * The panic windows the market mood already reads from the
 * record (getMarketMood's own windows, beside the crash period
 * it names): the October break of 1987, the deepening
 * financial crisis of October 2008, and the pandemic crash of
 * March 2020. Settlement strain stands in these weeks as in
 * the crisis years: the volume is the record's own.
 */
const PANIC_WINDOWS: ReadonlyArray<readonly [string, string]> = [
  ["1929-10-26", "1929-11-30"],
  ["1987-10-17", "1987-10-31"],
  ["2008-10-04", "2008-10-25"],
  ["2020-03-07", "2020-03-28"],
];

/** Whether a morning stands inside the paperwork crisis of 1968–70. */
export function isPaperworkCrisisDate(isoDate: string): boolean {
  return (
    isoDate >= PAPERWORK_CRISIS_FIRST_DATE &&
    isoDate <= PAPERWORK_CRISIS_LAST_DATE
  );
}

/**
 * Whether the week's settlements stand strained: the paperwork
 * crisis, or one of the record's panic windows. Outside these
 * weeks the back office's work is the week's ordinary work and
 * every house clears it by hand, exactly as the game has
 * always settled.
 */
export function isStrainedSettlementWeek(isoDate: string): boolean {
  if (isPaperworkCrisisDate(isoDate)) return true;
  return PANIC_WINDOWS.some(([from, to]) => isoDate >= from && isoDate <= to);
}

/** The three forms of the one capability, in the register's own ids. */
export const PROCESSING_CAPACITY_NODE_IDS = [
  "firm-computer",
  "back-office-processing",
  "cloud",
] as const;

/**
 * Whether the firm holds processing capacity on a morning: any
 * one of the shape's three forms, each standing on its own
 * register terms (the computer a standing purchase, the
 * service and the cloud standing leases in the fixture book —
 * a lease the settlements have cut off stands held no longer,
 * and reads so here).
 */
export function processingCapacityHeld(state: GameState): boolean {
  return PROCESSING_CAPACITY_NODE_IDS.some(
    (id) => techHoldingFor(state.techTree, id) !== null
  );
}

/**
 * The first morning any processing capacity stands in the
 * register to be held at all: the Firm's Own Computer's own
 * register morning (1930-01-01 in src/data/techTree.ts, the
 * earliest of the shape's three forms). Before that morning
 * no firm could hold a machine, a bureau, or rented capacity
 * for the plain reason that none yet exists — and the
 * backlog's notice in such a week must say so, rather than
 * fault the firm for holding none (Bug Sweep 2, Item 29:
 * 1929 stands in the strained set entire, and its notice
 * stands honest about the remedy's absence).
 */
export const FIRST_PROCESSING_CAPACITY_DATE: string =
  PROCESSING_CAPACITY_NODE_IDS.map(
    (id) => techNodeById(id)?.availableFrom ?? "9999-12-31"
  ).sort()[0] ?? "9999-12-31";

/** The records archive's register id: the tree's records gate. */
export const WORM_ARCHIVE_NODE_ID = "worm-email-archive";

/** Whether the firm holds the records archive on a morning. */
export function wormArchiveHeld(state: GameState): boolean {
  return techHoldingFor(state.techTree, WORM_ARCHIVE_NODE_ID) !== null;
}

/** An empty Back Office book, as the founding seats it and the save door seats it for a save written before the book stood. */
export function createEmptyBackOfficeState(): BackOfficeState {
  return {
    pendingSettlementCents: 0,
    pendingDividendsCents: 0,
    pendingRealizedCents: 0,
    pendingSettlementSince: null,
    backlogWeeks: 0,
    lastExaminationYear: null,
    examinationsStood: 0,
    examinationsClean: 0,
    examinationFineOwedCents: 0,
  };
}

/** The examination calendar's first year before its seeded offset: the archive stands from April 1997, and the calendar opens in 1999. */
export const EXAMINATION_BASE_YEAR = 1999;
/** The years between examinations: the examiners return on a four-year road. */
export const EXAMINATION_INTERVAL_YEARS = 4;
/** TUNING: the fine a records examination's findings carry, in cents ($2,500.00). Named in the build report; no figure stands in the record. */
export const EXAMINATION_FINE_CENTS = 250_000;

/**
 * The examination years standing for one firm, dealt by the
 * variation hash of the firm's seed (Decision 89's seeded
 * variation): the first examination stands in 1999, 2000, or
 * 2001 by the firm's own deal, and the examiners return every
 * four years from there. The same firm is examined in the same
 * years on every device and in every run.
 */
export function examinationYearsFor(seed: string): number[] {
  const offset = Number(
    ((variationHash(`${seed}|back-office-examination`) % 3n) + 3n) % 3n
  );
  const years: number[] = [];
  for (
    let year = EXAMINATION_BASE_YEAR + offset;
    year <= 2026;
    year += EXAMINATION_INTERVAL_YEARS
  ) {
    years.push(year);
  }
  return years;
}

/** The greatest examination year for a firm standing strictly before a year, or null where none stands behind it. */
export function lastExaminationYearBefore(
  seed: string,
  year: number
): number | null {
  let found: number | null = null;
  for (const candidate of examinationYearsFor(seed)) {
    if (candidate < year) found = candidate;
  }
  return found;
}

/**
 * The Back Office book as the save door seats it for a save
 * written before the book stood: the book entire and empty,
 * its examination clock seated at the last examination year
 * behind the save's own morning, so no firm is examined for a
 * year behind itself. A save already carrying the book passes
 * untouched.
 */
export function seatBackOfficeAtDoor(state: GameState): BackOfficeState {
  if (state.backOffice) return state.backOffice;
  const seed = firmSeedFor(state);
  const currentYear = Number(state.currentDate.slice(0, 4)) || 1926;
  return {
    ...createEmptyBackOfficeState(),
    lastExaminationYear: lastExaminationYearBefore(seed, currentYear),
  };
}

export interface BacklogReconciliation {
  book: BackOfficeState;
  /** The cents to add to the house cash at the weekly step: the week's struck settlements come off, the standing-over settlements land, and the two never both stand in one week. */
  cashAdjustmentCents: number;
  /** The dividends-counter adjustment riding with the cash. */
  dividendsAdjustmentCents: number;
  /** The realized-gains adjustment riding with the cash. */
  realizedAdjustmentCents: number;
  /** Whether the week's struck settlements stood over: the caller's own notices for them do not run — the backlog's notice states the week's settlements plain. */
  deferred: boolean;
  entries: LedgerEntry[];
  notices: WeekNotice[];
}

/**
 * The backlog's weekly reconciliation, read around the weekly
 * step's firm settlements (step 3 of advanceOneWeek — the
 * standing settlement door). The caller strikes the week's
 * settlements entire and hands their cash, dividends, and
 * realized parts here:
 *
 * - In a strained week with no capacity held, the week's
 *   struck settlements stand over: the cash adjustment takes
 *   them back out of the cash, the book carries them, and the
 *   week's notices state the fail plainly. A backlog already
 *   standing stands over with them — it does not land in a
 *   week the office cannot clear the new work, let alone the
 *   old.
 * - In any other week, a standing backlog lands whole: the
 *   cash and its counters take the standing-over settlements,
 *   with the landing on the record.
 * - In a quiet week with an empty backlog, nothing moves.
 */
export function reconcileBacklogWeek(args: {
  book: BackOfficeState;
  state: GameState;
  toDate: string;
  weekCashDeltaCents: number;
  weekDividendsCents: number;
  weekRealizedCents: number;
}): BacklogReconciliation {
  const { toDate } = args;
  const book: BackOfficeState = { ...args.book };
  const entries: LedgerEntry[] = [];
  const notices: WeekNotice[] = [];
  let cashAdjustmentCents = 0;
  let dividendsAdjustmentCents = 0;
  let realizedAdjustmentCents = 0;

  const strained = isStrainedSettlementWeek(toDate);
  const capacity = processingCapacityHeld(args.state);

  if (strained && !capacity) {
    if (args.weekCashDeltaCents !== 0) {
      cashAdjustmentCents = -args.weekCashDeltaCents;
      dividendsAdjustmentCents = -args.weekDividendsCents;
      realizedAdjustmentCents = -args.weekRealizedCents;
      book.pendingSettlementCents += args.weekCashDeltaCents;
      book.pendingDividendsCents += args.weekDividendsCents;
      book.pendingRealizedCents += args.weekRealizedCents;
      if (book.pendingSettlementSince === null) {
        book.pendingSettlementSince = toDate;
      }
    }
    if (book.pendingSettlementCents !== 0) {
      book.backlogWeeks += 1;
      const crisis = isPaperworkCrisisDate(toDate);
      // Item 29: in a strained week before the first capacity
      // morning, the want is not the firm's — no capacity yet
      // exists that any firm could hold — and the notice says
      // that plainly. In later strained weeks the standing
      // wording stands: the capacity exists, and the firm
      // holds none of it.
      const capacitySentence =
        toDate < FIRST_PROCESSING_CAPACITY_DATE
          ? `No machine, no bureau, and no rented capacity yet exists that a firm could hold to clear a week like this one.`
          : `The firm holds no machine, no bureau, and no rented capacity to clear a week like this one with.`;
      const text = crisis
        ? `The paperwork crisis stands over the back office: the week's settlements are struck on the book, and ${formatMoney(book.pendingSettlementCents)} stands over in the backlog, the money not landed. The Street's paper is more than a hand office can clear — ${capacitySentence.charAt(0).toLowerCase()}${capacitySentence.slice(1)}`
        : `The week's volume stands over the back office: the settlements are struck on the book, and ${formatMoney(book.pendingSettlementCents)} stands over in the backlog, the money not landed. ${capacitySentence}`;
      notices.push({ date: toDate, kind: "event", text });
      entries.push({
        id: `backlog-${toDate}`,
        date: toDate,
        category: "event",
        summary: text,
        cashDeltaCents: cashAdjustmentCents,
      });
    }
    return {
      book,
      cashAdjustmentCents,
      dividendsAdjustmentCents,
      realizedAdjustmentCents,
      deferred: args.weekCashDeltaCents !== 0,
      entries,
      notices,
    };
  }

  if (book.pendingSettlementCents !== 0) {
    cashAdjustmentCents = book.pendingSettlementCents;
    dividendsAdjustmentCents = book.pendingDividendsCents;
    realizedAdjustmentCents = book.pendingRealizedCents;
    const landedCents = book.pendingSettlementCents;
    const since = book.pendingSettlementSince;
    book.pendingSettlementCents = 0;
    book.pendingDividendsCents = 0;
    book.pendingRealizedCents = 0;
    book.pendingSettlementSince = null;
    const text = `The back office has caught up: the settlements standing over in the backlog${since ? ` since ${since}` : ""}, ${formatMoney(landedCents)}, land in the house cash this morning.`;
    notices.push({ date: toDate, kind: "event", text });
    entries.push({
      id: `backlog-release-${toDate}`,
      date: toDate,
      category: "event",
      summary: text,
      cashDeltaCents: cashAdjustmentCents,
    });
  }

  return {
    book,
    cashAdjustmentCents,
    dividendsAdjustmentCents,
    realizedAdjustmentCents,
    deferred: false,
    entries,
    notices,
  };
}

export interface ExaminationReconciliation {
  book: BackOfficeState;
  cashCents: number;
  entries: LedgerEntry[];
  notices: WeekNotice[];
}

/**
 * The examinations' weekly reconciliation: a standing fine is
 * paid down first from the house cash as it stands, and then
 * the examination calendar is read — where this week's step
 * crosses the first morning of an examination year the firm
 * has not stood, the examiners read the books on the week's
 * own morning. With the archive held, the examination closes
 * clean. Without it, the findings land: a fine assessed on
 * the firm (paid at once from the cash as it stands; what the
 * cash cannot cover stands owing on this book and is paid
 * down at the later weekly settlements). Firm money only,
 * throughout (Decision 98).
 */
export function reconcileExaminationWeek(args: {
  book: BackOfficeState;
  state: GameState;
  fromDate: string;
  toDate: string;
  cashCents: number;
}): ExaminationReconciliation {
  const { fromDate, toDate } = args;
  const book: BackOfficeState = { ...args.book };
  const entries: LedgerEntry[] = [];
  const notices: WeekNotice[] = [];
  let cashCents = args.cashCents;

  if (book.examinationFineOwedCents > 0 && cashCents > 0) {
    const paidCents = Math.min(book.examinationFineOwedCents, cashCents);
    cashCents -= paidCents;
    book.examinationFineOwedCents -= paidCents;
    const text =
      book.examinationFineOwedCents > 0
        ? `The firm pays ${formatMoney(paidCents)} toward the examination fine standing against it; ${formatMoney(book.examinationFineOwedCents)} stands owing.`
        : `The firm pays ${formatMoney(paidCents)} and clears the examination fine standing against it.`;
    notices.push({ date: toDate, kind: "event", text });
    entries.push({
      id: `examination-fine-payment-${toDate}`,
      date: toDate,
      category: "event",
      summary: text,
      cashDeltaCents: -paidCents,
    });
  }

  const seed = firmSeedFor(args.state);
  const lastStood = book.lastExaminationYear ?? null;
  const dueYear = examinationYearsFor(seed).find(
    (year) =>
      (lastStood === null || year > lastStood) &&
      fromDate < `${year}-01-01` &&
      toDate >= `${year}-01-01`
  );
  if (dueYear !== undefined) {
    book.lastExaminationYear = dueYear;
    book.examinationsStood += 1;
    if (wormArchiveHeld(args.state)) {
      book.examinationsClean += 1;
      const text = `The Commission's examiners have read the firm's books and records for ${dueYear}. The archive stands as kept — every record the examiners called for stood in its place — and the examination closes with no findings.`;
      notices.push({ date: toDate, kind: "event", text });
      entries.push({
        id: `examination-${dueYear}-${toDate}`,
        date: toDate,
        category: "event",
        summary: text,
        cashDeltaCents: 0,
      });
    } else {
      const paidCents = Math.min(EXAMINATION_FINE_CENTS, Math.max(cashCents, 0));
      cashCents -= paidCents;
      const owingCents = EXAMINATION_FINE_CENTS - paidCents;
      book.examinationFineOwedCents += owingCents;
      const text =
        owingCents > 0
          ? `The Commission's examiners have read the firm's books and records for ${dueYear}, and the paper road has gaps: records the examiners called for could not be produced as kept. The firm stands fined ${formatMoney(EXAMINATION_FINE_CENTS)}; ${formatMoney(paidCents)} is paid from the house cash, and ${formatMoney(owingCents)} stands owing.`
          : `The Commission's examiners have read the firm's books and records for ${dueYear}, and the paper road has gaps: records the examiners called for could not be produced as kept. The firm stands fined ${formatMoney(EXAMINATION_FINE_CENTS)}, paid from the house cash.`;
      notices.push({ date: toDate, kind: "event", text });
      entries.push({
        id: `examination-${dueYear}-${toDate}`,
        date: toDate,
        category: "event",
        summary: text,
        cashDeltaCents: -paidCents,
      });
    }
  }

  return { book, cashCents, entries, notices };
}
