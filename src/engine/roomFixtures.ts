// Stocks Dynasty — the Room Fixtures' work (Tech Remedy
// Family 3; Gregory's rulings, Dec 29, 2026): the radio and
// television sets, the televised market wrap, and the fax
// machine — the room's furniture, given the work their own
// faces promise, under the principle Gregory stated the same
// day: buying new tech should enable new features or benefits
// in the game and not just be a cost.
//
// The broadcast moments (rulings 1 and 2): the packs' own
// story record — the market events each era pack carries —
// is the century's book of public moments. Print reaches
// every house: the paper prints the moment as an Exchange
// Bulletin whether or not a set stands in the room. What a
// set buys is the moment as it happens: in the week an event
// lands, a house with the era's set standing hears it in the
// room, and the week's notices and the paper's room section
// say so. The moments are the record's own, entire — no
// broadcast is invented here, and where the record carries
// no moment for a stretch the set stands honestly quiet. Of
// the record's twenty-four moments, one — the 1929 panic —
// stands before any set a house could hold; of the
// twenty-three the sets can carry, four stand in the radio's
// years (1932–1945) and nineteen in the television's (1950 on).
//
// The televised market wrap (ruling 3): from the morning the
// register names (November 14, 1966), a house holding Market
// Programming reads the week's wrap in its paper — the list
// summarized as the program summarized it, figured from the
// week's own standings and the week's before: how many names
// advanced, declined, and stood unchanged, and the week's
// largest advance and decline by name. No figure stands in
// the wrap that the packs' own prices did not make.
//
// The fax machine (ruling 5): the arrival rule, standing
// where the documents' own timing stands. No document in
// current play travels by post with a delay the fax could
// retire — offering circulars stand announced ahead of their
// mornings by their records' own leads, venture circulars
// stand inside their windows, and the dating rule (Gregory's
// ruling, Dec 27, 2026) meets every dated paper on its
// Saturday. What the post governs is the firm's attention:
// an announcement reaches a desk silently, to be found when
// the desk is next opened. With a fax machine standing, the
// circulars arrive by wire on the mornings they are sent and
// the week's notices carry their arrival — the offering
// circular on its announcement morning, ahead of its
// offering morning; the venture circular in the wire's form
// of the desk's own arrival line (reconcileVentureBookStep
// reads the same standing through its arrivalsByWire seat).

import { techNodeById } from "../data/techTree";
import {
  dateObjectToIso,
  formatDateMedium,
  formatPercent,
} from "./formatting";
import { getOfferingAnnouncementDate } from "./offeringsAndVentures";
import { techHoldingFor } from "./techTree";
import type {
  GameState,
  LoadedEraData,
  MarketEventRecord,
  WeekNotice,
} from "./types";

/* ==================== THE BROADCAST MOMENTS (Rulings 1–2) ==================== */

/** The medium a room hears a moment on: the wireless in its years, the television in its own. */
export type BroadcastMedium = "radio" | "television";

/** The register morning the radio console first stands (its own availableFrom, read from the register). */
function radioFromIso(): string {
  return techNodeById("radio-console")?.availableFrom ?? "1931-01-01";
}

/** The register morning the television console first stands. */
function televisionFromIso(): string {
  return techNodeById("television-console")?.availableFrom ?? "1950-01-01";
}

/**
 * The medium standing in the room on a morning, or null where
 * no set stands that can carry it. The television is the
 * room's set in its years where one stands; the wireless
 * carries the moments of its own years and keeps carrying
 * them after 1950 in a house the television never reached.
 * The faces ride on their consoles — a face turn requires
 * its console in the register, so the console's standing is
 * the set's standing entire.
 */
export function broadcastMediumFor(
  state: GameState,
  isoDate: string
): BroadcastMedium | null {
  if (
    isoDate >= televisionFromIso() &&
    techHoldingFor(state.techTree, "television-console")
  ) {
    return "television";
  }
  if (
    isoDate >= radioFromIso() &&
    techHoldingFor(state.techTree, "radio-console")
  ) {
    return "radio";
  }
  return null;
}

/** One of the record's public moments, heard in the room on the medium that carried it. */
export interface BroadcastMoment {
  /** The moment's own morning (ISO YYYY-MM-DD). */
  isoDate: string;
  /** The record's title for the moment, entire. */
  title: string;
  /** The record's account of the moment, entire. */
  summary: string;
  /** The medium the room heard it on. */
  medium: BroadcastMedium;
}

/** The moment one pack event makes in the room, or null where no set stands to carry it. */
export function broadcastMomentForEvent(
  state: GameState,
  ev: MarketEventRecord
): BroadcastMoment | null {
  const isoDate = dateObjectToIso(ev.date);
  const medium = broadcastMediumFor(state, isoDate);
  if (!medium) return null;
  return { isoDate, title: ev.title, summary: ev.summary, medium };
}

/**
 * Every moment the room hears in a span of mornings (fromDate
 * exclusive, toDate inclusive — the weekly step's own span),
 * in the order the record dealt them. An empty return is the
 * set standing honestly quiet: the record carries no moment
 * in the span, or no set stands.
 */
export function broadcastMomentsBetween(
  data: LoadedEraData,
  state: GameState,
  fromDate: string,
  toDate: string
): BroadcastMoment[] {
  const moments: BroadcastMoment[] = [];
  for (const ev of data.pack.events) {
    const isoDate = dateObjectToIso(ev.date);
    if (isoDate <= fromDate || isoDate > toDate) continue;
    const moment = broadcastMomentForEvent(state, ev);
    if (moment) moments.push(moment);
  }
  return moments.sort((a, b) => a.isoDate.localeCompare(b.isoDate));
}

/** The moments standing in the week's paper: the span the standing state itself carries, its previous morning to its own. */
export function broadcastMomentsForWeek(
  data: LoadedEraData,
  state: GameState
): BroadcastMoment[] {
  return broadcastMomentsBetween(
    data,
    state,
    state.previousDate,
    state.currentDate
  );
}

/** The week's notice a heard moment stands as, in the room's own terms. */
export function broadcastNoticeText(moment: BroadcastMoment): string {
  return moment.medium === "radio"
    ? `Heard in the room as it happened, on the wireless: ${moment.title}.`
    : `Heard in the room as it happened, on the television: ${moment.title}.`;
}

/* ==================== THE TELEVISED MARKET WRAP (Ruling 3) ==================== */

/** The morning Market Programming's own register entry names: November 14, 1966, read from the register. */
function marketProgrammingFromIso(): string {
  return (
    techNodeById("television-market-programming")?.availableFrom ??
    "1966-11-14"
  );
}

/** One name's standing in the wrap: the company and its week's change, as the program read it. */
export interface WrapExtremum {
  /** The company's name, as the packs carry it. */
  name: string;
  /** The week's change in the standing format (a signed percent of the week's opening count). */
  change: string;
}

/**
 * The televised market wrap for the standing week: the list
 * summarized from the week's own standings — every name
 * standing on the board at the week's close, read against
 * the week's opening — with the week's largest advance and
 * decline named. Every figure is the packs' own prices
 * figured; nothing stands here that the data did not make.
 */
export interface TelevisedMarketWrap {
  /** The week's closing morning the wrap reads (ISO YYYY-MM-DD). */
  date: string;
  /** The names read: standing on the board at the close, with a price at both mornings. */
  companiesRead: number;
  /** The names whose closing count stood above the week's opening count. */
  advanced: number;
  /** The names whose closing count stood below it. */
  declined: number;
  /** The names whose count did not move. */
  unchanged: number;
  /** The week's largest advance, or null where no name advanced. */
  largestAdvance: WrapExtremum | null;
  /** The week's largest decline, or null where no name declined. */
  largestDecline: WrapExtremum | null;
  /** The wrap's lines, as the week's paper prints them. */
  lines: string[];
}

/**
 * The wrap standing for the state's week, or null where it
 * does not stand: the node untaken, the morning before the
 * register's own, or no earlier morning standing to read
 * against. The quote door is the caller's — the market
 * engine's own reading of the packs — so this module keeps
 * no second price book.
 */
export function televisedMarketWrap(
  data: LoadedEraData,
  state: GameState,
  quoteOn: (
    companyID: string,
    isoDate: string
  ) => { count: number } | null
): TelevisedMarketWrap | null {
  if (!techHoldingFor(state.techTree, "television-market-programming")) {
    return null;
  }
  if (state.currentDate < marketProgrammingFromIso()) return null;
  const prevDate = state.previousDate;
  if (!prevDate || prevDate >= state.currentDate) return null;

  const companies = Object.values(data.companiesById).sort((a, b) =>
    a.id.localeCompare(b.id)
  );
  let companiesRead = 0;
  let advanced = 0;
  let declined = 0;
  let unchanged = 0;
  let largestAdvance: (WrapExtremum & { ratio: number }) | null = null;
  let largestDecline: (WrapExtremum & { ratio: number }) | null = null;

  for (const company of companies) {
    const listed =
      dateObjectToIso(company.listingDate) <= state.currentDate &&
      (!company.delisting ||
        company.delisting.cause === "exchangeMove" ||
        dateObjectToIso(company.delisting.date) > state.currentDate);
    if (!listed) continue;
    const closing = quoteOn(company.id, state.currentDate);
    const opening = quoteOn(company.id, prevDate);
    if (!closing || !opening || opening.count <= 0) continue;
    companiesRead += 1;
    const delta = closing.count - opening.count;
    if (delta > 0) {
      advanced += 1;
      const ratio = delta / opening.count;
      if (!largestAdvance || ratio > largestAdvance.ratio) {
        largestAdvance = {
          name: company.name,
          change: formatPercent(delta, opening.count),
          ratio,
        };
      }
    } else if (delta < 0) {
      declined += 1;
      const ratio = delta / opening.count;
      if (!largestDecline || ratio < largestDecline.ratio) {
        largestDecline = {
          name: company.name,
          change: formatPercent(delta, opening.count),
          ratio,
        };
      }
    } else {
      unchanged += 1;
    }
  }

  if (companiesRead === 0) return null;

  const lines: string[] = [
    `The week's list, as the program read it at the close: ${advanced} advanced, ${declined} declined, and ${unchanged} stood unchanged, of the ${companiesRead} names standing on the board.`,
  ];
  if (largestAdvance) {
    lines.push(
      `The week's largest advance: ${largestAdvance.name}, ${largestAdvance.change} on the week.`
    );
  }
  if (largestDecline) {
    lines.push(
      `The week's largest decline: ${largestDecline.name}, ${largestDecline.change} on the week.`
    );
  }

  return {
    date: state.currentDate,
    companiesRead,
    advanced,
    declined,
    unchanged,
    largestAdvance: largestAdvance
      ? { name: largestAdvance.name, change: largestAdvance.change }
      : null,
    largestDecline: largestDecline
      ? { name: largestDecline.name, change: largestDecline.change }
      : null,
    lines,
  };
}

/* ==================== THE FAX MACHINE (Ruling 5) ==================== */

/** Whether the fax machine stands in the office: the standing the wire's arrival rule reads. */
export function faxMachineHeld(state: GameState): boolean {
  return techHoldingFor(state.techTree, "fax-machine") !== null;
}

/**
 * The wire's arrival notices for a span of mornings: with a
 * fax machine standing, each offering circular whose
 * announcement morning falls in the span arrives by wire
 * and stands in the week's notices, ahead of its offering
 * morning. Without the machine, no notice stands — the
 * announcement reaches the desk silently, as it always has.
 * The venture circulars' wire form rides the venture desk's
 * own arrival line (reconcileVentureBookStep's seat), not
 * this one: the desk already speaks their arrival, and the
 * wire changes its form, never its morning.
 */
export function wireArrivalNotices(
  data: LoadedEraData,
  state: GameState,
  fromDate: string,
  toDate: string
): WeekNotice[] {
  if (!faxMachineHeld(state)) return [];
  const notices: WeekNotice[] = [];
  for (const offering of data.offerings) {
    const announceDate = getOfferingAnnouncementDate(offering);
    if (announceDate > fromDate && announceDate <= toDate) {
      notices.push({
        date: announceDate,
        kind: "offering",
        text: `By wire — the circular for ${offering.name} reached the firm on its announcement morning, ahead of the offering morning of ${formatDateMedium(offering.offeringDate)}.`,
      });
    }
  }
  return notices;
}
