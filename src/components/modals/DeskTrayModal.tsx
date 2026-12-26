import React from "react";
import {
  getPendingKeyClientOrdersCount,
  getRosterRecordById,
} from "../../engine/clientBook";
import {
  getOfferingStandingOnDate,
  getOpenVentureCirculars,
} from "../../engine/offeringsAndVentures";
import { formatDateMedium } from "../../engine/formatting";
import type { GameState, LoadedEraData } from "../../engine/types";
import { ConceptLink } from "../overlays/ConceptLink";
import { SideDrawerShell } from "../overlays/SideDrawerShell";

interface DeskTrayModalProps {
  data: LoadedEraData;
  state: GameState;
  hasOpenFolio: boolean;
  onOpenClientBook: () => void;
  onOpenNewIssuesDesk: () => void;
  onOpenConcept: (conceptId: string) => void;
  onClose: () => void;
}

/**
 * The Message Tray is an inbox, not a second desk: it reads the real
 * books only — the Client Book for signed key-client orders, the New
 * Issues Desk and the Venture Desk for open circulars — and sends the
 * reader to the folio where each matter is settled. (Step 2 — Legacy
 * Deduplication: the demo's own client account and syndicate ticket,
 * which were executed here in parallel with the books, are retired.)
 */
export const DeskTrayModal: React.FC<DeskTrayModalProps> = ({
  data,
  state,
  hasOpenFolio,
  onOpenClientBook,
  onOpenNewIssuesDesk,
  onOpenConcept,
  onClose,
}) => {
  const pendingOrders = state.clientBook.keyClients.filter(
    (c) => c.closedDate === null && c.activeOrder?.status === "pending"
  );
  const pendingOrderCount = getPendingKeyClientOrdersCount(state.clientBook);
  const openOfferings = data.offerings.filter(
    (o) =>
      getOfferingStandingOnDate(o, state.newIssuesBook, state.currentDate) ===
      "open"
  );
  const openCirculars = getOpenVentureCirculars(
    data.ventureCatalog,
    state.ventureBook,
    state.currentDate
  );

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

      {/* Section 1: Signed key-client orders standing in the Client Book */}
      <section aria-labelledby="client-section-heading" className="drawer-section">
        <h3 id="client-section-heading" className="drawer-section-heading">
          Key Client Orders · Client Book
        </h3>

        <p className="drawer-section-note">
          Signed slips stand in the{" "}
          <ConceptLink
            conceptId="segregated-client-account"
            onOpenConcept={onOpenConcept}
          />{" "}
          of the Client Book. Executed slips earn the house the{" "}
          <ConceptLink
            conceptId="fixed-commission"
            onOpenConcept={onOpenConcept}
          />
          .
        </p>

        {pendingOrders.length > 0 ? (
          <>
            {pendingOrders.map((account) => {
              const order = account.activeOrder!;
              const record = getRosterRecordById(
                data.clientRoster,
                account.id
              );
              const company = data.companiesById[order.companyID];
              return (
                <div className="slip-box" key={account.id}>
                  <div className="slip-heading">
                    Signed Client Order Slip ·{" "}
                    {formatDateMedium(order.date)} ·{" "}
                    {record?.name ?? account.id}
                  </div>
                  <p className="slip-quote">“{order.note}”</p>
                  <div className="slip-row">
                    <span>Instruction</span>
                    <strong>
                      {order.side === "buy" ? "Buy" : "Sell"} {order.shares}{" "}
                      {company?.eraAbbreviation ??
                        company?.modernSymbol ??
                        order.companyID}
                    </strong>
                  </div>
                </div>
              );
            })}
            <div style={{ marginTop: 10 }}>
              <button
                type="button"
                className="btn-brass"
                style={{ width: "100%" }}
                onClick={onOpenClientBook}
              >
                Settle In The Client Book ({pendingOrderCount}{" "}
                {pendingOrderCount === 1 ? "Order" : "Orders"})
              </button>
            </div>
          </>
        ) : (
          <div className="notice-box">
            No signed order slip awaits execution in the Client Book today.
            Future signed orders arrive in this tray as the calendar advances.
          </div>
        )}
      </section>

      {/* Section 2: Open new issues and venture circulars standing on their desks */}
      <section aria-labelledby="venture-section-heading" className="drawer-section">
        <h3 id="venture-section-heading" className="drawer-section-heading">
          New Issues And Venture Circulars
        </h3>

        <p className="drawer-section-note">
          Private{" "}
          <ConceptLink conceptId="syndicate" onOpenConcept={onOpenConcept} />{" "}
          circulars and new issues are decided on their own desks, never in
          the tray. What stands open this morning:
        </p>

        {openOfferings.length === 0 && openCirculars.length === 0 ? (
          <div className="notice-box">
            No new issue stands open and no private syndicate circular sits
            undecided today. Watch the tray as the calendar advances.
          </div>
        ) : (
          <>
            {openOfferings.map((offering) => (
              <div className="slip-box" key={offering.id}>
                <div className="slip-heading">
                  New Issue · {formatDateMedium(offering.offeringDate)}
                </div>
                <div className="slip-row">
                  <span>Offering</span>
                  <strong>{offering.name}</strong>
                </div>
                <div className="slip-row">
                  <span>Trade Line</span>
                  <span>{offering.tradeLine}</span>
                </div>
              </div>
            ))}
            {openCirculars.map((circular) => (
              <div className="slip-box" key={circular.id}>
                <div className="slip-heading">
                  Venture Circular · {formatDateMedium(circular.offerDate)}
                </div>
                <div className="slip-row">
                  <span>Circular</span>
                  <strong>{circular.title}</strong>
                </div>
                <div className="slip-row">
                  <span>Trade Line</span>
                  <span>{circular.instrumentLine}</span>
                </div>
              </div>
            ))}
            <div style={{ marginTop: 10 }}>
              <button
                type="button"
                className="btn-brass"
                style={{ width: "100%" }}
                onClick={onOpenNewIssuesDesk}
              >
                Decide On The Desks ({openOfferings.length + openCirculars.length}{" "}
                Open)
              </button>
            </div>
          </>
        )}
      </section>
    </SideDrawerShell>
  );
};
