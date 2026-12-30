import { getRosterRecordById } from "./clientBook";
import { formatMoney } from "./formatting";
import { techHoldingFor } from "./techTree";
import type {
  GameState,
  HoldingPosition,
  LedgerEntry,
  LoadedEraData,
  StandingInstruction,
  WeekNotice,
} from "./types";

/**
 * The Routing Line (Family 8 of the tech-remedy walk —
 * Gregory's rulings, Dec 29, 2026): the execution technologies
 * of the tree's routing family, given the standing the audit
 * found them without. Historically these are execution
 * technologies — they changed what an order cost and how
 * surely it landed — and the game, before this build, had no
 * execution quality for them to move: every order in the
 * century executed at the week's standing price on identical
 * terms. The family's foundation, ruled first, is a standing
 * for execution quality that crowded weeks strain; the seven
 * rulings stand on it in the order Gregory ruled them.
 *
 * THE FOUNDATION. In a strained week — the crash's volume,
 * the paperwork crunch, the era's crowded weeks as the game's
 * own record names them (the windows stand below, each cited
 * to the record that names it) — an order worked on the
 * public road slips: it fills away from the week's standing,
 * worse for the house by the ruled share of its principal.
 * The slip is never silent: the order's face states it before
 * the order goes, and the trade's own record carries it when
 * it settles. In an unstrained week execution stands exactly
 * as it always has. The commission is untouched by the slip —
 * the Exchange's commission reads the standing, as it always
 * has — and every order still settles through the standing
 * trade doors and the price law: there is no parallel economy
 * here, only the terms on which the one economy fills.
 *
 * THE SEVEN RULINGS, as built:
 * 1. The Private Wire — the firm's orders travel its own
 *    circuit and hold their terms in strained weeks; the
 *    out-of-town order flow (the circle's paper) rides on it
 *    beside the firm's own. The wire cures the crush's slip;
 *    it does not cure a block's own weight (ruling 2), which
 *    is not the road's strain but the order's.
 * 2. Instinet — a block (the threshold stands in the tuning
 *    below) worked on the floor moves the standing against
 *    the house that works it, in any week; crossed off the
 *    floor on Instinet, it executes whole at the standing.
 * 3. DOT and SuperDOT — a small order (the threshold below)
 *    routed on the Exchange's own machine lands on time: in
 *    a strained week it does not slip.
 * 4. FIX Connectivity — the road the electronic venues read:
 *    in a strained week a crossing arranged without it is
 *    arranged by telephone and paper, and the crush reaches
 *    it as it reaches the floor; with FIX held, the cross
 *    holds the standing entire. Its standing place as the
 *    Order Management System's prerequisite stands as the
 *    tree has it.
 * 5. The Order Management System — one order worked across
 *    several client accounts in a single act, allocated as
 *    the blotter allocates it (equal lots, the remainder one
 *    share each to the first accounts in the order named),
 *    and checked before it goes: every leg is read against
 *    its account before any leg settles, and a leg that
 *    would breach its account's cash, its holding, or its
 *    posture refuses the whole order before it goes, with
 *    the reason on its face.
 * 6. Algorithmic Trading — the player's standing instructions
 *    on the firm book, worked by the machine week by week.
 *    The machine obeys: it is the player's rules mechanized,
 *    distinct entire from the brokers' autonomy (Decision
 *    262), where a hired hand judges. The interaction rule:
 *    a name under a standing instruction is the machine's to
 *    work — an assigned broker's hand leaves instructed names
 *    alone on the firm book, in buys and in soured sells
 *    alike (the reservation stands in brokerAutonomy.ts) —
 *    and the player's own hand is never bound by it, the
 *    instruction being the player's to override or cancel.
 * 7. Co-Location — in the fast weeks of its era (read off the
 *    price record itself: the weeks the board's standing fell
 *    sharply, computed at the door in marketEngine), the
 *    co-located firm's orders execute at the week's opening
 *    standing — the standing the week opened at, the previous
 *    week's own — rather than the close the rest of the
 *    Street reads.
 */

/* ==================== THE TUNING ==================== */

/**
 * The share of an order's principal the crush takes from a
 * slipped fill (TUNING): two cents in the dollar — enough to
 * feel in a week's trading, never enough to counterfeit a
 * price move the record did not make.
 */
export const EXECUTION_SLIP_NUMERATOR = 2;
export const EXECUTION_SLIP_DENOMINATOR = 100;

/**
 * The share of its own principal a block worked on the floor
 * moves against the house (TUNING): three cents in the
 * dollar — the block's weight is heavier than the crush's
 * slip, and where both stand the greater names the fill.
 */
export const BLOCK_IMPACT_NUMERATOR = 3;
export const BLOCK_IMPACT_DENOMINATOR = 100;

/** The shares at which an order stands a block (TUNING): a thousand — the large end of the orders this game's books carry, where a single order's weight on the standing begins. */
export const BLOCK_ORDER_SHARES = 1000;

/** The shares at or under which an order stands small (TUNING): a hundred — the round lots the Exchange's own machine was chartered to carry. */
export const SMALL_ORDER_SHARES = 100;

/** The most shares the house machine works on one instruction in one week (TUNING): a hundred — a standing instruction is worked steadily, never dumped on the board in a morning. */
export const ALGO_MAX_SHARES_PER_WEEK = 100;

/**
 * The board's fall that makes a week a fast week of the
 * co-location era (TUNING): five in the hundred, read off the
 * price record itself — the mean move of every name quoted on
 * both mornings, at the door in marketEngine. The flash weeks
 * are not a calendar this build invents; they are the weeks
 * the record itself fell at the machines' speed.
 */
export const FAST_WEEK_BOARD_FALL_NUMERATOR = 5;
export const FAST_WEEK_BOARD_FALL_DENOMINATOR = 100;

/* ==================== THE NODES ==================== */

export const PRIVATE_WIRE_NODE_ID = "private-wire";
export const INSTINET_NODE_ID = "instinet";
export const DOT_NODE_ID = "dot-superdot";
export const FIX_NODE_ID = "fix-connectivity";
export const OMS_NODE_ID = "order-management-system";
export const ALGO_NODE_ID = "algorithmic-trading";
export const COLOCATION_NODE_ID = "co-location";

/** Whether the firm holds one routing-line node, read off the tree book as every holding is read. */
export function routingNodeHeld(state: GameState, nodeId: string): boolean {
  return techHoldingFor(state.techTree, nodeId) !== null;
}

/* ==================== THE STRAINED WEEKS ==================== */

/**
 * The strained weeks, each window cited to the record that
 * names it — no window stands here that the game's own
 * record does not carry:
 * - The crash's volume: the window the mood law already
 *   names (isCrashPeriod in marketEngine) — the panic weeks
 *   of October and November 1929, when the tape and the
 *   floor drowned together.
 * - The paperwork crunch: the design record's own research
 *   (Decision 39's groundwork in the brief) names fails to
 *   deliver at $4.1 billion in December 1968 and the
 *   Exchange closing on Wednesdays from June 12, 1968 for
 *   about eight months; the Era 4 rivals' register names
 *   the paperwork years outright. The window stands from
 *   the first Wednesday closing to the end of January 1969.
 * - The October break of 1987, the deepening financial
 *   crisis of October 2008, and the pandemic crash of March
 *   2020: the panic windows the mood law names around their
 *   packs' own event records.
 */
const STRAINED_WEEKS: ReadonlyArray<{ from: string; through: string }> = [
  { from: "1929-10-26", through: "1929-11-30" },
  { from: "1968-06-12", through: "1969-01-31" },
  { from: "1987-10-17", through: "1987-10-31" },
  { from: "2008-10-04", through: "2008-10-25" },
  { from: "2020-03-07", through: "2020-03-28" },
];

/** Whether the week's executions stand strained by the crush: the morning stands inside one of the named windows. */
export function isStrainedWeek(date: string): boolean {
  return STRAINED_WEEKS.some((w) => date >= w.from && date <= w.through);
}

/** Whether an order of this size stands a block: the large end of the book's orders, whose weight moves the standing it works on. */
export function isBlockOrder(shares: number): boolean {
  return shares >= BLOCK_ORDER_SHARES;
}

/** Whether an order of this size stands small: the round lots the Exchange's own machine carries. */
export function isSmallOrder(shares: number): boolean {
  return shares > 0 && shares <= SMALL_ORDER_SHARES;
}

/* ==================== THE EXECUTION STANDING ==================== */

/** The road an order travels: the floor, the public road every order has always worked — or the crossing, off the floor on Instinet, for blocks alone. */
export type OrderRoute = "floor" | "cross";

/** The price readings one order's execution standing is computed from, taken at the door that prices it. */
export interface ExecutionReadings {
  /** The order's principal at the week's standing, in cents. */
  standingPrincipalCents: number;
  /** The order's principal at the week's opening standing (the previous week's own), in cents — null where no earlier standing stands. */
  openingPrincipalCents: number | null;
  /** Whether the week stands a fast week of the co-location era, read off the price record at the door. */
  fastWeek: boolean;
}

/** How one order fills against the week's standing, and the words its face and its record carry. */
export interface ExecutionTerms {
  route: OrderRoute;
  /** The principal the order settles at, in cents. */
  principalCents: number;
  /** The order's principal at the week's standing, in cents, for the face's comparison. */
  standingPrincipalCents: number;
  kind:
    | "standing"
    | "slipped"
    | "blockMoved"
    | "crossed"
    | "crossedSlipped"
    | "opening";
  /** The words for the trade's own record, appended to its entry when it settles; null where the fill was the standing entire and no road earned a naming. */
  note: string | null;
  /** The words for the order's face before it goes; null where nothing about the fill wants stating. */
  faceNote: string | null;
  /** Why the order may not travel the road it asked for, where it may not; null where it may. */
  refusal: string | null;
}

function worsenedPrincipal(
  standingPrincipalCents: number,
  side: "buy" | "sell",
  numerator: number,
  denominator: number
): number {
  const taken = Math.round(
    (standingPrincipalCents * numerator) / denominator
  );
  return side === "buy"
    ? standingPrincipalCents + taken
    : standingPrincipalCents - taken;
}

function refusedTerms(
  route: OrderRoute,
  standingPrincipalCents: number,
  refusal: string
): ExecutionTerms {
  return {
    route,
    principalCents: standingPrincipalCents,
    standingPrincipalCents,
    kind: "standing",
    note: null,
    faceNote: null,
    refusal,
  };
}

/**
 * One order's execution standing (the foundation and rulings
 * 1–4 and 7, read together): the road it travels, the week's
 * strain, the firm's holdings on the routing line, and the
 * readings taken at its door. Pure arithmetic on the state
 * it is handed — the doors price the readings, this law
 * reads them.
 */
export function executionTermsFor(
  state: GameState,
  side: "buy" | "sell",
  shares: number,
  route: OrderRoute,
  readings: ExecutionReadings
): ExecutionTerms {
  const date = state.currentDate;
  const standing = readings.standingPrincipalCents;
  const strained = isStrainedWeek(date);
  const block = isBlockOrder(shares);
  const small = isSmallOrder(shares);

  if (route === "cross") {
    if (!block) {
      return refusedTerms(
        route,
        standing,
        "That order is no block, and the crossing takes blocks alone — the floor is its road."
      );
    }
    if (!routingNodeHeld(state, INSTINET_NODE_ID)) {
      return refusedTerms(
        route,
        standing,
        "The house holds no Instinet connection, and the crossing stands on it."
      );
    }
    if (strained && !routingNodeHeld(state, FIX_NODE_ID)) {
      // Ruling 4: a crossing arranged by telephone and paper
      // is reached by the crush as surely as the floor is.
      return {
        route,
        principalCents: worsenedPrincipal(
          standing,
          side,
          EXECUTION_SLIP_NUMERATOR,
          EXECUTION_SLIP_DENOMINATOR
        ),
        standingPrincipalCents: standing,
        kind: "crossedSlipped",
        note: "Crossed off the floor on Instinet, but the week's crush reached the crossing — arranged by telephone and paper, it filled away from the standing.",
        faceNote:
          "In the week's crush, a crossing arranged by telephone and paper fills away from the standing — the firm's machinery does not yet speak the venues' language.",
        refusal: null,
      };
    }
    return {
      route,
      principalCents: standing,
      standingPrincipalCents: standing,
      kind: "crossed",
      note: "Crossed off the floor on Instinet at the standing.",
      faceNote:
        "The block may cross off the floor on Instinet, executed whole at the standing.",
      refusal: null,
    };
  }

  // The floor road. Ruling 7 first: in a fast week the
  // co-located firm's orders price at the opening standing,
  // ahead of every strain the week carries.
  if (
    readings.fastWeek &&
    readings.openingPrincipalCents !== null &&
    routingNodeHeld(state, COLOCATION_NODE_ID)
  ) {
    return {
      route,
      principalCents: readings.openingPrincipalCents,
      standingPrincipalCents: standing,
      kind: "opening",
      note: "Filled at the week's opening standing, the firm's machines standing beside the Exchange's own.",
      faceNote:
        "The week's pace runs at the machines' speed: the firm's orders fill at the opening standing.",
      refusal: null,
    };
  }

  let numerator = 0;
  let denominator = 1;
  let kind: ExecutionTerms["kind"] = "standing";
  if (block) {
    numerator = BLOCK_IMPACT_NUMERATOR;
    denominator = BLOCK_IMPACT_DENOMINATOR;
    kind = "blockMoved";
  }
  if (strained) {
    if (routingNodeHeld(state, PRIVATE_WIRE_NODE_ID)) {
      // Ruling 1: the firm's own circuit holds its terms in
      // the crush. A block's own weight is not the road's
      // strain, and the wire does not cure it.
      if (!block) {
        return {
          route,
          principalCents: standing,
          standingPrincipalCents: standing,
          kind: "standing",
          note: "Worked on the firm's own wire, and held its terms in the crush.",
          faceNote:
            "The week's crush is straining the floor, but the firm's orders travel its own wire and hold their terms.",
          refusal: null,
        };
      }
    } else if (small && routingNodeHeld(state, DOT_NODE_ID)) {
      // Ruling 3: the small order on the Exchange's own
      // machine lands on time, strained weeks or not.
      return {
        route,
        principalCents: standing,
        standingPrincipalCents: standing,
        kind: "standing",
        note: "Routed on the Exchange's own machine, and landed on time in the crush.",
        faceNote:
          "The week's crush is straining the floor, but this order rides the Exchange's own machine and lands on time.",
        refusal: null,
      };
    } else if (
      EXECUTION_SLIP_NUMERATOR * denominator >
      numerator * EXECUTION_SLIP_DENOMINATOR
    ) {
      numerator = EXECUTION_SLIP_NUMERATOR;
      denominator = EXECUTION_SLIP_DENOMINATOR;
      kind = "slipped";
    }
  }

  if (numerator === 0) {
    return {
      route,
      principalCents: standing,
      standingPrincipalCents: standing,
      kind: "standing",
      note: null,
      faceNote: null,
      refusal: null,
    };
  }
  return {
    route,
    principalCents: worsenedPrincipal(standing, side, numerator, denominator),
    standingPrincipalCents: standing,
    kind,
    note:
      kind === "blockMoved"
        ? "The block was large enough to move the standing against the house as it worked."
        : "The order slipped in the week's crush and filled away from the standing.",
    faceNote:
      kind === "blockMoved"
        ? "An order of this size moves the standing against the house as it works on the floor."
        : "The week's crush is straining the floor: an order worked there fills away from the standing this week.",
    refusal: null,
  };
}

/* ==================== THE ORDER MANAGEMENT SYSTEM (Ruling 5) ==================== */

/** The doors the allocated order settles through, bound at the market door in the standing pattern of the books' reconciliations. */
export interface AllocatedOrderDoors {
  /** One leg's execution reading at the week's morning: its principal on the execution standing and its commission, or null where the name stands unquoted or untradable. */
  executionOn: (
    state: GameState,
    companyID: string,
    side: "buy" | "sell",
    shares: number
  ) => { principalCents: number; commissionCents: number } | null;
  /** The client trade door: placeKeyClientTrade, bound to the week's data. */
  placeKeyClientTrade: (
    state: GameState,
    clientId: string,
    companyID: string,
    side: "buy" | "sell",
    shares: number
  ) => { state: GameState; ok: boolean; message: string };
}

/**
 * The blotter's allocation of one order across the accounts
 * named, in the order named: equal lots to every account,
 * the remainder one share each to the first accounts — the
 * allocation the system's own face promises, read before any
 * leg is checked or settled.
 */
export function allocateOrderShares(
  totalShares: number,
  accountCount: number
): number[] {
  if (accountCount <= 0) return [];
  const base = Math.floor(totalShares / accountCount);
  const remainder = totalShares - base * accountCount;
  return Array.from({ length: accountCount }, (_, i) =>
    base + (i < remainder ? 1 : 0)
  );
}

/**
 * One order worked across several client accounts in a
 * single act (ruling 5): the Order Management System's own
 * work. The check stands before the order goes — every leg
 * read against its account's cash or holding, its closed
 * standing, and its posture — and a failing leg refuses the
 * whole order with the reason on its face, no leg settled,
 * no cent moved. The legs that pass settle through the
 * client trade door itself, on the floor road, so era
 * gating, the commission computation, the conduct law, and
 * the Decision 98 wall read exactly as they read for a
 * single account's order.
 */
export function executeAllocatedClientOrder(
  data: LoadedEraData,
  state: GameState,
  companyID: string,
  side: "buy" | "sell",
  totalShares: number,
  clientIds: string[],
  doors: AllocatedOrderDoors
): { state: GameState; ok: boolean; message: string } {
  if (!routingNodeHeld(state, OMS_NODE_ID)) {
    return {
      state,
      ok: false,
      message:
        "The house keeps no Order Management System, and an order worked across accounts is that system's work.",
    };
  }
  const company = data.companiesById[companyID];
  const label = company?.eraAbbreviation ?? company?.name ?? companyID;
  if (!company) {
    return { state, ok: false, message: "That issue is not listed on the board." };
  }
  if (!Number.isInteger(totalShares) || totalShares <= 0) {
    return {
      state,
      ok: false,
      message: "Enter a whole number of shares greater than zero.",
    };
  }
  if (clientIds.length === 0) {
    return {
      state,
      ok: false,
      message: "Name at least one account for the order to stand across.",
    };
  }

  const legs = allocateOrderShares(totalShares, clientIds.length)
    .map((shares, i) => ({ clientId: clientIds[i]!, shares }))
    .filter((leg) => leg.shares > 0);

  // The pre-trade check: every leg read before any leg goes.
  for (const leg of legs) {
    const account = state.clientBook.keyClients.find(
      (c) => c.id === leg.clientId
    );
    const record = getRosterRecordById(data.clientRoster, leg.clientId);
    const clientName = record?.name ?? leg.clientId;
    const refuse = (reason: string) => ({
      state,
      ok: false,
      message: `The order was checked before it went, and the check refused it: ${reason}`,
    });
    if (!account) {
      return refuse(`${clientName} stands in no account in the Client Book.`);
    }
    if (account.closedDate !== null) {
      return refuse(`${clientName}'s account is closed.`);
    }
    if (record?.controlStyle === "mandate") {
      return refuse(
        `${clientName} holds a Mandate account, and the system works no mandate — its signed slips are the client's own road.`
      );
    }
    const reading = doors.executionOn(state, companyID, side, leg.shares);
    if (!reading) {
      return refuse(`${label} stands unquoted or untradable this morning.`);
    }
    if (side === "buy") {
      const needed = reading.principalCents + reading.commissionCents;
      if (account.cashCents < needed) {
        return refuse(
          `${clientName}'s segregated account holds ${formatMoney(account.cashCents)}, below the ${formatMoney(needed)} the leg asks of it.`
        );
      }
    } else {
      const held = account.holdings[companyID]?.shares ?? 0;
      if (held < leg.shares) {
        return refuse(
          `${clientName}'s account holds ${held} shares of ${label}, fewer than the ${leg.shares} the leg asks of it.`
        );
      }
    }
  }

  // The order goes: leg by leg through the client door, in
  // the order the accounts were named.
  let working = state;
  let settledLegs = 0;
  for (const leg of legs) {
    const result = doors.placeKeyClientTrade(
      working,
      leg.clientId,
      companyID,
      side,
      leg.shares
    );
    if (!result.ok) {
      // The check read every leg before any went; a leg the
      // door still refuses is named as it stands, with the
      // legs already settled standing settled.
      return {
        state: working,
        ok: false,
        message: `The order was checked and went, and a leg was refused at the door: ${result.message} ${settledLegs} of ${legs.length} legs stand settled.`,
      };
    }
    working = result.state;
    settledLegs += 1;
  }
  return {
    state: working,
    ok: true,
    message: `The system worked one ${side === "buy" ? "purchase" : "sale"} of ${totalShares} ${label} across ${legs.length} ${legs.length === 1 ? "account" : "accounts"}, allocated as the blotter allocates it.`,
  };
}

/* ==================== THE STANDING INSTRUCTIONS (Ruling 6) ==================== */

/** The standing instructions on the firm book, in the order the player set them: a save written before the routing line stood reads as none standing. */
export function standingInstructionsOf(state: GameState): StandingInstruction[] {
  return state.standingInstructions ?? [];
}

/**
 * Sets one standing instruction on the firm book (ruling 6):
 * the player's own act, at the player's own door. The
 * Algorithmic Trading system must stand held — the machine
 * that works the rules is the purchase — and one instruction
 * stands on a name: setting another for the same name
 * replaces the first, its replacement stated in the answer.
 */
export function setStandingInstruction(
  state: GameState,
  companyID: string,
  kind: "accumulate" | "distribute",
  targetShares: number
): { state: GameState; ok: boolean; message: string } {
  if (!routingNodeHeld(state, ALGO_NODE_ID)) {
    return {
      state,
      ok: false,
      message:
        "The house keeps no algorithmic trading system, and a standing instruction is that system's charge.",
    };
  }
  if (
    !Number.isInteger(targetShares) ||
    targetShares < 0 ||
    (kind === "accumulate" && targetShares <= 0)
  ) {
    return {
      state,
      ok: false,
      message:
        kind === "accumulate"
          ? "Enter a whole standing of shares greater than zero for the machine to gather toward."
          : "Enter a whole standing of shares, zero or more, for the machine to deal down to.",
    };
  }
  const existing = standingInstructionsOf(state);
  const replaced = existing.some((i) => i.companyID === companyID);
  const instruction: StandingInstruction = {
    id: `standing-${companyID}`,
    companyID,
    kind,
    targetShares,
    setDate: state.currentDate,
  };
  const next: GameState = {
    ...state,
    standingInstructions: [
      ...existing.filter((i) => i.companyID !== companyID),
      instruction,
    ],
  };
  return {
    state: next,
    ok: true,
    message: replaced
      ? `The standing instruction on that name is replaced: the machine will ${kind === "accumulate" ? "gather toward" : "deal down to"} a standing of ${targetShares} shares, week by week.`
      : `The standing instruction stands: the machine will ${kind === "accumulate" ? "gather toward" : "deal down to"} a standing of ${targetShares} shares in that name, week by week.`,
  };
}

/** Cancels one standing instruction by its id: the player's own act, and the machine works the name no more. */
export function cancelStandingInstruction(
  state: GameState,
  instructionId: string
): { state: GameState; ok: boolean; message: string } {
  const existing = standingInstructionsOf(state);
  if (!existing.some((i) => i.id === instructionId)) {
    return {
      state,
      ok: false,
      message: "No standing instruction by that name stands on the book.",
    };
  }
  return {
    state: {
      ...state,
      standingInstructions: existing.filter((i) => i.id !== instructionId),
    },
    ok: true,
    message: "The standing instruction is cancelled, and the machine works that name no more.",
  };
}

/** The doors the instruction step settles through, bound at the market door in the standing pattern of the books' reconciliations. */
export interface StandingInstructionDoors {
  /** The company label the week's record names. */
  labelOf: (companyID: string) => string;
  /** The firm trade door: executeFirmTrade, bound to the week's data. */
  executeFirmTrade: (
    state: GameState,
    companyID: string,
    side: "buy" | "sell",
    shares: number
  ) => { state: GameState; ok: boolean; message: string };
}

/** What one week's machine work did, for the step that wires it into the week's books, notices, and counters. */
export interface StandingInstructionStep {
  cashCents: number;
  holdings: Record<string, HoldingPosition>;
  /** The instruction book after the week's work: completed instructions retired, the rest standing. */
  instructions: StandingInstruction[];
  /** The week's new firm ledger entries the work wrote, in the order the work wrote them. */
  firmEntries: LedgerEntry[];
  /** The week's notices: one line for each instruction the machine worked or completed. */
  notices: WeekNotice[];
  firmCommissionsPaidDeltaCents: number;
  firmRealizedDeltaCents: number;
  tradesSettledDelta: number;
  /** The morning the machine stands marked as having worked: the step's own clock. */
  lastInstructionWorkDate: string;
}

/**
 * The machine's weekly work (ruling 6), seated in the weekly
 * chain after the brokers' own work: for each standing
 * instruction, in the order the player set them, one order
 * toward the target standing at the week's standing prices,
 * through the firm trade door itself — so the execution
 * standing, the commission computation, and every law of the
 * door read exactly as they read for the player's hand. An
 * instruction whose standing stands reached retires with a
 * notice; an instruction the door refuses (no cash, no
 * quotation, a judgment standing) stands unworked that week
 * and is named in no notice — the machine's silence is the
 * honest report of a rule it could not work, and the rule
 * stands for the next week. Idempotent by its morning, as
 * the autonomy step is by its own: a morning already worked
 * is never worked again.
 */
export function reconcileStandingInstructions(
  state: GameState,
  toDate: string,
  doors: StandingInstructionDoors
): StandingInstructionStep {
  const unchanged: StandingInstructionStep = {
    cashCents: state.cashCents,
    holdings: state.holdings,
    instructions: standingInstructionsOf(state),
    firmEntries: [],
    notices: [],
    firmCommissionsPaidDeltaCents: 0,
    firmRealizedDeltaCents: 0,
    tradesSettledDelta: 0,
    lastInstructionWorkDate: toDate,
  };
  if (state.lastInstructionWorkDate === toDate) return unchanged;
  if (!routingNodeHeld(state, ALGO_NODE_ID)) {
    return { ...unchanged, instructions: standingInstructionsOf(state) };
  }

  const historyBefore = state.history;
  let working: GameState = { ...state, currentDate: toDate };
  const notices: WeekNotice[] = [];
  const standing: StandingInstruction[] = [];

  for (const instruction of standingInstructionsOf(state)) {
    const held = working.holdings[instruction.companyID]?.shares ?? 0;
    const label = doors.labelOf(instruction.companyID);
    const complete =
      instruction.kind === "accumulate"
        ? held >= instruction.targetShares
        : held <= instruction.targetShares;
    if (complete) {
      notices.push({
        date: toDate,
        kind: "tech",
        text: `The standing instruction on ${label} stands complete: the firm holds ${held} shares against its standing of ${instruction.targetShares}, and the machine's charge on that name is ended.`,
      });
      continue;
    }

    const side = instruction.kind === "accumulate" ? "buy" : "sell";
    const distance =
      instruction.kind === "accumulate"
        ? instruction.targetShares - held
        : held - instruction.targetShares;
    let shares = Math.min(ALGO_MAX_SHARES_PER_WEEK, distance);
    let settled = false;
    while (shares >= 1) {
      const result = doors.executeFirmTrade(
        working,
        instruction.companyID,
        side,
        shares
      );
      if (result.ok) {
        working = result.state;
        settled = true;
        break;
      }
      shares = Math.floor(shares / 2);
    }
    if (settled) {
      const heldAfter =
        working.holdings[instruction.companyID]?.shares ?? 0;
      notices.push({
        date: toDate,
        kind: "tech",
        text: `The house machine worked its standing instruction on ${label}: ${side === "buy" ? "bought" : "sold"} ${shares} shares toward the standing of ${instruction.targetShares} — the firm now holds ${heldAfter}.`,
      });
      // An order that lands the standing exactly retires the
      // instruction this week, its completion standing in the
      // notice above beside the work that finished it.
      const nowComplete =
        instruction.kind === "accumulate"
          ? heldAfter >= instruction.targetShares
          : heldAfter <= instruction.targetShares;
      if (!nowComplete) standing.push(instruction);
    } else {
      standing.push(instruction);
    }
  }

  const newEntryCount = working.history.length - historyBefore.length;
  const firmEntries =
    newEntryCount > 0
      ? [...working.history.slice(0, newEntryCount)].reverse()
      : [];

  return {
    cashCents: working.cashCents,
    holdings: working.holdings,
    instructions: standing,
    firmEntries,
    notices,
    firmCommissionsPaidDeltaCents:
      working.cumulativeCommissionsPaidCents -
      state.cumulativeCommissionsPaidCents,
    firmRealizedDeltaCents:
      (working.cumulativeRealizedGainsCents ?? 0) -
      (state.cumulativeRealizedGainsCents ?? 0),
    tradesSettledDelta: working.tradesSettled - state.tradesSettled,
    lastInstructionWorkDate: toDate,
  };
}
