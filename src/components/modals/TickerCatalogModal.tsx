import React from "react";
import {
  RADIO_AVAILABLE_DATE,
  RADIO_PRICE_CENTS,
  TICKER_BLACK_BOX_CONVERSION_DATE,
  TICKER_LEASE_BLACK_BOX_CENTS,
  TICKER_LEASE_GLASS_DOME_CENTS,
  TRANS_LUX_LEASE_CENTS,
  TRANS_LUX_UNLOCK_DATE,
  tickerLeaseRateCentsOn,
} from "../../engine/marketEngine";
import { formatDateMedium, formatMoney } from "../../engine/formatting";
import type { GameState, LoadedEraData, StepMode } from "../../engine/types";
import { ConceptLink } from "../overlays/ConceptLink";
import { DeskFolioShell } from "../overlays/DeskFolioShell";

interface TickerCatalogModalProps {
  data: LoadedEraData;
  state: GameState;
  drawerOpen: boolean;
  onLeaseTransLux: () => void;
  onReturnTransLuxLease: () => void;
  onPurchaseRadio: () => void;
  onOpenTicker: () => void;
  onAdvanceCalendar: () => void;
  onChangeStepMode: (mode: StepMode) => void;
  onOpenEncyclopedia: (conceptId?: string) => void;
  onClose: () => void;
}

export const TickerCatalogModal: React.FC<TickerCatalogModalProps> = ({
  state,
  drawerOpen,
  onLeaseTransLux,
  onReturnTransLuxLease,
  onPurchaseRadio,
  onOpenTicker,
  onAdvanceCalendar,
  onChangeStepMode,
  onOpenEncyclopedia,
  onClose,
}) => {
  const unlocked = state.currentDate >= TRANS_LUX_UNLOCK_DATE;
  const radioUnlocked = state.currentDate >= RADIO_AVAILABLE_DATE;
  const converted =
    state.currentDate >= TICKER_BLACK_BOX_CONVERSION_DATE;
  const leaseOwed = state.fixtures?.leaseOwedCents ?? 0;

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
            reaches commercial release. The great machines of the office stand
            on monthly leases, settled with the house settlements after the
            payroll; what was bought outright is bought for good. To read
            Saturday's live quotation tape, use the brass glass-dome Stock
            Ticker beside your desk.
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
          <div className="catalog-node-kicker">Era 1 · The Standing Service</div>
          <h4>The Ticker Service</h4>
          <p>
            The glass-dome ticker on the desk, leased from the wire house
            from the founding morning of the firm. It is a standing service
            and not a fixture to take: every house holds it, and its rent
            settles monthly with the house settlements.
          </p>
          <div className="slip-row">
            <span>Lease, Glass-Dome Form</span>
            <strong>{formatMoney(TICKER_LEASE_GLASS_DOME_CENTS)} A Month</strong>
          </div>
          <div className="slip-row">
            <span>Lease From January 1, 1930 (Western Union Black Box)</span>
            <strong>{formatMoney(TICKER_LEASE_BLACK_BOX_CENTS)} A Month</strong>
          </div>
          <div className="slip-row">
            <span>Status</span>
            <strong>
              {converted
                ? `Black Box Standing (${formatMoney(tickerLeaseRateCentsOn(state.currentDate))} A Month)`
                : `Glass Dome Standing (${formatMoney(tickerLeaseRateCentsOn(state.currentDate))} A Month)`}
            </strong>
          </div>
          {leaseOwed > 0 && (
            <div className="slip-row">
              <span>Rent Standing Owing On The Leases</span>
              <strong>{formatMoney(leaseOwed)}</strong>
            </div>
          )}
          <p>
            The black box is a conversion of this service and not a second
            machine to buy: on January 1, 1930 the box takes over, the lease
            steps up by five dollars, and the lag retires with the box.
          </p>
        </article>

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
            so every clerk in the room can read the wire at a glance. The
            projector and screen are leased with their maintenance; the
            service is a lease and never a purchase.
          </p>
          <div className="slip-row">
            <span>Lease</span>
            <strong>{formatMoney(TRANS_LUX_LEASE_CENTS)} A Month</strong>
          </div>
          <div className="slip-row">
            <span>Charged On The Day The Lease Is Taken</span>
            <strong>Nothing</strong>
          </div>
          <div className="slip-row">
            <span>Status</span>
            <strong>
              {state.transLuxOwned
                ? `On Lease (Since ${formatDateMedium(state.transLuxLeasedSince ?? TRANS_LUX_UNLOCK_DATE)})`
                : unlocked
                  ? "Standing Ready To Lease"
                  : "Commercial Release January 8, 1927"}
            </strong>
          </div>
          <div style={{ marginTop: 12 }}>
            {state.transLuxOwned ? (
              <button
                type="button"
                className="btn-ink"
                onClick={onReturnTransLuxLease}
              >
                Return The Projector And End The Lease
              </button>
            ) : (
              <button
                type="button"
                className="btn-brass"
                disabled={!unlocked}
                onClick={onLeaseTransLux}
              >
                {!unlocked
                  ? "Available Starting January 1927"
                  : `Take The Trans-Lux Lease (${formatMoney(TRANS_LUX_LEASE_CENTS)} A Month)`}
              </button>
            )}
          </div>
          {state.transLuxOwned && (
            <p>
              A lease may be given back at any time: the rent stops from the
              next month, the projector leaves the room, and no month paid
              stands repaid.
            </p>
          )}
        </article>

        <article className="catalog-node-card active-node">
          <div className="catalog-node-kicker">Era 1 · 1931 Supply House</div>
          <h4>Radio Console</h4>
          <p>
            A floor-standing console set for the room: the market reports
            and closing prices the wire services broadcast, and the public
            moments of the era in its own voice. It brings the firm no price
            the wire did not bring sooner; its gift is the voice.
          </p>
          <div className="slip-row">
            <span>Catalog Price (Single Payment)</span>
            <strong>{formatMoney(RADIO_PRICE_CENTS)}</strong>
          </div>
          <div className="slip-row">
            <span>Status</span>
            <strong>
              {state.radioOwned
                ? `Bought (${formatDateMedium(state.radioPurchasedDate ?? RADIO_AVAILABLE_DATE)})`
                : radioUnlocked
                  ? "In Stock For Immediate Delivery"
                  : "Commercial Release January 1, 1931"}
            </strong>
          </div>
          <div style={{ marginTop: 12 }}>
            {state.radioOwned ? (
              <button type="button" className="btn-ink" disabled>
                A Purchase Stands Permanent
              </button>
            ) : (
              <button
                type="button"
                className="btn-brass"
                disabled={!radioUnlocked || state.cashCents < RADIO_PRICE_CENTS}
                onClick={onPurchaseRadio}
              >
                {!radioUnlocked
                  ? "Available Starting January 1931"
                  : state.cashCents < RADIO_PRICE_CENTS
                    ? `Requires ${formatMoney(RADIO_PRICE_CENTS)} House Cash`
                    : `Buy The Radio Console (${formatMoney(RADIO_PRICE_CENTS)})`}
              </button>
            )}
          </div>
        </article>
      </div>
    </DeskFolioShell>
  );
};
