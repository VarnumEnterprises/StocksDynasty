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
import { getPendingVentureElection } from "./offeringsAndVentures";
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
 * Peru's Election (Decision 113, Gregory, Dec 13, 2026). The
 * Republic of Peru's adjustment offer becomes effective January
 * 19, 1953: a firm holding the defaulted external bonds is
 * offered new three percent bonds par-for-par, some ten percent
 * of two decades of arrears in scrip and the balance cancelled —
 * and the player takes the offer or holds out on the old claim.
 * Every figure asserted here is read from the settled register
 * record itself (era1-ventures.json, republic-of-peru): the
 * stage's holdout mark of $340, the taken branch's mark of
 * $4,500, and the two statements the record carries.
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
const electionStage = peruRecord.stages.find((s) => s.date === "1953-01-19")!;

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

/**
 * A firm that took Peru's circular in September 1927, paid its
 * closing that October, and stands on the morning of Saturday,
 * January 17, 1953 — the last Saturday before the offer's date —
 * with every interim mark landed and the claim at $340.
 */
function reachOfferEve(): GameState {
  let state = foundFirm();
  while (state.currentDate < "1927-09-12") {
    state = advanceOneWeek(data, state).state;
  }
  const accept = decideVentureCircular(data, state, "republic-of-peru", true);
  expect(accept.ok).toBe(true);
  state = accept.state;

  // Week by week past the closing call of October 10, 1927:
  // the $7,500 commitment paid, the $150 fees at closing in.
  while (state.currentDate < "1927-10-15") {
    state = advanceOneWeek(data, state).state;
  }
  const closed = peruHolding(state);
  expect(closed.closed).toBe(true);
  expect(closed.paidCents).toBe(750000);
  expect(closed.feesCollectedCents).toBe(15000);

  // The resumed-save road to Era 3 (the Step 4 suite's shape):
  // the jump seats the morning, and the first weekly steps land
  // the crossed interim marks of 1930–1952 in the reconcile.
  state = jumpTo(state, "1952-12-27");
  while (state.currentDate < "1953-01-17") {
    state = advanceOneWeek(data, state).state;
  }
  const eve = peruHolding(state);
  expect(eve.standingValueCents).toBe(34000);
  expect(eve.pendingElectionStageId).toBeUndefined();
  expect(eve.landedStageIds).not.toContain(electionStage.id);
  return state;
}

describe("Peru's election (Decision 113)", () => {
  it("stands in the record entire: the offer's terms, the taken mark, and the holdout statement", () => {
    expect(electionStage.amountCents).toBe(34000);
    expect(electionStage.election?.takenValueCents).toBe(450000);
    expect(electionStage.election?.offerCopy).toContain(
      "new bonds bearing three percent from January 1, 1953, in exchange on a par-for-par basis"
    );
    expect(electionStage.election?.offerCopy).toContain(
      "some ten percent is to be paid in non-interest-bearing scrip certificates"
    );
    expect(electionStage.election?.offerCopy).toContain(
      "the balance of the arrears is cancelled"
    );
    expect(electionStage.note).toContain("The firm holds out.");
  });

  it("(a) raises the election at the meeting Saturday and leaves the position unsettled across further weeks until answered", () => {
    let state = reachOfferEve();

    // The step to Saturday, January 24, 1953 — the meeting
    // Saturday of the offer's Monday date — crosses the stage:
    // the election stands, the stage has NOT landed, and the
    // week's notices present it.
    state = advanceOneWeek(data, state).state;
    expect(state.currentDate).toBe("1953-01-24");
    const raised = peruHolding(state);
    expect(raised.pendingElectionStageId).toBe(electionStage.id);
    expect(raised.landedStageIds).not.toContain(electionStage.id);
    expect(raised.standingValueCents).toBe(34000);
    expect(raised.settled).toBe(false);
    expect(
      state.weekNotices.some((n) =>
        n.text.startsWith("Venture Election — Republic of Peru:")
      )
    ).toBe(true);
    expect(getPendingVentureElection(peruRecord, raised)?.stage.id).toBe(
      electionStage.id
    );

    // Four further weeks settle nothing: the election stands,
    // the mark stands, and the week's notices name it standing.
    while (state.currentDate < "1953-02-21") {
      state = advanceOneWeek(data, state).state;
    }
    const waiting = peruHolding(state);
    expect(waiting.pendingElectionStageId).toBe(electionStage.id);
    expect(waiting.landedStageIds).not.toContain(electionStage.id);
    expect(waiting.standingValueCents).toBe(34000);
    expect(waiting.settled).toBe(false);
    expect(
      state.weekNotices.some((n) =>
        n.text.startsWith("Venture Election Standing — Republic of Peru:")
      )
    ).toBe(true);
  });

  it("(b) taking the offer converts the holding on the record's terms: par for par at the taken mark, no cash booked", () => {
    let state = reachOfferEve();
    state = advanceOneWeek(data, state).state; // the election stands
    const cashBefore = state.cashCents;

    const res = decideVentureElection(data, state, "republic-of-peru", true);
    expect(res.ok).toBe(true);
    const taken = peruHolding(res.state);
    expect(taken.pendingElectionStageId).toBeUndefined();
    expect(taken.landedStageIds).toContain(electionStage.id);
    // The record's taken mark — the desk's mark for the exchange
    // of the old bonds for the new three percent bonds, par for
    // par — and the holding stands open on the new bonds' terms,
    // not settled: no cash moved on the answer.
    expect(taken.standingValueCents).toBe(450000);
    expect(taken.settled).toBe(false);
    expect(res.state.cashCents).toBe(cashBefore);
    // The Ledger carries the record's taken statement entire.
    expect(res.state.history[0]?.summary).toBe(
      electionStage.election!.takenNote
    );
    expect(res.state.history[0]?.cashDeltaCents).toBe(0);
    // Its stages have all landed while the holding stands open:
    // carried forward under Ruling R-3's own rule, at the mark.
    expect(taken.carriedForward).toBe(true);

    // The answer cannot be given twice.
    const again = decideVentureElection(
      data,
      res.state,
      "republic-of-peru",
      false
    );
    expect(again.ok).toBe(false);
  });

  it("(c) holding out lands the stage as written: the old claim stands at its mark, in default, on the record's own statement", () => {
    let state = reachOfferEve();
    state = advanceOneWeek(data, state).state; // the election stands
    const cashBefore = state.cashCents;

    const res = decideVentureElection(data, state, "republic-of-peru", false);
    expect(res.ok).toBe(true);
    const held = peruHolding(res.state);
    expect(held.pendingElectionStageId).toBeUndefined();
    expect(held.landedStageIds).toContain(electionStage.id);
    // The holdout road, entire as the record carries it: the old
    // bonds kept unexchanged, no service resuming under the
    // plan, the claim standing at its $340 mark in default. The
    // record carries no later stage and no recovery beyond it.
    expect(held.standingValueCents).toBe(34000);
    expect(held.settled).toBe(false);
    expect(res.state.cashCents).toBe(cashBefore);
    expect(res.state.history[0]?.summary).toBe(electionStage.note);
    expect(held.carriedForward).toBe(true);

    // And it stands there: a further month of weeks moves
    // nothing on the claim and books no recovery.
    let later = res.state;
    while (later.currentDate < "1953-03-21") {
      later = advanceOneWeek(data, later).state;
    }
    const standing = peruHolding(later);
    expect(standing.standingValueCents).toBe(34000);
    expect(standing.settledOutcomeCents).toBe(0);
    expect(standing.settled).toBe(false);
  });

  it("(d) a firm not holding the obligation sees no election and no change", () => {
    let state = foundFirm();
    state = jumpTo(state, "1952-12-27");
    while (state.currentDate < "1953-02-21") {
      state = advanceOneWeek(data, state).state;
      expect(
        state.weekNotices.some((n) => n.text.includes("Venture Election"))
      ).toBe(false);
    }
    expect(state.ventureBook.holdings).toHaveLength(0);
    const res = decideVentureElection(data, state, "republic-of-peru", true);
    expect(res.ok).toBe(false);
    expect(res.state).toBe(state);
  });

  it("(e) a save written before the election machinery passes the save door byte for byte", () => {
    // The pre-machinery shape: a Peru holding standing in the
    // book with no pending-election field anywhere on it.
    const founded = foundFirm();
    const oldHolding: VentureHoldingRecord = {
      ventureID: "republic-of-peru",
      pledgedDate: "1927-09-17",
      closed: true,
      committedCents: 750000,
      paidCents: 750000,
      owingCents: 0,
      landedStageIds: ["republic-of-peru-s1"],
      feesCollectedCents: 15000,
      settledOutcomeCents: 0,
      standingValueCents: 750000,
      settled: false,
      carriedForward: false,
      record: peruRecord,
    };
    const oldSave = JSON.parse(
      JSON.stringify({
        ...founded,
        ventureBook: {
          ...founded.ventureBook,
          holdings: [oldHolding],
        },
      })
    ) as GameState;
    expect(
      JSON.stringify(oldSave.ventureBook.holdings[0])
    ).not.toContain("pendingElectionStageId");

    // The door seats nothing for the election — there is
    // nothing to reconstruct: a crossed election stage in such
    // a save already landed on its holdout branch and stands as
    // it landed, and an uncrossed one raises its election when
    // the reconcile reaches it. Byte for byte, no field added.
    const seated = ensureFullGameBooks(data, oldSave);
    expect(JSON.stringify(seated)).toBe(JSON.stringify(oldSave));

    // A founded save of the standing shape passes untouched
    // as well.
    const seatedFounded = ensureFullGameBooks(data, founded);
    expect(JSON.stringify(seatedFounded)).toBe(JSON.stringify(founded));
  });

  it("(f) a standing that carries no terms seats them at the reconcile, and a later revision of the register cannot strand its election (bug sweep, Dec 28, 2026)", () => {
    // The probe of the sweep's third suspicion. A holding
    // pledged through the desk carries its record from the
    // pledge, so the exposed shape is a standing that carries
    // none — a save written before the terms-seating. Strip the
    // record from the offer-eve standing, and let the reconcile
    // raise the election on it.
    const eve = reachOfferEve();
    const recordless: GameState = {
      ...eve,
      ventureBook: {
        ...eve.ventureBook,
        holdings: eve.ventureBook.holdings.map((h) => {
          if (h.ventureID !== "republic-of-peru") return h;
          const copy = { ...h };
          delete copy.record;
          return copy;
        }),
      },
    };
    expect(peruHolding(recordless).record).toBeUndefined();
    const raisedState = advanceOneWeek(data, recordless).state;
    const raised = peruHolding(raisedState);
    expect(raised.pendingElectionStageId).toBe(electionStage.id);
    // The reconcile seated the terms the election was raised
    // under into the holding itself.
    expect(raised.record?.id).toBe("republic-of-peru");
    expect(
      raised.record?.stages.find((s) => s.id === electionStage.id)?.election
    ).toBeDefined();

    // A later revision of the register reorders the record's
    // stages, and normalization regenerates the stage ids by
    // position: in the revised record the pending id names a
    // different, election-less stage. The election answers all
    // the same, on the terms the holding carries.
    const revisedRecord = {
      ...peruRecord,
      stages: [...peruRecord.stages]
        .reverse()
        .map((s, i) => ({ ...s, id: `${peruRecord.id}-s${i + 1}` })),
    };
    const revisedData: LoadedEraData = {
      ...data,
      ventureCatalog: data.ventureCatalog.map((v) =>
        v.id === "republic-of-peru" ? revisedRecord : v
      ),
    };
    const answered = decideVentureElection(
      revisedData,
      raisedState,
      "republic-of-peru",
      true
    );
    expect(answered.ok).toBe(true);
    expect(peruHolding(answered.state).standingValueCents).toBe(450000);
    expect(peruHolding(answered.state).pendingElectionStageId).toBeUndefined();
  });
});
