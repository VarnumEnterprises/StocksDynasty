// Stocks Dynasty — the app's own small preferences
// (Step 12 — Saves and Settings; register row R40).
//
// The port of the Flutter reference line's AppPreferences
// (app-wiring/lib/saves.dart) into this build's storage form:
// one small record kept apart from the firm book, read and
// written as one map of values, so a write for one choice never
// erases another. It carries the autosave cadence (Decision 80),
// the link destination choice (Decision 57), and the sound
// standing — player-facing records about how the app treats
// the player, none of them game data, so none of them rides in
// a firm's save.
//
// The encyclopedia foresight standing (Decision 247) is NOT
// carried here: it stands under its own key beside the save,
// on the standing loader and setter of Step 11
// (engine/encyclopedia.ts), and the Settings surface reads it
// through them — the move of its seat to Settings changed no
// key and no setter.
//
// A preferences record that cannot be read is not game data:
// the readers fall back to the shipped standards — Each Turn,
// and the Default Browser — and the next choice the player
// makes writes a clean record.

/** The autosave cadence of Decision 80, in the player's own terms, as approved in Mockup 16 (v3). */
export type AutosaveMode = "eachTurn" | "every15Minutes" | "never";

export const AUTOSAVE_MODES: readonly {
  mode: AutosaveMode;
  label: string;
}[] = [
  { mode: "eachTurn", label: "Each Turn" },
  { mode: "every15Minutes", label: "Every 15 Minutes" },
  { mode: "never", label: "Never" },
];

/** Where links open, the player's choice under Decision 57. */
export type LinkOpenMode = "defaultBrowser" | "inGameViewer";

export const LINK_OPEN_MODES: readonly {
  mode: LinkOpenMode;
  label: string;
}[] = [
  { mode: "defaultBrowser", label: "Default Browser" },
  { mode: "inGameViewer", label: "In-Game Viewer" },
];

const PREFERENCES_KEY = "stocks_dynasty_preferences_v1";

type PreferenceValues = Record<string, unknown>;

/** The whole preferences map, read as one: an absent or unreadable record stands as an empty map. */
function readPreferenceValues(): PreferenceValues {
  try {
    const raw = localStorage.getItem(PREFERENCES_KEY);
    if (!raw) return {};
    const parsed = JSON.parse(raw) as unknown;
    if (typeof parsed === "object" && parsed !== null) {
      return parsed as PreferenceValues;
    }
    return {};
  } catch {
    return {};
  }
}

/** Writes the whole map, the store's way: one record, every standing choice kept. */
function writePreferenceValues(values: PreferenceValues): void {
  try {
    localStorage.setItem(PREFERENCES_KEY, JSON.stringify(values));
  } catch {
    // Ignore storage errors in restricted contexts; the choice
    // stands for the visit, as the standing save functions do.
  }
}

/** The player's autosave cadence, Each Turn until they choose otherwise on the Settings page. */
export function loadAutosaveMode(): AutosaveMode {
  const value = readPreferenceValues()["autosaveMode"];
  return value === "every15Minutes" || value === "never"
    ? value
    : "eachTurn";
}

/** Records the player's cadence choice, keeping every other record standing. */
export function saveAutosaveMode(mode: AutosaveMode): void {
  const values = readPreferenceValues();
  values["autosaveMode"] = mode;
  writePreferenceValues(values);
}

/** The player's link destination choice (Decision 57), the Default Browser until they choose otherwise. */
export function loadLinkOpenMode(): LinkOpenMode {
  const value = readPreferenceValues()["linkOpenMode"];
  return value === "inGameViewer" ? "inGameViewer" : "defaultBrowser";
}

/** Records the player's link destination choice, keeping every other record standing. */
export function saveLinkOpenMode(mode: LinkOpenMode): void {
  const values = readPreferenceValues();
  values["linkOpenMode"] = mode;
  writePreferenceValues(values);
}

/**
 * The player's sound standing: the office's sound stands ON
 * until the player turns it off on the Settings page, and the
 * choice persists beside the cadence and the link destination
 * (bug sweep, Dec 28, 2026 — sound was the one Settings choice
 * that stood for the visit alone, and a player who turned it
 * off was greeted by it again at the next visit).
 */
export function loadSoundMuted(): boolean {
  return readPreferenceValues()["soundMuted"] === true;
}

/** Records the player's sound choice, keeping every other record standing. */
export function saveSoundMuted(muted: boolean): void {
  const values = readPreferenceValues();
  values["soundMuted"] = muted;
  writePreferenceValues(values);
}
