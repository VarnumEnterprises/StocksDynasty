import { getRosterRecordById } from "./clientBook";
import { formatMoney } from "./formatting";
import { firmSeedFor, variationHash } from "./staffing";
import { techHoldingFor } from "./techTree";
import type {
  ClientBookState,
  ClientTemperament,
  ConductDriver,
  EraClientRosterFile,
  GameState,
  LedgerEntry,
  LoadedEraData,
  WeekNotice,
} from "./types";

/**
 * The standing guard at work (Family 11 of the tech-remedy
 * walk — Gregory's ruling, Dec 29, 2026): the Cybersecurity
 * node's benefit, built entire. The node's own description
 * is honest — "the work whose entire product is that nothing
 * happens" — and until this build the game held no event for
 * it to prevent, so the guard's nothing was indistinguishable
 * from the nothing that happens without it. The ruling gives
 * the era its attempts.
 *
 * The shape, as built. From Era 8 — the node's own era, the
 * morning its register line opens — the era's attempts arrive
 * in play on the weekly step: a fraudulent wire instruction
 * that is not the client's own, and an intrusion attempted at
 * the firm's connection. Which weeks carry an attempt, which
 * kind arrives, and whether an unguarded attempt lands are
 * all dealt by the variation hash of the firm's seed and the
 * morning (Decision 89's seeded variation, no runtime
 * intelligence), so the same state stepped twice meets the
 * same week twice, and a save restored mid-run replays the
 * run entire. The step is idempotent by its morning, as the
 * brokers' work is by theirs: a morning already read is never
 * read again.
 *
 * With the guard standing (the cybersecurity holding on the
 * firm's tree), each attempt is stopped and reported in the
 * week's notices — the nothing-happening made visible as a
 * stopped something. No money moves and no standing moves.
 *
 * Without it, an attempt that lands falls on the FIRM alone:
 * its own cash, by the kind's standing figure below, capped
 * at the cash the firm holds so the loss never drives the
 * firm's cash below nothing; and its own standing — every
 * open key client's regard takes the conduct law's tempered
 * neglect (Decision 94, handed in by the caller as the
 * capacity judgment takes it), with the line standing in the
 * account's own history. An attempt that does not land is
 * never noticed at all: nobody in the house knew it came.
 *
 * CLIENT MONEY STANDS UNTOUCHED THROUGHOUT (Decision 98):
 * no client's cash, holdings, or instrument standing is read
 * for the loss or moved by it, with the guard or without it.
 * The only client field the step writes is the regard the
 * conduct law governs — the firm's standing with its clients,
 * which is the firm's to lose.
 *
 * The gap named plainly: the packs' news decks carry no
 * security-attempt items, so the attempts ride this weekly
 * reconciliation — the standing pattern the capacity judgment
 * and the brokers' work already ride — rather than the paper.
 * No calendar is invented: attempts may arrive on any week
 * the seeded dealing chooses inside Era 8's and Era 9's
 * standing spans, and on no week before.
 */

/* ==================== THE TUNING ==================== */

/**
 * The weeks in which an attempt arrives (TUNING): one week
 * in ten, dealt by the seed — steady enough that a guardless
 * firm meets the era's weather, sparse enough that a guarded
 * firm's notices are not a drumbeat.
 */
export const SECURITY_ATTEMPT_WEEK_DIVISOR = 10;

/**
 * The firm's own money a landed fraudulent wire instruction
 * takes before the fraud is caught (TUNING): $2,500.
 */
export const SECURITY_WIRE_LOSS_CENTS = 250_000;

/**
 * The firm's own money a landed intrusion costs to put
 * right (TUNING): $1,500.
 */
export const SECURITY_INTRUSION_LOSS_CENTS = 150_000;

/** The line a landed attempt leaves in a client's own history. */
export const SECURITY_STANDING_LINE =
  "Word of the firm's security failure reached this client, and the standing felt it.";

export type SecurityAttemptKind = "wireInstruction" | "intrusion";

export interface SecurityGuardDoors {
  applyConduct: (
    standing: number,
    driver: ConductDriver,
    temperament: ClientTemperament
  ) => number;
}

export interface SecurityGuardStep {
  cashCents: number;
  clientBook: ClientBookState;
  notices: WeekNotice[];
  firmEntries: LedgerEntry[];
  lastSecurityAttemptDate: string | null;
  /** The attempt the week dealt, or null where it dealt none. */
  attemptKind: SecurityAttemptKind | null;
  /** True where the attempt was stopped by the standing guard. */
  stopped: boolean;
  /** True where an unguarded attempt landed on the firm. */
  landed: boolean;
  /** The firm's own cents the landed attempt took (0 otherwise). */
  lossCents: number;
}

/** The non-negative reading of a variation hash modulo a divisor. */
function dealtReading(seed: string, salt: string, date: string, divisor: bigint): bigint {
  const hash = variationHash(`${seed}|${salt}|${date}`);
  return ((hash % divisor) + divisor) % divisor;
}

/**
 * The weekly standing-guard reconciliation: reads the week's
 * morning for an attempt, and settles it against the guard
 * the firm holds. The facts it reads — the firm's cash, its
 * Client Book, its technology tree, its seed — are handed in
 * on the state the chain has standing at this point of the
 * step, in the pattern the brokers' work takes.
 */
export function reconcileSecurityGuard(
  data: LoadedEraData,
  state: GameState,
  roster: EraClientRosterFile,
  toDate: string,
  doors: SecurityGuardDoors
): SecurityGuardStep {
  const seated = state.lastSecurityAttemptDate ?? null;
  const untouched: SecurityGuardStep = {
    cashCents: state.cashCents,
    clientBook: state.clientBook,
    notices: [],
    firmEntries: [],
    lastSecurityAttemptDate: seated,
    attemptKind: null,
    stopped: false,
    landed: false,
    lossCents: 0,
  };
  // A morning already read is never read again.
  if (seated === toDate) return untouched;

  const marked: SecurityGuardStep = {
    ...untouched,
    lastSecurityAttemptDate: toDate,
  };

  // The attempts belong to the node's own era and after:
  // the era segment standing on the morning must be Era 8
  // or Era 9. Before that, the week is read and marked, and
  // nothing arrives.
  const segment =
    data.eraSegments.find((s) => toDate >= s.firstDate && toDate <= s.lastDate) ??
    null;
  if (!segment || segment.era < 8) return marked;

  const seed = firmSeedFor(state);
  const divisor = BigInt(SECURITY_ATTEMPT_WEEK_DIVISOR);
  if (dealtReading(seed, "security-attempt", toDate, divisor) !== 0n) {
    return marked;
  }
  const attemptKind: SecurityAttemptKind =
    dealtReading(seed, "security-kind", toDate, 2n) === 0n
      ? "wireInstruction"
      : "intrusion";

  // With the guard standing, the attempt is stopped and the
  // week's notices carry the stop: the guard's whole product,
  // made visible. Nothing else moves.
  const guardHeld = techHoldingFor(state.techTree, "cybersecurity") !== null;
  if (guardHeld) {
    return {
      ...marked,
      attemptKind,
      stopped: true,
      notices: [
        {
          date: toDate,
          kind: "event",
          text:
            attemptKind === "wireInstruction"
              ? "Stopped at the Wire — A wire instruction arrived this week in a client's name that was not the client's own. The standing guard caught it before a cent moved, and no money — the firm's or any client's — was touched."
              : "Stopped at the Door — An intrusion was attempted at the firm's connection this week. The standing guard turned it away, and nothing was taken.",
        },
      ],
    };
  }

  // Without the guard, the dealing decides whether the
  // attempt lands. One that does not land is never noticed:
  // nobody in the house knew it came.
  if (dealtReading(seed, "security-lands", toDate, 2n) !== 0n) {
    return { ...marked, attemptKind };
  }

  // A landed attempt falls on the firm alone: its own cash,
  // capped at the cash it holds, and its own standing — every
  // open key client's regard under the conduct law. No
  // client's money is read or moved (Decision 98).
  const figureCents =
    attemptKind === "wireInstruction"
      ? SECURITY_WIRE_LOSS_CENTS
      : SECURITY_INTRUSION_LOSS_CENTS;
  const lossCents = Math.max(0, Math.min(figureCents, state.cashCents));
  const nextCash = state.cashCents - lossCents;

  let nextBook = state.clientBook;
  const nextClients = state.clientBook.keyClients.map((account) => {
    if (account.closedDate !== null) return account;
    const record = getRosterRecordById(roster, account.id);
    const temperament: ClientTemperament = record?.patience ?? "measured";
    return {
      ...account,
      standing: doors.applyConduct(account.standing, "neglect", temperament),
      history: [
        {
          id: `cb-security-${account.id}-${toDate}`,
          date: toDate,
          category: "client" as const,
          summary: SECURITY_STANDING_LINE,
          cashDeltaCents: 0,
        },
        ...account.history,
      ],
    };
  });
  if (
    nextClients.some(
      (account, index) => account !== state.clientBook.keyClients[index]
    )
  ) {
    nextBook = { ...state.clientBook, keyClients: nextClients };
  }

  const amount = formatMoney(lossCents);
  return {
    ...marked,
    clientBook: nextBook,
    cashCents: nextCash,
    attemptKind,
    landed: true,
    lossCents,
    firmEntries: [
      {
        id: `security-loss-${toDate}`,
        date: toDate,
        category: "event",
        summary:
          attemptKind === "wireInstruction"
            ? "A fraudulent wire instruction honoured — the firm's own money lost to the fraud."
            : "An intrusion at the connection — the firm's own money spent putting it right.",
        cashDeltaCents: -lossCents,
      },
    ],
    notices: [
      {
        date: toDate,
        kind: "event",
        text:
          attemptKind === "wireInstruction"
            ? `A Fraudulent Wire — A wire instruction in a client's name, not the client's own, was honoured this week before the fraud was caught: ${amount} of the firm's own money went out. No client's money was touched — the loss is the firm's alone, and word of it has cost the house standing with its clients.`
            : `A Breach at the Connection — An intrusion reached the firm's systems this week, and putting it right cost the firm ${amount} of its own money. No client's money was touched — the loss is the firm's alone, and word of it has cost the house standing with its clients.`,
      },
    ],
  };
}
