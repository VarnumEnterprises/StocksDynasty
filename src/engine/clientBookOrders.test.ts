import { readFileSync } from "node:fs";
import { resolve } from "node:path";
import { describe, expect, it } from "vitest";
import {
  advanceOneWeek,
  createNewGame,
  DEFAULT_BROKER_APPEARANCE,
  getPriceOnDate,
  indexCenturyData,
} from "./marketEngine";
import type {
  CompanyDescriptionsFile,
  EraClientRosterFile,
  GameState,
  LoadedEraData,
  MarketPack,
  NewsDeck,
} from "./types";

/**
 * The bug sweep of Dec 28, 2026 — the fourth suspicion, settled
 * by probe and kept as a standing guard. Slice 3 read that the
 * Client Book folio's signed order slip renders only where the
 * order's company carries a price on the morning, and could not
 * settle whether the engine can leave a signed order standing on
 * a company since delisted or otherwise unpriced — the slip gone
 * without a word while the book's overview still flags it. The
 * probe walked the real engine over the years the order schedule
 * spans: every standing pending order's company carried a price
 * on every morning of the order's life (28 sightings, no
 * offender), because the schedule's companies delist decades
 * after their orders or never, and an order lives four weeks at
 * the longest. The state is unreachable on the standing data;
 * this walk stands so a future revision of the schedule or the
 * packs that creates it fails here, in the open.
 */

const root = resolve(process.cwd(), "public/data");
const read = (name: string) =>
  JSON.parse(readFileSync(resolve(root, name), "utf-8"));

function loadCenturyData(): LoadedEraData {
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

describe("Bug sweep (Dec 28, 2026) — the pending-order slip's price", () => {
  it("no standing pending order ever names a company unpriced on the morning", () => {
    const data = loadCenturyData();
    let state: GameState = createNewGame(data, {
      firmName: "Slip Guard House",
      tier: "Classroom",
      broker: DEFAULT_BROKER_APPEARANCE,
      assistantId: "mabel",
    });
    let sightings = 0;
    const offenders: string[] = [];
    for (let week = 0; week < 520; week += 1) {
      state = advanceOneWeek(data, state).state;
      for (const acct of state.clientBook.keyClients) {
        if (acct.closedDate === null && acct.activeOrder?.status === "pending") {
          sightings += 1;
          if (
            getPriceOnDate(data, acct.activeOrder.companyID, state.currentDate) ===
            null
          ) {
            offenders.push(
              `${state.currentDate}: ${acct.id} on ${acct.activeOrder.companyID}`
            );
          }
        }
      }
      if (state.currentDate >= "1935-01-01") break;
    }
    expect(sightings).toBeGreaterThan(0);
    expect(offenders).toEqual([]);
  }, 300000);
});
