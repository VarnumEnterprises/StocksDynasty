import React, { useEffect, useState } from "react";
import {
  citationPresentation,
  standingLinkOpenMode,
} from "../engine/links";
import { useDialogFocus } from "./useDialogFocus";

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

/**
 * The Link Destination view: the game's own statement of where
 * a citation leads, under the In-Game Viewer choice. It mounts
 * only while it stands, so the modal focus discipline seats at
 * its opening; and it is the topmost surface while it stands —
 * Escape closes it, and it alone, the folio or drawer beneath
 * it keeping its standing (bug sweep, Dec 28, 2026: Escape
 * formerly fell through to the surface beneath). Its closing
 * is heard here, in the capture phase, before the app's
 * layered Escape handler reads the same keystroke.
 */
export const LinkDestinationView: React.FC<{
  heading: string;
  address: string;
  onClose: () => void;
}> = ({ heading, address, onClose }) => {
  const dialogRef = useDialogFocus<HTMLDivElement>();

  useEffect(() => {
    const onKeyDown = (event: KeyboardEvent) => {
      if (event.key !== "Escape") return;
      event.preventDefault();
      event.stopPropagation();
      onClose();
    };
    document.addEventListener("keydown", onKeyDown, true);
    return () => document.removeEventListener("keydown", onKeyDown, true);
  }, [onClose]);

  return (
    <div
      ref={dialogRef}
      tabIndex={-1}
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
            onClick={onClose}
            aria-label="Close Link Destination"
          >
            ✕
          </button>
        </div>
        <div className="modal-body">
          <h3 className="link-destination-heading">{heading}</h3>
          <p className="link-destination-address">{address}</p>
          <p className="link-destination-note">
            Your Links setting opens links inside the game. On this
            platform the game shows the destination here, in full, and
            the choice to follow it stays yours. Reading never advances
            the clock.
          </p>
          <a
            className="btn-brass link-destination-follow"
            href={address}
            target="_blank"
            rel="noreferrer"
          >
            Open in Default Browser
          </a>
        </div>
      </div>
    </div>
  );
};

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
        <LinkDestinationView
          heading={presentation.heading}
          address={presentation.address}
          onClose={() => setDestinationOpen(false)}
        />
      )}
    </>
  );
};
