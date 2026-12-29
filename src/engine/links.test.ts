import { readFileSync } from "node:fs";
import { resolve } from "node:path";
import { describe, expect, it } from "vitest";
import { parseEncyclopediaBook } from "./encyclopedia";
import {
  citationDestinationFor,
  citationPresentation,
  standLinkOpenMode,
  standingLinkOpenMode,
} from "./links";

/**
 * Step 12's pair, part one — the Links preference gains the
 * surfaces it governs (Decisions 57, 63, 67; Gregory's
 * commission, Dec 28, 2026). A citation is a link only where
 * the project's research record holds a real address for its
 * source — the two the reference line's record grounds, at
 * their verbatim addresses — and the player's standing choice
 * governs where the link opens: handed to the default browser,
 * or to the game's own Link Destination view under the In-Game
 * Viewer choice on this build's platforms. A citation with no
 * address in the record renders as text under both choices,
 * identically. The suite's idiom is source-and-data proof, so
 * the renderings are proven at the decision the surfaces read
 * and at the surfaces' own sources.
 */

const root = process.cwd();
const readSource = (path: string) =>
  readFileSync(resolve(root, path), "utf-8");

const CHRONICLE_CITATION = "Commercial and Financial Chronicle, Oct 1926";
const MOODYS_CITATION = "Moody's Manual, 1926";

describe("Step 12's pair — the citation destinations", () => {
  it("grounds the Chronicle on FRASER and the Moody's Manual in the HathiTrust catalog, at the record's own addresses", () => {
    expect(citationDestinationFor(CHRONICLE_CITATION)).toEqual({
      heading: "The Commercial and Financial Chronicle on FRASER",
      address:
        "https://fraser.stlouisfed.org/title/commercial-financial-chronicle-1339",
    });
    expect(citationDestinationFor(MOODYS_CITATION)).toEqual({
      heading: "The Moody's Manual of Investments in the HathiTrust Catalog",
      address: "https://catalog.hathitrust.org/Record/102781858",
    });
  });

  it("holds no address for a source the record does not ground — the citation opens nothing", () => {
    // The Annalist and the New York Times live issue by issue
    // in the archives; the record holds no single address.
    expect(citationDestinationFor("The Annalist, 1926")).toBeNull();
    expect(citationDestinationFor("New York Times, Jan 1926")).toBeNull();
    expect(
      citationDestinationFor(
        "Invented Century set — build record TRIAL-DATA-COVERAGE-2026-12-16-v1"
      )
    ).toBeNull();
  });

  it("reads the source as the text before the citation's first comma", () => {
    expect(
      citationDestinationFor("Moody's Manual, 1926")?.address
    ).toBe("https://catalog.hathitrust.org/Record/102781858");
    expect(
      citationDestinationFor("Commercial and Financial Chronicle, 1972")
        ?.address
    ).toBe(
      "https://fraser.stlouisfed.org/title/commercial-financial-chronicle-1339"
    );
    // A name merely containing a grounded source is not that source.
    expect(
      citationDestinationFor("Moody's Manual of Railroads, 1926")
    ).toBeNull();
  });
});

describe("Step 12's pair — the presentation the surfaces read", () => {
  it("stands a grounded citation as a link whose opening follows the player's choice", () => {
    expect(citationPresentation(CHRONICLE_CITATION, "defaultBrowser")).toEqual(
      {
        kind: "link",
        heading: "The Commercial and Financial Chronicle on FRASER",
        address:
          "https://fraser.stlouisfed.org/title/commercial-financial-chronicle-1339",
        opensIn: "defaultBrowser",
      }
    );
    expect(citationPresentation(CHRONICLE_CITATION, "inGameViewer")).toEqual({
      kind: "link",
      heading: "The Commercial and Financial Chronicle on FRASER",
      address:
        "https://fraser.stlouisfed.org/title/commercial-financial-chronicle-1339",
      opensIn: "inGameViewer",
    });
  });

  it("renders a citation with no grounded address as text under both choices, identically", () => {
    const inBrowser = citationPresentation("The Annalist, 1926", "defaultBrowser");
    const inGame = citationPresentation("The Annalist, 1926", "inGameViewer");
    expect(inBrowser).toEqual({ kind: "text" });
    expect(inGame).toEqual(inBrowser);
  });

  it("stands the shipped standard until the app layer stands the player's choice, and reads the stood choice back", () => {
    expect(standingLinkOpenMode()).toBe("defaultBrowser");
    standLinkOpenMode("inGameViewer");
    expect(standingLinkOpenMode()).toBe("inGameViewer");
    standLinkOpenMode("defaultBrowser");
    expect(standingLinkOpenMode()).toBe("defaultBrowser");
  });
});

describe("Step 12's pair — the standing data under the machinery", () => {
  it("carries the seed book's sources entire: every source in the book is one of the two grounded citations", () => {
    const book = parseEncyclopediaBook(
      JSON.parse(
        readSource("public/data/encyclopedia-book.json")
      ) as unknown
    );
    const sources = book.entries.flatMap((entry) => entry.sources);
    expect(sources.length).toBeGreaterThan(0);
    for (const source of sources) {
      expect(citationDestinationFor(source)).not.toBeNull();
      expect(citationPresentation(source, "defaultBrowser").kind).toBe("link");
      expect(citationPresentation(source, "inGameViewer").kind).toBe("link");
    }
  });

  it("carries no grounded citation among the company descriptions' citations — they stand as text under both choices", () => {
    const file = JSON.parse(
      readSource("public/data/company-descriptions-trial.json")
    ) as { descriptions: { citations?: string[] }[] };
    const citations = file.descriptions.flatMap(
      (description) => description.citations ?? []
    );
    expect(citations.length).toBeGreaterThan(0);
    for (const citation of citations) {
      expect(citationPresentation(citation, "defaultBrowser")).toEqual({
        kind: "text",
      });
      expect(citationPresentation(citation, "inGameViewer")).toEqual({
        kind: "text",
      });
    }
  });
});

describe("Step 12's pair — the surfaces wired to the machinery", () => {
  it("renders the encyclopedia's source list and the company citations through the one citation form", () => {
    const drawer = readSource("src/components/overlays/EncyclopediaDrawer.tsx");
    expect(drawer).toContain("<CitationLink citation={source} />");
    const trade = readSource("src/components/modals/TradeModal.tsx");
    expect(trade).toContain("<CitationLink citation={citation} />");
  });

  it("keeps the citation treatment distinct from the encyclopedia's dotted link: a solid underline, in the stylesheet", () => {
    const css = readSource("src/styles/theme.css");
    const block = css.slice(css.indexOf(".citation-link {"));
    expect(block.slice(0, block.indexOf("}"))).toContain(
      "text-decoration-style: solid"
    );
  });

  it("opens the default browser in a new tab and the In-Game Viewer choice on the game's own destination view", () => {
    const component = readSource("src/components/CitationLink.tsx");
    expect(component).toContain('target="_blank"');
    expect(component).toContain("Link Destination");
    expect(component).toContain("Open in Default Browser");
  });

  it("stands the player's choice in the app layer, from the persisted preference", () => {
    const app = readSource("src/App.tsx");
    expect(app).toContain("standLinkOpenMode(linkOpenMode)");
  });
});
