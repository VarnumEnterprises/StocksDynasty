import React from "react";
import {
  computeFixedNyseCommission,
  getHoldingsMarketValueCents,
  getPackPriceUnit,
  getPriceOnDate,
  settleWholeTransactionCents,
} from "../../engine/marketEngine";
import {
  formatDateMedium,
  formatMoney,
  formatQuotation,
} from "../../engine/formatting";
import type { GameState, LoadedEraData } from "../../engine/types";
import { ConceptLink } from "../overlays/ConceptLink";
import { SideDrawerShell } from "../overlays/SideDrawerShell";

interface DeskTrayModalProps {
  data: LoadedEraData;
  state: GameState;
  hasOpenFolio: boolean;
  onExecuteClientOrder: () => void;
  onDecideVenture: (take: boolean) => void;
  onOpenClientBook: () => void;
  onOpenNewIssuesDesk: () => void;
  onOpenConcept: (conceptId: string) => void;
  onClose: () => void;
}

export const DeskTrayModal: React.FC<DeskTrayModalProps> = ({
  data,
  state,
  hasOpenFolio,
  onExecuteClientOrder,
  onDecideVenture,
  onOpenClientBook,
  onOpenNewIssuesDesk,
  onOpenConcept,
  onClose,
}) => {
  const unit = getPackPriceUnit(data);
  const client = state.client;
  const order = client.activeOrder;
  const orderCompany = order ? data.companiesById[order.companyID] : null;
  const orderPrice =
    order && orderCompany
      ? getPriceOnDate(data, order.companyID, state.currentDate)
      : null;

  const orderPrincipal =
    order && orderPrice !== null
      ? settleWholeTransactionCents(orderPrice, order.shares, unit)
      : 0;
  const orderCommission =
    order && orderPrice !== null
      ? computeFixedNyseCommission(orderPrice, order.shares, unit)
      : { cents: 0, rateLabel: "" };

  const clientSecurities = getHoldingsMarketValueCents(
    data,
    client.holdings,
    state.currentDate
  );

  const venture = state.venture;

  return (
    <SideDrawerShell
      title="Message Tray"
      subtitle="Client Orders And Private Underwriting Circulars"
      titleId="tray-drawer-title"
      accent="navy"
      hasOpenFolio={hasOpenFolio}
      onClose={onClose}
    >
      <div className="drawer-btn-row" style={{ marginBottom: 14 }}>
        <button
          type="button"
          className="btn-ink"
          onClick={onOpenClientBook}
        >
          Open Full Client Book (3)
        </button>
        <button
          type="button"
          className="btn-ink"
          onClick={onOpenNewIssuesDesk}
        >
          New Issues &amp; Ventures (4)
        </button>
      </div>

      {/* Section 1: Key Client Arthur Pendelton */}
      <section aria-labelledby="client-section-heading" className="drawer-section">
        <h3 id="client-section-heading" className="drawer-section-heading">
          Key Client · {client.name} ({client.title})
        </h3>

        <p className="drawer-section-note">
          Held in a{" "}
          <ConceptLink
            conceptId="segregated-client-account"
            onOpenConcept={onOpenConcept}
          />
          . Executed slips earn the house the{" "}
          <ConceptLink
            conceptId="fixed-commission"
            onOpenConcept={onOpenConcept}
          />
          .
        </p>

        <div className="drawer-stat-grid">
          <div className="summary-card">
            <span>Client Cash</span>
            <strong>{formatMoney(client.cashCents)}</strong>
          </div>
          <div className="summary-card">
            <span>Client Securities</span>
            <strong>{formatMoney(clientSecurities)}</strong>
          </div>
          <div className="summary-card">
            <span>Commissions Earned</span>
            <strong className="val-up">
              {formatMoney(client.commissionEarnedForFirmCents)}
            </strong>
          </div>
          <div className="summary-card">
            <span>Patience ({client.patience}%)</span>
            <div className="patience-bar-track">
              <div
                className="patience-bar-fill"
                style={{ width: `${client.patience}%` }}
              />
            </div>
          </div>
        </div>

        {order && order.status === "pending" && orderCompany && orderPrice !== null ? (
          <div className="slip-box">
            <div className="slip-heading">
              Signed Client Order Slip · {formatDateMedium(order.date)}
            </div>
            <p className="slip-quote">“{order.note}”</p>
            <div className="slip-row">
              <span>Instruction</span>
              <strong>
                {order.side === "buy" ? "Buy" : "Sell"} {order.shares}{" "}
                {orderCompany.eraAbbreviation ?? orderCompany.modernSymbol}
              </strong>
            </div>
            <div className="slip-row">
              <span>Verified Quotation</span>
              <span>{formatQuotation(orderPrice, unit, true)}</span>
            </div>
            <div className="slip-row">
              <span>Client Principal</span>
              <span>{formatMoney(orderPrincipal)}</span>
            </div>
            <div className="slip-row total">
              <span>Firm Commission</span>
              <span className="val-up">
                +{formatMoney(orderCommission.cents)}
              </span>
            </div>
            <div style={{ marginTop: 10 }}>
              <button
                type="button"
                className="btn-brass"
                style={{ width: "100%" }}
                onClick={onExecuteClientOrder}
              >
                Execute Client Order (+{formatMoney(orderCommission.cents)})
              </button>
            </div>
          </div>
        ) : (
          <div className="notice-box">
            No signed order slip from {client.name} awaits execution today.
            Future signed orders arrive in this tray as the calendar advances.
          </div>
        )}
      </section>

      {/* Section 2: Private Underwriting Circular */}
      <section aria-labelledby="venture-section-heading" className="drawer-section">
        <h3 id="venture-section-heading" className="drawer-section-heading">
          Underwriting Circular · {venture.title}
        </h3>

        <p className="drawer-section-note">
          Private{" "}
          <ConceptLink conceptId="syndicate" onOpenConcept={onOpenConcept} />{" "}
          offering with a fixed{" "}
          <ConceptLink
            conceptId="allotted-participation"
            onOpenConcept={onOpenConcept}
          />{" "}
          for each{" "}
          <ConceptLink conceptId="participant" onOpenConcept={onOpenConcept} />
          . Current{" "}
          <ConceptLink
            conceptId="stage-reached"
            onOpenConcept={onOpenConcept}
          />
          :{" "}
          <strong style={{ textTransform: "capitalize" }}>
            {venture.status}
          </strong>
          .
        </p>

        {venture.status === "upcoming" && (
          <div className="notice-box">
            No private syndicate circular sits in the tray today. Watch the tray
            in Spring 1926 for incoming underwriting opportunities.
          </div>
        )}

        {venture.status === "offered" && (
          <div className="slip-box">
            <div className="slip-heading">{venture.tradeLine}</div>
            <p style={{ margin: "0 0 10px", lineHeight: 1.48 }}>
              {venture.summary}
            </p>
            <div className="slip-row">
              <span>Allotted Ticket</span>
              <strong>{formatMoney(venture.ticketCents)}</strong>
            </div>
            <div className="slip-row">
              <span>Scheduled Maturity</span>
              <strong>
                {formatDateMedium(venture.resolutionDate)} (
                {formatMoney(venture.payoutCents)})
              </strong>
            </div>
            <div className="drawer-btn-row">
              <button
                type="button"
                className="btn-brass"
                disabled={state.cashCents < venture.ticketCents}
                onClick={() => onDecideVenture(true)}
              >
                Subscribe ({formatMoney(venture.ticketCents)})
              </button>
              <button
                type="button"
                className="btn-ink"
                onClick={() => onDecideVenture(false)}
              >
                Pass
              </button>
            </div>
          </div>
        )}

        {venture.status === "taken" && (
          <div className="notice-box">
            <strong>Active Participation:</strong> {state.firmName} subscribed{" "}
            {formatMoney(venture.ticketCents)} to {venture.title}. Principal and
            syndicate coupon settle on {formatDateMedium(venture.resolutionDate)}
            .
          </div>
        )}

        {venture.status === "passed" && (
          <div className="notice-box">
            You declined the {venture.title} circular and kept house funds
            liquid.
          </div>
        )}

        {venture.status === "resolved" && (
          <div className="notice-box">
            <strong>Matured And Settled:</strong> {venture.title} paid{" "}
            {formatMoney(venture.payoutCents)} into the house cash ledger on{" "}
            {formatDateMedium(venture.resolutionDate)}.
          </div>
        )}
      </section>
    </SideDrawerShell>
  );
};
