import React from "react";
import { formatDateMedium, formatMoney } from "../engine/formatting";
import type { GameState } from "../engine/types";
import { FooterLink } from "./FooterLink";

/**
 * The title screen. Its doors: Found New Firm, Continue (the
 * book's most recently saved firm), Your Firms (the book
 * itself — Step 12, register row R39), and Settings (the
 * surface of Step 12, register row R40). The saved strip
 * states the most recent firm's standing; removal of a firm
 * stands on the Your Firms surface, behind its confirmation —
 * the title carries no erase of its own any more. While a
 * save failure stands uncleared, the title also carries its
 * standing line, under the office's law (Decisions Sweep,
 * Dec 30, 2026).
 */

interface TitleScreenProps {
  /** The most recently saved firm's save, or null where the book holds none. */
  savedGame: GameState | null;
  /** The save failure's standing words while a failure stands uncleared, or null where the last write landed (Decisions Sweep, Dec 30, 2026: the title carries the standing line under the office's law). */
  saveFailureMessage: string | null;
  /** The chained century's Saturday count, read from the loaded packs themselves — the Ledger's own source (bug sweep, Dec 28, 2026: the title formerly carried a stale literal, short by fifty-five). */
  saturdayCount: number;
  onStartNew: () => void;
  onContinueSaved: () => void;
  onOpenFirms: () => void;
  onOpenSettings: () => void;
}

export const TitleScreen: React.FC<TitleScreenProps> = ({
  savedGame,
  saveFailureMessage,
  saturdayCount,
  onStartNew,
  onContinueSaved,
  onOpenFirms,
  onOpenSettings,
}) => {
  return (
    <main className="title-screen">
      <div
        className="title-backdrop"
        aria-hidden="true"
        style={{ backgroundImage: 'url("./art/office-era1.png")' }}
      />
      <section className="title-card" aria-labelledby="title-heading">
        <img
          src="./art/logo-crown.png"
          alt="Stocks Dynasty Crown Emblem"
          className="title-logo"
        />
        <div className="title-era-tag">The Century · 1926 to 2026</div>
        <h1 id="title-heading" className="title-heading">
          Stocks Dynasty
        </h1>
        <p className="title-tagline">Run the firm. Ride the century.</p>
        <p className="title-subcopy">
          Open a brokerage house on Saturday, January 2, 1926. Trade period
          quotations in exact eighths, balance the firm ledger through the
          1929 Panic and the Bank Holiday, and carry the house across nine
          eras to 2026, one Saturday at a time.
        </p>

        <div className="title-actions">
          <button
            type="button"
            className="btn-brass"
            onClick={onStartNew}
          >
            Found New Firm
          </button>

          {savedGame && (
            <button
              type="button"
              className="btn-outline"
              onClick={onContinueSaved}
            >
              Continue Saved Firm
            </button>
          )}

          <button
            type="button"
            className="btn-outline"
            onClick={onOpenFirms}
          >
            Your Firms
          </button>

          <button
            type="button"
            className="btn-outline"
            onClick={onOpenSettings}
          >
            Settings
          </button>
        </div>

        {savedGame && (
          <div className="title-save-strip" role="status">
            <strong>Saved House Ledger:</strong> {savedGame.firmName} ({savedGame.tier}) ·{" "}
            {formatDateMedium(savedGame.currentDate)} · Cash{" "}
            {formatMoney(savedGame.cashCents)}
          </div>
        )}

        {/* The save failure's standing line (Decisions Sweep,
            Dec 30, 2026): the office has carried this line
            since Step 12's pair, but a failure on the Save and
            Quit road landed the player here with only the
            faded toast to say the save did not land. The title
            now carries the same line under the same law — the
            store's own words, standing while the failure
            stands, cleared by the next write that lands. */}
        {saveFailureMessage && (
          <div className="title-save-notice" role="alert">
            {saveFailureMessage}
          </div>
        )}

        <p className="title-footer-note">
          Nine Era Packs Chained ({saturdayCount.toLocaleString("en-US")}{" "}
          Saturdays, 1926–2026) · Strict Era Truth · Zero Future Prices or
          Headlines Shown
        </p>

        {/* The legal line (Decision 79): three spans are links —
            "project" to the game's website, "Varnum Enterprises"
            (both occurrences) to the Varnum Enterprises website,
            and the license name to the license text itself. */}
        <p className="title-legal-line">
          <span className="title-legal-row">
            Stocks Dynasty is a{" "}
            <FooterLink
              text="project"
              destination="gameWebsite"
              label="project, link to the Stocks Dynasty website"
            />{" "}
            of{" "}
            <FooterLink
              text="Varnum Enterprises"
              destination="varnumEnterprises"
              label="Varnum Enterprises, link to the Varnum Enterprises website"
            />{" "}
            · © 2026{" "}
            <FooterLink
              text="Varnum Enterprises"
              destination="varnumEnterprises"
              label="Varnum Enterprises, link to the Varnum Enterprises website"
            />
          </span>
          <span className="title-legal-row">
            Source Available under{" "}
            <FooterLink
              text="PolyForm Noncommercial 1.0.0"
              destination="licenseText"
              label="PolyForm Noncommercial 1.0.0, link to the license text"
            />
          </span>
        </p>
      </section>
    </main>
  );
};
