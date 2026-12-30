import { readFileSync } from "node:fs";
import { resolve } from "node:path";
import { describe, expect, it } from "vitest";
import { getAssistantReport } from "./assistantReport";
import {
  DEFAULT_BROKER_APPEARANCE,
  createNewGame,
  getPriceQuoteOnDate,
  indexCenturyData,
  settleWholeTransactionCents,
} from "./marketEngine";
import type {
  CompanyDescriptionsFile,
  EraClientRosterFile,
  GameState,
  LoadedEraData,
  MarketPack,
  NewsDeck,
  TechHolding,
  VentureHoldingRecord,
} from "./types";

/**
 * Capstone Build 1 — the Assistant's Report (Gregory's
 * directive, Dec 29, 2026). Every round opens with her summary
 * report and recommendations; the monthly settlement carries
 * the fuller one; and the report's depth is the information
 * technology the firm holds. These proofs stand on the packs'
 * own record: the founding morning of 1926, the Harbor
 * Payments filing of Dec 9, 2023, a dividend-paying name of
 * March 1985, and the Republic of Peru's election.
 */

function loadCenturyData(): LoadedEraData {
  const root = resolve(process.cwd(), "public/data");
  const read = (name: string) =>
    JSON.parse(readFileSync(resolve(root, name), "utf-8"));
  const eras = [1, 2, 3, 4, 5, 6, 7, 8, 9].map((era) => ({
    pack: read(`pack-trial-era${era}.json`) as MarketPack,
    news: read(`news-deck-trial-era${era}.json`) as NewsDeck,
    clientRoster: read(`era${era}-clients.json`) as EraClientRosterFile,
    ventureCatalog: read(`era${era}-ventures.json`),
  }));
  const descriptions = read(
    "company-descriptions-trial.json"
  ) as CompanyDescriptionsFile;
  return indexCenturyData(eras, descriptions);
}

const centuryData = loadCenturyData();

function foundedState(): GameState {
  return createNewGame(centuryData, {
    firmName: "Report House",
    tier: "Standard",
    broker: DEFAULT_BROKER_APPEARANCE,
    assistantId: "mabel",
  });
}

const techHolding = (nodeId: string, seats = 1): TechHolding => ({
  nodeId,
  takenDate: "1926-01-02",
  seats,
});

describe("The Assistant's Report — the weekly form", () => {
  it("stands at a week's opening, from the paper and the books alone where the firm holds no information technology", () => {
    const report = getAssistantReport(centuryData, foundedState());
    expect(report.kind).toBe("weekly");
    expect(report.date).toBe("1926-01-02");
    expect(report.summaryLines.length).toBeGreaterThanOrEqual(3);
    expect(report.summaryLines[0]).toContain("The house stands at");
    expect(report.summaryLines[0]).toContain("net worth of");
    expect(report.monthLines).toEqual([]);
    // No technology held: no depth line stands, and none is
    // advertised in its place.
    expect(report.depthLines).toEqual([]);
    // No condition stands at the founding: she recommends
    // nothing.
    expect(report.recommendations).toEqual([]);
  });

  it("reads the same on every reading of the same morning, and across a save's serialization and restore", () => {
    const state = foundedState();
    const first = getAssistantReport(centuryData, state);
    expect(getAssistantReport(centuryData, state)).toEqual(first);
    const restored = JSON.parse(JSON.stringify(state)) as GameState;
    expect(getAssistantReport(centuryData, restored)).toEqual(first);
  });
});

describe("The Assistant's Report — the monthly form", () => {
  it("carries the closed month's ledger on a morning whose step crossed the month's boundary", () => {
    const base = foundedState();
    const state: GameState = {
      ...base,
      previousDate: "1926-01-30",
      currentDate: "1926-02-06",
      history: [
        {
          id: "m1",
          date: "1926-01-15",
          category: "dividend",
          summary: "A dividend received.",
          cashDeltaCents: 50000,
        },
        {
          id: "m2",
          date: "1926-01-20",
          category: "client",
          summary: "A client's commission.",
          cashDeltaCents: 30000,
        },
        {
          id: "m3",
          date: "1926-01-22",
          category: "salary",
          summary: "Wages paid.",
          cashDeltaCents: -10000,
        },
        {
          id: "m4",
          date: "1926-01-25",
          category: "trade",
          summary: "A trade settled.",
          cashDeltaCents: -20000,
        },
      ],
    };
    const report = getAssistantReport(centuryData, state);
    expect(report.kind).toBe("monthly");
    expect(report.monthLines.length).toBeGreaterThanOrEqual(1);
    const monthText = report.monthLines.join(" ");
    expect(monthText).toContain("January 1926");
    expect(monthText).toContain("$500.00");
    expect(monthText).toContain("$300.00");
    expect(monthText).toContain("$100.00");
    expect(monthText).toContain("settled 1 trade");

    // A morning inside one month keeps the weekly form, and
    // no month lines stand.
    const weekly = getAssistantReport(centuryData, {
      ...state,
      previousDate: "1926-02-06",
      currentDate: "1926-02-13",
    });
    expect(weekly.kind).toBe("weekly");
    expect(weekly.monthLines).toEqual([]);
  });
});

describe("The Assistant's Report — the depth the technology affords", () => {
  it("gains the reading machine's line, documents named, only while a seat of the service stands", () => {
    const base = foundedState();
    const morning: GameState = {
      ...base,
      previousDate: "2023-12-02",
      currentDate: "2023-12-09",
      holdings: {
        "harbor-payments": { shares: 100, totalCostBasisCents: 100 },
      },
      techTree: { holdings: [techHolding("reading-machine")] },
    };
    const withMachine = getAssistantReport(centuryData, morning);
    const machineLine = withMachine.depthLines.find(
      (l) => l.seat === "The Reading Machine"
    );
    expect(machineLine).toBeDefined();
    expect(machineLine!.text).toContain(
      "Harbor Payments Network, Inc. — Cash Dividend"
    );

    const withoutMachine = getAssistantReport(centuryData, {
      ...morning,
      techTree: { holdings: [] },
    });
    expect(
      withoutMachine.depthLines.find((l) => l.seat === "The Reading Machine")
    ).toBeUndefined();
  });

  it("gains the Street's estimates beside a held name only while Research Distribution stands", () => {
    // A name the set's own record pays a dividend on inside
    // the trailing three years of the morning asked — the
    // estimates line's own derivation.
    const paying = Object.keys(centuryData.actionsById).find((id) =>
      (centuryData.actionsById[id] ?? []).some((a) => {
        if (a.kind !== "cashDividend") return false;
        const iso = `${a.date.year}-${String(a.date.month).padStart(2, "0")}-${String(a.date.day).padStart(2, "0")}`;
        return iso > "1982-03-02" && iso <= "1985-03-02";
      })
    );
    expect(paying).toBeDefined();
    const base = foundedState();
    const morning: GameState = {
      ...base,
      previousDate: "1985-02-23",
      currentDate: "1985-03-02",
      holdings: {
        [paying!]: { shares: 100, totalCostBasisCents: 100 },
      },
      techTree: { holdings: [techHolding("research-distribution")] },
    };
    const withService = getAssistantReport(centuryData, morning);
    const estimateLine = withService.depthLines.find(
      (l) => l.seat === "Research Distribution"
    );
    expect(estimateLine).toBeDefined();
    expect(estimateLine!.text).toContain("First Call");

    const withoutService = getAssistantReport(centuryData, {
      ...morning,
      techTree: { holdings: [] },
    });
    expect(
      withoutService.depthLines.find(
        (l) => l.seat === "Research Distribution"
      )
    ).toBeUndefined();
  });
});

describe("The Assistant's Report — her recommendations", () => {
  it("recommends answering an election standing unworked, and stands silent once none stands", () => {
    const peru = centuryData.ventureCatalog.find(
      (v) => v.id === "republic-of-peru"
    )!;
    const electionStage = peru.stages.find((s) => s.election)!;
    const holding: VentureHoldingRecord = {
      ventureID: peru.id,
      pledgedDate: "1928-03-03",
      closed: true,
      committedCents: 100000,
      paidCents: 100000,
      owingCents: 0,
      landedStageIds: [],
      pendingElectionStageId: electionStage.id,
      feesCollectedCents: 0,
      settledOutcomeCents: 0,
      standingValueCents: 100000,
      settled: false,
      carriedForward: false,
    };
    const base = foundedState();
    const waiting: GameState = {
      ...base,
      previousDate: "1953-01-17",
      currentDate: "1953-01-24",
      ventureBook: { ...base.ventureBook, holdings: [holding] },
    };
    const report = getAssistantReport(centuryData, waiting);
    const rec = report.recommendations.find((r) =>
      r.key.startsWith("election-")
    );
    expect(rec).toBeDefined();
    expect(rec!.text).toContain(peru.title);

    const answered = getAssistantReport(centuryData, {
      ...waiting,
      ventureBook: { ...base.ventureBook, holdings: [] },
    });
    expect(
      answered.recommendations.find((r) => r.key.startsWith("election-"))
    ).toBeUndefined();
  });

  it("recommends looking hard at a soured holding, at the brokers' own ruled fall, and not before it", () => {
    const quote = getPriceQuoteOnDate(
      centuryData,
      "harbor-payments",
      "2023-12-09"
    )!;
    const valueCents = settleWholeTransactionCents(quote.count, 100, quote.unit);
    const base = foundedState();
    const morning: GameState = {
      ...base,
      previousDate: "2023-12-02",
      currentDate: "2023-12-09",
      holdings: {
        // Carried at twice its standing value: soured past
        // the fifth part of its cost given back.
        "harbor-payments": {
          shares: 100,
          totalCostBasisCents: valueCents * 2,
        },
      },
    };
    const soured = getAssistantReport(centuryData, morning);
    const rec = soured.recommendations.find(
      (r) => r.key === "holding-soured-harbor-payments"
    );
    expect(rec).toBeDefined();
    expect(rec!.text).toContain("Harbor Payments");

    // Carried at its standing value: nothing has soured, and
    // she does not speak.
    const sound = getAssistantReport(centuryData, {
      ...morning,
      holdings: {
        "harbor-payments": {
          shares: 100,
          totalCostBasisCents: valueCents,
        },
      },
    });
    expect(
      sound.recommendations.find((r) => r.key.startsWith("holding-soured-"))
    ).toBeUndefined();
  });

  it("recommends putting idle cash to work only a month and more in, and wages owing whenever they stand", () => {
    const base = foundedState();
    // At the founding, the whole stake stands in cash — and
    // the rule's month has not run, so she does not speak.
    expect(
      getAssistantReport(centuryData, base).recommendations.find(
        (r) => r.key === "cash-idle"
      )
    ).toBeUndefined();
    const aMonthIn: GameState = { ...base, dateIndex: 10 };
    const idle = getAssistantReport(centuryData, aMonthIn);
    expect(
      idle.recommendations.find((r) => r.key === "cash-idle")
    ).toBeDefined();

    const owing: GameState = {
      ...base,
      staffing: {
        ...base.staffing,
        brokers: base.staffing.brokers.map((b, i) =>
          i === 0 ? { ...b, salaryOwedCents: 12500 } : b
        ),
      },
    };
    const wages = getAssistantReport(centuryData, owing);
    const rec = wages.recommendations.find((r) => r.key === "payroll-owing");
    expect(rec).toBeDefined();
    expect(rec!.text).toContain("$125.00");
  });
});

describe("Bug Sweep 2 — Sub-Build B regressions", () => {
  it("B-2: the wire depth line reads the channel's real gate — an account opened under the old gate, with no website standing, is not counted", () => {
    const base = foundedState();
    const account = base.clientBook.keyClients[0]!;
    const openedUnderOldGate: GameState = {
      ...base,
      previousDate: "1996-01-27",
      currentDate: "1996-02-03",
      clientBook: {
        ...base.clientBook,
        keyClients: base.clientBook.keyClients.map((a, i) =>
          i === 0 ? { ...a, wireOpenedOn: "1996-02-03" } : a
        ),
      },
      techTree: {
        holdings: [techHolding("internet-connection")],
      },
    };
    expect(account.wireOpenedOn ?? null).toBeNull();
    const noWebsite = getAssistantReport(centuryData, openedUnderOldGate);
    expect(
      noWebsite.depthLines.find((l) => l.seat === "The Wire")
    ).toBeUndefined();

    const withWebsite = getAssistantReport(centuryData, {
      ...openedUnderOldGate,
      techTree: {
        holdings: [
          techHolding("internet-connection"),
          techHolding("firm-website"),
        ],
      },
    });
    const line = withWebsite.depthLines.find((l) => l.seat === "The Wire");
    expect(line).toBeDefined();
    expect(line!.text).toContain("1 client's wire account stands open");
  });

  it("B-3/D-3: her tray line counts the standing Peru election — it does not say nothing stands waiting", () => {
    const peru = centuryData.ventureCatalog.find(
      (v) => v.id === "republic-of-peru"
    )!;
    const electionStage = peru.stages.find((s) => s.election)!;
    const holding: VentureHoldingRecord = {
      ventureID: peru.id,
      pledgedDate: "1928-03-03",
      closed: true,
      committedCents: 100000,
      paidCents: 100000,
      owingCents: 0,
      landedStageIds: [],
      pendingElectionStageId: electionStage.id,
      feesCollectedCents: 0,
      settledOutcomeCents: 0,
      standingValueCents: 100000,
      settled: false,
      carriedForward: false,
    };
    const base = foundedState();
    const report = getAssistantReport(centuryData, {
      ...base,
      previousDate: "1953-01-17",
      currentDate: "1953-01-24",
      ventureBook: { ...base.ventureBook, holdings: [holding] },
    });
    const trayLine = report.summaryLines.find((l) =>
      l.includes("message tray")
    )!;
    expect(trayLine).not.toContain("Nothing stands waiting");
    expect(trayLine).toMatch(/\d+ items? stands? waiting/);
  });

  it("B-4: the month's salaries line is wages alone, and the training spend is named as training", () => {
    const base = foundedState();
    const trainingEntry = {
      id: "m5",
      date: "1926-01-24",
      category: "training",
      summary: "A broker's training bought.",
      cashDeltaCents: -4000,
    } as unknown as GameState["history"][number];
    const state: GameState = {
      ...base,
      previousDate: "1926-01-30",
      currentDate: "1926-02-06",
      history: [
        {
          id: "m3",
          date: "1926-01-22",
          category: "salary",
          summary: "Wages paid.",
          cashDeltaCents: -10000,
        },
        trainingEntry,
      ],
    };
    const report = getAssistantReport(centuryData, state);
    expect(report.kind).toBe("monthly");
    const monthText = report.monthLines.join(" ");
    expect(monthText).toContain("paid $100.00 in salaries");
    expect(monthText).toContain("paid $40.00 in training");
    expect(monthText).not.toContain("$140.00 in salaries");
  });

  it("D-8: recommendation 2 names no early settlement — the wages stand first at the next settlement in the standing order", () => {
    const base = foundedState();
    const owing: GameState = {
      ...base,
      staffing: {
        ...base.staffing,
        brokers: base.staffing.brokers.map((b, i) =>
          i === 0 ? { ...b, salaryOwedCents: 12500 } : b
        ),
      },
    };
    const rec = getAssistantReport(centuryData, owing).recommendations.find(
      (r) => r.key === "payroll-owing"
    )!;
    expect(rec.text).toContain(
      "the wages stand first at the next settlement in the standing order"
    );
    expect(rec.text).not.toContain("settle it at the next settlement");
  });
});
