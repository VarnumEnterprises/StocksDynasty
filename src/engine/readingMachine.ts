import { dateObjectToIso } from "./formatting";
import { brokerIdOfAccount, rosterOf } from "./staffing";
import { techHoldingFor } from "./techTree";
import type {
  CorporateActionKind,
  GameState,
  LoadedEraData,
} from "./types";

/**
 * The Reading Machine (Tech Remedy Walk, Family 7 — Gregory's
 * ruling, Dec 29, 2026): the register's node carried its own
 * remedy on its face from the day it was ported — "the
 * machine's first pass over the morning's filings, transcripts,
 * and statements, each summary standing with the documents it
 * read named beside it, for the assistant to check against the
 * documents themselves" — and until this build no summary was
 * ever prepared, for any seat, at any price. This module is
 * that first pass, built to the face's own words.
 *
 * What the machine reads. The morning's documents are the
 * documents the packs' record dates to the morning — the week
 * that closed with the standing Saturday: the Morning Paper's
 * new dispatches, the exchange's bulletins, and the companies'
 * filings on the register (the corporate actions standing in
 * the week). The company descriptions stand one to a company
 * for an era, dated to no morning, so they are not a morning's
 * documents and the machine does not read them. A summary is
 * the record's own words and nothing else: a dispatch or a
 * bulletin is read at its first sentence, and a filing is read
 * at the register's own note for it. No sentence is composed
 * here; where a morning carries nothing for the machine to
 * read, the machine is honestly silent.
 *
 * Whose documents a desk reads. A seat serves the desk it
 * stands on (Decisions 190, 222): the seats stand at the
 * room's desks in roster order, the head broker's desk first.
 * A desk's pile is the morning's documents touching the book
 * that stands at that desk — the firm's own holdings at the
 * head desk, and at every desk the holdings of the open
 * accounts standing in that broker's book, key clients and
 * circle members alike, under the one seating discipline
 * (brokerIdOfAccount). A document touching two books is read
 * at the first desk in roster order whose book it touches.
 * A market dispatch or a bulletin, naming no company, stands
 * in the head broker's pile. A document touching no book the
 * house carries is not read: the machine reads the house's
 * paper, not the whole street's. A desk without a seat reads
 * nothing — its pile stands in the paper and on the register,
 * unread by the machine, exactly as it did before the service
 * stood in the catalog.
 *
 * Where the readings stand. The assistant's briefing gains
 * them: the readings are derived from the standing record at
 * the morning asked, so no save carries a field for them and
 * a save written before this build gains them entire at the
 * door. The machine prepares a reading; the assistant checks
 * it against the documents themselves; the broker's hand
 * confirms, as with every instrument in the room (Decision
 * 97's shape stands untouched — nothing here executes, and
 * nothing here advises).
 */

export const READING_MACHINE_NODE_ID = "reading-machine";

export type ReadingMachineDocumentKind = "dispatch" | "bulletin" | "filing";

export interface ReadingMachineReading {
  documentKind: ReadingMachineDocumentKind;
  /**
   * The document named at the reading's head: a dispatch's
   * headline, a bulletin's title, or a filing named by its
   * company and its kind.
   */
  documentName: string;
  /** The morning the document stands on (ISO YYYY-MM-DD). */
  date: string;
  /** The machine's first pass: the record's own words, never a composed sentence. */
  summary: string;
  /** Where the document stands, for the checking the face promises. */
  source: "paper" | "bulletin" | "register";
  /** The company the document names, where it names one. */
  companyName: string | null;
}

export interface ReadingMachineDesk {
  brokerId: string;
  brokerName: string;
  isHeadBroker: boolean;
  readings: ReadingMachineReading[];
}

const FILING_KIND_WORDS: Record<CorporateActionKind, string> = {
  split: "Stock Split",
  stockDividend: "Stock Dividend",
  cashDividend: "Cash Dividend",
  rights: "Rights Offering",
  externalRights: "Rights Offering",
  externalDistribution: "Distribution",
  merger: "Merger",
  nameChange: "Change of Name",
};

/** The first sentence of a record's own text, standing whole where the text carries no sentence break. */
function firstSentence(text: string): string {
  const trimmed = text.trim();
  const match = trimmed.match(/^[\s\S]*?[.!?](?=\s|$)/);
  return (match ? match[0] : trimmed).trim();
}

/**
 * The reading machine's first pass over this morning's
 * documents, dealt to the desks whose seats stand. Desks stand
 * in roster order; a desk with no seat, and a morning with no
 * document for a desk's pile, leave no entry.
 */
export function getReadingMachineReadings(
  data: LoadedEraData,
  state: GameState
): ReadingMachineDesk[] {
  const holding = techHoldingFor(state.techTree, READING_MACHINE_NODE_ID);
  if (!holding || holding.seats <= 0) return [];
  const from = state.previousDate;
  const to = state.currentDate;
  if (!from || from >= to) return [];
  const inWindow = (iso: string) => iso > from && iso <= to;

  const roster = rosterOf(state).brokers;
  if (roster.length === 0) return [];
  const headIndex = Math.max(
    0,
    roster.findIndex((b) => b.isHeadBroker)
  );

  // Each desk's pile, by the book that stands at it.
  const deskCompanies: Array<Set<string>> = roster.map(() => new Set());
  const addHoldings = (
    deskIndex: number,
    holdings: Record<string, { shares: number }>
  ) => {
    for (const [companyId, pos] of Object.entries(holdings)) {
      if (pos.shares > 0) deskCompanies[deskIndex]?.add(companyId);
    }
  };
  addHoldings(headIndex, state.holdings);
  const deskIndexOfAccount = (account: {
    brokerId?: string | null;
  }): number =>
    roster.findIndex((b) => b.id === brokerIdOfAccount(account));
  for (const account of state.clientBook?.keyClients ?? []) {
    if (account.closedDate !== null) continue;
    const idx = deskIndexOfAccount(account);
    if (idx >= 0) addHoldings(idx, account.holdings);
  }
  for (const member of state.circle?.members ?? []) {
    if (member.account.closedDate !== null) continue;
    const idx = deskIndexOfAccount(member.account);
    if (idx >= 0) addHoldings(idx, member.account.holdings);
  }

  const deskForCompany = (companyId: string): number => {
    for (let i = 0; i < roster.length; i++) {
      if (deskCompanies[i]?.has(companyId)) return i;
    }
    return -1;
  };
  const deskForDispatch = (companyIds: string[]): number => {
    for (let i = 0; i < roster.length; i++) {
      if (companyIds.some((id) => deskCompanies[i]?.has(id))) return i;
    }
    return -1;
  };

  const perDesk: Array<ReadingMachineReading[]> = roster.map(() => []);
  const deal = (deskIndex: number, reading: ReadingMachineReading) => {
    if (deskIndex < 0 || deskIndex >= holding.seats) return;
    perDesk[deskIndex]?.push(reading);
  };

  // The Morning Paper's new dispatches.
  for (const item of data.news.items) {
    const iso = dateObjectToIso(item.date);
    if (!inWindow(iso)) continue;
    const companyIds = item.companies ?? [];
    const deskIndex =
      companyIds.length === 0 ? headIndex : deskForDispatch(companyIds);
    if (deskIndex < 0) continue;
    deal(deskIndex, {
      documentKind: "dispatch",
      documentName: item.headline,
      date: iso,
      summary: firstSentence(item.body) || item.headline,
      source: "paper",
      companyName:
        companyIds.length === 1
          ? (data.companiesById[companyIds[0]!]?.name ?? null)
          : null,
    });
  }

  // The exchange's bulletins.
  for (const ev of data.pack.events) {
    const iso = dateObjectToIso(ev.date);
    if (!inWindow(iso)) continue;
    deal(headIndex, {
      documentKind: "bulletin",
      documentName: ev.title,
      date: iso,
      summary: firstSentence(ev.summary) || ev.title,
      source: "bulletin",
      companyName: null,
    });
  }

  // The companies' filings on the register.
  for (const [companyId, actions] of Object.entries(data.actionsById)) {
    const deskIndex = deskForCompany(companyId);
    if (deskIndex < 0) continue;
    const companyName = data.companiesById[companyId]?.name ?? companyId;
    for (const action of actions) {
      const iso = dateObjectToIso(action.date);
      if (!inWindow(iso)) continue;
      // A filing is read at the register's own note and
      // nothing else: an action carrying an empty note renders
      // no reading at all — no composed sentence stands in for
      // words no record wrote (Bug Sweep 2, D-12).
      if (!action.note.trim()) continue;
      deal(deskIndex, {
        documentKind: "filing",
        documentName: `${companyName} — ${FILING_KIND_WORDS[action.kind]}`,
        date: iso,
        summary: action.note.trim(),
        source: "register",
        companyName,
      });
    }
  }

  const desks: ReadingMachineDesk[] = [];
  for (let i = 0; i < roster.length; i++) {
    const readings = perDesk[i] ?? [];
    if (readings.length === 0) continue;
    readings.sort(
      (a, b) =>
        a.date.localeCompare(b.date) ||
        a.documentName.localeCompare(b.documentName)
    );
    const broker = roster[i]!;
    desks.push({
      brokerId: broker.id,
      brokerName: broker.name,
      isHeadBroker: broker.isHeadBroker,
      readings,
    });
  }
  return desks;
}
