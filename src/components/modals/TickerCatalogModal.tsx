import React from "react";
import {
  TRANS_LUX_PRICE_CENTS,
  TRANS_LUX_UNLOCK_DATE,
} from "../../engine/marketEngine";
import { formatDateMedium, formatMoney } from "../../engine/formatting";
import type { GameState, LoadedEraData, StepMode } from "../../engine/types";
import { ConceptLink } from "../overlays/ConceptLink";
import { DeskFolioShell } from "../overlays/DeskFolioShell";

interface TickerCatalogModalProps {
  data: LoadedEraData;
  state: GameState;
  drawerOpen: boolean;
  onPurchaseTransLux: () => void;
  onOpenTicker: () => void;
  onAdvanceCalendar: () => void;
  onChangeStepMode: (mode: StepMode) => void;
  onOpenEncyclopedia: (conceptId?: string) => void;
  onClose: () => void;
}

export const TickerCatalogModal: React.FC<TickerCatalogModalProps> = ({
  state,
  drawerOpen,
  onPurchaseTransLux,
  onOpenTicker,
  onAdvanceCalendar,
  onChangeStepMode,
  onOpenEncyclopedia,
  onClose,
}) => {
  const unlocked = state.currentDate >= TRANS_LUX_UNLOCK_DATE;

  return (
    <DeskFolioShell
      title="The Supply Catalog"
      subtitle="Building 1 Office Equipment, Wire Fixtures, And Era Upgrade Tree"
      titleId="catalog-folio-title"
      state={state}
      drawerOpen={drawerOpen}
      onAdvanceCalendar={onAdvanceCalendar}
      onChangeStepMode={onChangeStepMode}
      onOpenEncyclopedia={onOpenEncyclopedia}
      onClose={onClose}
    >
      <div className="notice-box">
        <div
          style={{
            display: "flex",
            justifyContent: "space-between",
            alignItems: "center",
            gap: 12,
            flexWrap: "wrap",
          }}
        >
          <div>
            <strong>Wall Street Office Equipment And Telegraph Supply House:</strong>{" "}
            Requisition new fixtures directly out of house cash as each machine
            reaches commercial release. To read Saturday's live quotation tape,
            use the brass glass-dome Stock Ticker beside your desk.
          </div>
          <button
            type="button"
            className="btn-ink"
            style={{ padding: "5px 11px", fontSize: "0.78rem" }}
            onClick={onOpenTicker}
          >
            Open Live Stock Ticker
          </button>
        </div>
      </div>

      <h3 style={{ margin: "14px 0 10px", color: "#121758" }}>
        Building 1 Office Fixtures · Street-Level Brokerage Catalog
      </h3>

      <div className="catalog-node-grid">
        <article className="catalog-node-card active-node">
          <div className="catalog-node-kicker">Era 1 · 1927 Supply House</div>
          <h4>
            <ConceptLink
              conceptId="trans-lux"
              onOpenConcept={onOpenEncyclopedia}
            >
              Trans-Lux Daylight Ticker Projector
            </ConceptLink>
          </h4>
          <p>
            Mounts directly onto the plaster wall above your Quotations
            Chalkboard and projects live Exchange quotations in warm amber light
            so every clerk in the room can read the wire at a glance.
          </p>
          <div className="slip-row">
            <span>Catalog Price (Cash On Delivery)</span>
            <strong>{formatMoney(TRANS_LUX_PRICE_CENTS)}</strong>
          </div>
          <div className="slip-row">
            <span>Status</span>
            <strong>
              {state.transLuxOwned
                ? `Installed (${formatDateMedium(state.transLuxPurchasedDate ?? TRANS_LUX_UNLOCK_DATE)})`
                : unlocked
                  ? "In Stock For Immediate Installation"
                  : "Commercial Release January 8, 1927"}
            </strong>
          </div>
          <div style={{ marginTop: 12 }}>
            {state.transLuxOwned ? (
              <button type="button" className="btn-ink" disabled>
                Installed And Illuminating The Office Wall
              </button>
            ) : (
              <button
                type="button"
                className="btn-brass"
                disabled={!unlocked || state.cashCents < TRANS_LUX_PRICE_CENTS}
                onClick={onPurchaseTransLux}
              >
                {!unlocked
                  ? "Available Starting January 1927"
                  : state.cashCents < TRANS_LUX_PRICE_CENTS
                    ? `Requires ${formatMoney(TRANS_LUX_PRICE_CENTS)} House Cash`
                    : `Install Trans-Lux Projector (${formatMoney(TRANS_LUX_PRICE_CENTS)})`}
              </button>
            )}
          </div>
        </article>

        <article className="catalog-node-card upcoming-node">
          <div className="catalog-node-kicker">Era 2 · 1937–1949 Horizon</div>
          <h4>High-Speed Western Union Black-Box Ticker</h4>
          <p>
            Replaces the glass-dome brass unit with a high-speed 500-character
            black-box ticker capable of keeping pace with wartime and postwar
            volume surges.
          </p>
          <div className="slip-row">
            <span>Qualification Gate</span>
            <strong>Opens In Era 2 (1937)</strong>
          </div>
        </article>

        <article className="catalog-node-card upcoming-node">
          <div className="catalog-node-kicker">Era 2–3 · Floor Fixtures</div>
          <h4>Console Radio And Early Television Monitor</h4>
          <p>
            Adds live market broadcasts to the street-level office in Era 2 and
            a walnut-cabinet television console in Era 3 prior to the 1963 move
            into Building 2.
          </p>
          <div className="slip-row">
            <span>Qualification Gate</span>
            <strong>Opens In Era 2–3 (1939–1952)</strong>
          </div>
        </article>
      </div>
    </DeskFolioShell>
  );
};
