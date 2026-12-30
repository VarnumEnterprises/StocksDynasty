import { techNodeById } from "../data/techTree";
import { formatMoney } from "./formatting";
import { firmSeedFor, rosterOf, variationHash } from "./staffing";
import { techHoldingFor } from "./techTree";
import type {
  ClientBookState,
  ClientSettledTradeRecord,
  ConductDriver,
  GameState,
  HoldingPosition,
  KeyClientBookAccount,
  LedgerEntry,
  LoadedEraData,
  PriceUnit,
  TechTreeState,
  WeekNotice,
} from "./types";

/**
 * The Telephones (Family 5 of the tech-remedy walk —
 * Gregory's rulings, Dec 29, 2026): the three rulings that
 * give the telephone family its work.
 *
 * The first ruling makes the telephone a flow with a
 * capacity. One line stands in the room from the founding
 * morning (the family register's own note), and the week's
 * signed order slips are the calls that come by it: the
 * room takes the week's calls up to the lines it holds —
 * the standing line, a second line, and a branch-exchange
 * trunk each carrying their share — and a call that finds
 * every line engaged is turned away, the client's order
 * going to another house on the street's own inheritance
 * road (Decision 88), with the conduct law's neglect on the
 * account, as an unanswered order has always carried it.
 * The client book's step works the flow (clientBook.ts,
 * step 3e); this module carries the flow's figures and its
 * decision, and the weekly chain names the house a
 * turned-away order went to.
 *
 * The second ruling is the squawk box: a call heard by
 * every desk at once. Its settlement against the machinery
 * as it stands is written at `heardCallNames` below — the
 * word a call carries (the counsel standing in the room,
 * and the names this week's taken slips name) reaches the
 * dealing of every broker whose desk holds a turret seat,
 * and a desk without the instrument hears nothing.
 *
 * The third ruling is the recorded line, and its step
 * stands at `reconcileOrderDisputes` below: a client may
 * swear a settled order was otherwise, and the tape — or
 * its absence — settles what the firm does about it.
 */

/* ==================== THE TUNING ==================== */

/**
 * The signed slips one line carries in one week (TUNING):
 * one — the game's grain is the week, a slip stands until
 * it is answered, and the call that brought it holds its
 * line in the room's reckoning for that week. The shipped
 * books never send two slips in one week, so the standing
 * line carries the book's own flow entire; the cap binds
 * in a denser week, and the second line and the trunk are
 * what raise it when one comes.
 */
export const PHONE_SLIPS_PER_LINE_PER_WEEK = 1;

/**
 * The weeks after a trade settles in which a dispute over
 * it may be raised (TUNING): four — the same patience the
 * book allows an unanswered slip before it lapses.
 */
export const DISPUTE_WINDOW_DAYS = 28;

/**
 * The seeded dealing of a dispute (TUNING): in each week
 * of its window, a standing trade is disputed one week in
 * this many — disputes are rare callers, not a weather.
 */
export const DISPUTE_WEEKS_IN = 6;

/* ==================== THE FLOW (RULING 1) ==================== */

/** The lines into the office: the one standing from the founding morning, a second where the firm has taken it, and a trunk where the branch exchange carries one. */
export function telephoneLineCount(
  tree: TechTreeState | undefined
): number {
  let lines = 1;
  if (techHoldingFor(tree, "second-telephone-line")) lines += 1;
  if (techHoldingFor(tree, "pbx-trunk")) lines += 1;
  return lines;
}

/** The calls the room can take in one week, on the lines it holds. */
export function telephoneWeeklyCapacity(
  tree: TechTreeState | undefined
): number {
  return telephoneLineCount(tree) * PHONE_SLIPS_PER_LINE_PER_WEEK;
}

/**
 * The flow's decision, in the order the calls came: the
 * first calls up to the capacity are taken, and the rest
 * are turned away. A pure reading, so the week's dealing
 * and its proofs read the same figures.
 */
export function telephoneFlowDecision<T>(
  arrivals: readonly T[],
  capacity: number
): { taken: T[]; turnedAway: T[] } {
  const cap = Math.max(0, Math.floor(capacity));
  return {
    taken: arrivals.slice(0, cap),
    turnedAway: arrivals.slice(cap),
  };
}

/** One telephone order the room turned away, as the client book's step reports it to the chain that names the house it went to. */
export interface TelephoneTurnedAway {
  clientId: string;
  clientName: string;
  /** The morning the call came (ISO YYYY-MM-DD). */
  date: string;
  companyID: string;
  side: "buy" | "sell";
  shares: number;
}

/* ==================== THE SQUAWK BOX (RULING 2) ==================== */

/** The turret seats standing in the room: the holding's own seat count, capped as every per-seat taking is by the desks the room holds. */
export function turretSeatCount(
  tree: TechTreeState | undefined
): number {
  return techHoldingFor(tree, "trading-turrets")?.seats ?? 0;
}

/**
 * Whether one broker's desk hears the room's calls: the
 * turret seats stand on the room's desks in the roster's
 * own order — the head desk first, then each broker's desk
 * as the roster stands (the seat cap's own reading,
 * Decisions 190 and 222) — so a broker hears where his
 * desk's place in that order falls within the seats the
 * firm has taken, and a desk beyond them hears nothing.
 */
export function brokerHearsCalls(state: GameState, brokerId: string): boolean {
  const seats = turretSeatCount(state.techTree);
  if (seats <= 0) return false;
  const index = rosterOf(state).brokers.findIndex((b) => b.id === brokerId);
  return index >= 0 && index < seats;
}

/**
 * The word the week's calls carry, as a hearing desk
 * receives it — the settlement of "the counsel and the
 * order it carries reach every broker's book" against the
 * machinery as it stands. Two calls speak in a week:
 *
 * - The counsel standing in the room. Counsel is dealt to
 *   the member's own page and followed by the player's
 *   hand; what the squawk box changes is who else hears
 *   it. A plain counsel's name is a word to buy on; an
 *   inverted counsel's name is a warning, and the warning
 *   is the louder word — a name both urged and warned
 *   against stands among the warned.
 * - The slips this week took. A taken slip names its
 *   company and its side to the room that took the call:
 *   a buy slip's name is word to buy on, and a sell slip's
 *   name is a name the room is selling, not buying.
 *
 * The hearing reaches a broker's dealing in the autonomy
 * step (brokerAutonomy.ts): a broker whose desk holds a
 * seat deals the heard buy-names ahead of the open board
 * and never buys a warned name that week; a broker
 * without a seat deals exactly as he always has. The
 * order itself is never duplicated — a slip still seats
 * on its own account in its own broker's book, and
 * counsel still stands on its member's page for the
 * player's hand to follow. What travels is the word.
 */
export function heardCallNames(
  state: GameState,
  fromDate: string,
  toDate: string
): { preferred: string[]; shunned: string[] } {
  const preferred: string[] = [];
  const shunned: string[] = [];
  const add = (list: string[], id: string) => {
    if (!list.includes(id)) list.push(id);
  };
  for (const member of state.circle?.members ?? []) {
    if (member.account.closedDate !== null) continue;
    const counsel = member.counsels.find(
      (c) => c.followedOn === null && c.ignoredOn === null
    );
    if (!counsel || counsel.expiresOn < toDate) continue;
    if (counsel.inverted) add(shunned, counsel.companyID);
    else add(preferred, counsel.companyID);
  }
  for (const account of state.clientBook?.keyClients ?? []) {
    const order = account.activeOrder;
    if (!order || order.status !== "pending") continue;
    if (order.date <= fromDate || order.date > toDate) continue;
    if (order.side === "buy") add(preferred, order.companyID);
    else add(shunned, order.companyID);
  }
  return {
    preferred: preferred.filter((id) => !shunned.includes(id)),
    shunned,
  };
}

/* ==================== THE RECORDED LINE (RULING 3) ==================== */

/**
 * The morning the recorded dealing line enters the game:
 * the register's own availability for the node, read from
 * the register so the two never part. Disputes enter play
 * on the same morning — the practice and the risk it
 * answers are one era's, and no dispute is raised in a
 * year when no house could yet tape a line.
 */
export function recordedLinesAvailableFrom(): string {
  return techNodeById("recorded-telephone-lines")?.availableFrom ?? "9999-12-31";
}

/** Whether the firm's dealing lines stand recorded. */
export function telephoneLinesRecorded(
  tree: TechTreeState | undefined
): boolean {
  return techHoldingFor(tree, "recorded-telephone-lines") !== null;
}

/** The doors the dispute step is handed by the weekly chain: the week's price readings, and the conduct law the books themselves are judged by. */
export interface OrderDisputeDoors {
  /** The standing quotation of one company on the week's morning, or null where none stands. */
  quoteOn: (
    companyID: string
  ) => { count: number; unit: PriceUnit } | null;
  /** The settled cents of a whole transaction at a quotation. */
  settleCents: (
    priceCount: number,
    shares: number,
    unit: PriceUnit
  ) => number;
  /** The Decision 94 conduct law, as the chain hands it to every judgment that moves a client's standing. */
  applyConduct: (
    standing: number,
    driver: ConductDriver,
    temperament: "slow" | "measured" | "quick"
  ) => number;
}

/** What one week's dispute step did, for the chain that wires it into the week's books. */
export interface OrderDisputeStep {
  cashCents: number;
  holdings: Record<string, HoldingPosition>;
  clientBook: ClientBookState;
  firmEntries: LedgerEntry[];
  notices: WeekNotice[];
}

function daysBetweenIso(fromIso: string, toIso: string): number {
  const from = Date.parse(`${fromIso}T00:00:00Z`);
  const to = Date.parse(`${toIso}T00:00:00Z`);
  if (Number.isNaN(from) || Number.isNaN(to)) return 0;
  return Math.round((to - from) / 86_400_000);
}

/**
 * The account's settled-trade record as the dispute step
 * reads it (Bug Sweep 2, Ruling 3 — Gregory's ruling, Dec
 * 29, 2026): the record the client door now keeps, every
 * settled trade standing inside its window. A book written
 * before the record stood carries only its standing
 * `lastSettledTrade`, and reads through it — the one trade
 * it carries stands in the record entire, no trade a save
 * holds is dropped by the reading.
 */
export function settledTradesOf(
  account: KeyClientBookAccount
): ClientSettledTradeRecord[] {
  if (account.settledTrades) return account.settledTrades;
  return account.lastSettledTrade ? [account.lastSettledTrade] : [];
}

/**
 * The record pruned to a morning: trades older than the
 * dispute window fall off it, at the door that writes the
 * record and at the step that reads it alike, so the record
 * never carries a trade its window has closed on.
 */
export function settledTradesWithinWindow(
  records: readonly ClientSettledTradeRecord[],
  onDate: string
): ClientSettledTradeRecord[] {
  return records.filter(
    (record) => daysBetweenIso(record.date, onDate) <= DISPUTE_WINDOW_DAYS
  );
}

/** One figure of a trade read pro-rata for part of its shares, in the book's own half-up rounding — the rounding the client door's basis removal already speaks. */
function proRataCents(figureCents: number, part: number, whole: number): number {
  if (whole <= 0 || part <= 0) return 0;
  return Math.floor((figureCents * part * 2 + whole) / (whole * 2));
}

/**
 * The week's disputed orders (Family 5, ruling 3), seated
 * in the weekly chain after the brokers' own work, on the
 * books as settled: a trade disputed is a trade already
 * standing in an account's record, and this step reads
 * those records and no others.
 *
 * A dispute is dealt by the variation hash of the firm's
 * seed, the trade's own entry, and the morning — one week
 * in DISPUTE_WEEKS_IN, inside DISPUTE_WINDOW_DAYS of the
 * trade, and never before the recorded line's own era.
 * The client swears the order was for half the shares
 * (rounded down; on a single share, that the order was
 * never his at all), and the difference is the rest.
 *
 * With the dealing lines recorded, the tape is played and
 * settles it: the order stands exactly as executed, no
 * money moves, and the client's regard holds — no conduct
 * movement lands.
 *
 * Without the tape, the firm makes the client whole on
 * the difference and eats it. On a buy, the disputed
 * shares come onto the firm's own book at the order's
 * figures and the client is repaid their principal and
 * the commission on them (the commission's share beyond
 * the shares still standing in the account is returned
 * with them); on a sale, the firm buys the disputed
 * shares back at the week's standing price and restores
 * them to the account at the order's own basis, the
 * client repaying the excess proceeds he took. Either
 * way the account's standing takes the conduct law's
 * neglect — the firm's dealing failed the client, tape or
 * no tape, and being made whole in money is not the same
 * as the order having been taken right. The commission
 * tallies and the payroll's shares on the original trade
 * stand as settled history and are not clawed back; the
 * firm's cash carries the whole of the eating. Client
 * money moves only between the client's own account and
 * the firm, at the trade's own figures (Decision 98).
 */
export function reconcileOrderDisputes(
  data: LoadedEraData,
  state: GameState,
  toDate: string,
  doors: OrderDisputeDoors
): OrderDisputeStep {
  const unchanged: OrderDisputeStep = {
    cashCents: state.cashCents,
    holdings: state.holdings,
    clientBook: state.clientBook,
    firmEntries: [],
    notices: [],
  };
  if (toDate < recordedLinesAvailableFrom()) return unchanged;
  if (!state.clientBook) return unchanged;

  const seed = firmSeedFor(state);
  const recorded = telephoneLinesRecorded(state.techTree);
  const historyBefore = state.history;
  let working: GameState = { ...state, currentDate: toDate };
  const notices: WeekNotice[] = [];

  const nextClients = working.clientBook.keyClients.map((account) => {
    // The record the step reads (Bug Sweep 2, Ruling 3 —
    // Gregory's ruling, Dec 29, 2026): every settled trade
    // standing inside its own 28 days, not the last alone —
    // a trade followed by a newer one keeps the window it
    // stands in, and its dispute with it. Trades older than
    // the window fall off the record at this reading, as
    // they fall off at the door that writes it.
    const carried = settledTradesOf(account);
    if (carried.length === 0) return account;
    const inWindow = settledTradesWithinWindow(carried, toDate);
    let acct: KeyClientBookAccount =
      inWindow.length === carried.length &&
      account.settledTrades !== undefined
        ? account
        : { ...account, settledTrades: inWindow };
    if (account.closedDate !== null) return acct;
    let records = inWindow;
    // One trade at a time, in the order the trades settled.
    // Each dealing is the trade's own — its entry and this
    // morning in the hash, as the standing step dealt it —
    // and a morning may hear more than one dispute on an
    // account where more than one trade's dealing falls.
    // Each settlement threads the account and the firm as
    // the last left them, exactly as trades settle in turn
    // through the door.
    for (const record of inWindow) {
      if (record.disputeSettledOn !== null) continue;
      if (record.date >= toDate) continue;
      const roll = Number(
        variationHash(`${seed}|order-dispute|${record.id}|${toDate}`) %
          BigInt(DISPUTE_WEEKS_IN)
      );
      if (roll !== 0) continue;
      const rec = data.clientRoster.clients.find((c) => c.id === account.id);
      if (!rec) continue;

      const company = data.companiesById[record.companyID];
      const label =
        company?.eraAbbreviation ?? company?.name ?? record.companyID;
      const objPronoun =
        rec.pronoun === "she" ? "her" : rec.pronoun === "they" ? "them" : "him";
      const sworn = Math.floor(record.shares / 2);
      const excess = record.shares - sworn;
      const settledRecord = { ...record, disputeSettledOn: toDate };
      let settledAccount: KeyClientBookAccount;

    if (recorded) {
      const tapeEntry: LedgerEntry = {
        id: `cb-dispute-${record.id}`,
        date: toDate,
        category: "client",
        summary: `${rec.name} swore the order of ${record.date} — ${record.side === "buy" ? "bought" : "sold"} ${record.shares} ${label} — was for ${sworn} shares. The dealing lines stand recorded, and the tape bears the order out exactly as executed; the trade stands, and the account's standing holds.`,
        cashDeltaCents: 0,
      };
      notices.push({
        date: toDate,
        kind: "client",
        text: `${rec.name} disputed the ${label} order of ${record.date}, swearing it was for ${sworn} shares and not ${record.shares}. The dealing lines stand recorded, and the tape settles it: the order stands exactly as executed.`,
      });
      settledAccount = {
        ...acct,
        history: [tapeEntry, ...acct.history],
      };
    } else {
    // No tape: the firm makes the client whole on the
    // difference, at the trade's own figures.
    let firmCashDelta = 0;
    let firmEntry: LedgerEntry | null = null;
    let accountEntry: LedgerEntry | null = null;
    let noticeText = "";

    if (record.side === "buy") {
      const holdings: Record<string, HoldingPosition> = {};
      for (const [k, v] of Object.entries(acct.holdings)) {
        holdings[k] = { ...v };
      }
      const position = holdings[record.companyID];
      const heldShares = position?.shares ?? 0;
      const move = Math.min(excess, heldShares);
      const residual = excess - move;
      const principalMove = proRataCents(record.principalCents, move, record.shares);
      const commissionMove = proRataCents(record.commissionCents, move, record.shares);
      const commissionResidual = proRataCents(record.commissionCents, residual, record.shares);
      const restoration = principalMove + commissionMove + commissionResidual;
      let basisMove = 0;
      if (position && move > 0) {
        basisMove =
          position.shares === move
            ? position.totalCostBasisCents
            : Math.min(
                proRataCents(record.basisCents, move, record.shares),
                position.totalCostBasisCents
              );
        const remaining = position.shares - move;
        if (remaining <= 0) {
          delete holdings[record.companyID];
        } else {
          holdings[record.companyID] = {
            shares: remaining,
            totalCostBasisCents: position.totalCostBasisCents - basisMove,
          };
        }
      }
      if (move > 0) {
        const firmPosition = working.holdings[record.companyID] ?? {
          shares: 0,
          totalCostBasisCents: 0,
        };
        working = {
          ...working,
          holdings: {
            ...working.holdings,
            [record.companyID]: {
              shares: firmPosition.shares + move,
              totalCostBasisCents:
                firmPosition.totalCostBasisCents + principalMove,
            },
          },
        };
      }
      firmCashDelta = -restoration;
      acct = {
        ...acct,
        cashCents: acct.cashCents + restoration,
        holdings,
        standing: doors.applyConduct(acct.standing, "neglect", rec.patience),
      };
      accountEntry = {
        id: `cb-dispute-${record.id}`,
        date: toDate,
        category: "client",
        summary: `${rec.name} swore the order of ${record.date} — bought ${record.shares} ${label} — was for ${sworn} shares. No tape of the dealing lines stands to settle it, so the firm made ${objPronoun} whole: ${move} shares came onto the firm's own book at the order's figures and ${formatMoney(restoration)} returned to the account.`,
        cashDeltaCents: restoration,
      };
      firmEntry = {
        id: `firm-dispute-${record.id}`,
        date: toDate,
        category: "client",
        summary: `Made ${rec.name} whole on the disputed order of ${record.date}: took ${move} ${label} onto the firm's book at the order's figures and returned ${formatMoney(restoration)} to the account.`,
        cashDeltaCents: firmCashDelta,
      };
      noticeText = `${rec.name} swore the ${label} order of ${record.date} was for ${sworn} shares, not ${record.shares}. With no tape to settle it, the firm made ${objPronoun} whole on the difference — ${formatMoney(restoration)} — and took the disputed shares onto its own book.`;
    } else {
      const principalExcess = proRataCents(record.principalCents, excess, record.shares);
      const commissionExcess = proRataCents(record.commissionCents, excess, record.shares);
      const basisExcess = proRataCents(record.basisCents, excess, record.shares);
      const quote = doors.quoteOn(record.companyID);
      const standingValue = quote
        ? doors.settleCents(quote.count, excess, quote.unit)
        : principalExcess;
      const repaymentDue = principalExcess - commissionExcess;
      const repayment = Math.min(repaymentDue, acct.cashCents);
      const holdings: Record<string, HoldingPosition> = {};
      for (const [k, v] of Object.entries(acct.holdings)) {
        holdings[k] = { ...v };
      }
      const position = holdings[record.companyID] ?? {
        shares: 0,
        totalCostBasisCents: 0,
      };
      holdings[record.companyID] = {
        shares: position.shares + excess,
        totalCostBasisCents: position.totalCostBasisCents + basisExcess,
      };
      firmCashDelta = repayment - standingValue;
      acct = {
        ...acct,
        cashCents: acct.cashCents - repayment,
        holdings,
        standing: doors.applyConduct(acct.standing, "neglect", rec.patience),
      };
      accountEntry = {
        id: `cb-dispute-${record.id}`,
        date: toDate,
        category: "client",
        summary: `${rec.name} swore the order of ${record.date} — sold ${record.shares} ${label} — was for ${sworn} shares. No tape of the dealing lines stands to settle it, so the firm bought ${excess} shares back at the standing price and restored them to the account at the order's own basis, and the account repaid ${formatMoney(repayment)} of the proceeds.`,
        cashDeltaCents: -repayment,
      };
      firmEntry = {
        id: `firm-dispute-${record.id}`,
        date: toDate,
        category: "client",
        summary: `Bought back ${excess} ${label} at the standing price to make ${rec.name} whole on the disputed sale of ${record.date}: the buyback cost ${formatMoney(standingValue)} against ${formatMoney(repayment)} repaid from the account.`,
        cashDeltaCents: firmCashDelta,
      };
      noticeText = `${rec.name} swore the ${label} order of ${record.date} was for ${sworn} shares, not ${record.shares}. With no tape to settle it, the firm bought the disputed shares back at the standing price and restored them to the account.`;
    }

    working = {
      ...working,
      cashCents: working.cashCents + firmCashDelta,
      history: firmEntry ? [firmEntry, ...working.history] : working.history,
    };
    notices.push({ date: toDate, kind: "client", text: noticeText });
    settledAccount = {
      ...acct,
      history: accountEntry
        ? [accountEntry, ...acct.history]
        : acct.history,
    };
    }
    // The record takes the settlement: this trade's entry
    // carries its morning, and the standing last-settled
    // reading follows the record's latest entry, marked
    // where this trade stands latest in it.
    records = records.map((r) => (r.id === record.id ? settledRecord : r));
    acct = {
      ...settledAccount,
      settledTrades: records,
      lastSettledTrade: records[records.length - 1] ?? null,
    };
    }
    return acct;
  });

  working = {
    ...working,
    clientBook: { ...working.clientBook, keyClients: nextClients },
  };

  const newEntryCount = working.history.length - historyBefore.length;
  const firmEntries =
    newEntryCount > 0
      ? [...working.history.slice(0, newEntryCount)].reverse()
      : [];

  return {
    cashCents: working.cashCents,
    holdings: working.holdings,
    clientBook: working.clientBook,
    firmEntries,
    notices,
  };
}
