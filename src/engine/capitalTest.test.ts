import { readFileSync } from "node:fs";
import { resolve } from "node:path";
import { describe, expect, it } from "vitest";
import {
  DEFAULT_BROKER_APPEARANCE,
  advanceOneWeek,
  applyCarryOn,
  capitalBookOpenedOn,
  computeCapitalTest,
  createNewGame,
  electCapitalStandard,
  ensureFullGameBooks,
  evaluateBankruptcy,
  executeFirmTrade,
  indexCenturyData,
  isCapitalComputationMorning,
  wagePriorityCapCentsOn,
  wagePriorityWindowWeeksOn,
} from "./marketEngine";
import { brokerPayRuleOn, wagePriorityClaimCents } from "./staffing";
import type {
  CompanyDescriptionsFile,
  EraClientRosterFile,
  GameState,
  LoadedEraData,
  MarketPack,
  NewsDeck,
} from "./types";

/**
 * Decision 109 — The Capital Test (Gregory, Dec 13, 2026), built
 * entire: the second road to judgment, standing from January 1,
 * 1943 at Rule X-15C3-1's 2,000 percent, re-keyed to the uniform
 * net capital rule at September 1, 1975 — 1,500 percent, 800 in a
 * house's first twelve months, the $25,000 floor, and the elective
 * alternative standard — read at the annual computation, with no
 * grace watch and no cure window. Every figure asserted here is
 * constructed on the chained century's own state, and the mapping
 * the computation reads is the one stated at computeCapitalTest
 * under the decision's TUNING label.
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

function foundFirm(): GameState {
  return createNewGame(centuryData, {
    firmName: "Capital House",
    tier: "Classroom",
    broker: DEFAULT_BROKER_APPEARANCE,
    assistantId: "mabel",
  });
}

/** A save-shaped jump, as the era progression proofs make it. */
function jumpTo(state: GameState, isoDate: string): GameState {
  const clone = JSON.parse(JSON.stringify(state)) as GameState;
  clone.currentDate = isoDate;
  clone.dateIndex = 0;
  return ensureFullGameBooks(centuryData, clone);
}

/**
 * A state standing on a morning with its books set by hand: the
 * cash, and the owing legs the computation reads — the payroll
 * owing on the bankruptcy record, the rent owing in the fixture
 * book — with the election and the book's opening morning where a
 * proof keys on them.
 */
function readingState(
  isoDate: string,
  opts: {
    cashCents: number;
    salaryOwedCents?: number;
    shareOwedCents?: number;
    leaseOwedCents?: number;
    election?: "basic" | "alternative";
    bookOpenedOn?: string;
  }
): GameState {
  let s = jumpTo(foundFirm(), isoDate);
  s = {
    ...s,
    cashCents: opts.cashCents,
    bankruptcy: {
      ...s.bankruptcy,
      payrollOwedCents: opts.salaryOwedCents ?? 0,
      shareOwedCents: opts.shareOwedCents ?? 0,
      ...(opts.election
        ? { capitalStandardElection: opts.election }
        : {}),
    },
    fixtures: {
      ...s.fixtures,
      leaseOwedCents: opts.leaseOwedCents ?? 0,
    },
  };
  if (opts.bookOpenedOn) {
    s = {
      ...s,
      eraBaseline: { ...s.eraBaseline, openingDate: opts.bookOpenedOn },
    };
  }
  return s;
}

describe("Stocks Dynasty — Decision 109, The Capital Test", () => {
  const data = centuryData;

  it("reads its computation on the first standing Saturday of each year from 1943, and on no other morning", () => {
    expect(isCapitalComputationMorning("1943-01-02")).toBe(true);
    expect(isCapitalComputationMorning("1975-01-04")).toBe(true);
    expect(isCapitalComputationMorning("1976-01-03")).toBe(true);
    // The January of 1942 stands shaped the same and reads
    // nothing: the test is not yet the law.
    expect(isCapitalComputationMorning("1942-01-03")).toBe(false);
    // The second Saturday of a January, and every later morning
    // of the year, are not computations.
    expect(isCapitalComputationMorning("1943-01-09")).toBe(false);
    expect(isCapitalComputationMorning("1943-07-03")).toBe(false);
    expect(isCapitalComputationMorning("1975-09-06")).toBe(false);
  });

  it("judges a house over the 2,000 percent line at the 1943 computation at once, with no watch and no cure (Decision 109)", () => {
    // Cash of $1,000 against a payroll owing of $30,000: the
    // indebtedness stands at $30,000 and the net capital at
    // −$29,000 — beyond the ceiling on any reading. The payment
    // test, read first on this same morning, could only open its
    // grace watch; the judgment that stands is the capital
    // test's, and it fell at the computation itself.
    const s = readingState("1943-01-02", {
      cashCents: 100_000,
      salaryOwedCents: 3_000_000,
    });
    const computation = computeCapitalTest(data, s);
    expect(computation).not.toBeNull();
    expect(computation?.indebtednessCents).toBe(3_000_000);
    expect(computation?.netCapitalCents).toBe(-2_900_000);
    expect(computation?.ceilingPercent).toBe(2000);
    expect(computation?.floorCents).toBeNull();
    expect(computation?.fails).toBe(true);
    expect(computation?.failedLeg).toBe("ceiling");

    const evaluation = evaluateBankruptcy(data, s);
    expect(evaluation.judgmentLanded).toBe(true);
    const judgment = evaluation.bankruptcy.pendingJudgment;
    expect(judgment).not.toBeNull();
    expect(judgment?.capitalTest).toBe(true);
    expect(judgment?.judgedOn).toBe("1943-01-02");
    expect(judgment?.salaryOwedCents).toBe(3_000_000);
    // No watch stands behind the judgment: the road has none.
    expect(evaluation.bankruptcy.owingWatchSince).toBeNull();
    expect(evaluation.bankruptcy.judgmentsTaken).toBe(1);
  });

  it("leaves a house under the line standing at the same computation", () => {
    // Cash of $180,000, a payroll owing of $2,000 and rent owing
    // of $3,000: indebtedness $5,000 against net capital of
    // $175,000 — under three percent of it.
    const s = readingState("1943-01-02", {
      cashCents: 18_000_000,
      salaryOwedCents: 200_000,
      leaseOwedCents: 300_000,
    });
    const computation = computeCapitalTest(data, s);
    expect(computation?.indebtednessCents).toBe(500_000);
    expect(computation?.netCapitalCents).toBe(17_500_000);
    expect(computation?.fails).toBe(false);
    const evaluation = evaluateBankruptcy(data, s);
    expect(evaluation.judgmentLanded).toBe(false);
    expect(evaluation.bankruptcy.pendingJudgment).toBeNull();
  });

  it("reads nothing before 1943: a failing book at a 1942 computation-shaped morning meets only the payment test's watch", () => {
    const s = readingState("1942-01-03", {
      cashCents: 100_000,
      salaryOwedCents: 3_000_000,
    });
    expect(computeCapitalTest(data, s)).toBeNull();
    const evaluation = evaluateBankruptcy(data, s);
    expect(evaluation.judgmentLanded).toBe(false);
    expect(evaluation.bankruptcy.pendingJudgment).toBeNull();
    // The standing road untouched: the grace watch opened, as it
    // always has on a first unpayable settlement.
    expect(evaluation.bankruptcy.owingWatchSince).toBe("1942-01-03");

    // And no computation stands mid-year, in the test's own era.
    const midYear = readingState("1943-07-03", {
      cashCents: 100_000,
      salaryOwedCents: 3_000_000,
    });
    expect(computeCapitalTest(data, midYear)).toBeNull();
    expect(
      evaluateBankruptcy(data, midYear).bankruptcy.pendingJudgment
    ).toBeNull();
  });

  it("re-keys at September 1, 1975: the house that stands at 1,700 percent in 1975 falls at the 1976 computation under 1,500", () => {
    // Indebtedness of $170,000 — $20,000 of payroll and $150,000
    // of rent — against net capital of $10,000: 1,700 percent,
    // inside the old ceiling and beyond the new.
    const figures = {
      cashCents: 18_000_000,
      salaryOwedCents: 2_000_000,
      leaseOwedCents: 15_000_000,
    };
    const before = computeCapitalTest(
      data,
      readingState("1975-01-04", figures)
    );
    expect(before?.ceilingPercent).toBe(2000);
    expect(before?.netCapitalCents).toBe(1_000_000);
    expect(before?.fails).toBe(false);

    const after = readingState("1976-01-03", figures);
    const computation = computeCapitalTest(data, after);
    expect(computation?.ceilingPercent).toBe(1500);
    expect(computation?.floorCents).toBe(2_500_000);
    expect(computation?.fails).toBe(true);
    expect(computation?.failedLeg).toBe("ceiling");
    const judgment = evaluateBankruptcy(data, after).bankruptcy
      .pendingJudgment;
    expect(judgment?.capitalTest).toBe(true);
    expect(judgment?.judgedOn).toBe("1976-01-03");
  });

  it("reads the 800 percent ceiling on a house in its first twelve months of business, and the standing ceiling on an older house at the same figures", () => {
    // Indebtedness of $1,000,000 against net capital of
    // $100,000: 1,000 percent — beyond a first-year house's 800,
    // inside an established house's 1,500, with the net capital
    // clear of the floor so the ceiling is the only leg in play.
    const figures = {
      cashCents: 110_000_000,
      salaryOwedCents: 10_000_000,
      leaseOwedCents: 90_000_000,
    };
    const young = readingState("1976-01-03", {
      ...figures,
      bookOpenedOn: "1975-06-07",
    });
    expect(capitalBookOpenedOn(young)).toBe("1975-06-07");
    const youngComputation = computeCapitalTest(data, young);
    expect(youngComputation?.ceilingPercent).toBe(800);
    expect(youngComputation?.fails).toBe(true);
    expect(youngComputation?.failedLeg).toBe("ceiling");

    const established = readingState("1976-01-03", {
      ...figures,
      bookOpenedOn: "1970-06-06",
    });
    const establishedComputation = computeCapitalTest(
      data,
      established
    );
    expect(establishedComputation?.ceilingPercent).toBe(1500);
    expect(establishedComputation?.fails).toBe(false);
  });

  it("judges a house under the $25,000 floor on the floor alone, though its ratio stands at five percent", () => {
    // Net capital of $20,000 against indebtedness of $1,000.
    const figures = { cashCents: 2_100_000, salaryOwedCents: 100_000 };
    const after = computeCapitalTest(
      data,
      readingState("1976-01-03", figures)
    );
    expect(after?.netCapitalCents).toBe(2_000_000);
    expect(after?.fails).toBe(true);
    expect(after?.failedLeg).toBe("floor");

    // Before the uniform rule's morning the era's law carries no
    // floor, and the same book stands.
    const before = computeCapitalTest(
      data,
      readingState("1975-01-04", figures)
    );
    expect(before?.floorCents).toBeNull();
    expect(before?.fails).toBe(false);
  });

  it("reads the elective alternative standard in the ratio's place: its $100,000 floor stands alone on a ledger with no debit items, and its percentage keys from 4 to 2 at May 1, 1982", () => {
    // Net capital of $50,000: beyond the basic standard's floor
    // and far inside its ratio, and below the alternative
    // standard's own $100,000 requirement — an elected house is
    // judged on its election.
    const elected = readingState("1976-01-03", {
      cashCents: 5_100_000,
      salaryOwedCents: 100_000,
      election: "alternative",
    });
    const computation = computeCapitalTest(data, elected);
    expect(computation?.standard).toBe("alternative");
    expect(computation?.ceilingPercent).toBeNull();
    expect(computation?.alternativePercent).toBe(4);
    // The ledger carries no client margin debit balances: the
    // percentage leg reads zero, and the dollar floor stands
    // alone — the named gap, proven as it stands.
    expect(computation?.debitItemsCents).toBe(0);
    expect(computation?.alternativeRequiredCents).toBe(10_000_000);
    expect(computation?.fails).toBe(true);
    expect(computation?.failedLeg).toBe("alternative");

    // The percentage keys to 2 at May 1, 1982; on a zero leg the
    // requirement stands where it stood.
    const later = { ...elected, currentDate: "1983-01-01" };
    const laterComputation = computeCapitalTest(data, later);
    expect(laterComputation?.alternativePercent).toBe(2);
    expect(laterComputation?.alternativeRequiredCents).toBe(10_000_000);

    // At figures the basic standard judges on its ceiling —
    // indebtedness of $2,000,000 against net capital of
    // $120,000 — the elected house stands: the election replaces
    // the ratio entire.
    const figures = {
      cashCents: 212_000_000,
      salaryOwedCents: 50_000_000,
      leaseOwedCents: 150_000_000,
    };
    const basic = computeCapitalTest(
      data,
      readingState("1976-01-03", figures)
    );
    expect(basic?.fails).toBe(true);
    expect(basic?.failedLeg).toBe("ceiling");
    const alternative = computeCapitalTest(
      data,
      readingState("1976-01-03", { ...figures, election: "alternative" })
    );
    expect(alternative?.netCapitalCents).toBe(12_000_000);
    expect(alternative?.fails).toBe(false);
  });

  it("settles a capital judgment on the standing roads: Carry On raises the book, pays the wage priority first, and moves no client money (Decisions 98, 104, 105)", () => {
    // A house standing in December 1942 with its own shares on
    // the book, $500 of cash, $400 of salary owing on the head
    // broker's own line, and $30,000 of rent owing in the fixture
    // book: at the 1943 computation its net capital stands far
    // below nothing against its indebtedness.
    let s = jumpTo(foundFirm(), "1942-12-26");
    const bought = executeFirmTrade(
      data,
      s,
      "apex-lakes-railway",
      "buy",
      200
    );
    expect(bought.ok).toBe(true);
    s = bought.state;
    const headId = s.staffing.brokers[0]!.id;
    s = {
      ...s,
      currentDate: "1943-01-02",
      cashCents: 50_000,
      staffing: {
        brokers: s.staffing.brokers.map((b) =>
          b.id === headId ? { ...b, salaryOwedCents: 40_000 } : b
        ),
      },
      bankruptcy: {
        ...s.bankruptcy,
        payrollOwedCents: 40_000,
        shareOwedCents: 0,
      },
      fixtures: { ...s.fixtures, leaseOwedCents: 3_000_000 },
    };
    const evaluation = evaluateBankruptcy(data, s);
    const judgment = evaluation.bankruptcy.pendingJudgment;
    expect(judgment?.capitalTest).toBe(true);
    expect(judgment?.closesFirm).toBe(false);
    expect(judgment?.wageClaims?.[0]?.salaryOwedCents).toBe(40_000);
    const judged = { ...s, bankruptcy: evaluation.bankruptcy };

    // The wall, snapshotted before the road is taken: every
    // client purse and holding, exactly as it stands.
    const pursesBefore = JSON.stringify(
      judged.clientBook.keyClients.map((kc) => [
        kc.id,
        kc.cashCents,
        kc.holdings,
      ])
    );

    const res = applyCarryOn(data, judged);
    expect(res.ok).toBe(true);
    const after = res.state;
    expect(after.bankruptcy.pendingJudgment).toBeNull();
    expect(after.bankruptcy.events.length).toBe(1);
    expect(after.bankruptcy.events[0]?.road).toBe("carryOn");
    expect(after.bankruptcy.events[0]?.judgment.capitalTest).toBe(true);
    expect(after.bankruptcy.payrollOwedCents).toBe(0);
    // The book was raised entire: no holding stands.
    expect(
      Object.values(after.holdings).every((h) => h.shares <= 0)
    ).toBe(true);
    // The cash the road leaves is the judgment morning's cash and
    // the holdings' sacrifice proceeds, less the wage priority —
    // the frozen claim read through the era's cap and window, in
    // the engine's own figures.
    const claim = judgment!.wageClaims![0]!;
    const priorityPaid = wagePriorityClaimCents(
      claim,
      wagePriorityCapCentsOn("1943-01-02"),
      wagePriorityWindowWeeksOn("1943-01-02"),
      brokerPayRuleOn("1943-01-02").weeklySalaryCents
    );
    expect(priorityPaid).toBeGreaterThan(0);
    expect(after.cashCents).toBe(
      judgment!.cashCents + judgment!.holdingsValueCents - priorityPaid
    );
    // No client money moved.
    expect(
      JSON.stringify(
        after.clientBook.keyClients.map((kc) => [
          kc.id,
          kc.cashCents,
          kc.holdings,
        ])
      )
    ).toBe(pursesBefore);
  });

  it("announces the rule in the autumn of 1942 and lands its judgment in the weekly step itself at the 1943 computation", () => {
    // The announcement: the step onto September 5, 1942 carries
    // it in the week's notices and in the ledger; the step before
    // it does not.
    const before = advanceOneWeek(data, jumpTo(foundFirm(), "1942-08-22"));
    expect(
      before.state.weekNotices.some((n) =>
        n.text.includes("capital rule for brokerage houses")
      )
    ).toBe(false);
    const announced = advanceOneWeek(
      data,
      jumpTo(foundFirm(), "1942-08-29")
    );
    expect(announced.state.currentDate).toBe("1942-09-05");
    expect(
      announced.state.weekNotices.some((n) =>
        n.text.includes("capital rule for brokerage houses")
      )
    ).toBe(true);
    expect(
      announced.state.history.some(
        (e) => e.id === "capital-test-announcement-1942-09-05"
      )
    ).toBe(true);

    // The step: a house with no cash and nothing on its book
    // crosses into 1943 — the payroll of the morning accrues
    // owing, the payment test opens its watch, and the capital
    // computation, read on the same morning, judges at once.
    let broke = jumpTo(foundFirm(), "1942-12-26");
    broke = { ...broke, cashCents: 0 };
    const stepped = advanceOneWeek(data, broke);
    expect(stepped.state.currentDate).toBe("1943-01-02");
    const judgment = stepped.state.bankruptcy.pendingJudgment;
    expect(judgment).not.toBeNull();
    expect(judgment?.capitalTest).toBe(true);
    expect(
      stepped.state.history.some((e) =>
        e.summary.includes("judgment falls on the capital test")
      )
    ).toBe(true);

    // The same crossing a year earlier lands nothing: the watch
    // opens and the house trades on.
    let brokeEarlier = jumpTo(foundFirm(), "1941-12-27");
    brokeEarlier = { ...brokeEarlier, cashCents: 0 };
    const steppedEarlier = advanceOneWeek(data, brokeEarlier);
    expect(steppedEarlier.state.currentDate).toBe("1942-01-03");
    expect(steppedEarlier.state.bankruptcy.pendingJudgment).toBeNull();
    expect(steppedEarlier.state.bankruptcy.owingWatchSince).toBe(
      "1942-01-03"
    );
  });

  it("reads the house's election as the Ledger seats it: elect alternative and the computation judges on it; elect back and the basic standard returns (Gregory's ruling, Dec 28, 2026)", () => {
    // A house in the uniform rule's years with net capital of
    // $60,000 and nothing owing: the basic standard passes it
    // (over the $25,000 floor, no indebtedness against the
    // ceiling); the alternative standard fails it (under its
    // $100,000 floor). The election alone decides the reading.
    const morning = "1976-01-03";
    const basic = readingState(morning, { cashCents: 6_000_000 });
    expect(computeCapitalTest(data, basic)?.standard).toBe("basic");
    expect(computeCapitalTest(data, basic)?.fails).toBe(false);

    // Before the uniform rule's morning the election cannot
    // be taken: the call returns the state untouched.
    const early = readingState("1975-08-30", { cashCents: 6_000_000 });
    expect(electCapitalStandard(early, "alternative")).toBe(early);

    // The Ledger's act, in the engine's form: the field lands
    // on the bankruptcy record, and the next computation
    // judges the house on the alternative standard — and the
    // judgment itself falls on that reading.
    const elected = electCapitalStandard(basic, "alternative");
    expect(elected.bankruptcy.capitalStandardElection).toBe(
      "alternative"
    );
    const computation = computeCapitalTest(data, elected);
    expect(computation?.standard).toBe("alternative");
    expect(computation?.fails).toBe(true);
    expect(computation?.failedLeg).toBe("alternative");
    const judged = evaluateBankruptcy(data, elected);
    expect(judged.judgmentLanded).toBe(true);
    expect(judged.capitalComputation?.standard).toBe("alternative");
    expect(
      judged.bankruptcy.pendingJudgment?.capitalTest
    ).toBe(true);

    // Elect back, and the basic standard returns entire: the
    // same house passes its computation again.
    const back = electCapitalStandard(elected, "basic");
    expect(back.bankruptcy.capitalStandardElection).toBe("basic");
    expect(computeCapitalTest(data, back)?.standard).toBe("basic");
    expect(computeCapitalTest(data, back)?.fails).toBe(false);
  });
});
