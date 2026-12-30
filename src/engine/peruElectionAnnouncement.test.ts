import { readFileSync } from "node:fs";
import { resolve } from "node:path";
import { describe, expect, it } from "vitest";
import {
  DEFAULT_BROKER_APPEARANCE,
  advanceOneWeek,
  createNewGame,
  decideVentureCircular,
  decideVentureElection,
  ensureFullGameBooks,
  indexCenturyData,
} from "./marketEngine";
import {
  getStandingVentureElections,
  ventureElectionAnnouncementLine,
} from "./offeringsAndVentures";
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
 * Peru's Election — the Announcement (Gregory's ruling,
 * Dec 29, 2026). PR #17 built the election machinery and named
 * two gaps: the Desk Tray and the office's counts did not
 * announce the election, and the assistant did not speak it.
 * Gregory ruled both announcements built. These proofs stand
 * on the PR #17 suite's own road (peruElection.test.ts): a
 * firm that took Peru's circular in September 1927 and stands
 * at the offer's eve, Saturday, January 17, 1953.
 *
 * The tray count is read off the standing reader the tray and
 * the office counts themselves read
 * (getStandingVentureElections). The assistant's line is the
 * one line the engine speaks for her
 * (ventureElectionAnnouncementLine): it stands among the
 * week's notices in the week the election is raised, exactly
 * once across the waiting weeks — the road her other
 * announcements in the weekly flow travel (the bookkeeping
 * catch stands in the week's notices the week it lands, and
 * no week after). She announces; she never decides
 * (Decision 97) — every answer below is still the player's,
 * through decideVentureElection.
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

const data = loadCenturyData();

const peruRecord = data.ventureCatalog.find((v) => v.id === "republic-of-peru")!;
const herLine = ventureElectionAnnouncementLine(peruRecord);

/** A save-shaped jump: move a state to a morning and let the save migration repair its date index, exactly as a resumed save would (the Step 4 suite's standing helper). */
function jumpTo(state: GameState, isoDate: string): GameState {
  const clone = JSON.parse(JSON.stringify(state)) as GameState;
  clone.currentDate = isoDate;
  clone.dateIndex = 0;
  return ensureFullGameBooks(data, clone);
}

function foundFirm(): GameState {
  return createNewGame(data, {
    firmName: "Election House",
    tier: "Classroom",
    broker: DEFAULT_BROKER_APPEARANCE,
    assistantId: "clara",
  });
}

function peruHolding(state: GameState): VentureHoldingRecord {
  return state.ventureBook.holdings.find(
    (h) => h.ventureID === "republic-of-peru"
  )!;
}

function trayElectionCount(state: GameState): number {
  return getStandingVentureElections(data, state.ventureBook).length;
}

function herLineCount(state: GameState): number {
  return state.weekNotices.filter((n) => n.text === herLine).length;
}

/**
 * A firm that took Peru's circular in September 1927, paid its
 * closing that October, and stands on the morning of Saturday,
 * January 17, 1953 — the last Saturday before the offer's date —
 * with the claim at $340 and no election standing. (The PR #17
 * suite's road, unchanged.)
 */
function reachOfferEve(): GameState {
  let state = foundFirm();
  while (state.currentDate < "1927-09-12") {
    state = advanceOneWeek(data, state).state;
  }
  const accept = decideVentureCircular(data, state, "republic-of-peru", true);
  expect(accept.ok).toBe(true);
  state = accept.state;

  while (state.currentDate < "1927-10-15") {
    state = advanceOneWeek(data, state).state;
  }
  const closed = peruHolding(state);
  expect(closed.closed).toBe(true);
  expect(closed.paidCents).toBe(750000);

  state = jumpTo(state, "1952-12-27");
  while (state.currentDate < "1953-01-17") {
    state = advanceOneWeek(data, state).state;
  }
  const eve = peruHolding(state);
  expect(eve.standingValueCents).toBe(34000);
  expect(eve.pendingElectionStageId).toBeUndefined();
  return state;
}

describe("Peru's election — the announcement (Gregory's ruling, Dec 29, 2026)", () => {
  it("(a) the tray count carries the waiting election from the week it is raised until the firm answers, and her line stands in the raising week's notices", () => {
    let state = reachOfferEve();
    // No election stands at the eve, and none on a founded book.
    expect(trayElectionCount(state)).toBe(0);
    expect(trayElectionCount(foundFirm())).toBe(0);
    expect(herLineCount(state)).toBe(0);

    // The step to Saturday, January 24, 1953 raises the
    // election: the tray count carries it from this morning,
    // and her line stands among the week's notices beside the
    // desk's own arising notice — an addition, not a
    // replacement.
    state = advanceOneWeek(data, state).state;
    expect(state.currentDate).toBe("1953-01-24");
    expect(trayElectionCount(state)).toBe(1);
    expect(peruHolding(state).electionAnnouncementDue).toBe(false);
    expect(herLineCount(state)).toBe(1);
    expect(
      state.weekNotices.some((n) =>
        n.text.startsWith("Venture Election — Republic of Peru:")
      )
    ).toBe(true);

    // The answer clears the count the morning it is given.
    const res = decideVentureElection(data, state, "republic-of-peru", true);
    expect(res.ok).toBe(true);
    expect(trayElectionCount(res.state)).toBe(0);
  });

  it("(b) her line stands exactly once across the waiting weeks, while the desk's standing notice names the election every week", () => {
    let state = reachOfferEve();
    let spoken = 0;
    // The raising week and four further waiting weeks.
    while (state.currentDate < "1953-02-21") {
      state = advanceOneWeek(data, state).state;
      spoken += herLineCount(state);
      expect(trayElectionCount(state)).toBe(1);
    }
    expect(spoken).toBe(1);
    // The desk's own standing notice still names the election
    // in the last waiting week: her line announced it once;
    // the desk's record of it standing is a separate road.
    expect(
      state.weekNotices.some((n) =>
        n.text.startsWith("Venture Election Standing — Republic of Peru:")
      )
    ).toBe(true);

    // Holding out clears the count as taking does.
    const res = decideVentureElection(data, state, "republic-of-peru", false);
    expect(res.ok).toBe(true);
    expect(trayElectionCount(res.state)).toBe(0);
  });

  it("(c) a pre-build save with a waiting election gains the announcement at the door, and she speaks it once on the next step", () => {
    let state = reachOfferEve();
    state = advanceOneWeek(data, state).state; // the election stands
    expect(peruHolding(state).pendingElectionStageId).toBeDefined();

    // The pre-build shape: the save was written before the
    // announcement stood, so the holding carries no
    // announcement field anywhere on it.
    const preBuild = JSON.parse(JSON.stringify(state)) as GameState;
    delete peruHolding(preBuild).electionAnnouncementDue;
    expect(
      JSON.stringify(peruHolding(preBuild))
    ).not.toContain("electionAnnouncementDue");

    // The door seats the announcement due on the holding —
    // and the tray count already carries the election.
    const seated = ensureFullGameBooks(data, preBuild);
    expect(peruHolding(seated).electionAnnouncementDue).toBe(true);
    expect(trayElectionCount(seated)).toBe(1);

    // The next weekly step speaks her line, once; the field
    // records it spoken, and no later week speaks it again.
    let stepped = advanceOneWeek(data, seated).state;
    expect(herLineCount(stepped)).toBe(1);
    expect(peruHolding(stepped).electionAnnouncementDue).toBe(false);
    stepped = advanceOneWeek(data, stepped).state;
    expect(herLineCount(stepped)).toBe(0);
  });

  it("(d) an election already announced is not announced again across a save and a load", () => {
    let state = reachOfferEve();
    state = advanceOneWeek(data, state).state; // raised; her line spoken
    expect(peruHolding(state).electionAnnouncementDue).toBe(false);

    // The save carries the spoken record through the door
    // untouched: the door seats due only where the field
    // stands absent, and here it stands recorded.
    const loaded = ensureFullGameBooks(
      data,
      JSON.parse(JSON.stringify(state)) as GameState
    );
    expect(peruHolding(loaded).electionAnnouncementDue).toBe(false);

    const stepped = advanceOneWeek(data, loaded).state;
    expect(herLineCount(stepped)).toBe(0);
    expect(trayElectionCount(stepped)).toBe(1);
  });
});
