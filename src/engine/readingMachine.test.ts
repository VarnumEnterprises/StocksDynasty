import { readFileSync } from "node:fs";
import { resolve } from "node:path";
import { describe, expect, it } from "vitest";
import {
  DEFAULT_BROKER_APPEARANCE,
  advanceOneWeek,
  createNewGame,
  indexCenturyData,
} from "./marketEngine";
import { getReadingMachineReadings } from "./readingMachine";
import { rosterOf } from "./staffing";
import { takeTechNode } from "./techTree";
import type {
  CompanyDescriptionsFile,
  EraClientRosterFile,
  GameState,
  LoadedEraData,
  MarketPack,
  NewsDeck,
} from "./types";

/**
 * Family 7 — the Reading Machine (Tech Remedy Walk, Gregory's
 * ruling, Dec 29, 2026). The node's face promised the machine's
 * first pass over the morning's filings, transcripts, and
 * statements, each summary standing with the documents it read
 * named beside it, for the assistant to check — and no summary
 * was ever prepared. These proofs stand on the packs' own
 * record: the Era 9 deck's dispatches of Jul 13 and Sep 14,
 * 2024, and the dividend filings of Dec 9, 2023. Every summary
 * asserted here is the record's own text, read at its first
 * sentence or at the register's own note.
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
    firmName: "Reading House",
    tier: "Standard",
    broker: DEFAULT_BROKER_APPEARANCE,
    assistantId: "mabel",
  });
}

/** A founded state standing on a chosen morning, its window set by hand, with the reading machine's seats as given. */
function morningState(args: {
  previousDate: string;
  currentDate: string;
  seats: number;
  firmHoldings?: GameState["holdings"];
}): GameState {
  const base = foundedState();
  return {
    ...base,
    previousDate: args.previousDate,
    currentDate: args.currentDate,
    holdings: args.firmHoldings ?? {},
    techTree: {
      holdings:
        args.seats > 0
          ? [
              {
                nodeId: "reading-machine",
                takenDate: "2023-11-04",
                seats: args.seats,
              },
            ]
          : [],
    },
  };
}

const HARBOR_DISPATCH_SUMMARY =
  "Harbor Payments reports that its toll river now runs through the checkout of nearly everything: the shop, the telephone, the watch, and the machine that orders for the house.";

describe("Family 7 — the Reading Machine's first pass", () => {
  it("reads the morning's dispatch at the desk whose book carries the name, the document named beside the summary", () => {
    const state = morningState({
      previousDate: "2024-07-06",
      currentDate: "2024-07-13",
      seats: 1,
      firmHoldings: {
        "harbor-payments": { shares: 100, totalCostBasisCents: 240000 },
      },
    });
    const desks = getReadingMachineReadings(centuryData, state);
    expect(desks.length).toBe(1);
    expect(desks[0]!.isHeadBroker).toBe(true);
    const reading = desks[0]!.readings.find(
      (r) => r.documentKind === "dispatch"
    );
    expect(reading).toBeDefined();
    expect(reading!.documentName).toBe(
      "Harbor Payments at the Checkout of Everything"
    );
    expect(reading!.summary).toBe(HARBOR_DISPATCH_SUMMARY);
    expect(reading!.source).toBe("paper");
    expect(reading!.date).toBe("2024-07-13");
    expect(reading!.companyName).toBe("Harbor Payments Network, Inc.");
  });

  it("prepares nothing where no seat stands", () => {
    const state = morningState({
      previousDate: "2024-07-06",
      currentDate: "2024-07-13",
      seats: 0,
      firmHoldings: {
        "harbor-payments": { shares: 100, totalCostBasisCents: 240000 },
      },
    });
    expect(getReadingMachineReadings(centuryData, state)).toEqual([]);
  });

  it("reads the morning's filing at the register's own note, named by its company and kind", () => {
    const state = morningState({
      previousDate: "2023-12-02",
      currentDate: "2023-12-09",
      seats: 1,
      firmHoldings: {
        "harbor-payments": { shares: 100, totalCostBasisCents: 240000 },
      },
    });
    const desks = getReadingMachineReadings(centuryData, state);
    const reading = desks
      .flatMap((d) => d.readings)
      .find((r) => r.documentKind === "filing");
    expect(reading).toBeDefined();
    expect(reading!.documentName).toBe(
      "Harbor Payments Network, Inc. — Cash Dividend"
    );
    expect(reading!.summary).toBe(
      "Quarterly cash dividend of 32.4 cents per share. TRIAL DATA: invented amount of the Invented Century set."
    );
    expect(reading!.source).toBe("register");
    expect(reading!.date).toBe("2023-12-09");
  });

  it("leaves a seatless second desk's pile unread, and reads it when the second seat stands", () => {
    const base = morningState({
      previousDate: "2024-09-07",
      currentDate: "2024-09-14",
      seats: 1,
    });
    const head = rosterOf(base).brokers[0]!;
    const secondBroker = {
      ...head,
      id: "second-broker",
      name: "Second Broker",
      isHeadBroker: false,
      hiredOn: base.currentDate,
    };
    const seated: GameState = {
      ...base,
      staffing: { brokers: [head, secondBroker] },
      clientBook: {
        ...base.clientBook,
        keyClients: [
          {
            id: "client-at-the-second-desk",
            joinedDate: "2024-01-06",
            closedDate: null,
            brokerId: "second-broker",
            standing: 50,
            cashCents: 0,
            holdings: {
              "mck-records": { shares: 10, totalCostBasisCents: 24000 },
            },
            ordersExecuted: 0,
            commissionEarnedForFirmCents: 0,
            activeOrder: null,
            lastOrderIssuedDate: null,
            history: [],
          },
        ],
      },
    };

    // One seat stands at the head desk alone: the second desk's
    // documents stand in the paper, unread by the machine.
    const oneSeat = getReadingMachineReadings(centuryData, seated);
    expect(
      oneSeat.find((d) => d.brokerId === "second-broker")
    ).toBeUndefined();
    expect(
      oneSeat
        .flatMap((d) => d.readings)
        .some((r) => r.documentName.includes("MCK Records"))
    ).toBe(false);

    // The second seat stands: the second desk's pile is read,
    // at that desk, with the document named beside the summary.
    const twoSeats: GameState = {
      ...seated,
      techTree: {
        holdings: [
          { nodeId: "reading-machine", takenDate: "2023-11-04", seats: 2 },
        ],
      },
    };
    const desks = getReadingMachineReadings(centuryData, twoSeats);
    const secondDesk = desks.find((d) => d.brokerId === "second-broker");
    expect(secondDesk).toBeDefined();
    const reading = secondDesk!.readings.find(
      (r) => r.documentKind === "dispatch"
    );
    expect(reading).toBeDefined();
    expect(reading!.documentName).toBe("MCK Records at Fifteen");
    expect(reading!.summary).toContain(
      "MCK Records marks fifteen years since its founding"
    );
    expect(reading!.source).toBe("paper");
  });

  it("is honestly silent on a morning whose documents touch no book the house carries", () => {
    const state = morningState({
      previousDate: "2024-07-06",
      currentDate: "2024-07-13",
      seats: 1,
    });
    // The firm holds nothing and no account stands open on the
    // name: the Harbor dispatch stands in the paper, unread.
    expect(getReadingMachineReadings(centuryData, state)).toEqual([]);
  });

  it("stands the readings on a played morning: the seat taken at the catalog, the week advanced, the pass prepared", () => {
    const base = foundedState();
    const julySixth = centuryData.dates.indexOf("2024-07-06");
    expect(julySixth).toBeGreaterThan(0);
    const standing: GameState = {
      ...base,
      dateIndex: julySixth,
      previousDate: "2024-06-29",
      currentDate: "2024-07-06",
      cashCents: 1000000,
      holdings: {
        "harbor-payments": { shares: 100, totalCostBasisCents: 240000 },
      },
    };
    const taken = takeTechNode(standing, "reading-machine", 0);
    expect(taken.ok).toBe(true);
    const stepped = advanceOneWeek(centuryData, taken.state);
    expect(stepped.state.currentDate).toBe("2024-07-13");
    const desks = getReadingMachineReadings(centuryData, stepped.state);
    const reading = desks
      .flatMap((d) => d.readings)
      .find((r) => r.documentKind === "dispatch");
    expect(reading).toBeDefined();
    expect(reading!.documentName).toBe(
      "Harbor Payments at the Checkout of Everything"
    );
    expect(reading!.summary).toBe(HARBOR_DISPATCH_SUMMARY);
  });

  it("stands the readings in the assistant's briefing, on Today's Desk", () => {
    const drawer = readFileSync(
      resolve(process.cwd(), "src/components/overlays/AssistantDrawer.tsx"),
      "utf-8"
    );
    expect(drawer).toContain("getReadingMachineReadings");
    expect(drawer).toContain("The Reading Machine");
    expect(drawer).toContain("reading-machine-box");
  });
});

describe("Bug Sweep 2 — D-12: no composed fallback reading", () => {
  it("renders no reading for a filing whose register note stands empty", () => {
    const state = morningState({
      previousDate: "2023-12-02",
      currentDate: "2023-12-09",
      seats: 1,
      firmHoldings: {
        "harbor-payments": { shares: 100, totalCostBasisCents: 240000 },
      },
    });
    const data: LoadedEraData = {
      ...centuryData,
      actionsById: {
        ...centuryData.actionsById,
        "harbor-payments": [
          {
            date: { year: 2023, month: 12, day: 9 },
            kind: "cashDividend",
            ratioNumerator: null,
            ratioDenominator: null,
            cashPerShareEighthsOfCent: 259,
            successorCompanyID: null,
            newName: null,
            verification: "",
            note: "",
          },
        ],
      },
    };
    const desks = getReadingMachineReadings(data, state);
    const readings = desks.flatMap((d) => d.readings);
    expect(
      readings.filter((r) => r.documentKind === "filing")
    ).toEqual([]);
    expect(
      readings.some((r) => r.summary === "Recorded on the register.")
    ).toBe(false);
  });
});
