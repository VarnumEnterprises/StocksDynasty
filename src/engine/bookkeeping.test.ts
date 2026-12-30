import { readFileSync } from "node:fs";
import { resolve } from "node:path";
import { describe, expect, it } from "vitest";
import {
  bookkeepingCovered,
  bookkeepingOf,
  createEmptyBookkeepingState,
  figuredStatementForClose,
  heldBookkeepingMachines,
  monthLabelOf,
  postBookkeepingCorrection,
  reconcileMonthlyBookkeeping,
  statementMachineIdForEra,
  statementMachineNameForEra,
  transposedFigure,
} from "./bookkeeping";
import {
  DEFAULT_BROKER_APPEARANCE,
  advanceOneWeek,
  computeEraClose,
  createNewGame,
  ensureFullGameBooks,
  indexCenturyData,
  indexEraData,
} from "./marketEngine";
import { takeTechNode } from "./techTree";
import type {
  CompanyDescriptionsFile,
  EraClientRosterFile,
  GameState,
  LedgerEntry,
  LoadedEraData,
  MarketPack,
  NewsDeck,
} from "./types";

/**
 * The Bookkeeping Machines remedy (Family 4 of the tech-remedy
 * walk; Gregory's ruling, Dec 29, 2026): the Ledger's closing
 * is figured work — without a bookkeeping machine of the
 * family's register, the monthly settlement carries a
 * hand-figuring exposure (a mis-posted entry the assistant
 * must catch, stated plainly when it lands); with one, the
 * books close clean and the era's figured annual statement
 * stands at the era close.
 *
 * The seeded draw's pinned cases stand on the firm's own seed:
 * "Hand Figured House" draws a slip in the closings of
 * 1926-05, 1926-06, 1926-07 and 1926-08 (and not 1926-04) —
 * read off the variation hash of the firm's name and month,
 * and asserted here as the draw the engine itself makes.
 */

function loadRealEra1Data(): LoadedEraData {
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
  const ventureCatalog = JSON.parse(
    readFileSync(resolve(root, "era1-ventures.json"), "utf-8")
  ) as unknown;
  const rivalsRoster = JSON.parse(
    readFileSync(resolve(root, "era1-rivals.json"), "utf-8")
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
    ventureCatalog: read(`era${era}-ventures.json`),
  }));
  const descriptions = read(
    "company-descriptions-trial.json"
  ) as CompanyDescriptionsFile;
  return indexCenturyData(eras, descriptions);
}

const era1 = loadRealEra1Data();

function foundFirm(firmName: string, data: LoadedEraData = era1): GameState {
  return createNewGame(data, {
    firmName,
    tier: "Classroom",
    broker: DEFAULT_BROKER_APPEARANCE,
    assistantId: "mabel",
  });
}

function takeNode(state: GameState, nodeId: string): GameState {
  const res = takeTechNode(state, nodeId, 10_000_000);
  expect(res.ok).toBe(true);
  return res.state;
}

/** Seats a holding directly, for the machines whose register mornings a founding firm has not reached (the Classes 20 to 30 in 1941, the Class 10 in 1947): the bookkeeping reads are what stand under test, not the taking. */
function holdNode(state: GameState, nodeId: string): GameState {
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

/** A state standing at a closing of the named month, with one real posting of that month in its journal. */
function stateAtClosing(
  judgedMonth: string,
  entryDeltaCents: number | null
): GameState {
  const founded = foundFirm("Hand Figured House");
  const entry: LedgerEntry = {
    id: "test-posting-1",
    date: `${judgedMonth}-16`,
    category: "dividend",
    summary: "A dividend stands received on the test holding.",
    cashDeltaCents: entryDeltaCents ?? 0,
  };
  return {
    ...founded,
    bookkeeping: {
      ...createEmptyBookkeepingState(founded.currentDate),
      lastJudgedMonthKey: judgedMonth,
    },
    history: entryDeltaCents === null ? [] : [entry],
  };
}

describe("The Bookkeeping Machines — the register's mapping", () => {
  it("names the era's statement machine from the register's own descriptions", () => {
    // Era 1's statement is the house statement the Class 7
    // strikes; from Era 2 it is the annual report the Classes
    // 20 to 30 exist to figure.
    expect(statementMachineIdForEra(1)).toBe("burroughs-class-7");
    expect(statementMachineIdForEra(2)).toBe("burroughs-classes-20-30");
    expect(statementMachineIdForEra(9)).toBe("burroughs-classes-20-30");
    expect(statementMachineNameForEra(1)).toContain("Moon-Hopkins");
    expect(statementMachineNameForEra(2)).toContain("20 to 30");
  });

  it("reads coverage from any machine of the family standing in the office", () => {
    const bare = foundFirm("Coverage House");
    expect(bookkeepingCovered(bare)).toBe(false);
    expect(heldBookkeepingMachines(bare)).toEqual([]);
    for (const nodeId of [
      "burroughs-class-8",
      "burroughs-class-9",
      "burroughs-class-7",
      "burroughs-classes-20-30",
      "burroughs-class-10",
    ]) {
      const held = holdNode(foundFirm("Coverage House"), nodeId);
      expect(bookkeepingCovered(held)).toBe(true);
      expect(heldBookkeepingMachines(held).map((m) => m.nodeId)).toEqual([
        nodeId,
      ]);
    }
  });

  it("speaks a month key in the office's prose", () => {
    expect(monthLabelOf("1926-05")).toBe("May 1926");
    expect(monthLabelOf("1941-12")).toBe("December 1941");
  });
});

describe("The Bookkeeping Machines — the transposed figure", () => {
  it("exchanges two adjacent digits, keeps the sign, and differs by a multiple of nine", () => {
    for (const cents of [54000, -54000, 123450, 10010, 987650]) {
      const posted = transposedFigure(cents, `seed|${cents}`);
      expect(posted).not.toBeNull();
      expect(posted).not.toBe(cents);
      expect(Math.sign(posted!)).toBe(Math.sign(cents));
      expect((posted! - cents) % 9 === 0).toBe(true);
    }
  });

  it("slips not at all on a figure no exchange can change", () => {
    expect(transposedFigure(5, "seed")).toBeNull();
    expect(transposedFigure(111, "seed")).toBeNull();
    expect(transposedFigure(0, "seed")).toBeNull();
  });
});

describe("The Bookkeeping Machines — the monthly closing", () => {
  it("finds the mis-posted entry in a hand-figured closing, stated plainly, and moves no cent", () => {
    const state = stateAtClosing("1926-05", 54000);
    const closing = reconcileMonthlyBookkeeping(state, "1926-06-05", 1);
    expect(closing.judgedMonthKey).toBe("1926-05");
    const pending = closing.bookkeeping.pendingMisposting;
    expect(pending).not.toBeNull();
    expect(pending!.entryId).toBe("test-posting-1");
    expect(pending!.trueCents).toBe(54000);
    expect(pending!.postedCents).not.toBe(54000);
    expect((pending!.postedCents - 54000) % 9 === 0).toBe(true);
    expect(pending!.monthKey).toBe("1926-05");
    expect(pending!.era).toBe(1);
    expect(closing.bookkeeping.slipsLanded).toBe(1);
    expect(closing.bookkeeping.closingsFigured).toBe(1);
    expect(closing.bookkeeping.eraTally).toEqual({
      era: 1,
      monthsFigured: 1,
      slipsCorrected: 0,
    });
    // The closing's own entry and notice state the finding
    // plainly, and neither moves a cent.
    expect(closing.entry).not.toBeNull();
    expect(closing.entry!.category).toBe("bookkeeping");
    expect(closing.entry!.cashDeltaCents).toBe(0);
    expect(closing.notice).not.toBeNull();
    expect(closing.notice!.kind).toBe("bookkeeping");
    expect(closing.notice!.text).toContain("The books do not foot");
    expect(closing.notice!.text).toContain("May 1926");
    // The notice names the correction's seat by the Ledger
    // tab's standing label (Bug Sweep 2, D-21): the tab is
    // labeled "Era Standing", and no tab is labeled "Summary".
    expect(closing.notice!.text).toContain("the Ledger's Era Standing");
    expect(closing.notice!.text).not.toContain("the Ledger's Summary");
  });

  it("is idempotent by its month key: a month already figured is never figured twice", () => {
    const state = stateAtClosing("1926-05", 54000);
    const first = reconcileMonthlyBookkeeping(state, "1926-06-05", 1);
    const seated: GameState = { ...state, bookkeeping: first.bookkeeping };
    const second = reconcileMonthlyBookkeeping(seated, "1926-06-12", 1);
    expect(second.judgedMonthKey).toBeNull();
    expect(second.entry).toBeNull();
    expect(second.notice).toBeNull();
    expect(second.bookkeeping).toEqual(first.bookkeeping);
  });

  it("closes clean with a machine of the family standing, on the same seeded month", () => {
    const base = stateAtClosing("1926-05", 54000);
    const withMachine = takeNode(base, "burroughs-class-8");
    const closing = reconcileMonthlyBookkeeping(withMachine, "1926-06-05", 1);
    expect(closing.judgedMonthKey).toBe("1926-05");
    expect(closing.bookkeeping.pendingMisposting).toBeNull();
    expect(closing.bookkeeping.slipsLanded).toBe(0);
    expect(closing.bookkeeping.closingsFigured).toBe(1);
    expect(closing.entry).toBeNull();
    expect(closing.notice).toBeNull();
  });

  it("finds no second error while one stands uncorrected", () => {
    const state = stateAtClosing("1926-05", 54000);
    const first = reconcileMonthlyBookkeeping(state, "1926-06-05", 1);
    expect(first.bookkeeping.pendingMisposting).not.toBeNull();
    // June's closing draws a slip for this firm too; with May's
    // error standing, the office watches the books and finds
    // no second.
    const juneEntry: LedgerEntry = {
      id: "test-posting-2",
      date: "1926-06-20",
      category: "dividend",
      summary: "A second dividend stands received on the test holding.",
      cashDeltaCents: 72000,
    };
    const standing: GameState = {
      ...state,
      bookkeeping: first.bookkeeping,
      history: [juneEntry, ...state.history],
    };
    const second = reconcileMonthlyBookkeeping(standing, "1926-07-03", 1);
    expect(second.judgedMonthKey).toBe("1926-06");
    expect(second.bookkeeping.slipsLanded).toBe(1);
    expect(second.bookkeeping.pendingMisposting!.entryId).toBe(
      "test-posting-1"
    );
    expect(second.entry).toBeNull();
  });

  it("figures a quiet month clean: a firing draw with nothing posted finds nothing", () => {
    const state = stateAtClosing("1926-05", null);
    const closing = reconcileMonthlyBookkeeping(state, "1926-06-05", 1);
    expect(closing.judgedMonthKey).toBe("1926-05");
    expect(closing.bookkeeping.pendingMisposting).toBeNull();
    expect(closing.bookkeeping.slipsLanded).toBe(0);
  });

  it("figures a month the draw passes over clean, entries and all", () => {
    // April 1926 does not draw a slip for this firm.
    const state = stateAtClosing("1926-04", 54000);
    const closing = reconcileMonthlyBookkeeping(state, "1926-05-01", 1);
    expect(closing.judgedMonthKey).toBe("1926-04");
    expect(closing.bookkeeping.pendingMisposting).toBeNull();
    expect(closing.bookkeeping.slipsLanded).toBe(0);
  });
});

describe("The Bookkeeping Machines — the correction the house posts", () => {
  it("posts the prepared correction as a journal entry of zero cash, and the books foot again", () => {
    const state = stateAtClosing("1926-05", 54000);
    const closing = reconcileMonthlyBookkeeping(state, "1926-06-05", 1);
    const landed: GameState = {
      ...state,
      bookkeeping: closing.bookkeeping,
      history: closing.entry
        ? [closing.entry, ...state.history]
        : state.history,
    };
    const cashBefore = landed.cashCents;
    const res = postBookkeepingCorrection(landed);
    expect(res.ok).toBe(true);
    expect(res.state.cashCents).toBe(cashBefore);
    expect(res.state.bookkeeping.pendingMisposting).toBeNull();
    expect(res.state.bookkeeping.slipsCorrected).toBe(1);
    expect(res.state.bookkeeping.eraTally).toEqual({
      era: 1,
      monthsFigured: 1,
      slipsCorrected: 1,
    });
    const correction = res.state.history[0]!;
    expect(correction.category).toBe("bookkeeping");
    expect(correction.cashDeltaCents).toBe(0);
    expect(correction.summary).toContain("Correction posted");
    // The journal's original entry stands unrewritten.
    expect(
      res.state.history.find((e) => e.id === "test-posting-1")!.cashDeltaCents
    ).toBe(54000);
    // And with nothing standing, a second posting refuses.
    const again = postBookkeepingCorrection(res.state);
    expect(again.ok).toBe(false);
    expect(again.state).toBe(res.state);
  });
});

describe("The Bookkeeping Machines — the era's figured annual statement", () => {
  it("stands with the era's statement machine, is withheld behind an uncorrected error of the era, and does not stand without the machine", () => {
    const bare = foundFirm("Statement House");
    expect(figuredStatementForClose(bare, 1).standing).toBe("hand-figured");
    expect(figuredStatementForClose(bare, 1).machineId).toBe(
      "burroughs-class-7"
    );

    // Another machine of the family covers the closings but
    // does not strike the statement.
    const addingOnly = takeNode(foundFirm("Statement House"), "burroughs-class-8");
    expect(figuredStatementForClose(addingOnly, 1).standing).toBe(
      "hand-figured"
    );

    const withStatement = takeNode(
      foundFirm("Statement House"),
      "burroughs-class-7"
    );
    expect(figuredStatementForClose(withStatement, 1).standing).toBe("stands");

    const withError: GameState = {
      ...withStatement,
      bookkeeping: {
        ...bookkeepingOf(withStatement),
        pendingMisposting: {
          entryId: "test-posting-1",
          entryDate: "1926-05-16",
          entrySummary: "A dividend stands received on the test holding.",
          postedCents: 45000,
          trueCents: 54000,
          monthKey: "1926-05",
          era: 1,
          foundDate: "1926-06-05",
        },
      },
    };
    const withheld = figuredStatementForClose(withError, 1);
    expect(withheld.standing).toBe("withheld");
    expect(withheld.withheldMonthKey).toBe("1926-05");
    expect(withheld.withheldEntrySummary).toContain("dividend");

    // Both facts at once (Bug Sweep 2, D-19): an era that
    // lacked the machine AND closed with an uncorrected error
    // of its own months stands hand-figured, and the standing
    // carries the error's own fields beside the standing, so
    // the card can show both.
    const bareWithError: GameState = {
      ...bare,
      bookkeeping: withError.bookkeeping,
    };
    const handFigured = figuredStatementForClose(bareWithError, 1);
    expect(handFigured.standing).toBe("hand-figured");
    expect(handFigured.withheldMonthKey).toBe("1926-05");
    expect(handFigured.withheldEntrySummary).toContain("dividend");
    // An era with no machine and no error of its own months
    // carries no error fields.
    const bareClean = figuredStatementForClose(bare, 1);
    expect(bareClean.withheldEntrySummary).toBeNull();
    expect(bareClean.withheldMonthKey).toBeNull();

    // The same error, standing against a later era's close,
    // withholds that era's statement not at all — it is the
    // first era's withholding, not the second's.
    const era2WithMachine = holdNode(
      foundFirm("Statement House"),
      "burroughs-classes-20-30"
    );
    const era2State: GameState = {
      ...era2WithMachine,
      bookkeeping: withError.bookkeeping,
    };
    expect(figuredStatementForClose(era2State, 2).standing).toBe("stands");
  });

  it("freezes onto the Era Report Card record at the changeover step", () => {
    const data = loadCenturyData();
    const jumpTo = (state: GameState, isoDate: string): GameState => {
      const clone = JSON.parse(JSON.stringify(state)) as GameState;
      clone.currentDate = isoDate;
      clone.dateIndex = 0;
      return ensureFullGameBooks(data, clone);
    };

    const machined = jumpTo(
      takeNode(foundFirm("Close Statement House", data), "burroughs-class-7"),
      "1936-12-26"
    );
    const stepMachined = advanceOneWeek(data, machined);
    expect(stepMachined.closedEraRecord).not.toBeNull();
    expect(stepMachined.closedEraRecord!.era).toBe(1);
    expect(stepMachined.closedEraRecord!.figuredStatement).toBeDefined();
    expect(stepMachined.closedEraRecord!.figuredStatement!.standing).toBe(
      "stands"
    );
    expect(stepMachined.closedEraRecord!.figuredStatement!.machineId).toBe(
      "burroughs-class-7"
    );

    const bare = jumpTo(foundFirm("Close Statement House", data), "1936-12-26");
    const stepBare = advanceOneWeek(data, bare);
    expect(stepBare.closedEraRecord).not.toBeNull();
    expect(stepBare.closedEraRecord!.figuredStatement!.standing).toBe(
      "hand-figured"
    );
  }, 120_000);

  it("freezes withheld where the close is computed with an error of the era standing", () => {
    const data = loadCenturyData();
    const withStatement = takeNode(
      foundFirm("Withheld Statement House", data),
      "burroughs-class-7"
    );
    const withError: GameState = {
      ...withStatement,
      bookkeeping: {
        ...bookkeepingOf(withStatement),
        pendingMisposting: {
          entryId: "test-posting-1",
          entryDate: "1930-03-15",
          entrySummary: "A dividend stands received on the test holding.",
          postedCents: 45000,
          trueCents: 54000,
          monthKey: "1930-03",
          era: 1,
          foundDate: "1930-04-05",
        },
      },
    };
    const record = computeEraClose(data, withError, {
      era: 1,
      closingDate: withError.currentDate,
      closedByJudgment: false,
      judgmentDate: null,
    });
    expect(record.figuredStatement!.standing).toBe("withheld");
    expect(record.figuredStatement!.withheldMonthKey).toBe("1930-03");
  }, 120_000);
});

describe("The Bookkeeping Machines — the weekly chain and the save door", () => {
  it("lands the exposure in played weeks: the assistant's catch stands in the week's notices and the journal", () => {
    let s = foundFirm("Hand Figured House");
    let landedOn: string | null = null;
    for (let week = 0; week < 30 && landedOn === null; week += 1) {
      const before = s;
      s = advanceOneWeek(era1, s).state;
      if (s.bookkeeping.pendingMisposting !== null) {
        landedOn = s.currentDate;
        const pending = s.bookkeeping.pendingMisposting;
        expect(pending.monthKey).toBe("1926-05");
        expect(
          s.weekNotices.some(
            (notice) =>
              notice.kind === "bookkeeping" &&
              notice.text.includes("The books do not foot")
          )
        ).toBe(true);
        const flag = s.history.find(
          (entry) => entry.id === "bookkeeping-misposting-1926-05"
        );
        expect(flag).toBeDefined();
        expect(flag!.cashDeltaCents).toBe(0);
        // The flagged entry is a real posting of May's journal,
        // and the cash stands exactly where the week's own
        // settlements left it — the landing moved no cent.
        const target = s.history.find(
          (entry) => entry.id === pending.entryId
        )!;
        expect(target.cashDeltaCents).toBe(pending.trueCents);
        expect(pending.postedCents).not.toBe(pending.trueCents);
        void before;
      }
    }
    expect(landedOn).not.toBeNull();
  });

  it("plays a machine-covered firm clean through the same months", () => {
    let s = takeNode(foundFirm("Hand Figured House"), "burroughs-class-8");
    for (let week = 0; week < 30; week += 1) {
      s = advanceOneWeek(era1, s).state;
    }
    expect(s.bookkeeping.pendingMisposting).toBeNull();
    expect(s.bookkeeping.slipsLanded).toBe(0);
    expect(s.bookkeeping.closingsFigured).toBeGreaterThan(0);
  });

  it("seats the book at the save door on a pre-remedy save — and moves nothing else", () => {
    const founded = foundFirm("Old Save House");
    const stripped = { ...founded } as GameState;
    delete (stripped as Partial<GameState>).bookkeeping;
    const seated = ensureFullGameBooks(era1, stripped);
    expect(seated.bookkeeping).toEqual(
      createEmptyBookkeepingState(founded.currentDate)
    );
    // Field for field: apart from the book the remedy adds,
    // the door's output is the save it was handed.
    const { bookkeeping: _seatedBook, ...seatedRest } = seated;
    const { bookkeeping: _strippedBook, ...strippedRest } =
      stripped as GameState & { bookkeeping?: unknown };
    expect(seatedRest).toEqual(strippedRest);
    // A save already carrying the book passes untouched.
    const carried = ensureFullGameBooks(era1, founded);
    expect(carried.bookkeeping).toEqual(founded.bookkeeping);
  });
});
