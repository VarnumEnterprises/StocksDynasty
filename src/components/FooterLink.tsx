import React, { useEffect, useState } from "react";
import {
  footerLinkPresentation,
  standingLinkOpenMode,
  type FooterLinkId,
} from "../engine/links";
import { LinkDestinationView } from "./CitationLink";
import { useDialogFocus } from "./useDialogFocus";
import licenseText from "../assets/legal/polyform-noncommercial-1.0.0.txt?raw";

/**
 * One link of the title screen's legal line (Decision 79):
 * the word "project", the words "Varnum Enterprises" (both
 * occurrences), and the license name. Footer links are their
 * own kind — a soft brass-gold lift with the faintest hint of
 * an underline — neither the citation link's solid underline
 * nor the encyclopedia link's dotted one, and their styling
 * borrows neither treatment.
 *
 * The two web destinations open through the player's standing
 * link choice (Decision 57), the same choice the citations
 * read: handed to the default browser, or to the game's own
 * Link Destination view under the In-Game Viewer choice. The
 * license name is the one link that never leaves the game:
 * under either choice it opens the License view below, which
 * carries the full text of the PolyForm Noncommercial 1.0.0
 * license from the bundled asset, verbatim. Reading never
 * advances the clock (Decision 57(b)).
 */

/**
 * The License view: the full license text, in a view the
 * player can read at their own pace. It keeps the modal
 * focus discipline — focus in at the opening through
 * useDialogFocus, Escape closing it at its own capture-phase
 * hearing, as the Link Destination view keeps it.
 */
const LicenseView: React.FC<{ onClose: () => void }> = ({ onClose }) => {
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
      aria-labelledby="license-title"
    >
      <div className="modal-sheet">
        <div className="modal-header">
          <h2 id="license-title">License</h2>
          <button
            type="button"
            className="modal-close-btn"
            onClick={onClose}
            aria-label="Close License"
          >
            ✕
          </button>
        </div>
        <div className="modal-body">
          <pre className="license-text">{licenseText}</pre>
        </div>
      </div>
    </div>
  );
};

interface FooterLinkProps {
  /** The span's own words, as the legal line prints them. */
  text: string;
  /** Which of Decision 79's three destinations the span opens. */
  destination: FooterLinkId;
  /** The link's spoken name, naming where it leads. */
  label: string;
}

export const FooterLink: React.FC<FooterLinkProps> = ({
  text,
  destination,
  label,
}) => {
  const [viewOpen, setViewOpen] = useState(false);
  const presentation = footerLinkPresentation(
    destination,
    standingLinkOpenMode()
  );

  if (presentation.kind === "inGame") {
    return (
      <>
        <button
          type="button"
          className="footer-link footer-link-button"
          aria-label={label}
          onClick={() => setViewOpen(true)}
        >
          {text}
        </button>
        {viewOpen && <LicenseView onClose={() => setViewOpen(false)} />}
      </>
    );
  }

  if (presentation.opensIn === "defaultBrowser") {
    return (
      <a
        className="footer-link"
        href={presentation.address}
        target="_blank"
        rel="noreferrer"
        aria-label={label}
      >
        {text}
      </a>
    );
  }

  return (
    <>
      <button
        type="button"
        className="footer-link footer-link-button"
        aria-label={label}
        onClick={() => setViewOpen(true)}
      >
        {text}
      </button>
      {viewOpen && (
        <LinkDestinationView
          heading={presentation.heading}
          address={presentation.address}
          onClose={() => setViewOpen(false)}
        />
      )}
    </>
  );
};
