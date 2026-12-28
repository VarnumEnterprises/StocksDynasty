// Stocks Dynasty — link opening: the citation destinations
// and the player's choice of Decision 57, in one place
// (Step 12's pair, part one — the Links preference gains the
// surfaces it governs; Gregory's commission, Dec 28, 2026).
//
// The port of the Flutter reference line's link machinery
// (app-wiring/lib/links.dart) into this build's form. Until
// this build, Decision 57's preference stood real, persisted,
// and seated in Settings, and governed nothing: no clickable
// citation or source link stood anywhere in the game, and
// sources printed as text (Step 12's named gap). This module
// is the machinery the first governed surfaces read.
//
// A citation (Decision 63: source name, comma, date, the whole
// citation forming the link) can only open where the project
// holds a real address for its source. The table below carries
// the two the research record grounds — the Chronicle on
// FRASER and the Moody's Manual in the HathiTrust catalog —
// carried verbatim from the reference line's record, where
// they stand on the project's own research files (the FRASER
// inventory for the Chronicle, the data research file for the
// Moody's Manual catalog record). A citation whose source has
// no single address in the record (The Annalist and the New
// York Times live issue by issue in the archives) renders as
// plain text in the same format — a citation is never dressed
// as a link to an address the project does not hold, and no
// address is invented to fill the table.
//
// How a grounded citation opens follows the player's standing
// choice (Decision 57), the same choice for every link:
//
//   * Default Browser — the destination is handed to the
//     player's own browser, outside the game.
//   * In-Game Viewer — on the platforms whose in-app browser
//     view the platform itself provides, the destination opens
//     in that view inside the game's own task. This build's
//     platforms (the desktop shell and the web) provide no
//     such view, so the game opens its own Link Destination
//     view instead: the view names the destination and its
//     address in full, and carries one control, Open in
//     Default Browser, for the moment the player chooses to
//     follow it. The difference is the platform's, stated on
//     the view itself, never silent — the reference line's
//     desktop treatment, in this build's form.
//
// Reading never advances the clock (Decision 57(b)): the game
// is turn-based, and following a citation in either destination
// costs the player nothing.

import type { LinkOpenMode } from "./preferences";

/** Where a citation's source can be read: the destination a citation link opens. Only sources with a real address in the project's own research record stand in the table. */
export interface CitationDestination {
  /** The destination's name, as the Link Destination view and the screen reader speak it. */
  heading: string;
  /** The full address of the source's home in its archive. */
  address: string;
}

const CITATION_DESTINATIONS: readonly {
  source: string;
  destination: CitationDestination;
}[] = [
  {
    source: "Commercial and Financial Chronicle",
    destination: {
      heading: "The Commercial and Financial Chronicle on FRASER",
      address:
        "https://fraser.stlouisfed.org/title/commercial-financial-chronicle-1339",
    },
  },
  {
    source: "Moody's Manual",
    destination: {
      heading: "The Moody's Manual of Investments in the HathiTrust Catalog",
      address: "https://catalog.hathitrust.org/Record/102781858",
    },
  },
];

/**
 * The destination for the source a citation names — the text
 * before the citation's first comma — or null where the record
 * holds no single address for that source, in which case the
 * citation renders as plain text and opens nothing.
 */
export function citationDestinationFor(
  citation: string
): CitationDestination | null {
  const comma = citation.indexOf(",");
  const source = (comma < 0 ? citation : citation.slice(0, comma)).trim();
  for (const entry of CITATION_DESTINATIONS) {
    if (entry.source === source) return entry.destination;
  }
  return null;
}

/**
 * How one citation stands on a surface, under the player's
 * link choice: plain text where the record holds no address
 * for its source (under either choice — the text is the same),
 * or a link whose opening follows the choice.
 */
export type CitationPresentation =
  | { kind: "text" }
  | {
      kind: "link";
      heading: string;
      address: string;
      /** Where the link opens: handed to the player's browser, or to the game's own Link Destination view. */
      opensIn: LinkOpenMode;
    };

export function citationPresentation(
  citation: string,
  mode: LinkOpenMode
): CitationPresentation {
  const destination = citationDestinationFor(citation);
  if (!destination) return { kind: "text" };
  return {
    kind: "link",
    heading: destination.heading,
    address: destination.address,
    opensIn: mode,
  };
}

// ---------------------------------------------------------------------------
// The standing choice: the one link destination standing every
// citation surface reads, stood by the app layer from the
// player's persisted preference — the form the encyclopedia's
// standing book keeps (Step 11), so the Settings surface, the
// encyclopedia's source lists, and the company citations all
// read the same choice. Until the app layer stands it, the
// shipped standard stands: the Default Browser.
// ---------------------------------------------------------------------------

let standingMode: LinkOpenMode = "defaultBrowser";

export function standLinkOpenMode(mode: LinkOpenMode): void {
  standingMode = mode;
}

export function standingLinkOpenMode(): LinkOpenMode {
  return standingMode;
}
