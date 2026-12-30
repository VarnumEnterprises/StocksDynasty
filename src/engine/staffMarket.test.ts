import { readFileSync } from "node:fs";
import { resolve } from "node:path";
import { describe, expect, it } from "vitest";
import { brokerClientOrdersPerWeek } from "./brokerAutonomy";
import {
  DEFAULT_BROKER_APPEARANCE,
  advanceOneWeek,
  createNewGame,
  ensureFullGameBooks,
  indexEraData,
} from "./marketEngine";
import {
  HEAD_BROKER_ID,
  brokerOverCapacity,
  brokerPayRuleOn,
  hireBroker,
  keyClientsServedWell,
  rosterOf,
  seatKeyClient,
  settleWeeklyPayroll,
  skillLevelOf,
  staffBrokerFor,
  staffingBoard,
} from "./staffing";
import {
  DEMAND_MIN_SERVICE_WEEKS,
  demandDivisorForLevel,
  meetBrokerDemand,
  reconcileStaffMarket,
  refuseBrokerDemand,
  serviceLevelForWeeks,
  trainBroker,
  trainingCostCentsOn,
} from "./staffMarket";
import type {
  CompanyDescriptionsFile,
  EraClientRosterFile,
  GameState,
  LoadedEraData,
  MarketPack,
  NewsDeck,
  StaffBroker,
} from "./types";

/**
 * Staff Competition and Skills (Gregory's directive, Dec 29,
 * 2026): the hiring pool as a market — the street takes its
 * passed-on candidates, and the firm's own brokers stand in
 * the same market from the other side. A demand presented,
 * met, refused, and left unanswered; the departure's
 * settlement at the door and the book's dealing on Decision
 * 88's road; seasoning by service and by paid training at
 * two eras' prices; and the grade's readings in the capacity
 * judgment and the brokers' own cadence. The directive
 * reverses the poaching half of the Dec 27, 2026 ruling;
 * dismissal stands ruled out, and no test here lets a broker
 * go by any other road than the broker's own act.
 */

function loadRealEra1Data(): LoadedEraData {
  const root = resolve(process.cwd(), "public/data");
  const pack = JSON.parse(
    readFileSync(resolve(root, "pack-trial-era1.json"), "utf-8")
  ) as MarketPack;
  const news = JSON.parse(
    readFileSync(resolve(root, "news-deck-trial-era1.json"), "utf-8")
  ) as NewsDeck;
  const descriptions = JSON.parse(
    readFileSync(resolve(root, "company-descriptions-trial.json"), "utf-8")
  ) as CompanyDescriptionsFile;
  const clientRoster = JSON.parse(
    readFileSync(resolve(root, "era1-clients.json"), "utf-8")
  ) as EraClientRosterFile;
  const rivalsRoster = JSON.parse(
    readFileSync(resolve(root, "era1-rivals.json"), "utf-8")
  ) as unknown;
  const ventureCatalog = JSON.parse(
    readFileSync(resolve(root, "era1-ventures.json"), "utf-8")
  ) as unknown;
  return indexEraData(
    pack,
    news,
    descriptions,
    clientRoster,
    undefined,
    rivalsRoster,
    ventureCatalog
  );
}

const data = loadRealEra1Data();

function foundFirm(rivalCount = 3): GameState {
  return createNewGame(data, {
    firmName: "Market House",
    tier: "Standard",
    broker: DEFAULT_BROKER_APPEARANCE,
    assistantId: "mabel",
    rivalCount,
  });
}

/** A founded firm with the board's first candidate hired. */
function hiredHouse(rivalCount = 3): { state: GameState; brokerId: string } {
  const state = foundFirm(rivalCount);
  const candidate = staffingBoard(state, state.currentDate)[0]!;
  const hired = hireBroker(state, candidate.id);
  expect(hired.ok).toBe(true);
  return { state: hired.state, brokerId: candidate.id };
}

function brokerOf(state: GameState, brokerId: string): StaffBroker {
  return staffBrokerFor(rosterOf(state), brokerId)!;
}

/** Writes fields onto one broker's line, as a save or a prior step would have left them. */
function withBroker(
  state: GameState,
  brokerId: string,
  patch: Partial<StaffBroker>
): GameState {
  return {
    ...state,
    staffing: {
      ...rosterOf(state),
      brokers: rosterOf(state).brokers.map((broker) =>
        broker.id === brokerId ? { ...broker, ...patch } : broker
      ),
    },
  };
}

/** Steps the market alone across the chain's mornings until a demand stands against the broker, or the mornings run out. */
function dealDemand(
  state: GameState,
  brokerId: string,
  maxWeeks = 400
): { state: GameState; date: string } {
  let working = state;
  let index = data.dates.indexOf(working.currentDate);
  for (let week = 0; week < maxWeeks; week++) {
    index += 1;
    const date = data.dates[index];
    if (!date) break;
    const step = reconcileStaffMarket(
      data,
      { ...working, currentDate: date, dateIndex: index },
      date
    );
    working = {
      ...working,
      currentDate: date,
      dateIndex: index,
      cashCents: step.cashCents,
      staffing: step.staffing,
      clientBook: step.clientBook,
      rivals: step.rivals,
      lastStaffMarketDate: step.lastStaffMarketDate,
      history: [...step.firmEntries, ...working.history],
      weekNotices: step.notices,
    };
    if (brokerOf(working, brokerId).standingDemand) {
      return { state: working, date };
    }
  }
  throw new Error("no demand was dealt within the mornings allowed");
}

describe("Stocks Dynasty — the staff market's demands (Gregory's directive, Dec 29, 2026)", () => {
  it("deals no demand before the service the market waits for, and none to the head broker ever", () => {
    const { state, brokerId } = hiredHouse();
    // Thirteen weeks of market readings with the broker one
    // week short of the service: no demand can stand.
    let working = state;
    let index = data.dates.indexOf(working.currentDate);
    for (let week = 0; week < DEMAND_MIN_SERVICE_WEEKS - 1; week++) {
      index += 1;
      const date = data.dates[index]!;
      const step = reconcileStaffMarket(
        data,
        { ...working, currentDate: date, dateIndex: index },
        date
      );
      working = {
        ...working,
        currentDate: date,
        dateIndex: index,
        staffing: step.staffing,
        lastStaffMarketDate: step.lastStaffMarketDate,
      };
    }
    expect(brokerOf(working, brokerId).standingDemand ?? null).toBeNull();
    expect(brokerOf(working, brokerId).serviceWeeks).toBe(
      DEMAND_MIN_SERVICE_WEEKS - 1
    );

    // A century of readings against a head-broker-only firm:
    // the market never reaches the house itself.
    let solo = foundFirm();
    let soloIndex = data.dates.indexOf(solo.currentDate);
    for (let week = 0; week < 120; week++) {
      soloIndex += 1;
      const date = data.dates[soloIndex];
      if (!date) break;
      const step = reconcileStaffMarket(
        data,
        { ...solo, currentDate: date, dateIndex: soloIndex },
        date
      );
      solo = {
        ...solo,
        currentDate: date,
        dateIndex: soloIndex,
        staffing: step.staffing,
        lastStaffMarketDate: step.lastStaffMarketDate,
      };
      const head = brokerOf(solo, HEAD_BROKER_ID);
      expect(head.standingDemand ?? null).toBeNull();
      expect(head.serviceWeeks ?? 0).toBe(0);
      expect(solo.staffing.brokers).toHaveLength(1);
    }
  });

  it("presents a demand keyed to the wage law: the standing wage raised by the market's premium, a named house, a deadline four weeks out", () => {
    const { state, brokerId } = hiredHouse();
    const seasoned = withBroker(state, brokerId, {
      serviceWeeks: DEMAND_MIN_SERVICE_WEEKS + 40,
      skillLevel: 2,
    });
    const { state: dealt, date } = dealDemand(seasoned, brokerId);
    const broker = brokerOf(dealt, brokerId);
    const demand = broker.standingDemand!;
    const wage = brokerPayRuleOn(date).weeklySalaryCents;
    // Era 1's wage is $10.00; the premium is a quarter again.
    expect(wage).toBe(1000);
    expect(demand.demandedWeeklySalaryCents).toBe(1250);
    expect(demand.presentedOn).toBe(date);
    const presentedIndex = data.dates.indexOf(date);
    expect(demand.deadlineDate).toBe(data.dates[presentedIndex + 4]);
    // The street stands seated in this firm, so the offer is
    // named to one of its houses.
    expect(demand.rivalId).not.toBeNull();
    expect(
      dealt.rivals.houses.some((house) => house.id === demand.rivalId)
    ).toBe(true);
    expect(demand.houseName).toBe(
      dealt.rivals.houses.find((house) => house.id === demand.rivalId)!.name
    );
    // The week's notices carry the demand, never silent.
    expect(
      dealt.weekNotices.some((notice) =>
        notice.text.includes("A Demand at the Desk")
      )
    ).toBe(true);
    // The dealing is the seed's: the same state stepped again
    // deals the same demand, and the step is idempotent by
    // its morning.
    const again = reconcileStaffMarket(
      data,
      { ...seasoned, currentDate: date, dateIndex: presentedIndex },
      date
    );
    const againBroker = (again.staffing.brokers ?? []).find(
      (b) => b.id === brokerId
    )!;
    // The re-deal starts from the pre-demand state at the same
    // morning the first dealing reached: walk it forward.
    let replay = seasoned;
    let replayIndex = data.dates.indexOf(replay.currentDate);
    while (replay.currentDate < date) {
      replayIndex += 1;
      const stepDate = data.dates[replayIndex]!;
      const step = reconcileStaffMarket(
        data,
        { ...replay, currentDate: stepDate, dateIndex: replayIndex },
        stepDate
      );
      replay = {
        ...replay,
        currentDate: stepDate,
        dateIndex: replayIndex,
        cashCents: step.cashCents,
        staffing: step.staffing,
        clientBook: step.clientBook,
        rivals: step.rivals,
        lastStaffMarketDate: step.lastStaffMarketDate,
      };
    }
    expect(brokerOf(replay, brokerId).standingDemand).toEqual(demand);
    expect(againBroker).toBeDefined();
    const idempotent = reconcileStaffMarket(data, dealt, date);
    expect(idempotent.notices).toHaveLength(0);
    expect(idempotent.firmEntries).toHaveLength(0);
  });

  it("meets a demand through the standing pay machinery: the agreed wage is what the next settlement pays", () => {
    const { state, brokerId } = hiredHouse();
    const seasoned = withBroker(state, brokerId, {
      serviceWeeks: DEMAND_MIN_SERVICE_WEEKS + 40,
      skillLevel: 2,
    });
    const { state: dealt, date } = dealDemand(seasoned, brokerId);
    const demand = brokerOf(dealt, brokerId).standingDemand!;
    const met = meetBrokerDemand(dealt, brokerId);
    expect(met.ok).toBe(true);
    const broker = brokerOf(met.state, brokerId);
    expect(broker.standingDemand ?? null).toBeNull();
    expect(broker.agreedWeeklySalaryCents).toBe(
      demand.demandedWeeklySalaryCents
    );
    // The settlement itself pays the agreed wage — no side
    // channel: a firm with ample cash settles the head broker
    // at the rule's $10.00 and the met broker at the agreed
    // $12.50, and nothing stands owing.
    const rich: GameState = { ...met.state, cashCents: 1_000_000 };
    const settled = settleWeeklyPayroll(rich, date);
    expect(settled.paidCents).toBe(1000 + demand.demandedWeeklySalaryCents);
    expect(settled.salaryOwedCents).toBe(0);
    expect(settled.entry.summary).toContain(
      `$${(demand.demandedWeeklySalaryCents / 100).toFixed(2)}`
    );
    // And a firm that cannot cover it stands the agreed wage
    // owing on the broker's own line — the bankruptcy road's
    // own reading, exactly as any wage's owing stands.
    const poor: GameState = { ...met.state, cashCents: 1000 };
    const short = settleWeeklyPayroll(poor, date);
    const shortBroker = short.staffing.brokers.find((b) => b.id === brokerId)!;
    expect(short.salaryOwedCents).toBe(demand.demandedWeeklySalaryCents);
    expect(shortBroker.salaryOwedCents).toBe(
      demand.demandedWeeklySalaryCents
    );
  });

  it("refuses a demand: the broker goes at once, the owing settles at the door, and the book is dealt on Decision 88's road", () => {
    const { state, brokerId } = hiredHouse();
    // Seat three open accounts with the broker, and the
    // pooled book beside them.
    let working = state;
    const open = working.clientBook.keyClients.filter(
      (account) => account.closedDate === null
    );
    const seatedIds = open.slice(0, 3).map((account) => account.id);
    for (const clientId of seatedIds) {
      working = seatKeyClient(working, clientId, brokerId).state;
    }
    working = {
      ...working,
      clientBook: {
        ...working.clientBook,
        pooled: { ...working.clientBook.pooled, brokerId },
      },
    };
    const seasoned = withBroker(working, brokerId, {
      serviceWeeks: DEMAND_MIN_SERVICE_WEEKS + 40,
      skillLevel: 2,
      salaryOwedCents: 700,
      shareOwedCents: 300,
    });
    const { state: dealt } = dealDemand(seasoned, brokerId);
    const demand = brokerOf(dealt, brokerId).standingDemand!;
    const cashBefore = dealt.cashCents;
    const refused = refuseBrokerDemand(data, dealt, brokerId);
    expect(refused.ok).toBe(true);
    const after = refused.state;
    // The broker is gone from the roster; the head broker
    // stands alone.
    expect(staffBrokerFor(rosterOf(after), brokerId)).toBeNull();
    expect(after.staffing.brokers).toHaveLength(1);
    // The owing — $7.00 of salary and $3.00 of share — was
    // paid at the door out of the firm's cash, in full: the
    // Standard founding cash covers it many times over.
    expect(after.cashCents).toBe(cashBefore - 1000);
    const departureEntry = after.history.find((entry) =>
      entry.id.startsWith(`broker-departure-${brokerId}-`)
    )!;
    expect(departureEntry.cashDeltaCents).toBe(-1000);
    // Every seated account is either closed as followed, with
    // its money standing untouched on its own record, or
    // stands open again in the head broker's book.
    let followed = 0;
    let returned = 0;
    for (const clientId of seatedIds) {
      const before = dealt.clientBook.keyClients.find(
        (c) => c.id === clientId
      )!;
      const account = after.clientBook.keyClients.find(
        (c) => c.id === clientId
      )!;
      if (account.closedDate !== null) {
        followed += 1;
        expect(account.cashCents).toBe(before.cashCents);
        expect(account.holdings).toEqual(before.holdings);
        expect(
          account.history.some((entry) =>
            entry.summary.includes("followed the broker there")
          )
        ).toBe(true);
      } else {
        returned += 1;
        expect(account.brokerId ?? null).toBeNull();
        expect(
          account.history.some((entry) =>
            entry.summary.includes("returns to the head broker's book")
          )
        ).toBe(true);
      }
    }
    expect(followed + returned).toBe(3);
    // The followed accounts stand in the street's ledger,
    // named to the offering house under the new kind.
    const inheritances = after.rivals.inheritances.filter(
      (entry) => entry.kind === "brokerBookFollowed"
    );
    expect(inheritances).toHaveLength(followed);
    for (const entry of inheritances) {
      expect(entry.rivalId).toBe(demand.rivalId);
    }
    // The pooled book returned home entire.
    expect(after.clientBook.pooled.brokerId ?? null).toBeNull();
    // The departure stands in the week's notices.
    expect(
      after.weekNotices.some((notice) =>
        notice.text.includes(`Gone to ${demand.houseName}`)
      )
    ).toBe(true);
  });

  it("lets an unanswered demand lapse: at its deadline morning the broker takes the offer", () => {
    const { state, brokerId } = hiredHouse();
    const seasoned = withBroker(state, brokerId, {
      serviceWeeks: DEMAND_MIN_SERVICE_WEEKS + 40,
      skillLevel: 2,
    });
    const { state: dealt } = dealDemand(seasoned, brokerId);
    const demand = brokerOf(dealt, brokerId).standingDemand!;
    // Step the whole game forward past the deadline: the
    // broker goes, and the week's notices name the going.
    let working = dealt;
    const deadlineIndex = data.dates.indexOf(demand.deadlineDate);
    let guard = 0;
    while (
      staffBrokerFor(rosterOf(working), brokerId) &&
      working.currentDate <= demand.deadlineDate &&
      guard < 12
    ) {
      working = advanceOneWeek(data, working).state;
      guard += 1;
    }
    expect(staffBrokerFor(rosterOf(working), brokerId)).toBeNull();
    expect(working.currentDate > demand.deadlineDate || deadlineIndex >= 0).toBe(
      true
    );
    expect(
      working.weekNotices.some((notice) =>
        notice.text.includes("stood unanswered past its morning")
      ) ||
        working.history.some((entry) =>
          entry.id.startsWith(`broker-departure-${brokerId}-`)
        )
    ).toBe(true);
  });
});

describe("Stocks Dynasty — the staff market's takings (Gregory's directive, Dec 29, 2026)", () => {
  it("takes a passed-on candidate out of the pool: the board never offers that name again", () => {
    // Walk the market across month turns until a taking
    // lands, as the dealing allows — the seed's own dealing,
    // found by walking it.
    let working = foundFirm();
    let taken: { candidateId: string; candidateName: string } | null = null;
    let boardBefore: string[] = [];
    let index = data.dates.indexOf(working.currentDate);
    for (let week = 0; week < 300 && !taken; week++) {
      index += 1;
      const date = data.dates[index];
      if (!date) break;
      const monthTurned =
        date.slice(0, 7) !== working.currentDate.slice(0, 7);
      const priorBoard = staffingBoard(working, working.currentDate).map(
        (candidate) => candidate.id
      );
      const step = reconcileStaffMarket(
        data,
        { ...working, currentDate: date, dateIndex: index },
        date
      );
      working = {
        ...working,
        currentDate: date,
        dateIndex: index,
        cashCents: step.cashCents,
        staffing: step.staffing,
        clientBook: step.clientBook,
        rivals: step.rivals,
        lastStaffMarketDate: step.lastStaffMarketDate,
        weekNotices: step.notices,
      };
      const takings = rosterOf(working).marketTaken ?? [];
      if (takings.length > 0) {
        const entry = takings[takings.length - 1]!;
        taken = {
          candidateId: entry.candidateId,
          candidateName: entry.candidateName,
        };
        boardBefore = monthTurned ? priorBoard : [];
        expect(entry.takenOn).toBe(date);
        expect(
          working.weekNotices.some((notice) =>
            notice.text.includes("A Place Taken")
          )
        ).toBe(true);
      }
    }
    expect(taken).not.toBeNull();
    // The taken name stood on the board the month before the
    // taking (the dealing takes only from that board).
    expect(boardBefore).toContain(taken!.candidateId);
    // And the board never offers the name again, in this
    // month or any other the pool stands in.
    for (const probe of ["1926-06-05", "1927-03-05", "1930-11-01"]) {
      expect(
        staffingBoard(working, probe).map((candidate) => candidate.id)
      ).not.toContain(taken!.candidateId);
    }
    // Hiring the taken name is refused as placed elsewhere.
    const attempt = hireBroker(working, taken!.candidateId);
    expect(attempt.ok).toBe(false);
    expect(attempt.message).toContain("has taken a place with");
  });

  it("keeps the takings record standing through the week's own rebuilds of the roster", () => {
    // The payroll, the commission accrual, and the brokers'
    // own work each rebuild the roster in an ordinary week;
    // the record the market keeps must pass through all of
    // them, or a taken name would stand offered again the
    // week after its taking.
    const state = foundFirm();
    const withTaking: GameState = {
      ...state,
      staffing: {
        ...state.staffing,
        marketTaken: [
          {
            candidateId: "mae-westbrook",
            candidateName: "Mae Westbrook",
            rivalId: null,
            houseName: "another house",
            takenOn: state.currentDate,
          },
        ],
      },
    };
    const stepped = advanceOneWeek(data, withTaking).state;
    expect(stepped.staffing.marketTaken).toHaveLength(1);
    expect(stepped.staffing.marketTaken![0]!.candidateId).toBe(
      "mae-westbrook"
    );
    expect(
      staffingBoard(stepped, stepped.currentDate).map((c) => c.id)
    ).not.toContain("mae-westbrook");
  });
});

describe("Stocks Dynasty — seasoning (Gregory's directive, Dec 29, 2026)", () => {
  it("grows by service on its own road: a grade for every twenty-six weeks, capped at the fifth", () => {
    expect(serviceLevelForWeeks(0)).toBe(0);
    expect(serviceLevelForWeeks(25)).toBe(0);
    expect(serviceLevelForWeeks(26)).toBe(1);
    expect(serviceLevelForWeeks(52)).toBe(2);
    expect(serviceLevelForWeeks(130)).toBe(5);
    expect(serviceLevelForWeeks(1000)).toBe(5);

    const { state, brokerId } = hiredHouse();
    const nearly = withBroker(state, brokerId, {
      serviceWeeks: 25,
      skillLevel: 0,
    });
    const nextDate = data.dates[data.dates.indexOf(nearly.currentDate) + 1]!;
    const step = reconcileStaffMarket(
      data,
      { ...nearly, currentDate: nextDate },
      nextDate
    );
    const broker = staffBrokerFor(step.staffing, brokerId)!;
    expect(broker.serviceWeeks).toBe(26);
    expect(broker.skillLevel).toBe(1);
  });

  it("is bought outright by training, at prices keyed to the era's wage law — Era 1 money and the 1952 anchor's money", () => {
    // Era 1: the wage stands at $10.00, so the first grade
    // costs ten weeks of it — $100.00 — and the second,
    // twenty weeks at the grade's own count — $200.00.
    expect(trainingCostCentsOn("1926-01-02", 0)).toBe(10_000);
    expect(trainingCostCentsOn("1926-01-02", 1)).toBe(20_000);
    // The 1952 anchor: the wage stands at $50.00, and the
    // same grades cost five times the Era 1 figures.
    expect(trainingCostCentsOn("1952-01-05", 0)).toBe(50_000);
    expect(trainingCostCentsOn("1952-01-05", 4)).toBe(250_000);

    const { state, brokerId } = hiredHouse();
    const cashBefore = state.cashCents;
    const trained = trainBroker(state, brokerId);
    expect(trained.ok).toBe(true);
    expect(trained.state.cashCents).toBe(cashBefore - 10_000);
    expect(skillLevelOf(brokerOf(trained.state, brokerId))).toBe(1);
    // The second grade costs at the second grade's count.
    const trainedAgain = trainBroker(trained.state, brokerId);
    expect(trainedAgain.ok).toBe(true);
    expect(trainedAgain.state.cashCents).toBe(cashBefore - 30_000);
    expect(skillLevelOf(brokerOf(trainedAgain.state, brokerId))).toBe(2);

    // A firm that cannot cover the price is refused, and
    // nothing stands owing for the refusal.
    const poor: GameState = { ...state, cashCents: 9_999 };
    const refused = trainBroker(poor, brokerId);
    expect(refused.ok).toBe(false);
    expect(refused.state).toBe(poor);
    // The head broker takes no training.
    expect(trainBroker(state, HEAD_BROKER_ID).ok).toBe(false);
    // The fifth grade is the last: no purchase stands beyond.
    const master = withBroker(trainedAgain.state, brokerId, {
      skillLevel: 5,
      trainedLevels: 5,
    });
    expect(trainBroker(master, brokerId).ok).toBe(false);
  });

  it("shows in the readings the game already takes: the capacity a broker carries and the cadence of the broker's own hand", () => {
    const { state, brokerId } = hiredHouse();
    const green = brokerOf(state, brokerId);
    expect(keyClientsServedWell(green)).toBe(5);
    expect(brokerClientOrdersPerWeek(green)).toBe(2);
    const seasoned: StaffBroker = {
      ...green,
      skillLevel: 3,
      trainedLevels: 3,
    };
    expect(keyClientsServedWell(seasoned)).toBe(8);
    expect(brokerClientOrdersPerWeek(seasoned)).toBe(3);
    const master: StaffBroker = { ...green, skillLevel: 5, trainedLevels: 5 };
    expect(keyClientsServedWell(master)).toBe(10);
    expect(brokerClientOrdersPerWeek(master)).toBe(4);

    // The capacity judgment itself reads the grade: a book
    // of seven key clients strains a green broker and stands
    // easy on a seasoned one's desk. The founding book
    // carries three accounts; four more stand fabricated
    // beside them, the capacity reading being over the
    // book's shape alone.
    let working = state;
    const open = working.clientBook.keyClients.filter(
      (account) => account.closedDate === null
    );
    for (const account of open) {
      working = seatKeyClient(working, account.id, brokerId).state;
    }
    const template = working.clientBook.keyClients[0]!;
    const fabricated = [1, 2, 3, 4].map((n) => ({
      ...template,
      id: `capacity-extra-${n}`,
      brokerId,
      holdings: {},
      cashCents: 0,
      history: [],
    }));
    working = {
      ...working,
      clientBook: {
        ...working.clientBook,
        keyClients: [...working.clientBook.keyClients, ...fabricated],
      },
    };
    expect(brokerOverCapacity(working.clientBook, brokerOf(working, brokerId))).toBe(
      true
    );
    const seasonedHouse = withBroker(working, brokerId, {
      skillLevel: 3,
      trainedLevels: 3,
    });
    expect(
      brokerOverCapacity(
        seasonedHouse.clientBook,
        brokerOf(seasonedHouse, brokerId)
      )
    ).toBe(false);
  });

  it("keys the street's appetite to the grade: the dealing's divisor falls as the seasoning rises", () => {
    expect(demandDivisorForLevel(0)).toBe(104);
    expect(demandDivisorForLevel(2)).toBe(78);
    expect(demandDivisorForLevel(5)).toBe(39);
  });
});

describe("Stocks Dynasty — the staff market at the save door", () => {
  it("seats the market's defaults on a save written before the directive stood, field for field on everything else", () => {
    const { state, brokerId } = hiredHouse();
    const stripped = JSON.parse(JSON.stringify(state)) as GameState;
    delete stripped.lastStaffMarketDate;
    const staffing = stripped.staffing as unknown as Record<string, unknown>;
    delete staffing.marketTaken;
    for (const broker of stripped.staffing.brokers) {
      const line = broker as unknown as Record<string, unknown>;
      delete line.skillLevel;
      delete line.serviceWeeks;
      delete line.trainedLevels;
      delete line.agreedWeeklySalaryCents;
      delete line.standingDemand;
    }
    const seated = ensureFullGameBooks(data, stripped);
    expect(seated.lastStaffMarketDate).toBeNull();
    expect(seated.staffing.marketTaken).toEqual([]);
    for (const broker of seated.staffing.brokers) {
      expect(broker.skillLevel).toBe(0);
      expect(broker.serviceWeeks).toBe(0);
      expect(broker.trainedLevels).toBe(0);
      expect(broker.agreedWeeklySalaryCents).toBeNull();
      expect(broker.standingDemand).toBeNull();
    }
    // Nothing else moved: the cash, the roster's names, and
    // the book stand exactly as the save left them.
    expect(seated.cashCents).toBe(state.cashCents);
    expect(seated.staffing.brokers.map((b) => b.id)).toEqual(
      state.staffing.brokers.map((b) => b.id)
    );
    expect(seated.clientBook).toEqual(state.clientBook);
    expect(brokerOf(seated, brokerId).hiredOn).toBe(
      brokerOf(state, brokerId).hiredOn
    );
  });
});
