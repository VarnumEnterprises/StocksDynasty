import { readFileSync } from "node:fs";
import { resolve } from "node:path";
import { describe, expect, it } from "vitest";
import {
  DEFAULT_BROKER_APPEARANCE,
  advanceOneWeek,
  applyCarryOn,
  createNewGame,
  getHoldingsSacrificeValueCents,
  indexCenturyData,
  indexEraData,
  meetCircleInvestor,
  optionPositionMarkCents,
} from "./marketEngine";
import {
  FIRST_PROCESSING_CAPACITY_DATE,
  createEmptyBackOfficeState,
  reconcileBacklogWeek,
} from "./backOffice";
import { formatDateMedium } from "./formatting";
import {
  HEAD_BROKER_ID,
  hireBroker,
  rosterOf,
  skillLevelOf,
  staffBrokerFor,
  staffingBoard,
} from "./staffing";
import {
  meetBrokerDemand,
  reconcileStaffMarket,
  refuseBrokerDemand,
  trainBroker,
} from "./staffMarket";
import { circleMemberOf } from "./socialBooks";
import type {
  CompanyDescriptionsFile,
  EraClientRosterFile,
  GameState,
  KeyClientBookAccount,
  LoadedEraData,
  MarketPack,
  NewsDeck,
  OptionsPosition,
  StaffBroker,
} from "./types";

/**
 * Bug Sweep 2 — Sub-Build A (engine core) regression proofs:
 * C-1 (departure-week bankruptcy record), C-2/C-3 (Carry On
 * and the Back Office / instruments books), C-4 (the settled
 * tree threaded through the chain), D-5 (backlog deferral and
 * non-cash notices), Item 29 (the 1929 backlog notice's two
 * forms), B-7/B-4 (training's record), B-U2 (the head-broker
 * guard), D-13 (the demand deadline's rendering), and A-3
 * (the telephone count seats only what seats).
 */

function loadEra1Data(): LoadedEraData {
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

function loadCenturyData(): LoadedEraData {
  const root = resolve(process.cwd(), "public/data");
  const read = (name: string) =>
    JSON.parse(readFileSync(resolve(root, name), "utf-8"));
  const eras = [1, 2, 3, 4, 5, 6, 7, 8, 9].map((era) => ({
    pack: read(`pack-trial-era${era}.json`) as MarketPack,
    news: read(`news-deck-trial-era${era}.json`) as NewsDeck,
    clientRoster: read(`era${era}-clients.json`) as EraClientRosterFile,
    circleRoster: read(`era${era}-circle.json`),
    rivalsRoster: read(`era${era}-rivals.json`),
    ventureCatalog: read(`era${era}-ventures.json`),
  }));
  const descriptions = read(
    "company-descriptions-trial.json"
  ) as CompanyDescriptionsFile;
  return indexCenturyData(eras, descriptions);
}

const data = loadEra1Data();

function foundFirm(): GameState {
  return createNewGame(data, {
    firmName: "Sweep House",
    tier: "Standard",
    broker: DEFAULT_BROKER_APPEARANCE,
    assistantId: "mabel",
    rivalCount: 3,
  });
}

function hiredHouse(): { state: GameState; brokerId: string } {
  const state = foundFirm();
  const candidate = staffingBoard(state, state.currentDate)[0]!;
  const hired = hireBroker(state, candidate.id);
  expect(hired.ok).toBe(true);
  return { state: hired.state, brokerId: candidate.id };
}

function brokerOf(state: GameState, brokerId: string): StaffBroker {
  return staffBrokerFor(rosterOf(state), brokerId)!;
}

function withBroker(
  state: GameState,
  brokerId: string,
  patch: Partial<StaffBroker>
): GameState {
  return {
    ...state,
    staffing: {
      ...rosterOf(state),
      brokers: rosterOf(state).brokers.map((b) =>
        b.id === brokerId ? { ...b, ...patch } : b
      ),
    },
  };
}

describe("Bug Sweep 2 A — C-1: the departure week's bankruptcy record", () => {
  it("reads the roster as the departure left it: the departed broker's discharged owing seats no watch and no judgment", () => {
    const { state, brokerId } = hiredHouse();
    const toDate = data.dates[state.dateIndex + 1]!;
    // A holding whose sacrifice value covers the true owing
    // (the head broker's week alone) but not the inflated one:
    // the first name whose single share sacrifices inside the
    // span between the two figures.
    let holdings: GameState["holdings"] | null = null;
    let sacrifice = 0;
    for (const company of data.pack.companies) {
      const candidate = {
        [company.id]: { shares: 1, totalCostBasisCents: 0 },
      };
      const value = getHoldingsSacrificeValueCents(data, candidate, toDate);
      if (value > 1000 && value < 7000) {
        holdings = candidate;
        sacrifice = value;
        break;
      }
    }
    expect(holdings).not.toBeNull();
    expect(sacrifice).toBeGreaterThan(1000);
    expect(sacrifice).toBeLessThan(7000);
    const shaped: GameState = {
      ...withBroker(state, brokerId, {
        salaryOwedCents: 5000,
        standingDemand: {
          demandedWeeklySalaryCents: 1250,
          rivalId: null,
          houseName: "another house",
          presentedOn: state.currentDate,
          deadlineDate: toDate,
        },
      }),
      cashCents: 0,
      holdings: holdings!,
    };
    const stepped = advanceOneWeek(data, shaped).state;
    // The broker departed at 4g, his 6,000 of owing (5,000
    // standing plus the week's salary) paid nothing at a
    // cashless door and struck with his line.
    expect(
      rosterOf(stepped).brokers.some((b) => b.id === brokerId)
    ).toBe(false);
    // The record carries the roster's own sum — the head
    // broker's 1,000 alone — not step 1's 7,000.
    expect(stepped.bankruptcy.payrollOwedCents).toBe(1000);
    expect(stepped.bankruptcy.shareOwedCents).toBe(0);
    // And the reading on that true figure: the firm can raise
    // it, so no watch seats and no judgment lands.
    expect(stepped.bankruptcy.owingWatchSince).toBeNull();
    expect(stepped.bankruptcy.pendingJudgment).toBeNull();
  });
});

describe("Bug Sweep 2 A — C-2/C-3: Carry On settles the Back Office and instruments books", () => {
  it("discharges the examination fine, lands the backlog entire under Ruling 1, and settles the instruments book at sacrifice or strikes it", () => {
    const base = foundFirm();
    const judgedOn = base.currentDate;
    const option: OptionsPosition = {
      companyID: "apex-lakes-railway",
      strikeCents: 5000,
      expiryYear: 1927,
      expiryMonth: 6,
      side: "long",
      contracts: 2,
      premiumCents: 4000,
      openedOn: judgedOn,
    };
    const mark = optionPositionMarkCents(data, option, judgedOn);
    expect(mark).not.toBeNull();
    expect(mark!).toBeGreaterThan(0);
    const expectedProceeds = Math.floor((mark! * 9 + 5) / 10);
    const s: GameState = {
      ...base,
      cashCents: 0,
      holdings: {},
      instruments: {
        options: [option],
        indexOptions: [],
        // A fund standing with no record and no price: struck.
        etfHoldings: {
          "no-such-fund": { shares: 25, totalCostBasisCents: 187500 },
        },
      },
      backOffice: {
        ...createEmptyBackOfficeState(),
        examinationFineOwedCents: 250000,
        pendingSettlementCents: 50000,
        pendingDividendsCents: 111,
        pendingRealizedCents: 222,
        pendingSettlementSince: "1925-12-05",
        backlogWeeks: 3,
      },
      bankruptcy: {
        ...base.bankruptcy,
        pendingJudgment: {
          judgedOn,
          cashCents: 0,
          holdingsValueCents: 0,
          salaryOwedCents: 0,
          leaseOwedCents: 0,
          shareOwedCents: 0,
          wageClaims: [],
          capitalTest: false,
          closesFirm: false,
        },
        judgmentsTaken: 1,
      },
    };
    const res = applyCarryOn(data, s);
    expect(res.ok).toBe(true);
    // C-2, fine half: discharged to zero with the old book.
    expect(res.state.backOffice?.examinationFineOwedCents).toBe(0);
    // C-2, backlog half — as written by the fix build, the
    // standing settlements crossed entire, that standing
    // being under its own ruling, then pending. The ruling
    // landed (Bug Sweep 2, Ruling 1 — Gregory's ruling, Dec
    // 29, 2026) and the rulings build settled it: the
    // backlog LANDS in the reduced firm's hand, its
    // dividends and realized parts with it, and the book
    // opens with nothing standing over. The backlog leg of
    // this test reads as ruled from that build; the fine
    // and instruments legs stand as the fix build wrote
    // them.
    expect(res.state.backOffice?.pendingSettlementCents).toBe(0);
    expect(res.state.backOffice?.pendingDividendsCents).toBe(0);
    expect(res.state.backOffice?.pendingRealizedCents).toBe(0);
    expect(res.state.backOffice?.pendingSettlementSince).toBeNull();
    expect(res.state.backOffice?.backlogWeeks).toBe(3);
    // C-3: the instruments book opens empty; the priced
    // position raised its sacrifice value into the road's
    // cash, and the unpriced one was struck and stated.
    expect(res.state.instruments).toEqual({
      options: [],
      indexOptions: [],
      etfHoldings: {},
    });
    // The road's cash: the instruments' sacrifice proceeds
    // and the landed backlog, the state carrying no other
    // raisable book and the judgment no wage claims.
    expect(res.state.cashCents).toBe(expectedProceeds + 50000);
    const summary = res.state.history[0]?.summary ?? "";
    expect(summary).toContain("instruments book was settled");
    expect(summary).toContain("struck from the book");
    expect(summary).toContain(
      "examination fine of $2,500.00 standing against the old book was discharged"
    );
    expect(summary).toContain("back office backlog");
    expect(summary).toContain("$500.00");
    expect(res.state.history[0]?.cashDeltaCents).toBe(
      expectedProceeds + 50000
    );
  });
});

describe("Bug Sweep 2 A — Item 29: the 1929 backlog notice stands honest", () => {
  it("names the first capacity morning from the register: 1930-01-01", () => {
    expect(FIRST_PROCESSING_CAPACITY_DATE).toBe("1930-01-01");
  });

  it("in a 1929 strained week the notice states that no capacity yet exists; in 1987 it states that the firm holds none", () => {
    const base = foundFirm();
    const week1929 = reconcileBacklogWeek({
      book: createEmptyBackOfficeState(),
      state: base,
      toDate: "1929-11-02",
      weekCashDeltaCents: 5000,
      weekDividendsCents: 5000,
      weekRealizedCents: 0,
    });
    expect(week1929.deferred).toBe(true);
    const text1929 = week1929.notices[0]?.text ?? "";
    expect(text1929).toContain(
      "No machine, no bureau, and no rented capacity yet exists that a firm could hold"
    );
    expect(text1929).not.toContain("The firm holds no machine");

    const week1987 = reconcileBacklogWeek({
      book: createEmptyBackOfficeState(),
      state: base,
      toDate: "1987-10-24",
      weekCashDeltaCents: 5000,
      weekDividendsCents: 5000,
      weekRealizedCents: 0,
    });
    expect(week1987.deferred).toBe(true);
    const text1987 = week1987.notices[0]?.text ?? "";
    expect(text1987).toContain(
      "The firm holds no machine, no bureau, and no rented capacity to clear a week like this one with."
    );
    expect(text1987).not.toContain("yet exists");
  });
});

describe("Bug Sweep 2 A — D-5: backlog deferral holds only cash-bearing notices", () => {
  it("in a deferred week the exchange-move delisting notice stands entire while the dividend notice defers with its money", () => {
    // A synthetic pack on the era's own data: one name moves
    // exchanges in the late week of 1929-11-02 (a notice
    // carrying no cash and writing no entry), and Apex pays a
    // cash dividend the same week (a cash-bearing notice).
    const root = resolve(process.cwd(), "public/data");
    const pack = JSON.parse(
      readFileSync(resolve(root, "pack-trial-era1.json"), "utf-8")
    ) as MarketPack;
    const synthetic = structuredClone(pack) as unknown as {
      companies: Array<Record<string, unknown>>;
      corporateActions: Array<{
        companyID: string;
        actions: Array<Record<string, unknown>>;
      }>;
    };
    const mover = synthetic.companies.find(
      (c) => c.id === "hartwell-motor-car"
    )!;
    mover.delisting = {
      date: { year: 1929, month: 10, day: 30 },
      cause: "exchangeMove",
      valuePerShareCents: 0,
    };
    const apexActions = synthetic.corporateActions.find(
      (r) => r.companyID === "apex-lakes-railway"
    )!;
    const dividend = apexActions.actions.find(
      (a) => a.kind === "cashDividend"
    )!;
    dividend.date = { year: 1929, month: 10, day: 30 };
    const news = JSON.parse(
      readFileSync(resolve(root, "news-deck-trial-era1.json"), "utf-8")
    ) as NewsDeck;
    const descriptions = JSON.parse(
      readFileSync(resolve(root, "company-descriptions-trial.json"), "utf-8")
    ) as CompanyDescriptionsFile;
    const clientRoster = JSON.parse(
      readFileSync(resolve(root, "era1-clients.json"), "utf-8")
    ) as EraClientRosterFile;
    const synthData = indexEraData(
      synthetic as unknown as MarketPack,
      news,
      descriptions,
      clientRoster,
      undefined,
      undefined,
      undefined
    );
    const founded = createNewGame(synthData, {
      firmName: "Deferral House",
      tier: "Standard",
      broker: DEFAULT_BROKER_APPEARANCE,
      assistantId: "mabel",
    });
    const fromDate = "1929-10-26";
    const shaped: GameState = {
      ...founded,
      currentDate: fromDate,
      dateIndex: synthData.dates.indexOf(fromDate),
      holdings: {
        "apex-lakes-railway": { shares: 100, totalCostBasisCents: 0 },
      },
    };
    const stepped = advanceOneWeek(synthData, shaped).state;
    expect(stepped.currentDate).toBe("1929-11-02");
    // The week deferred: the dividend's money stands over.
    expect(stepped.backOffice?.pendingSettlementCents).toBeGreaterThan(0);
    const texts = stepped.weekNotices.map((n) => n.text);
    // The non-cash delisting notice stands in its week entire.
    expect(
      texts.some((t) => t.includes("moved exchanges; holdings remain open"))
    ).toBe(true);
    // The cash-bearing dividend notice does not run as landed.
    expect(texts.some((t) => t.includes("Cash dividend from"))).toBe(false);
  });
});

describe("Bug Sweep 2 A — B-7/B-4: training's record", () => {
  it("counts only the grades training bought, under its own category, the effective grade standing exactly as before", () => {
    const { state, brokerId } = hiredHouse();
    // The service road has earned two grades (52 weeks); no
    // grade has been bought.
    const seasoned = withBroker(state, brokerId, {
      serviceWeeks: 52,
      skillLevel: 2,
      trainedLevels: 0,
    });
    const cashBefore = seasoned.cashCents;
    const trained = trainBroker(seasoned, brokerId);
    expect(trained.ok).toBe(true);
    const after = brokerOf(trained.state, brokerId);
    // One grade was bought, and the field counts that one.
    expect(after.trainedLevels).toBe(1);
    // The broker stands at the third grade, exactly as the
    // purchase always left him.
    expect(skillLevelOf(after)).toBe(3);
    expect(after.skillLevel).toBe(3);
    expect(trained.state.cashCents).toBeLessThan(cashBefore);
    // The purchase writes under "training", never "salary".
    const entry = trained.state.history[0]!;
    expect(entry.category).toBe("training");
    expect(entry.summary).toContain("Training for");
  });
});

describe("Bug Sweep 2 A — B-U2: the head-broker guard on the demand answers", () => {
  it("neither meeting nor refusing settles anything on the head broker's line, whatever a save carries there", () => {
    const base = foundFirm();
    const shaped = withBroker(base, HEAD_BROKER_ID, {
      standingDemand: {
        demandedWeeklySalaryCents: 1250,
        rivalId: null,
        houseName: "another house",
        presentedOn: base.currentDate,
        deadlineDate: base.currentDate,
      },
    });
    const met = meetBrokerDemand(shaped, HEAD_BROKER_ID);
    expect(met.ok).toBe(false);
    expect(met.state).toBe(shaped);
    const refused = refuseBrokerDemand(data, shaped, HEAD_BROKER_ID);
    expect(refused.ok).toBe(false);
    expect(refused.state).toBe(shaped);
    // The head broker stands on the roster entire, at no
    // agreed wage.
    const head = brokerOf(shaped, HEAD_BROKER_ID);
    expect(head.agreedWeeklySalaryCents ?? null).toBeNull();
    expect(rosterOf(refused.state).brokers).toHaveLength(
      rosterOf(shaped).brokers.length
    );
  });
});

describe("Bug Sweep 2 A — D-13: the demand notice renders its deadline as a date", () => {
  it("states the deadline in the medium form, never as a raw ISO morning", () => {
    const { state, brokerId } = hiredHouse();
    const seasoned = withBroker(state, brokerId, {
      serviceWeeks: 60,
      skillLevel: 2,
    });
    // Walk the market's readings until a demand is dealt.
    let working = seasoned;
    let dealt: { state: GameState; date: string } | null = null;
    for (let week = 0; week < 160 && !dealt; week++) {
      const index = data.dates.indexOf(working.currentDate) + 1;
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
        weekNotices: step.notices,
      };
      if (brokerOf(working, brokerId).standingDemand) {
        dealt = { state: working, date };
      }
    }
    expect(dealt).not.toBeNull();
    const demand = brokerOf(dealt!.state, brokerId).standingDemand!;
    const notice = dealt!.state.weekNotices.find((n) =>
      n.text.includes("A Demand at the Desk")
    )!;
    expect(notice.text).toContain(formatDateMedium(demand.deadlineDate));
    expect(notice.text).not.toContain(demand.deadlineDate);
  });
});

describe("Bug Sweep 2 A — A-3: the telephone count seats only what seats", () => {
  it("a taken slip that cannot seat — a sale of shares the account does not hold — counts nothing and is announced as nothing", () => {
    const founded = foundFirm();
    // Clara Bowtie's slip of 1929-10-26 sells ten Dunmore
    // Telephone shares; jumped to the week entire, her account
    // holds none, so the taken call seats nothing.
    const fromDate = "1929-10-19";
    const shaped: GameState = {
      ...founded,
      currentDate: fromDate,
      dateIndex: data.dates.indexOf(fromDate),
    };
    const stepped = advanceOneWeek(data, shaped).state;
    expect(stepped.currentDate).toBe("1929-10-26");
    const clara = stepped.clientBook.keyClients.find(
      (c) => c.id === "clara-bowtie"
    )!;
    expect(clara.activeOrder ?? null).toBeNull();
    // No notice claims a call was taken and stood on the book.
    expect(
      stepped.weekNotices.some((n) => n.text.includes("The telephone took"))
    ).toBe(false);
  });
});

describe("Bug Sweep 2 A — C-4: the settled tree threads the circle step", () => {
  it("a lease cut that morning grants no Electronic Mail counsel pass that week", () => {
    const century = loadCenturyData();
    const base = createNewGame(century, {
      firmName: "Message House",
      tier: "Classroom",
      broker: DEFAULT_BROKER_APPEARANCE,
      assistantId: "clara",
    });
    const client: KeyClientBookAccount = {
      id: "will-rogerson",
      joinedDate: "1926-01-02",
      closedDate: null,
      brokerId: null,
      standing: 72,
      cashCents: 0,
      holdings: {},
      ordersExecuted: 0,
      commissionEarnedForFirmCents: 0,
      activeOrder: null,
      lastOrderIssuedDate: null,
      history: [],
    };
    const founded: GameState = {
      ...base,
      clientBook: {
        ...base.clientBook,
        keyClients: [...base.clientBook.keyClients, client],
      },
    };
    const met = meetCircleInvestor(century, founded, "bernard-barook");
    expect(met.ok).toBe(true);
    const confidant: GameState = {
      ...met.state,
      techTree: {
        holdings: [
          { nodeId: "electronic-mail", takenDate: "1926-01-02", seats: 1 },
        ],
      },
      circle: {
        ...met.state.circle,
        members: met.state.circle.members.map((m) =>
          m.investorId === "bernard-barook"
            ? { ...m, account: { ...m.account, standing: 90 } }
            : m
        ),
      },
      fixtures: {
        leaseSettledThrough: "1925-12-09",
        leaseOwedCents: 0,
        leaseUnpaidRun: 0,
        cumulativeLeasePaidCents: 0,
      },
    };
    // The control: the rent is covered, the mail stands, and
    // the week's counsel pass fires on 1926-01-09.
    const control = advanceOneWeek(century, {
      ...confidant,
      cashCents: 10_000_000,
    }).state;
    expect(
      (control.techTree?.holdings ?? []).some(
        (h) => h.nodeId === "electronic-mail"
      )
    ).toBe(true);
    expect(
      circleMemberOf(control.circle, "bernard-barook")!.counsels.length
    ).toBeGreaterThan(0);
    // The cut: three unpaid settlements stand behind the
    // morning and the cash is empty, so step 1b ends the mail
    // lease — and no counsel pass fires in the week it left.
    const cut = advanceOneWeek(century, {
      ...confidant,
      cashCents: 0,
      fixtures: { ...confidant.fixtures, leaseUnpaidRun: 2 },
    }).state;
    expect(
      (cut.techTree?.holdings ?? []).some(
        (h) => h.nodeId === "electronic-mail"
      )
    ).toBe(false);
    expect(
      circleMemberOf(cut.circle, "bernard-barook")!.counsels.length
    ).toBe(0);
  });
});
