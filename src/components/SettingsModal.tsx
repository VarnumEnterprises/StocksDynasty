import React from "react";
import type { EncyclopediaForesightMode } from "../engine/encyclopedia";
import {
  AUTOSAVE_MODES,
  LINK_OPEN_MODES,
  type AutosaveMode,
  type LinkOpenMode,
} from "../engine/preferences";
import { useDialogFocus } from "./useDialogFocus";

/**
 * The Settings page (Step 12 — Saves and Settings; register
 * row R40), carrying the approved sections of Mockup 16 (v3)
 * as the Flutter reference line built them (settings.dart):
 * Links, Sound, Reading and Motion, Play, and Saving, with
 * The Encyclopedia standing with them since the 0.16.x line —
 * the player's foresight standing of Decision 247, seated here
 * at last on the same preference key and the same setter it
 * has always used (Step 11's deferred move, landed).
 *
 * Links is real: the link destination choice of Decision 57,
 * persisted in the app preferences. Saving is real: the
 * Autosave cadence of Decision 80, in the player's own terms,
 * persisted in the same preferences and honored by every open
 * firm. The Encyclopedia is real: the standing choice itself,
 * moved from the contents surface that carried it for a step.
 * Sound carries this build's standing sound switch — the same
 * standing the office rail toggles, one switch in two seats.
 * Reading and Motion and Play carry no control and promise
 * none: their notes state the standing facts — text size and
 * Reduce Motion are the device's own settings, honored by the
 * game (Decision 106), and the Game Speed pair stands on the
 * office's Advance control, where its seat is named.
 */

interface SettingsModalProps {
  autosaveMode: AutosaveMode;
  onChooseAutosaveMode: (mode: AutosaveMode) => void;
  linkOpenMode: LinkOpenMode;
  onChooseLinkOpenMode: (mode: LinkOpenMode) => void;
  foresightMode: EncyclopediaForesightMode;
  onChangeForesightMode: (mode: EncyclopediaForesightMode) => void;
  muted: boolean;
  onToggleMute: () => void;
  onClose: () => void;
}

const OptionPlaque: React.FC<{
  label: string;
  selected: boolean;
  onChoose: () => void;
}> = ({ label, selected, onChoose }) => (
  <button
    type="button"
    className={`settings-plaque ${selected ? "selected" : ""}`}
    aria-pressed={selected}
    onClick={onChoose}
  >
    {selected && (
      <span className="settings-check-dot" aria-hidden="true">
        ✓
      </span>
    )}
    {label}
  </button>
);

const Section: React.FC<{
  heading: string;
  label?: string;
  note: string;
  children?: React.ReactNode;
}> = ({ heading, label, note, children }) => (
  <section className="settings-section">
    <h3 className="settings-heading">{heading}</h3>
    <div className="settings-rule" aria-hidden="true" />
    {label && <div className="settings-label">{label}</div>}
    {children}
    <p className="settings-note">{note}</p>
  </section>
);

export const SettingsModal: React.FC<SettingsModalProps> = ({
  autosaveMode,
  onChooseAutosaveMode,
  linkOpenMode,
  onChooseLinkOpenMode,
  foresightMode,
  onChangeForesightMode,
  muted,
  onToggleMute,
  onClose,
}) => {
  const dialogRef = useDialogFocus<HTMLDivElement>();
  return (
    <div
      ref={dialogRef}
      tabIndex={-1}
      className="modal-backdrop"
      role="dialog"
      aria-modal="true"
      aria-labelledby="settings-title"
    >
      <div className="modal-sheet narrow">
        <div className="modal-header">
          <h2 id="settings-title">Settings</h2>
          <button
            type="button"
            className="modal-close-btn"
            onClick={onClose}
            aria-label="Close Settings"
          >
            ✕
          </button>
        </div>
        <div className="modal-body">
          <Section
            heading="Links"
            label="Open Links In"
            note="Default Browser is the standard the game ships with. The choice governs the game's citation and source links — the encyclopedia's source lists and the company citations among them — and the title screen footer's links alike: the project, Varnum Enterprises, and the license name open under the same choice, the license itself always in the game's own view."
          >
            <div
              className="pill-group"
              role="group"
              aria-label="Open links in"
            >
              {LINK_OPEN_MODES.map(({ mode, label }) => (
                <OptionPlaque
                  key={mode}
                  label={label}
                  selected={linkOpenMode === mode}
                  onChoose={() => onChooseLinkOpenMode(mode)}
                />
              ))}
            </div>
          </Section>

          <Section
            heading="Sound"
            label="Office Sound"
            note="Period sounds play in the office. The same switch stands on the office rail, beside the Inner Circle door."
          >
            <div className="pill-group" role="group" aria-label="Office sound">
              <OptionPlaque
                label="Sound On"
                selected={!muted}
                onChoose={() => {
                  if (muted) onToggleMute();
                }}
              />
              <OptionPlaque
                label="Sound Off"
                selected={muted}
                onChoose={() => {
                  if (!muted) onToggleMute();
                }}
              />
            </div>
          </Section>

          <Section
            heading="Reading and Motion"
            note="Text Size follows your device setting, and the game honors it on every page. Reduce Motion follows your device setting too: with it on, page changes are instant — nothing slides or fades."
          />

          <Section
            heading="Play"
            note="Game Speed: Weekly is the normal pace. Monthly is the fast pace. The speed is set in the office, on the Advance control, where the Game Speed pair stands beside the clock and the calendar."
          />

          <Section
            heading="Saving"
            label="Autosave"
            note="Each Turn is the standard the game ships with. Under Every 15 Minutes and Never, the Save and Quit door at the office exit is what records the firm."
          >
            <div className="pill-group" role="group" aria-label="Autosave">
              {AUTOSAVE_MODES.map(({ mode, label }) => (
                <OptionPlaque
                  key={mode}
                  label={label}
                  selected={autosaveMode === mode}
                  onChoose={() => onChooseAutosaveMode(mode)}
                />
              ))}
            </div>
          </Section>

          <Section
            heading="The Encyclopedia"
            label="Advantage-Bearing Entries"
            note="No knowledge in the encyclopedia is gated by era: every entry stands open in every era. The one exception is an entry carrying knowledge that would give a player an unfair advantage read early. Timed is the standard the game ships with: those entries appear at their era. Under All at Once, they stand open from the start."
          >
            <div
              className="pill-group"
              role="group"
              aria-label="Encyclopedia foresight standing"
            >
              <OptionPlaque
                label="Timed"
                selected={foresightMode === "timed"}
                onChoose={() => onChangeForesightMode("timed")}
              />
              <OptionPlaque
                label="All at Once"
                selected={foresightMode === "allAtOnce"}
                onChoose={() => onChangeForesightMode("allAtOnce")}
              />
            </div>
          </Section>
        </div>
      </div>
    </div>
  );
};
