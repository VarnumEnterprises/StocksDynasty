import { dateObjectToIso, formatDateMedium, formatMoney } from "./formatting";
import type {
  GameState,
  HoldingPosition,
  LedgerEntry,
  LoadedEraData,
  NewIssuesBookState,
  OfferingDecisionRecord,
  OfferingRecord,
  VentureBookState,
  VentureCatalogRecord,
  VentureCatalogStage,
  VentureElectionRecord,
  VentureHoldingRecord,
  VenturePendingPledge,
  WeekNotice,
} from "./types";

/* ==================== DATE HELPERS ==================== */

function shiftIsoDays(isoDate: string, deltaDays: number): string {
  const [y, m, d] = isoDate.split("-").map(Number);
  const dt = new Date(Date.UTC(y ?? 1926, (m ?? 1) - 1, d ?? 1));
  dt.setUTCDate(dt.getUTCDate() + deltaDays);
  const ny = dt.getUTCFullYear();
  const nm = String(dt.getUTCMonth() + 1).padStart(2, "0");
  const nd = String(dt.getUTCDate()).padStart(2, "0");
  return `${ny}-${nm}-${nd}`;
}

export function getOfferingAnnouncementDate(offering: OfferingRecord): string {
  return shiftIsoDays(offering.offeringDate, -offering.announcementLeadDays);
}

/**
 * The meeting Saturday of a dated record (Gregory's ruling,
 * Dec 27, 2026): the game clock stands only on Saturdays, so a
 * record whose dated morning is not a Saturday is met at the
 * first Saturday on or after its date. The record's stated date
 * never changes — only the morning the clock meets it on. A
 * Saturday input returns itself.
 */
export function nextStandingSaturday(isoDate: string): string {
  const [y, m, d] = isoDate.split("-").map(Number);
  const dt = new Date(Date.UTC(y ?? 1926, (m ?? 1) - 1, d ?? 1));
  const advance = (6 - dt.getUTCDay() + 7) % 7;
  return shiftIsoDays(isoDate, advance);
}

/* ==================== NEW ISSUES POPULATION (Decisions 231–240; Step 9 — Population Provenance) ==================== */

/**
 * The desk's population is data: the offering records the packs
 * themselves carry, converted from the pack schema by
 * convertPackOffering below — and nothing else. No offering is
 * authored, aligned, or synthesized in engine code (the retired
 * synthesized desk stands in legacyTerms.ts as terms of record
 * for old saves alone). An era whose pack carries no offering
 * records stands with an empty desk: the verified population
 * fills era by era as the Data research lands (Decision 240),
 * and the trial packs carry exactly two records — Varnum
 * Enterprises in Era 6 and MCK Records in Era 8.
 */
export function convertPackOfferings(raw: unknown): OfferingRecord[] {
  if (!Array.isArray(raw)) return [];
  const offerings: OfferingRecord[] = [];
  for (const entry of raw) {
    const converted = convertPackOffering(entry);
    if (converted) offerings.push(converted);
  }
  return offerings.sort((a, b) => a.offeringDate.localeCompare(b.offeringDate));
}

/**
 * Converts one offering record as the compiled packs carry it
 * (the pack schema: DateObject dates, a population kind, and a
 * sizing form) into this build's OfferingRecord shape. The trial
 * packs carry exactly two such records — Varnum Enterprises in
 * Era 6 and MCK Records in Era 8, both roster arrivals on a fixed
 * ticket — and the century loader (Step 4 — Era Progression)
 * seats them on the desk through this one conversion, figures
 * and dates untouched.
 */
export function convertPackOffering(raw: unknown): OfferingRecord | null {
  if (!raw || typeof raw !== "object") return null;
  const r = raw as Record<string, unknown>;
  const dateIso = (v: unknown): string | null => {
    if (typeof v === "string") return v;
    if (v && typeof v === "object") {
      const d = v as { year?: number; month?: number; day?: number };
      if (
        typeof d.year === "number" &&
        typeof d.month === "number" &&
        typeof d.day === "number"
      ) {
        return dateObjectToIso({ year: d.year, month: d.month, day: d.day });
      }
    }
    return null;
  };
  const offeringDate = dateIso(r.offeringDate);
  if (!offeringDate || typeof r.id !== "string") return null;
  const allotted =
    typeof r.allottedShares === "number" ? r.allottedShares : 50;
  return {
    id: r.id,
    name: typeof r.name === "string" ? r.name : r.id,
    tradeLine: typeof r.tradeLine === "string" ? r.tradeLine : "",
    companyID: typeof r.companyID === "string" ? r.companyID : null,
    populationKind: "roster",
    completes: r.completes !== false,
    offeringPriceCents:
      typeof r.offeringPriceCents === "number" ? r.offeringPriceCents : 0,
    allotment: { kind: "fixed", shares: allotted },
    roleLabel: typeof r.role === "string" ? r.role : "Participant",
    announcementLeadDays:
      typeof r.announcementLeadDays === "number" ? r.announcementLeadDays : 0,
    offeringDate,
    firstTradingDate: dateIso(r.firstTradingDate),
    withdrawalDate: null,
    withdrawalNote: null,
    dateStanding: r.dateStanding === "bounded" ? "bounded" : "exact",
    dateStandingNote: null,
    sourceNote: typeof r.sourceNote === "string" ? r.sourceNote : "",
  };
}

/* ==================== VENTURE CATALOG REGISTERS (Strictly Separate per Decision 232; Step 9 — Population Provenance) ==================== */

/**
 * The Venture Desk's population is data: the settled per-era
 * venture registers (public/data/eraN-ventures.json), ported
 * entire from the research catalogs as carried in the Flutter
 * reference tree (app-wiring/lib/venture_catalog.dart) and
 * normalized here into the desk's record shape. No circular is
 * authored in engine code (the retired ten-record catalog stands
 * in legacyTerms.ts as terms of record for old saves alone).
 *
 * The normalization is a translation of form, never of figures:
 * a fees stage carries its fee as the amount (its value-after
 * equals the ticket entire, as the register's own census
 * confirms); a mark carries its value-after as the standing it
 * sets; a final outcome carries its value-after as the amount it
 * credits whole. The Young Loan's last stage carries the word
 * "Closed" in the register, and it alone takes the desk's
 * closing form: the record closes at its carried mark, no cash
 * booked (Decision 181). Stage labels are derived from the
 * register's own words — the stage's own word where it carries
 * one, else its kind's standing phrase — with its month and
 * year. Peru's election (Decision 113) is carried in the data
 * entire, and the desk's election machinery (below) presents
 * it: a stage carrying an election does not land unanswered.
 *
 * One register record is not dealt to the desk: a record whose
 * ticket stands at zero (Era 2's private-placement-unseen) is
 * not an offer the desk makes — the source's own band reads
 * such records out the same way (allottedCents > 0). It stands
 * in its register file entire; the desk simply never deals it.
 *
 * Ruling R-3's three open foreign obligations — Peru, the
 * German municipal loan, the Young Loan — carry forward at
 * their December 1936 marks, exactly as the research names
 * them; no other record takes the flag.
 */
const VENTURE_CARRY_FORWARD_IDS = new Set([
  "republic-of-peru",
  "german-municipal-loan",
  "young-loan",
]);

const VENTURE_STAGE_KIND_LABELS: Record<string, string> = {
  feesAtClosing: "Fees at Closing",
  interimMark: "Interim Mark",
  finalOutcome: "Final Outcome",
};

const MONTH_ABBREVIATIONS = [
  "Jan", "Feb", "Mar", "Apr", "May", "Jun",
  "Jul", "Aug", "Sep", "Oct", "Nov", "Dec",
];

function ventureStageLabel(
  kindWord: string,
  stageWord: string | null,
  isoDate: string
): string {
  const [year, month] = isoDate.split("-").map(Number);
  const when = `${MONTH_ABBREVIATIONS[(month ?? 1) - 1] ?? "Jan"} ${year ?? ""}`.trim();
  if (stageWord === "Closed") {
    return `The Record Closed at Its Carried Mark · ${when}`;
  }
  return `${stageWord ?? kindWord} · ${when}`;
}

interface VentureRegisterStage {
  kind: string;
  date: string;
  valueAfterCents: number;
  feeCents: number;
  note: string;
  stageWord?: string;
  election?: {
    offerCopy: string;
    takenValueCents: number;
    takenNote: string;
  };
}

export function normalizeVentureCatalog(
  raw: unknown,
  era: number
): VentureCatalogRecord[] {
  const file = (raw ?? {}) as { records?: unknown[] };
  const list = Array.isArray(raw) ? raw : (file.records ?? []);
  const records: VentureCatalogRecord[] = [];
  for (const entry of list) {
    const r = (entry ?? {}) as Record<string, unknown>;
    const id = typeof r.id === "string" ? r.id : "";
    if (!id) continue;
    const allottedCents =
      typeof r.allottedCents === "number" ? r.allottedCents : 0;
    if (allottedCents <= 0) continue; // Not an offer the desk makes (above).
    const rawStages = Array.isArray(r.stages) ? r.stages : [];
    const stages = rawStages.map((entryStage, idx) => {
      const s = (entryStage ?? {}) as unknown as VentureRegisterStage;
      const kindWord = VENTURE_STAGE_KIND_LABELS[s.kind] ?? "Interim Mark";
      const stageWord = typeof s.stageWord === "string" ? s.stageWord : null;
      const base = {
        id: `${id}-s${idx + 1}`,
        date: s.date,
        label: ventureStageLabel(kindWord, stageWord, s.date),
        note: typeof s.note === "string" && s.note !== "" ? s.note : undefined,
        stageWord: stageWord ?? undefined,
        election: s.election
          ? {
              offerCopy: s.election.offerCopy,
              takenValueCents: s.election.takenValueCents,
              takenNote: s.election.takenNote,
            }
          : undefined,
      };
      if (s.kind === "feesAtClosing") {
        return { ...base, kind: "fees" as const, amountCents: s.feeCents };
      }
      if (s.kind === "finalOutcome") {
        return { ...base, kind: "outcome" as const, amountCents: s.valueAfterCents };
      }
      if (stageWord === "Closed") {
        return { ...base, kind: "closing" as const, amountCents: s.valueAfterCents };
      }
      return { ...base, kind: "mark" as const, amountCents: s.valueAfterCents };
    });
    records.push({
      id,
      title: typeof r.name === "string" ? r.name : id,
      instrumentLine:
        typeof r.instrumentLine === "string" ? r.instrumentLine : "",
      era,
      offerDate: typeof r.offerDate === "string" ? r.offerDate : "",
      closingDate: typeof r.closingDate === "string" ? r.closingDate : "",
      allottedCents,
      roleLabel:
        typeof r.roleConferred === "string" ? r.roleConferred : "Participant",
      summary: typeof r.offerCopy === "string" ? r.offerCopy : "",
      sourceNote: typeof r.citation === "string" ? r.citation : "",
      stages,
      carriesIntoNextEra: VENTURE_CARRY_FORWARD_IDS.has(id) || undefined,
      catalogRef: typeof r.catalogRef === "string" ? r.catalogRef : undefined,
      offerStanding:
        typeof r.offerStanding === "string" ? r.offerStanding : undefined,
      outcomeStanding:
        typeof r.outcomeStanding === "string" ? r.outcomeStanding : undefined,
    });
  }
  return records;
}

/* ==================== EMPTY BOOK SEEDS ==================== */

export function createEmptyNewIssuesBook(openingDate: string): NewIssuesBookState {
  return {
    decisions: [],
    lastReconciledDate: openingDate,
  };
}

/**
 * Dec 24 Venture Opening Fix: Founding holds ZERO ventures.
 */
export function createEmptyVentureBook(openingDate: string): VentureBookState {
  return {
    holdings: [],
    pendingPledges: [],
    passedIds: [],
    lastReconciledDate: openingDate,
    cumulativeFeesCollectedCents: 0,
    cumulativeOutcomesSettledCents: 0,
  };
}

/* ==================== NEW ISSUES DESK QUERIES & ACTIONS ==================== */

export type OfferingStandingKind =
  | "unannounced"
  | "standingAhead"
  | "open"
  | "held"
  | "offRosterActive"
  | "withdrawn"
  | "settled"
  | "lapsed";

export function getOfferingDecision(
  book: NewIssuesBookState,
  offeringID: string,
  bookKey: string
): OfferingDecisionRecord | null {
  return (
    book.decisions.find(
      (d) => d.offeringID === offeringID && d.bookKey === bookKey
    ) ?? null
  );
}

export function getOfferingStandingOnDate(
  offering: OfferingRecord,
  book: NewIssuesBookState,
  currentDate: string
): OfferingStandingKind {
  const announceDate = getOfferingAnnouncementDate(offering);
  if (currentDate < announceDate) return "unannounced";

  // Withdrawal is checked ahead of every other standing (Decision 238)
  if (
    !offering.completes &&
    offering.withdrawalDate &&
    currentDate >= offering.withdrawalDate
  ) {
    return "withdrawn";
  }

  const takenAny = book.decisions.some(
    (d) => d.offeringID === offering.id && d.action === "taken"
  );

  if (currentDate < offering.offeringDate) {
    return "standingAhead";
  }

  // The offering morning, for clock purposes, is the record's
  // meeting Saturday (Gregory's ruling, Dec 27, 2026): a Friday
  // offering — both of the packs' real offerings are Fridays —
  // stands open on the Saturday that follows, which is the
  // morning its own firstTradingDate names. A Saturday current
  // date before that morning is before the offering date itself
  // (the branch above), so no morning falls between.
  if (currentDate === nextStandingSaturday(offering.offeringDate)) {
    return "open";
  }

  // After offering morning
  if (offering.populationKind === "roster") {
    if (
      takenAny &&
      offering.firstTradingDate &&
      currentDate < offering.firstTradingDate
    ) {
      return "held";
    }
    if (
      takenAny &&
      offering.firstTradingDate &&
      currentDate >= offering.firstTradingDate
    ) {
      return "settled";
    }
    return "lapsed";
  }

  if (offering.populationKind === "offRoster") {
    const firmDec = getOfferingDecision(book, offering.id, "firm");
    if (firmDec?.action === "taken") {
      return firmDec.settled ? "settled" : "offRosterActive";
    }
    return "lapsed";
  }

  // Never-completes offering between offeringDate and withdrawalDate
  return takenAny ? "held" : "lapsed";
}

/**
 * Decision 239 Second Seat: Company order-ticket offering standing line.
 * Never reveals any offering before its own announcement morning.
 */
export function getCompanyOfferingStandingLine(
  data: LoadedEraData,
  state: GameState,
  companyID: string
): string | null {
  // The desk's standing population first; a taken standing whose
  // offering has left the population still speaks from the terms
  // it carries in the save (Step 9).
  const offering =
    data.offerings.find((o) => o.companyID === companyID) ??
    state.newIssuesBook.decisions.find(
      (d) => d.action === "taken" && d.offering?.companyID === companyID
    )?.offering;
  if (!offering) return null;

  const standing = getOfferingStandingOnDate(
    offering,
    state.newIssuesBook,
    state.currentDate
  );
  if (standing === "unannounced") return null;

  const firmDec = getOfferingDecision(state.newIssuesBook, offering.id, "firm");
  switch (standing) {
    case "standingAhead":
      return `New Issue Announced: Offering morning ${formatDateMedium(offering.offeringDate)} at ${formatMoney(offering.offeringPriceCents)} per share; first trading ${offering.firstTradingDate ? formatDateMedium(offering.firstTradingDate) : "to be set"}.`;
    case "open":
      return `New Issue Open This Morning at ${formatMoney(offering.offeringPriceCents)} per share on The New Issues Desk.`;
    case "held":
      return firmDec?.action === "taken"
        ? `New Issue Allotment Held: ${firmDec.shares} shares subscribed at ${formatMoney(offering.offeringPriceCents)} per share; first trading ${offering.firstTradingDate ? formatDateMedium(offering.firstTradingDate) : "ahead"}.`
        : `New Issue subscribed awaiting first trading on ${offering.firstTradingDate ? formatDateMedium(offering.firstTradingDate) : "the board"}.`;
    case "settled":
      return firmDec?.action === "taken"
        ? `Come to Market: Firm allotment of ${firmDec.shares} shares seated at ${formatMoney(offering.offeringPriceCents)} per share on ${offering.firstTradingDate ? formatDateMedium(offering.firstTradingDate) : "opening morning"}.`
        : `Come to Market on ${offering.firstTradingDate ? formatDateMedium(offering.firstTradingDate) : "its opening morning"}.`;
    case "withdrawn":
      return "New Issue Withdrawn: The offering did not complete; all subscriptions returned entire.";
    default:
      return null;
  }
}

/**
 * Decision 231, 235, 236, 98:
 * Take or Pass an open offering on its offering morning for either "firm"
 * or a specific open Key Client Account (strict money wall in both directions).
 */
export function decideOfferingAllotment(
  data: LoadedEraData,
  state: GameState,
  offeringID: string,
  bookKey: string,
  take: boolean,
  requestedShares?: number
): { state: GameState; ok: boolean; message: string } {
  const offering = data.offerings.find((o) => o.id === offeringID);
  if (!offering) {
    return { state, ok: false, message: "That offering is not on the desk." };
  }

  const standing = getOfferingStandingOnDate(
    offering,
    state.newIssuesBook,
    state.currentDate
  );
  if (standing !== "open") {
    return {
      state,
      ok: false,
      message: "Allotment decisions may be taken only on the offering morning.",
    };
  }

  const existing = getOfferingDecision(state.newIssuesBook, offeringID, bookKey);
  if (existing) {
    return {
      state,
      ok: false,
      message: "A decision already stands recorded for this book on this offering.",
    };
  }

  if (offering.populationKind === "offRoster" && bookKey !== "firm") {
    return {
      state,
      ok: false,
      message:
        "Off-roster staged participations are carried on the firm book alone.",
    };
  }

  if (!take) {
    const passRec: OfferingDecisionRecord = {
      offeringID,
      bookKey,
      action: "passed",
      decisionDate: state.currentDate,
      shares: 0,
      costCents: 0,
      settled: true,
      refunded: false,
      landedStageIds: [],
      feesCollectedCents: 0,
      standingValueCents: 0,
    };
    return {
      state: {
        ...state,
        newIssuesBook: {
          ...state.newIssuesBook,
          decisions: [...state.newIssuesBook.decisions, passRec],
        },
      },
      ok: true,
      message: `Passed on ${offering.name} (${bookKey === "firm" ? "Firm Book" : "Client Book"}).`,
    };
  }

  // A roster offering whose first trading morning is not yet
  // named can never seat what it sells: the seating reads the
  // date, and no machinery names it later (bug sweep, Dec 28,
  // 2026 — the suspicion settled by probe: such an offering
  // stood "open" on its morning, took the subscription, and
  // read "lapsed" for the century with the money out). The
  // desk takes no subscription it cannot seat; a pass stands
  // as it always has.
  if (offering.populationKind === "roster" && !offering.firstTradingDate) {
    return {
      state,
      ok: false,
      message: `The desk takes no subscription on ${offering.name}: its first trading morning is not yet named, and a subscription the desk cannot seat is not taken.`,
    };
  }

  // Determine exact share count from fixed ticket or offer range
  let shares: number;
  if (offering.allotment.kind === "fixed") {
    shares = offering.allotment.shares;
  } else {
    const raw = requestedShares ?? offering.allotment.minShares;
    if (
      !Number.isInteger(raw) ||
      raw < offering.allotment.minShares ||
      raw > offering.allotment.maxShares
    ) {
      return {
        state,
        ok: false,
        message: `Select between ${offering.allotment.minShares} and ${offering.allotment.maxShares} shares for this offering.`,
      };
    }
    shares = raw;
  }

  const costCents = shares * offering.offeringPriceCents;

  // Firm Book take
  if (bookKey === "firm") {
    if (state.cashCents < costCents) {
      return {
        state,
        ok: false,
        message: `Firm cash (${formatMoney(state.cashCents)}) is below the ${formatMoney(costCents)} allotment cost.`,
      };
    }
    const dec: OfferingDecisionRecord = {
      offeringID,
      bookKey: "firm",
      action: "taken",
      decisionDate: state.currentDate,
      shares,
      costCents,
      settled: false,
      refunded: false,
      landedStageIds: [],
      feesCollectedCents: 0,
      standingValueCents: costCents,
      offering: {
        ...offering,
        stages: offering.stages?.map((s) => ({ ...s })),
      },
    };
    const entry: LedgerEntry = {
      id: `ipo-take-firm-${offeringID}-${state.currentDate}`,
      date: state.currentDate,
      category: "venture",
      summary: `Subscribed firm allotment in ${offering.name}: ${shares} shares at ${formatMoney(offering.offeringPriceCents)} (${formatMoney(costCents)}).`,
      cashDeltaCents: -costCents,
    };
    return {
      state: {
        ...state,
        cashCents: state.cashCents - costCents,
        history: [entry, ...state.history],
        newIssuesBook: {
          ...state.newIssuesBook,
          decisions: [...state.newIssuesBook.decisions, dec],
        },
      },
      ok: true,
      message: `Firm Book allotment taken: ${shares} shares of ${offering.name} (${formatMoney(costCents)}).`,
    };
  }

  // Key Client Book take (Decision 236 & Decision 98 strict wall)
  const clientIdx = state.clientBook.keyClients.findIndex(
    (c) => c.id === bookKey
  );
  if (clientIdx < 0) {
    return { state, ok: false, message: "Client account not found." };
  }
  const acct = state.clientBook.keyClients[clientIdx]!;
  if (acct.closedDate !== null) {
    return {
      state,
      ok: false,
      message: "Closed client accounts cannot subscribe to new issues.",
    };
  }
  if (acct.cashCents < costCents) {
    return {
      state,
      ok: false,
      message: `Client account holds ${formatMoney(acct.cashCents)}, below the ${formatMoney(costCents)} allotment.`,
    };
  }

  const dec: OfferingDecisionRecord = {
    offeringID,
    bookKey,
    action: "taken",
    decisionDate: state.currentDate,
    shares,
    costCents,
    settled: false,
    refunded: false,
    landedStageIds: [],
    feesCollectedCents: 0,
    standingValueCents: costCents,
    offering: {
      ...offering,
      stages: offering.stages?.map((s) => ({ ...s })),
    },
  };

  const clientEntry: LedgerEntry = {
    id: `ipo-take-${bookKey}-${offeringID}-${state.currentDate}`,
    date: state.currentDate,
    category: "client",
    summary: `Subscribed client allotment in ${offering.name}: ${shares} shares at ${formatMoney(offering.offeringPriceCents)} (${formatMoney(costCents)}).`,
    cashDeltaCents: -costCents,
  };

  const nextKeyClients = [...state.clientBook.keyClients];
  nextKeyClients[clientIdx] = {
    ...acct,
    cashCents: acct.cashCents - costCents,
    history: [clientEntry, ...acct.history],
  };

  return {
    state: {
      ...state,
      clientBook: {
        ...state.clientBook,
        keyClients: nextKeyClients,
      },
      newIssuesBook: {
        ...state.newIssuesBook,
        decisions: [...state.newIssuesBook.decisions, dec],
      },
    },
    ok: true,
    message: `Client Book allotment taken in ${offering.name} (${shares} shares, ${formatMoney(costCents)} from segregated client funds).`,
  };
}

/**
 * Reconciles all New Issues Desk settlements between fromDate (exclusive) and toDate (inclusive):
 * - Withdrawn offerings refund 100% to the exact purse that took them (Decision 238)
 * - Roster offerings seat taken shares into firm or client holdings on firstTradingDate (Decision 233)
 * - Off-roster offerings land fees, marks, and final outcomes on their dates (Decision 232)
 */
export function reconcileNewIssuesStep(
  data: LoadedEraData,
  book: NewIssuesBookState,
  firmCashIn: number,
  firmHoldingsIn: Record<string, HoldingPosition>,
  keyClientsIn: GameState["clientBook"]["keyClients"],
  fromDate: string,
  toDate: string
): {
  book: NewIssuesBookState;
  firmCashCents: number;
  firmHoldings: Record<string, HoldingPosition>;
  keyClients: GameState["clientBook"]["keyClients"];
  firmEntries: LedgerEntry[];
  notices: WeekNotice[];
} {
  let firmCashCents = firmCashIn;
  const firmHoldings: Record<string, HoldingPosition> = Object.fromEntries(
    Object.entries(firmHoldingsIn).map(([k, v]) => [k, { ...v }])
  );
  const keyClients = keyClientsIn.map((c) => ({
    ...c,
    holdings: Object.fromEntries(
      Object.entries(c.holdings).map(([k, v]) => [k, { ...v }])
    ),
    history: [...c.history],
  }));
  const firmEntries: LedgerEntry[] = [];
  const notices: WeekNotice[] = [];

  // Announce newly opening offerings this morning. The desk
  // opens on the meeting Saturday (the Dec 27, 2026 dating rule),
  // and the notice stands in that morning's paper: it is dated
  // the step's own morning, not the record's Friday (bug sweep,
  // Dec 28, 2026 — the notice claimed "this morning" under
  // Friday's date).
  for (const offering of data.offerings) {
    if (offering.offeringDate > fromDate && offering.offeringDate <= toDate) {
      notices.push({
        date: toDate,
        kind: "offering",
        text: `New Issue Open This Morning on The New Issues Desk: ${offering.name} at ${formatMoney(offering.offeringPriceCents)} per share.`,
      });
    }
  }

  const nextDecisions = book.decisions.map((orig) => {
    const dec = { ...orig, landedStageIds: [...orig.landedStageIds] };
    if (dec.action !== "taken" || dec.settled) return dec;

    // A taken standing settles on the terms it carries in the
    // save (Step 9); the desk's standing population serves only
    // standings that carry none.
    const offering =
      dec.offering ?? data.offerings.find((o) => o.id === dec.offeringID);
    if (!offering) return dec;

    // A client account that has closed since its take stands
    // frozen entire (the take door refuses closed accounts, and
    // the settlement must not move money or shares into one —
    // bug sweep, Dec 28, 2026): neither the refund nor the
    // seating below lands in it, and the decision stands
    // unsettled on its own record, as a closed circle member's
    // positions stand unreconciled.
    const clientAcct =
      dec.bookKey === "firm"
        ? null
        : keyClients.find((c) => c.id === dec.bookKey) ?? null;
    if (clientAcct && clientAcct.closedDate !== null) {
      return dec;
    }

    // 1. Check withdrawal first (Decision 238: full refund, zero loss)
    if (
      !offering.completes &&
      offering.withdrawalDate &&
      offering.withdrawalDate <= toDate &&
      !dec.refunded
    ) {
      dec.refunded = true;
      dec.settled = true;
      dec.standingValueCents = 0;

      if (dec.bookKey === "firm") {
        firmCashCents += dec.costCents;
        const text = `Withdrawn Offering Refund: ${offering.name} did not complete; ${formatMoney(dec.costCents)} returned entire to firm cash.`;
        firmEntries.push({
          id: `ipo-refund-firm-${offering.id}-${toDate}`,
          date: toDate,
          category: "venture",
          summary: text,
          cashDeltaCents: dec.costCents,
        });
        notices.push({ date: toDate, kind: "offering", text });
      } else {
        const cIdx = keyClients.findIndex((c) => c.id === dec.bookKey);
        if (cIdx >= 0) {
          const acct = keyClients[cIdx]!;
          acct.cashCents += dec.costCents;
          acct.history.unshift({
            id: `ipo-refund-${acct.id}-${offering.id}-${toDate}`,
            date: toDate,
            category: "client",
            summary: `Withdrawn Offering Refund: ${offering.name} did not complete; ${formatMoney(dec.costCents)} returned entire to client account.`,
            cashDeltaCents: dec.costCents,
          });
          notices.push({
            date: toDate,
            kind: "offering",
            text: `${offering.name} withdrawn: ${formatMoney(dec.costCents)} refunded entire to segregated client account.`,
          });
        }
      }
      return dec;
    }

    // 2. Roster offering seats shares on firstTradingDate (Decision 233)
    if (
      offering.populationKind === "roster" &&
      offering.companyID &&
      offering.firstTradingDate &&
      offering.firstTradingDate <= toDate
    ) {
      dec.settled = true;
      if (dec.bookKey === "firm") {
        const cur = firmHoldings[offering.companyID] ?? {
          shares: 0,
          totalCostBasisCents: 0,
        };
        cur.shares += dec.shares;
        cur.totalCostBasisCents += dec.costCents;
        firmHoldings[offering.companyID] = cur;
        const text = `New Issue Seated: ${dec.shares} shares of ${offering.name} entered firm holdings at ${formatMoney(offering.offeringPriceCents)} per share.`;
        firmEntries.push({
          id: `ipo-seat-firm-${offering.id}-${toDate}`,
          date: toDate,
          category: "trade",
          summary: text,
          cashDeltaCents: 0,
        });
        notices.push({ date: toDate, kind: "offering", text });
      } else {
        const cIdx = keyClients.findIndex((c) => c.id === dec.bookKey);
        if (cIdx >= 0) {
          const acct = keyClients[cIdx]!;
          const cur = acct.holdings[offering.companyID] ?? {
            shares: 0,
            totalCostBasisCents: 0,
          };
          cur.shares += dec.shares;
          cur.totalCostBasisCents += dec.costCents;
          acct.holdings[offering.companyID] = cur;
          acct.history.unshift({
            id: `ipo-seat-${acct.id}-${offering.id}-${toDate}`,
            date: toDate,
            category: "client",
            summary: `New Issue Seated: ${dec.shares} shares of ${offering.name} placed into client holdings at ${formatMoney(offering.offeringPriceCents)} per share.`,
            cashDeltaCents: 0,
          });
          notices.push({
            date: toDate,
            kind: "offering",
            text: `Client New Issue Seated: ${dec.shares} shares of ${offering.name} now trade on the board.`,
          });
        }
      }
      return dec;
    }

    // 3. Off-roster staged participation (Firm Book alone)
    if (
      offering.populationKind === "offRoster" &&
      dec.bookKey === "firm" &&
      offering.stages
    ) {
      for (const stage of offering.stages) {
        if (
          stage.date <= toDate &&
          !dec.landedStageIds.includes(stage.id)
        ) {
          dec.landedStageIds.push(stage.id);
          if (stage.kind === "fees") {
            firmCashCents += stage.amountCents;
            dec.feesCollectedCents += stage.amountCents;
            const text = `${offering.name} — ${stage.label}: ${formatMoney(stage.amountCents)} credited to firm cash.`;
            firmEntries.push({
              id: `ipo-stage-${offering.id}-${stage.id}`,
              date: stage.date,
              category: "venture",
              summary: text,
              cashDeltaCents: stage.amountCents,
            });
            notices.push({ date: stage.date, kind: "offering", text });
          } else if (stage.kind === "mark") {
            dec.standingValueCents = stage.amountCents;
            notices.push({
              date: stage.date,
              kind: "offering",
              text: `${offering.name} — ${stage.label}: standing valuation set to ${formatMoney(stage.amountCents)}.`,
            });
          } else if (stage.kind === "outcome") {
            firmCashCents += stage.amountCents;
            dec.standingValueCents = stage.amountCents;
            dec.settled = true;
            const text = `${offering.name} — ${stage.label}: ${formatMoney(stage.amountCents)} paid to firm cash.`;
            firmEntries.push({
              id: `ipo-stage-${offering.id}-${stage.id}`,
              date: stage.date,
              category: "venture",
              summary: text,
              cashDeltaCents: stage.amountCents,
            });
            notices.push({ date: stage.date, kind: "offering", text });
          }
        }
      }
    }

    return dec;
  });

  return {
    book: {
      decisions: nextDecisions,
      lastReconciledDate: toDate,
    },
    firmCashCents,
    firmHoldings,
    keyClients,
    firmEntries,
    notices,
  };
}

/* ==================== STAGED VENTURE DESK & LEDGER (Decisions 49–77a) ==================== */

/**
 * Whether a venture circular stands open on a morning: inside
 * its window [offerDate, closingDate), or — where the window
 * holds no Saturday at all — on its meeting Saturday (Gregory's
 * ruling, Dec 27, 2026). The desk list and the acceptance gate
 * read this one predicate so the two can never drift. Where the
 * window does hold a Saturday, the meeting Saturday already
 * stands inside it, so the second clause fills the gap alone.
 */
export function ventureCircularOpenOn(
  record: VentureCatalogRecord,
  currentDate: string
): boolean {
  if (currentDate >= record.offerDate && currentDate < record.closingDate) {
    return true;
  }
  return currentDate === nextStandingSaturday(record.offerDate);
}

export function getOpenVentureCirculars(
  catalog: VentureCatalogRecord[],
  book: VentureBookState,
  currentDate: string
): VentureCatalogRecord[] {
  const decidedIds = new Set([
    ...book.holdings.map((h) => h.ventureID),
    ...(book.pendingPledges ?? []).map((p) => p.ventureID),
    ...book.passedIds,
  ]);
  return catalog.filter(
    (v) => !decidedIds.has(v.id) && ventureCircularOpenOn(v, currentDate)
  );
}

/**
 * Whether the house holds the TWX Teletypewriter Exchange (Family
 * 6 — the Messages, Gregory's ruling, Dec 29, 2026): written orders
 * and confirmations at the speed of a call, the paper already made
 * (Decision 213). Read off the tree's holdings directly, as the
 * wire's connection standing is read in the instruments book.
 */
export function twxTeletypewriterHeld(state: GameState): boolean {
  return (state.techTree?.holdings ?? []).some((h) => h.nodeId === "twx");
}

/** The holding a taken circular seats, its own record carried in the save (Step 9). */
function ventureHoldingFromRecord(
  record: VentureCatalogRecord,
  pledgedDate: string
): VentureHoldingRecord {
  return {
    ventureID: record.id,
    pledgedDate,
    closed: false,
    committedCents: record.allottedCents,
    paidCents: 0,
    owingCents: 0,
    landedStageIds: [],
    feesCollectedCents: 0,
    settledOutcomeCents: 0,
    standingValueCents: record.allottedCents,
    settled: false,
    carriedForward: false,
    record: {
      ...record,
      stages: record.stages.map((s) => ({ ...s })),
    },
  };
}

/**
 * Acceptance is a pledge — NO cash moves until the closing calls the commitment.
 * Ventures move Firm Cash alone; client money is never read or touched.
 */
export function decideVentureCatalogCircular(
  data: LoadedEraData,
  state: GameState,
  ventureID: string,
  accept: boolean
): { state: GameState; ok: boolean; message: string } {
  const record = data.ventureCatalog.find((v) => v.id === ventureID);
  if (!record) {
    return { state, ok: false, message: "That venture circular was not found." };
  }

  const alreadyHeld = state.ventureBook.holdings.some(
    (h) => h.ventureID === ventureID
  );
  const alreadyPending = (state.ventureBook.pendingPledges ?? []).some(
    (p) => p.ventureID === ventureID
  );
  const alreadyPassed = state.ventureBook.passedIds.includes(ventureID);
  if (alreadyHeld || alreadyPending || alreadyPassed) {
    return {
      state,
      ok: false,
      message: "A decision already stands recorded for this venture circular.",
    };
  }

  if (!ventureCircularOpenOn(record, state.currentDate)) {
    return {
      state,
      ok: false,
      message: "That venture circular is no longer open for acceptance.",
    };
  }

  if (!accept) {
    const entry: LedgerEntry = {
      id: `vdesk-pass-${ventureID}-${state.currentDate}`,
      date: state.currentDate,
      category: "venture",
      summary: `Passed on venture circular: ${record.title}.`,
      cashDeltaCents: 0,
    };
    return {
      state: {
        ...state,
        history: [entry, ...state.history],
        ventureBook: {
          ...state.ventureBook,
          passedIds: [...state.ventureBook.passedIds, ventureID],
        },
      },
      ok: true,
      message: `Passed on ${record.title}.`,
    };
  }

  // Pledge recorded — zero cash moves until closingDate! The
  // taken circular's own record seats into the holding (Step 9):
  // the standing carries its terms in the save from this morning.
  //
  // Family 6 — the Messages (Gregory's ruling, Dec 29, 2026): the
  // pledge is the firm's written word to an out-of-town syndicate,
  // and its confirmation travels. Where the house holds the TWX
  // teletypewriter, the confirmation stands written the week it is
  // sent and the participation seats this morning, exactly as the
  // desk has always seated it. Where it does not, the post's road
  // governs: the pledge stands in the post for the week, and the
  // participation seats when the syndicate's written confirmation
  // reaches the desk on the next Saturday — the reconcile seats it
  // then, and a closing date already crossed lands in that same
  // reconcile, as a late-seated closing does today. The circular's
  // own arrival carries no such road: a circular stands open on
  // its offering morning in every era, and the settled takes of
  // record (Decisions 113, 181, 182) stand at those mornings.
  if (twxTeletypewriterHeld(state)) {
    const newHolding = ventureHoldingFromRecord(record, state.currentDate);
    const entry: LedgerEntry = {
      id: `vdesk-pledge-${ventureID}-${state.currentDate}`,
      date: state.currentDate,
      category: "venture",
      summary: `Accepted participation in ${record.title} (${formatMoney(record.allottedCents)} pledged; closing call on ${formatDateMedium(record.closingDate)}).`,
      cashDeltaCents: 0,
    };
    return {
      state: {
        ...state,
        history: [entry, ...state.history],
        ventureBook: {
          ...state.ventureBook,
          holdings: [...state.ventureBook.holdings, newHolding],
        },
      },
      ok: true,
      message: `Participation pledged in ${record.title}. Commitment of ${formatMoney(record.allottedCents)} will be called at closing on ${formatDateMedium(record.closingDate)}.`,
    };
  }

  const confirmationDate = shiftIsoDays(state.currentDate, 7);
  const pending: VenturePendingPledge = {
    ventureID,
    pledgedDate: state.currentDate,
    confirmationDate,
    record: {
      ...record,
      stages: record.stages.map((s) => ({ ...s })),
    },
  };
  const entry: LedgerEntry = {
    id: `vdesk-pledge-post-${ventureID}-${state.currentDate}`,
    date: state.currentDate,
    category: "venture",
    summary: `Pledge sent by post for participation in ${record.title} (${formatMoney(record.allottedCents)} pledged; the syndicate's written confirmation stands to reach the desk on ${formatDateMedium(confirmationDate)}, and the participation seats then; closing call on ${formatDateMedium(record.closingDate)}).`,
    cashDeltaCents: 0,
  };
  return {
    state: {
      ...state,
      history: [entry, ...state.history],
      ventureBook: {
        ...state.ventureBook,
        pendingPledges: [
          ...(state.ventureBook.pendingPledges ?? []),
          pending,
        ],
      },
    },
    ok: true,
    message: `Participation pledged in ${record.title}. The pledge travels by post: the syndicate's written confirmation stands to reach the desk on ${formatDateMedium(confirmationDate)}, and the participation seats then. Commitment of ${formatMoney(record.allottedCents)} will be called at closing on ${formatDateMedium(record.closingDate)}.`,
  };
}

/**
 * The election standing on a holding, where one stands
 * (Decision 113): the stage that carries it and the offer's own
 * terms, read off the holding's own record — the terms it was
 * taken under, as the holding carries them in the save.
 */
export function getPendingVentureElection(
  record: VentureCatalogRecord,
  h: VentureHoldingRecord
): { stage: VentureCatalogStage; election: VentureElectionRecord } | null {
  if (!h.pendingElectionStageId) return null;
  const stage = record.stages.find((s) => s.id === h.pendingElectionStageId);
  if (!stage?.election) return null;
  return { stage, election: stage.election };
}

/**
 * Every election standing open on the venture book this
 * morning (Decision 113; the announcement surfaces —
 * Gregory's ruling, Dec 29, 2026): the holdings whose
 * election awaits the firm's answer, each read on the record
 * it was taken under, with the stage that carries the offer.
 * The Desk Tray and the office counts read the waiting
 * election off this reader, as they read the book's other
 * standings.
 */
export function getStandingVentureElections(
  data: LoadedEraData,
  book: VentureBookState
): Array<{
  record: VentureCatalogRecord;
  holding: VentureHoldingRecord;
  stage: VentureCatalogStage;
  election: VentureElectionRecord;
}> {
  const standing: Array<{
    record: VentureCatalogRecord;
    holding: VentureHoldingRecord;
    stage: VentureCatalogStage;
    election: VentureElectionRecord;
  }> = [];
  for (const holding of book.holdings) {
    if (!holding.pendingElectionStageId || holding.settled) continue;
    const record =
      holding.record ??
      data.ventureCatalog.find((v) => v.id === holding.ventureID);
    if (!record) continue;
    const pending = getPendingVentureElection(record, holding);
    if (!pending) continue;
    standing.push({
      record,
      holding,
      stage: pending.stage,
      election: pending.election,
    });
  }
  return standing;
}

/**
 * The assistant's announcement of a standing election
 * (Gregory's ruling, Dec 29, 2026): her line, spoken once for
 * an election — in the week the reconcile raises it, or, for
 * an election raised before the announcement stood and seated
 * due at the save door, in the first week the reconcile finds
 * it standing due. She announces; she never decides
 * (Decision 97): the answering stays the firm's, at the desk,
 * through decideVentureCatalogElection below.
 */
export function ventureElectionAnnouncementLine(
  record: VentureCatalogRecord
): string {
  return `The assistant has laid an election before the house: ${record.title} — an adjustment offer stands open on this holding, at the head of the Venture Desk. She announces it; the answering is the firm's alone.`;
}

/**
 * Decision 113: the firm answers an election standing on a
 * venture holding — takes the adjustment on the record's terms,
 * or holds out on the old claim. Either answer lands the stage
 * on the morning of the answer, on the Ledger, at no cash: the
 * record books the exchange as a mark, not a payment, and the
 * holdout keeps the claim at its mark.
 *
 * Taking: the old bonds are surrendered and the holding stands
 * at the record's taken value (Peru: $4,500, the desk's mark for
 * the exchange) under the record's taken statement — the new
 * three percent bonds par for par, the arrears settled at a
 * tenth in scrip and the balance cancelled, all inside the
 * record's own words and its one mark; no separate scrip cash
 * line stands in the record, and none is invented here.
 *
 * Holding out: the stage lands as written, at its own value
 * (Peru: $340) under its own statement — the old bonds kept,
 * unexchanged, no service resuming on them under the plan, the
 * claim standing in default at its mark. The record carries no
 * later stage for the claim and no recovery beyond it, and none
 * is built: the holding stands open at that mark, its stages
 * run out, carried forward under Ruling R-3's own rule.
 */
export function decideVentureCatalogElection(
  data: LoadedEraData,
  state: GameState,
  ventureID: string,
  take: boolean
): { state: GameState; ok: boolean; message: string } {
  const holding = state.ventureBook.holdings.find(
    (h) => h.ventureID === ventureID
  );
  if (!holding?.pendingElectionStageId) {
    return {
      state,
      ok: false,
      message: "No election stands open on that holding.",
    };
  }
  const record =
    holding.record ?? data.ventureCatalog.find((v) => v.id === ventureID);
  const pending = record ? getPendingVentureElection(record, holding) : null;
  if (!record || !pending) {
    return {
      state,
      ok: false,
      message: "The election's terms were not found on the holding's record.",
    };
  }
  const { stage, election } = pending;

  const answered: VentureHoldingRecord = {
    ...holding,
    landedStageIds: [...holding.landedStageIds, stage.id],
    standingValueCents: take ? election.takenValueCents : stage.amountCents,
    pendingElectionStageId: undefined,
    electionAnnouncementDue: undefined,
  };
  // The reconcile's R-3 rule, applied at the answer: a carried
  // record whose stages have all landed while the holding
  // stands open carries forward at its standing mark.
  if (
    record.carriesIntoNextEra &&
    !answered.settled &&
    answered.landedStageIds.length >= record.stages.length
  ) {
    answered.carriedForward = true;
  }

  const entry: LedgerEntry = {
    id: `vdesk-election-${record.id}-${stage.id}`,
    date: state.currentDate,
    category: "venture",
    summary: take
      ? election.takenNote
      : (stage.note ?? `The firm holds out on ${record.title}.`),
    cashDeltaCents: 0,
  };

  return {
    state: {
      ...state,
      history: [entry, ...state.history],
      ventureBook: {
        ...state.ventureBook,
        holdings: state.ventureBook.holdings.map((h) =>
          h.ventureID === ventureID ? answered : h
        ),
      },
    },
    ok: true,
    message: take
      ? `The firm takes the adjustment in ${record.title}: the old bonds are surrendered for the new three percent bonds, par for par.`
      : `The firm holds out on ${record.title}: the old claim stands at its mark, in default.`,
  };
}

/**
 * Reconciles Venture Desk closings, short-cash owing repayments, and dated stages
 * strictly on Firm Cash alone.
 */
export function reconcileVentureBookStep(
  data: LoadedEraData,
  book: VentureBookState,
  firmCashIn: number,
  fromDate: string,
  toDate: string,
  // The fax machine's arrival rule (Tech Remedy Family 3 —
  // the fax ruling; Gregory's ruling, Dec 29, 2026): where a
  // fax machine stands in the office, a venture circular
  // arrives by wire the morning it is sent, and its arrival
  // line below takes the wire's form. The morning never
  // moves — the dating rule meets the circular on the same
  // Saturday either way; only the arrival's form is the
  // machine's. Absent (every caller before the ruling) reads
  // as the post's form, as the desk has always spoken it.
  arrivalsByWire = false
): {
  book: VentureBookState;
  firmCashCents: number;
  firmEntries: LedgerEntry[];
  notices: WeekNotice[];
} {
  let firmCashCents = firmCashIn;
  const firmEntries: LedgerEntry[] = [];
  const notices: WeekNotice[] = [];

  // Notify player when new venture circulars arrive on their offerDate
  const decidedIds = new Set([
    ...book.holdings.map((h) => h.ventureID),
    ...book.passedIds,
  ]);
  for (const v of data.ventureCatalog) {
    if (
      !decidedIds.has(v.id) &&
      v.offerDate > fromDate &&
      v.offerDate <= toDate
    ) {
      notices.push({
        date: v.offerDate,
        kind: "venture",
        text: arrivalsByWire
          ? `New Venture Circular on The Venture Desk, by wire the morning it was sent: ${v.title} (${formatMoney(v.allottedCents)} allotted).`
          : `New Venture Circular on The Venture Desk: ${v.title} (${formatMoney(v.allottedCents)} allotted).`,
      });
    }
  }

  // Family 6 — the Messages: a pledge whose confirmation morning
  // has come seats as a holding before the week's own work, on the
  // terms the pledge carries (Step 9's shape), with the desk's
  // written word standing in the ledger and the week's notices.
  // A closing date already crossed by the confirmation morning
  // lands in this same pass, in the holdings work below, exactly
  // as a late-seated closing lands today. A pledge still in the
  // post stands in the book untouched.
  const standingPledges: VenturePendingPledge[] = [];
  const seatedHoldings: VentureHoldingRecord[] = [...book.holdings];
  for (const pledge of book.pendingPledges ?? []) {
    if (pledge.confirmationDate > toDate) {
      standingPledges.push(pledge);
      continue;
    }
    seatedHoldings.push(
      ventureHoldingFromRecord(pledge.record, pledge.pledgedDate)
    );
    const text = `The Syndicate's Written Confirmation Reached the Desk — ${pledge.record.title}: the participation stands seated (${formatMoney(pledge.record.allottedCents)} pledged; closing call on ${formatDateMedium(pledge.record.closingDate)}).`;
    firmEntries.push({
      id: `vdesk-confirm-${pledge.ventureID}-${pledge.confirmationDate}`,
      date: pledge.confirmationDate,
      category: "venture",
      summary: text,
      cashDeltaCents: 0,
    });
    notices.push({ date: pledge.confirmationDate, kind: "venture", text });
  }

  const nextHoldings = seatedHoldings.map((orig) => {
    const h: VentureHoldingRecord = {
      ...orig,
      landedStageIds: [...orig.landedStageIds],
    };
    // A taken standing settles on the terms it carries in the
    // save (Step 9); the desk's standing population serves only
    // standings that carry none.
    const record =
      h.record ?? data.ventureCatalog.find((v) => v.id === h.ventureID);
    if (!record) return h;
    if (!h.record) {
      // A standing that carries no terms of its own — a save
      // written before the pledge began seating them — takes
      // its terms into the save at the first reconcile that
      // serves it (bug sweep, Dec 28, 2026: the data-shape
      // guard for the sweep's third suspicion). Stage ids are
      // generated by position at the register's normalization,
      // so a later revision of the register could reorder the
      // stages under a standing election and strand it
      // unanswerable; a holding carrying its own record answers
      // on the terms it was pledged and raised under, whatever
      // the register comes to say.
      h.record = {
        ...record,
        stages: record.stages.map((s) => ({ ...s })),
      };
    }

    // 1. Closing call (pays up to available firm cash; any shortfall stands as owingCents)
    if (!h.closed && record.closingDate <= toDate) {
      h.closed = true;
      const payable = Math.max(0, Math.min(firmCashCents, h.committedCents));
      firmCashCents -= payable;
      h.paidCents = payable;
      h.owingCents = h.committedCents - payable;
      const owingNote =
        h.owingCents > 0
          ? ` (${formatMoney(h.owingCents)} remains owing as cash stands.)`
          : "";
      const text = `Venture Closing Call — ${record.title}: paid ${formatMoney(payable)} of ${formatMoney(h.committedCents)} commitment.${owingNote}`;
      firmEntries.push({
        id: `vdesk-close-${record.id}-${record.closingDate}`,
        date: record.closingDate,
        category: "venture",
        summary: text,
        cashDeltaCents: -payable,
      });
      notices.push({ date: record.closingDate, kind: "venture", text });
    }

    // 2. Retry any unpaid owing balance as firm cash stands (no borrowing invented)
    if (h.closed && h.owingCents > 0 && firmCashCents > 0) {
      const repay = Math.min(firmCashCents, h.owingCents);
      firmCashCents -= repay;
      h.paidCents += repay;
      h.owingCents -= repay;
      const text = `Venture Balance Paid — ${record.title}: settled ${formatMoney(repay)} toward unpaid closing call (${formatMoney(h.owingCents)} still owing).`;
      firmEntries.push({
        id: `vdesk-repay-${record.id}-${toDate}`,
        date: toDate,
        category: "venture",
        summary: text,
        cashDeltaCents: -repay,
      });
      notices.push({ date: toDate, kind: "venture", text });
    }

    // 2a. An election already standing on the holding is named
    // again among this week's notices (Decision 113): the offer
    // stands at the desk until the firm answers it, and the
    // week's notices say so for as long as it does.
    if (orig.pendingElectionStageId && !h.settled) {
      notices.push({
        date: toDate,
        kind: "venture",
        text: `Venture Election Standing — ${record.title}: the adjustment offer awaits the firm's answer on the Venture Desk.`,
      });
      // The assistant's announcement, where it stands due
      // (Gregory's ruling, Dec 29, 2026): an election raised
      // before the announcement stood was seated due at the
      // save door, and she speaks it in the first week the
      // reconcile finds it standing due — once, and the field
      // records it spoken.
      if (orig.electionAnnouncementDue) {
        notices.push({
          date: toDate,
          kind: "venture",
          text: ventureElectionAnnouncementLine(record),
        });
        h.electionAnnouncementDue = false;
      }
    }

    // 3. Land crossed stages on their dates. A stage carrying
    // an election (Decision 113) does not land: crossed on its
    // morning — Peru's offer is dated Monday, January 19, 1953,
    // and the clock meets it on the first Saturday it stands on
    // after that date, its meeting Saturday under the dating
    // rule (Gregory's ruling, Dec 27, 2026) — it raises the
    // election on the holding and waits for the firm's answer,
    // and every later stage of the holding waits behind it, the
    // position unsettled until answered.
    for (const stage of record.stages) {
      if (stage.date <= toDate && !h.landedStageIds.includes(stage.id)) {
        if (h.pendingElectionStageId) break;
        if (stage.election && !h.settled) {
          h.pendingElectionStageId = stage.id;
          notices.push({
            date: toDate,
            kind: "venture",
            text: `Venture Election — ${record.title}: an adjustment offer stands effective on this holding. The offer stands on the Venture Desk until the firm answers it.`,
          });
          // The assistant announces the election in the week it
          // is raised (Gregory's ruling, Dec 29, 2026): her line
          // stands among the week's notices once, and the field
          // records it spoken, so no later week speaks it again.
          notices.push({
            date: toDate,
            kind: "venture",
            text: ventureElectionAnnouncementLine(record),
          });
          h.electionAnnouncementDue = false;
          break;
        }
        h.landedStageIds.push(stage.id);
        if (stage.kind === "fees") {
          firmCashCents += stage.amountCents;
          h.feesCollectedCents += stage.amountCents;
          const text = `Venture Fees — ${record.title}: ${formatMoney(stage.amountCents)} credited to firm cash (${stage.label}).`;
          firmEntries.push({
            id: `vdesk-stage-${record.id}-${stage.id}`,
            date: stage.date,
            category: "venture",
            summary: text,
            cashDeltaCents: stage.amountCents,
          });
          notices.push({ date: stage.date, kind: "venture", text });
        } else if (stage.kind === "mark") {
          h.standingValueCents = stage.amountCents;
          notices.push({
            date: stage.date,
            kind: "venture",
            text: `Venture Mark — ${record.title}: standing value marked to ${formatMoney(stage.amountCents)}.`,
          });
        } else if (stage.kind === "outcome") {
          firmCashCents += stage.amountCents;
          h.settledOutcomeCents = stage.amountCents;
          h.standingValueCents = stage.amountCents;
          h.settled = true;
          const text = `Venture Outcome Settled — ${record.title}: ${formatMoney(stage.amountCents)} credited to firm cash.`;
          firmEntries.push({
            id: `vdesk-stage-${record.id}-${stage.id}`,
            date: stage.date,
            category: "venture",
            summary: text,
            cashDeltaCents: stage.amountCents,
          });
          notices.push({ date: stage.date, kind: "venture", text });
        } else if (stage.kind === "closing") {
          // A closing at the carried mark (Decision 181): the
          // record closes at the standing it carries, and NO cash
          // moves — no fee, and the instalment cash stands
          // unverified and unbooked to the end. The holding
          // settles as a record, not as a payment: its settled
          // outcome reads zero, and its standing value keeps the
          // carried mark it closed at.
          h.standingValueCents = stage.amountCents;
          h.settled = true;
          const text = `Venture Record Closed — ${record.title}: the record closed at its carried mark of ${formatMoney(stage.amountCents)}. No fee was taken and no cash was booked at the closing.`;
          firmEntries.push({
            id: `vdesk-stage-${record.id}-${stage.id}`,
            date: stage.date,
            category: "venture",
            summary: text,
            cashDeltaCents: 0,
          });
          notices.push({ date: stage.date, kind: "venture", text });
        }
      }
    }

    // 4. Ruling R-3: an open holding whose stages have all landed
    // carries forward at its standing mark. On the chained century
    // (Step 4 — Era Progression) the stages of a carried record
    // keep landing in the eras ahead inside the one book; the flag
    // stands for a record whose stages have run out while the
    // holding stands open, exactly as it stood at Era 1's close.
    if (
      record.carriesIntoNextEra &&
      !h.settled &&
      h.landedStageIds.length >= record.stages.length
    ) {
      h.carriedForward = true;
    }

    return h;
  });

  // Step 5 — Era Close: the lifetime venture totals ride the
  // reconcile as differences of the holdings' own totals, so a fee
  // or an outcome is counted exactly once, on the week it lands,
  // and a Carry On liquidation that later clears the holdings
  // cannot erase what the era already earned.
  const feesBefore = book.holdings.reduce(
    (sum, h) => sum + h.feesCollectedCents,
    0
  );
  const outcomesBefore = book.holdings.reduce(
    (sum, h) => sum + (h.settled ? h.settledOutcomeCents : 0),
    0
  );
  const feesAfter = nextHoldings.reduce(
    (sum, h) => sum + h.feesCollectedCents,
    0
  );
  const outcomesAfter = nextHoldings.reduce(
    (sum, h) => sum + (h.settled ? h.settledOutcomeCents : 0),
    0
  );

  return {
    book: {
      ...book,
      holdings: nextHoldings,
      pendingPledges: standingPledges,
      lastReconciledDate: toDate,
      cumulativeFeesCollectedCents:
        (book.cumulativeFeesCollectedCents ?? 0) + (feesAfter - feesBefore),
      cumulativeOutcomesSettledCents:
        (book.cumulativeOutcomesSettledCents ?? 0) +
        (outcomesAfter - outcomesBefore),
    },
    firmCashCents,
    firmEntries,
    notices,
  };
}

/* ==================== VENTURE LEDGER DERIVATIONS (Decision 77a, Mockup 32) ==================== */

export function getVentureSettledInCashCents(h: VentureHoldingRecord): number {
  return h.feesCollectedCents + (h.settled ? h.settledOutcomeCents : 0);
}

export function getVentureStageReachedLabel(
  record: VentureCatalogRecord,
  h: VentureHoldingRecord
): string {
  if (!h.closed) return "Not Yet Closed";
  if (h.settled) return "Settled";
  if (h.carriedForward) return `Carried into Era ${record.era + 1}`;
  const landed = record.stages.filter((s) => h.landedStageIds.includes(s.id));
  if (landed.length === 0) return "Closed · Awaiting Fees";
  return landed[landed.length - 1]!.label;
}

export function getVentureNextStageLabel(
  record: VentureCatalogRecord,
  h: VentureHoldingRecord
): string {
  if (h.settled) return "Complete";
  if (getPendingVentureElection(record, h))
    return "Election Standing — Awaiting the Firm's Answer";
  if (h.carriedForward) return `Resolution in Era ${record.era + 1}`;
  const next = record.stages.find((s) => !h.landedStageIds.includes(s.id));
  if (!next)
    return record.carriesIntoNextEra
      ? `Carried into Era ${record.era + 1}`
      : "Complete";
  return next.label;
}

export function getVentureLedgerTotals(book: VentureBookState): {
  totalCommittedCents: number;
  totalSettledInCashCents: number;
  totalStandingValueCents: number;
  totalOwingCents: number;
} {
  let totalCommittedCents = 0;
  let totalSettledInCashCents = 0;
  let totalStandingValueCents = 0;
  let totalOwingCents = 0;

  for (const h of book.holdings) {
    totalCommittedCents += h.committedCents;
    totalSettledInCashCents += getVentureSettledInCashCents(h);
    totalStandingValueCents += h.standingValueCents;
    totalOwingCents += h.owingCents;
  }

  return {
    totalCommittedCents,
    totalSettledInCashCents,
    totalStandingValueCents,
    totalOwingCents,
  };
}

/**
 * Returns holdings sorted in closing-date order for the Venture Ledger book of record
 * without altering the desk's taken-order list (Mockup 32 / Decision 77a).
 */
export function getVentureLedgerRowsInClosingOrder(
  catalog: VentureCatalogRecord[],
  book: VentureBookState
): Array<{ holding: VentureHoldingRecord; record: VentureCatalogRecord }> {
  const rows: Array<{
    holding: VentureHoldingRecord;
    record: VentureCatalogRecord;
  }> = [];
  for (const holding of book.holdings) {
    const record =
      holding.record ?? catalog.find((v) => v.id === holding.ventureID);
    if (record) rows.push({ holding, record });
  }
  rows.sort((a, b) => a.record.closingDate.localeCompare(b.record.closingDate));
  return rows;
}
