// Stocks Dynasty — saving: the firm book (Step 12 — Saves and
// Settings; register row R39; Decisions 27 and 80).
//
// The port of the Flutter reference line's save store
// (app-wiring/lib/saves.dart, SAVE-BUILD-2026-12-07) into this
// build's storage form. Where the reference keeps one file per
// firm in the app's documents folder, this build keeps one
// localStorage entry per firm under its own key, holding one
// record: the firm's id, the moment of the record's last write,
// and the firm's save entire. One entry per firm means one
// firm's write can never tear another firm's record, and
// removing a firm is removing its entry. The GameState itself
// is never reshaped by the store: the id and the stamp are the
// book's own bookkeeping, standing outside the save exactly as
// the reference's firmID is the file's name, so every save the
// earlier builds wrote passes the save door
// (ensureFullGameBooks) exactly as it always has — no field
// added, no cent moved.
//
// The single slot the game kept before this step
// (stocks_dynasty_era1_save_v1) is adopted into the book at the
// first reading: a save standing there in readable form enters
// the book under a fresh id and the slot is cleared; a slot
// whose contents cannot be read is left untouched and stands
// in the book's unreadable list, named by its key — the
// reference's rule that an unreadable save is reported, never
// silently dropped, never deleted.
//
// Portability is the record's own file form: a firm exports as
// one JSON document (the envelope below) and imports back from
// that document or from a bare save, through the same shape
// check every load passes. An imported envelope carrying an id
// that already stands in the book replaces that record — the
// upsert of the Swift reference library; any other import takes
// a fresh id of this book's minting.
//
// A write that fails is no longer swallowed (Step 12's pair,
// part two): it stands on the save-failure record below, in
// plain reach of the office, until a write lands. The store's
// retry discipline — the next turn's write tries again — is
// exactly as it stood; only the silence is retired.

import type { GameState } from "./types";

/** One firm as the book holds it: its id, its last write's moment, and its save. */
export interface SavedFirmRecord {
  id: string;
  /** ISO 8601 timestamp of the record's last write — the standing the book orders by. */
  savedAt: string;
  state: GameState;
}

/** A book entry that stands in storage but could not be read as a save. */
export interface UnreadableSaveRecord {
  /** The storage key the entry stands under — its name in the book. */
  key: string;
  /** The record's saved-at stamp where its envelope could be read; null where nothing could. */
  savedAt: string | null;
}

/** The whole book, as the store reads it: every firm that decoded, most recently saved first, and every entry that did not. */
export interface FirmBook {
  firms: SavedFirmRecord[];
  unreadable: UnreadableSaveRecord[];
}

const FIRM_KEY_PREFIX = "stocks_dynasty_firm_v1:";
const LEGACY_SAVE_KEY = "stocks_dynasty_era1_save_v1";
const EXPORT_KIND = "stocks-dynasty-firm-save";
const FIRM_ID_FORM = /^firm-[0-9a-f]{16}$/;

/**
 * A fresh firm identifier: filesystem- and key-safe, unique to
 * the founding, and never reused, so two firms can never share
 * a record — the reference's newFirmID, in this build's minting
 * (platform entropy where it stands, the clock and Math.random
 * behind it).
 */
export function newFirmId(): string {
  let hi = 0;
  let lo = 0;
  try {
    const words = new Uint32Array(2);
    crypto.getRandomValues(words);
    hi = words[0] ?? 0;
    lo = words[1] ?? 0;
  } catch {
    hi = 0;
    lo = 0;
  }
  const micros = Date.now() * 1000;
  hi = (hi ^ micros ^ Math.floor(Math.random() * 0x7fffffff)) >>> 0;
  lo =
    (lo ^ (micros >>> 8) ^ Math.floor(Math.random() * 0x7fffffff)) >>> 0;
  const hex = (value: number) => value.toString(16).padStart(8, "0");
  return `firm-${hex(hi)}${hex(lo)}`;
}

/**
 * The shape check every load passes — the check the retired
 * single-slot loader kept: a first-schema save carrying its
 * firm name, its morning, and its cash. A value failing it is
 * not a save this build can open, whatever else it carries.
 */
export function isSaveStateShape(value: unknown): value is GameState {
  if (typeof value !== "object" || value === null) return false;
  const parsed = value as Partial<GameState>;
  return (
    parsed.schemaVersion === 1 &&
    typeof parsed.firmName === "string" &&
    typeof parsed.currentDate === "string" &&
    typeof parsed.cashCents === "number"
  );
}

interface FirmEnvelope {
  id: string;
  savedAt: string;
  state: GameState;
}

function parseEnvelope(raw: string | null): FirmEnvelope | null {
  if (!raw) return null;
  try {
    const parsed = JSON.parse(raw) as Partial<FirmEnvelope> | null;
    if (
      parsed &&
      typeof parsed.id === "string" &&
      typeof parsed.savedAt === "string" &&
      isSaveStateShape(parsed.state)
    ) {
      return parsed as FirmEnvelope;
    }
    return null;
  } catch {
    return null;
  }
}

/** The saved-at stamp of an unreadable entry, where its envelope's stamp alone could be read. */
function unreadableStamp(raw: string | null): string | null {
  if (!raw) return null;
  try {
    const parsed = JSON.parse(raw) as { savedAt?: unknown } | null;
    return parsed && typeof parsed.savedAt === "string"
      ? parsed.savedAt
      : null;
  } catch {
    return null;
  }
}

/**
 * Adopts the retired single slot into the book, once: a save
 * standing there in readable form is written into the book
 * under a fresh id — stamped with the adoption moment, the only
 * honest stamp it can carry, the slot carrying none — and the
 * slot is cleared, so the firm stands in the book once. A slot
 * whose contents cannot be read is left exactly as it stands;
 * listFirmBook names it among the unreadable.
 */
export function adoptLegacySaveIfStanding(): void {
  try {
    const raw = localStorage.getItem(LEGACY_SAVE_KEY);
    if (raw === null) return;
    let parsed: unknown = null;
    try {
      parsed = JSON.parse(raw);
    } catch {
      parsed = null;
    }
    if (!isSaveStateShape(parsed)) return;
    writeFirmRecord(newFirmId(), parsed);
    localStorage.removeItem(LEGACY_SAVE_KEY);
  } catch {
    // Storage errors in restricted contexts leave the slot
    // standing; the next reading tries the adoption again.
  }
}

/**
 * The standing word of the last write (Step 12's pair, part
 * two; Gregory's commission, Dec 28, 2026): the firm whose
 * record a write last failed for, and the moment of that
 * failure — or null where the last write landed, or none has
 * been tried. Step 12's store swallowed a failed write entire
 * (its named gap): the write returned null, the next turn's
 * write tried again, and the player was never told. The retry
 * discipline stands unchanged; what changes is that the
 * failure now stands on this record, beside the store in the
 * manner of the app's other standing records (the encyclopedia's
 * standing book, the standing link choice) — no field rides in
 * any firm's save, and the success path writes exactly the
 * record it always wrote. The office reads the standing after
 * every write and speaks it in plain words while it stands;
 * the next write that lands clears it — no stale warning.
 */
export interface SaveFailureStanding {
  /** The firm the failed write was for. */
  firmId: string;
  /** ISO 8601 timestamp of the failed write. */
  failedAt: string;
}

let standingSaveFailure: SaveFailureStanding | null = null;

/** The last write's standing: the failure it left, or null where it landed (or none has been tried). */
export function saveFailureStanding(): SaveFailureStanding | null {
  return standingSaveFailure;
}

/** The plain words the office speaks while a save failure stands (Decision 80's cadence is untouched by them). */
export const SAVE_FAILURE_NOTICE =
  "Your firm could not be saved just now. The game will keep trying, and the last save that landed still stands in the book.";

/**
 * Writes one firm's record under its id, stamped with the
 * moment of the write, and returns the record as written.
 * A failed write returns null and leaves the standing record
 * as it was — the store never throws into the pages — and the
 * failure stands on the save-failure record above for the
 * office to speak, until a write lands and clears it.
 */
export function writeFirmRecord(
  id: string,
  state: GameState
): SavedFirmRecord | null {
  const record: SavedFirmRecord = {
    id,
    savedAt: new Date().toISOString(),
    state,
  };
  try {
    localStorage.setItem(FIRM_KEY_PREFIX + id, JSON.stringify(record));
    standingSaveFailure = null;
    return record;
  } catch {
    // Storage quota errors in restricted contexts; the next
    // turn's write tries again, as the standing saves did —
    // and the failure stands on the record, no longer silent.
    standingSaveFailure = { firmId: id, failedAt: record.savedAt };
    return null;
  }
}

/** Reads one firm's record back by id, or null where none stands or it cannot be read as a save. */
export function readFirmRecord(id: string): SavedFirmRecord | null {
  try {
    const envelope = parseEnvelope(
      localStorage.getItem(FIRM_KEY_PREFIX + id)
    );
    return envelope
      ? { id: envelope.id, savedAt: envelope.savedAt, state: envelope.state }
      : null;
  } catch {
    return null;
  }
}

/** Removes one firm's record from the book. The record is gone for good; the surfaces ask first. */
export function deleteFirmRecord(id: string): void {
  try {
    localStorage.removeItem(FIRM_KEY_PREFIX + id);
  } catch {
    // Ignore storage errors in restricted contexts.
  }
}

/**
 * Reads the whole book: the legacy slot adopted first, then
 * every firm entry decoded and ordered most recently saved
 * first (the id as the tiebreak, as the reference orders by
 * name behind the time), and every entry that could not be
 * read as a save standing in the unreadable list — reported,
 * never silently dropped, never deleted.
 */
export function listFirmBook(): FirmBook {
  adoptLegacySaveIfStanding();
  const firms: SavedFirmRecord[] = [];
  const unreadable: UnreadableSaveRecord[] = [];
  try {
    for (let i = 0; i < localStorage.length; i += 1) {
      const key = localStorage.key(i);
      if (!key) continue;
      if (key === LEGACY_SAVE_KEY) {
        // Still standing after the adoption attempt: its
        // contents could not be read. Left untouched, named.
        unreadable.push({ key, savedAt: null });
        continue;
      }
      if (!key.startsWith(FIRM_KEY_PREFIX)) continue;
      const raw = localStorage.getItem(key);
      const envelope = parseEnvelope(raw);
      if (envelope) {
        firms.push({
          id: envelope.id,
          savedAt: envelope.savedAt,
          state: envelope.state,
        });
      } else {
        unreadable.push({ key, savedAt: unreadableStamp(raw) });
      }
    }
  } catch {
    // A storage that cannot be listed reads as an empty book;
    // nothing is written or discarded on the failure.
  }
  firms.sort((a, b) =>
    a.savedAt === b.savedAt
      ? a.id.localeCompare(b.id)
      : a.savedAt < b.savedAt
        ? 1
        : -1
  );
  return { firms, unreadable };
}

/** The most recently saved firm in the book — Continue's firm — or null where the book holds none. */
export function mostRecentFirm(): SavedFirmRecord | null {
  return listFirmBook().firms[0] ?? null;
}

/**
 * The firm's portable form: one JSON document carrying the
 * export kind, the record's id and stamp, and the save entire
 * — the document importFirmSave reads back.
 */
export function exportFirmSave(record: SavedFirmRecord): string {
  return JSON.stringify(
    {
      kind: EXPORT_KIND,
      version: 1,
      id: record.id,
      savedAt: record.savedAt,
      state: record.state,
    },
    null,
    2
  );
}

export type ImportFirmResult =
  | { ok: true; record: SavedFirmRecord }
  | { ok: false; message: string };

/**
 * Reads a portable document back into the book. Two forms are
 * accepted: this build's own export envelope, and a bare save
 * (the form the retired slot and the reference's files carry —
 * one save, nothing around it). Both pass the standing shape
 * check; anything else is refused in plain words and nothing
 * is written. An envelope whose id is one of this book's own
 * minting and already stands in the book replaces that record
 * (the reference library's upsert); every other import takes a
 * fresh id, so an imported firm can never silently overwrite
 * a firm it is not. The save enters the book exactly as the
 * document carries it — the save door seats it at its opening,
 * as it seats every load, and no cent moves here.
 */
export function importFirmSave(text: string): ImportFirmResult {
  let parsed: unknown;
  try {
    parsed = JSON.parse(text);
  } catch {
    return {
      ok: false,
      message: "That file could not be read as a saved firm.",
    };
  }
  if (typeof parsed !== "object" || parsed === null) {
    return {
      ok: false,
      message: "That file could not be read as a saved firm.",
    };
  }
  const envelope = parsed as {
    kind?: unknown;
    id?: unknown;
    state?: unknown;
  };
  if (envelope.kind === EXPORT_KIND) {
    if (!isSaveStateShape(envelope.state)) {
      return {
        ok: false,
        message:
          "That file names a saved firm, but the save inside it could not be read.",
      };
    }
    const carriedId =
      typeof envelope.id === "string" && FIRM_ID_FORM.test(envelope.id)
        ? envelope.id
        : null;
    const id =
      carriedId !== null && readFirmRecord(carriedId) !== null
        ? carriedId
        : newFirmId();
    const record = writeFirmRecord(id, envelope.state);
    return record
      ? { ok: true, record }
      : {
          ok: false,
          message: "The firm could not be written into the book just now.",
        };
  }
  if (isSaveStateShape(parsed)) {
    const record = writeFirmRecord(newFirmId(), parsed);
    return record
      ? { ok: true, record }
      : {
          ok: false,
          message: "The firm could not be written into the book just now.",
        };
  }
  return {
    ok: false,
    message: "That file does not carry a saved firm this game can open.",
  };
}
