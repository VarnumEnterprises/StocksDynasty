import { techNodeById } from "../data/techTree";
import { formatDateMedium, formatMoney } from "./formatting";
import {
  capacityMonthKeyOf,
  firmSeedFor,
  variationHash,
} from "./staffing";
import { techHoldingFor } from "./techTree";
import type {
  BookkeepingState,
  EraFiguredStatement,
  GameState,
  LedgerEntry,
  PendingMisposting,
  WeekNotice,
} from "./types";

/**
 * The bookkeeping engine (the Bookkeeping Machines remedy —
 * Family 4 of the tech-remedy walk; Gregory's ruling,
 * Dec 29, 2026, on the audit TECH-BENEFIT-AUDIT-2026-12-29):
 * the Ledger's closing is figured work, and the five Burroughs
 * machines of the register are what figures it.
 *
 * The settlement the build reaches, in the ruling's own terms:
 *
 * - The five machines differ by the kind of work each figures,
 *   as their register descriptions say they differ — the Class
 *   8 the day totals, the client ledgers, and the cash; the
 *   Class 9 the accounts that run both ways; the Class 7 the
 *   house statements and the client bills; the Classes 20 to
 *   30 the ledgers, the statements, and the annual reports of
 *   the regulated office; the Class 10 the postwar office's
 *   day totals. The monthly closing is all of that figuring at
 *   once, so any machine of the family standing in the office
 *   figures the close: the register seats no bookkeeping
 *   machine after 1947 and retires none (every node's
 *   availableUntil stands null, and Decision 197 seats the
 *   five as parallel stablemates, none behind another), so the
 *   family's class stands across the century, and a closing is
 *   hand-figured only where no machine of the family stands.
 * - The era's figured annual statement is one machine's named
 *   work, and there the kinds divide: Era 1's statement is the
 *   house statement the Class 7 strikes; from Era 2 the
 *   statement is the annual report the Classes 20 to 30 exist
 *   to figure, the regulated office's own machine. The
 *   statement stands at the era close where that machine stood
 *   in the office — and the era's books foot.
 * - A hand-figured closing carries the exposure: figuring the
 *   month by hand can find an entry posted in error — a real
 *   journal entry of the month, its posted figure a
 *   transposition of the figure the cash settled on (the
 *   classic hand-figuring slip: two digits exchanged, the
 *   difference divisible by nine). The assistant's figuring is
 *   the catch — she finds it in the closing and states it
 *   plainly the week it lands (Decision 97: she prepares and
 *   flags; she does not fix). The entry stands as posted until
 *   the house posts the correction she prepared, from the
 *   Ledger. No cent of the firm's cash ever stands on the
 *   posted figure: the cash settled on the true figure in the
 *   week's own settlements, and the correction is a journal
 *   entry of zero cash, stated entire — never a silent money
 *   change. While an error stands, the office watches the
 *   books: no second error is found behind the first.
 * - The draw is seeded (Decision 89): the firm's own seed and
 *   the month keyed together, one closing in five (TUNING —
 *   the frequency is a design figure, named here and in the
 *   build report, and nowhere on a player's surface). The
 *   closing is idempotent by its month key, seated on the
 *   book as the capacity judgment's month is seated on the
 *   state: the first sight of a household seats its month
 *   silently, and a month already figured is never figured
 *   twice.
 */

/** The five bookkeeping machines, in the register's own order. */
export const BOOKKEEPING_NODE_IDS: string[] = [
  "burroughs-class-8",
  "burroughs-class-9",
  "burroughs-class-7",
  "burroughs-classes-20-30",
  "burroughs-class-10",
];

/** The machine whose named work is an era's figured annual statement: the Class 7's house statements in Era 1; the Classes 20 to 30's annual reports from Era 2, the regulated office onward. */
export function statementMachineIdForEra(era: number): string {
  return era <= 1 ? "burroughs-class-7" : "burroughs-classes-20-30";
}

/** The register name of an era's statement machine, as the surfaces print it. */
export function statementMachineNameForEra(era: number): string {
  const id = statementMachineIdForEra(era);
  return techNodeById(id)?.name ?? id;
}

/** Whether the firm holds the era's statement machine on a morning. */
export function statementMachineHeld(state: GameState, era: number): boolean {
  return techHoldingFor(state.techTree, statementMachineIdForEra(era)) !== null;
}

/** The bookkeeping machines the firm holds, in the register's order: the office's figuring strength, named on the Ledger. */
export function heldBookkeepingMachines(
  state: GameState
): { nodeId: string; name: string }[] {
  return BOOKKEEPING_NODE_IDS.filter(
    (id) => techHoldingFor(state.techTree, id) !== null
  ).map((id) => ({ nodeId: id, name: techNodeById(id)?.name ?? id }));
}

/** Whether a monthly closing on this state is figured by machine: any machine of the family standing in the office figures it. */
export function bookkeepingCovered(state: GameState): boolean {
  return BOOKKEEPING_NODE_IDS.some(
    (id) => techHoldingFor(state.techTree, id) !== null
  );
}

/** A fresh bookkeeping book, seated at a founding or at the save door: its month the morning's own, silently, so no firm is figured for a month behind itself. */
export function createEmptyBookkeepingState(currentDate: string): BookkeepingState {
  return {
    lastJudgedMonthKey: capacityMonthKeyOf(currentDate),
    pendingMisposting: null,
    closingsFigured: 0,
    slipsLanded: 0,
    slipsCorrected: 0,
    eraTally: null,
  };
}

/** The book as it stands on a state, seated fresh where a state predates it (the door seats it in earnest; this read never mutates). */
export function bookkeepingOf(state: GameState): BookkeepingState {
  return state.bookkeeping ?? createEmptyBookkeepingState(state.currentDate);
}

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
];

/** A month key in the office's prose: "January 1926". */
export function monthLabelOf(monthKey: string): string {
  const name = MONTH_NAMES[Number(monthKey.slice(5, 7)) - 1] ?? monthKey;
  return `${name} ${monthKey.slice(0, 4)}`;
}

/**
 * The hand-figuring slip's shape: two adjacent digits of the
 * figure exchanged, the bookkeeper's classic error — the
 * difference it makes is always divisible by nine. The pair
 * exchanged is dealt by the seeded hash of the seed text, and
 * the first exchange that changes the figure and keeps it a
 * figure stands; a figure no exchange can change (a single
 * digit, a run of one digit) slips not at all, and null stands
 * for the clean figuring.
 */
export function transposedFigure(cents: number, seedText: string): number | null {
  const magnitude = Math.abs(cents);
  const digits = String(magnitude);
  if (digits.length < 2) return null;
  const pairs = digits.length - 1;
  const dealt = variationHash(seedText);
  const start = Number(((dealt % BigInt(pairs)) + BigInt(pairs)) % BigInt(pairs));
  for (let k = 0; k < pairs; k += 1) {
    const i = (start + k) % pairs;
    const chars = digits.split("");
    const a = chars[i]!;
    chars[i] = chars[i + 1]!;
    chars[i + 1] = a;
    const value = Number(chars.join(""));
    if (value !== magnitude && value > 0) {
      return cents < 0 ? -value : value;
    }
  }
  return null;
}

/** TUNING (named in the build report, never on a surface): the seeded draw's sides — one hand-figured closing in this many finds an entry posted in error. */
const SLIP_DRAW_SIDES = 5n;

/** Whether the seeded draw finds a slip in a hand-figured closing of the month: the firm's seed and the month keyed together (Decision 89). */
function slipDrawFires(state: GameState, monthKey: string): boolean {
  const hash = variationHash(
    `${firmSeedFor(state)}|bookkeeping-close|${monthKey}`
  );
  return ((hash % SLIP_DRAW_SIDES) + SLIP_DRAW_SIDES) % SLIP_DRAW_SIDES === 0n;
}

/** The month's own journal entries a hand figuring could slip on: the month's real postings, money moved, the closing's own entries and the era's events apart. */
function eligibleEntriesForMonth(
  state: GameState,
  monthKey: string
): LedgerEntry[] {
  return state.history.filter(
    (entry) =>
      capacityMonthKeyOf(entry.date) === monthKey &&
      entry.cashDeltaCents !== 0 &&
      entry.category !== "event" &&
      entry.category !== "bookkeeping" &&
      !entry.id.startsWith("bookkeeping-")
  );
}

/** What one monthly closing did, for the step that wires it into the week's notices and the journal. */
export interface BookkeepingClosing {
  /** The bookkeeping book as the closing leaves it: its month advanced, its tally kept, the found error standing where one was found. The same book, untouched, where no month turned. */
  bookkeeping: BookkeepingState;
  /** The journal entry the closing lays, where an error was found; null on a clean figuring. */
  entry: LedgerEntry | null;
  /** The week's notice the closing speaks, in the same case; null where it says nothing. */
  notice: WeekNotice | null;
  /** The month the closing figured, or null where no month turned on this step. */
  judgedMonthKey: string | null;
}

/**
 * The monthly bookkeeping closing: figured once a month,
 * inside the weekly step's chain after the week's settlements
 * stand, on the first step whose morning turns the month. The
 * closing figures the month the book stands seated at — the
 * month just ended — and seats the new month. Idempotent by
 * its month key: the seated month is the closing's whole
 * clock, and the first sight of a household seats its month
 * silently, as the capacity judgment seats its own.
 *
 * `judgedMonthEra` is the era the figured month stood in,
 * read by the caller off the data (the closing carries no
 * pack in its hands); it is read only where a month turns.
 */
export function reconcileMonthlyBookkeeping(
  state: GameState,
  toDate: string,
  judgedMonthEra: number
): BookkeepingClosing {
  const monthKey = capacityMonthKeyOf(toDate);
  const standing = bookkeepingOf(state);
  const seated = standing.lastJudgedMonthKey;
  if (seated === null) {
    // The first sight of the household seats its month
    // silently: figured first at the turning of the next
    // month, on the book as it then stands.
    return {
      bookkeeping: { ...standing, lastJudgedMonthKey: monthKey },
      entry: null,
      notice: null,
      judgedMonthKey: null,
    };
  }
  if (seated === monthKey) {
    return {
      bookkeeping: standing,
      entry: null,
      notice: null,
      judgedMonthKey: null,
    };
  }

  const judgedMonth = seated;
  const tallyStanding = standing.eraTally;
  const tally =
    tallyStanding && tallyStanding.era === judgedMonthEra
      ? { ...tallyStanding }
      : { era: judgedMonthEra, monthsFigured: 0, slipsCorrected: 0 };
  tally.monthsFigured += 1;

  let bookkeeping: BookkeepingState = {
    ...standing,
    lastJudgedMonthKey: monthKey,
    closingsFigured: standing.closingsFigured + 1,
    eraTally: tally,
  };

  // A machine-figured closing finds no error: the machines
  // figure clean. And while an error stands uncorrected, the
  // office watches the books — no second error is found
  // behind the first.
  if (bookkeepingCovered(state) || standing.pendingMisposting !== null) {
    return { bookkeeping, entry: null, notice: null, judgedMonthKey: judgedMonth };
  }
  if (!slipDrawFires(state, judgedMonth)) {
    return { bookkeeping, entry: null, notice: null, judgedMonthKey: judgedMonth };
  }
  const eligible = eligibleEntriesForMonth(state, judgedMonth);
  if (eligible.length === 0) {
    return { bookkeeping, entry: null, notice: null, judgedMonthKey: judgedMonth };
  }
  const pickHash = variationHash(
    `${firmSeedFor(state)}|bookkeeping-entry|${judgedMonth}`
  );
  const pickIndex = Number(
    ((pickHash % BigInt(eligible.length)) + BigInt(eligible.length)) %
      BigInt(eligible.length)
  );
  const target = eligible[pickIndex]!;
  const posted = transposedFigure(
    target.cashDeltaCents,
    `${firmSeedFor(state)}|bookkeeping-figure|${judgedMonth}`
  );
  if (posted === null) {
    return { bookkeeping, entry: null, notice: null, judgedMonthKey: judgedMonth };
  }

  const pending: PendingMisposting = {
    entryId: target.id,
    entryDate: target.date,
    entrySummary: target.summary,
    postedCents: posted,
    trueCents: target.cashDeltaCents,
    monthKey: judgedMonth,
    era: judgedMonthEra,
    foundDate: toDate,
  };
  bookkeeping = {
    ...bookkeeping,
    pendingMisposting: pending,
    slipsLanded: standing.slipsLanded + 1,
  };
  const monthLabel = monthLabelOf(judgedMonth);
  const entry: LedgerEntry = {
    id: `bookkeeping-misposting-${judgedMonth}`,
    date: toDate,
    category: "bookkeeping",
    summary: `Books closing, ${monthLabel}: the assistant's figuring found an entry posted in error — the entry of ${formatDateMedium(target.date)} stands at ${formatMoney(posted)} where the figure is ${formatMoney(target.cashDeltaCents)}. It stands as posted until the house posts the correction prepared in the Ledger.`,
    cashDeltaCents: 0,
  };
  const notice: WeekNotice = {
    date: toDate,
    kind: "bookkeeping",
    text: `The books do not foot for ${monthLabel}. In figuring the month's close by hand, the assistant found an entry posted in error: the entry of ${formatDateMedium(target.date)} stands posted at ${formatMoney(posted)}, where the figure is ${formatMoney(target.cashDeltaCents)}. The correction stands prepared in the Ledger's Era Standing, and the entry stands as posted until the house posts it.`,
  };
  return { bookkeeping, entry, notice, judgedMonthKey: judgedMonth };
}

/**
 * The house posts the correction the assistant prepared
 * (Decision 97: she prepares and flags; the posting is the
 * house's own act, taken from the Ledger). The correction is
 * a journal entry of zero cash, stated entire: the cash
 * settled on the true figure in the week's own settlements
 * and never stood on the posted one, so no cent moves — the
 * books foot again because the journal now reads as the cash
 * always stood. With no error standing, the posting refuses
 * in plain words and nothing moves.
 */
export function postBookkeepingCorrection(state: GameState): {
  ok: boolean;
  state: GameState;
  message: string;
} {
  const standing = bookkeepingOf(state);
  const pending = standing.pendingMisposting;
  if (pending === null) {
    return {
      ok: false,
      state,
      message: "No entry stands posted in error: the books foot as they stand.",
    };
  }
  const entry: LedgerEntry = {
    id: `bookkeeping-correction-${pending.monthKey}`,
    date: state.currentDate,
    category: "bookkeeping",
    summary: `Correction posted: the entry of ${formatDateMedium(pending.entryDate)} stands corrected from ${formatMoney(pending.postedCents)} to ${formatMoney(pending.trueCents)} — the error the assistant's figuring found in the ${monthLabelOf(pending.monthKey)} closing. The books foot again.`,
    cashDeltaCents: 0,
  };
  const tallyStanding = standing.eraTally;
  const tally =
    tallyStanding && tallyStanding.era === pending.era
      ? { ...tallyStanding, slipsCorrected: tallyStanding.slipsCorrected + 1 }
      : tallyStanding;
  const next: GameState = {
    ...state,
    bookkeeping: {
      ...standing,
      pendingMisposting: null,
      slipsCorrected: standing.slipsCorrected + 1,
      eraTally: tally,
    },
    history: [entry, ...state.history],
  };
  return {
    ok: true,
    state: next,
    message: `The correction stands posted: the entry of ${formatDateMedium(pending.entryDate)} now reads ${formatMoney(pending.trueCents)}, as the cash always stood. The books foot again.`,
  };
}

/**
 * The era's figured annual statement, read at the era's close
 * from the bookkeeping book as the close leaves it: standing
 * where the era's statement machine stood in the office and
 * the era's books foot; withheld where the machine stood but
 * an entry of the era's own months stands posted in error,
 * uncorrected; hand-figured — no statement — where the
 * machine never stood, carrying the standing error's own
 * fields beside the standing where an error of the era's own
 * months also stands uncorrected. An error of another era's
 * months, still standing, is that era's, not this one's.
 */
export function figuredStatementForClose(
  state: GameState,
  era: number
): EraFiguredStatement {
  const machineId = statementMachineIdForEra(era);
  const machineName = statementMachineNameForEra(era);
  const book = state.bookkeeping ?? null;
  const tally =
    book && book.eraTally && book.eraTally.era === era ? book.eraTally : null;
  const monthsFigured = tally ? tally.monthsFigured : null;
  const slipsCorrected = tally ? tally.slipsCorrected : null;
  if (!statementMachineHeld(state, era)) {
    // Hand-figured carries both facts where both stand: an era
    // that lacked the machine and closed with an uncorrected
    // error of its own months is reported hand-figured AND
    // names the standing error, on the record's own fields.
    const pendingNoMachine = book?.pendingMisposting ?? null;
    const eraError =
      pendingNoMachine !== null && pendingNoMachine.era === era
        ? pendingNoMachine
        : null;
    return {
      standing: "hand-figured",
      machineId,
      machineName,
      monthsFigured,
      slipsCorrected,
      withheldEntrySummary: eraError ? eraError.entrySummary : null,
      withheldMonthKey: eraError ? eraError.monthKey : null,
    };
  }
  const pending = book?.pendingMisposting ?? null;
  if (pending !== null && pending.era === era) {
    return {
      standing: "withheld",
      machineId,
      machineName,
      monthsFigured,
      slipsCorrected,
      withheldEntrySummary: pending.entrySummary,
      withheldMonthKey: pending.monthKey,
    };
  }
  return {
    standing: "stands",
    machineId,
    machineName,
    monthsFigured,
    slipsCorrected,
    withheldEntrySummary: null,
    withheldMonthKey: null,
  };
}
