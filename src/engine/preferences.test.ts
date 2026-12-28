import { beforeEach, describe, expect, it } from "vitest";
import {
  loadAutosaveMode,
  loadLinkOpenMode,
  loadSoundMuted,
  saveAutosaveMode,
  saveLinkOpenMode,
  saveSoundMuted,
} from "./preferences";

/**
 * The app's preferences (Step 12), completed at the bug sweep
 * of Dec 28, 2026: the sound standing persists beside the
 * autosave cadence and the link destination, in the one record,
 * no choice's write erasing another's.
 */

/** An in-memory stand-in for the Web Storage the store writes to (the saves suite's own form). */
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

beforeEach(() => {
  storage.clear();
});

describe("Stocks Dynasty — the preferences record", () => {
  it("stands sound on where no choice has ever been written, and keeps the choice once made", () => {
    expect(loadSoundMuted()).toBe(false);
    saveSoundMuted(true);
    expect(loadSoundMuted()).toBe(true);
    saveSoundMuted(false);
    expect(loadSoundMuted()).toBe(false);
  });

  it("keeps every standing choice in the one record: a write for one erases none", () => {
    saveAutosaveMode("never");
    saveLinkOpenMode("inGameViewer");
    saveSoundMuted(true);
    expect(loadAutosaveMode()).toBe("never");
    expect(loadLinkOpenMode()).toBe("inGameViewer");
    expect(loadSoundMuted()).toBe(true);
    saveSoundMuted(false);
    expect(loadAutosaveMode()).toBe("never");
    expect(loadLinkOpenMode()).toBe("inGameViewer");
  });
});
