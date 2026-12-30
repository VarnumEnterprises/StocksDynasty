import { techNodeById } from "../data/techTree";
import { getStandingWord } from "./clientBook";
import { formatDateMedium, formatMoney } from "./formatting";
import {
  getListedCompanies,
  getPackPriceUnit,
  getPublishedNews,
} from "./marketEngine";
import {
  circleInvestorById,
  rivalInheritanceOccasionLine,
  standingCounselOf,
} from "./socialBooks";
import {
  HEAD_BROKER_ID,
  brokerActivityOf,
  brokerIdOfAccount,
  brokerIdOfPooled,
  rosterOf,
} from "./staffing";
import { techHoldingFor } from "./techTree";
import type {
  GameState,
  LoadedEraData,
  PriceUnit,
} from "./types";

/**
 * The Quotation Screens (Tech Remedy Walk, Family 1 — Gregory's
 * rulings, Dec 29, 2026): the effects layer for the board family
 * and the desk screens, built under his principle that buying
 * technology enables features or benefits in the game and not
 * just a cost. Four rulings stand here:
 *
 * 1. The board's measure: the office board chalks the firm's
 *    own names only — holdings first, then watched names —
 *    EIGHT at a time as it stands, FOURTEEN with A Larger
 *    Quotations Board held (Gregory's figures, superseding the
 *    board family's settled twelve), and the slate in the room
 *    itself stands larger while the enlargement is held (the
 *    room layout's two board bounds, read through
 *    boardBoundsFor). No watch list stands in the game: the
 *    watched names seat as the names the firm's client book
 *    holds — the names the house keeps on its board for its
 *    clients' sake — after the firm's own holdings, each tier
 *    in the board's standing (listed) order.
 * 2. The Teleregister's currency: with the automatic board
 *    held, the board and the trade folio read the week's
 *    standing the morning it prints (the current morning's
 *    standing, read at once when the week turns); without it,
 *    they read at the Saturday close — the standing of the
 *    Saturday just ended, one step back. Orders settle on the
 *    floor at the week's standing as every settlement in the
 *    game does; the currency governs what the quotation
 *    surfaces read, never what an order fills at.
 * 3. The desk screens: a held screen puts the fuller desk
 *    line — the quote, the book of the day, and the client's
 *    standing — on the folio at the desk it serves. Desks
 *    stand in roster order (the head desk first, then each
 *    hire's desk, the room's own seat order under Decisions
 *    190 and 222); screens seat desks in the register's
 *    standing order — Trans-Video, Quotron, then the standing
 *    desk-form chain in its own order (the workstation chain
 *    or the Bloomberg branch; the desk-form law lets only one
 *    form stand) — each screen serving one broker's desk, a
 *    screen beyond the room's desks seating nothing. The
 *    player's own folio is the head desk's face; a hire's
 *    desk face stands in the Ledger's Staffing tab, the
 *    roster's standing record, beside his own work.
 * 4. The Bloomberg wire: a desk a Bloomberg terminal serves
 *    carries the fuller line and the wire besides — the
 *    week's news as it lands and the Street's messages (the
 *    circle's standing counsel and the rival houses' named
 *    occasions), read off the standing records entire: the
 *    packs' news deck, the circle book's counsel records, and
 *    the street's inheritance ledger. No new content stream
 *    stands anywhere in this module; every line it composes
 *    is a reading of a record another book already keeps.
 *
 * Nothing in this module is state: every reading derives from
 * the standing books (the tree's holdings, the roster, the
 * client book, the circle, the rivals, the history), so a save
 * written before these rulings stood reads them entire at the
 * door with no field seated and nothing owed.
 */

/* ==================== THE BOARD'S MEASURE (Ruling 1) ==================== */

export const BOARD_ENLARGEMENT_NODE_ID = "board-enlargement";
export const TELEREGISTER_NODE_ID = "teleregister-board";

/** The board's measure in names as it stands, and enlarged. Gregory's figures (Dec 29, 2026); the room layout's board bounds carry the same figures on their maxRows fields, and the remedy test pins the two records together. */
export const BOARD_NAMES_STANDING = 8;
export const BOARD_NAMES_ENLARGED = 14;

/** Whether the firm holds A Larger Quotations Board. */
export function boardEnlarged(state: GameState): boolean {
  return techHoldingFor(state.techTree, BOARD_ENLARGEMENT_NODE_ID) !== null;
}

/** The number of names the board chalks this morning: fourteen enlarged, eight as it stands. */
export function boardNameCap(state: GameState): number {
  return boardEnlarged(state) ? BOARD_NAMES_ENLARGED : BOARD_NAMES_STANDING;
}

/**
 * The names the board chalks on a morning, in the board's
 * order: the firm's own holdings first, then the watched
 * names — the names standing in the firm's open key client
 * accounts — each tier in the listed order of the morning,
 * cut at the board's measure. A morning whose own names run
 * short of the measure stands short: the board chalks the
 * firm's own names only, and the full tradable list stands
 * through the Trading Floor door, where it has always stood.
 */
export function boardSeatedCompanyIds(
  data: LoadedEraData,
  state: GameState,
  date: string
): string[] {
  const listed = getListedCompanies(data, date);
  const watched = new Set<string>();
  for (const account of state.clientBook.keyClients) {
    if (account.closedDate !== null) continue;
    for (const [companyId, position] of Object.entries(account.holdings)) {
      if (position.shares > 0) watched.add(companyId);
    }
  }
  const cap = boardNameCap(state);
  const seated: string[] = [];
  for (const tier of [
    (id: string) => (state.holdings[id]?.shares ?? 0) > 0,
    (id: string) => watched.has(id),
  ]) {
    for (const company of listed) {
      if (seated.length >= cap) return seated;
      if (!seated.includes(company.id) && tier(company.id)) {
        seated.push(company.id);
      }
    }
  }
  return seated;
}

/* ==================== THE TELEREGISTER'S CURRENCY (Ruling 2) ==================== */

/** Whether the firm holds the Teleregister Automatic Quotation Board. */
export function teleregisterHeld(state: GameState): boolean {
  return techHoldingFor(state.techTree, TELEREGISTER_NODE_ID) !== null;
}

/**
 * The morning the quotation surfaces read: with the
 * Teleregister held, the week's standing the morning it
 * prints — the current morning itself; without it, the
 * Saturday close — the standing the Saturday just ended
 * carried, which is the morning the state came from. On the
 * founding morning no earlier Saturday stands, and both
 * readings are the founding morning itself.
 */
export function quotationDateFor(state: GameState): string {
  if (teleregisterHeld(state)) return state.currentDate;
  return state.previousDate < state.currentDate
    ? state.previousDate
    : state.currentDate;
}

/** One quotation reading: the morning read, the unit its counts stand in, the unit of the standing before it (for the change across a unit seam), and whether the wire keeps it current. */
export interface QuotationReading {
  date: string;
  unit: PriceUnit;
  prevUnit: PriceUnit;
  byWire: boolean;
}

/** The quotation reading of the board and the trade folio on this morning, entire. */
export function quotationReadingFor(
  data: LoadedEraData,
  state: GameState
): QuotationReading {
  const date = quotationDateFor(state);
  const unit = getPackPriceUnit(data, date);
  const index = data.dates.indexOf(date);
  const before = index > 0 ? data.dates[index - 1] : undefined;
  return {
    date,
    unit,
    prevUnit: before ? getPackPriceUnit(data, before) : unit,
    byWire: teleregisterHeld(state),
  };
}

/* ==================== THE DESK SCREENS (Rulings 3 and 4) ==================== */

/**
 * The desk screens in the register's standing order — the
 * order in which screens seat desks. The two desk-form chains
 * stand in their own order inside it; the desk-form law
 * (Decision 195) lets only one form stand at a time, so no
 * seating ever reads both chains.
 */
export const DESK_SCREEN_QUEUE: readonly string[] = [
  "trans-video",
  "quotron-desk-unit",
  "desk-workstation",
  "desk-workstation-second",
  "desk-workstation-third",
  "desk-workstation-fourth",
  "bloomberg-terminal",
  "bloomberg-terminal-second",
  "bloomberg-terminal-third",
  "bloomberg-terminal-fourth",
];

const BLOOMBERG_NODE_IDS: ReadonlySet<string> = new Set([
  "bloomberg-terminal",
  "bloomberg-terminal-second",
  "bloomberg-terminal-third",
  "bloomberg-terminal-fourth",
]);

/** One desk's screen seating: the broker whose desk it is, the screen standing on it, and whether the wire stands there (a Bloomberg terminal serves the desk). */
export interface DeskScreenSeat {
  brokerId: string;
  nodeId: string;
  screenName: string;
  wire: boolean;
}

/**
 * The screen seatings of the room, in desk order: the held
 * screens in the register's standing order seat the roster's
 * desks in roster order, one screen to a desk, until screens
 * or desks run out. A screen past the last desk seats
 * nothing and stands in the room as a held lease and nothing
 * more — the honest count the seat cap's own law implies.
 */
export function deskScreenSeats(state: GameState): DeskScreenSeat[] {
  const held = DESK_SCREEN_QUEUE.filter(
    (nodeId) => techHoldingFor(state.techTree, nodeId) !== null
  );
  const brokers = rosterOf(state).brokers;
  const seats: DeskScreenSeat[] = [];
  for (let i = 0; i < held.length && i < brokers.length; i++) {
    const nodeId = held[i]!;
    seats.push({
      brokerId: brokers[i]!.id,
      nodeId,
      screenName: techNodeById(nodeId)?.name ?? nodeId,
      wire: BLOOMBERG_NODE_IDS.has(nodeId),
    });
  }
  return seats;
}

/** The screen seating of one broker's desk, or null where no screen serves it. */
export function deskScreenSeatFor(
  state: GameState,
  brokerId: string
): DeskScreenSeat | null {
  return deskScreenSeats(state).find((s) => s.brokerId === brokerId) ?? null;
}

/* ==================== THE DESK LINE (Rulings 3 and 4) ==================== */

/** One client's standing at a desk: the client's name and the standing the client book's own word gives it. */
export interface DeskClientStanding {
  name: string;
  standing: number;
  standingWord: string;
}

/** The week's news as it lands on the wire: one item of the week's deck, dated. */
export interface DeskWireNewsItem {
  date: string;
  headline: string;
}

/**
 * The fuller desk line of one desk, read off the standing
 * records: the book of the day (the week's settled business
 * on the desk's own book) and the client's standing (the
 * desk's open key clients in the book's standing words, and
 * the pooled book where it stands in the desk's book). The
 * wire's fields stand empty at a plain screen's desk and
 * carry the week's news and the Street's messages only
 * where a Bloomberg terminal serves the desk.
 */
export interface DeskLine {
  brokerId: string;
  screenName: string;
  wire: boolean;
  bookOfDay: string[];
  clientStanding: DeskClientStanding[];
  pooledStanding: DeskClientStanding | null;
  wireNews: DeskWireNewsItem[];
  wireMessages: string[];
  /**
   * Of the wire's messages, how many the wire brought this
   * week: rival occasions dated in the week, and circle
   * counsel dealt in the week. Standing counsel dealt earlier
   * still prints in wireMessages at the desk; it is not
   * counted as brought this week (Bug Sweep 2, D-4).
   */
  wireMessagesBroughtThisWeek: number;
}

/** How many of the week's settled entries the book of the day prints before it names the rest as a count. */
const BOOK_OF_DAY_LINES = 6;
/** How many of the week's news items the wire prints at a desk. */
const WIRE_NEWS_LINES = 5;

function clientNameOf(data: LoadedEraData, clientId: string): string {
  return (
    data.clientRoster.clients.find((c) => c.id === clientId)?.name ?? clientId
  );
}

/**
 * The desk line of one broker's desk, or null where no
 * screen serves the desk — the line stands on a held screen
 * or not at all, which is the ruling's whole shape.
 */
export function deskLineFor(
  data: LoadedEraData,
  state: GameState,
  brokerId: string
): DeskLine | null {
  const seat = deskScreenSeatFor(state, brokerId);
  if (!seat) return null;

  // The book of the day: the week's settled business on this
  // desk's book. The head desk's book is the firm's own
  // history — its trades and its client commissions, which
  // stand in the one ledger; a hire's book is his accounts'
  // own histories, with his own hand's week beside them from
  // the activity record (Decision 262). Every entry stands
  // dated the current morning: the week's step settles the
  // week's business on the week's morning, and the player's
  // own orders settle the morning they are worked.
  const book: string[] = [];
  if (brokerId === HEAD_BROKER_ID) {
    for (const entry of state.history) {
      if (entry.date !== state.currentDate) continue;
      if (entry.category !== "trade" && entry.category !== "client") {
        continue;
      }
      book.push(entry.summary);
      if (book.length >= BOOK_OF_DAY_LINES) break;
    }
  } else {
    const broker = rosterOf(state).brokers.find((b) => b.id === brokerId);
    const week = broker
      ? (brokerActivityOf(broker).weeks.find(
          (w) => w.date === state.currentDate
        ) ?? null)
      : null;
    if (week && week.ordersWorked > 0 && broker) {
      book.push(
        `${broker.name} worked ${week.ordersWorked} ${week.ordersWorked === 1 ? "order" : "orders"} by the broker's own hand this week — ${week.clientOrdersWorked} on the client book${week.firmOrdersWorked > 0 ? `, ${week.firmOrdersWorked} on the firm book` : ""}, earning ${formatMoney(week.commissionEarnedCents)} in commissions for the firm.`
      );
    }
    for (const account of state.clientBook.keyClients) {
      if (brokerIdOfAccount(account) !== brokerId) continue;
      for (const entry of account.history) {
        if (entry.date !== state.currentDate) continue;
        book.push(entry.summary);
        if (book.length >= BOOK_OF_DAY_LINES) break;
      }
      if (book.length >= BOOK_OF_DAY_LINES) break;
    }
  }

  // The client's standing: the desk's open key clients, in
  // the book's order, each with the standing word the client
  // book itself gives (Decision 99: figures primary, the
  // word beside them), and the pooled book where it stands
  // in this desk's book.
  const clientStanding: DeskClientStanding[] = [];
  for (const account of state.clientBook.keyClients) {
    if (account.closedDate !== null) continue;
    if (brokerIdOfAccount(account) !== brokerId) continue;
    clientStanding.push({
      name: clientNameOf(data, account.id),
      standing: account.standing,
      standingWord: getStandingWord(account.standing),
    });
  }
  const pooled = state.clientBook.pooled;
  const pooledStanding: DeskClientStanding | null =
    brokerIdOfPooled(pooled) === brokerId
      ? {
          name: `The pooled book — ${pooled.clientCount} ${pooled.clientCount === 1 ? "client" : "clients"}`,
          standing: pooled.standing,
          standingWord: getStandingWord(pooled.standing),
        }
      : null;

  // The wire, where a Bloomberg terminal serves the desk:
  // the week's news as it lands (the deck's items dated in
  // the week that ends this morning, newest first) and the
  // Street's messages — the circle's counsel standing
  // unfollowed on the book, in the counsel's own words, and
  // the rival houses' occasions named in the week, read off
  // the inheritance ledger in its own phrasing.
  const wireNews: DeskWireNewsItem[] = [];
  const wireMessages: string[] = [];
  let wireMessagesBroughtThisWeek = 0;
  if (seat.wire) {
    for (const item of getPublishedNews(data, state.currentDate)) {
      if (item.isoDate <= state.previousDate) break;
      wireNews.push({ date: item.isoDate, headline: item.headline });
      if (wireNews.length >= WIRE_NEWS_LINES) break;
    }
    const circle = state.circle;
    if (circle) {
      for (const member of circle.members) {
        // Counsel prints for standing members only: a member
        // who has left the circle (his account closed) keeps
        // his record, but his counsel no longer stands on the
        // wire (Bug Sweep 2, D-U5 — the exit settles the
        // account and does not clear a standing counsel, so
        // the departed state is reachable and is read here).
        if (member.account.closedDate !== null) continue;
        const counsel = standingCounselOf(member);
        if (!counsel) continue;
        const investor = circleInvestorById(data, member.investorId);
        wireMessages.push(
          `${investor?.name ?? member.investorId} (counsel standing since ${formatDateMedium(counsel.dealtOn)}): ${counsel.text}`
        );
        // Brought this week, windowed by the counsel record's
        // own morning (its dealtOn), the way the rival
        // inheritances below are windowed by theirs: counsel
        // dealt in the week that ends this morning counts; a
        // record carrying no morning counts as brought in no
        // week (Bug Sweep 2, D-4).
        if (
          counsel.dealtOn > state.previousDate &&
          counsel.dealtOn <= state.currentDate
        ) {
          wireMessagesBroughtThisWeek += 1;
        }
      }
    }
    for (const entry of state.rivals.inheritances) {
      if (entry.date <= state.previousDate || entry.date > state.currentDate) {
        continue;
      }
      const house =
        state.rivals.houses.find((h) => h.id === entry.rivalId)?.name ??
        entry.rivalId;
      wireMessages.push(
        `${house} — ${rivalInheritanceOccasionLine(entry.kind)}: ${entry.subjectName}, ${formatDateMedium(entry.date)}.`
      );
      wireMessagesBroughtThisWeek += 1;
    }
  }

  return {
    brokerId,
    screenName: seat.screenName,
    wire: seat.wire,
    bookOfDay: book,
    clientStanding,
    pooledStanding,
    wireNews,
    wireMessages,
    wireMessagesBroughtThisWeek,
  };
}
