import { readFileSync } from "node:fs";
import { resolve } from "node:path";
import { describe, expect, it } from "vitest";
import { applyConduct, getRosterRecordById } from "./clientBook";
import {
  DEFAULT_BROKER_APPEARANCE,
  advanceOneWeek,
  createNewGame,
  ensureFullGameBooks,
  indexCenturyData,
} from "./marketEngine";
import {
  SECURITY_INTRUSION_LOSS_CENTS,
  SECURITY_STANDING_LINE,
  SECURITY_WIRE_LOSS_CENTS,
  reconcileSecurityGuard,
  type SecurityGuardStep,
} from "./securityGuard";
import type {
  CompanyDescriptionsFile,
  EraClientRosterFile,
  GameState,
  LoadedEraData,
  MarketPack,
  NewsDeck,
} from "./types";

/**
 * Family 11 of the tech-remedy walk — the Standing Guard
 * (Gregory's ruling, Dec 29, 2026). The Cybersecurity node's
 * benefit: from Era 8 the era's attempts arrive — a
 * fraudulent wire instruction, an intrusion at the
 * connection. With the guard standing, each attempt is
 * stopped and reported in the week's notices; without it, an
 * attempt that lands takes the firm's own cash and its
 * standing with its clients. Client money stands untouched
 * throughout (Decision 98), proven account by account in
 * both directions.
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
const era8 = data.eraSegments.find((s) => s.era === 8)!;
const era7 = data.eraSegments.find((s) => s.era === 7)!;

function foundFirm(firmName = "Standing Guard House"): GameState {
  return createNewGame(data, {
    firmName,
    tier: "Standard",
    broker: DEFAULT_BROKER_APPEARANCE,
    assistantId: "mabel",
  });
}

/** A save-shaped jump, exactly as a resumed save would land. */
function jumpTo(state: GameState, isoDate: string): GameState {
  const clone = JSON.parse(JSON.stringify(state)) as GameState;
  clone.currentDate = isoDate;
  clone.dateIndex = 0;
  return ensureFullGameBooks(data, clone);
}

/** The founded firm standing at Era 8's opening morning, with a full purse. */
function era8Facts(guardHeld: boolean): GameState {
  let state = jumpTo(foundFirm(), era8.firstDate);
  state = {
    ...state,
    cashCents: 5_000_000,
    lastSecurityAttemptDate: null,
    techTree: {
      holdings: guardHeld
        ? [
            { nodeId: "internet-connection", takenDate: era8.firstDate, seats: 1 },
            { nodeId: "cybersecurity", takenDate: era8.firstDate, seats: 1 },
          ]
        : [],
    },
  };
  return state;
}

function readWeek(state: GameState, toDate: string): SecurityGuardStep {
  return reconcileSecurityGuard(data, state, data.clientRoster, toDate, {
    applyConduct,
  });
}

function eraSaturdays(segment: { firstDate: string; lastDate: string }): string[] {
  return data.dates.filter(
    (d) => d >= segment.firstDate && d <= segment.lastDate
  );
}

/** The Era 8 weeks the dealing gives this firm: attempt weeks and landing weeks. */
function dealtWeeks() {
  const probe = era8Facts(false);
  const attempts: string[] = [];
  const landings: string[] = [];
  for (const saturday of eraSaturdays(era8)) {
    const step = readWeek(probe, saturday);
    if (step.attemptKind !== null) attempts.push(saturday);
    if (step.landed) landings.push(saturday);
  }
  return { attempts, landings };
}

describe("Stocks Dynasty Family 11 — the Standing Guard (Gregory's ruling, Dec 29, 2026)", () => {
  it("deals attempts inside Era 8, and some of them land on an unguarded firm", () => {
    const { attempts, landings } = dealtWeeks();
    expect(attempts.length).toBeGreaterThan(0);
    expect(landings.length).toBeGreaterThan(0);
    expect(landings.every((d) => attempts.includes(d))).toBe(true);
  });

  it("deals no attempt on any week before Era 8", () => {
    const probe = era8Facts(false);
    for (const saturday of eraSaturdays(era7)) {
      expect(readWeek(probe, saturday).attemptKind).toBeNull();
    }
    const era1Saturdays = data.dates.slice(0, 52);
    for (const saturday of era1Saturdays) {
      expect(readWeek(probe, saturday).attemptKind).toBeNull();
    }
  });

  it("with the guard standing, an attempt is stopped, reported, and moves nothing", () => {
    const { attempts } = dealtWeeks();
    const week = attempts[0]!;
    const before = era8Facts(true);
    const step = readWeek(before, week);
    expect(step.attemptKind).not.toBeNull();
    expect(step.stopped).toBe(true);
    expect(step.landed).toBe(false);
    expect(step.lossCents).toBe(0);
    expect(step.cashCents).toBe(before.cashCents);
    expect(step.firmEntries).toEqual([]);
    expect(step.clientBook).toBe(before.clientBook);
    expect(step.notices).toHaveLength(1);
    expect(step.notices[0]!.kind).toBe("event");
    expect(step.notices[0]!.text).toMatch(/^Stopped at the (Wire|Door) — /);
    expect(step.notices[0]!.text).toContain("no money");
  });

  it("without the guard, a landed attempt takes the firm's own cash and standing — and no client's money", () => {
    const { landings } = dealtWeeks();
    const week = landings[0]!;
    const before = era8Facts(false);
    const clientMoneyBefore = before.clientBook.keyClients.map((c) => ({
      id: c.id,
      cashCents: c.cashCents,
      holdings: JSON.stringify(c.holdings),
      closedDate: c.closedDate,
      standing: c.standing,
    }));
    const step = readWeek(before, week);
    expect(step.landed).toBe(true);
    expect(step.stopped).toBe(false);
    const figure =
      step.attemptKind === "wireInstruction"
        ? SECURITY_WIRE_LOSS_CENTS
        : SECURITY_INTRUSION_LOSS_CENTS;
    expect(step.lossCents).toBe(figure);
    expect(step.cashCents).toBe(before.cashCents - figure);
    // The firm's ledger carries the loss as its own event entry.
    expect(step.firmEntries).toHaveLength(1);
    expect(step.firmEntries[0]!.category).toBe("event");
    expect(step.firmEntries[0]!.cashDeltaCents).toBe(-figure);
    // The notice states the loss plainly, and that no client's
    // money was touched.
    expect(step.notices).toHaveLength(1);
    expect(step.notices[0]!.text).toContain("No client's money was touched");
    // Decision 98, proven account by account: every client's
    // cash and holdings stand exactly as they stood.
    for (const after of step.clientBook.keyClients) {
      const prior = clientMoneyBefore.find((c) => c.id === after.id)!;
      expect(after.cashCents).toBe(prior.cashCents);
      expect(JSON.stringify(after.holdings)).toBe(prior.holdings);
    }
    // The firm's standing is what fell: every open key client's
    // regard takes the conduct law's tempered neglect, with the
    // line standing in the account's history; a closed account
    // is not the firm's standing to lose and stands untouched.
    for (const after of step.clientBook.keyClients) {
      const prior = clientMoneyBefore.find((c) => c.id === after.id)!;
      if (prior.closedDate !== null) {
        expect(after.standing).toBe(prior.standing);
        continue;
      }
      const record = getRosterRecordById(data.clientRoster, after.id);
      const expected = applyConduct(
        prior.standing,
        "neglect",
        record?.patience ?? "measured"
      );
      expect(after.standing).toBe(expected);
      expect(
        after.history.some((h) => h.summary === SECURITY_STANDING_LINE)
      ).toBe(true);
    }
  });

  it("is deterministic, and idempotent by its morning", () => {
    const { landings } = dealtWeeks();
    const week = landings[0]!;
    const before = era8Facts(false);
    const first = readWeek(before, week);
    const second = readWeek(before, week);
    expect(second).toEqual(first);
    const alreadyRead: GameState = {
      ...before,
      lastSecurityAttemptDate: week,
    };
    const reread = readWeek(alreadyRead, week);
    expect(reread.attemptKind).toBeNull();
    expect(reread.landed).toBe(false);
    expect(reread.cashCents).toBe(before.cashCents);
    expect(reread.notices).toEqual([]);
  });

  it("seats the read-morning mark at the save door for a save written before the ruling", () => {
    const standing = era8Facts(false);
    const stripped = JSON.parse(JSON.stringify(standing)) as GameState;
    delete stripped.lastSecurityAttemptDate;
    const seated = ensureFullGameBooks(data, stripped);
    expect(seated.lastSecurityAttemptDate).toBeNull();
    const carrying: GameState = { ...standing, lastSecurityAttemptDate: "2010-05-01" };
    expect(
      ensureFullGameBooks(data, JSON.parse(JSON.stringify(carrying)))
        .lastSecurityAttemptDate
    ).toBe("2010-05-01");
  });

  it("stands in a played game: a guarded firm's stop reaches its week notices, and no security loss leaves its cash", () => {
    const { attempts } = dealtWeeks();
    const target = attempts[0]!;
    const saturdayBefore = data.dates[data.dates.indexOf(target) - 1]!;
    let state = jumpTo(foundFirm(), saturdayBefore);
    state = {
      ...state,
      cashCents: 5_000_000,
      lastSecurityAttemptDate: null,
      techTree: {
        holdings: [
          { nodeId: "internet-connection", takenDate: saturdayBefore, seats: 1 },
          { nodeId: "cybersecurity", takenDate: saturdayBefore, seats: 1 },
        ],
      },
    };
    state = advanceOneWeek(data, state).state;
    expect(state.currentDate).toBe(target);
    expect(state.lastSecurityAttemptDate).toBe(target);
    expect(
      state.weekNotices.some((notice) =>
        /^Stopped at the (Wire|Door) — /.test(notice.text)
      )
    ).toBe(true);
    expect(
      state.history.some((entry) => entry.id.startsWith("security-loss-"))
    ).toBe(false);
  });
});
