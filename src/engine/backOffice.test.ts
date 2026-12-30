import { readFileSync } from "node:fs";
import { resolve } from "node:path";
import { describe, expect, it } from "vitest";
import {
  EXAMINATION_FINE_CENTS,
  createEmptyBackOfficeState,
  examinationYearsFor,
  isPaperworkCrisisDate,
  isStrainedSettlementWeek,
  lastExaminationYearBefore,
  processingCapacityHeld,
  reconcileBacklogWeek,
  reconcileExaminationWeek,
  seatBackOfficeAtDoor,
} from "./backOffice";
import {
  DEFAULT_BROKER_APPEARANCE,
  advanceOneWeek,
  createNewGame,
  ensureFullGameBooks,
} from "./marketEngine";
import { firmSeedFor } from "./staffing";
import type {
  CompanyDescriptionsFile,
  EraClientRosterFile,
  GameState,
  LoadedEraData,
  MarketPack,
  NewsDeck,
} from "./types";
import { indexCenturyData } from "./marketEngine";

/**
 * Tech Remedy Family 10 — the Back Office (Gregory's rulings,
 * Dec 29, 2026). Processing capacity, one shape in three
 * forms: settlements are work with a volume, the paperwork
 * crisis of 1968–70 arrives in play, and a house meets it
 * with the back office it holds — its own computer, the
 * bureau's service, or the cloud — and suffers it without:
 * the week's firm settlements stand over in the backlog,
 * struck on the book and stated plainly, landing the first
 * week the office can clear them. And the records
 * examinations read the archive: clean with WORM held,
 * findings and a fine without. Every figure asserted stands
 * in the rulings or in the game's own record (the Apex Lakes
 * Railway dividend of March 8, 1969 — 60 cents a share on the
 * trial pack's own action record).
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

function foundFirm(firmName = "Back Office House"): GameState {
  return createNewGame(centuryData, {
    firmName,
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

function withTechHolding(state: GameState, nodeId: string): GameState {
  return {
    ...state,
    techTree: {
      holdings: [
        ...state.techTree.holdings,
        { nodeId, takenDate: state.currentDate, seats: 1 },
      ],
    },
  };
}

/** A firm standing the Saturday before the Apex dividend of March 8, 1969, holding 100 shares. */
function crisisFirm(withCapacity: boolean): GameState {
  let s = jumpTo(foundFirm(), "1969-03-01");
  s = {
    ...s,
    cashCents: 500_000,
    holdings: {
      "apex-lakes-railway": { shares: 100, totalCostBasisCents: 500_000 },
    },
  };
  if (withCapacity) s = withTechHolding(s, "firm-computer");
  return s;
}

describe("the strained weeks stand on the record's own calendar", () => {
  it("reads the paperwork crisis of 1968–70 and nothing beside it in those years", () => {
    expect(isPaperworkCrisisDate("1968-01-01")).toBe(true);
    expect(isPaperworkCrisisDate("1969-06-14")).toBe(true);
    expect(isPaperworkCrisisDate("1970-12-31")).toBe(true);
    expect(isPaperworkCrisisDate("1967-12-30")).toBe(false);
    expect(isPaperworkCrisisDate("1971-01-02")).toBe(false);
  });

  it("reads the record's panic windows as strained, and ordinary weeks as clear", () => {
    expect(isStrainedSettlementWeek("1929-11-02")).toBe(true);
    expect(isStrainedSettlementWeek("1987-10-24")).toBe(true);
    expect(isStrainedSettlementWeek("2008-10-11")).toBe(true);
    expect(isStrainedSettlementWeek("2020-03-14")).toBe(true);
    expect(isStrainedSettlementWeek("1995-06-03")).toBe(false);
    expect(isStrainedSettlementWeek("1969-03-08")).toBe(true);
    expect(isStrainedSettlementWeek("1963-03-09")).toBe(false);
  });
});

describe("processing capacity — one shape, three forms", () => {
  it("reads each form from the tree book as it stands", () => {
    const bare = foundFirm();
    expect(processingCapacityHeld(bare)).toBe(false);
    expect(processingCapacityHeld(withTechHolding(bare, "firm-computer"))).toBe(
      true
    );
    expect(
      processingCapacityHeld(withTechHolding(bare, "back-office-processing"))
    ).toBe(true);
    expect(processingCapacityHeld(withTechHolding(bare, "cloud"))).toBe(true);
    expect(
      processingCapacityHeld(withTechHolding(bare, "worm-email-archive"))
    ).toBe(false);
  });

  it("clears a strained week on the bureau's service in its era and on the cloud in its", () => {
    const base = foundFirm();
    const week = {
      weekCashDeltaCents: 12_345,
      weekDividendsCents: 12_345,
      weekRealizedCents: 0,
    };
    const service = reconcileBacklogWeek({
      book: createEmptyBackOfficeState(),
      state: withTechHolding(base, "back-office-processing"),
      toDate: "2008-10-11",
      ...week,
    });
    expect(service.deferred).toBe(false);
    expect(service.cashAdjustmentCents).toBe(0);
    const cloud = reconcileBacklogWeek({
      book: createEmptyBackOfficeState(),
      state: withTechHolding(base, "cloud"),
      toDate: "2020-03-14",
      ...week,
    });
    expect(cloud.deferred).toBe(false);
    expect(cloud.cashAdjustmentCents).toBe(0);
    const bare = reconcileBacklogWeek({
      book: createEmptyBackOfficeState(),
      state: base,
      toDate: "2020-03-14",
      ...week,
    });
    expect(bare.deferred).toBe(true);
    expect(bare.cashAdjustmentCents).toBe(-12_345);
    expect(bare.book.pendingSettlementCents).toBe(12_345);
  });
});

describe("the backlog in the weekly step", () => {
  it("stands the crisis week's firm settlements over without capacity, stated plainly", () => {
    const before = crisisFirm(false);
    const dividendsBefore = before.cumulativeDividendsCents;
    const stepped = advanceOneWeek(centuryData, before).state;
    expect(stepped.currentDate).toBe("1969-03-08");
    // The Apex dividend — 100 shares at 60 cents — is struck
    // on the book and stands over entire: the counter has not
    // read it and the cash has not landed it.
    expect(stepped.backOffice?.pendingSettlementCents).toBe(6000);
    expect(stepped.backOffice?.pendingDividendsCents).toBe(6000);
    expect(stepped.backOffice?.backlogWeeks).toBe(1);
    expect(stepped.cumulativeDividendsCents).toBe(dividendsBefore);
    expect(
      stepped.history.some((e) => e.id === "backlog-1969-03-08")
    ).toBe(true);
    expect(
      stepped.weekNotices.some((n) => n.text.includes("paperwork crisis"))
    ).toBe(true);
    // The dividend's own notice does not run as landed money.
    expect(
      stepped.weekNotices.some((n) => n.kind === "dividend")
    ).toBe(false);
  });

  it("lands the standing-over settlements the week capacity is held", () => {
    const before = crisisFirm(false);
    const stepped = advanceOneWeek(centuryData, before).state;
    const dividendsBefore = stepped.cumulativeDividendsCents;
    const withMachine = withTechHolding(stepped, "firm-computer");
    const landed = advanceOneWeek(centuryData, withMachine).state;
    expect(landed.currentDate).toBe("1969-03-15");
    expect(landed.backOffice?.pendingSettlementCents).toBe(0);
    expect(landed.cumulativeDividendsCents).toBe(dividendsBefore + 6000);
    expect(
      landed.history.some((e) => e.id === "backlog-release-1969-03-15")
    ).toBe(true);
  });

  it("settles the same week entire with the firm's own computer held", () => {
    const before = crisisFirm(true);
    const dividendsBefore = before.cumulativeDividendsCents;
    const stepped = advanceOneWeek(centuryData, before).state;
    expect(stepped.currentDate).toBe("1969-03-08");
    expect(stepped.backOffice?.pendingSettlementCents).toBe(0);
    expect(stepped.cumulativeDividendsCents).toBe(dividendsBefore + 6000);
    expect(stepped.history.some((e) => e.id.startsWith("backlog-"))).toBe(
      false
    );
  });

  it("keeps the backlog standing over through a second strained week without capacity", () => {
    const before = crisisFirm(false);
    const first = advanceOneWeek(centuryData, before).state;
    const second = advanceOneWeek(centuryData, first).state;
    expect(second.currentDate).toBe("1969-03-15");
    expect(second.backOffice?.pendingSettlementCents).toBe(6000);
    expect(second.backOffice?.backlogWeeks).toBe(2);
  });
});

describe("the records examinations", () => {
  it("deals each firm its own seeded calendar from 1999, every four years", () => {
    const years = examinationYearsFor(firmSeedFor(foundFirm()));
    expect(years[0]).toBeGreaterThanOrEqual(1999);
    expect(years[0]).toBeLessThanOrEqual(2001);
    for (let i = 1; i < years.length; i += 1) {
      expect(years[i]! - years[i - 1]!).toBe(4);
    }
    // The same firm is dealt the same calendar every time.
    expect(examinationYearsFor(firmSeedFor(foundFirm()))).toEqual(years);
  });

  it("closes clean with the archive held, and the cash untouched", () => {
    const state = withTechHolding(foundFirm(), "worm-email-archive");
    const year = examinationYearsFor(firmSeedFor(state))[0]!;
    const result = reconcileExaminationWeek({
      book: createEmptyBackOfficeState(),
      state,
      fromDate: `${year - 1}-12-26`,
      toDate: `${year}-01-02`,
      cashCents: 500_000,
    });
    expect(result.book.examinationsStood).toBe(1);
    expect(result.book.examinationsClean).toBe(1);
    expect(result.book.lastExaminationYear).toBe(year);
    expect(result.cashCents).toBe(500_000);
    expect(
      result.notices.some((n) => n.text.includes("no findings"))
    ).toBe(true);
  });

  it("finds the paper road's gaps without the archive, and fines the firm", () => {
    const state = foundFirm();
    const year = examinationYearsFor(firmSeedFor(state))[0]!;
    const result = reconcileExaminationWeek({
      book: createEmptyBackOfficeState(),
      state,
      fromDate: `${year - 1}-12-26`,
      toDate: `${year}-01-02`,
      cashCents: 500_000,
    });
    expect(result.book.examinationsStood).toBe(1);
    expect(result.book.examinationsClean).toBe(0);
    expect(result.cashCents).toBe(500_000 - EXAMINATION_FINE_CENTS);
    expect(result.book.examinationFineOwedCents).toBe(0);
    expect(result.notices.some((n) => n.text.includes("paper road"))).toBe(
      true
    );
  });

  it("carries a fine the cash cannot cover as owing, and pays it down at the later settlements", () => {
    const state = foundFirm();
    const year = examinationYearsFor(firmSeedFor(state))[0]!;
    const assessed = reconcileExaminationWeek({
      book: createEmptyBackOfficeState(),
      state,
      fromDate: `${year - 1}-12-26`,
      toDate: `${year}-01-02`,
      cashCents: 100_000,
    });
    expect(assessed.cashCents).toBe(0);
    expect(assessed.book.examinationFineOwedCents).toBe(
      EXAMINATION_FINE_CENTS - 100_000
    );
    const paidDown = reconcileExaminationWeek({
      book: assessed.book,
      state,
      fromDate: `${year}-01-02`,
      toDate: `${year}-01-09`,
      cashCents: 500_000,
    });
    expect(paidDown.book.examinationFineOwedCents).toBe(0);
    expect(paidDown.cashCents).toBe(
      500_000 - (EXAMINATION_FINE_CENTS - 100_000)
    );
    // No second examination stands in the same year.
    expect(paidDown.book.examinationsStood).toBe(1);
  });

  it("stands an examination in the weekly step as the calendar crosses the year", () => {
    const firm = foundFirm("Examination House");
    const year = examinationYearsFor(firmSeedFor(firm)).find((y) => y >= 2003)!;
    // The last Saturday of the year before, in the chain.
    let s = jumpTo(firm, `${year - 1}-12-25`);
    let guard = 0;
    while (s.currentDate < `${year}-01-01` && guard < 4) {
      s = advanceOneWeek(centuryData, s).state;
      guard += 1;
    }
    expect(s.currentDate >= `${year}-01-01`).toBe(true);
    expect(s.backOffice?.examinationsStood).toBe(1);
    expect(s.backOffice?.lastExaminationYear).toBe(year);
    expect(s.backOffice?.examinationsClean).toBe(0);
    expect(
      s.history.some((e) => e.id.startsWith(`examination-${year}-`))
    ).toBe(true);
  });
});

describe("the save door", () => {
  it("seats the empty book on a save written before it stood, its clock behind the save's own morning", () => {
    const firm = foundFirm();
    const jumped = jumpTo(firm, "2005-06-04");
    const stripped = JSON.parse(JSON.stringify(jumped)) as GameState;
    delete stripped.backOffice;
    const seated = seatBackOfficeAtDoor(stripped);
    expect(seated.pendingSettlementCents).toBe(0);
    expect(seated.examinationFineOwedCents).toBe(0);
    expect(seated.lastExaminationYear).toBe(
      lastExaminationYearBefore(firmSeedFor(stripped), 2005)
    );
    const doored = ensureFullGameBooks(centuryData, stripped);
    expect(doored.backOffice).toEqual(seated);
    // A book already standing passes untouched.
    expect(seatBackOfficeAtDoor(doored)).toBe(doored.backOffice);
  });
});
