import { describe, expect, it } from "vitest";
import { readFileSync } from "node:fs";
import { join } from "node:path";

/**
 * The bug sweep of Dec 28, 2026 — the surfaces (findings
 * 8–17), proven in the suite's standing form for the component
 * layer: source-and-wiring proof, as the accessibility gate
 * reads the layer. Each assertion names the defect it stands
 * against, so a regression of the same shape fails here.
 */

const root = process.cwd();
const read = (path: string) => readFileSync(join(root, path), "utf8");

const appTsx = read("src/App.tsx");
const officeTsx = read("src/components/OfficeScreen.tsx");
const drawerTsx = read("src/components/overlays/AssistantDrawer.tsx");
const tradeTsx = read("src/components/modals/TradeModal.tsx");
const ledgerTsx = read("src/components/modals/LedgerModal.tsx");
const titleTsx = read("src/components/TitleScreen.tsx");
const citationTsx = read("src/components/CitationLink.tsx");
const characterTsx = read("src/components/overlays/CharacterLifeModal.tsx");
const focusHookTs = read("src/components/useDialogFocus.ts");

/** The source from a marker to the end of its statement. */
function block(source: string, marker: string, terminator = ";"): string {
  const start = source.indexOf(marker);
  expect(start).toBeGreaterThanOrEqual(0);
  const end = source.indexOf(terminator, start);
  return source.slice(start, end + terminator.length);
}

/** The source between two markers, for a whole function body. */
function between(source: string, from: string, to: string): string {
  const start = source.indexOf(from);
  expect(start).toBeGreaterThanOrEqual(0);
  const end = source.indexOf(to, start);
  expect(end).toBeGreaterThan(start);
  return source.slice(start, end);
}

describe("Bug sweep (Dec 28, 2026) — the surfaces", () => {
  it("finding 8: the office keyboard stands down while Settings stands open", () => {
    const overlay = block(appTsx, "const hasActiveOverlay");
    expect(overlay).toContain("settingsOpen");
  });

  it("finding 9: every modal surface keeps the one focus discipline", () => {
    // The discipline itself: focus in at the opening, Tab held
    // within, focus returned to the opening door at the close.
    expect(focusHookTs).toContain('event.key !== "Tab"');
    expect(focusHookTs).toContain("opener.focus()");
    for (const source of [
      read("src/components/overlays/DeskFolioShell.tsx"),
      read("src/components/modals/MorningPaperModal.tsx"),
      read("src/components/SettingsModal.tsx"),
      characterTsx,
      citationTsx,
      read("src/components/FirmsScreen.tsx"),
    ]) {
      expect(source).toContain("useDialogFocus");
    }
  });

  it("finding 10: the payroll lines read the roster and the pay rule, never a constant", () => {
    expect(officeTsx).toContain("brokerPayRuleOn");
    expect(officeTsx).toContain("weeklySalaryBillCents");
    expect(officeTsx).not.toContain("$10.00 / wk");
    expect(drawerTsx).toContain("weeklySalaryBillCents");
    expect(drawerTsx).not.toContain("$10.00 / Saturday");
  });

  it("finding 11: the save-failure line is keyed to the firm on screen, and opening a firm re-reads the standing", () => {
    expect(appTsx).toContain("saveFailure.firmId === activeFirmId");
    expect(
      between(appTsx, "const openFirm", "const handleContinueSaved")
    ).toContain("refreshBook()");
  });

  it("finding 12: the quiet-weeks folio offers the assistant's standing portrait, not a creator whose work it cannot keep", () => {
    expect(characterTsx).toContain("pending && assistantDraft");
    expect(characterTsx).toContain("The standing assistant");
    // The rule sentence stands on both panels now — the head
    // broker's, where it always stood, and the assistant's.
    expect(characterTsx.split("and nowhere else.").length - 1).toBe(2);
  });

  it("finding 13: the title reads the Saturday count from the loaded packs", () => {
    expect(titleTsx).toContain("saturdayCount");
    expect(titleTsx).not.toContain("5,215");
    expect(appTsx).toContain("saturdayCount={data.dates.length}");
  });

  it("finding 14: the commission copy is era-true, keyed to the morning", () => {
    expect(tradeTsx).not.toContain("1924–1937");
    expect(tradeTsx).toContain("negotiatedRatesStanding");
    expect(drawerTsx).not.toContain("1924 to 1937");
    expect(drawerTsx).toContain("negotiatedRatesStanding");
    expect(drawerTsx).toContain("fixed until May 1, 1975");
  });

  it("finding 15: Escape closes the topmost surface — Settings in the app's layering, the destination view at its own hearing", () => {
    const escapeBlock = between(
      appTsx,
      "// Layered Escape closing",
      "const closeAllOverlays"
    );
    const settingsTier = escapeBlock.indexOf("settingsOpen");
    const drawerTier = escapeBlock.indexOf("activeDrawer !== null");
    expect(settingsTier).toBeGreaterThanOrEqual(0);
    expect(settingsTier).toBeLessThan(drawerTier);
    expect(citationTsx).toContain('addEventListener("keydown", onKeyDown, true)');
  });

  it("finding 16: the Cash Journal states its limit on its face", () => {
    expect(ledgerTsx).toContain("the newest 140 stand on this page");
    expect(ledgerTsx).toContain("state.history.slice(0, 140)");
  });

  it("finding 17: the sound choice seats from the preferences at the opening and is recorded at the toggle", () => {
    expect(appTsx).toContain("useState<boolean>(() => loadSoundMuted())");
    expect(block(appTsx, "const handleToggleMute", "};")).toContain(
      "saveSoundMuted(next)"
    );
    expect(appTsx).toContain("periodAudio.setMuted(loadSoundMuted())");
  });
});
