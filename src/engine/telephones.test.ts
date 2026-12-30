import { readFileSync } from "node:fs";
import { resolve } from "node:path";
import { describe, expect, it } from "vitest";
import {
  reconcileBrokerAutonomy,
  type BrokerAutonomyDoors,
} from "./brokerAutonomy";
import {
  applyConduct,
  applyTurnedAwaySlip,
  type KeyClientScheduledOrder,
} from "./clientBook";
import { houseCommissionOn } from "./commissions";
import {
  advanceOneWeek,
  createNewGame,
  ensureFullGameBooks,
  executeFirmTrade,
  getPriceQuoteOnDate,
  indexEraData,
  placeKeyClientTrade,
  settleWholeTransactionCents,
  DEFAULT_BROKER_APPEARANCE,
} from "./marketEngine";
import {
  firmSeedFor,
  hireBroker,
  seatKeyClient,
  staffingBoard,
  variationHash,
} from "./staffing";
import {
  brokerHearsCalls,
  heardCallNames,
  reconcileOrderDisputes,
  telephoneFlowDecision,
  telephoneLineCount,
  telephoneWeeklyCapacity,
  type OrderDisputeDoors,
} from "./telephones";
import type {
  CircleMemberState,
  CompanyDescriptionsFile,
  CounselOfferRecord,
  EraClientRosterFile,
  EraClientRosterRecord,
  GameState,
  KeyClientBookAccount,
  LoadedEraData,
  MarketPack,
  NewsDeck,
  TechTreeState,
} from "./types";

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
  const ventureCatalog = JSON.parse(
    readFileSync(resolve(root, "era1-ventures.json"), "utf-8")
  ) as unknown;
  return indexEraData(
    pack,
    news,
    descriptions,
    clientRoster,
    undefined,
    undefined,
    ventureCatalog
  );
}

const data = loadRealEra1Data();

function foundFirm(firmName: string): GameState {
  return createNewGame(data, {
    firmName,
    tier: "Standard",
    broker: DEFAULT_BROKER_APPEARANCE,
    assistantId: "mabel",
  });
}

function accountOf(
  state: GameState,
  clientId: string
): KeyClientBookAccount {
  const account = state.clientBook.keyClients.find(
    (c) => c.id === clientId
  );
  if (!account) throw new Error(`account ${clientId} missing`);
  return account;
}

function treeWith(
  holdings: TechTreeState["holdings"]
): TechTreeState {
  return { holdings };
}

describe("Family 5 — the telephone flow's figures", () => {
  it("counts the room's lines: the standing line, the second line, and each trunk", () => {
    expect(telephoneLineCount(undefined)).toBe(1);
    expect(telephoneLineCount(treeWith([]))).toBe(1);
    expect(
      telephoneLineCount(
        treeWith([
          { nodeId: "second-telephone-line", takenDate: "1938-07-01", seats: 1 },
        ])
      )
    ).toBe(2);
    expect(
      telephoneLineCount(
        treeWith([{ nodeId: "pbx-trunk", takenDate: "1945-03-01", seats: 1 }])
      )
    ).toBe(2);
    expect(
      telephoneLineCount(
        treeWith([
          { nodeId: "second-telephone-line", takenDate: "1938-07-01", seats: 1 },
          { nodeId: "pbx-trunk", takenDate: "1945-03-01", seats: 1 },
        ])
      )
    ).toBe(3);
    expect(telephoneWeeklyCapacity(treeWith([]))).toBe(1);
  });

  it("caps the week's calls at the lines the room holds, and raises the cap as lines are added", () => {
    const calls = ["a", "b", "c"];
    const standing = telephoneFlowDecision(calls, 1);
    expect(standing.taken).toEqual(["a"]);
    expect(standing.turnedAway).toEqual(["b", "c"]);
    const raised = telephoneFlowDecision(
      calls,
      telephoneWeeklyCapacity(
        treeWith([
          { nodeId: "second-telephone-line", takenDate: "1938-07-01", seats: 1 },
          { nodeId: "pbx-trunk", takenDate: "1945-03-01", seats: 1 },
        ])
      )
    );
    expect(raised.taken).toEqual(["a", "b", "c"]);
    expect(raised.turnedAway).toEqual([]);
    const none = telephoneFlowDecision(calls, 0);
    expect(none.taken).toEqual([]);
    expect(none.turnedAway).toEqual(["a", "b", "c"]);
  });
});

describe("Family 5 — the flow in a played game", () => {
  it("takes the week's call on the standing line and says so in the week's notices", () => {
    const founded = foundFirm("One Line House");
    const stepped = advanceOneWeek(data, founded).state;
    // Clara Bowtie's first slip telephones in on 1926-01-09.
    const clara = accountOf(stepped, "clara-bowtie");
    expect(clara.activeOrder?.companyID).toBe("dunmore-telephone");
    expect(clara.activeOrder?.status).toBe("pending");
    const texts = stepped.weekNotices.map((n) => n.text);
    expect(
      texts.some((t) => t.includes("Signed order slip arrived from"))
    ).toBe(true);
    expect(
      texts.some((t) =>
        t.includes(
          "The telephone took 1 call this week, and the orders that came by it stand on the book."
        )
      )
    ).toBe(true);
    // A week with no call carries no telephone summary.
    const quiet = advanceOneWeek(data, stepped).state;
    expect(
      quiet.weekNotices.some((n) => n.text.includes("The telephone took"))
    ).toBe(false);
  });

  it("turns a slip away whole: no seating, the conduct law's neglect, and the refusal on the account's own record", () => {
    const founded = foundFirm("Engaged Lines House");
    const accounts = founded.clientBook.keyClients.map((c) => ({
      ...c,
    }));
    const babe = accounts.find((c) => c.id === "babe-ruff")!;
    const before = babe.standing;
    const rec = data.clientRoster.clients.find(
      (c: EraClientRosterRecord) => c.id === "babe-ruff"
    )!;
    const spec: KeyClientScheduledOrder = {
      clientId: "babe-ruff",
      date: "1926-02-06",
      companyID: "apex-lakes-railway",
      side: "buy",
      shares: 25,
      note: "Buy on the morning's strength.",
    };
    const turned = applyTurnedAwaySlip(
      accounts,
      "babe-ruff",
      spec,
      data.clientRoster,
      "Apex and Lakes Railway"
    );
    expect(turned).toEqual({
      clientId: "babe-ruff",
      clientName: "Babe Ruff",
      date: "1926-02-06",
      companyID: "apex-lakes-railway",
      side: "buy",
      shares: 25,
    });
    const after = accounts.find((c) => c.id === "babe-ruff")!;
    expect(after.activeOrder).toBeNull();
    expect(after.standing).toBe(
      applyConduct(before, "neglect", rec.patience)
    );
    expect(after.lastOrderIssuedDate).toBe("1926-02-06");
    expect(after.history[0]?.id).toBe("cb-turned-babe-ruff-1926-02-06");
    expect(after.history[0]?.summary).toContain(
      "every line into the office stood engaged"
    );
  });
});

function counsel(
  companyID: string,
  inverted: boolean
): CounselOfferRecord {
  return {
    id: `counsel-test-${companyID}-${inverted ? "inv" : "plain"}`,
    ask: "company",
    companyID,
    companyName: data.companiesById[companyID]!.name,
    shares: 10,
    priceCount: 100,
    priceUnitMultiplier: 12.5,
    text: "A word passed in the room.",
    dealtOn: "1926-01-02",
    expiresOn: "1926-01-30",
    followedOn: null,
    ignoredOn: null,
    inverted,
  };
}

function memberWith(
  counsels: CounselOfferRecord[],
  investorId = "test-investor"
): CircleMemberState {
  return {
    investorId,
    era: 1,
    metOn: "1926-01-02",
    account: {
      id: investorId,
      joinedDate: "1926-01-02",
      closedDate: null,
      standing: 70,
      cashCents: 100000,
      holdings: {},
      ordersExecuted: 0,
      commissionEarnedForFirmCents: 0,
      history: [],
    },
    counsels,
  };
}

function hiredHouse(firmName: string): {
  state: GameState;
  brokerId: string;
} {
  let state = foundFirm(firmName);
  const candidate = staffingBoard(state, state.currentDate)[0]!;
  state = hireBroker(state, candidate.id).state;
  state = seatKeyClient(state, "babe-ruff", candidate.id).state;
  return { state, brokerId: candidate.id };
}

function autonomyDoorsFor(toDate: string): BrokerAutonomyDoors {
  return {
    quoteOn: (companyID) =>
      getPriceQuoteOnDate(data, companyID, toDate),
    settleCents: (priceCount, shares, unit) =>
      settleWholeTransactionCents(priceCount, shares, unit),
    commissionCentsOn: (doorState, companyID, shares) => {
      const quote = getPriceQuoteOnDate(data, companyID, toDate);
      return quote
        ? houseCommissionOn(
            quote.count,
            shares,
            quote.unit,
            toDate,
            doorState.commissionRatePercent ?? 100
          ).cents
        : null;
    },
    placeKeyClientTrade: (doorState, clientId, companyID, side, shares) =>
      placeKeyClientTrade(
        data,
        doorState,
        clientId,
        companyID,
        side,
        shares
      ),
    executeFirmTrade: (doorState, companyID, side, shares) =>
      executeFirmTrade(data, doorState, companyID, side, shares),
  };
}

describe("Family 5 — the squawk box", () => {
  it("seats turret hearing by desk: a broker past the seats does not hear", () => {
    const { state, brokerId } = hiredHouse("Turret Seats House");
    const twoSeats: GameState = {
      ...state,
      techTree: treeWith([
        { nodeId: "trading-turrets", takenDate: "1975-01-01", seats: 2 },
      ]),
    };
    // Desks in roster order, the head broker's first: seats 2
    // reach the head desk and the first broker's desk.
    expect(brokerHearsCalls(twoSeats, brokerId)).toBe(true);
    const oneSeat: GameState = {
      ...state,
      techTree: treeWith([
        { nodeId: "trading-turrets", takenDate: "1975-01-01", seats: 1 },
      ]),
    };
    expect(brokerHearsCalls(oneSeat, brokerId)).toBe(false);
    const noHolding: GameState = { ...state, techTree: treeWith([]) };
    expect(brokerHearsCalls(noHolding, brokerId)).toBe(false);
  });

  it("gathers the room's word: standing counsel and the week's taken slips, warnings apart", () => {
    const founded = foundFirm("Heard Word House");
    const withCircle: GameState = {
      ...founded,
      circle: {
        ...founded.circle,
        members: [
          memberWith([counsel("lakeshore-chemical", false)]),
          memberWith(
            [counsel("apex-lakes-railway", true)],
            "test-investor-two"
          ),
        ],
      },
    };
    const book = {
      ...withCircle.clientBook,
      keyClients: withCircle.clientBook.keyClients.map((c) =>
        c.id === "babe-ruff"
          ? {
              ...c,
              activeOrder: {
                id: "cb-ord-test-1",
                date: "1926-01-09",
                companyID: "dunmore-telephone",
                side: "buy" as const,
                shares: 5,
                note: "",
                status: "pending" as const,
                weeksOpen: 0,
              },
            }
          : c
      ),
    };
    const heard = heardCallNames(
      { ...withCircle, clientBook: book },
      "1926-01-02",
      "1926-01-09"
    );
    expect(heard.preferred).toContain("lakeshore-chemical");
    expect(heard.preferred).toContain("dunmore-telephone");
    expect(heard.shunned).toContain("apex-lakes-railway");
    expect(heard.preferred).not.toContain("apex-lakes-railway");
    // A followed counsel leaves the word: it stands dealt with.
    const followed: GameState = {
      ...withCircle,
      circle: {
        ...withCircle.circle,
        members: [
          memberWith([
            {
              ...counsel("lakeshore-chemical", false),
              followedOn: "1926-01-05",
            },
          ]),
        ],
      },
    };
    const after = heardCallNames(followed, "1926-01-02", "1926-01-09");
    expect(after.preferred).not.toContain("lakeshore-chemical");
  });

  it("a broker at a turret seat deals the heard word; a broker without the seat deals as before", () => {
    const { state, brokerId } = hiredHouse("Squawk Dealing House");
    const withCounsel: GameState = {
      ...state,
      circle: {
        ...state.circle,
        members: [memberWith([counsel("lakeshore-chemical", false)])],
      },
    };
    const toDate = "1926-01-09";
    const facts: GameState = {
      ...withCounsel,
      currentDate: toDate,
      dateIndex: withCounsel.dateIndex + 1,
    };
    const heardStep = reconcileBrokerAutonomy(
      data,
      {
        ...facts,
        techTree: treeWith([
          {
            nodeId: "trading-turrets",
            takenDate: "1975-01-01",
            seats: 2,
          },
        ]),
      },
      toDate,
      autonomyDoorsFor(toDate)
    );
    const heardBabe = disputeAccount(heardStep.clientBook, "babe-ruff");
    expect(
      heardBabe.holdings["lakeshore-chemical"]?.shares ?? 0
    ).toBeGreaterThan(0);
    expect(
      heardStep.notices.some((n) => n.text.includes("squawk box"))
    ).toBe(true);

    const unheardStep = reconcileBrokerAutonomy(
      data,
      { ...facts, techTree: treeWith([]) },
      toDate,
      autonomyDoorsFor(toDate)
    );
    expect(
      unheardStep.notices.some((n) => n.text.includes("squawk box"))
    ).toBe(false);
    void brokerId;
  });
});

interface DisputeFixture {
  state: GameState;
  recordId: string;
  firingDate: string;
}

const DISPUTE_COMPANY = "dunmore-telephone";

function disputeDoors(): OrderDisputeDoors {
  return {
    quoteOn: () => ({ count: 160, unit: "eighths" }),
    settleCents: settleWholeTransactionCents,
    applyConduct,
  };
}

function addDays(date: string, days: number): string {
  const d = new Date(`${date}T00:00:00Z`);
  d.setUTCDate(d.getUTCDate() + days);
  return d.toISOString().slice(0, 10);
}

/**
 * Builds a 1998 book carrying one disputable settled trade
 * and finds, by the step's own seeded roll, a week inside
 * the dispute window where the dispute fires.
 */
function disputeFixture(
  side: "buy" | "sell",
  recorded: boolean,
  tradeDate: string,
  windowEnd: string
): DisputeFixture {
  const founded = foundFirm("Dispute House");
  const seed = firmSeedFor(founded);
  let recordId = "";
  let firingDate = "";
  outer: for (let suffix = 1; suffix <= 200; suffix++) {
    const id = `cb-trade-babe-ruff-${tradeDate}-${suffix}`;
    for (let d = new Date(`${tradeDate}T00:00:00Z`);
      ; d.setUTCDate(d.getUTCDate() + 7)) {
      const candidate = d.toISOString().slice(0, 10);
      if (candidate <= tradeDate) continue;
      if (candidate > windowEnd) break;
      if (
        variationHash(`${seed}|order-dispute|${id}|${candidate}`) %
          6n ===
        0n
      ) {
        recordId = id;
        firingDate = candidate;
        break outer;
      }
    }
  }
  if (!recordId) throw new Error("no firing week found for the fixture");
  const record = {
    id: recordId,
    date: tradeDate,
    companyID: DISPUTE_COMPANY,
    side,
    shares: 40,
    principalCents: 40000,
    commissionCents: 1000,
    basisCents: side === "buy" ? 41000 : 20000,
    disputeSettledOn: null,
  };
  const babe = accountOf(founded, "babe-ruff");
  const account: KeyClientBookAccount = {
    ...babe,
    cashCents: 500000,
    standing: 60,
    history: [],
    holdings:
      side === "buy"
        ? {
            [DISPUTE_COMPANY]: {
              shares: 40,
              totalCostBasisCents: 41000,
            },
          }
        : {},
    lastSettledTrade: record,
  };
  const state: GameState = {
    ...founded,
    currentDate: tradeDate,
    cashCents: 2000000,
    holdings: {},
    techTree: treeWith(
      recorded
        ? [
            {
              nodeId: "recorded-telephone-lines",
              takenDate: "1998-08-17",
              seats: 1,
            },
          ]
        : []
    ),
    clientBook: {
      ...founded.clientBook,
      keyClients: founded.clientBook.keyClients.map((c) =>
        c.id === "babe-ruff" ? account : c
      ),
    },
  };
  return { state, recordId, firingDate };
}

function disputeAccount(
  book: GameState["clientBook"],
  clientId: string
): KeyClientBookAccount {
  const account = book.keyClients.find((c) => c.id === clientId);
  if (!account) throw new Error(`account ${clientId} missing`);
  return account;
}

describe("Family 5 — disputed orders and the recorded lines", () => {
  it("keeps disputes out of play before the recorded lines' morning (1998-08-17)", () => {
    const fx = disputeFixture("buy", false, "1998-08-01", "1998-08-15");
    const step = reconcileOrderDisputes(
      data,
      fx.state,
      fx.firingDate,
      disputeDoors()
    );
    expect(step.notices).toEqual([]);
    expect(step.cashCents).toBe(fx.state.cashCents);
    const account = disputeAccount(step.clientBook, "babe-ruff");
    expect(account.lastSettledTrade?.disputeSettledOn).toBeNull();
    expect(account.cashCents).toBe(500000);
  });

  it("with the lines recorded, the tape settles the dispute: the trade stands, no money moves, regard holds", () => {
    const fx = disputeFixture("buy", true, "1998-08-29", "1998-09-26");
    const step = reconcileOrderDisputes(
      data,
      fx.state,
      fx.firingDate,
      disputeDoors()
    );
    expect(step.cashCents).toBe(2000000);
    const account = disputeAccount(step.clientBook, "babe-ruff");
    expect(account.cashCents).toBe(500000);
    expect(account.holdings[DISPUTE_COMPANY]?.shares).toBe(40);
    expect(account.standing).toBe(60);
    expect(account.lastSettledTrade?.disputeSettledOn).toBe(
      fx.firingDate
    );
    expect(
      step.notices.some((n) => n.text.includes("the tape settles it"))
    ).toBe(true);
    // One settlement per trade, ever: a second pass over the
    // settled book is silent.
    const settledState: GameState = {
      ...fx.state,
      cashCents: step.cashCents,
      holdings: step.holdings,
      clientBook: step.clientBook,
      history: [...step.firmEntries, ...fx.state.history],
    };
    const again = reconcileOrderDisputes(
      data,
      settledState,
      fx.firingDate,
      disputeDoors()
    );
    expect(again.notices).toEqual([]);
  });

  it("without the tape, a disputed buy is made whole at the trade's own figures and the standing takes neglect", () => {
    const fx = disputeFixture("buy", false, "1998-08-29", "1998-09-26");
    const rec = data.clientRoster.clients.find(
      (c: EraClientRosterRecord) => c.id === "babe-ruff"
    )!;
    const step = reconcileOrderDisputes(
      data,
      fx.state,
      fx.firingDate,
      disputeDoors()
    );
    const account = disputeAccount(step.clientBook, "babe-ruff");
    // The sworn order was for half: 20 of the 40 shares were
    // never his. Principal 40000 and commission 1000 split
    // pro rata: 20000 + 500 move back to the client.
    expect(account.holdings[DISPUTE_COMPANY]?.shares).toBe(20);
    expect(
      account.holdings[DISPUTE_COMPANY]?.totalCostBasisCents
    ).toBe(20500);
    expect(account.cashCents).toBe(520500);
    expect(step.cashCents).toBe(2000000 - 20500);
    expect(step.holdings[DISPUTE_COMPANY]?.shares).toBe(20);
    expect(
      step.holdings[DISPUTE_COMPANY]?.totalCostBasisCents
    ).toBe(20000);
    expect(account.standing).toBe(
      applyConduct(60, "neglect", rec.patience)
    );
    expect(
      step.notices.some((n) => n.text.includes("made him whole"))
    ).toBe(true);
    expect(
      step.firmEntries.some((e) => e.id.startsWith("firm-dispute-"))
    ).toBe(true);
  });

  it("without the tape, a disputed sell is bought back at the week's standing price and the client repays the excess proceeds", () => {
    const fx = disputeFixture("sell", false, "1998-08-29", "1998-09-26");
    const step = reconcileOrderDisputes(
      data,
      fx.state,
      fx.firingDate,
      disputeDoors()
    );
    const account = disputeAccount(step.clientBook, "babe-ruff");
    // 20 excess shares restored at the order's basis
    // (20000 × 20/40 = 10000); the week's price is $20 a
    // share, so the firm pays 40000 to buy them back and
    // the client repays 20000 − 500 = 19500 of proceeds.
    expect(account.holdings[DISPUTE_COMPANY]?.shares).toBe(20);
    expect(
      account.holdings[DISPUTE_COMPANY]?.totalCostBasisCents
    ).toBe(10000);
    expect(account.cashCents).toBe(500000 - 19500);
    expect(step.cashCents).toBe(2000000 + 19500 - 40000);
    expect(step.holdings[DISPUTE_COMPANY]).toBeUndefined();
  });

  it("lets the window close: a trade older than the window cannot be disputed", () => {
    const fx = disputeFixture("buy", false, "1998-08-29", "1998-09-26");
    const lateDate = addDays(fx.firingDate, 35);
    const step = reconcileOrderDisputes(
      data,
      fx.state,
      lateDate,
      disputeDoors()
    );
    expect(step.notices).toEqual([]);
    expect(step.cashCents).toBe(2000000);
  });

  it("an account with no settled trade on its record disputes nothing", () => {
    const fx = disputeFixture("buy", false, "1998-08-29", "1998-09-26");
    const stripped: GameState = {
      ...fx.state,
      clientBook: {
        ...fx.state.clientBook,
        keyClients: fx.state.clientBook.keyClients.map((c) =>
          c.id === "babe-ruff"
            ? { ...c, lastSettledTrade: undefined }
            : c
        ),
      },
    };
    const step = reconcileOrderDisputes(
      data,
      stripped,
      fx.firingDate,
      disputeDoors()
    );
    expect(step.notices).toEqual([]);
    expect(step.cashCents).toBe(2000000);
  });
});

describe("Bug Sweep 2, Ruling 3 — the record keeps the window's trades", () => {
  /**
   * Finds, by the step's own seeded roll, a firing morning
   * for one record inside a date range, trying id suffixes
   * until one deals — the dispute fixture's own technique,
   * pointed at a chosen trade.
   */
  function firingMorningFor(
    seed: string,
    idBase: string,
    after: string,
    through: string
  ): { id: string; morning: string } {
    for (let suffix = 1; suffix <= 400; suffix++) {
      const id = `${idBase}-${suffix}`;
      for (
        let d = new Date(`${after}T00:00:00Z`);
        ;
        d.setUTCDate(d.getUTCDate() + 7)
      ) {
        const candidate = d.toISOString().slice(0, 10);
        if (candidate <= after) continue;
        if (candidate > through) break;
        if (
          variationHash(`${seed}|order-dispute|${id}|${candidate}`) %
            6n ===
          0n
        ) {
          return { id, morning: candidate };
        }
      }
    }
    throw new Error("no firing morning found for the fixture");
  }

  function twoTradeFixture() {
    const founded = foundFirm("Dispute House");
    const seed = firmSeedFor(founded);
    const olderDeal = firingMorningFor(
      seed,
      "cb-trade-babe-ruff-1998-08-29",
      "1998-08-29",
      "1998-09-26"
    );
    const newerDeal = firingMorningFor(
      seed,
      "cb-trade-babe-ruff-1998-09-05",
      olderDeal.morning,
      "1998-10-03"
    );
    const older = {
      id: olderDeal.id,
      date: "1998-08-29",
      companyID: DISPUTE_COMPANY,
      side: "buy" as const,
      shares: 40,
      principalCents: 40000,
      commissionCents: 1000,
      basisCents: 41000,
      disputeSettledOn: null,
    };
    const newer = {
      id: newerDeal.id,
      date: "1998-09-05",
      companyID: DISPUTE_COMPANY,
      side: "buy" as const,
      shares: 10,
      principalCents: 10000,
      commissionCents: 250,
      basisCents: 10250,
      disputeSettledOn: null,
    };
    const babe = accountOf(founded, "babe-ruff");
    const account: KeyClientBookAccount = {
      ...babe,
      cashCents: 500000,
      standing: 60,
      history: [],
      holdings: {
        [DISPUTE_COMPANY]: { shares: 50, totalCostBasisCents: 51250 },
      },
      settledTrades: [older, newer],
      lastSettledTrade: newer,
    };
    const state: GameState = {
      ...founded,
      currentDate: "1998-09-05",
      cashCents: 2000000,
      holdings: {},
      techTree: treeWith([]),
      clientBook: {
        ...founded.clientBook,
        keyClients: founded.clientBook.keyClients.map((c) =>
          c.id === "babe-ruff" ? account : c
        ),
      },
    };
    return { state, older, newer, olderDeal, newerDeal };
  }

  it("disputes a trade that is not the last, at its own figures, and leaves the last standing in its window", () => {
    const fx = twoTradeFixture();
    const step = reconcileOrderDisputes(
      data,
      fx.state,
      fx.olderDeal.morning,
      disputeDoors()
    );
    const account = disputeAccount(step.clientBook, "babe-ruff");
    // The older trade was made whole exactly as the standing
    // step settles a last trade: half its 40 shares were
    // never the client's — 20000 of principal and 500 of
    // commission return, 20 shares come onto the firm's book.
    expect(account.cashCents).toBe(520500);
    expect(account.holdings[DISPUTE_COMPANY]?.shares).toBe(30);
    expect(
      account.holdings[DISPUTE_COMPANY]?.totalCostBasisCents
    ).toBe(30750);
    expect(step.cashCents).toBe(2000000 - 20500);
    expect(step.holdings[DISPUTE_COMPANY]?.shares).toBe(20);
    // The record carries the settlement on the older trade,
    // and the newer trade stands undisputed in its window,
    // still the record's latest entry.
    expect(account.settledTrades?.[0]?.disputeSettledOn).toBe(
      fx.olderDeal.morning
    );
    expect(account.settledTrades?.[1]?.disputeSettledOn).toBeNull();
    expect(account.lastSettledTrade?.id).toBe(fx.newer.id);
    expect(account.lastSettledTrade?.disputeSettledOn).toBeNull();

    // The newer trade's own dispute still stands to be
    // heard in its window, on its own dealing.
    const settledState: GameState = {
      ...fx.state,
      cashCents: step.cashCents,
      holdings: step.holdings,
      clientBook: step.clientBook,
      history: [...step.firmEntries, ...fx.state.history],
    };
    const second = reconcileOrderDisputes(
      data,
      settledState,
      fx.newerDeal.morning,
      disputeDoors()
    );
    const after = disputeAccount(second.clientBook, "babe-ruff");
    // Half of the newer trade's 10 shares: 5000 of principal
    // and 125 of commission return.
    expect(after.cashCents).toBe(520500 + 5125);
    expect(after.holdings[DISPUTE_COMPANY]?.shares).toBe(25);
    expect(
      after.settledTrades?.find((r) => r.id === fx.newer.id)
        ?.disputeSettledOn
    ).toBe(fx.newerDeal.morning);
    expect(after.lastSettledTrade?.disputeSettledOn).toBe(
      fx.newerDeal.morning
    );
  });

  it("lets trades fall off the record as their windows close", () => {
    const fx = twoTradeFixture();
    const lateDate = addDays(fx.newer.date, 35);
    const step = reconcileOrderDisputes(
      data,
      fx.state,
      lateDate,
      disputeDoors()
    );
    expect(step.notices).toEqual([]);
    expect(step.cashCents).toBe(2000000);
    const account = disputeAccount(step.clientBook, "babe-ruff");
    expect(account.settledTrades).toEqual([]);
  });

  it("seats the record at the save door from a pre-ruling save's standing trade, and the record survives the round trip", () => {
    const fx = disputeFixture("buy", false, "1998-08-29", "1998-09-26");
    const parsed = JSON.parse(JSON.stringify(fx.state)) as GameState;
    const before = disputeAccount(parsed.clientBook, "babe-ruff");
    expect(before.settledTrades).toBeUndefined();
    expect(before.lastSettledTrade?.id).toBe(fx.recordId);
    const seated = ensureFullGameBooks(data, parsed);
    const account = disputeAccount(seated.clientBook, "babe-ruff");
    expect(account.settledTrades?.length).toBe(1);
    expect(account.settledTrades?.[0]?.id).toBe(fx.recordId);
    // The round trip carries the seated record entire, and
    // the door leaves it untouched the second time.
    const roundTripped = ensureFullGameBooks(
      data,
      JSON.parse(JSON.stringify(seated)) as GameState
    );
    expect(
      disputeAccount(roundTripped.clientBook, "babe-ruff").settledTrades
    ).toEqual(account.settledTrades);
    // The seated record is live: the trade it carries stands
    // to be disputed on its own dealing.
    const step = reconcileOrderDisputes(
      data,
      seated,
      fx.firingDate,
      disputeDoors()
    );
    expect(step.notices.length).toBeGreaterThan(0);
    expect(
      disputeAccount(step.clientBook, "babe-ruff").settledTrades?.[0]
        ?.disputeSettledOn
    ).toBe(fx.firingDate);
  });

  it("keeps every trade the window covers as the door settles them, and prunes the ones it closes on", () => {
    const founded = foundFirm("Door Record House");
    const first = placeKeyClientTrade(
      data,
      founded,
      "babe-ruff",
      "dunmore-telephone",
      "buy",
      10
    );
    expect(first.ok).toBe(true);
    const second = placeKeyClientTrade(
      data,
      first.state,
      "babe-ruff",
      "dunmore-telephone",
      "buy",
      5
    );
    expect(second.ok).toBe(true);
    const two = accountOf(second.state, "babe-ruff");
    expect(two.settledTrades?.length).toBe(2);
    expect(two.settledTrades?.[1]?.id).toBe(two.lastSettledTrade?.id);
    // Five weeks on, the window has closed on both: a third
    // trade seats a record of one.
    const later: GameState = {
      ...second.state,
      currentDate: addDays(founded.currentDate, 35),
      dateIndex: data.dates.indexOf(addDays(founded.currentDate, 35)),
    };
    const third = placeKeyClientTrade(
      data,
      later,
      "babe-ruff",
      "dunmore-telephone",
      "buy",
      3
    );
    expect(third.ok).toBe(true);
    const three = accountOf(third.state, "babe-ruff");
    expect(three.settledTrades?.length).toBe(1);
    expect(three.settledTrades?.[0]?.id).toBe(three.lastSettledTrade?.id);
  });
});

describe("Family 5 — the settled-trade record at the save door", () => {
  it("adds nothing to a pre-build save, and a trade settled through the door seats the record with the trade's own figures", () => {
    const founded = foundFirm("Door Record House");
    for (const account of founded.clientBook.keyClients) {
      expect(account.lastSettledTrade).toBeUndefined();
    }
    const seated = ensureFullGameBooks(
      data,
      JSON.parse(JSON.stringify(founded)) as GameState
    );
    expect(seated.clientBook).toEqual(founded.clientBook);

    const placed = placeKeyClientTrade(
      data,
      founded,
      "babe-ruff",
      "dunmore-telephone",
      "buy",
      10
    );
    expect(placed.ok).toBe(true);
    const account = accountOf(placed.state, "babe-ruff");
    const record = account.lastSettledTrade;
    expect(record).toBeDefined();
    expect(record?.companyID).toBe("dunmore-telephone");
    expect(record?.side).toBe("buy");
    expect(record?.shares).toBe(10);
    expect(record?.date).toBe(founded.currentDate);
    expect(record?.disputeSettledOn).toBeNull();
    // The record carries the door's own figures: the
    // commission is the firm's ledger entry for the trade,
    // and the basis is principal plus commission.
    expect(record?.commissionCents).toBe(
      placed.state.history[0]?.cashDeltaCents
    );
    expect(record?.basisCents).toBe(
      (record?.principalCents ?? 0) + (record?.commissionCents ?? 0)
    );
    expect(record?.id).toBe(account.history[0]?.id);
  });
});
