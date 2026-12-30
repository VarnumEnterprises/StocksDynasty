import { readFileSync } from "node:fs";
import { resolve } from "node:path";
import { describe, expect, it } from "vitest";
import {
  encyclopediaEntryStandsOpen,
  encyclopediaFormForDate,
  formatFullDate,
  loadEncyclopediaForesightMode,
  mergeEncyclopediaBook,
  openEncyclopediaEntries,
  parseEncyclopediaBook,
  parseEncyclopediaEntries,
  searchEncyclopediaEntries,
  visibleGrowthSections,
} from "./encyclopedia";
import {
  DEFAULT_BROKER_APPEARANCE,
  createNewGame,
  ensureFullGameBooks,
  getCompanyDescriptionOnDate,
  indexCenturyData,
  indexEraData,
  validateCompanyDescriptionsFile,
} from "./marketEngine";
import type {
  CompanyDescriptionsFile,
  EraClientRosterFile,
  LoadedEraData,
  MarketPack,
  NewsDeck,
} from "./types";

/**
 * Step 11 — Encyclopedia and Descriptions (register rows R27
 * and R32; Decisions 241–252, 60, 55/56/63). The machinery
 * stands whole-century against the seed content: the book pack
 * of its own (242), the two ruled standings (243), the GameWiki
 * form keyed to the date (244), the contents and search surface
 * in every era (245), no knowledge gated by era with the one
 * advantage exception under the player's Timed / All at Once
 * standing (247), entries growing with the century (249), a
 * source list on every entry (250), and the dated, cited
 * company descriptions (R32). The full entry set itself is the
 * Data lane's collecting program (252, row R28) and is not
 * written here: the seed book stands exactly as the record
 * carries it, its nine standing-empty source lists named as
 * gaps, none invented.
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
const seedBook = parseEncyclopediaBook(read("encyclopedia-book.json"));

/** One fixture entry in the pack's raw form, varied per test. */
function fixtureEntry(overrides: Record<string, unknown> = {}): Record<string, unknown> {
  return {
    term: "Syndicate",
    summary: "A fixture summary for the Syndicate entry.",
    standing: "summaryComplete",
    sources: ["Fixture Source, Jan 1930"],
    era: 1,
    subject: "Offerings and Syndicates",
    ...overrides,
  };
}

describe("Stocks Dynasty Step 11 — the encyclopedia book pack (Decision 242)", () => {
  it("loads the seed book whole, exactly as the record carries it", () => {
    expect(seedBook.packID).toBe("encyclopedia-book-trial");
    // Pack version 2: the four collected entries seated Dec 29,
    // 2026 (the seating test below proves them); the standing
    // ten stand unmoved under them.
    expect(seedBook.packVersion).toBe(2);
    expect(seedBook.entries.length).toBe(14);
    expect(seedBook.entries.map((e) => e.term).sort()).toEqual([
      "Allotted Participation",
      "Dividend",
      "Earnings Per Share",
      "Employees",
      "Founded",
      "Industry",
      "Participant",
      "Peru's Election",
      "Shares Outstanding",
      "Stage Reached",
      "Syndicate",
      "The Capital Test",
      "The Circle",
      "The Options Desk",
    ]);
    const standingTen = seedBook.entries.filter(
      (e) =>
        !["The Circle", "The Capital Test", "Peru's Election", "The Options Desk"].includes(e.term)
    );
    expect(standingTen.length).toBe(10);
    for (const entry of standingTen) {
      expect(entry.era).toBe(1);
      expect(entry.growthSections).toEqual([]);
      expect(entry.advantageBearing).toBe(false);
    }
  });

  it("seats the four collected entries (R28's named gaps, seated Dec 29, 2026)", () => {
    const byTerm = new Map(seedBook.entries.map((e) => [e.term, e]));
    const seated: Array<[string, string, number, number]> = [
      // term, subject, era, growth section count
      ["The Circle", "People of the Market", 1, 9],
      ["The Capital Test", "The House and Its Standing", 2, 4],
      ["Peru's Election", "Offerings and Syndicates", 1, 1],
      ["The Options Desk", "The Market and Its Measures", 4, 4],
    ];
    for (const [term, subject, era, growthCount] of seated) {
      const entry = byTerm.get(term)!;
      expect(entry, term).toBeDefined();
      expect(entry.subject).toBe(subject);
      expect(entry.era).toBe(era);
      expect(entry.standing).toBe("fullArticle");
      expect(entry.articleParagraphs!.length).toBeGreaterThan(0);
      expect(entry.sources.length).toBeGreaterThan(0);
      expect(entry.sourcesStandingEmpty).toBe(false);
      expect(entry.advantageBearing).toBe(false);
      expect(entry.growthSections.length).toBe(growthCount);
      // Every growth section carries the collecting side's
      // foresight flag into the book's advantage-bearing seat
      // (Decision 247), in ascending date order (Decision 249).
      for (const section of entry.growthSections) {
        expect(section.advantageBearing).toBe(true);
      }
      const dates = entry.growthSections.map((s) => s.date);
      expect(dates).toEqual([...dates].sort());
    }
    // Flag C-1 corrected at seating: the era 8 circle file's
    // citation carries its own built date, Dec 18, 2026. The
    // era 7 file's Dec 17, 2026 citation stands as delivered —
    // it is that file's own date, and no other citation moved.
    const circle = byTerm.get("The Circle")!;
    expect(circle.sources).toContain("era8-circle.json, Dec 18, 2026");
    expect(circle.sources).not.toContain("era8-circle.json, Dec 17, 2026");
    expect(circle.sources).toContain("era7-circle.json, Dec 17, 2026");
    // Flag O-1 settled at seating: the 1978 growth section is
    // keyed to the first of the month the research names —
    // December 1978 stands in the record at month precision
    // only, and the key is the seating convention for a
    // month-precision record, the same shape as the book's
    // other month-boundary keys; no day is claimed in the
    // section's text.
    const options = byTerm.get("The Options Desk")!;
    expect(options.growthSections.map((s) => s.date)).toContain("1978-12-01");
    // The Capital Test cites the capital confirmation as the
    // register settlement directs — never as Decision 122.
    const capital = byTerm.get("The Capital Test")!;
    expect(JSON.stringify(capital)).not.toContain("Decision 122");
    // The two proposed subjects stand in the book's list.
    const subjects = new Set(seedBook.entries.map((e) => e.subject));
    expect(subjects).toContain("People of the Market");
    expect(subjects).toContain("The House and Its Standing");
    // Search finds each seated entry at every era opening, in
    // both foresight standings (Decision 245: search in all
    // eras; the entries themselves are not advantage-bearing).
    const openings = [
      "1926-01-01",
      "1937-01-01",
      "1950-01-01",
      "1963-01-01",
      "1975-01-01",
      "1988-01-01",
      "2000-01-01",
      "2009-01-01",
      "2020-01-01",
    ];
    for (const morning of openings) {
      for (const mode of ["timed", "allAtOnce"] as const) {
        for (const [term] of seated) {
          const found = searchEncyclopediaEntries(seedBook.entries, term, morning, mode).map(
            (e) => e.term
          );
          expect(found, `${term} at ${morning} (${mode})`).toContain(term);
        }
      }
    }
  });

  it("carries the Employees article entire, with its two standing sources", () => {
    const employees = seedBook.entries.find((e) => e.term === "Employees")!;
    expect(employees.standing).toBe("fullArticle");
    expect(employees.articleParagraphs?.length).toBe(2);
    expect(employees.illustration?.heading).toBe("An Illustration");
    expect(employees.sources).toEqual([
      "Moody's Manual, 1926",
      "Commercial and Financial Chronicle, Oct 1926",
    ]);
    expect(employees.sourcesStandingEmpty).toBe(false);
    expect(employees.seeAlso).toEqual(["Industry", "Founded"]);
    // The article's cross-links stand as term runs inside its
    // paragraphs (Decisions 64(b) and 244, carried as data).
    const linkedTerms = (employees.articleParagraphs ?? [])
      .flat()
      .map((span) => span.term)
      .filter((term) => term !== undefined);
    expect(linkedTerms).toEqual(
      expect.arrayContaining(["Earnings Per Share", "Shares Outstanding"])
    );
  });

  it("carries the other nine seeds summary-complete, their source lists marked standing empty — none invented (Decision 250)", () => {
    // Scoped to the nine seeds themselves since Dec 29, 2026:
    // the book now also carries the four seated full articles,
    // which are neither summary-complete nor source-empty.
    const nineSeeds = [
      "Allotted Participation",
      "Dividend",
      "Earnings Per Share",
      "Founded",
      "Industry",
      "Participant",
      "Shares Outstanding",
      "Stage Reached",
      "Syndicate",
    ];
    const summaries = seedBook.entries.filter((e) => nineSeeds.includes(e.term));
    expect(summaries.length).toBe(9);
    for (const entry of summaries) {
      expect(entry.standing).toBe("summaryComplete");
      expect(entry.articleParagraphs).toBeNull();
      expect(entry.sources).toEqual([]);
      expect(entry.sourcesStandingEmpty).toBe(true);
    }
    const subjects = [...new Set(seedBook.entries.map((e) => e.subject))].sort();
    expect(subjects).toEqual([
      "Companies and Their Papers",
      "Offerings and Syndicates",
      "People of the Market",
      "The House and Its Standing",
      "The Market and Its Measures",
    ]);
  });

  it("refuses a population that does not cohere, in the loader's standing forms", () => {
    // A duplicated term.
    expect(() =>
      parseEncyclopediaEntries([fixtureEntry(), fixtureEntry()])
    ).toThrow(/stands twice/);
    // A full article carrying no article (Decision 243).
    expect(() =>
      parseEncyclopediaEntries([fixtureEntry({ standing: "fullArticle" })])
    ).toThrow(/carries no article/);
    // A summary-complete entry carrying an article (Decision 243).
    expect(() =>
      parseEncyclopediaEntries([
        fixtureEntry({ articleParagraphs: [[{ text: "An article." }]] }),
      ])
    ).toThrow(/stands summary-complete but carries an article/);
    // An empty source list with no standing-empty marker (Decision 250).
    expect(() =>
      parseEncyclopediaEntries([fixtureEntry({ sources: [] })])
    ).toThrow(/standing-empty marker/);
    // The marker standing over a carried list (Decision 250).
    expect(() =>
      parseEncyclopediaEntries([fixtureEntry({ sourcesStandingEmpty: true })])
    ).toThrow(/sources and the standing-empty marker together/);
    // The marker over an empty list loads.
    const marked = parseEncyclopediaEntries([
      fixtureEntry({ sources: [], sourcesStandingEmpty: true }),
    ]);
    expect(marked[0]!.sources).toEqual([]);
    expect(marked[0]!.sourcesStandingEmpty).toBe(true);
    // Growth sections out of date order (Decision 249).
    expect(() =>
      parseEncyclopediaEntries([
        fixtureEntry({
          growthSections: [
            { date: { year: 2003, month: 3, day: 3 }, heading: "Later First", paragraphs: [[{ text: "Later." }]] },
            { date: { year: 1987, month: 6, day: 1 }, heading: "Earlier Second", paragraphs: [[{ text: "Earlier." }]] },
          ],
        }),
      ])
    ).toThrow(/out of date order/);
    // A See Also naming an entry the set does not carry.
    expect(() =>
      parseEncyclopediaEntries([fixtureEntry({ seeAlso: ["Dividend"] })])
    ).toThrow(/does not carry/);
    // An article span linking to an entry the set does not carry.
    expect(() =>
      parseEncyclopediaEntries([
        fixtureEntry({
          standing: "fullArticle",
          articleParagraphs: [[{ term: "Dividend" }]],
        }),
      ])
    ).toThrow(/does not carry/);
    // An era outside 1 to 9.
    expect(() =>
      parseEncyclopediaEntries([fixtureEntry({ era: 10 })])
    ).toThrow(/era outside 1 to 9/);
  });

  it("stands a pack's own entries over the book's by term (Decision 242's second carrier)", () => {
    const override = parseEncyclopediaEntries([
      fixtureEntry({
        term: "Dividend",
        summary: "The pack's own Dividend summary.",
        subject: "The Market and Its Measures",
      }),
      fixtureEntry({
        term: "Margin",
        summary: "A fixture summary for the Margin entry the book does not carry.",
        subject: "The Market and Its Measures",
      }),
    ]);
    const merged = mergeEncyclopediaBook(seedBook.entries, override);
    // 14 book entries + the one new fixture term (Dividend is
    // overridden in place): the count moved with the seating
    // of Dec 29, 2026, from 11 to 15.
    expect(merged.length).toBe(15);
    expect(merged.find((e) => e.term === "Margin")!.summary).toBe(
      "A fixture summary for the Margin entry the book does not carry."
    );
    expect(merged.find((e) => e.term === "Dividend")!.summary).toBe(
      "The pack's own Dividend summary."
    );
    expect(merged.find((e) => e.term === "Employees")!.standing).toBe(
      "fullArticle"
    );
  });

  it("reads a pack-carried population through the century loader, and an empty one from the trial packs as they stand", () => {
    expect(centuryData.encyclopediaBook).toEqual([]);
    const era1 = read("pack-trial-era1.json") as MarketPack;
    const withEntries = {
      ...era1,
      encyclopediaEntries: [fixtureEntry()],
    } as MarketPack;
    const data = indexEraData(
      withEntries,
      read("news-deck-trial-era1.json") as NewsDeck,
      read("company-descriptions-trial.json") as CompanyDescriptionsFile,
      read("era1-clients.json") as EraClientRosterFile,
      undefined,
      undefined,
      read("era1-ventures.json")
    );
    expect(data.encyclopediaBook.length).toBe(1);
    expect(data.encyclopediaBook[0]!.term).toBe("Syndicate");
  });
});

describe("Stocks Dynasty Step 11 — no knowledge gated by era (Decision 247)", () => {
  const advantageEntry = parseEncyclopediaEntries([
    fixtureEntry({
      term: "Credit Default Swap",
      summary: "A fixture lesson on the swap.",
      era: 7,
      subject: "The Market and Its Measures",
      advantageBearing: true,
    }),
  ])[0]!;

  it("stands an advantage-bearing entry back under Timed until its era, and open under All at Once from the start", () => {
    expect(encyclopediaEntryStandsOpen(advantageEntry, "1999-12-31", "timed")).toBe(false);
    expect(encyclopediaEntryStandsOpen(advantageEntry, "2000-01-01", "timed")).toBe(true);
    expect(encyclopediaEntryStandsOpen(advantageEntry, "1926-01-02", "allAtOnce")).toBe(true);
    // The book entire reads the same law: absent from the
    // contents and the search while it stands back.
    const book = [...seedBook.entries, advantageEntry];
    expect(
      openEncyclopediaEntries(book, "1999-12-31", "timed").map((e) => e.term)
    ).not.toContain("Credit Default Swap");
    expect(
      searchEncyclopediaEntries(book, "swap", "1999-12-31", "timed")
    ).toEqual([]);
    expect(
      searchEncyclopediaEntries(book, "swap", "1926-01-02", "allAtOnce").map(
        (e) => e.term
      )
    ).toEqual(["Credit Default Swap"]);
  });

  it("gates nothing else: every seed entry stands open in every era, and search stands in every era (Decision 245 as amended)", () => {
    for (const morning of ["1926-01-02", "1963-01-05", "2005-06-04", "2026-12-26"]) {
      expect(openEncyclopediaEntries(seedBook.entries, morning, "timed").length).toBe(14);
      expect(
        searchEncyclopediaEntries(seedBook.entries, "dividend", morning, "timed").map(
          (e) => e.term
        )
      ).toContain("Dividend");
    }
    // The shipped standard for the choice is Timed, read where
    // no preference has ever been written.
    expect(loadEncyclopediaForesightMode()).toBe("timed");
  });
});

describe("Stocks Dynasty Step 11 — growth and the form turn (Decisions 249 and 244)", () => {
  const growing = parseEncyclopediaEntries([
    fixtureEntry({
      term: "Options",
      summary: "A fixture entry on options.",
      subject: "The Market and Its Measures",
      growthSections: [
        {
          date: { year: 1930, month: 6, day: 7 },
          heading: "The Early Exchanges",
          paragraphs: [[{ text: "Put and call dealers stand in the street." }]],
        },
        {
          date: { year: 1973, month: 4, day: 28 },
          heading: "A Listed Exchange Opens",
          paragraphs: [[{ text: "Listed options open in Chicago." }]],
          advantageBearing: true,
        },
      ],
    }),
  ])[0]!;

  it("grows the entry as the dates pass, in the order the century produced them", () => {
    expect(visibleGrowthSections(growing, "1929-01-05", "timed")).toEqual([]);
    expect(
      visibleGrowthSections(growing, "1930-06-07", "timed").map((s) => s.heading)
    ).toEqual(["The Early Exchanges"]);
    expect(
      visibleGrowthSections(growing, "1973-04-27", "timed").map((s) => s.heading)
    ).toEqual(["The Early Exchanges"]);
    expect(
      visibleGrowthSections(growing, "1973-04-28", "timed").map((s) => s.heading)
    ).toEqual(["The Early Exchanges", "A Listed Exchange Opens"]);
  });

  it("stands an advantage-bearing section open from the start under All at Once, and only there (Decision 247)", () => {
    expect(
      visibleGrowthSections(growing, "1929-01-05", "allAtOnce").map((s) => s.heading)
    ).toEqual(["A Listed Exchange Opens"]);
    expect(
      visibleGrowthSections(growing, "1930-06-07", "allAtOnce").map((s) => s.heading)
    ).toEqual(["The Early Exchanges", "A Listed Exchange Opens"]);
  });

  it("searches only the sections standing on the morning (bug sweep, Dec 28, 2026)", () => {
    // "Chicago" stands in the 1973 section alone; "street" in
    // the 1930 section alone. The search formerly folded every
    // section in, and found the entry in 1930 by a 1973 word.
    const book = [growing];
    expect(
      searchEncyclopediaEntries(book, "chicago", "1930-06-07", "timed")
    ).toEqual([]);
    expect(
      searchEncyclopediaEntries(book, "street", "1929-01-05", "timed")
    ).toEqual([]);
    expect(
      searchEncyclopediaEntries(book, "street", "1930-06-07", "timed").map(
        (e) => e.term
      )
    ).toEqual(["Options"]);
    expect(
      searchEncyclopediaEntries(book, "chicago", "1973-04-28", "timed").map(
        (e) => e.term
      )
    ).toEqual(["Options"]);
    // Under All at Once the advantage-bearing section stands
    // open from the start, and the search reads it there, as
    // the reader can.
    expect(
      searchEncyclopediaEntries(book, "chicago", "1929-01-05", "allAtOnce").map(
        (e) => e.term
      )
    ).toEqual(["Options"]);
    expect(
      searchEncyclopediaEntries(book, "street", "1929-01-05", "allAtOnce")
    ).toEqual([]);
  });

  it("turns the form on the in-game date after 2001, mid-era as it falls", () => {
    expect(encyclopediaFormForDate("1926-01-02")).toBe("book");
    expect(encyclopediaFormForDate("2001-12-29")).toBe("book");
    expect(encyclopediaFormForDate("2002-01-01")).toBe("wiki");
    expect(encyclopediaFormForDate("2026-12-26")).toBe("wiki");
    expect(formatFullDate("2005-10-12")).toBe("October 12, 2005");
  });
});

describe("Stocks Dynasty Step 11 — the dated, cited descriptions (register row R32; Decision 60)", () => {
  it("carries every trial record's citations through the loader, onto the dated reading", () => {
    const file = read("company-descriptions-trial.json") as CompanyDescriptionsFile;
    expect(file.descriptions.length).toBe(32);
    for (const entry of file.descriptions) {
      expect(Array.isArray(entry.citations)).toBe(true);
      expect(entry.citations.length).toBeGreaterThan(0);
    }
    const apex = getCompanyDescriptionOnDate(
      centuryData,
      "apex-lakes-railway",
      "1926-01-02"
    );
    expect(apex?.citations).toEqual([
      "Invented Century set — build record TRIAL-DATA-COVERAGE-2026-12-16-v1",
    ]);
  });

  it("walks a company's dated chain: the description standing on a morning is the latest dated on or before it", () => {
    const file: CompanyDescriptionsFile = {
      descriptions: [
        {
          companyID: "apex-lakes-railway",
          asOf: "1926-01-02",
          eraAbbreviation: "Apex & Lakes Ry.",
          text: "The road as it stood at the founding.",
          citations: ["Fixture Source, Jan 1926"],
        },
        {
          companyID: "apex-lakes-railway",
          asOf: "1952-05-03",
          eraAbbreviation: "Apex & Lakes Ry.",
          text: "The road as it stood in the diesel years.",
          citations: ["Fixture Source, May 1952"],
        },
      ],
    };
    const eras = [1, 2, 3, 4, 5, 6, 7, 8, 9].map((era) => ({
      pack: read(`pack-trial-era${era}.json`) as MarketPack,
      news: read(`news-deck-trial-era${era}.json`) as NewsDeck,
      clientRoster: read(`era${era}-clients.json`) as EraClientRosterFile,
      ventureCatalog: read(`era${era}-ventures.json`),
    }));
    const data = indexCenturyData(eras, file);
    expect(
      getCompanyDescriptionOnDate(data, "apex-lakes-railway", "1952-05-02")?.text
    ).toBe("The road as it stood at the founding.");
    expect(
      getCompanyDescriptionOnDate(data, "apex-lakes-railway", "1952-05-03")?.text
    ).toBe("The road as it stood in the diesel years.");
    expect(
      getCompanyDescriptionOnDate(data, "apex-lakes-railway", "1952-05-03")
        ?.citations
    ).toEqual(["Fixture Source, May 1952"]);
  });

  it("refuses a descriptions file that does not cohere", () => {
    const base = {
      companyID: "apex-lakes-railway",
      asOf: "1926-01-02",
      eraAbbreviation: "Apex & Lakes Ry.",
      text: "A fixture description.",
      citations: ["Fixture Source, Jan 1926"],
    };
    // Citations missing entire.
    const noCitations = { ...base } as Record<string, unknown>;
    delete noCitations.citations;
    expect(() =>
      validateCompanyDescriptionsFile({
        descriptions: [noCitations as never],
      })
    ).toThrow(/citations/);
    // Two records for one company dated the same morning.
    expect(() =>
      validateCompanyDescriptionsFile({ descriptions: [base, base] })
    ).toThrow(/two records dated/);
    // A date that is not a calendar date.
    expect(() =>
      validateCompanyDescriptionsFile({
        descriptions: [{ ...base, asOf: "1926-02-30" }],
      })
    ).toThrow(/calendar date/);
  });
});

describe("Stocks Dynasty Step 11 — the save door", () => {
  it("passes a pre-Step-11 save through the door with no cent moved, the step adding no save field — the choice is a preference, as the record seats it", () => {
    const founded = createNewGame(centuryData, {
      firmName: "Book House",
      tier: "Classroom",
      broker: DEFAULT_BROKER_APPEARANCE,
      assistantId: "mabel",
    });
    // The save exactly as the Step 10 head wrote it: a JSON
    // round-trip, no field added or renamed by this step.
    const raw = JSON.parse(JSON.stringify(founded)) as typeof founded;
    const migrated = ensureFullGameBooks(centuryData, raw);
    expect(migrated.cashCents).toBe(founded.cashCents);
    expect(migrated.holdings).toEqual(founded.holdings);
    expect(migrated.clientBook).toEqual(founded.clientBook);
    expect(JSON.stringify(migrated)).toBe(JSON.stringify(founded));
  });
});
