import { readFileSync } from "node:fs";
import { resolve } from "node:path";
import { describe, expect, it } from "vitest";
import {
  DEFAULT_BROKER_APPEARANCE,
  createNewGame,
  indexCenturyData,
} from "./marketEngine";
import {
  getOfferingStandingOnDate,
  nextStandingSaturday,
} from "./offeringsAndVentures";
import { waitingWorkFor } from "./waitingWork";
import type {
  CompanyDescriptionsFile,
  EraClientRosterFile,
  GameState,
  LoadedEraData,
  MarketPack,
  NewsDeck,
  VentureHoldingRecord,
} from "./types";

/**
 * Bug Sweep 2 (B-3/D-2/D-3) — the one tray count. Every
 * surface reads waitingWorkFor; these proofs pin the two
 * parts the report used to omit: a standing venture election
 * counts, and an open new issue counts.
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
    firmName: "Tray House",
    tier: "Standard",
    broker: DEFAULT_BROKER_APPEARANCE,
    assistantId: "mabel",
  });
}

describe("waitingWorkFor — the one tray count", () => {
  it("counts a standing venture election (the Peru election)", () => {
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
    const state: GameState = {
      ...base,
      previousDate: "1953-01-17",
      currentDate: "1953-01-24",
      ventureBook: { ...base.ventureBook, holdings: [holding] },
    };
    const work = waitingWorkFor(state, centuryData);
    expect(work.elections).toBe(1);
    expect(work.total).toBe(
      work.clientOrders +
        work.ventureCirculars +
        work.elections +
        work.newIssues
    );
    expect(work.total).toBeGreaterThanOrEqual(1);

    const clear = waitingWorkFor(
      { ...state, ventureBook: { ...base.ventureBook, holdings: [] } },
      centuryData
    );
    expect(clear.elections).toBe(0);
  });

  it("counts an open new issue on a morning one stands open", () => {
    const base = foundedState();
    // Find, on the packs' own record, an offering and a
    // morning on which the tray's own predicate reads it open.
    let openDate: string | null = null;
    for (const offering of centuryData.offerings) {
      // An offering stands open on the standing Saturday its
      // offering morning names — the tray predicate's own day.
      const iso = nextStandingSaturday(offering.offeringDate);
      if (
        getOfferingStandingOnDate(offering, base.newIssuesBook, iso) ===
        "open"
      ) {
        openDate = iso;
        break;
      }
    }
    expect(openDate).not.toBeNull();
    const state: GameState = {
      ...base,
      previousDate: openDate!,
      currentDate: openDate!,
    };
    const work = waitingWorkFor(state, centuryData);
    expect(work.newIssues).toBeGreaterThanOrEqual(1);
    expect(work.total).toBeGreaterThanOrEqual(work.newIssues);
  });

  it("reads zero on the founding morning, where nothing stands waiting", () => {
    const work = waitingWorkFor(foundedState(), centuryData);
    expect(work).toEqual({
      total: 0,
      clientOrders: 0,
      ventureCirculars: 0,
      elections: 0,
      newIssues: 0,
    });
  });
});
