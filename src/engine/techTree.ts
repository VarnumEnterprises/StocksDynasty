import {
  TECH_TREE_NODES,
  techNodeById,
  type TechNode,
} from "../data/techTree";
import {
  addMonthsToIso,
  formatDateLong,
  formatDateMedium,
  formatMoney,
  wholeMonthsBetweenIso,
} from "./formatting";
import { brokerCountOf } from "./staffing";
import type { GameState, LedgerEntry, TechHolding, TechTreeState, WeekNotice } from "./types";

/**
 * The Technology Tree's engine (Step 6 — Technology Tree;
 * Decisions 188–230, the 0.14.x line): the qualification law,
 * the takings and the road back, and the lease charges the
 * monthly settlement reads. The population stands as data in
 * src/data/techTree.ts — the settled register ported entire —
 * and this module carries only the law that reads it.
 *
 * The qualification law (Decision 188): a node opens on its
 * date, its prerequisite taken, and its cash in hand, and on
 * two further gates besides — the era event, where a node is
 * set one (no node in the register is set one: the groundwork
 * set none, and the tree invents none), and, over the large
 * systems alone, the size measure: the firm's net worth past
 * the figure the node carries (Decision 225). Every unmet
 * condition states itself in words on the node's face
 * (Decision 202); no standing rides on color alone.
 */

/** A fresh tree book for a newly founded firm: nothing taken. */
export function createEmptyTechTreeState(): TechTreeState {
  return { holdings: [] };
}

/** The holding standing on one node, or null where the node stands untaken. */
export function techHoldingFor(
  tree: TechTreeState | undefined,
  nodeId: string
): TechHolding | null {
  return tree?.holdings.find((h) => h.nodeId === nodeId) ?? null;
}

/**
 * The number of seats a per-seat service may stand at for one
 * household: the desks the room holds — the head desk first,
 * then a seat for each broker's desk standing in the room
 * (Decisions 190 and 222: the chain capped by the desks the
 * room holds). The cap reads the roster at this one choice
 * point (Step 7 — Staffing and Broker Pay): the head broker's
 * desk alone reads one, and every hire seats another desk.
 */
export function techSeatCap(state: GameState): number {
  return Math.max(1, brokerCountOf(state));
}

/**
 * One node's monthly lease on a morning, in cents: on a keyed
 * node, the last point of its road whose morning has come (the
 * dial-up connection's repricing, Decision 151; the Bloomberg
 * road, Decision 195); on every other node, its standing
 * figure entire.
 */
export function techNodeRateCentsOn(node: TechNode, date: string): number {
  if (!node.leaseRateSeries) return node.monthlyLeaseCents;
  let rate = node.monthlyLeaseCents;
  for (const point of node.leaseRateSeries) {
    if (point.from <= date) rate = point.monthlyLeaseCents;
  }
  return rate;
}

/** One segment of a lease's settlement period: whole months standing at one rate. */
export interface TechLeaseSegment {
  months: number;
  rateCents: number;
}

/**
 * The segments of one lease's settlement period: the whole
 * months standing at each rate the period covers, in the
 * order the rates stood. An unkeyed lease stands in one
 * segment at its standing figure; a keyed lease splits at
 * every keying morning the period crosses, counted by the
 * same anniversary count the settlement itself uses — the
 * reference settlement's segment pattern entire.
 */
export function techLeaseSegments(
  node: TechNode,
  fromIso: string,
  throughIso: string,
  heldMonths: number
): TechLeaseSegment[] {
  if (!node.leaseRateSeries || node.leaseRateSeries.length === 0) {
    return [{ months: heldMonths, rateCents: node.monthlyLeaseCents }];
  }
  const segments: TechLeaseSegment[] = [];
  let counted = 0;
  let rate = node.monthlyLeaseCents;
  for (const point of node.leaseRateSeries) {
    const before = wholeMonthsBetweenIso(
      fromIso,
      point.from < throughIso ? point.from : throughIso
    );
    if (before > counted) {
      segments.push({ months: before - counted, rateCents: rate });
      counted = before;
    }
    rate = point.monthlyLeaseCents;
  }
  if (heldMonths > counted) {
    segments.push({ months: heldMonths - counted, rateCents: rate });
  }
  return segments;
}

/**
 * One lease holding's charge for the months a settlement
 * covers: each segment's months at its rate, read once for
 * each seat of a per-seat service (Decisions 190 and 222) —
 * the register's figure is the per-seat figure, and the seats
 * stand on the holding.
 */
export function techLeaseChargeCents(
  node: TechNode,
  holding: TechHolding,
  fromIso: string,
  throughIso: string,
  heldMonths: number
): { chargeCents: number; segments: TechLeaseSegment[] } {
  const segments = techLeaseSegments(node, fromIso, throughIso, heldMonths);
  let perSeat = 0;
  for (const segment of segments) {
    perSeat += segment.months * segment.rateCents;
  }
  return { chargeCents: perSeat * holding.seats, segments };
}

function monthsPhrase(months: number): string {
  return months === 1 ? "one month" : `${months} months`;
}

/**
 * One lease's settlement line, in the standing form: the
 * node's name, the months at each rate where a keyed period
 * straddles a keying morning, and the seat count where a
 * per-seat service stands at more than one seat.
 */
export function techLeaseLine(
  node: TechNode,
  segments: TechLeaseSegment[],
  seats: number,
  chargeCents: number
): string {
  const parts = segments.map(
    (segment) =>
      `${monthsPhrase(segment.months)} at ${formatMoney(segment.rateCents)} a month`
  );
  const seatClause = seats > 1 ? ` for each of ${seats} seats` : "";
  return `The ${node.name}, ${parts.join(" and ")}${seatClause}: ${formatMoney(chargeCents)}.`;
}

/* ==================== THE QUALIFICATION LAW (Decision 188) ==================== */

export type TechNodeStandingKind =
  | "held"
  | "takable"
  | "notYetOfDate"
  | "closedToNewPurchase"
  | "behindEvent"
  | "behindPrerequisite"
  | "behindDeskForm"
  | "behindSizeMeasure"
  | "seatCapReached"
  | "shortOfCash";

export interface TechNodeStanding {
  node: TechNode;
  kind: TechNodeStandingKind;
  /** The standing holding, where the node stands taken. */
  holding: TechHolding | null;
  /** The first prerequisite that does not stand, where the standing is behindPrerequisite. */
  unmetPrerequisite: TechNode | null;
  /** The standing form's first node, where the standing is behindDeskForm: the refusal's words name it. */
  deskFormStandingNode: TechNode | null;
  /** The standing in words, for the node's face (Decision 202): the full standing, stated plainly, never carried by color alone. */
  words: string;
}

/**
 * The desk form standing against one desk-system taking, or
 * the first node of the standing form where the desk stands
 * in the other form (Decision 195): the workstation chain
 * and the Bloomberg branch are the desk-system node's two
 * forms, the choice per chain — a taking in one form refuses
 * while the other form stands, and the road back frees the
 * choice. Null where the desk stands free for the taking, and
 * on every node that is not a desk form at all.
 */
export function techDeskFormStandingAgainst(
  tree: TechTreeState | undefined,
  node: TechNode
): TechNode | null {
  if (!node.deskForm) return null;
  for (const holding of tree?.holdings ?? []) {
    const held = techNodeById(holding.nodeId);
    if (held?.deskForm && held.deskForm !== node.deskForm) {
      return held;
    }
  }
  return null;
}

/** The first of one node's prerequisites that does not stand in the office, or null where both stand: the node the face names in its words (Decision 202). */
export function techUnmetPrerequisite(
  tree: TechTreeState | undefined,
  node: TechNode
): TechNode | null {
  if (
    node.requiresId &&
    !techHoldingFor(tree, node.requiresId)
  ) {
    return techNodeById(node.requiresId);
  }
  if (
    node.alsoRequiresId &&
    !techHoldingFor(tree, node.alsoRequiresId)
  ) {
    return techNodeById(node.alsoRequiresId);
  }
  return null;
}

/**
 * One node's standing on a morning, read entire (Decisions
 * 188, 195, 200, 202, 225): held, or takable, or waiting on
 * its named condition — its date, its era event, its
 * prerequisite, the desk's form, the size measure, the room's
 * seats, or the cash. The reading follows the reference
 * road's own order: the holding first, then the date, the
 * event, the prerequisite, the desk form, the measure, the
 * seats, and the cash. Net worth is read by the caller and
 * passed in, so a page of nodes reads the firm's worth once.
 */
export function techNodeStanding(
  state: GameState,
  node: TechNode,
  netWorthCents: number
): TechNodeStanding {
  const tree = state.techTree;
  const holding = techHoldingFor(tree, node.id);
  const base = {
    node,
    holding,
    unmetPrerequisite: null as TechNode | null,
    deskFormStandingNode: null as TechNode | null,
  };

  if (holding) {
    if (node.perSeat && holding.seats >= techSeatCap(state)) {
      return {
        ...base,
        kind: "seatCapReached",
        words: `Held — ${holding.seats} ${holding.seats === 1 ? "Seat Stands" : "Seats Stand"}, And Every Desk In The Room Carries One`,
      };
    }
    if (node.perSeat) {
      return {
        ...base,
        kind: "takable",
        words: `Held — ${holding.seats} ${holding.seats === 1 ? "Seat Stands" : "Seats Stand"}; Another Seat May Be Taken`,
      };
    }
    if (node.form === "lease") {
      const rate = techNodeRateCentsOn(node, state.currentDate);
      return {
        ...base,
        kind: "held",
        words: `On Lease Since ${formatDateMedium(holding.takenDate)} At ${formatMoney(rate)} A Month`,
      };
    }
    return {
      ...base,
      kind: "held",
      words: `Held — Bought ${formatDateMedium(holding.takenDate)} For ${formatMoney(node.priceCents)}`,
    };
  }

  if (state.currentDate < node.availableFrom) {
    return {
      ...base,
      kind: "notYetOfDate",
      words: `Opens ${formatDateLong(node.availableFrom)}`,
    };
  }
  if (node.availableUntil !== null && state.currentDate >= node.availableUntil) {
    return {
      ...base,
      kind: "closedToNewPurchase",
      words: `Closed To New Purchase Since ${formatDateLong(node.availableUntil)}`,
    };
  }
  if (node.eventGateDate !== null && state.currentDate < node.eventGateDate) {
    return {
      ...base,
      kind: "behindEvent",
      words: `Opens With Its Event Of ${formatDateLong(node.eventGateDate)}`,
    };
  }
  const unmet = techUnmetPrerequisite(tree, node);
  if (unmet) {
    return {
      ...base,
      kind: "behindPrerequisite",
      unmetPrerequisite: unmet,
      words: `Standing Behind The ${unmet.name}`,
    };
  }
  const formStanding = techDeskFormStandingAgainst(tree, node);
  if (formStanding) {
    return {
      ...base,
      kind: "behindDeskForm",
      deskFormStandingNode: formStanding,
      words:
        formStanding.deskForm === "bloomberg"
          ? "The Desk Stands In The Bloomberg Form"
          : "The Desk Stands In The Workstation Form",
    };
  }
  if (node.netWorthGateCents > 0 && netWorthCents < node.netWorthGateCents) {
    return {
      ...base,
      kind: "behindSizeMeasure",
      words: `Opens When The Firm's Net Worth Stands Past ${formatMoney(node.netWorthGateCents)} — The Firm Stands At ${formatMoney(netWorthCents)}`,
    };
  }
  if (node.form === "purchase" && state.cashCents < node.priceCents) {
    return {
      ...base,
      kind: "shortOfCash",
      words: `Requires ${formatMoney(node.priceCents)} House Cash`,
    };
  }
  if (
    node.form === "lease" &&
    node.activationCents > 0 &&
    state.cashCents < node.activationCents
  ) {
    return {
      ...base,
      kind: "shortOfCash",
      words: `Requires ${formatMoney(node.activationCents)} In Hand For The One-Time Charge`,
    };
  }
  return {
    ...base,
    kind: "takable",
    words:
      node.form === "lease"
        ? node.activationCents > 0
          ? `Standing Ready To Lease — ${formatMoney(node.activationCents)} Charged At The Taking`
          : "Standing Ready To Lease"
        : "Standing Ready To Buy",
  };
}

/* ==================== THE TAKING AND THE ROAD BACK ==================== */

/** The words a taking or a refusal may carry where a node's own road states its own form: the Era 1 nodes' settled words ride here. */
export interface TechTakingTexts {
  entryId?: string;
  summary?: string;
  noticeText?: string;
  message?: string;
  refusalMessages?: Partial<Record<TechNodeStandingKind, string>>;
}

export type TechTakeOutcome =
  | "taken"
  | "seatTaken"
  | TechNodeStandingKind;

/**
 * Takes one node at its catalog control (Decision 95's road,
 * widened by the tree): the player's own act, and the only
 * road from the Supply Catalog to the office. A purchase's
 * price leaves firm cash at the taking; a lease is taken with
 * nothing charged on its morning but a documented activation
 * charge (Decisions 151, 192), and its rent settles monthly
 * with the house settlements. A per-seat service already
 * standing takes one more seat at this same control, to the
 * cap of the desks the room holds. On any refusal — not yet
 * of the date, its event not come, a prerequisite not
 * standing, the desk in the other form, the size measure not
 * met, the seats full, or the cash short — nothing moves
 * anywhere.
 */
export function takeTechNode(
  state: GameState,
  nodeId: string,
  netWorthCents: number,
  texts?: TechTakingTexts
): { state: GameState; ok: boolean; message: string; outcome: TechTakeOutcome } {
  const node = techNodeById(nodeId);
  if (!node) {
    return { state, ok: false, message: "No such node stands in the Supply Catalog.", outcome: "notYetOfDate" };
  }
  const standing = techNodeStanding(state, node, netWorthCents);
  if (standing.kind !== "takable") {
    return {
      state,
      ok: false,
      message:
        texts?.refusalMessages?.[standing.kind] ?? standingWordsAsSentence(standing),
      outcome: standing.kind,
    };
  }

  const today = state.currentDate;
  const tree: TechTreeState = state.techTree ?? createEmptyTechTreeState();
  const existing = techHoldingFor(tree, node.id);
  const seatStep = node.perSeat && existing !== null;
  const nextHoldings: TechHolding[] = seatStep
    ? tree.holdings.map((h) =>
        h.nodeId === node.id ? { ...h, seats: h.seats + 1 } : h
      )
    : [...tree.holdings, { nodeId: node.id, takenDate: today, seats: 1 }];
  const chargedCents = seatStep
    ? 0
    : node.form === "purchase"
      ? node.priceCents
      : node.activationCents;

  const defaultSummary = seatStep
    ? `The firm took another seat of the ${node.name}: ${(existing?.seats ?? 1) + 1} seats now stand, at ${formatMoney(node.monthlyLeaseCents)} a seat a month, the rent settling with the house settlements.`
    : node.form === "purchase"
      ? `The firm bought the ${node.name} for ${formatMoney(node.priceCents)}. It stands in the office, bought once and owned outright.`
      : `The firm took the ${node.name} on its monthly lease of ${formatMoney(techNodeRateCentsOn(node, today))}.${node.activationCents > 0 ? ` Its one-time charge of ${formatMoney(node.activationCents)} stands paid this morning.` : ""} It stands in the office from this morning, and the rent settles with the house settlements.`;
  const defaultNotice = seatStep
    ? `Another seat of the ${node.name} stands in the room.`
    : node.form === "purchase"
      ? `The ${node.name} stands in the office, bought and paid for at ${formatMoney(node.priceCents)}.`
      : `The ${node.name} stands in the office on its lease of ${formatMoney(techNodeRateCentsOn(node, today))} a month.`;
  const entry: LedgerEntry = {
    id: texts?.entryId ?? `tech-${node.id}-${seatStep ? `seat-${(existing?.seats ?? 1) + 1}` : "take"}-${today}`,
    date: today,
    category: "technology",
    summary: texts?.summary ?? defaultSummary,
    // A lease with no activation charge moves no cash on its
    // morning: the delta stands at zero, never its negative.
    cashDeltaCents: chargedCents === 0 ? 0 : -chargedCents,
  };
  const notice: WeekNotice = {
    date: today,
    kind: "tech",
    text: texts?.noticeText ?? defaultNotice,
  };
  const nextTree: TechTreeState = { holdings: nextHoldings };
  return {
    state: {
      ...state,
      cashCents: state.cashCents - chargedCents,
      techTree: nextTree,
      ...legacyFixtureFields(nextTree.holdings),
      history: [entry, ...state.history],
      weekNotices: [notice, ...state.weekNotices],
      carriedActNotices: [notice, ...(state.carriedActNotices ?? [])],
    },
    ok: true,
    message:
      texts?.message ??
      (seatStep
        ? `Another seat of the ${node.name} stands in the room.`
        : node.form === "purchase"
          ? `The ${node.name} stands in the office, bought and paid for.`
          : `The ${node.name} stands in the office under its lease.`),
    outcome: seatStep ? "seatTaken" : "taken",
  };
}

function standingWordsAsSentence(standing: TechNodeStanding): string {
  switch (standing.kind) {
    case "held":
      return `The ${standing.node.name} already stands in the office. ${standing.words}.`;
    case "notYetOfDate":
      return `The ${standing.node.name} is not yet of its date: it opens ${formatDateLong(standing.node.availableFrom)}.`;
    case "closedToNewPurchase":
      return `The ${standing.node.name} stands closed to new purchase since ${formatDateLong(standing.node.availableUntil ?? standing.node.availableFrom)}.`;
    case "behindEvent":
      return `The ${standing.node.name} opens with its event, which has not come.`;
    case "behindPrerequisite":
      return `The ${standing.node.name} stands behind the ${standing.unmetPrerequisite?.name ?? "fixture before it"}: that one must stand in the office first.`;
    case "behindDeskForm":
      return `${standing.words}: a taking in the other form refuses while it stands. Let the standing form's leases go to take this one.`;
    case "behindSizeMeasure":
      return standing.words + ".";
    case "seatCapReached":
      return `Every desk in the room already carries a seat of the ${standing.node.name}.`;
    case "shortOfCash":
      return `The supply house requires the cash in hand: the ${standing.node.name} — ${standing.words.charAt(0).toLowerCase()}${standing.words.slice(1)}.`;
    default:
      return standing.words;
  }
}

export type TechReturnOutcome =
  | "returned"
  | "seatReturned"
  | "notHeld"
  | "notALease"
  | "chainBlocked"
  | "termStanding";

/** The morning a Bloomberg taking's two-year minimum term ends (Decision 195): the term runs two years from the taking's own morning, and the taking may be let go from that morning on. */
export function bloombergTermEndIso(holding: TechHolding): string {
  return addMonthsToIso(holding.takenDate, 24);
}

/** Whether one node is a Bloomberg-form taking, on the register's desk-form standing. */
export function isBloombergNode(node: TechNode): boolean {
  return node.deskForm === "bloomberg";
}

/** The held node standing behind one lease in its chain, or null where the chain's end has been reached: the node whose own entry names this one as its prerequisite, standing in the office still — the link that must go first on the road back (Decision 193). */
export function techHoldingStandingBehind(
  tree: TechTreeState | undefined,
  nodeId: string
): TechNode | null {
  for (const holding of tree?.holdings ?? []) {
    if (holding.nodeId === nodeId) continue;
    const other = techNodeById(holding.nodeId);
    if (other && (other.requiresId === nodeId || other.alsoRequiresId === nodeId)) {
      return other;
    }
  }
  return null;
}

/**
 * Lets one lease go (Decision 193): at a house settlement
 * the firm may end any lease it holds — the rent stops from
 * the next month, the fixture leaves the room, and no month
 * paid stands repaid. A stepped chain unwinds from its end:
 * the fourth screen goes before the third, as it came after
 * it. A per-seat service lets one seat go at a time, and
 * leaves the room when its last seat goes. Purchases are
 * permanent and refuse here entire. A Bloomberg taking
 * inside its two-year minimum term refuses until the term's
 * morning (Decision 195). On any refusal nothing moves
 * anywhere.
 */
export function returnTechNode(
  state: GameState,
  nodeId: string,
  texts?: TechTakingTexts
): { state: GameState; ok: boolean; message: string; outcome: TechReturnOutcome } {
  const node = techNodeById(nodeId);
  const tree: TechTreeState = state.techTree ?? createEmptyTechTreeState();
  const holding = techHoldingFor(tree, nodeId);
  if (!node || !holding) {
    return {
      state,
      ok: false,
      message: "No such lease stands to return.",
      outcome: "notHeld",
    };
  }
  if (node.form !== "lease") {
    return {
      state,
      ok: false,
      message: `The ${node.name} stands owned outright: a purchase is permanent, and carries no road back.`,
      outcome: "notALease",
    };
  }
  const behind = techHoldingStandingBehind(tree, nodeId);
  if (behind) {
    return {
      state,
      ok: false,
      message: `The ${behind.name} stands behind the ${node.name} in its chain: a stepped chain unwinds from its end, and that lease goes first.`,
      outcome: "chainBlocked",
    };
  }
  if (isBloombergNode(node) && state.currentDate < bloombergTermEndIso(holding)) {
    return {
      state,
      ok: false,
      message: `The ${node.name} stands inside its two-year minimum term, which runs to ${formatDateLong(bloombergTermEndIso(holding))}: the road back opens on that morning.`,
      outcome: "termStanding",
    };
  }

  const today = state.currentDate;
  const seatStep = node.perSeat && holding.seats > 1;
  const nextHoldings: TechHolding[] = seatStep
    ? tree.holdings.map((h) =>
        h.nodeId === nodeId ? { ...h, seats: h.seats - 1 } : h
      )
    : tree.holdings.filter((h) => h.nodeId !== nodeId);
  const defaultSummary = seatStep
    ? `The firm let one seat of the ${node.name} go: ${holding.seats - 1} ${holding.seats - 1 === 1 ? "seat stands" : "seats stand"}, and the rent reads on the seats that stand from the next month.`
    : `The firm let the ${node.name} go: it leaves the office this morning, its rent stops from the next month, and no month paid stands repaid.`;
  const entry: LedgerEntry = {
    id: texts?.entryId ?? `tech-${node.id}-return-${today}`,
    date: today,
    category: "technology",
    summary: texts?.summary ?? defaultSummary,
    cashDeltaCents: 0,
  };
  const notice: WeekNotice = {
    date: today,
    kind: "tech",
    text:
      texts?.noticeText ??
      (seatStep
        ? `One seat of the ${node.name} has gone back to the supply house.`
        : `The ${node.name} has gone back to the supply house, and its lease is ended.`),
  };
  const nextTree: TechTreeState = { holdings: nextHoldings };
  return {
    state: {
      ...state,
      techTree: nextTree,
      ...legacyFixtureFields(nextTree.holdings),
      history: [entry, ...state.history],
      weekNotices: [notice, ...state.weekNotices],
      carriedActNotices: [notice, ...(state.carriedActNotices ?? [])],
    },
    ok: true,
    message:
      texts?.message ??
      (seatStep
        ? `One seat of the ${node.name} has been let go.`
        : `The ${node.name} has gone back to the supply house, and its lease is ended.`),
    outcome: seatStep ? "seatReturned" : "returned",
  };
}

/* ==================== THE LEGACY VIEW AND THE MIGRATION ==================== */

/**
 * The older Era 1 fixture fields, read as the tree book's
 * synced view: the Trans-Lux lease and the radio purchase
 * stand in the book as its 'trans-lux' and 'radio-console'
 * holdings, and every road that changes the book rewrites
 * these fields from it, so the room, the ticker folio, and
 * the ledger that already read them read the same standing
 * the tree holds. The book governs; the fields follow.
 */
export function legacyFixtureFields(holdings: TechHolding[]): {
  transLuxOwned: boolean;
  transLuxLeasedSince: string | null;
  radioOwned: boolean;
  radioPurchasedDate: string | null;
} {
  const transLux = holdings.find((h) => h.nodeId === "trans-lux");
  const radio = holdings.find((h) => h.nodeId === "radio-console");
  return {
    transLuxOwned: transLux !== undefined,
    transLuxLeasedSince: transLux?.takenDate ?? null,
    radioOwned: radio !== undefined,
    radioPurchasedDate: radio?.takenDate ?? null,
  };
}

/**
 * Seats a tree book from a save's older fixture fields (the
 * Step 6 migration, run inside ensureFullGameBooks): a save
 * written before the tree stood carries the Trans-Lux and
 * the radio on their own fields, and those standings become
 * holdings at their own mornings — the lease from the
 * morning it was taken, the purchase from the morning it
 * was bought. No cent moves, no rent is charged backward,
 * and no standing is invented: a service the save never
 * took seats no holding.
 */
export function seatTechTreeFromLegacyFields(state: GameState): TechTreeState {
  const holdings: TechHolding[] = [];
  if (state.transLuxOwned) {
    holdings.push({
      nodeId: "trans-lux",
      takenDate: state.transLuxLeasedSince ?? state.currentDate,
      seats: 1,
    });
  }
  if (state.radioOwned) {
    holdings.push({
      nodeId: "radio-console",
      takenDate: state.radioPurchasedDate ?? state.currentDate,
      seats: 1,
    });
  }
  return { holdings };
}

/** Every node's id in the register, in standing order (the test suite's census road). */
export function allTechNodeIds(): string[] {
  return TECH_TREE_NODES.map((n) => n.id);
}
