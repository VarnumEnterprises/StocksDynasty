import { getRosterRecordById } from "./clientBook";
import { formatDateMedium, formatMoney } from "./formatting";
import {
  SKILL_MAX_LEVEL,
  brokerIdOfAccount,
  brokerIdOfPooled,
  brokerPayRuleOn,
  brokerSkillWord,
  capacityMonthKeyOf,
  firmSeedFor,
  rosterOf,
  skillLevelOf,
  staffBrokerFor,
  staffPoolStandsOn,
  staffingBoard,
  variationHash,
} from "./staffing";
import { inheritingHouse, recordRivalInheritance } from "./socialBooks";
import type {
  BrokerDemand,
  ClientBookState,
  EraClientRosterFile,
  GameState,
  LedgerEntry,
  LoadedEraData,
  RivalsState,
  StaffBroker,
  StaffingState,
  WeekNotice,
} from "./types";

/**
 * The staff market (Staff Competition and Skills — Gregory's
 * directive, Dec 29, 2026): the hiring pool as a market, the
 * demands the street lays in front of the firm's own
 * brokers, the departures those demands settle, and the
 * seasoning a broker gains by service or by the firm's
 * money. The directive reverses the poaching half of the
 * Dec 27, 2026 ruling — a broker may take another house's
 * offer — and leaves its dismissal half standing entire: no
 * control in this build lets a broker go, and a broker
 * leaves the roster by the broker's own act alone.
 *
 * The shape, as built:
 *
 * - Competitive hiring. The pool is a market, not a shelf:
 *   at each month's turn the street may take one of the
 *   candidates who stood on the firm's board the month
 *   before and were passed on, and a taken candidate is
 *   never offered again (the board derives from the pool
 *   less the roster and less the takings, in staffing.ts).
 *   The firm's own brokers stand in the same market from
 *   the other side: the offers other houses make them are
 *   the demands below.
 * - Demands. A hired broker of some service may lay another
 *   house's offer in front of the player: a wage — the
 *   broker's standing wage under the pay law in force,
 *   raised by the market's premium — and a morning it
 *   lapses. Meet it (meetBrokerDemand) and the broker stays
 *   on the agreed wage, which the weekly payroll settlement
 *   reads in place of the rule's wage for that broker alone:
 *   through the standing pay machinery, no side channel, so
 *   a met demand's owing accrues on the broker's own line
 *   and feeds the bankruptcy road's payroll reading exactly
 *   as any wage's does. Refuse it (refuseBrokerDemand), or
 *   let it stand unanswered past its morning, and the
 *   broker takes the offer and goes, in the departure
 *   settlement below — reported in the week's notices and
 *   the firm's ledger, never silent.
 * - The departure. The broker's standing payroll owing is
 *   settled at the door out of the firm's cash, in the
 *   payroll's own order (salary first, then share), capped
 *   at the cash the firm holds; what the cash cannot cover
 *   is struck with the broker's line, and the entry states
 *   both figures plain. The unsettled period's commissions
 *   fall with the line — their share never fell due. The
 *   broker's book is dealt client by client by the seed:
 *   an account that follows the broker closes on the firm's
 *   book in Decision 90's form (the record kept, the
 *   client's money the client's own throughout, Decision
 *   98) and is named to the offering house in the street's
 *   inheritance ledger where a house stands seated
 *   (Decision 88, the kind "brokerBookFollowed"); an
 *   account that stays returns to the head broker's book,
 *   its line written. The pooled book is the firm's, not
 *   the broker's: seated with a departing broker, it
 *   returns to the head broker's book entire.
 * - Seasoning. A broker's grade rises on two roads: service
 *   (a grade for every twenty-six weeks on the roster) and
 *   training (the player pays to complete the grade at
 *   once, at a price keyed to the era's wage law and the
 *   grade being bought — the era scaling the directive
 *   settles, on the pay rules' own dated forms). The grade
 *   shows where the game already reads a broker: the key
 *   clients the broker serves well (staffing.ts) and the
 *   orders the broker's own hand works in a week
 *   (brokerAutonomy.ts).
 * - The head broker stands outside the market entire. The
 *   head broker is the player's own figure — the house
 *   itself: no demand is dealt to that desk, no offer
 *   reaches it, no training is bought for it, and its grade
 *   never moves.
 *
 * Everything here is dealt by the variation hash of the
 * firm's seed, the morning, and the names in question
 * (Decision 89's seeded variation, no runtime intelligence),
 * so the same state stepped twice meets the same market
 * twice, and a save restored mid-run replays the run entire.
 * The weekly step is idempotent by its morning, as the
 * brokers' work is by theirs. No broker is invented outside
 * the pool the game carries: the pool is Era 1's twelve
 * people, and in later eras the board stands empty and the
 * takings sleep — the later eras' pool depth is the Data
 * lane's population work, as it already stood, and this
 * build names that limit rather than papering it.
 */

/* ==================== THE TUNING ==================== */

/** The weeks of service that earn one grade of seasoning on the service road (TUNING): half a year at the desk. */
export const SKILL_SERVICE_WEEKS_PER_LEVEL = 26;

/** The service a broker must stand before the street's offers reach the desk (TUNING): a quarter of a year — the market shops work it has had time to see. */
export const DEMAND_MIN_SERVICE_WEEKS = 13;

/** The weeks a demand stands open for the player's answer (TUNING): four — the unattended window's own span, the house's standing patience for paper that waits. */
export const DEMAND_WINDOW_WEEKS = 4;

/**
 * The premium a demand asks over the broker's standing wage
 * (TUNING): a quarter again — the raise the offering house
 * puts on the table, keyed to the era through the wage it
 * raises.
 */
export const DEMAND_RAISE_NUMERATOR = 5;
export const DEMAND_RAISE_DENOMINATOR = 4;

/**
 * The months in which the street takes a passed-on
 * candidate (TUNING): one month in eight, dealt by the seed
 * — steady enough that a passed-on name can be gone when
 * next looked for, sparse enough that the pool's twelve
 * people are not drained out from under the era.
 */
export const MARKET_TAKE_DIVISOR = 8;

/**
 * The weeks of the standing wage one grade of training
 * costs, per grade being bought (TUNING): ten weeks' pay
 * for the first grade past the first, twenty for the next,
 * and so on — the price keyed to the era through the pay
 * rule in force on the morning of the purchase, so Era 1's
 * schooling is Era 1 money and the century's end pays the
 * century's end's wages for the same grade.
 */
export const TRAINING_WAGE_WEEKS_PER_LEVEL = 10;

/**
 * The divisor a week's demand dealing reads for a broker of
 * one grade (TUNING): the dealing fires one week in
 * (104 − 13 × grade) — a green broker is shopped for about
 * once in two years, a broker of the fifth grade about once
 * in nine months, the street's appetite following the
 * seasoning it can see.
 */
export function demandDivisorForLevel(level: number): number {
  return Math.max(39, 104 - 13 * Math.max(0, Math.min(SKILL_MAX_LEVEL, level)));
}

/** The non-negative reading of a variation hash modulo a divisor. */
function dealtReading(
  seed: string,
  salt: string,
  key: string,
  divisor: bigint
): bigint {
  const hash = variationHash(`${seed}|${salt}|${key}`);
  return ((hash % divisor) + divisor) % divisor;
}

/** The grade service alone has earned at a count of weeks: one for every standing span of the service road, capped at the market's highest grade. */
export function serviceLevelForWeeks(serviceWeeks: number): number {
  return Math.min(
    SKILL_MAX_LEVEL,
    Math.floor(Math.max(0, serviceWeeks) / SKILL_SERVICE_WEEKS_PER_LEVEL)
  );
}

/** A broker's standing grade as the market keeps it: the higher of the stored grade and the service road's grade, never above the market's highest. The stored grade already carries every grade training bought — the purchase writes it at the act — so trainedLevels, which counts the grades training bought and nothing else (Bug Sweep 2, B-7), is not a third road into the grade. */
function effectiveSkillLevel(broker: StaffBroker): number {
  return Math.max(
    skillLevelOf(broker),
    serviceLevelForWeeks(broker.serviceWeeks ?? 0)
  );
}

/* ==================== TRAINING (the player's act) ==================== */

/**
 * The price of buying one broker's next grade of seasoning
 * outright, in cents: the standing wage under the pay rule
 * in force on the morning, times the training weeks, times
 * the grade being bought — era-keyed through the wage law
 * entire, as the directive settles the scaling.
 */
export function trainingCostCentsOn(
  isoDate: string,
  currentLevel: number
): number {
  const rule = brokerPayRuleOn(isoDate);
  return (
    rule.weeklySalaryCents *
    TRAINING_WAGE_WEEKS_PER_LEVEL *
    (Math.max(0, currentLevel) + 1)
  );
}

/**
 * Buys one grade of seasoning for one hired broker, at the
 * player's act: the era's own forms of training — schooling,
 * the house's courses — paid out of the firm's cash at the
 * era-keyed price, the grade standing from the purchase.
 * Training is a purchase, not a wage: a firm whose cash
 * cannot cover the price is refused, and nothing stands
 * owing for it on any line. The head broker takes no
 * training: the head broker is the house itself, and the
 * player's own hand is not schooled by the market.
 */
export function trainBroker(
  state: GameState,
  brokerId: string
): { state: GameState; ok: boolean; message: string } {
  const staffing = rosterOf(state);
  const broker = staffBrokerFor(staffing, brokerId);
  if (!broker) {
    return {
      state,
      ok: false,
      message: "No such broker stands on the roster.",
    };
  }
  if (broker.isHeadBroker) {
    return {
      state,
      ok: false,
      message:
        "The head broker is the house itself: no training is bought for that desk.",
    };
  }
  const level = effectiveSkillLevel(broker);
  if (level >= SKILL_MAX_LEVEL) {
    return {
      state,
      ok: false,
      message: `${broker.name} stands at the highest grade the market knows: no training stands beyond it.`,
    };
  }
  const cost = trainingCostCentsOn(state.currentDate, level);
  if (state.cashCents < cost) {
    return {
      state,
      ok: false,
      message: `The firm cannot cover the ${formatMoney(cost)} the training costs: the purchase is refused, and nothing stands owing for it.`,
    };
  }
  const nextLevel = level + 1;
  const entry: LedgerEntry = {
    id: `training-${broker.id}-${state.currentDate}-to-${nextLevel}`,
    date: state.currentDate,
    // A training purchase is not a wage (Bug Sweep 2, B-4):
    // it writes under its own category, so no reader of the
    // salary category — the payroll's own entries alone —
    // ever sums it into salaries paid.
    category: "training",
    summary: `Training for ${broker.name}: the firm paid ${formatMoney(cost)} for the schooling that completes a grade of seasoning, and the broker stands ${brokerSkillWord(nextLevel)} from it.`,
    cashDeltaCents: -cost,
  };
  const notice: WeekNotice = {
    date: state.currentDate,
    kind: "event",
    text: `${broker.name} has been sent for training at the firm's expense, and stands ${brokerSkillWord(nextLevel)} from it.`,
  };
  return {
    state: {
      ...state,
      cashCents: state.cashCents - cost,
      staffing: {
        ...staffing,
        brokers: staffing.brokers.map((entry) =>
          entry.id === brokerId
            ? {
                ...entry,
                // trainedLevels counts the grades training
                // bought, and only those (Bug Sweep 2, B-7):
                // this purchase bought the one grade, so the
                // count rises by one, whatever the service
                // road had already earned toward the grade the
                // broker now stands at. The grade itself stands
                // on skillLevel, exactly as before, so the
                // broker's effective level is unchanged by the
                // field's correction.
                trainedLevels: (entry.trainedLevels ?? 0) + 1,
                skillLevel: nextLevel,
              }
            : entry
        ),
      },
      history: [entry, ...state.history],
      weekNotices: [notice, ...state.weekNotices],
      carriedActNotices: [notice, ...(state.carriedActNotices ?? [])],
    },
    ok: true,
    message: `${broker.name} stands ${brokerSkillWord(nextLevel)}: the training cost the firm ${formatMoney(cost)}.`,
  };
}

/* ==================== DEMANDS (the player's answers) ==================== */

/**
 * Meets one broker's standing demand, at the player's act:
 * the broker stays, engaged at the demanded wage from this
 * morning. The agreed wage stands on the broker's own line
 * and is read by the weekly payroll settlement in place of
 * the pay rule's wage for that broker alone — the standing
 * machinery entire, so the first settlement under the new
 * terms pays it, or stands it owing, exactly as it pays any
 * wage. No cash moves at the act: a wage is paid as the
 * payroll settles, as it always is.
 */
export function meetBrokerDemand(
  state: GameState,
  brokerId: string
): { state: GameState; ok: boolean; message: string } {
  const staffing = rosterOf(state);
  const broker = staffBrokerFor(staffing, brokerId);
  if (!broker) {
    return {
      state,
      ok: false,
      message: "No such broker stands on the roster.",
    };
  }
  if (broker.isHeadBroker) {
    // The head broker stands outside the market entire (Bug
    // Sweep 2, B-U2): no demand is ever dealt to that desk, and
    // no answer — meeting or refusing — may settle on its line,
    // whatever a save carries written there.
    return {
      state,
      ok: false,
      message:
        "The head broker is the house itself: no demand stands on that desk for the house to meet.",
    };
  }
  const demand = broker.standingDemand ?? null;
  if (!demand) {
    return {
      state,
      ok: false,
      message: `${broker.name} has laid no demand in front of the house.`,
    };
  }
  const entry: LedgerEntry = {
    id: `demand-met-${broker.id}-${state.currentDate}`,
    date: state.currentDate,
    category: "event",
    summary: `${broker.name}'s demand is met: the offer of ${demand.houseName} is answered, and the broker stands engaged at ${formatMoney(demand.demandedWeeklySalaryCents)} a week from this morning, under the standing payroll.`,
    cashDeltaCents: 0,
  };
  const notice: WeekNotice = {
    date: state.currentDate,
    kind: "event",
    text: `A Demand Met — ${broker.name} stays with the house, at ${formatMoney(demand.demandedWeeklySalaryCents)} a week.`,
  };
  return {
    state: {
      ...state,
      staffing: {
        ...staffing,
        brokers: staffing.brokers.map((entry) =>
          entry.id === brokerId
            ? {
                ...entry,
                agreedWeeklySalaryCents: demand.demandedWeeklySalaryCents,
                standingDemand: null,
              }
            : entry
        ),
      },
      history: [entry, ...state.history],
      weekNotices: [notice, ...state.weekNotices],
      carriedActNotices: [notice, ...(state.carriedActNotices ?? [])],
    },
    ok: true,
    message: `${broker.name} stays, at ${formatMoney(demand.demandedWeeklySalaryCents)} a week.`,
  };
}

/* ==================== THE DEPARTURE ==================== */

interface DepartureFacts {
  cashCents: number;
  staffing: StaffingState;
  clientBook: ClientBookState;
  rivals: RivalsState;
  firmEntries: LedgerEntry[];
  notices: WeekNotice[];
}

/**
 * Settles one broker's departure to the offering house, on
 * the morning it falls: the owing paid at the door in the
 * payroll's order, the book dealt client by client, the
 * pooled book returned home, the roster line struck — the
 * whole of it written into the firm's ledger, the clients'
 * own histories, the street's inheritance ledger, and the
 * week's notices. Client money is never the firm's to move
 * in any of it (Decision 98): a following account closes
 * with its money standing on its own record, exactly as a
 * dated exit closes.
 */
function settleBrokerDeparture(
  roster: EraClientRosterFile,
  seed: string,
  toDate: string,
  broker: StaffBroker,
  cause: "refused" | "unanswered",
  facts: {
    cashCents: number;
    staffing: StaffingState;
    clientBook: ClientBookState;
    rivals: RivalsState;
  }
): DepartureFacts {
  const demand = broker.standingDemand ?? null;
  const houseName = demand?.houseName ?? "another house";
  const rivalId = demand?.rivalId ?? null;

  // The owing at the door, in the payroll's own order:
  // salary first, then share, capped at the cash the firm
  // holds — the settlement never takes the cash below
  // nothing for a departure's sake, as it never does for a
  // settlement's. What the cash cannot cover is struck with
  // the line, and the entry states it.
  let cash = Math.max(facts.cashCents, 0);
  const salaryPaid = Math.min(cash, broker.salaryOwedCents);
  cash -= salaryPaid;
  const sharePaid = Math.min(cash, broker.shareOwedCents);
  cash -= sharePaid;
  const paidOut = salaryPaid + sharePaid;
  const owingTotal = broker.salaryOwedCents + broker.shareOwedCents;
  const struck = owingTotal - paidOut;
  const nextCash = facts.cashCents - paidOut;

  // The book, dealt client by client: the seed decides
  // which accounts follow the broker out, and which return
  // to the head broker's book.
  let followedCount = 0;
  let returnedCount = 0;
  let nextRivals = facts.rivals;
  const nextClients = facts.clientBook.keyClients.map((account) => {
    if (
      account.closedDate !== null ||
      brokerIdOfAccount(account) !== broker.id
    ) {
      return account;
    }
    const clientName =
      getRosterRecordById(roster, account.id)?.name ?? account.id;
    const follows =
      dealtReading(
        seed,
        "book-follows",
        `${broker.id}|${account.id}|${toDate}`,
        2n
      ) === 0n;
    if (follows) {
      followedCount += 1;
      if (rivalId !== null) {
        nextRivals = recordRivalInheritance(nextRivals, {
          date: toDate,
          kind: "brokerBookFollowed",
          subjectName: clientName,
          rivalId,
          count: 1,
        });
      }
      return {
        ...account,
        closedDate: toDate,
        activeOrder:
          account.activeOrder?.status === "pending"
            ? { ...account.activeOrder, status: "expired" as const }
            : account.activeOrder,
        history: [
          {
            id: `cb-followed-${account.id}-${toDate}`,
            date: toDate,
            category: "client" as const,
            summary: `${broker.name} has left the firm for ${houseName}, and this account followed the broker there. The firm keeps the record on its book.`,
            cashDeltaCents: 0,
          },
          ...account.history,
        ],
      };
    }
    returnedCount += 1;
    return {
      ...account,
      brokerId: null,
      history: [
        {
          id: `cb-returned-${account.id}-${toDate}`,
          date: toDate,
          category: "client" as const,
          summary: `${broker.name} has left the firm, and this account returns to the head broker's book.`,
          cashDeltaCents: 0,
        },
        ...account.history,
      ],
    };
  });

  // The pooled book is the firm's, not the broker's: seated
  // with the departing broker, it returns home entire.
  const pooledSeated =
    brokerIdOfPooled(facts.clientBook.pooled) === broker.id;
  const nextBook: ClientBookState = {
    ...facts.clientBook,
    keyClients: nextClients,
    pooled: pooledSeated
      ? { ...facts.clientBook.pooled, brokerId: null }
      : facts.clientBook.pooled,
  };

  const nextStaffing: StaffingState = {
    ...facts.staffing,
    brokers: facts.staffing.brokers.filter((entry) => entry.id !== broker.id),
  };

  const owingClause =
    owingTotal > 0
      ? ` The payroll owing on the broker's line — ${formatMoney(broker.salaryOwedCents)} of salary and ${formatMoney(broker.shareOwedCents)} of share — was settled at the door: ${formatMoney(paidOut)} paid${
          struck > 0
            ? `, and ${formatMoney(struck)} struck with the line, the cash covering no more`
            : ""
        }.`
      : "";
  const periodClause =
    broker.periodCommissionCents > 0
      ? ` The period's unsettled commissions on the broker's book fall with the line; their share never fell due.`
      : "";
  const entry: LedgerEntry = {
    id: `broker-departure-${broker.id}-${toDate}`,
    date: toDate,
    category: "event",
    summary:
      cause === "refused"
        ? `${broker.name} has taken the offer of ${houseName} and left the firm, the house having refused the demand.${owingClause}${periodClause}`
        : `${broker.name} has taken the offer of ${houseName} and left the firm, the demand having stood unanswered past its morning.${owingClause}${periodClause}`,
    cashDeltaCents: -paidOut,
  };

  const bookParts: string[] = [];
  if (followedCount > 0) {
    bookParts.push(
      `${followedCount} of the broker's ${followedCount === 1 ? "client" : "clients"} followed the broker there`
    );
  }
  if (returnedCount > 0) {
    bookParts.push(
      `${returnedCount} ${returnedCount === 1 ? "returns" : "return"} to the head broker's book`
    );
  }
  if (pooledSeated) {
    bookParts.push("the pooled book returns to the head broker's book");
  }
  const bookClause =
    bookParts.length > 0
      ? ` ${bookParts.join("; ")}.`
      : " The broker's book stood empty.";
  const notice: WeekNotice = {
    date: toDate,
    kind: "client",
    text:
      cause === "refused"
        ? `Gone to ${houseName} — The house refused ${broker.name}'s demand, and the broker has taken the offer of ${houseName}.${bookClause}`
        : `Gone to ${houseName} — ${broker.name}'s demand stood unanswered past its morning, and the broker has taken the offer of ${houseName}.${bookClause}`,
  };

  return {
    cashCents: nextCash,
    staffing: nextStaffing,
    clientBook: nextBook,
    rivals: nextRivals,
    firmEntries: [entry],
    notices: [notice],
  };
}

/**
 * Refuses one broker's standing demand, at the player's
 * act: the broker takes the other house's offer on the
 * morning of the refusal, and the departure settles entire
 * — the ruling's road for a refusal, with no waiting for
 * the deadline the answer has already overtaken.
 */
export function refuseBrokerDemand(
  data: LoadedEraData,
  state: GameState,
  brokerId: string
): { state: GameState; ok: boolean; message: string } {
  const staffing = rosterOf(state);
  const broker = staffBrokerFor(staffing, brokerId);
  if (!broker) {
    return {
      state,
      ok: false,
      message: "No such broker stands on the roster.",
    };
  }
  if (broker.isHeadBroker) {
    // The head-broker guard (Bug Sweep 2, B-U2): a refusal
    // settles a departure entire, and the head broker's line
    // may never be struck by one — the market deals no demand
    // to that desk, and this act answers none that a save
    // carries written there.
    return {
      state,
      ok: false,
      message:
        "The head broker is the house itself: no demand stands on that desk for the house to refuse.",
    };
  }
  if (!broker.standingDemand) {
    return {
      state,
      ok: false,
      message: `${broker.name} has laid no demand in front of the house.`,
    };
  }
  const settled = settleBrokerDeparture(
    data.clientRoster,
    firmSeedFor(state),
    state.currentDate,
    broker,
    "refused",
    {
      cashCents: state.cashCents,
      staffing,
      clientBook: state.clientBook,
      rivals: state.rivals,
    }
  );
  return {
    state: {
      ...state,
      cashCents: settled.cashCents,
      staffing: settled.staffing,
      clientBook: settled.clientBook,
      rivals: settled.rivals,
      history: [...settled.firmEntries, ...state.history],
      weekNotices: [...settled.notices, ...state.weekNotices],
      carriedActNotices: [...settled.notices, ...(state.carriedActNotices ?? [])],
    },
    ok: true,
    message: `${broker.name} has taken the offer and gone.`,
  };
}

/* ==================== THE WEEKLY STEP ==================== */

/** What one week's staff market did, for the step that wires it into the week's books, notices, and counters. */
export interface StaffMarketStep {
  cashCents: number;
  staffing: StaffingState;
  clientBook: ClientBookState;
  rivals: RivalsState;
  firmEntries: LedgerEntry[];
  notices: WeekNotice[];
  /** The morning the market stands marked as having read: the step's own clock, seated by every reading. */
  lastStaffMarketDate: string;
}

/**
 * The staff market's weekly reading, seated in the weekly
 * chain after the standing guard, on the week's settled
 * books. In its order: the hired brokers' service is
 * counted and their seasoning read from it; the demands
 * whose mornings have come settle their departures; the
 * street deals new demands to the brokers it shops; and at
 * the month's turn, the street takes its passed-on
 * candidate. Idempotent by its morning — the state's read
 * mark is the step's whole clock — and the first sight of a
 * state seats the mark by the reading itself, the monthly
 * taking alone waiting for a seated mark: no month behind a
 * save is harvested behind its back.
 */
export function reconcileStaffMarket(
  data: LoadedEraData,
  state: GameState,
  toDate: string
): StaffMarketStep {
  const seated = state.lastStaffMarketDate ?? null;
  const untouched: StaffMarketStep = {
    cashCents: state.cashCents,
    staffing: rosterOf(state),
    clientBook: state.clientBook,
    rivals: state.rivals,
    firmEntries: [],
    notices: [],
    lastStaffMarketDate: seated ?? toDate,
  };
  if (seated === toDate) return untouched;

  const seed = firmSeedFor(state);
  const rule = brokerPayRuleOn(toDate);
  let cashCents = state.cashCents;
  let clientBook = state.clientBook;
  let rivals = state.rivals;
  const firmEntries: LedgerEntry[] = [];
  const notices: WeekNotice[] = [];

  // 1. Service and seasoning: every hired broker's week is
  // counted, and the grade read from the service and the
  // training together. The head broker stands aside entire:
  // the market does not read the house itself.
  let staffing: StaffingState = {
    ...rosterOf(state),
    brokers: rosterOf(state).brokers.map((broker) => {
      if (broker.isHeadBroker) return broker;
      const serviceWeeks = (broker.serviceWeeks ?? 0) + 1;
      return {
        ...broker,
        serviceWeeks,
        // The stored grade and the service road's grade: the
        // stored grade already carries the grades training
        // bought (the purchase writes it), and trainedLevels
        // counts those grades rather than naming one (B-7).
        skillLevel: Math.max(
          skillLevelOf(broker),
          serviceLevelForWeeks(serviceWeeks)
        ),
      };
    }),
  };

  // 2. The lapsed demands: a demand unanswered at its
  // morning settles the departure it promised, in roster
  // order, each on the books the last one left.
  for (const broker of [...staffing.brokers]) {
    const demand = broker.standingDemand ?? null;
    if (!demand || broker.isHeadBroker || toDate < demand.deadlineDate) {
      continue;
    }
    const settled = settleBrokerDeparture(
      data.clientRoster,
      seed,
      toDate,
      broker,
      "unanswered",
      { cashCents, staffing, clientBook, rivals }
    );
    cashCents = settled.cashCents;
    staffing = settled.staffing;
    clientBook = settled.clientBook;
    rivals = settled.rivals;
    firmEntries.push(...settled.firmEntries);
    notices.push(...settled.notices);
  }

  // 3. The street's new demands: dealt to the hired brokers
  // it shops — of the service the market waits for, carrying
  // no demand already, in roster order. The offering house
  // is the street's own pick (Decision 88's dealing), named
  // where a house stands seated and unnamed where none
  // does, and the wage asked is the broker's standing wage
  // under the pay law raised by the market's premium.
  const dateIndex = data.dates.indexOf(toDate);
  const deadlineDate =
    (dateIndex >= 0
      ? data.dates[dateIndex + DEMAND_WINDOW_WEEKS]
      : undefined) ??
    data.dates[data.dates.length - 1] ??
    toDate;
  staffing = {
    ...staffing,
    brokers: staffing.brokers.map((broker) => {
      if (broker.isHeadBroker) return broker;
      if (broker.standingDemand) return broker;
      if ((broker.serviceWeeks ?? 0) < DEMAND_MIN_SERVICE_WEEKS) return broker;
      const divisor = BigInt(demandDivisorForLevel(skillLevelOf(broker)));
      if (
        dealtReading(seed, "staff-demand", `${broker.id}|${toDate}`, divisor) !==
        0n
      ) {
        return broker;
      }
      const house = inheritingHouse(
        rivals,
        seed,
        `offer-${broker.id}-${toDate}`
      );
      const standingWage =
        broker.agreedWeeklySalaryCents ?? rule.weeklySalaryCents;
      const demanded = Math.floor(
        (standingWage * DEMAND_RAISE_NUMERATOR +
          DEMAND_RAISE_DENOMINATOR -
          1) /
          DEMAND_RAISE_DENOMINATOR
      );
      const demand: BrokerDemand = {
        demandedWeeklySalaryCents: demanded,
        rivalId: house?.id ?? null,
        houseName: house?.name ?? "another house",
        presentedOn: toDate,
        deadlineDate,
      };
      notices.push({
        date: toDate,
        kind: "client",
        text: `A Demand at the Desk — ${broker.name} has an offer from ${demand.houseName} at ${formatMoney(demanded)} a week, and asks the house to meet it. The demand stands on the Staffing tab until ${formatDateMedium(deadlineDate)}; unanswered at that morning, the offer is taken.`,
      });
      return { ...broker, standingDemand: demand };
    }),
  };

  // 4. The month's taking: at the turn of a month, where a
  // seated mark stands behind the reading, the street may
  // take one of the candidates who stood on the firm's
  // board the month before and were passed on. The board is
  // derived, never saved, so the month before's board is
  // read off the mark's own morning — a date standing in
  // that month — against the roster and the takings as they
  // stand now.
  if (
    seated !== null &&
    capacityMonthKeyOf(toDate) !== capacityMonthKeyOf(seated) &&
    staffPoolStandsOn(toDate)
  ) {
    const monthKey = capacityMonthKeyOf(toDate);
    if (dealtReading(seed, "market-take", monthKey, BigInt(MARKET_TAKE_DIVISOR)) === 0n) {
      const lastMonthsBoard = staffingBoard(
        { ...state, staffing, clientBook, rivals },
        seated
      );
      if (lastMonthsBoard.length > 0) {
        const ordered = [...lastMonthsBoard].sort((a, b) => {
          const hashA = variationHash(
            `${seed}|market-take-pick|${monthKey}|${a.id}`
          );
          const hashB = variationHash(
            `${seed}|market-take-pick|${monthKey}|${b.id}`
          );
          if (hashA !== hashB) return hashA < hashB ? -1 : 1;
          return a.id < b.id ? -1 : a.id > b.id ? 1 : 0;
        });
        const taken = ordered[0]!;
        const house = inheritingHouse(rivals, seed, `taking-${taken.id}-${monthKey}`);
        staffing = {
          ...staffing,
          marketTaken: [
            ...(staffing.marketTaken ?? []),
            {
              candidateId: taken.id,
              candidateName: taken.name,
              rivalId: house?.id ?? null,
              houseName: house?.name ?? "another house",
              takenOn: toDate,
            },
          ],
        };
        notices.push({
          date: toDate,
          kind: "event",
          text: `A Place Taken — ${taken.name}, who stood on last month's board looking for a place, has taken one with ${house?.name ?? "another house"}.`,
        });
      }
    }
  }

  return {
    cashCents,
    staffing,
    clientBook,
    rivals,
    firmEntries,
    notices,
    lastStaffMarketDate: toDate,
  };
}
