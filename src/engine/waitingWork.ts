import { getPendingKeyClientOrdersCount } from "./clientBook";
import {
  getOfferingStandingOnDate,
  getOpenVentureCirculars,
  getStandingVentureElections,
} from "./offeringsAndVentures";
import type { GameState, LoadedEraData } from "./types";

/**
 * The one tray count (Bug Sweep 2, B-3/D-2/D-3 — Gregory's
 * ruling, Dec 29, 2026): every surface that counts the work
 * standing waiting in the message tray reads this one reader,
 * so the office badge, the assistant's drawer, and her report
 * can never disagree about the same tray on the same morning.
 *
 * The waiting work, in the tray's own terms: the signed
 * key-client orders standing pending in the Client Book, the
 * venture circulars standing open, the venture elections
 * standing unanswered (Decision 113's pending stage, read off
 * getStandingVentureElections), and the new issues standing
 * open (the offering standing's own "open" reading, the same
 * predicate the office badge has always counted). Each part
 * is read off its own book's engine reader — no surface
 * re-derives any of them.
 */
export interface WaitingWork {
  /** Every item standing waiting in the tray, the parts summed. */
  total: number;
  /** Signed key-client orders standing pending. */
  clientOrders: number;
  /** Venture circulars standing open. */
  ventureCirculars: number;
  /** Venture elections standing unanswered. */
  elections: number;
  /** New issues standing open. */
  newIssues: number;
}

/** The work standing waiting in the message tray on the morning the house stands on. */
export function waitingWorkFor(
  state: GameState,
  data: LoadedEraData
): WaitingWork {
  const clientOrders = state.clientBook
    ? getPendingKeyClientOrdersCount(state.clientBook)
    : 0;
  const ventureCirculars = getOpenVentureCirculars(
    data.ventureCatalog,
    state.ventureBook,
    state.currentDate
  ).length;
  const elections = getStandingVentureElections(
    data,
    state.ventureBook
  ).length;
  const newIssues = data.offerings.filter(
    (offering) =>
      getOfferingStandingOnDate(
        offering,
        state.newIssuesBook,
        state.currentDate
      ) === "open"
  ).length;
  return {
    total: clientOrders + ventureCirculars + elections + newIssues,
    clientOrders,
    ventureCirculars,
    elections,
    newIssues,
  };
}
