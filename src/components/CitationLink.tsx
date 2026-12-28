import React, { useState } from "react";
import {
  citationPresentation,
  standingLinkOpenMode,
} from "../engine/links";

/**
 * A citation in the game's one format (Decision 63): source
 * name, comma, date, the whole citation forming the link
 * (Step 12's pair, part one).
 *
 * Where the citation's source has a destination in the
 * project's research record, the citation is a link with a
 * SOLID underline — the citation treatment, distinct from the
 * dotted underline of an encyclopedia link (Decision 67) —
 * opening through the player's standing link choice (Decision
 * 57): handed to the default browser, or, under the In-Game
 * Viewer choice on this build's platforms, to the game's own
 * Link Destination view below. Where the record holds no
 * address for the source, the citation stands as plain italic
 * text in the same format: the format never changes, and no
 * address is invented to fill it.
 */
export const CitationLink: React.FC<{ citation: string }> = ({ citation }) => {
  const [destinationOpen, setDestinationOpen] = useState(false);
  const presentation = citationPresentation(
    citation,
    standingLinkOpenMode()
  );

  if (presentation.kind === "text") {
    return <span className="citation-text">{citation}</span>;
  }

  if (presentation.opensIn === "defaultBrowser") {
    return (
      <a
        className="citation-link"
        href={presentation.address}
        target="_blank"
        rel="noreferrer"
        aria-label={`Citation: ${citation}`}
      >
        {citation}
      </a>
    );
  }

  return (
    <>
      <button
        type="button"
        className="citation-link citation-link-button"
        aria-label={`Citation: ${citation}`}
        onClick={() => setDestinationOpen(true)}
      >
        {citation}
      </button>
      {destinationOpen && (
        <div
          className="modal-backdrop"
          role="dialog"
          aria-modal="true"
          aria-labelledby="link-destination-title"
        >
          <div className="modal-sheet narrow">
            <div className="modal-header">
              <h2 id="link-destination-title">Link Destination</h2>
              <button
                type="button"
                className="modal-close-btn"
                onClick={() => setDestinationOpen(false)}
                aria-label="Close Link Destination"
              >
                ✕
              </button>
            </div>
            <div className="modal-body">
              <h3 className="link-destination-heading">
                {presentation.heading}
              </h3>
              <p className="link-destination-address">{presentation.address}</p>
              <p className="link-destination-note">
                Your Links setting opens links inside the game. On this
                platform the game shows the destination here, in full, and
                the choice to follow it stays yours. Reading never advances
                the clock.
              </p>
              <a
                className="btn-brass link-destination-follow"
                href={presentation.address}
                target="_blank"
                rel="noreferrer"
              >
                Open in Default Browser
              </a>
            </div>
          </div>
        </div>
      )}
    </>
  );
};
