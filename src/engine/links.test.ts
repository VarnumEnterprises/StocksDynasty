import { readFileSync } from "node:fs";
import { resolve } from "node:path";
import { describe, expect, it } from "vitest";
import { parseEncyclopediaBook } from "./encyclopedia";
import {
  citationDestinationFor,
  citationPresentation,
  footerLinkDestination,
  footerLinkPresentation,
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
  it("carries the seed book's sources entire: grounded citations link, record citations stand as text", () => {
    // As written for the ten-stub book, this test asserted
    // every source in the book was one of the two grounded
    // citations. The four entries seated Dec 29, 2026 carry
    // the record's own sources — data files, dated records,
    // the design brief — which hold no address and stand as
    // text under the machinery's standing form (the sibling
    // company-descriptions test below proves the same form).
    // The law that stands: a source naming a governed
    // publication links under both choices; no other source
    // is given an address, and none is invented.
    const book = parseEncyclopediaBook(
      JSON.parse(
        readSource("public/data/encyclopedia-book.json")
      ) as unknown
    );
    const sources = book.entries.flatMap((entry) => entry.sources);
    expect(sources.length).toBeGreaterThan(0);
    let linked = 0;
    let standing = 0;
    for (const source of sources) {
      const name = source.split(",")[0]!.trim();
      if (name === "Commercial and Financial Chronicle" || name === "Moody's Manual") {
        linked += 1;
        expect(citationDestinationFor(source)).not.toBeNull();
        expect(citationPresentation(source, "defaultBrowser").kind).toBe("link");
        expect(citationPresentation(source, "inGameViewer").kind).toBe("link");
      } else {
        standing += 1;
        expect(citationDestinationFor(source)).toBeNull();
        expect(citationPresentation(source, "defaultBrowser").kind).toBe("text");
        expect(citationPresentation(source, "inGameViewer").kind).toBe("text");
      }
    }
    expect(linked).toBeGreaterThan(0);
    expect(standing).toBeGreaterThan(0);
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

describe("Decision 79 — the title screen footer's three links", () => {
  it("grounds the two web destinations at the record's own addresses, and the license at none", () => {
    expect(footerLinkDestination("gameWebsite")).toEqual({
      heading: "The Stocks Dynasty Website",
      address: "https://stocksdynasty.com",
    });
    expect(footerLinkDestination("varnumEnterprises")).toEqual({
      heading: "The Varnum Enterprises Website",
      address: "https://varnent.com",
    });
    // The license name opens the license text inside the game;
    // it carries no address, under either choice.
    expect(footerLinkDestination("licenseText")).toEqual({
      heading: "PolyForm Noncommercial 1.0.0",
      address: null,
    });
  });

  it("stands a web destination as a link whose opening follows the player's choice", () => {
    expect(footerLinkPresentation("gameWebsite", "defaultBrowser")).toEqual({
      kind: "link",
      heading: "The Stocks Dynasty Website",
      address: "https://stocksdynasty.com",
      opensIn: "defaultBrowser",
    });
    expect(footerLinkPresentation("gameWebsite", "inGameViewer")).toEqual({
      kind: "link",
      heading: "The Stocks Dynasty Website",
      address: "https://stocksdynasty.com",
      opensIn: "inGameViewer",
    });
    expect(
      footerLinkPresentation("varnumEnterprises", "inGameViewer")
    ).toEqual({
      kind: "link",
      heading: "The Varnum Enterprises Website",
      address: "https://varnent.com",
      opensIn: "inGameViewer",
    });
  });

  it("opens the license inside the game under both choices, identically", () => {
    const inBrowser = footerLinkPresentation("licenseText", "defaultBrowser");
    const inGame = footerLinkPresentation("licenseText", "inGameViewer");
    expect(inBrowser).toEqual({
      kind: "inGame",
      heading: "PolyForm Noncommercial 1.0.0",
    });
    expect(inGame).toEqual(inBrowser);
  });

  it("renders the legal line on the title screen with the three spans as links — Varnum Enterprises at both occurrences", () => {
    const title = readSource("src/components/TitleScreen.tsx");
    expect(title).toContain("Stocks Dynasty is a");
    expect(title).toContain("Source Available under");
    expect(title).toContain('text="project"');
    expect(title).toContain('destination="gameWebsite"');
    expect(title.split('destination="varnumEnterprises"').length - 1).toBe(2);
    expect(title).toContain('text="PolyForm Noncommercial 1.0.0"');
    expect(title).toContain('destination="licenseText"');
  });

  it("opens the footer links through the one machinery: the standing choice, the browser tab, and the destination view", () => {
    const component = readSource("src/components/FooterLink.tsx");
    expect(component).toContain("footerLinkPresentation(");
    expect(component).toContain("standingLinkOpenMode()");
    expect(component).toContain('target="_blank"');
    expect(component).toContain("LinkDestinationView");
  });

  it("carries the license itself in the bundled asset the license link opens", () => {
    const text = readSource(
      "src/assets/legal/polyform-noncommercial-1.0.0.txt"
    );
    expect(text.startsWith("# PolyForm Noncommercial License 1.0.0")).toBe(
      true
    );
    expect(text).toContain("## Copyright License");
    const component = readSource("src/components/FooterLink.tsx");
    expect(component).toContain(
      "assets/legal/polyform-noncommercial-1.0.0.txt?raw"
    );
  });

  it("keeps the footer treatment its own kind: neither the citation's navy nor the encyclopedia's dotted underline", () => {
    const css = readSource("src/styles/theme.css");
    const block = css.slice(css.indexOf(".footer-link {"));
    const treatment = block.slice(0, block.indexOf("}"));
    expect(treatment).toContain("rgba(210, 166, 54, 0.45)");
    expect(treatment).not.toContain("dotted");
    expect(treatment).not.toContain("var(--navy)");
  });
});
