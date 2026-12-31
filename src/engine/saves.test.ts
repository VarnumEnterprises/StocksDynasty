import { readFileSync } from "node:fs";
import { resolve } from "node:path";
import { createElement } from "react";
import { renderToStaticMarkup } from "react-dom/server";
import { beforeEach, describe, expect, it } from "vitest";
import { TitleScreen } from "../components/TitleScreen";
import {
  loadEncyclopediaForesightMode,
  saveEncyclopediaForesightMode,
} from "./encyclopedia";
import {
  DEFAULT_BROKER_APPEARANCE,
  advanceOneWeek,
  checkPackSequence,
  createNewGame,
  ensureFullGameBooks,
  indexCenturyData,
  packSequenceForDate,
} from "./marketEngine";
import {
  AUTOSAVE_MODES,
  LINK_OPEN_MODES,
  loadAutosaveMode,
  loadLinkOpenMode,
  saveAutosaveMode,
  saveLinkOpenMode,
} from "./preferences";
import {
  SAVE_FAILURE_NOTICE,
  deleteFirmRecord,
  exportFirmSave,
  importFirmSave,
  listFirmBook,
  mostRecentFirm,
  newFirmId,
  readFirmRecord,
  saveFailureStanding,
  writeFirmRecord,
  type SavedFirmRecord,
} from "./saves";
import type {
  CompanyDescriptionsFile,
  EraClientRosterFile,
  GameState,
  LoadedEraData,
  MarketPack,
  NewsDeck,
} from "./types";

/**
 * Step 12 — Saves and Settings (register rows R39 and R40;
 * Decisions 27, 57, 80, 247). The firm book: multiple firms
 * standing side by side, most recently saved first; the
 * retired single slot adopted into the book at the first
 * reading, its firm loading exactly as it loaded before the
 * change with no cent moved; unreadable entries reported and
 * left untouched; a firm exported, imported, and read back;
 * and the preferences standing apart from the book — the
 * autosave cadence and the link destination in their own
 * record, the encyclopedia foresight standing on its own
 * Step 11 key, untouched by the Settings surface's new seat.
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

const centuryData = loadCenturyData();

function foundFirm(firmName: string): GameState {
  return createNewGame(centuryData, {
    firmName,
    tier: "Classroom",
    broker: DEFAULT_BROKER_APPEARANCE,
    assistantId: "mabel",
  });
}

/** An in-memory stand-in for the Web Storage the store writes to. */
class MemoryStorage {
  private entries = new Map<string, string>();

  get length(): number {
    return this.entries.size;
  }

  key(index: number): string | null {
    return [...this.entries.keys()][index] ?? null;
  }

  getItem(key: string): string | null {
    return this.entries.get(key) ?? null;
  }

  setItem(key: string, value: string): void {
    this.entries.set(key, String(value));
  }

  removeItem(key: string): void {
    this.entries.delete(key);
  }

  clear(): void {
    this.entries.clear();
  }
}

const storage = new MemoryStorage();
Object.defineProperty(globalThis, "localStorage", {
  value: storage,
  configurable: true,
});

const LEGACY_KEY = "stocks_dynasty_era1_save_v1";
const FIRM_PREFIX = "stocks_dynasty_firm_v1:";

beforeEach(() => {
  storage.clear();
});

/** Restamps a standing record, so the book's ordering by the stamp can be proven on set values. */
function restamp(record: SavedFirmRecord, savedAt: string): void {
  storage.setItem(
    FIRM_PREFIX + record.id,
    JSON.stringify({ ...record, savedAt })
  );
}

describe("Stocks Dynasty Step 12 — the firm book", () => {
  it("holds multiple firms side by side, most recently saved first, and reads each back entire", () => {
    const alpha = writeFirmRecord(newFirmId(), foundFirm("Alpha House"));
    const beta = writeFirmRecord(newFirmId(), foundFirm("Beta House"));
    expect(alpha).not.toBeNull();
    expect(beta).not.toBeNull();
    restamp(alpha!, "2026-01-02T00:00:00.000Z");
    restamp(beta!, "2026-06-02T00:00:00.000Z");

    const book = listFirmBook();
    expect(book.unreadable).toEqual([]);
    expect(book.firms.map((firm) => firm.state.firmName)).toEqual([
      "Beta House",
      "Alpha House",
    ]);
    expect(mostRecentFirm()?.state.firmName).toBe("Beta House");

    const readBack = readFirmRecord(alpha!.id);
    expect(readBack?.state.firmName).toBe("Alpha House");
    expect(JSON.stringify(readBack?.state)).toBe(
      JSON.stringify(alpha!.state)
    );
  });

  it("removes one firm and leaves the others standing entire", () => {
    const alpha = writeFirmRecord(newFirmId(), foundFirm("Alpha House"))!;
    const beta = writeFirmRecord(newFirmId(), foundFirm("Beta House"))!;
    deleteFirmRecord(alpha.id);
    const book = listFirmBook();
    expect(book.firms.map((firm) => firm.id)).toEqual([beta.id]);
    expect(readFirmRecord(alpha.id)).toBeNull();
    expect(readFirmRecord(beta.id)?.state.firmName).toBe("Beta House");
  });

  it("adopts the retired single slot into the book at the first reading, and the firm loads with no cent moved", () => {
    // The save exactly as the build before this step wrote
    // it: the bare save, alone under the old slot's key.
    const founded = foundFirm("Legacy House");
    storage.setItem(LEGACY_KEY, JSON.stringify(founded));

    const book = listFirmBook();
    expect(book.firms).toHaveLength(1);
    expect(book.firms[0]?.state.firmName).toBe("Legacy House");
    // The slot is cleared once the firm stands in the book,
    // and a second reading does not adopt it twice.
    expect(storage.getItem(LEGACY_KEY)).toBeNull();
    expect(listFirmBook().firms).toHaveLength(1);

    // Backward compatibility, per the standing rules: the
    // adopted save passes the save door exactly as it would
    // have loaded before the change — byte for byte, no cent
    // moved, no field added or renamed.
    const seated = ensureFullGameBooks(centuryData, book.firms[0]!.state);
    expect(JSON.stringify(seated)).toBe(JSON.stringify(founded));
    expect(seated.cashCents).toBe(founded.cashCents);
    expect(seated.holdings).toEqual(founded.holdings);
    expect(seated.clientBook).toEqual(founded.clientBook);
  });

  it("leaves an unreadable legacy slot untouched and names it in the book", () => {
    storage.setItem(LEGACY_KEY, "not a save {");
    const book = listFirmBook();
    expect(book.firms).toEqual([]);
    expect(book.unreadable).toEqual([{ key: LEGACY_KEY, savedAt: null }]);
    expect(storage.getItem(LEGACY_KEY)).toBe("not a save {");
  });

  it("stands an unreadable firm entry in the unreadable list, its neighbors untouched", () => {
    const good = writeFirmRecord(newFirmId(), foundFirm("Sound House"))!;
    storage.setItem(FIRM_PREFIX + "firm-0000000000000000", "{torn");
    const book = listFirmBook();
    expect(book.firms.map((firm) => firm.id)).toEqual([good.id]);
    expect(book.unreadable).toEqual([
      { key: FIRM_PREFIX + "firm-0000000000000000", savedAt: null },
    ]);
    expect(storage.getItem(FIRM_PREFIX + "firm-0000000000000000")).toBe(
      "{torn"
    );
  });
});

describe("Stocks Dynasty Step 12 — portability", () => {
  it("exports a firm and imports it back, read back entire from an emptied book", () => {
    const record = writeFirmRecord(
      newFirmId(),
      foundFirm("Portable House")
    )!;
    const exported = exportFirmSave(record);
    storage.clear();
    expect(listFirmBook().firms).toEqual([]);

    const result = importFirmSave(exported);
    expect(result.ok).toBe(true);
    if (!result.ok) return;
    expect(result.record.state.firmName).toBe("Portable House");
    expect(JSON.stringify(result.record.state)).toBe(
      JSON.stringify(record.state)
    );
    const book = listFirmBook();
    expect(book.firms).toHaveLength(1);
    expect(book.firms[0]?.state.cashCents).toBe(record.state.cashCents);
  });

  it("upserts an export whose own record still stands in the book — one firm, not two", () => {
    const record = writeFirmRecord(newFirmId(), foundFirm("Home House"))!;
    const result = importFirmSave(exportFirmSave(record));
    expect(result.ok).toBe(true);
    if (!result.ok) return;
    expect(result.record.id).toBe(record.id);
    expect(listFirmBook().firms).toHaveLength(1);
  });

  it("imports a bare save — the reference file's own form — under a fresh id", () => {
    const founded = foundFirm("Bare House");
    const result = importFirmSave(JSON.stringify(founded));
    expect(result.ok).toBe(true);
    if (!result.ok) return;
    expect(result.record.id).toMatch(/^firm-[0-9a-f]{16}$/);
    expect(result.record.state.firmName).toBe("Bare House");
    expect(listFirmBook().firms).toHaveLength(1);
  });

  it("refuses what is not a save, in plain words, and writes nothing", () => {
    for (const text of [
      "not json at all",
      JSON.stringify({ hello: "world" }),
      JSON.stringify({
        kind: "stocks-dynasty-firm-save",
        version: 1,
        id: "firm-0123456789abcdef",
        savedAt: "2026-01-02T00:00:00.000Z",
        state: { schemaVersion: 2 },
      }),
    ]) {
      const result = importFirmSave(text);
      expect(result.ok).toBe(false);
    }
    expect(listFirmBook().firms).toEqual([]);
  });
});

describe("Stocks Dynasty Step 12 — the preferences", () => {
  it("reads the shipped standards where no choice stands: Each Turn, and the Default Browser", () => {
    expect(loadAutosaveMode()).toBe("eachTurn");
    expect(loadLinkOpenMode()).toBe("defaultBrowser");
  });

  it("persists each choice, and one choice's write keeps the other standing", () => {
    saveAutosaveMode("never");
    saveLinkOpenMode("inGameViewer");
    expect(loadAutosaveMode()).toBe("never");
    expect(loadLinkOpenMode()).toBe("inGameViewer");
    saveAutosaveMode("every15Minutes");
    expect(loadAutosaveMode()).toBe("every15Minutes");
    expect(loadLinkOpenMode()).toBe("inGameViewer");
  });

  it("falls back to the shipped standards on an unreadable preferences record", () => {
    storage.setItem("stocks_dynasty_preferences_v1", "{torn");
    expect(loadAutosaveMode()).toBe("eachTurn");
    expect(loadLinkOpenMode()).toBe("defaultBrowser");
    // And the next choice the player makes writes a clean record.
    saveAutosaveMode("never");
    expect(loadAutosaveMode()).toBe("never");
  });

  it("carries the cadence and link choices in Decision 80's and Decision 57's own terms", () => {
    expect(AUTOSAVE_MODES.map((entry) => entry.label)).toEqual([
      "Each Turn",
      "Every 15 Minutes",
      "Never",
    ]);
    expect(LINK_OPEN_MODES.map((entry) => entry.label)).toEqual([
      "Default Browser",
      "In-Game Viewer",
    ]);
  });

  it("leaves the encyclopedia foresight standing on its own Step 11 key and setter, untouched by the preferences record", () => {
    saveEncyclopediaForesightMode("allAtOnce");
    saveAutosaveMode("never");
    saveLinkOpenMode("inGameViewer");
    expect(loadEncyclopediaForesightMode()).toBe("allAtOnce");
    expect(
      storage.getItem("stocks_dynasty_encyclopedia_foresight_v1")
    ).toBe("allAtOnce");
    const preferencesRaw = storage.getItem("stocks_dynasty_preferences_v1");
    expect(preferencesRaw).not.toContain("foresight");
  });
});

describe("Stocks Dynasty Step 12's pair — a failed write stands spoken", () => {
  /** Stands the store's storage with its writer broken, quota-style, for one test's span. */
  function withBrokenWriter(run: () => void): void {
    const original = storage.setItem.bind(storage);
    storage.setItem = () => {
      throw new Error("QuotaExceededError");
    };
    try {
      run();
    } finally {
      storage.setItem = original;
    }
  }

  it("sets the failure standing on a failed write — the firm named, the moment stamped — and leaves the last landed save untouched", () => {
    const firm = foundFirm("Standing Firm");
    const id = newFirmId();
    // A landed write first: the standing starts clear.
    expect(writeFirmRecord(id, firm)).not.toBeNull();
    expect(saveFailureStanding()).toBeNull();

    withBrokenWriter(() => {
      expect(writeFirmRecord(id, firm)).toBeNull();
    });
    const standing = saveFailureStanding();
    expect(standing?.firmId).toBe(id);
    expect(typeof standing?.failedAt).toBe("string");
    // The failure moved nothing in the book: the last save
    // that landed still stands, read back entire.
    expect(readFirmRecord(id)?.state.firmName).toBe("Standing Firm");
  });

  it("clears the standing when a later write lands — no stale warning — and the success path writes the record it always wrote", () => {
    const firm = foundFirm("Clearing Firm");
    const id = newFirmId();
    withBrokenWriter(() => {
      writeFirmRecord(id, firm);
    });
    expect(saveFailureStanding()?.firmId).toBe(id);

    const record = writeFirmRecord(id, firm);
    expect(record).not.toBeNull();
    expect(saveFailureStanding()).toBeNull();
    // The written record's own shape, unchanged: the book's
    // bookkeeping around the untouched save, no field added
    // for the failure standing — it rides beside the store.
    const raw = storage.getItem(FIRM_PREFIX + id);
    const parsed = JSON.parse(raw ?? "{}") as Record<string, unknown>;
    expect(Object.keys(parsed).sort()).toEqual(["id", "savedAt", "state"]);
    expect(readFirmRecord(id)?.state.firmName).toBe("Clearing Firm");
  });

  it("speaks the failure in plain words, and the office carries the standing until a write lands", () => {
    expect(SAVE_FAILURE_NOTICE).toContain("could not be saved");
    expect(SAVE_FAILURE_NOTICE).toContain("keep trying");
    const app = readFileSync(resolve(process.cwd(), "src/App.tsx"), "utf-8");
    // The refresh that follows every write reads the standing,
    // and the notice the office shows is the store's own words.
    expect(app).toContain("setSaveFailure(saveFailureStanding())");
    expect(app).toContain("saveFailure && saveFailure.firmId === activeFirmId");
    expect(app).toContain("? SAVE_FAILURE_NOTICE");
    const office = readFileSync(
      resolve(process.cwd(), "src/components/OfficeScreen.tsx"),
      "utf-8"
    );
    expect(office).toContain('className="office-save-notice" role="alert"');
    expect(office).toContain("{saveFailureMessage}");
  });
});

describe("Stocks Dynasty Decisions Sweep (Dec 30, 2026) — the title screen carries the standing line", () => {
  /** Stands the store's storage with its writer broken, quota-style, for one test's span. */
  function withBrokenWriter(run: () => void): void {
    const original = storage.setItem.bind(storage);
    storage.setItem = () => {
      throw new Error("QuotaExceededError");
    };
    try {
      run();
    } finally {
      storage.setItem = original;
    }
  }

  const noop = () => undefined;

  /** Renders the title screen as the app seats it, with the words the standing hands it. */
  function renderTitle(
    saveFailureMessage: string | null,
    savedGame: GameState
  ): string {
    return renderToStaticMarkup(
      createElement(TitleScreen, {
        savedGame,
        saveFailureMessage,
        saturdayCount: centuryData.dates.length,
        onStartNew: noop,
        onContinueSaved: noop,
        onOpenFirms: noop,
        onOpenSettings: noop,
      })
    );
  }

  it("stands the line on the title screen after a failed Save and Quit write, and clears it when a later write lands", () => {
    const firm = foundFirm("Title Line Firm");
    const id = newFirmId();
    // The firm stands in the book on a landed write, the
    // standing clear, and the title stands without the line.
    expect(writeFirmRecord(id, firm)).not.toBeNull();
    expect(saveFailureStanding()).toBeNull();
    expect(renderTitle(null, firm)).not.toContain("title-save-notice");

    // The Save and Quit road, walked as the app walks it: the
    // closing write (handleSaveAndQuit's own call), the book
    // refresh that reads the standing after it, and the title
    // screen seated with what the standing hands it — with
    // the writer broken, quota-style, so the closing write
    // fails on the road to the title.
    withBrokenWriter(() => {
      expect(writeFirmRecord(id, firm)).toBeNull();
    });
    const standing = saveFailureStanding();
    expect(standing?.firmId).toBe(id);
    const atTitle = renderTitle(
      standing ? SAVE_FAILURE_NOTICE : null,
      firm
    );
    expect(atTitle).toContain('class="title-save-notice"');
    expect(atTitle).toContain('role="alert"');
    expect(atTitle).toContain("could not be saved just now");

    // A later write lands: the standing clears entire, and
    // the title stands without the line — no stale warning.
    expect(writeFirmRecord(id, firm)).not.toBeNull();
    expect(saveFailureStanding()).toBeNull();
    expect(renderTitle(null, firm)).not.toContain("title-save-notice");
  });

  it("wires the title branch to the standing, in the store's own words", () => {
    const app = readFileSync(resolve(process.cwd(), "src/App.tsx"), "utf-8");
    // The title branch hands the title the standing's own
    // notice while a failure stands, and nothing when it
    // clears — the same words the office speaks.
    expect(app).toContain(
      "saveFailureMessage={saveFailure ? SAVE_FAILURE_NOTICE : null}"
    );
    const title = readFileSync(
      resolve(process.cwd(), "src/components/TitleScreen.tsx"),
      "utf-8"
    );
    expect(title).toContain('className="title-save-notice" role="alert"');
    expect(title).toContain("{saveFailureMessage}");
  });
});

describe("Stocks Dynasty — Decision 253's letter: the pack sequence carried and checked (Gregory's ruling, Dec 28, 2026)", () => {
  it("seats the founding morning's sequence at the founding, and grows it at the changeover step", () => {
    const founded = foundFirm("Sequence House");
    expect(founded.packSequence).toEqual(["pack-trial-era1"]);
    expect(packSequenceForDate(centuryData, "1926-01-02")).toEqual([
      "pack-trial-era1",
    ]);
    expect(packSequenceForDate(centuryData, "1950-06-03")).toEqual([
      "pack-trial-era1",
      "pack-trial-era2",
      "pack-trial-era3",
    ]);
    // The last Saturday of Era 1 steps into Era 2's first
    // morning, and the carried run grows by the incoming pack.
    const atSeam: GameState = {
      ...founded,
      currentDate: "1936-12-26",
      previousDate: "1936-12-19",
      dateIndex: centuryData.dates.indexOf("1936-12-26"),
    };
    const stepped = advanceOneWeek(centuryData, atSeam);
    expect(stepped.state.currentDate).toBe("1937-01-02");
    expect(stepped.state.packSequence).toEqual([
      "pack-trial-era1",
      "pack-trial-era2",
    ]);
  });

  it("seats a pre-build save's sequence at the door, derived from its own date — and moves nothing else", () => {
    const founded = foundFirm("Old Save House");
    const { packSequence: _carried, ...stripped } = founded;
    expect(_carried).toEqual(["pack-trial-era1"]);
    const oldSave = stripped as GameState;
    const seated = ensureFullGameBooks(centuryData, oldSave);
    expect(seated.packSequence).toEqual(["pack-trial-era1"]);
    // Byte-careful: apart from the field the ruling adds, the
    // door's output is the save it was handed, field for field.
    const { packSequence: _seated, ...seatedRest } = seated;
    expect(seatedRest).toEqual(oldSave);

    // A pre-build save standing deeper in the century gains
    // exactly the sequence its date implies — no pack more,
    // no pack less.
    const deepSave: GameState = {
      ...oldSave,
      currentDate: "1950-06-03",
      dateIndex: 0,
    };
    const seatedDeep = ensureFullGameBooks(centuryData, deepSave);
    expect(seatedDeep.packSequence).toEqual([
      "pack-trial-era1",
      "pack-trial-era2",
      "pack-trial-era3",
    ]);
    expect(seatedDeep.currentDate).toBe("1950-06-03");
  });

  it("checks the carried sequence at the restore: agreement passes, disagreement is refused in the open", () => {
    const founded = foundFirm("Checked House");
    // A save of this build, carrying its morning's sequence,
    // passes.
    expect(checkPackSequence(centuryData, founded).ok).toBe(true);
    // A save carrying no sequence — every save written before
    // this build — passes, and gains its sequence at the door.
    const { packSequence: _none, ...noSequence } = founded;
    expect(
      checkPackSequence(centuryData, noSequence as GameState).ok
    ).toBe(true);
    // A save of another data set's chain, standing on the
    // same morning, is refused in plain words.
    const otherSet: GameState = {
      ...founded,
      packSequence: ["pack-real-era1"],
    };
    const refused = checkPackSequence(centuryData, otherSet);
    expect(refused.ok).toBe(false);
    if (!refused.ok) {
      expect(refused.message).toContain("different run of the century's packs");
    }
    // A sequence longer than its own morning implies — a run
    // of packs the save's date has not reached — is refused
    // the same way, as is one that stops short.
    const ahead: GameState = {
      ...founded,
      packSequence: ["pack-trial-era1", "pack-trial-era2"],
    };
    expect(checkPackSequence(centuryData, ahead).ok).toBe(false);
    const deep = ensureFullGameBooks(centuryData, {
      ...(noSequence as GameState),
      currentDate: "1950-06-03",
      dateIndex: 0,
    });
    expect(deep.packSequence).toHaveLength(3);
    const short: GameState = { ...deep, packSequence: ["pack-trial-era1"] };
    expect(checkPackSequence(centuryData, short).ok).toBe(false);
    // And the App's opening reads the check before the door:
    // the refusal stands between the book and the office.
    const app = readFileSync(resolve(process.cwd(), "src/App.tsx"), "utf-8");
    expect(app).toContain("checkPackSequence(data, record.state)");
    expect(app).toContain("showToast(sequenceCheck.message)");
  });
});
