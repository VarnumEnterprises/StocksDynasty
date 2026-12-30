// Step 14 — Hardening Pair, Part A: the mechanical gate
// Decision 106 settles. The release gate gains the check the
// accessibility walk ruled: the test suite runs the
// text-contrast and labeled-tap-target guidelines over the
// core trading flows, so a failure of this class fails the
// gate from now on. This file is that check in this build's
// form — the suite's standing idiom is source-and-data proof,
// so the gate reads the stylesheet and the component sources
// and measures what the settlements name:
//
//   · every word- or figure-carrying color pair the ruling
//     names, computed at the WCAG contrast floor (4.5:1 for
//     text, 3:1 for the meter's figure fill against its
//     ground);
//   · the settlements' own tokens standing in the stylesheet
//     (the deep rust carrying the words, the deep brass in the
//     trust meter's fill, the one house focus style in the era
//     green at 2.5px, the selected row's 3px rule, the muted
//     lines at the passing shade);
//   · the core trading flow's tap targets clearing the 24px
//     floor of WCAG 2.5.8, the measure the Dec 11, 2026 audit
//     itself used, and the flow's controls carrying labels;
//   · the two live regions standing (a trade's result and a
//     step's report land in the office's standing live
//     region), and Reduce Motion standing as the device's
//     setting, wired live, with no in-game switch beside it.
//
// The bright rust (#C4502F) appears nowhere in these
// assertions as a carrier: the gate also proves it stands
// nowhere in the source at all.

import { describe, expect, it } from "vitest";
import { readFileSync, readdirSync, statSync } from "node:fs";
import { join } from "node:path";

const root = process.cwd();
const themeCss = readFileSync(join(root, "src/styles/theme.css"), "utf8");
const appTsx = readFileSync(join(root, "src/App.tsx"), "utf8");
const officeTsx = readFileSync(
  join(root, "src/components/OfficeScreen.tsx"),
  "utf8"
);
const tickerModalTsx = readFileSync(
  join(root, "src/components/modals/StockTickerModal.tsx"),
  "utf8"
);
// The Dec 29 surfaces (Bug Sweep 2, D-10): the gate reads them
// too, so their pairs and targets stand under the same floor.
const ledgerModalTsx = readFileSync(
  join(root, "src/components/modals/LedgerModal.tsx"),
  "utf8"
);
const assistantDrawerTsx = readFileSync(
  join(root, "src/components/overlays/AssistantDrawer.tsx"),
  "utf8"
);
const footerLinkTsx = readFileSync(
  join(root, "src/components/FooterLink.tsx"),
  "utf8"
);
const titleScreenTsx = readFileSync(
  join(root, "src/components/TitleScreen.tsx"),
  "utf8"
);
const morningPaperTsx = readFileSync(
  join(root, "src/components/modals/MorningPaperModal.tsx"),
  "utf8"
);
const deskLineBlockTsx = readFileSync(
  join(root, "src/components/overlays/DeskLineBlock.tsx"),
  "utf8"
);

// ---------- WCAG contrast arithmetic ----------

function hexToRgb(hex: string): [number, number, number] {
  const h = hex.replace("#", "");
  return [
    parseInt(h.slice(0, 2), 16),
    parseInt(h.slice(2, 4), 16),
    parseInt(h.slice(4, 6), 16),
  ];
}

function luminance([r, g, b]: [number, number, number]): number {
  const channel = (v: number) => {
    const s = v / 255;
    return s <= 0.03928 ? s / 12.92 : Math.pow((s + 0.055) / 1.055, 2.4);
  };
  return 0.2126 * channel(r) + 0.7152 * channel(g) + 0.0722 * channel(b);
}

function contrast(fgHex: string, bgHex: string): number {
  const l1 = luminance(hexToRgb(fgHex));
  const l2 = luminance(hexToRgb(bgHex));
  const [hi, lo] = l1 >= l2 ? [l1, l2] : [l2, l1];
  return (hi + 0.05) / (lo + 0.05);
}

// A foreground at an alpha over a ground, blended, then
// measured against that ground — the muted lines' measure.
function contrastAtAlpha(
  fgHex: string,
  alpha: number,
  bgHex: string
): number {
  const fg = hexToRgb(fgHex);
  const bg = hexToRgb(bgHex);
  const blended: [number, number, number] = [
    fg[0] * alpha + bg[0] * (1 - alpha),
    fg[1] * alpha + bg[1] * (1 - alpha),
    fg[2] * alpha + bg[2] * (1 - alpha),
  ];
  const l1 = luminance(blended);
  const l2 = luminance(bg);
  const [hi, lo] = l1 >= l2 ? [l1, l2] : [l2, l1];
  return (hi + 0.05) / (lo + 0.05);
}

// A foreground measured against a translucent layer blended
// over its ground — the title card's measure: its navy wash at
// 0.92 over the page's navy-deep.
function contrastOverLayer(
  fgHex: string,
  layerHex: string,
  alpha: number,
  groundHex: string
): number {
  const layer = hexToRgb(layerHex);
  const ground = hexToRgb(groundHex);
  const blended: [number, number, number] = [
    layer[0] * alpha + ground[0] * (1 - alpha),
    layer[1] * alpha + ground[1] * (1 - alpha),
    layer[2] * alpha + ground[2] * (1 - alpha),
  ];
  const l1 = luminance(hexToRgb(fgHex));
  const l2 = luminance(blended);
  const [hi, lo] = l1 >= l2 ? [l1, l2] : [l2, l1];
  return (hi + 0.05) / (lo + 0.05);
}

// ---------- Stylesheet reading ----------

// The declaration block of the first rule whose selector
// matches, so a token is proven where it stands, not anywhere.
function ruleBlock(selector: string): string {
  const escaped = selector.replace(/[.*+?^${}()|[\]\\]/g, "\\$&");
  const match = themeCss.match(new RegExp(`${escaped}\\s*\\{([^}]*)\\}`));
  if (!match || match[1] === undefined) {
    throw new Error(`rule not found in theme.css: ${selector}`);
  }
  return match[1];
}

// A target's standing height from its own declarations:
// vertical padding plus one line of its type at the serif's
// standing line height (1.3, named here so the arithmetic is
// checkable). The floor is WCAG 2.5.8's 24px, the audit's own
// measure.
function targetHeight(selector: string): number {
  const block = ruleBlock(selector);
  const padding = block.match(/padding:\s*([\d.]+)px(?:\s+([\d.]+)px)?/);
  if (!padding || padding[1] === undefined) {
    throw new Error(`no padding in rule: ${selector}`);
  }
  const vertical = parseFloat(padding[1]) * 2;
  const font = block.match(/font-size:\s*([\d.]+)rem/);
  const fontPx = font && font[1] !== undefined ? parseFloat(font[1]) * 16 : 16;
  return vertical + fontPx * 1.3;
}

describe("Step 14 — the accessibility gate (Decision 106)", () => {
  it("measures every word-carrying pair the ruling names at the floor", () => {
    const TEXT_FLOOR = 4.5;
    // The deep rust carries the words (F1, F2, F11): on the
    // cream page and on the cream paper.
    expect(contrast("#9E3B25", "#F4EBDD")).toBeGreaterThanOrEqual(TEXT_FLOOR);
    expect(contrast("#9E3B25", "#FAF4E8")).toBeGreaterThanOrEqual(TEXT_FLOOR);
    // The Sell plaque: white on the deep rust fill.
    expect(contrast("#FFFFFF", "#9E3B25")).toBeGreaterThanOrEqual(TEXT_FLOOR);
    // The Buy plaque beside it: white on the era green.
    expect(contrast("#FFFFFF", "#183F38")).toBeGreaterThanOrEqual(TEXT_FLOOR);
    // The calendar's month band: its cream word on the deep
    // rust band.
    expect(contrast("#FFF6EA", "#9E3B25")).toBeGreaterThanOrEqual(TEXT_FLOOR);
    // The fall figures and the loss figures, on the paper the
    // tables stand on.
    expect(contrast("#7C2923", "#FAF4E8")).toBeGreaterThanOrEqual(TEXT_FLOOR);
    expect(contrast("#165C43", "#FAF4E8")).toBeGreaterThanOrEqual(TEXT_FLOOR);
    // The muted ink of the secondary lines, in this build's
    // solid form, on the cream page.
    expect(contrast("#4B4A56", "#F4EBDD")).toBeGreaterThanOrEqual(TEXT_FLOOR);
    // The founding hint at its ruled shade, over the field's
    // own ground.
    expect(contrastAtAlpha("#1A1A24", 0.75, "#FFFDF8")).toBeGreaterThanOrEqual(
      TEXT_FLOOR
    );
    // The unchanged figure on the board, at its ruled shade
    // over the board's era green.
    expect(contrastAtAlpha("#F4EBDD", 0.75, "#183F38")).toBeGreaterThanOrEqual(
      TEXT_FLOOR
    );
    // The brass buttons' ink, on the gradient's darkest stop.
    expect(contrast("#141420", "#C69828")).toBeGreaterThanOrEqual(TEXT_FLOOR);
    // The trust word's steadiest shade, on the paper.
    expect(contrast("#8C6411", "#FAF4E8")).toBeGreaterThanOrEqual(TEXT_FLOOR);
    // The trust meter's fill is a figure, not a word: the
    // deep brass against the paper the meter stands on, at
    // the 3:1 figure floor.
    expect(contrast("#A87F22", "#FAF4E8")).toBeGreaterThanOrEqual(3);
  });

  it("finds the settlements standing in the stylesheet", () => {
    // The palette's red is the deep rust itself.
    expect(themeCss).toContain("--red: #9e3b25");
    // The Sell plaque's fill reads from it.
    expect(ruleBlock(".side-btn.active-sell")).toContain(
      "background: var(--red)"
    );
    // The month band stands in the deep rust under its word.
    expect(ruleBlock(".cal-month-band")).toContain("background: var(--red)");
    // The trust meter's fill is the deep brass, and no band
    // rule recolors a filled segment away from it.
    expect(ruleBlock(".trust-seg.filled")).toContain("background: #a87f22");
    expect(themeCss).not.toMatch(
      /\.trust-segments\.trust-\w+ \.trust-seg\.filled\s*\{[^}]*background/
    );
    // The selected board row: the 3px left rule in the full
    // era green over its faint wash.
    expect(ruleBlock(".ledger-table tr.selected-row")).toContain(
      "box-shadow: inset 3px 0 0 var(--green)"
    );
    // The unchanged figure stands at the passing shade.
    expect(ruleBlock(".chalk-flat")).toContain("0.75");
    // The founding hint stands at the passing shade.
    expect(ruleBlock(".text-input::placeholder")).toContain("0.75");
    // The one house focus style: the era green at 2.5px, and
    // the framed family's frame trading to the green with it.
    expect(themeCss).toContain("outline: 2.5px solid var(--green)");
    expect(themeCss).toMatch(
      /\.text-input:focus-visible\s*\{[^}]*border-color: var\(--green\)/
    );
    // The office doors keep their ruled equivalence: their
    // own focus mark, with the house outline not riding on it.
    // (The dedicated rule, not the doors' combined hover rule.)
    expect(themeCss).toMatch(
      /^\.hotspot-btn:focus-visible \{\s*outline: none;/m
    );
    // Reduce Motion's CSS honoring stands in both its forms:
    // the device's media setting and the game's own class.
    expect(themeCss).toContain("@media (prefers-reduced-motion: reduce)");
    expect(themeCss).toContain(".reduced-motion *");
  });

  it("measures the Dec 29 surfaces' pairs at the floor", () => {
    const TEXT_FLOOR = 4.5;
    // The footer link's brass on the title card: the card's
    // navy wash (14, 18, 66 at 0.92) over the page's navy-deep.
    expect(ruleBlock(".footer-link")).toContain("color: var(--brass)");
    expect(ruleBlock(".title-card")).toContain("rgba(14, 18, 66, 0.92)");
    expect(
      contrastOverLayer("#D2A636", "#0E1242", 0.92, "#0B0F38")
    ).toBeGreaterThanOrEqual(TEXT_FLOOR);
    // Its hover lift, the bright brass, on the same card.
    expect(ruleBlock(".footer-link:hover")).toContain(
      "color: var(--brass-bright)"
    );
    expect(
      contrastOverLayer("#ECD079", "#0E1242", 0.92, "#0B0F38")
    ).toBeGreaterThanOrEqual(TEXT_FLOOR);
    // The Assistant's Report box and the Reading Machine's box
    // stand on the slip paper's own ground; their words are the
    // ink, their seat labels the navy.
    expect(ruleBlock(".morning-report-box")).toContain(
      "background: #f0e6d2"
    );
    expect(ruleBlock(".reading-machine-box")).toContain(
      "background: #f0e6d2"
    );
    expect(contrast("#1A1A24", "#F0E6D2")).toBeGreaterThanOrEqual(
      TEXT_FLOOR
    );
    expect(ruleBlock(".morning-report-seat")).toContain(
      "color: var(--navy)"
    );
    expect(contrast("#121758", "#F0E6D2")).toBeGreaterThanOrEqual(
      TEXT_FLOOR
    );
    // A reading's source line: its standing shade on the box.
    expect(ruleBlock(".reading-source")).toContain("color: #55503f");
    expect(contrast("#55503F", "#F0E6D2")).toBeGreaterThanOrEqual(
      TEXT_FLOOR
    );
    // The tape's staleness line reads the palette's deep red —
    // a standing token, not a fallback to an undefined one.
    expect(ruleBlock(".tape-stale-line")).toContain(
      "color: var(--red-deep)"
    );
    expect(themeCss).not.toContain("--rust-deep");
    expect(contrast("#7C2923", "#FAF4E8")).toBeGreaterThanOrEqual(
      TEXT_FLOOR
    );
    // The house focus style reaches the anchor form: the
    // footer links and the citation anchors show focus too.
    expect(themeCss).toContain("a:focus-visible");
    // The desk line's name stands on a region, so the label is
    // announced.
    expect(deskLineBlockTsx).toContain('role="region"');
    // The new surfaces stand where the gate can see them.
    expect(ledgerModalTsx).toContain("Era Standing");
    expect(assistantDrawerTsx).toContain("morning-report-box");
    expect(assistantDrawerTsx).toContain("reading-machine-box");
    expect(footerLinkTsx).toContain("footer-link");
    expect(titleScreenTsx).toContain("FooterLink");
    expect(morningPaperTsx).toContain("Exchange Bulletins");
  });

  it("clears the footer link's tap target at the floor", () => {
    const TARGET_FLOOR = 24;
    expect(targetHeight(".footer-link")).toBeGreaterThanOrEqual(
      TARGET_FLOOR
    );
  });

  it("finds the bright rust nowhere in the source", () => {
    const offenders: string[] = [];
    const walk = (dir: string) => {
      for (const entry of readdirSync(dir)) {
        const path = join(dir, entry);
        if (statSync(path).isDirectory()) {
          walk(path);
        } else if (/\.(ts|tsx|css)$/.test(entry)) {
          // This gate file names the color to ban it; it is
          // the one file that may carry the string.
          if (entry === "accessibility.test.ts") continue;
          if (/c4502f/i.test(readFileSync(path, "utf8"))) offenders.push(path);
        }
      }
    };
    walk(join(root, "src"));
    expect(offenders).toEqual([]);
  });

  it("clears the core trading flow's tap targets at the floor, labeled", () => {
    const TARGET_FLOOR = 24;
    // The ticket's own controls.
    expect(targetHeight(".side-btn")).toBeGreaterThanOrEqual(TARGET_FLOOR);
    expect(targetHeight(".text-input")).toBeGreaterThanOrEqual(TARGET_FLOOR);
    expect(targetHeight(".btn-brass")).toBeGreaterThanOrEqual(TARGET_FLOOR);
    expect(targetHeight(".pill-btn")).toBeGreaterThanOrEqual(TARGET_FLOOR);
    // The Advance control, the step's own seat, in both its
    // forms — the standing pill and the compact pill.
    expect(targetHeight(".clock-step-btn")).toBeGreaterThanOrEqual(
      TARGET_FLOOR
    );
    expect(targetHeight(".clock-mode-btn")).toBeGreaterThanOrEqual(
      TARGET_FLOOR
    );
    expect(
      targetHeight(".advance-clock-pill.compact .clock-step-btn")
    ).toBeGreaterThanOrEqual(TARGET_FLOOR);
    expect(
      targetHeight(".advance-clock-pill.compact .clock-mode-btn")
    ).toBeGreaterThanOrEqual(TARGET_FLOOR);
    // The foot rail's buttons.
    expect(targetHeight(".bar-icon-btn")).toBeGreaterThanOrEqual(TARGET_FLOOR);
    // The board's rows: the ledger cell's own padding carries
    // a row clear of the floor.
    const cell = ruleBlock(".ledger-table td");
    const cellPad = cell.match(/padding:\s*([\d.]+)px/);
    if (!cellPad || cellPad[1] === undefined) {
      throw new Error("no padding in rule: .ledger-table td");
    }
    expect(parseFloat(cellPad[1]) * 2 + 16 * 1.3).toBeGreaterThanOrEqual(
      TARGET_FLOOR
    );
    // The ticker floor's Trade button, inline-styled where it
    // stands: 6px of vertical padding at 0.8rem.
    expect(tickerModalTsx).toContain('padding: "6px 10px"');
    // The labeled half of the guideline: the flow's two
    // controls that carry no visible word of their own — the
    // wall calendar and the office doors — carry their labels.
    expect(officeTsx).toMatch(/wall-calendar-btn[\s\S]{0,400}?aria-label=/);
    expect(officeTsx).toContain("aria-label={`${tagText}");
  });

  it("stands the two live regions and the device's motion setting", () => {
    // The standing live region: mounted whether or not a
    // message stands in it, the pill inside it conditional —
    // never the other way round.
    expect(officeTsx).toMatch(
      /<div role="status" aria-live="polite">\s*\{toastMessage &&/
    );
    // A trade's result lands in it.
    const tradeBody = appTsx.slice(
      appTsx.indexOf("const handleExecuteTrade"),
      appTsx.indexOf("const handleTourFloorOpened")
    );
    expect(tradeBody).toContain("showToast(res.message)");
    // A step's report lands in it.
    const stepBody = appTsx.slice(
      appTsx.indexOf("const handleAdvanceCalendar"),
      appTsx.indexOf("const handleCarryOn")
    );
    expect(stepBody).toContain("showToast(");
    // Reduce Motion is the device's setting: read from it,
    // followed as it changes, and no in-game switch stands
    // beside it on the rail.
    expect(appTsx).toContain(
      'window.matchMedia("(prefers-reduced-motion: reduce)")'
    );
    expect(appTsx).toContain('addEventListener("change"');
    expect(officeTsx).not.toContain("onToggleReducedMotion");
    expect(officeTsx).not.toContain("Full Motion");
  });
});
