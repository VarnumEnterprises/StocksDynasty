import { TECH_TREE_NODES } from "../data/techTree";
import { dateObjectToIso } from "./formatting";
import type {
  ClientBookState,
  EraClientRosterFile,
  GameState,
  KeyClientBookAccount,
  LoadedEraData,
} from "./types";

/**
 * Family 9 — The Wire and the Website (the tech-remedy walk,
 * Gregory's rulings, Dec 29, 2026): the client-facing branch of
 * the Supply Catalog made real. Every ruling in this module
 * reads standings that already stand in the save — the tech
 * tree's holdings and the Client Book's own records — so the
 * family seats no new save field and the door has nothing to
 * seat: a book written before this family stood reads entire,
 * and each benefit stands or falls with the holding itself.
 *
 * The settlements, in one place:
 * - The website is the wire's root (Item 1): the channel of
 *   Decision 189 stands behind the firm's own presence as well
 *   as its connection. The gate lives in instruments.ts, which
 *   reads websiteHeld below; an account opened under the old
 *   gate keeps its opening morning on its record untouched —
 *   the channel stands closed while no website stands, and
 *   opens again the morning one does, by the standing rule
 *   that already closes the wire when its connection goes
 *   (Decision 193's road). Nothing is stranded and no cent
 *   moves at the door.
 * - Discovery (Items 1 and 3): pooled growth in the monthly
 *   capacity judgment reads the roads a client can find the
 *   firm by. Each road standing — the website from 1996, the
 *   social presence from 2010 — adds one client to the
 *   month's growth. Drift is untouched: a house that can be
 *   found fills faster; the rulings say nothing about losing
 *   fewer, and nothing is taken there.
 * - The portal (Item 2): a client who can read his own
 *   standing waits longer. The one patience law (Decisions 94
 *   and 100) is untouched in its movements; what the portal
 *   lengthens is the wait itself — the unattended signed
 *   order's window before it expires unanswered stands at six
 *   weeks while the portal stands, against the standing four.
 * - The estimates (Item 4): a derived surface of the set in
 *   play, never collected history — see streetEstimateFor.
 * - Households (Item 5): the roster's own names, grouped by
 *   the surname they share — see householdsOf.
 * - Seats (Items 5 and 6): a per-seat service's seats cover
 *   the staff in roster order, the head broker's desk first —
 *   see seatCoversBroker.
 * - Event weeks (Item 6): the weeks the packs' own event
 *   records make crowded — see isEventWeek.
 */

/* ==================== HOLDINGS ==================== */

export const WEBSITE_NODE_ID = "firm-website";
export const CLIENT_PORTAL_NODE_ID = "client-portal";
export const SOCIAL_PRESENCE_NODE_ID = "social-media-presence";
export const RESEARCH_DISTRIBUTION_NODE_ID = "research-distribution";
export const CLIENT_RELATIONSHIP_NODE_ID = "client-relationship-system";
export const BLACKBERRY_NODE_ID = "blackberry";

/** The seats standing on one node: zero where the node does not stand. */
export function techSeatsOf(state: GameState, nodeId: string): number {
  const holding = (state.techTree?.holdings ?? []).find(
    (h) => h.nodeId === nodeId
  );
  return holding ? holding.seats : 0;
}

/** Whether a node stands in the office at all. */
export function techNodeHeld(state: GameState, nodeId: string): boolean {
  return techSeatsOf(state, nodeId) > 0;
}

/** Whether the firm's own website stands (Item 1): the wire's root and the first discovery road. */
export function websiteHeld(state: GameState): boolean {
  return techNodeHeld(state, WEBSITE_NODE_ID);
}

/** Whether the Client Portal stands (Item 2). */
export function clientPortalHeld(state: GameState): boolean {
  return techNodeHeld(state, CLIENT_PORTAL_NODE_ID);
}

/** Whether the Social Media Presence stands (Item 3). */
export function socialPresenceHeld(state: GameState): boolean {
  return techNodeHeld(state, SOCIAL_PRESENCE_NODE_ID);
}

/** Whether Research Distribution stands (Item 4). */
export function researchDistributionHeld(state: GameState): boolean {
  return techNodeHeld(state, RESEARCH_DISTRIBUTION_NODE_ID);
}

/** The morning a register node first stands in the world, from the register itself. */
function nodeAvailableFrom(nodeId: string): string {
  return (
    TECH_TREE_NODES.find((n) => n.id === nodeId)?.availableFrom ?? "9999-12-31"
  );
}

/* ==================== DISCOVERY (Items 1 and 3) ==================== */

/**
 * The discovery roads standing on a morning, counted: the
 * website from its 1996 morning, the social presence from its
 * 2010 morning — each a road a pooled client can find the firm
 * by, each adding one client to a judged month's pooled growth
 * in the capacity judgment that reads this count. A road held
 * before its morning (a register impossibility, seated here
 * anyway) counts for nothing until the morning stands.
 */
export function discoveryRoadsStanding(state: GameState): number {
  const today = state.currentDate;
  let roads = 0;
  if (websiteHeld(state) && today >= nodeAvailableFrom(WEBSITE_NODE_ID)) {
    roads += 1;
  }
  if (
    socialPresenceHeld(state) &&
    today >= nodeAvailableFrom(SOCIAL_PRESENCE_NODE_ID)
  ) {
    roads += 1;
  }
  return roads;
}

/* ==================== THE PORTAL'S PATIENCE (Item 2) ==================== */

/** The standing window an unattended signed order waits before it expires unanswered, in weeks (the Client Book's own law). */
export const UNATTENDED_ORDER_WEEKS = 4;
/** The window while the Client Portal stands: a client who can see his standing waits longer — six weeks. */
export const PORTAL_UNATTENDED_ORDER_WEEKS = 6;

/**
 * The unattended-order window the Client Book's reconciliation
 * reads on a morning: six weeks while the portal stands, the
 * standing four without it. The conduct law's movement when a
 * window runs out is Decision 94's, unchanged either way — the
 * portal lengthens the wait, never the tempering (Decision 100:
 * the one law governs at every posture, and a machine is not a
 * posture).
 */
export function unattendedOrderWeeks(state: GameState): number {
  return clientPortalHeld(state)
    ? PORTAL_UNATTENDED_ORDER_WEEKS
    : UNATTENDED_ORDER_WEEKS;
}

/** The portal's standing statement for the Client Book's face, or null while the portal does not stand. */
export function clientPortalLine(state: GameState): string | null {
  if (!clientPortalHeld(state)) return null;
  return "The Client Portal stands open: every client reads his own account standing at any hour, and the mailed statement is no longer the book's only road. A client who can see where he stands waits the longer for an answer.";
}

/* ==================== SEATS (Items 5 and 6) ==================== */

/**
 * Whether one per-seat service's seats reach one broker's desk:
 * the seats cover the staff in roster order, the head broker's
 * desk first, so the first seat stands on the head broker's
 * desk and each further seat on the next broker's. The caller
 * hands the staff's broker ids in roster order (the staffing
 * book's own order); a broker not on the staff is covered by
 * no seat.
 */
export function seatCoversBroker(
  state: GameState,
  nodeId: string,
  brokerId: string,
  brokerIdsInRosterOrder: readonly string[]
): boolean {
  const index = brokerIdsInRosterOrder.indexOf(brokerId);
  if (index < 0) return false;
  return techSeatsOf(state, nodeId) > index;
}

/** Whether the Client Relationship System's seats reach one broker's desk (Item 5). */
export function crmCoversBroker(
  state: GameState,
  brokerId: string,
  brokerIdsInRosterOrder: readonly string[]
): boolean {
  return seatCoversBroker(
    state,
    CLIENT_RELATIONSHIP_NODE_ID,
    brokerId,
    brokerIdsInRosterOrder
  );
}

/** Whether a BlackBerry stands on one broker's desk (Item 6). */
export function blackberryCoversBroker(
  state: GameState,
  brokerId: string,
  brokerIdsInRosterOrder: readonly string[]
): boolean {
  return seatCoversBroker(
    state,
    BLACKBERRY_NODE_ID,
    brokerId,
    brokerIdsInRosterOrder
  );
}

/* ==================== EVENT WEEKS (Item 6) ==================== */

/**
 * Whether a week is one of the event weeks of its era — the
 * weeks the decks make crowded: a week across which one of the
 * pack's own dated market events falls. The pack's record is
 * the whole test; no calendar is invented for the device.
 */
export function isEventWeek(
  data: LoadedEraData,
  fromDate: string,
  toDate: string
): boolean {
  return data.pack.events.some((event) => {
    const iso = dateObjectToIso(event.date);
    return iso > fromDate && iso <= toDate;
  });
}

/**
 * The key accounts whose signed orders a BlackBerry answers
 * inside an event week: the open accounts standing in the
 * books of brokers the device's seats reach. In an event week
 * the unattended clock does not run against these accounts —
 * counsel and orders that would wait for the broker's return
 * do not wait. An ordinary week hands back an empty set: the
 * device buys its broker nothing the desk does not already do.
 */
export function blackberryAnsweredClientIds(
  data: LoadedEraData,
  state: GameState,
  fromDate: string,
  toDate: string,
  brokerIdsInRosterOrder: readonly string[]
): ReadonlySet<string> {
  const answered = new Set<string>();
  if (!state.clientBook) return answered;
  if (techSeatsOf(state, BLACKBERRY_NODE_ID) === 0) return answered;
  if (!isEventWeek(data, fromDate, toDate)) return answered;
  for (const account of state.clientBook.keyClients) {
    if (account.closedDate !== null) continue;
    const brokerId = account.brokerId ?? brokerIdsInRosterOrder[0];
    if (
      brokerId !== undefined &&
      blackberryCoversBroker(state, brokerId, brokerIdsInRosterOrder)
    ) {
      answered.add(account.id);
    }
  }
  return answered;
}

/* ==================== HOUSEHOLDS (Item 5) ==================== */

/** One household of the Client Book: the accounts the roster's own names group under one surname. */
export interface ClientHousehold {
  /** The shared surname, as the roster's names carry it. */
  surname: string;
  /** The household's accounts, in the book's own order. */
  accounts: KeyClientBookAccount[];
  /** The open accounts' combined cash, in cents — client money, read and never moved. */
  combinedCashCents: number;
  /** The open accounts' mean standing, rounded — the household's standing on one face. */
  combinedStanding: number;
}

/** The surname a roster name carries: its last word, as written. */
export function surnameOfName(name: string): string {
  const parts = name.trim().split(/\s+/);
  return parts[parts.length - 1] ?? name;
}

/**
 * The Client Book's households, derived from the book's own
 * records alone: accounts whose roster names share a surname
 * stand in one household, as the record itself seats them —
 * no relation is invented past the name the roster carries,
 * and a name no other account shares stands in no household.
 * Closed accounts stand in their household still (the firm
 * keeps the record, Decision 90); the combined figures read
 * the open accounts, or every account where all stand closed.
 */
export function householdsOf(
  book: ClientBookState,
  roster: EraClientRosterFile
): ClientHousehold[] {
  const nameById = new Map(roster.clients.map((c) => [c.id, c.name]));
  const groups = new Map<string, KeyClientBookAccount[]>();
  for (const account of book.keyClients) {
    const name = nameById.get(account.id);
    if (!name) continue;
    const surname = surnameOfName(name);
    const group = groups.get(surname);
    if (group) group.push(account);
    else groups.set(surname, [account]);
  }
  const households: ClientHousehold[] = [];
  for (const [surname, accounts] of groups) {
    if (accounts.length < 2) continue;
    const open = accounts.filter((a) => a.closedDate === null);
    const figured = open.length > 0 ? open : accounts;
    households.push({
      surname,
      accounts,
      combinedCashCents: figured.reduce((sum, a) => sum + a.cashCents, 0),
      combinedStanding: Math.round(
        figured.reduce((sum, a) => sum + a.standing, 0) / figured.length
      ),
    });
  }
  households.sort((a, b) => a.surname.localeCompare(b.surname));
  return households;
}

/* ==================== THE SYSTEM RECORD (Item 5) ==================== */

/** One client's whole record as the relationship system keeps it: the figures the green book's memory governs without the system. */
export interface ClientSystemRecord {
  clientId: string;
  /** The broker whose book the account stands in, under the book's own seating discipline. */
  brokerId: string;
  joinedDate: string;
  standing: number;
  ordersExecuted: number;
  commissionEarnedForFirmCents: number;
  /** The names the account presently holds, counted. */
  holdingsCount: number;
  /** The entries standing in the account's own history. */
  historyEntries: number;
  /** Whether the account's wire account stands opened on its record. */
  wireOpenedOn: string | null;
  /** The household the account stands in, where one stands. */
  householdSurname: string | null;
  /** The accounts standing in that household, this one counted. */
  householdSize: number;
}

/**
 * The system record for one account, or null where the system
 * does not reach it: the relationship system's seats cover the
 * staff in roster order, and an account reads its whole
 * history at hand only where its own broker's desk carries a
 * seat. Without the system the green book's memory governs —
 * the account's page carries what it has always carried, and
 * this record simply does not stand.
 */
export function clientSystemRecord(
  state: GameState,
  account: KeyClientBookAccount,
  roster: EraClientRosterFile,
  brokerIdsInRosterOrder: readonly string[]
): ClientSystemRecord | null {
  const brokerId = account.brokerId ?? brokerIdsInRosterOrder[0];
  if (brokerId === undefined) return null;
  if (!crmCoversBroker(state, brokerId, brokerIdsInRosterOrder)) return null;
  if (!state.clientBook) return null;
  const household =
    householdsOf(state.clientBook, roster).find((h) =>
      h.accounts.some((a) => a.id === account.id)
    ) ?? null;
  return {
    clientId: account.id,
    brokerId,
    joinedDate: account.joinedDate,
    standing: account.standing,
    ordersExecuted: account.ordersExecuted,
    commissionEarnedForFirmCents: account.commissionEarnedForFirmCents,
    holdingsCount: Object.values(account.holdings).filter(
      (h) => h.shares > 0
    ).length,
    historyEntries: account.history.length,
    wireOpenedOn: account.wireOpenedOn ?? null,
    householdSurname: household?.surname ?? null,
    householdSize: household?.accounts.length ?? 0,
  };
}

/* ==================== THE ESTIMATES LINE (Item 4) ==================== */

/** The morning I/B/E/S began collecting the Street's estimates, about 1976 — the record the node's own description carries. */
export const IBES_COLLECTING_FROM = "1976-01-01";
/** The morning First Call's electronic access stands, 1984 — the node's own morning in the register. */
export const FIRST_CALL_FROM = "1984-01-01";

/** The collecting service standing on a morning: First Call from 1984, I/B/E/S before it. */
export function estimateServiceNameOn(iso: string): string {
  return iso >= FIRST_CALL_FROM ? "First Call" : "I/B/E/S";
}

/** One collected estimate standing beside a company's record. */
export interface StreetEstimate {
  companyId: string;
  /** The fiscal year the estimate speaks for: the year standing. */
  fiscalYear: number;
  /** The collected estimate of the year's earnings, in cents per share. */
  estimateCentsPerShare: number;
  /** The service whose collection the line reads on this morning. */
  serviceName: string;
  /** The trailing annual cash dividend per share the estimate stands on, in cents — the set's own figure it derives from. */
  trailingDividendCentsPerShare: number;
}

/** A small deterministic hash, seeded on text: the same text reads the same figure on every machine, in every run. */
function seededHash(text: string): number {
  let hash = 0x811c9dc5;
  for (let i = 0; i < text.length; i++) {
    hash ^= text.charCodeAt(i);
    hash = Math.imul(hash, 0x01000193);
  }
  return hash >>> 0;
}

/**
 * The Street's collected estimate beside one company's record,
 * or null where the services carry none.
 *
 * The settlement of its source, stated plainly: the game
 * carries no analyst record — no pack in either set holds an
 * earnings figure — so the estimate is a DERIVED surface of
 * the set in play, computed from the company's own recorded
 * cash dividends and nothing else. The rule: the trailing
 * three years' average annual cash dividend per share, carried
 * at a seeded multiple standing for the era's payout share —
 * the multiple drawn between 1.80 and 2.40 from the company
 * and the year, the same on every reading — and the result
 * rounded to the cent. A company whose record carries no cash
 * dividend in the trailing three years carries no estimate:
 * the services are honestly silent, and the line does not
 * stand. Only dividends already declared on the morning asked
 * are read — the estimate never reaches past its morning.
 * For the Real World set the collected estimates are the Data
 * lane's to carry in its packs; until they stand there, this
 * same derivation is the line the folio reads, and it is a
 * derivation, not collected history.
 */
export function streetEstimateFor(
  data: LoadedEraData,
  state: GameState,
  companyId: string
): StreetEstimate | null {
  if (!researchDistributionHeld(state)) return null;
  const today = state.currentDate;
  if (today < IBES_COLLECTING_FROM) return null;
  const actions = data.actionsById[companyId] ?? [];
  const windowStart = `${Number(today.slice(0, 4)) - 3}${today.slice(4)}`;
  // The window entire must stand in the handed data (Bug
  // Sweep 2, A-6). The century chain's index (indexCenturyData)
  // merges every era's actions into the one actionsById, so
  // across an era seam the chained record IS reachable and is
  // read entire. A handed set that begins inside the trailing
  // window — a single era segment standing alone, whose first
  // morning falls after the window opens — cannot show the
  // window's earlier part, and no partial figure may stand in
  // its place: the line stands silent there. That is a
  // standing limit of a segment-handed reading, stated here
  // rather than papered over with a part-window figure.
  const coverageStart =
    data.eraSegments.reduce<string | null>(
      (earliest, segment) =>
        earliest === null || segment.firstDate < earliest
          ? segment.firstDate
          : earliest,
      null
    ) ?? data.dates[0] ?? null;
  if (coverageStart !== null && windowStart < coverageStart) return null;
  let trailingEighthsOfCent = 0;
  let declared = 0;
  for (const action of actions) {
    if (action.kind !== "cashDividend") continue;
    if (action.cashPerShareEighthsOfCent === null) continue;
    const iso = dateObjectToIso(action.date);
    if (iso > windowStart && iso <= today) {
      trailingEighthsOfCent += action.cashPerShareEighthsOfCent;
      declared += 1;
    }
  }
  if (declared === 0) return null;
  // Eighths of a cent over three years, to the year's average
  // in whole cents.
  const annualDividendCents = Math.round(trailingEighthsOfCent / 8 / 3);
  const fiscalYear = Number(today.slice(0, 4));
  const multiple =
    1.8 + (seededHash(`${companyId}:${fiscalYear}`) % 61) / 100;
  return {
    companyId,
    fiscalYear,
    estimateCentsPerShare: Math.round(annualDividendCents * multiple),
    serviceName: estimateServiceNameOn(today),
    trailingDividendCentsPerShare: annualDividendCents,
  };
}

/** The estimates line for the trade folio, in the folio's own words, or null where no estimate stands. */
export function streetEstimateLine(
  data: LoadedEraData,
  state: GameState,
  companyId: string
): string | null {
  const estimate = streetEstimateFor(data, state, companyId);
  if (!estimate) return null;
  const dollars = (estimate.estimateCentsPerShare / 100).toFixed(2);
  return `The Street's collected estimate (${estimate.serviceName}) looks for earnings of $${dollars} a share for ${estimate.fiscalYear}.`;
}
