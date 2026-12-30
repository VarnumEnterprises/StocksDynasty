import { deskLineFor } from "./deskScreens";
import { dateObjectToIso, formatDateMedium, formatMoney } from "./formatting";
import { wireAccountOpen } from "./instruments";
import {
  getHoldingsMarketValueCents,
  getMarketMood,
  getNetWorthCents,
  getPriceQuoteOnDate,
  settleWholeTransactionCents,
} from "./marketEngine";
import { getPendingVentureElection } from "./offeringsAndVentures";
import { waitingWorkFor } from "./waitingWork";
import { getReadingMachineReadings } from "./readingMachine";
import { electronicMailHeld } from "./socialBooks";
import {
  HEAD_BROKER_ID,
  brokerOverCapacity,
  payrollOwingTotals,
  pooledCapacityOf,
  rosterOf,
} from "./staffing";
import {
  clientPortalLine,
  clientSystemRecord,
  householdsOf,
  streetEstimateLine,
} from "./wireWebsite";
import type { GameState, LoadedEraData } from "./types";

/**
 * The Assistant's Report (Capstone Build 1 — Gregory's
 * directive, Dec 29, 2026): "Each round (week/month) should
 * start with a summary report and recommendations summarized
 * by players assistant. Their reports should improve and
 * become more useful/detailed as tech advances."
 *
 * The seat, settled against Decision 83. Every step still
 * opens with the newspaper — the Morning Paper is the round's
 * first surface, and nothing in this build moves it. Her
 * report stands where her briefing has always stood: in the
 * Assistant Drawer, at the head of Today's Desk, the first
 * thing her desk shows when the player turns to her after
 * the paper. The report is derived from the standing record
 * at the morning asked, exactly as the reading machine's
 * readings are, so no save carries a field for it and a save
 * written before this build gains it entire at the door.
 *
 * The two forms. The weekly report stands on every morning:
 * the house's standing from the paper and the books, the
 * depth the firm's information technology affords, and her
 * recommendations. The monthly report is the fuller one: on
 * a morning whose step has crossed a month's boundary — the
 * monthly settlement struck in the step that brought the
 * house here — the report carries the closed month's ledger
 * beside the week's standing. The form is read off the two
 * mornings the state itself carries (previousDate against
 * currentDate), never off a clock of its own.
 *
 * The depth, and the tech principle. In 1926 she reports from
 * the paper and the books alone, and the report is exactly
 * that deep. Each information technology the firm holds adds
 * its own line, read off the finished remedy surfaces and
 * nothing else: the desk screens' book of the day and, where
 * a Bloomberg terminal serves her desk, the wire's news and
 * the Street's messages (Family 1); the reading machine's
 * readings, documents named (Family 7); the Street's
 * collected estimates beside the firm's own holdings
 * (Research Distribution, Family 9); the relationship
 * system's whole client records and the households' combined
 * standings (Family 9); the client portal's standing line
 * and the wire accounts standing open behind the firm's own
 * website (Family 9 and Decision 189); electronic mail's
 * within-week word (Family 6). A technology not held leaves
 * its line simply absent — never a placeholder, never an
 * advertisement for the node.
 *
 * Her recommendations. She prepares and recommends; she
 * never executes (Decision 97 stands untouched), and a
 * recommendation is the player's to refuse. Every
 * recommendation below is a stated rule over the game's own
 * records, drawn the same way on every reading — seeded by
 * nothing, because nothing here is dealt: the rule reads the
 * standing and speaks or stands silent. The rules, in the
 * order the report lays them down:
 *   1. An election standing unworked on a venture holding
 *      (Decision 113's pending stage) — the house should
 *      answer it.
 *   2. Wages standing owing — payroll owing is the figure
 *      the bankruptcy judgment reads, and the wages stand
 *      first at the next settlement in the standing order;
 *      the house should see the cash stands ready for it.
 *   3. An entry standing posted in error, its correction
 *      prepared and unposted — the house should post it.
 *   4. A firm holding standing soured — at or below four
 *      fifths of what it cost, the brokers' own ruled fall
 *      (Decision 262) — the house should look hard at it.
 *   5. A broker's book standing over capacity, or the pooled
 *      book over the staff's — the house should hire or move
 *      accounts before the month's judgment reads the strain.
 *   6. Cash standing idle — a month and more into the game,
 *      cash on hand more than twice the holdings' standing
 *      value — money idle earns the house nothing.
 * No counsel is invented anywhere in this module: every line
 * is a reading of a record another book already keeps, in
 * her voice and no one else's.
 */

export type AssistantReportKind = "weekly" | "monthly";

/** One line of the report's depth, named to the technology whose standing affords it. */
export interface AssistantReportDepthLine {
  /** The technology the line stands on, in the register's own words. */
  seat: string;
  text: string;
}

/** One of her recommendations: the rule that raised it, and the line as she lays it down. */
export interface AssistantRecommendation {
  key: string;
  text: string;
}

export interface AssistantReport {
  kind: AssistantReportKind;
  /** The morning the report opens (ISO YYYY-MM-DD). */
  date: string;
  /** The house's standing, from the paper and the books — stands on every morning, in every era. */
  summaryLines: string[];
  /** The closed month's ledger — the monthly form alone; empty on a weekly morning. */
  monthLines: string[];
  /** The depth the firm's information technology affords, in the order the technologies stand in the room. Empty where the firm holds none of them. */
  depthLines: AssistantReportDepthLine[];
  /** Her recommendations, each raised by its stated rule and standing only while its condition stands. */
  recommendations: AssistantRecommendation[];
}

/**
 * The report's form on a morning: the fuller monthly form
 * where the step that brought the house here crossed a
 * month's boundary (the monthly settlement struck in that
 * step), the weekly form on every other morning.
 */
export function assistantReportKind(state: GameState): AssistantReportKind {
  const from = state.previousDate;
  const to = state.currentDate;
  if (from && from < to && from.slice(0, 7) !== to.slice(0, 7)) {
    return "monthly";
  }
  return "weekly";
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

function monthLabelOf(iso: string): string {
  const month = Number(iso.slice(5, 7));
  return `${MONTH_NAMES[month - 1] ?? ""} ${iso.slice(0, 4)}`;
}

/** The dispatches the Morning Paper brought in the week that ends this morning. */
function weekDispatchCount(data: LoadedEraData, state: GameState): number {
  const from = state.previousDate;
  const to = state.currentDate;
  if (!from || from >= to) return 0;
  let count = 0;
  for (const item of data.news.items) {
    const iso = dateObjectToIso(item.date);
    if (iso > from && iso <= to) count += 1;
  }
  return count;
}

/** The house's standing, from the paper and the books alone — the report's floor in every era. */
function summaryLinesOf(data: LoadedEraData, state: GameState): string[] {
  const lines: string[] = [];
  const holdingsValue = getHoldingsMarketValueCents(
    data,
    state.holdings,
    state.currentDate
  );
  const netWorth = getNetWorthCents(data, state);
  lines.push(
    `The house stands at ${formatMoney(state.cashCents)} in cash and ${formatMoney(holdingsValue)} in holdings at the week's standings — a net worth of ${formatMoney(netWorth)}.`
  );
  const dispatches = weekDispatchCount(data, state);
  const mood = getMarketMood(state.currentDate);
  lines.push(
    dispatches > 0
      ? `The Morning Paper brought ${dispatches} ${dispatches === 1 ? "dispatch" : "dispatches"} this week, and the paper reads the market's mood as ${mood}.`
      : `The Morning Paper brought no new dispatches this week, and the paper reads the market's mood as ${mood}.`
  );
  // The one tray count (waitingWork.ts): her figure is the
  // tray's own — orders, circulars, standing elections, and
  // open new issues together — and "nothing stands waiting"
  // stands only where that whole count is zero.
  const waiting = waitingWorkFor(state, data).total;
  lines.push(
    waiting > 0
      ? `${waiting} ${waiting === 1 ? "item stands" : "items stand"} waiting in the message tray.`
      : "Nothing stands waiting in the message tray."
  );
  return lines;
}

/** The closed month's ledger, read off the history's own entries dated inside it. */
function monthLinesOf(state: GameState): string[] {
  const monthKey = state.previousDate.slice(0, 7);
  let dividends = 0;
  let commissions = 0;
  let salariesPaid = 0;
  let trainingPaid = 0;
  let trades = 0;
  for (const entry of state.history) {
    if (!entry.date.startsWith(monthKey)) continue;
    if (entry.category === "dividend") dividends += entry.cashDeltaCents;
    else if (entry.category === "client") commissions += entry.cashDeltaCents;
    // Wages alone stand under "salary": a training purchase
    // carries its own category and is named as training below,
    // never folded into the salaries figure (Bug Sweep 2, B-4).
    else if (entry.category === "salary") salariesPaid -= entry.cashDeltaCents;
    else if ((entry.category as string) === "training")
      trainingPaid -= entry.cashDeltaCents;
    else if (entry.category === "trade") trades += 1;
  }
  const parts: string[] = [];
  if (dividends !== 0)
    parts.push(`took in ${formatMoney(dividends)} in dividends`);
  if (commissions !== 0)
    parts.push(`${formatMoney(commissions)} in client commissions`);
  if (salariesPaid !== 0)
    parts.push(`paid ${formatMoney(salariesPaid)} in salaries`);
  if (trainingPaid !== 0)
    parts.push(`paid ${formatMoney(trainingPaid)} in training`);
  if (trades > 0)
    parts.push(
      `settled ${trades} ${trades === 1 ? "trade" : "trades"} on the firm's own book`
    );
  const lines: string[] = [];
  lines.push(
    parts.length > 0
      ? `For ${monthLabelOf(state.previousDate)}, the ledger ${parts.join(", ")}.`
      : `For ${monthLabelOf(state.previousDate)}, the ledger stands quiet: nothing passed through it that the month's closing had to figure.`
  );
  const closings = state.bookkeeping?.closingsFigured ?? 0;
  if (closings > 0) {
    lines.push(
      `The books have been figured through ${closings} monthly ${closings === 1 ? "closing" : "closings"}.`
    );
  }
  return lines;
}

/** The depth the firm's information technology affords, each line read off its finished surface. */
function depthLinesOf(
  data: LoadedEraData,
  state: GameState
): AssistantReportDepthLine[] {
  const lines: AssistantReportDepthLine[] = [];

  // The desk screens and the Bloomberg wire (Family 1): the
  // head desk is the player's own, and its line is the one
  // her report reads.
  const desk = deskLineFor(data, state, HEAD_BROKER_ID);
  if (desk) {
    if (desk.bookOfDay.length > 0) {
      lines.push({
        seat: desk.screenName,
        text: `At your desk, the ${desk.screenName} shows the book of the day: ${desk.bookOfDay.length} settled ${desk.bookOfDay.length === 1 ? "entry stands" : "entries stand"} in it, the first of them — ${desk.bookOfDay[0]}`,
      });
    }
    if (desk.wire) {
      const news = desk.wireNews.length;
      // Only the messages the wire brought this week count
      // here; standing counsel from an earlier week still
      // prints at the desk, but it was not brought this week
      // (Bug Sweep 2, D-4).
      const messages = desk.wireMessagesBroughtThisWeek;
      lines.push({
        seat: "The Bloomberg Wire",
        text:
          news + messages > 0
            ? `The wire at your desk brought ${news} ${news === 1 ? "dispatch" : "dispatches"} this week and ${messages} ${messages === 1 ? "message" : "messages"} from the Street, each standing at the desk that carries the terminal.`
            : "The wire at your desk stands quiet this week: no dispatches, and no messages from the Street.",
      });
    }
  }

  // The reading machine (Family 7): its readings, documents
  // named, counted for the report; the readings themselves
  // stand in the briefing beside it.
  const readingDesks = getReadingMachineReadings(data, state);
  const readings = readingDesks.flatMap((d) => d.readings);
  if (readings.length > 0) {
    const named = readings.slice(0, 4).map((r) => r.documentName);
    const rest = readings.length - named.length;
    lines.push({
      seat: "The Reading Machine",
      text: `The reading machine has made its first pass over ${readings.length} of this morning's ${readings.length === 1 ? "document" : "documents"}: ${named.join("; ")}${rest > 0 ? `; and ${rest} more` : ""}. Each reading stands in this briefing with the document it read named beside it.`,
    });
  }

  // Research Distribution (Family 9): the Street's collected
  // estimates beside the firm's own holdings, in the folio's
  // own line.
  let estimateLines = 0;
  for (const [companyId, pos] of Object.entries(state.holdings)) {
    if (pos.shares <= 0 || estimateLines >= 3) continue;
    const line = streetEstimateLine(data, state, companyId);
    if (!line) continue;
    const name = data.companiesById[companyId]?.name ?? companyId;
    lines.push({ seat: "Research Distribution", text: `${name}: ${line}` });
    estimateLines += 1;
  }

  // The relationship system (Family 9): the whole records at
  // hand, and the households' combined standings.
  if (state.clientBook) {
    const brokerIds = rosterOf(state).brokers.map((b) => b.id);
    let covered = 0;
    for (const account of state.clientBook.keyClients) {
      if (account.closedDate !== null) continue;
      if (clientSystemRecord(state, account, data.clientRoster, brokerIds)) {
        covered += 1;
      }
    }
    if (covered > 0) {
      lines.push({
        seat: "The Client Relationship System",
        text: `The relationship system keeps the whole record of ${covered} ${covered === 1 ? "client" : "clients"} at hand — standing, history, and household together, where the green book's memory governed before.`,
      });
      for (const household of householdsOf(
        state.clientBook,
        data.clientRoster
      ).slice(0, 3)) {
        lines.push({
          seat: "The Client Relationship System",
          text: `The ${household.surname} household stands together: ${household.accounts.length} accounts holding ${formatMoney(household.combinedCashCents)} between them, at a combined standing of ${household.combinedStanding}.`,
        });
      }
    }
  }

  // The client portal (Family 9): its standing line, entire.
  const portal = clientPortalLine(state);
  if (portal) {
    lines.push({ seat: "The Client Portal", text: portal });
  }

  // The wire (Decision 189, behind the firm's own website
  // since Family 9): the clients' accounts standing open on
  // the connection.
  // The gate is the channel's own (wireAccountOpen, read
  // entire — the wire's standing morning, the connection, the
  // firm's website, and the account's opening morning), never
  // a re-derived part of it (Bug Sweep 2, B-2).
  if (state.clientBook) {
    const open = state.clientBook.keyClients.filter(
      (a) => a.closedDate === null && wireAccountOpen(state, a)
    ).length;
    if (open > 0) {
      lines.push({
        seat: "The Wire",
        text: `${open} ${open === 1 ? "client's" : "clients'"} wire ${open === 1 ? "account stands" : "accounts stand"} open on the connection, read by their holders at any hour the portal and the connection afford.`,
      });
    }
  }

  // Electronic mail (Family 6): the written word at telephone
  // speed, answered inside its week.
  if (electronicMailHeld(state)) {
    lines.push({
      seat: "Electronic Mail",
      text: "With electronic mail standing in the office, the firm's written word travels at telephone speed: counsel and correspondence are answered inside the week they are sent.",
    });
  }

  return lines;
}

/** Her recommendations: stated rules over the standing records, spoken only while their conditions stand. */
function recommendationsOf(
  data: LoadedEraData,
  state: GameState
): AssistantRecommendation[] {
  const recommendations: AssistantRecommendation[] = [];

  // 1. An unworked election (Decision 113).
  for (const holding of state.ventureBook?.holdings ?? []) {
    const record = data.ventureCatalog.find((v) => v.id === holding.ventureID);
    if (!record) continue;
    if (!getPendingVentureElection(record, holding)) continue;
    recommendations.push({
      key: `election-${record.id}`,
      text: `My recommendation: the election on ${record.title} stands waiting at the venture desk, and the house should answer it — its terms stand on the holding's own record, and the stage does not land until the firm speaks.`,
    });
  }

  // 2. Wages standing owing — the figure the judgment reads.
  const owing = payrollOwingTotals(state.staffing);
  const owingTotal = owing.salaryOwedCents + owing.shareOwedCents;
  if (owingTotal > 0) {
    recommendations.push({
      key: "payroll-owing",
      text: `My recommendation: wages stand owing at ${formatMoney(owingTotal)}. Payroll owing is the figure the bankruptcy judgment reads, and the wages stand first at the next settlement in the standing order — the house should see that the cash stands ready for that settlement before anything else claims it.`,
    });
  }

  // 3. An entry standing posted in error, uncorrected.
  const misposting = state.bookkeeping?.pendingMisposting ?? null;
  if (misposting) {
    recommendations.push({
      key: "books-correction",
      text: `My recommendation: the entry of ${formatDateMedium(misposting.entryDate)} — ${misposting.entrySummary} — stands posted in error in the books, and its correction stands prepared in the Ledger. The house should post it, so the books foot clean.`,
    });
  }

  // 4. A firm holding standing soured (Decision 262's fall).
  let soured = 0;
  for (const [companyId, pos] of Object.entries(state.holdings)) {
    if (pos.shares <= 0 || pos.totalCostBasisCents <= 0) continue;
    const quote = getPriceQuoteOnDate(data, companyId, state.currentDate);
    if (!quote) continue;
    const valueCents = settleWholeTransactionCents(
      quote.count,
      pos.shares,
      quote.unit
    );
    if (valueCents * 5 > pos.totalCostBasisCents * 4) continue;
    if (soured >= 2) continue;
    const name = data.companiesById[companyId]?.name ?? companyId;
    recommendations.push({
      key: `holding-soured-${companyId}`,
      text: `My recommendation: ${name} has soured on the firm's book — it stands at ${formatMoney(valueCents)} against ${formatMoney(pos.totalCostBasisCents)} laid out for it, a fifth part of its cost given back or more. The house should look hard at the name.`,
    });
    soured += 1;
  }

  // 5. A book standing over capacity (Decision 34).
  const staffing = rosterOf(state);
  const strained = staffing.brokers.filter((broker) =>
    brokerOverCapacity(state.clientBook, broker)
  );
  if (strained.length > 0) {
    const names = strained.map((b) => `${b.name}'s book`).join(" and ");
    recommendations.push({
      key: "book-strained",
      text: `My recommendation: ${names} stand${strained.length === 1 ? "s" : ""} over the key clients one broker serves well. The house should hire, or move accounts, before the month's judgment reads the strain.`,
    });
  }
  if (state.clientBook.pooled.clientCount > pooledCapacityOf(staffing)) {
    recommendations.push({
      key: "pooled-strained",
      text: "My recommendation: the pooled book stands over the staff's capacity, and clients will drift away at the month's judgment. The house should hire before the month turns.",
    });
  }

  // 6. Cash standing idle.
  const holdingsValue = getHoldingsMarketValueCents(
    data,
    state.holdings,
    state.currentDate
  );
  if (state.dateIndex >= 4 && state.cashCents > holdingsValue * 2) {
    recommendations.push({
      key: "cash-idle",
      text: `My recommendation: ${formatMoney(state.cashCents)} stands in cash against ${formatMoney(holdingsValue)} in holdings. Money standing idle earns the house nothing; the board and the new issues stand open to it.`,
    });
  }

  return recommendations;
}

/**
 * The assistant's report for the morning the house stands
 * on: her summary of where the house stands, the depth the
 * firm's information technology affords, and her
 * recommendations — derived entire from the standing record,
 * the same on every reading of the same morning.
 */
export function getAssistantReport(
  data: LoadedEraData,
  state: GameState
): AssistantReport {
  const kind = assistantReportKind(state);
  return {
    kind,
    date: state.currentDate,
    summaryLines: summaryLinesOf(data, state),
    monthLines: kind === "monthly" ? monthLinesOf(state) : [],
    depthLines: depthLinesOf(data, state),
    recommendations: recommendationsOf(data, state),
  };
}
