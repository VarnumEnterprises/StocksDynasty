import { getRosterRecordById } from "./clientBook";
import { formatMoney } from "./formatting";
import {
  brokerIdOfAccount,
  brokerWorksFirmBook,
  firmSeedFor,
  recordBrokerWork,
  rosterOf,
  skillLevelOf,
  variationHash,
} from "./staffing";
import { brokerHearsCalls, heardCallNames } from "./telephones";
import type {
  ClientBookState,
  GameState,
  HoldingPosition,
  LedgerEntry,
  LoadedEraData,
  PriceUnit,
  StaffBroker,
  StaffingState,
  WeekNotice,
} from "./types";

/**
 * The brokers' own work (Decision 262 — Gregory's ruling,
 * Dec 29, 2026): the weekly step at which every hired broker
 * works the books seated with the broker, and — where the
 * player has assigned the broker to it — the firm book
 * beside them.
 *
 * The ruling's shape, as built. A broker's hand falls on the
 * client accounts standing in the broker's book: open
 * accounts, under the postures the trade door itself
 * governs — a mandate account is never worked, its signed
 * slips remaining the player's to answer as they always
 * have, and an account with a slip standing unanswered is
 * left to the player's hand that week as well. The firm book
 * is worked only by a broker the player has assigned to it,
 * under the assignment's own flag; an unassigned broker's
 * hand never falls there, and the head broker never works
 * autonomously at all — the head broker's hand is the
 * player's, which is the game's founding shape and stands
 * untouched. The pooled book is not worked: it carries no
 * holdings for a hand to work, and Decision 34's commission
 * income from it stands unbuilt by this ruling's own terms.
 * The circle's accounts are not worked either: the circle
 * keeps its own counsel machinery, and the ruling speaks of
 * the client book and the firm book.
 *
 * Every order runs through the same doors the player's hand
 * uses — the client trade door and the firm trade door the
 * step is handed, in this build's standing pattern for a
 * reconciliation that reads across the books — so era
 * gating, the price display law, the commission computation,
 * the conduct law, and the Decision 98 wall all read exactly
 * as they read for the player. There is no parallel economy:
 * a commission on a broker's trade is the commission on the
 * player's, to the cent, and it accrues to the serving
 * broker through the door's own accrual, to be shared at
 * the payroll under Decision 93 as any commission is.
 *
 * The judgment is Decision 89's: seeded variation, no
 * runtime intelligence. Every choice the step makes is dealt
 * by the variation hash of the firm's seed, the morning, and
 * the names in question, so the same state stepped twice
 * works the same week twice — and a save restored mid-run
 * replays the run entire. The step is idempotent by its
 * morning, as the capacity judgment is by its month: a
 * morning already worked is never worked again.
 */

/* ==================== THE TUNING ==================== */

/**
 * The orders one broker works on the client book in one
 * week (TUNING): a few, steadily — the cadence Gregory's
 * draft terms approved. Sells of soured holdings and one
 * buy to an account share the budget; the firm book's
 * budget stands apart below.
 */
export const BROKER_CLIENT_ORDERS_PER_WEEK = 2;

/**
 * The orders one broker works on the client book in one
 * week, at the broker's own seasoning (Gregory's directive,
 * Dec 29, 2026): the settled cadence of two, and one more
 * for every two grades of seasoning the broker stands at —
 * skill shows in the judgment's reach, a seasoned hand
 * working more of the book in the week than a green one.
 * The grades run 0 through 5, so the cadence runs two,
 * three, and four. The head broker never works
 * autonomously, and this reading is never taken for that
 * desk.
 */
export function brokerClientOrdersPerWeek(broker: StaffBroker): number {
  return (
    BROKER_CLIENT_ORDERS_PER_WEEK + Math.floor(skillLevelOf(broker) / 2)
  );
}

/** The orders one assigned broker works on the firm book in one week (TUNING): one — the firm's money moves slower under another's hand than under the player's. */
export const BROKER_FIRM_ORDERS_PER_WEEK = 1;

/**
 * The fall past which a holding stands soured and the
 * broker sells it (TUNING): a fifth of its cost — the
 * position's standing value at four fifths of what it cost,
 * or below. Read on whole positions, at the week's standing
 * prices, never on a price the week has not reached.
 */
export const BROKER_SOUR_FALL_NUMERATOR = 1;
export const BROKER_SOUR_FALL_DENOMINATOR = 5;

/**
 * The share of an account's cash one buy order may commit
 * (TUNING): a quarter — modest sizing against the account's
 * cash, in the draft terms' own words, leaving the account
 * liquid for the next week and the client's own slips.
 */
export const BROKER_BUY_CASH_NUMERATOR = 1;
export const BROKER_BUY_CASH_DENOMINATOR = 4;

/**
 * The share of the firm's cash one firm-book buy order may
 * commit (TUNING): a tenth — the firm's book is worked more
 * cautiously than a client's, the money being the house's
 * own and the hand another's.
 */
export const BROKER_FIRM_BUY_CASH_NUMERATOR = 1;
export const BROKER_FIRM_BUY_CASH_DENOMINATOR = 10;

/* ==================== THE DOORS ==================== */

/**
 * The trade doors and price readings the step is handed by
 * the weekly chain, in the standing pattern of the books'
 * reconciliations: the step carries the judgment, the chain
 * carries the doors — the same doors the player's hand
 * settles through, bound to the week's data.
 */
export interface BrokerAutonomyDoors {
  /** The quotation of one company on the week's morning as the trade doors read it — the tape's printed figure in a late week (Family 2, Item 2; Bug Sweep 2, B-1) — or null where none stands. The sizing, the soured judgment, and the commission record all read this one quote, so the step judges and records on the figure its trades fill at. */
  quoteOn: (
    companyID: string
  ) => { count: number; unit: PriceUnit } | null;
  /** The settled cents of a whole transaction at a quotation: the price reading every book values by. */
  settleCents: (
    priceCount: number,
    shares: number,
    unit: PriceUnit
  ) => number;
  /** The house commission, in cents, on one trade at the week's morning under the state's standing rate — the door's own computation, read before the trade so the week's record carries the figure the trade itself will charge. */
  commissionCentsOn: (
    state: GameState,
    companyID: string,
    shares: number
  ) => number | null;
  /** The client trade door: placeKeyClientTrade, bound to the week's data. */
  placeKeyClientTrade: (
    state: GameState,
    clientId: string,
    companyID: string,
    side: "buy" | "sell",
    shares: number
  ) => { state: GameState; ok: boolean; message: string };
  /** The firm trade door: executeFirmTrade, bound to the week's data. */
  executeFirmTrade: (
    state: GameState,
    companyID: string,
    side: "buy" | "sell",
    shares: number
  ) => { state: GameState; ok: boolean; message: string };
}

/** What one week's autonomy did, for the step that wires it into the week's books, notices, and counters. */
export interface BrokerAutonomyStep {
  /** The firm's cash after the week's work: client commissions in, firm trades settled. */
  cashCents: number;
  /** The firm book's holdings after the week's work. */
  holdings: Record<string, HoldingPosition>;
  /** The Client Book as worked: the accounts the brokers traded on, their histories written. */
  clientBook: ClientBookState;
  /** The roster after the week's work: the pay tallies accrued by the doors, and each working broker's activity record folded. */
  staffing: StaffingState;
  /** The week's new firm ledger entries the work wrote, in the order the work wrote them. */
  firmEntries: LedgerEntry[];
  /** The week's notices: one line for each broker who worked. */
  notices: WeekNotice[];
  /** The client commissions the week's work earned the firm, in cents. */
  clientCommissionsDeltaCents: number;
  /** The commissions the firm paid on the week's firm-book work, in cents. */
  firmCommissionsPaidDeltaCents: number;
  /** The realized gains the week's firm-book work settled, in cents. */
  firmRealizedDeltaCents: number;
  /** The trades the week's firm-book work settled, for the settled counter. */
  tradesSettledDelta: number;
  /** The morning the brokers stand marked as having worked: the step's own clock, seated by every reading. */
  lastBrokerWorkDate: string;
}

/* ==================== THE JUDGMENT'S READINGS ==================== */

/** Whether one position stands soured at the week's prices: its standing value at or below the ruled share of what it cost. A position carried at no cost — none the books produce — never stands soured. */
function positionSoured(
  doors: BrokerAutonomyDoors,
  companyID: string,
  position: HoldingPosition
): boolean {
  if (position.shares <= 0 || position.totalCostBasisCents <= 0) {
    return false;
  }
  const quote = doors.quoteOn(companyID);
  if (!quote) return false;
  const valueCents = doors.settleCents(quote.count, position.shares, quote.unit);
  const kept =
    BROKER_SOUR_FALL_DENOMINATOR - BROKER_SOUR_FALL_NUMERATOR;
  return (
    valueCents * BROKER_SOUR_FALL_DENOMINATOR <=
    position.totalCostBasisCents * kept
  );
}

/** The names standing in one holdings record, in the record's own order. */
function heldNames(
  holdings: Record<string, HoldingPosition>
): string[] {
  return Object.keys(holdings).filter(
    (companyID) => (holdings[companyID]?.shares ?? 0) > 0
  );
}

/**
 * One tier of buy candidates in the week's dealt order: the
 * variation hash of the firm's seed, the morning, the hand,
 * and the name — the same order on every device and every
 * run, which is the whole of the judgment's dealing
 * (Decision 89).
 */
function dealtOrder(
  keyParts: string[],
  companyIDs: string[]
): string[] {
  return [...companyIDs].sort((a, b) => {
    const hashA = variationHash([...keyParts, a].join("|"));
    const hashB = variationHash([...keyParts, b].join("|"));
    if (hashA !== hashB) return hashA < hashB ? -1 : 1;
    return a < b ? -1 : a > b ? 1 : 0;
  });
}

/**
 * Works one buy for one account: walks the candidate tiers
 * in their preference — the names the account already holds,
 * then the names the firm holds, then every name standing
 * quoted on the board — and settles the first the account's
 * ruled share of cash can carry, halving the size against a
 * refusal until one share itself is refused. Returns the
 * state as settled and the commission the trade earned, or
 * null where no buy stood to settle.
 *
 * A broker whose desk holds a turret seat hears the week's
 * calls (Family 5 — The Telephones; telephones.ts carries
 * the settlement): the heard buy-names stand as their own
 * tier ahead of the open board, and a warned name is never
 * bought at his desk that week, from any tier. A broker
 * without a seat is dealt neither list, and his tiers stand
 * exactly as they always have. The returned `heardWord`
 * names a buy that settled out of the heard tier, for the
 * week's notice to carry.
 */
function workClientBuy(
  doors: BrokerAutonomyDoors,
  data: LoadedEraData,
  working: GameState,
  seed: string,
  brokerId: string,
  accountId: string,
  toDate: string,
  heard: { preferred: string[]; shunned: string[] } | null
): {
  state: GameState;
  commissionCents: number;
  companyID: string;
  heardWord: boolean;
} | null {
  const account = working.clientBook.keyClients.find(
    (c) => c.id === accountId
  );
  if (!account || account.closedDate !== null || account.cashCents <= 0) {
    return null;
  }
  const budgetCents = Math.floor(
    (account.cashCents * BROKER_BUY_CASH_NUMERATOR) /
      BROKER_BUY_CASH_DENOMINATOR
  );
  if (budgetCents <= 0) return null;

  const shunned = heard?.shunned ?? [];
  const notShunned = (id: string) => !shunned.includes(id);
  const accountNames = heldNames(account.holdings).filter(notShunned);
  const firmNames = heldNames(working.holdings).filter(
    (id) => !accountNames.includes(id) && notShunned(id)
  );
  const heardNames = (heard?.preferred ?? []).filter(
    (id) => !accountNames.includes(id) && !firmNames.includes(id)
  );
  const boardNames = Object.keys(data.companiesById).filter(
    (id) =>
      !accountNames.includes(id) &&
      !firmNames.includes(id) &&
      !heardNames.includes(id) &&
      notShunned(id)
  );
  const tiers =
    heardNames.length > 0
      ? [accountNames, firmNames, heardNames, boardNames]
      : [accountNames, firmNames, boardNames];

  for (let tierIndex = 0; tierIndex < tiers.length; tierIndex++) {
    const tier = tiers[tierIndex]!;
    const ordered = dealtOrder(
      [seed, "broker-autonomy", "buy", toDate, brokerId, accountId],
      tier
    );
    for (const companyID of ordered) {
      const quote = doors.quoteOn(companyID);
      if (!quote) continue;
      const perShareCents = doors.settleCents(quote.count, 1, quote.unit);
      if (perShareCents <= 0) continue;
      let shares = Math.floor(budgetCents / perShareCents);
      while (shares >= 1) {
        const commission = doors.commissionCentsOn(
          working,
          companyID,
          shares
        );
        const result = doors.placeKeyClientTrade(
          working,
          accountId,
          companyID,
          "buy",
          shares
        );
        if (result.ok) {
          return {
            state: result.state,
            commissionCents: commission ?? 0,
            companyID,
            heardWord: heardNames.length > 0 && tierIndex === 2,
          };
        }
        shares = Math.floor(shares / 2);
      }
    }
  }
  return null;
}

/**
 * Works one buy for the firm book under an assigned broker's
 * hand: the names the firm already holds first, then the
 * board, at the firm's own ruled share of its cash. Returns
 * the state as settled, or null where no buy stood.
 */
function workFirmBuy(
  doors: BrokerAutonomyDoors,
  data: LoadedEraData,
  working: GameState,
  seed: string,
  brokerId: string,
  toDate: string
): GameState | null {
  if (working.cashCents <= 0) return null;
  const budgetCents = Math.floor(
    (working.cashCents * BROKER_FIRM_BUY_CASH_NUMERATOR) /
      BROKER_FIRM_BUY_CASH_DENOMINATOR
  );
  if (budgetCents <= 0) return null;

  // The routing line's reservation (Family 8, ruling 6): a
  // name under a standing instruction is the house machine's
  // to work, and a broker's hand leaves it alone on the firm
  // book — the machine obeys the player's rule on that name,
  // and two hands on one name would make the rule a fiction.
  const instructed = new Set(
    (working.standingInstructions ?? []).map((i) => i.companyID)
  );
  const firmNames = heldNames(working.holdings).filter(
    (id) => !instructed.has(id)
  );
  const boardNames = Object.keys(data.companiesById).filter(
    (id) => !firmNames.includes(id) && !instructed.has(id)
  );
  for (const tier of [firmNames, boardNames]) {
    const ordered = dealtOrder(
      [seed, "broker-autonomy", "firm-buy", toDate, brokerId],
      tier
    );
    for (const companyID of ordered) {
      const quote = doors.quoteOn(companyID);
      if (!quote) continue;
      const perShareCents = doors.settleCents(quote.count, 1, quote.unit);
      if (perShareCents <= 0) continue;
      let shares = Math.floor(budgetCents / perShareCents);
      while (shares >= 1) {
        const result = doors.executeFirmTrade(
          working,
          companyID,
          "buy",
          shares
        );
        if (result.ok) return nameFirmTradeEntry(result.state, brokerId, working);
        shares = Math.floor(shares / 2);
      }
    }
  }
  return null;
}

/**
 * Names a settled firm trade to the broker whose hand
 * settled it (Decision 262's visibility): the trade door
 * writes its entry at the head of the history, in the
 * player's own words for the player's own hand; under an
 * assignment the entry is reworded at its head to name the
 * broker, the trade's figures standing exactly as the door
 * settled them.
 */
function nameFirmTradeEntry(
  settled: GameState,
  brokerId: string,
  before: GameState
): GameState {
  const broker = rosterOf(settled).brokers.find((b) => b.id === brokerId);
  if (!broker) return settled;
  if (settled.history.length !== before.history.length + 1) return settled;
  const entry = settled.history[0];
  if (!entry || !entry.id.startsWith("trade-")) return settled;
  const summary = `${broker.name}, working the firm book under the house assignment, ${entry.summary.charAt(0).toLowerCase()}${entry.summary.slice(1)}`;
  return {
    ...settled,
    history: [{ ...entry, summary }, ...settled.history.slice(1)],
  };
}

/* ==================== THE WEEK'S WORK ==================== */

/**
 * The brokers' weekly work (Decision 262), seated in the
 * weekly chain after the capacity judgment, on the week's
 * settled books: the prices stand for the week, the Client
 * Book stands reconciled and judged, and the brokers work
 * what stands. Idempotent by its morning — the state's
 * worked mark is the step's whole clock, as the seated
 * month is the capacity judgment's — and the first sight of
 * a state seats the mark by the working itself: a week is
 * worked once, when the chain reaches it, and never behind
 * itself.
 *
 * Per broker, in roster order, the head broker standing
 * aside entire:
 * - The client book. The broker's open accounts under the
 *   tradeable postures, in the book's order, skipping any
 *   account a signed slip stands unanswered on: soured
 *   holdings are sold whole, position by position, and then
 *   one buy is worked to an account the week's budget still
 *   reaches — the week's client budget shared across the
 *   whole book, sells first, as a careful hand clears the
 *   losses before it adds.
 * - The firm book, under assignment alone. One order: a
 *   soured firm holding sold whole where one stands, else
 *   one buy at the firm's ruled share of its cash. The
 *   trade is named to the broker in the ledger.
 *
 * The week's work writes one notice per broker who worked,
 * and folds into each working broker's activity record.
 * Nothing here reads a price past the week's own morning,
 * and nothing moves client money anywhere but the client's
 * own account and the firm's commission line (Decision 98).
 */
export function reconcileBrokerAutonomy(
  data: LoadedEraData,
  state: GameState,
  toDate: string,
  doors: BrokerAutonomyDoors
): BrokerAutonomyStep {
  const unchanged: BrokerAutonomyStep = {
    cashCents: state.cashCents,
    holdings: state.holdings,
    clientBook: state.clientBook,
    staffing: rosterOf(state),
    firmEntries: [],
    notices: [],
    clientCommissionsDeltaCents: 0,
    firmCommissionsPaidDeltaCents: 0,
    firmRealizedDeltaCents: 0,
    tradesSettledDelta: 0,
    lastBrokerWorkDate: toDate,
  };
  if (state.lastBrokerWorkDate === toDate) return unchanged;

  const seed = firmSeedFor(state);
  const historyBefore = state.history;
  let working: GameState = { ...state, currentDate: toDate };
  const notices: WeekNotice[] = [];

  // The week's calls, for the desks that hear them (Family
  // 5 — The Telephones): the word standing in the room —
  // counsel unfollowed, and the names this week's taken
  // slips name — computed once, and dealt to a broker only
  // where his desk holds a turret seat.
  const weekFrom = data.dates[state.dateIndex - 1] ?? toDate;
  const callNames = heardCallNames(state, weekFrom, toDate);

  for (const broker of rosterOf(state).brokers) {
    if (broker.isHeadBroker) continue;
    let clientBudget = brokerClientOrdersPerWeek(broker);
    let clientOrders = 0;
    let firmOrders = 0;
    let commissionEarnedCents = 0;
    let heardCompanyName: string | null = null;
    const heard = brokerHearsCalls(state, broker.id) ? callNames : null;

    // The accounts this broker may work: open, seated in the
    // broker's book, under a posture the trade door governs
    // for a hand besides the client's own — mandate accounts
    // stand outside the autonomy entire — and carrying no
    // signed slip the player's hand is owed.
    const workableAccounts = () =>
      working.clientBook.keyClients.filter((account) => {
        if (account.closedDate !== null) return false;
        if (brokerIdOfAccount(account) !== broker.id) return false;
        if (account.activeOrder?.status === "pending") return false;
        const record = getRosterRecordById(data.clientRoster, account.id);
        return record !== null && record.controlStyle !== "mandate";
      });

    // Sells first: every soured holding in the book, sold
    // whole, while the week's budget lasts.
    for (const account of workableAccounts()) {
      if (clientBudget <= 0) break;
      const positions = heldNames(account.holdings).sort();
      for (const companyID of positions) {
        if (clientBudget <= 0) break;
        const standing = working.clientBook.keyClients.find(
          (c) => c.id === account.id
        );
        const position = standing?.holdings[companyID];
        if (!position || position.shares <= 0) continue;
        if (!positionSoured(doors, companyID, position)) continue;
        const commission = doors.commissionCentsOn(
          working,
          companyID,
          position.shares
        );
        const result = doors.placeKeyClientTrade(
          working,
          account.id,
          companyID,
          "sell",
          position.shares
        );
        if (result.ok) {
          working = result.state;
          clientBudget -= 1;
          clientOrders += 1;
          commissionEarnedCents += commission ?? 0;
        }
      }
    }

    // Then one buy to an account, while the budget lasts:
    // the book's accounts in their order, the first the
    // week's dealing can settle for.
    if (clientBudget > 0) {
      for (const account of workableAccounts()) {
        if (clientBudget <= 0) break;
        const bought = workClientBuy(
          doors,
          data,
          working,
          seed,
          broker.id,
          account.id,
          toDate,
          heard
        );
        if (bought) {
          working = bought.state;
          clientBudget -= 1;
          clientOrders += 1;
          commissionEarnedCents += bought.commissionCents;
          if (bought.heardWord && heardCompanyName === null) {
            heardCompanyName =
              data.companiesById[bought.companyID]?.name ?? bought.companyID;
          }
        }
      }
    }

    // The firm book, under the player's assignment alone:
    // one order — a soured holding sold whole where one
    // stands, else one buy.
    if (brokerWorksFirmBook(broker)) {
      let firmBudget = BROKER_FIRM_ORDERS_PER_WEEK;
      // The routing line's reservation (Family 8, ruling 6),
      // on the sell side as on the buy: an instructed name is
      // the machine's to work, soured or not.
      const instructed = new Set(
        (working.standingInstructions ?? []).map((i) => i.companyID)
      );
      const firmPositions = heldNames(working.holdings)
        .sort()
        .filter((id) => !instructed.has(id));
      for (const companyID of firmPositions) {
        if (firmBudget <= 0) break;
        const position = working.holdings[companyID];
        if (!position || !positionSoured(doors, companyID, position)) {
          continue;
        }
        const before = working;
        const result = doors.executeFirmTrade(
          working,
          companyID,
          "sell",
          position.shares
        );
        if (result.ok) {
          working = nameFirmTradeEntry(result.state, broker.id, before);
          firmBudget -= 1;
          firmOrders += 1;
        }
      }
      if (firmBudget > 0) {
        const bought = workFirmBuy(doors, data, working, seed, broker.id, toDate);
        if (bought) {
          working = bought;
          firmOrders += 1;
        }
      }
    }

    // The week's record and its notice: a broker who settled
    // nothing stands in neither.
    if (clientOrders + firmOrders > 0) {
      const week = {
        date: toDate,
        ordersWorked: clientOrders + firmOrders,
        clientOrdersWorked: clientOrders,
        firmOrdersWorked: firmOrders,
        commissionEarnedCents,
      };
      working = {
        ...working,
        staffing: recordBrokerWork(rosterOf(working), broker.id, week),
      };
      const parts: string[] = [];
      if (clientOrders > 0) {
        parts.push(
          `${clientOrders} ${clientOrders === 1 ? "order" : "orders"} on the client book, earning ${formatMoney(commissionEarnedCents)} in commissions`
        );
      }
      if (firmOrders > 0) {
        parts.push(
          `${firmOrders} ${firmOrders === 1 ? "order" : "orders"} on the firm book under the house assignment`
        );
      }
      notices.push({
        date: toDate,
        kind: "client",
        text: `${broker.name} was at work this week: ${parts.join("; ")}.${heardCompanyName ? ` Word heard over the squawk box — ${heardCompanyName} — stood behind one of the buys.` : ""}`,
      });
    }
  }

  // The firm entries the week's work wrote stand at the head
  // of the working history, newest first; the chain carries
  // them in the order the work wrote them, and the working
  // history is restored to the state's own, the chain being
  // the history's keeper.
  const newEntryCount = working.history.length - historyBefore.length;
  const firmEntries =
    newEntryCount > 0
      ? [...working.history.slice(0, newEntryCount)].reverse()
      : [];

  return {
    cashCents: working.cashCents,
    holdings: working.holdings,
    clientBook: working.clientBook,
    staffing: rosterOf(working),
    firmEntries,
    notices,
    clientCommissionsDeltaCents:
      working.cumulativeClientCommissionsCents -
      state.cumulativeClientCommissionsCents,
    firmCommissionsPaidDeltaCents:
      working.cumulativeCommissionsPaidCents -
      state.cumulativeCommissionsPaidCents,
    firmRealizedDeltaCents:
      (working.cumulativeRealizedGainsCents ?? 0) -
      (state.cumulativeRealizedGainsCents ?? 0),
    tradesSettledDelta: working.tradesSettled - state.tradesSettled,
    lastBrokerWorkDate: toDate,
  };
}
