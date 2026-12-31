// Decision 251 — The First Layer of the Two-Layer Rule:
// Audited and Completed Screen by Screen (Gregory, Dec 22,
// 2026; the audit commissioned Dec 28, 2026, and carried out
// in this build). The rule (Decision 107): a sentence or two
// of in-the-moment help on the screen itself, or as hover and
// focus text, with the encyclopedia's depth behind it by the
// dotted links, and no text duplicated between the layers.
//
// This file is the audit's proof, in the suite's standing
// source-and-data idiom (the form accessibility.test.ts
// settles):
//
//   (a) Coverage — every surface the audit inventoried stands
//       in the registry below with the marker of its first
//       layer, read out of the component that carries it; the
//       office's layer is data (the room layout's help lines),
//       asserted as data and at its rendering seat.
//
//   (b) The duplication reading — the seed book's entry texts
//       (summaries and article runs) read against the whole
//       source tree: no entry sentence, and no eight-word run
//       of any entry, stands anywhere in the source; and the
//       data-held first layer (the room's help lines, the
//       options desk's help in its three era forms, the save
//       failure's notice) shares no eight-word run with the
//       book either. The one runtime duplication the audit
//       found — ConceptLink's hover carrying the entry's own
//       summary — is asserted resolved at its seat: the
//       component no longer reads the summary at all.
//
// The audit's table stands in
// ts/FIRST-LAYER-AUDIT-2026-12-28-v1.md.

import { readFileSync, readdirSync, statSync } from "node:fs";
import { join, resolve } from "node:path";
import { describe, expect, it } from "vitest";
import { ERA1_ROOM_LAYOUT } from "./config/roomLayouts";
import { optionsDeskHelp } from "./engine/instruments";
import { SAVE_FAILURE_NOTICE } from "./engine/saves";

const root = process.cwd();
const read = (rel: string) => readFileSync(join(root, rel), "utf8");

function sourceFiles(dir: string): string[] {
  const out: string[] = [];
  for (const name of readdirSync(dir)) {
    const path = join(dir, name);
    if (statSync(path).isDirectory()) {
      out.push(...sourceFiles(path));
    } else if (
      (path.endsWith(".ts") || path.endsWith(".tsx")) &&
      !path.endsWith(".test.ts") &&
      !path.endsWith(".test.tsx")
    ) {
      out.push(path);
    }
  }
  return out;
}

/** Words only, lowercased: the reading both layers are compared in. */
function wordsOf(text: string): string[] {
  return text
    .toLowerCase()
    .replace(/[^a-z0-9]+/g, " ")
    .split(" ")
    .filter((w) => w.length > 0);
}

function ngrams(words: string[], n: number): Set<string> {
  const out = new Set<string>();
  for (let i = 0; i + n <= words.length; i += 1) {
    out.add(words.slice(i, i + n).join(" "));
  }
  return out;
}

function containsRun(haystack: string[], needle: string[]): boolean {
  if (needle.length === 0) return false;
  if (needle.length < 8) {
    const hay = haystack.join(" ");
    return ` ${hay} `.includes(` ${needle.join(" ")} `);
  }
  const grams = ngrams(haystack, 8);
  for (let i = 0; i + 8 <= needle.length; i += 1) {
    if (!grams.has(needle.slice(i, i + 8).join(" "))) return false;
  }
  return true;
}

// ---------- (a) Coverage: the audit's registry ----------

/**
 * Every player-facing surface the audit inventoried, the file
 * that carries it, and the marker of its first layer standing
 * in that file. A surface whose layer is completed by this
 * audit is marked so in the audit's table; the marker here is
 * the same text either way — the layer standing is what the
 * proof binds.
 */
const SURFACE_FIRST_LAYER: Array<{
  surface: string;
  file: string;
  markers: string[];
}> = [
  {
    surface: "Title Screen",
    file: "src/components/TitleScreen.tsx",
    markers: ["Open a brokerage house on Saturday, January 2, 1926. Trade period"],
  },
  {
    surface: "Your Firms",
    file: "src/components/FirmsScreen.tsx",
    markers: [
      "Every firm in the book, most recently saved first.",
      "Remove {firmName} from the book?",
    ],
  },
  {
    surface: "Founding — the charter's choices",
    file: "src/components/FoundingScreen.tsx",
    markers: [
      "A century of invented companies, quotations, and headlines,",
      "The Client Book Opens With The Firm:",
    ],
  },
  {
    surface: "Founding — Design Your Assistant panel",
    file: "src/components/FoundingScreen.tsx",
    markers: ["Create the assistant who will keep the books and the board,"],
  },
  {
    surface: "Founding — Design Your Head Broker panel (completed by this audit)",
    file: "src/components/FoundingScreen.tsx",
    markers: ["Create the head broker who will stand at the board in"],
  },
  {
    surface: "The Office — exit door popover",
    file: "src/components/OfficeScreen.tsx",
    markers: ["Choose whether to record this session before returning to"],
  },
  {
    surface: "The Office — the save failure's standing line",
    file: "src/components/OfficeScreen.tsx",
    markers: ["office-save-notice"],
  },
  {
    surface: "The Title Screen — the save failure's standing line (Decisions Sweep, Dec 30, 2026)",
    file: "src/components/TitleScreen.tsx",
    markers: ["title-save-notice"],
  },
  {
    surface: "The Morning Paper",
    file: "src/components/modals/MorningPaperModal.tsx",
    markers: ["Verified Dispatches Of The Day"],
  },
  {
    surface: "The Stock Ticker",
    file: "src/components/modals/StockTickerModal.tsx",
    markers: [
      "Western Union Glass-Dome Brass Ticker",
      "paper tape running forty-eight minutes behind live executions.",
    ],
  },
  {
    surface: "The Supply Catalog",
    file: "src/components/modals/TickerCatalogModal.tsx",
    markers: ["Requisition new fixtures directly out of house cash as each machine"],
  },
  {
    surface: "The Trading Floor, with the Options Desk and the Index Desk",
    file: "src/components/modals/TradeModal.tsx",
    markers: [
      "folio-inline-tip",
      "{optionsDeskHelp(today)}",
      "{indexDeskStandingLine(data, today)}",
    ],
  },
  {
    surface: "The Client Book",
    file: "src/components/modals/ClientBookModal.tsx",
    markers: ["Client funds belong to the clients and are never the money of the firm."],
  },
  {
    surface: "The Firm Ledger — Staffing tab",
    file: "src/components/modals/LedgerModal.tsx",
    markers: ["House pay, under the rules in force today:"],
  },
  {
    surface: "The Firm Ledger — Cash Journal tab (completed by this audit)",
    file: "src/components/modals/LedgerModal.tsx",
    markers: ["as it landed — trades, dividends, payroll, and the"],
  },
  {
    surface: "The Firm Ledger — Era Standing tab, the judgment of bankruptcy",
    file: "src/components/modals/LedgerModal.tsx",
    markers: [
      "The roads stand open. Carry On, and the firm sells its",
      "This judgment stands on the capital test",
    ],
  },
  {
    surface: "The Message Tray",
    file: "src/components/modals/DeskTrayModal.tsx",
    markers: [
      "Signed slips stand in the",
      "Counsel and introductions are settled in the",
      "circulars and new issues are decided on their own desks, never in",
    ],
  },
  {
    surface: "The New Issues Desk",
    file: "src/components/modals/NewIssuesVentureModal.tsx",
    markers: [
      "Standing Ahead — Announced, Its Morning to Come",
      "The two purses never mix.",
    ],
  },
  {
    surface: "The Venture Desk, with Peru's standing election",
    file: "src/components/modals/NewIssuesVentureModal.tsx",
    markers: ["The position stands unsettled until the firm answers. No"],
  },
  {
    surface: "The Venture Ledger",
    file: "src/components/modals/NewIssuesVentureModal.tsx",
    markers: ["The Venture Desk is where ventures are worked; this Ledger is"],
  },
  {
    surface: "The Inner Circle — the roster (completed by this audit)",
    file: "src/components/modals/InnerCircleModal.tsx",
    markers: ["each is met on his own roads, stated on his page,"],
  },
  {
    surface: "The Inner Circle — a member's page, the counsel seat",
    file: "src/components/modals/InnerCircleModal.tsx",
    markers: ["Counsel opens only at A Confidant — regard of 70 or"],
  },
  {
    surface: "The Other Houses",
    file: "src/components/modals/RivalsModal.tsx",
    markers: ["A house's repute is the figure its register carries, and it does"],
  },
  {
    surface: "The Era Report Cards and the Legacy Report",
    file: "src/components/modals/EraReviewModal.tsx",
    markers: ["era-card-intro", "stands at the close of nine eras, its account"],
  },
  {
    surface: "The Assistant — her help topics",
    file: "src/components/overlays/AssistantDrawer.tsx",
    markers: [
      "Click any issue on the Quotations Board or press",
      "Every key client in the Client Book keeps a",
    ],
  },
  {
    surface: "The Encyclopedia — its own standing lines, in both forms",
    file: "src/components/overlays/EncyclopediaDrawer.tsx",
    markers: [
      "Reading never advances the clock. Take all the time you need.",
      "Every entry stands open in every era. The book holds nothing back.",
    ],
  },
  {
    surface: "Settings — the sections' notes",
    file: "src/components/SettingsModal.tsx",
    markers: [
      "Default Browser is the standard the game ships with.",
      "No knowledge in the encyclopedia is gated by era",
    ],
  },
  {
    surface: "The People of the House, and the Changeover",
    file: "src/components/overlays/CharacterLifeModal.tsx",
    markers: [
      "No head broker has retired yet. The first portrait joins",
      "The house thanks her for",
    ],
  },
  {
    surface: "The Guided Tour — its spoken lines",
    file: "src/components/overlays/TourPlaque.tsx",
    markers: ["tourLineFor"],
  },
  {
    surface: "The Link Destination view",
    file: "src/components/CitationLink.tsx",
    markers: ["the choice to follow it stays yours"],
  },
  {
    surface: "Every folio's Encyclopedia door (hover text corrected by this audit)",
    file: "src/components/overlays/DeskFolioShell.tsx",
    markers: ["Open the Financial Encyclopedia beside this folio"],
  },
  {
    surface: "The Assistant's Report (Dec 29 surfaces, seated by Bug Sweep 2)",
    file: "src/components/overlays/AssistantDrawer.tsx",
    markers: [
      "Her summary of the house as the week opens, and her recommendations.",
      "Her Recommendations",
    ],
  },
  {
    surface: "The Reading Machine's first pass (Dec 29 surfaces, seated by Bug Sweep 2)",
    file: "src/components/overlays/AssistantDrawer.tsx",
    markers: ["The Reading Machine", "where they can be checked"],
  },
  {
    surface: "The desk screens — a screened desk's fuller line (Dec 29 surfaces, seated by Bug Sweep 2)",
    file: "src/components/overlays/DeskLineBlock.tsx",
    markers: ["The book of the day:", "The client's standing:"],
  },
  {
    surface: "The Venture Desk — pledges in the post (Dec 29 surfaces, seated by Bug Sweep 2)",
    file: "src/components/modals/NewIssuesVentureModal.tsx",
    markers: [
      "Pledges in the Post",
      "written confirmation stands to reach the desk on",
    ],
  },
  {
    surface: "The title screen's footer links (Dec 29 surfaces, seated by Bug Sweep 2)",
    file: "src/components/FooterLink.tsx",
    markers: ["footer-link", "License"],
  },
  {
    surface: "The Firm Ledger — Staffing tab's demand and takings lines (Dec 29 surfaces, seated by Bug Sweep 2)",
    file: "src/components/modals/LedgerModal.tsx",
    markers: [
      "Demands at the Desk",
      "Taken By The Street",
      "laid before the house on",
    ],
  },
];

describe("Decision 251 — the first layer, audited and completed", () => {
  it("finds every inventoried surface's first layer standing in its carrier", () => {
    for (const { surface, file, markers } of SURFACE_FIRST_LAYER) {
      const source = read(file);
      for (const marker of markers) {
        expect(source, `${surface} (${file})`).toContain(marker);
      }
    }
  });

  it("seats the office's first layer in the room layout's data, every hotspot carrying its line", () => {
    expect(ERA1_ROOM_LAYOUT.hotspots.length).toBeGreaterThan(0);
    for (const hotspot of ERA1_ROOM_LAYOUT.hotspots) {
      expect(hotspot.helpLine.length, hotspot.id).toBeGreaterThan(40);
      expect(hotspot.helpLine.trim().endsWith("."), hotspot.id).toBe(true);
    }
    // And at its rendering seats: the apron placard on hover
    // and focus, and the accessible mirror's label.
    const office = read("src/components/OfficeScreen.tsx");
    expect(office).toContain("apron-help-placard");
    expect(office).toContain("layer1-help-text");
    expect(office).toContain("hotspot.helpLine");
  });

  it("stands the options desk's help in its three era forms", () => {
    const era4 = optionsDeskHelp("1970-01-01");
    const occ = optionsDeskHelp("1976-01-01");
    const puts = optionsDeskHelp("1980-01-01");
    for (const text of [era4, occ, puts]) {
      expect(text.length).toBeGreaterThan(200);
      expect(text).toContain("Attend to the expiry");
    }
    expect(era4).toContain("Chicago Board Options Exchange Clearing Corporation");
    expect(occ).toContain("The Options Clearing Corporation");
    expect(puts).toContain("unless the contrary instruction stands on it");
  });
});

// ---------- (b) The duplication reading ----------

interface BookEntry {
  term: string;
  summary: string;
  articleParagraphs?: Array<Array<{ text?: string; term?: string }> | string>;
}

function entryText(entry: BookEntry): string {
  const parts: string[] = [entry.summary];
  for (const para of entry.articleParagraphs ?? []) {
    if (typeof para === "string") {
      parts.push(para);
    } else if (Array.isArray(para)) {
      parts.push(
        para.map((run) => (typeof run === "string" ? run : (run.text ?? ""))).join(" ")
      );
    }
  }
  return parts.join(" ");
}

describe("Decision 251 — no text duplicated between the layers", () => {
  // The three scans below read the whole source tree by design;
  // each carries a 30-second timeout so a slow runner's pace is
  // machinery, not a verdict (Gregory's ruling, Dec 28, 2026,
  // after the merge run flaked at 5,089 ms against the 5,000
  // default).
  const book = JSON.parse(
    readFileSync(resolve(root, "public/data/encyclopedia-book.json"), "utf8")
  ) as { entries: BookEntry[] };

  it("carries the seed book the reading was made against", () => {
    expect(book.entries.length).toBeGreaterThan(0);
    for (const entry of book.entries) {
      expect(entry.summary.length, entry.term).toBeGreaterThan(0);
    }
  });

  it("finds no entry sentence standing anywhere in the source tree", () => {
    const files = sourceFiles(join(root, "src"));
    const streams = files.map((f) => ({
      file: f,
      words: wordsOf(readFileSync(f, "utf8")),
    }));
    for (const entry of book.entries) {
      const sentences = entryText(entry)
        .split(/(?<=[.!?])\s+/)
        .map((s) => wordsOf(s))
        .filter((w) => w.length >= 5);
      for (const sentence of sentences) {
        for (const { file, words } of streams) {
          expect(
            containsRun(words, sentence),
            `${entry.term}: "${sentence.slice(0, 6).join(" ")}…" in ${file}`
          ).toBe(false);
        }
      }
    }
  }, 30_000);

  it("finds no eight-word run of any entry standing in the source tree", () => {
    const files = sourceFiles(join(root, "src"));
    const sourceGrams = new Set<string>();
    for (const f of files) {
      for (const g of ngrams(wordsOf(readFileSync(f, "utf8")), 8)) {
        sourceGrams.add(g);
      }
    }
    for (const entry of book.entries) {
      for (const g of ngrams(wordsOf(entryText(entry)), 8)) {
        expect(sourceGrams.has(g), `${entry.term}: "${g}"`).toBe(false);
      }
    }
  }, 30_000);

  it("finds no eight-word run shared between the book and the data-held first layer", () => {
    const firstLayer = [
      ...ERA1_ROOM_LAYOUT.hotspots.map((h) => h.helpLine),
      optionsDeskHelp("1970-01-01"),
      optionsDeskHelp("1976-01-01"),
      optionsDeskHelp("1980-01-01"),
      SAVE_FAILURE_NOTICE,
    ].join(" ");
    const firstGrams = ngrams(wordsOf(firstLayer), 8);
    for (const entry of book.entries) {
      for (const g of ngrams(wordsOf(entryText(entry)), 8)) {
        expect(firstGrams.has(g), `${entry.term}: "${g}"`).toBe(false);
      }
    }
  }, 30_000);

  it("stands the audit's one resolution at its seat: the dotted link's hover no longer carries the entry's summary", () => {
    const conceptLink = read("src/components/overlays/ConceptLink.tsx");
    expect(conceptLink).not.toContain("entry.summary");
    expect(conceptLink).toContain("Look up ${entry.term} in the Encyclopedia");
  });
});
