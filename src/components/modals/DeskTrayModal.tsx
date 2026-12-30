import React from "react";
import {
  getPendingKeyClientOrdersCount,
  getRosterRecordById,
} from "../../engine/clientBook";
import { getNetWorthCents } from "../../engine/marketEngine";
import {
  getOfferingStandingOnDate,
  getOpenVentureCirculars,
  getStandingVentureElections,
  nextStandingSaturday,
} from "../../engine/offeringsAndVentures";
import {
  circleInvestorById,
  circleRosterForEra,
  introductionStanding,
  standingCounselOf,
} from "../../engine/socialBooks";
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
  onOpenCircle: () => void;
  onOpenConcept: (term: string) => void;
  onClose: () => void;
}

/**
 * The Message Tray is an inbox, not a second desk: it reads the real
 * books only — the Client Book for signed key-client orders, the New
 * Issues Desk and the Venture Desk for open circulars, and the
 * Venture Book for an election standing unanswered (Gregory's
 * ruling, Dec 29, 2026) — and sends the reader to the folio where
 * each matter is settled. (Step 2 — Legacy Deduplication: the
 * demo's own client account and syndicate ticket, which were
 * executed here in parallel with the books, are retired.)
 */
export const DeskTrayModal: React.FC<DeskTrayModalProps> = ({
  data,
  state,
  hasOpenFolio,
  onOpenClientBook,
  onOpenNewIssuesDesk,
  onOpenCircle,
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
  const standingElections = getStandingVentureElections(
    data,
    state.ventureBook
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
            term="Segregated Client Account"
            onOpenConcept={onOpenConcept}
          />{" "}
          of the Client Book. Executed slips earn the house the{" "}
          <ConceptLink
            term="Fixed Exchange Commission"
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

      {/* Section 2: The Inner Circle's standing calls (Step 8 —
          Social Books): counsel standing unfollowed and
          introductions standing ready, read off the circle book
          and settled on its own folio. */}
      <section aria-labelledby="circle-section-heading" className="drawer-section">
        <h3 id="circle-section-heading" className="drawer-section-heading">
          The Inner Circle · Circle Book
        </h3>

        <p className="drawer-section-note">
          Counsel and introductions are settled in the circle's own
          folio, never in the tray. What stands open this morning:
        </p>

        {(() => {
          const circle = state.circle;
          if (!circle) {
            return (
              <div className="notice-box">No circle book stands.</div>
            );
          }
          const counselStanding = circle.members.filter(
            (m) =>
              m.account.closedDate === null && standingCounselOf(m) !== null
          );
          const netWorthCents = getNetWorthCents(data, state);
          const meetable = circleRosterForEra(data, circle.era).investors.filter(
            (investor) => {
              const member = circle.members.find(
                (m) => m.investorId === investor.id
              );
              if (member && member.account.closedDate === null) return false;
              return introductionStanding(data, state, investor, netWorthCents)
                .meetable;
            }
          );
          if (counselStanding.length === 0 && meetable.length === 0) {
            return (
              <div className="notice-box">
                No counsel stands unfollowed and no introduction stands
                ready in the Inner Circle today.
              </div>
            );
          }
          return (
            <>
              {counselStanding.map((member) => {
                const offer = standingCounselOf(member)!;
                const investor = circleInvestorById(data, member.investorId);
                return (
                  <div className="slip-box" key={member.investorId}>
                    <div className="slip-heading">
                      Counsel Standing · {investor?.name ?? member.investorId}{" "}
                      · Stands Until {formatDateMedium(offer.expiresOn)}
                    </div>
                    <p className="slip-quote">“{offer.text}”</p>
                  </div>
                );
              })}
              {meetable.map((investor) => (
                <div className="slip-box" key={investor.id}>
                  <div className="slip-heading">
                    An Introduction Stands Ready · {investor.name}
                  </div>
                  <p className="slip-quote">
                    An introduction left ninety days untaken withdraws to
                    another house for ninety days.
                  </p>
                </div>
              ))}
              <div style={{ marginTop: 10 }}>
                <button
                  type="button"
                  className="btn-brass"
                  style={{ width: "100%" }}
                  onClick={onOpenCircle}
                >
                  Settle In The Inner Circle
                </button>
              </div>
            </>
          );
        })()}
      </section>

      {/* Section 3: Open new issues and venture circulars standing on their desks */}
      <section aria-labelledby="venture-section-heading" className="drawer-section">
        <h3 id="venture-section-heading" className="drawer-section-heading">
          New Issues And Venture Circulars
        </h3>

        <p className="drawer-section-note">
          Private{" "}
          <ConceptLink term="Syndicate" onOpenConcept={onOpenConcept} />{" "}
          circulars and new issues are decided on their own desks, never in
          the tray. What stands open this morning:
        </p>

        {openOfferings.length === 0 &&
        openCirculars.length === 0 &&
        standingElections.length === 0 ? (
          <div className="notice-box">
            No new issue stands open, no private syndicate circular sits
            undecided, and no venture election stands unanswered today.
            Watch the tray as the calendar advances.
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
            {standingElections.map(({ record, stage }) => (
              <div className="slip-box" key={`election-${record.id}`}>
                <div className="slip-heading">
                  {/* The tray's standing convention for a dated
                      record: the morning the clock met it — the
                      standing Saturday on or after the stage's
                      own dated day, by the dating rule the engine
                      seats it under. */}
                  Venture Election Standing · Met{" "}
                  {formatDateMedium(nextStandingSaturday(stage.date))}
                </div>
                <div className="slip-row">
                  <span>Election</span>
                  <strong>{record.title}</strong>
                </div>
                <div className="slip-row">
                  <span>Standing</span>
                  <span>
                    Election Standing — Awaiting the Firm's Answer, at the
                    head of the Venture Desk
                  </span>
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
                Decide On The Desks (
                {openOfferings.length +
                  openCirculars.length +
                  standingElections.length}{" "}
                Open)
              </button>
            </div>
          </>
        )}
      </section>
    </SideDrawerShell>
  );
};
