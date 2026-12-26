import React from "react";
import { formatDateMedium, formatMoney } from "../engine/formatting";
import type { GameState } from "../engine/types";

interface TitleScreenProps {
  savedGame: GameState | null;
  onStartNew: () => void;
  onContinueSaved: () => void;
  onClearSaved: () => void;
}

export const TitleScreen: React.FC<TitleScreenProps> = ({
  savedGame,
  onStartNew,
  onContinueSaved,
  onClearSaved,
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
        <div className="title-era-tag">Era 1 · 1926 to 1936</div>
        <h1 id="title-heading" className="title-heading">
          Stocks Dynasty
        </h1>
        <p className="title-tagline">Run the firm. Ride the century.</p>
        <p className="title-subcopy">
          Open a brokerage house on Saturday, January 2, 1926. Trade verified
          period quotations in exact eighths, balance the firm ledger through
          the 1929 Panic and the Bank Holiday, and build standing one Saturday
          at a time.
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
        </div>

        {savedGame && (
          <div className="title-save-strip" role="status">
            <strong>Saved House Ledger:</strong> {savedGame.firmName} ({savedGame.tier}) ·{" "}
            {formatDateMedium(savedGame.currentDate)} · Cash{" "}
            {formatMoney(savedGame.cashCents)}
            <div style={{ marginTop: 8 }}>
              <button
                type="button"
                className="bar-icon-btn"
                onClick={onClearSaved}
              >
                Erase Saved Ledger
              </button>
            </div>
          </div>
        )}

        <p className="title-footer-note">
          Real Era 1 Pack Data (574 Saturdays, 15 Companies) · Strict Era Truth
          · Zero Future Prices or Headlines Shown
        </p>
      </section>
    </main>
  );
};
