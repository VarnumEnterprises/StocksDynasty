import React, { useMemo, useState } from "react";
import { getRosterRecordById } from "../../engine/clientBook";
import {
  getOfferingDecision,
  getOfferingStandingOnDate,
  getOpenVentureCirculars,
  getPendingVentureElection,
  getVentureLedgerRowsInClosingOrder,
  getVentureLedgerTotals,
  getVentureNextStageLabel,
  getVentureSettledInCashCents,
  getVentureStageReachedLabel,
} from "../../engine/offeringsAndVentures";
import { formatDateMedium, formatMoney } from "../../engine/formatting";
import type {
  GameState,
  LoadedEraData,
  OfferingRecord,
  StepMode,
} from "../../engine/types";
import { ConceptLink } from "../overlays/ConceptLink";
import { DeskFolioShell } from "../overlays/DeskFolioShell";

export type SyndicateDeskTab = "newIssues" | "ventureDesk" | "ventureLedger";

interface NewIssuesVentureModalProps {
  data: LoadedEraData;
  state: GameState;
  initialTab?: SyndicateDeskTab;
  drawerOpen: boolean;
  onDecideOffering: (
    offeringID: string,
    bookKey: string,
    take: boolean,
    requestedShares?: number
  ) => void;
  onDecideVentureCircular: (ventureID: string, accept: boolean) => void;
  onDecideVentureElection: (ventureID: string, take: boolean) => void;
  onAdvanceCalendar: () => void;
  onChangeStepMode: (mode: StepMode) => void;
  onOpenEncyclopedia: (term?: string) => void;
  onClose: () => void;
}

export const NewIssuesVentureModal: React.FC<NewIssuesVentureModalProps> = ({
  data,
  state,
  initialTab = "newIssues",
  drawerOpen,
  onDecideOffering,
  onDecideVentureCircular,
  onDecideVentureElection,
  onAdvanceCalendar,
  onChangeStepMode,
  onOpenEncyclopedia,
  onClose,
}) => {
  const [tab, setTab] = useState<SyndicateDeskTab>(initialTab);
  const [rangeSharesByOffering, setRangeSharesByOffering] = useState<
    Record<string, number>
  >({});

  const openClients = useMemo(
    () => state.clientBook.keyClients.filter((c) => c.closedDate === null),
    [state.clientBook.keyClients]
  );

  // Partition visible offerings into Mockup 50's five panels
  const categorizedOfferings = useMemo(() => {
    const openNow: OfferingRecord[] = [];
    const held: OfferingRecord[] = [];
    const standingAhead: OfferingRecord[] = [];
    const offRoster: OfferingRecord[] = [];
    const withdrawn: OfferingRecord[] = [];

    for (const offering of data.offerings) {
      const standing = getOfferingStandingOnDate(
        offering,
        state.newIssuesBook,
        state.currentDate
      );
      if (standing === "open") {
        openNow.push(offering);
      } else if (standing === "held") {
        held.push(offering);
      } else if (standing === "standingAhead") {
        standingAhead.push(offering);
      } else if (standing === "offRosterActive") {
        offRoster.push(offering);
      } else if (standing === "withdrawn") {
        withdrawn.push(offering);
      }
    }

    return { openNow, held, standingAhead, offRoster, withdrawn };
  }, [data.offerings, state.newIssuesBook, state.currentDate]);

  const anyVisibleOffering =
    categorizedOfferings.openNow.length +
      categorizedOfferings.held.length +
      categorizedOfferings.standingAhead.length +
      categorizedOfferings.offRoster.length +
      categorizedOfferings.withdrawn.length >
    0;

  const openVentures = useMemo(
    () =>
      getOpenVentureCirculars(
        data.ventureCatalog,
        state.ventureBook,
        state.currentDate
      ),
    [data.ventureCatalog, state.ventureBook, state.currentDate]
  );

  const ventureLedgerRows = useMemo(
    () =>
      getVentureLedgerRowsInClosingOrder(
        data.ventureCatalog,
        state.ventureBook
      ),
    [data.ventureCatalog, state.ventureBook]
  );

  const ventureTotals = useMemo(
    () => getVentureLedgerTotals(state.ventureBook),
    [state.ventureBook]
  );

  // Elections standing open on the firm's holdings (Decision
  // 113): presented at the head of the Venture Desk until the
  // firm answers, each on its own record's terms.
  const pendingElections = useMemo(
    () =>
      state.ventureBook.holdings.flatMap((h) => {
        const rec =
          h.record ?? data.ventureCatalog.find((v) => v.id === h.ventureID);
        if (!rec) return [];
        const pending = getPendingVentureElection(rec, h);
        return pending ? [{ record: rec, ...pending }] : [];
      }),
    [data.ventureCatalog, state.ventureBook]
  );

  const getSelectedShares = (offering: OfferingRecord): number => {
    if (offering.allotment.kind === "fixed") {
      return offering.allotment.shares;
    }
    return (
      rangeSharesByOffering[offering.id] ?? offering.allotment.minShares
    );
  };

  const stepRangeShares = (offering: OfferingRecord, delta: number) => {
    if (offering.allotment.kind !== "range") return;
    const current = getSelectedShares(offering);
    const next = Math.max(
      offering.allotment.minShares,
      Math.min(offering.allotment.maxShares, current + delta)
    );
    setRangeSharesByOffering((prev) => ({ ...prev, [offering.id]: next }));
  };

  return (
    <DeskFolioShell
      title={
        tab === "newIssues"
          ? "The New Issues Desk"
          : tab === "ventureDesk"
            ? "The Venture Desk"
            : "The Venture Ledger"
      }
      subtitle={
        tab === "newIssues"
          ? "Initial Public Offerings And Underwriting Allotments · Firm Book And Client Book"
          : tab === "ventureDesk"
            ? "Private Syndicate Circulars And Staged House Participations"
            : "Book Of Record In Closing Order · Carried On House Capital Alone"
      }
      titleId="new-issues-venture-title"
      state={state}
      drawerOpen={drawerOpen}
      onAdvanceCalendar={onAdvanceCalendar}
      onChangeStepMode={onChangeStepMode}
      onOpenEncyclopedia={onOpenEncyclopedia}
      onClose={onClose}
    >
      {/* Clean 3-tab period switcher (strictly preserving Decision 232 separation between IPOs and Ventures) */}
      <div className="folio-tab-bar" role="tablist" aria-label="Syndicate Desk Views">
        <button
          type="button"
          role="tab"
          aria-selected={tab === "newIssues"}
          className={`folio-tab-btn ${tab === "newIssues" ? "active" : ""}`}
          onClick={() => setTab("newIssues")}
        >
          New Issues Desk
          {categorizedOfferings.openNow.length > 0 && (
            <span className="tab-badge">
              {categorizedOfferings.openNow.length}
            </span>
          )}
        </button>
        <button
          type="button"
          role="tab"
          aria-selected={tab === "ventureDesk"}
          className={`folio-tab-btn ${tab === "ventureDesk" ? "active" : ""}`}
          onClick={() => setTab("ventureDesk")}
        >
          Venture Desk
          {openVentures.length > 0 && (
            <span className="tab-badge">{openVentures.length}</span>
          )}
        </button>
        <button
          type="button"
          role="tab"
          aria-selected={tab === "ventureLedger"}
          className={`folio-tab-btn ${tab === "ventureLedger" ? "active" : ""}`}
          onClick={() => setTab("ventureLedger")}
        >
          Venture Ledger ({state.ventureBook.holdings.length})
        </button>
      </div>

      {/* ==================== TAB 1: THE NEW ISSUES DESK (Mockup 50) ==================== */}
      {tab === "newIssues" && (
        <div className="ipo-desk-body">
          {/* Legend of four standings — every mark precedes its explicit words */}
          <div className="ipo-legend-bar" aria-label="Offering Standing Legend">
            <span className="ipo-legend-item">
              <span className="ipo-mark mark-open" aria-hidden="true">
                ○
              </span>
              Open — Ready to Take
            </span>
            <span className="ipo-legend-item">
              <span className="ipo-mark mark-ahead" aria-hidden="true">
                ◌
              </span>
              Standing Ahead — Announced, Its Morning to Come
            </span>
            <span className="ipo-legend-item">
              <span className="ipo-mark mark-held" aria-hidden="true">
                ✓
              </span>
              Held — Allotment Taken, Trading to Come
            </span>
            <span className="ipo-legend-item">
              <span className="ipo-mark mark-withdrawn" aria-hidden="true">
                −
              </span>
              Withdrawn — Money Returned Entire
            </span>
          </div>

          {!anyVisibleOffering ? (
            <div className="notice-box">
              No offering stands on the desk this morning. Announced new issues
              appear ahead of their offering morning once the underwriting
              circular reaches the Street.
            </div>
          ) : (
            <>
              {/* Upper 2-Column Band: Open This Morning + Held Awaiting First Trading */}
              <div className="ipo-two-col">
                <section className="ipo-panel">
                  <div className="ipo-panel-ribbon">Open This Morning</div>
                  {categorizedOfferings.openNow.length === 0 ? (
                    <p className="ipo-empty-copy">
                      No new issue stands open for subscription today. Advance
                      to an announced offering morning to take or pass an
                      allotment.
                    </p>
                  ) : (
                    categorizedOfferings.openNow.map((offering) => {
                      const shares = getSelectedShares(offering);
                      const totalCost = shares * offering.offeringPriceCents;
                      const firmDec = getOfferingDecision(
                        state.newIssuesBook,
                        offering.id,
                        "firm"
                      );

                      return (
                        <article key={offering.id} className="ipo-card">
                          <div className="ipo-card-head">
                            <div>
                              <h4>{offering.name}</h4>
                              <div className="ipo-card-sub">
                                {offering.tradeLine}
                              </div>
                            </div>
                            <span
                              className="ipo-mark mark-open"
                              aria-label="Open"
                            >
                              ○
                            </span>
                          </div>

                          <div className="ipo-meta-lines">
                            <div>
                              <strong>Offering Price</strong> —{" "}
                              {formatMoney(offering.offeringPriceCents)} a Share
                            </div>
                            <div>
                              <strong>
                                <ConceptLink
                                  term="Allotted Participation"
                                  onOpenConcept={onOpenEncyclopedia}
                                />
                              </strong>{" "}
                              —{" "}
                              {offering.allotment.kind === "fixed"
                                ? `${offering.allotment.shares} Shares · ${formatMoney(totalCost)} · Fixed Ticket`
                                : `${offering.allotment.minShares} to ${offering.allotment.maxShares} Shares · Offer Range`}
                            </div>
                            <div>
                              <strong>Role</strong> — {offering.roleLabel} ·{" "}
                              <strong>Offering Morning</strong> —{" "}
                              {formatDateMedium(offering.offeringDate)} (This
                              Morning)
                            </div>
                            <div>
                              <strong>
                                {offering.firstTradingDate
                                  ? "First Trading"
                                  : "Settlement Form"}
                              </strong>{" "}
                              —{" "}
                              {offering.firstTradingDate
                                ? formatDateMedium(offering.firstTradingDate)
                                : offering.populationKind === "offRoster"
                                  ? "Off-Roster Staged Participation (Never a Held Stock)"
                                  : "Pending Final Allotment Clearance"}
                            </div>
                          </div>

                          {/* Offer-Range 10-share stepper when applicable */}
                          {offering.allotment.kind === "range" && (() => {
                            const rangeTerms = offering.allotment;
                            return (
                            <div className="ipo-range-stepper">
                              <span>Selected Size:</span>
                              <button
                                type="button"
                                className="pill-btn"
                                disabled={
                                  shares <= rangeTerms.minShares
                                }
                                onClick={() =>
                                  stepRangeShares(
                                    offering,
                                    -rangeTerms.stepShares
                                  )
                                }
                              >
                                −{rangeTerms.stepShares}
                              </button>
                              <strong>
                                {shares} Shares ({formatMoney(totalCost)})
                              </strong>
                              <button
                                type="button"
                                className="pill-btn"
                                disabled={
                                  shares >= rangeTerms.maxShares
                                }
                                onClick={() =>
                                  stepRangeShares(
                                    offering,
                                    rangeTerms.stepShares
                                  )
                                }
                              >
                                +{rangeTerms.stepShares}
                              </button>
                            </div>
                            );
                          })()}

                          {/* Dual Book Rows: Firm Book + Open Key Clients */}
                          <div className="ipo-book-rows">
                            <div className="ipo-book-row">
                              <div>
                                <strong>The Firm Book</strong> — Taken in the
                                Firm Name ({formatMoney(state.cashCents)} cash)
                              </div>
                              {firmDec ? (
                                <span
                                  className={`desk-pill ${firmDec.action === "taken" ? "green" : "muted"}`}
                                >
                                  {firmDec.action === "taken"
                                    ? `Taken · ${firmDec.shares} sh (${formatMoney(firmDec.costCents)})`
                                    : "Passed"}
                                </span>
                              ) : (
                                <div className="ipo-btn-pair">
                                  <button
                                    type="button"
                                    className="btn-era-green"
                                    disabled={state.cashCents < totalCost}
                                    aria-label={`Take Firm Book allotment in ${offering.name} for ${formatMoney(totalCost)}`}
                                    onClick={() =>
                                      onDecideOffering(
                                        offering.id,
                                        "firm",
                                        true,
                                        shares
                                      )
                                    }
                                  >
                                    Take
                                  </button>
                                  <button
                                    type="button"
                                    className="btn-cream"
                                    aria-label={`Pass Firm Book allotment in ${offering.name}`}
                                    onClick={() =>
                                      onDecideOffering(
                                        offering.id,
                                        "firm",
                                        false
                                      )
                                    }
                                  >
                                    Pass
                                  </button>
                                </div>
                              )}
                            </div>

                            {/* Key Client Book rows (Decision 236: omitted for off-roster staged participations) */}
                            {offering.populationKind !== "offRoster" &&
                              openClients.map((acct) => {
                                const rec = getRosterRecordById(
                                  data.clientRoster,
                                  acct.id
                                );
                                if (!rec) return null;
                                const cDec = getOfferingDecision(
                                  state.newIssuesBook,
                                  offering.id,
                                  acct.id
                                );
                                return (
                                  <div key={acct.id} className="ipo-book-row">
                                    <div>
                                      <strong>
                                        Client Book · {rec.name}
                                      </strong>{" "}
                                      — Segregated Cash{" "}
                                      {formatMoney(acct.cashCents)}
                                    </div>
                                    {cDec ? (
                                      <span
                                        className={`desk-pill ${cDec.action === "taken" ? "green" : "muted"}`}
                                      >
                                        {cDec.action === "taken"
                                          ? `Taken · ${cDec.shares} sh`
                                          : "Passed"}
                                      </span>
                                    ) : (
                                      <div className="ipo-btn-pair">
                                        <button
                                          type="button"
                                          className="btn-era-green"
                                          disabled={acct.cashCents < totalCost}
                                          aria-label={`Take Client Book allotment for ${rec.name} in ${offering.name}`}
                                          onClick={() =>
                                            onDecideOffering(
                                              offering.id,
                                              acct.id,
                                              true,
                                              shares
                                            )
                                          }
                                        >
                                          Take
                                        </button>
                                        <button
                                          type="button"
                                          className="btn-cream"
                                          aria-label={`Pass Client Book allotment for ${rec.name} in ${offering.name}`}
                                          onClick={() =>
                                            onDecideOffering(
                                              offering.id,
                                              acct.id,
                                              false
                                            )
                                          }
                                        >
                                          Pass
                                        </button>
                                      </div>
                                    )}
                                  </div>
                                );
                              })}
                          </div>

                          <div className="ipo-source-line">
                            {offering.sourceNote}
                          </div>
                        </article>
                      );
                    })
                  )}
                </section>

                <section className="ipo-panel">
                  <div className="ipo-panel-ribbon">
                    Held — Awaiting First Trading
                  </div>
                  {categorizedOfferings.held.length === 0 ? (
                    <p className="ipo-empty-copy">
                      No subscribed allotments currently await first trading on
                      the Exchange.
                    </p>
                  ) : (
                    categorizedOfferings.held.map((offering) => {
                      const takenList = state.newIssuesBook.decisions.filter(
                        (d) =>
                          d.offeringID === offering.id && d.action === "taken"
                      );
                      return (
                        <article key={offering.id} className="ipo-card">
                          <div className="ipo-card-head">
                            <div>
                              <h4>{offering.name}</h4>
                              <div className="ipo-card-sub">
                                {offering.tradeLine}
                              </div>
                            </div>
                            <span
                              className="ipo-mark mark-held"
                              aria-label="Held"
                            >
                              ✓
                            </span>
                          </div>
                          <div className="ipo-meta-lines">
                            <div>
                              <strong>Offering Morning</strong> —{" "}
                              {formatDateMedium(offering.offeringDate)}
                            </div>
                            {takenList.map((dec) => {
                              const label =
                                dec.bookKey === "firm"
                                  ? "Firm Book"
                                  : (getRosterRecordById(
                                      data.clientRoster,
                                      dec.bookKey
                                    )?.name ?? dec.bookKey);
                              return (
                                <div key={dec.bookKey}>
                                  <strong>{label}</strong> — {dec.shares} Shares
                                  at {formatMoney(offering.offeringPriceCents)}{" "}
                                  ({formatMoney(dec.costCents)})
                                </div>
                              );
                            })}
                            {offering.firstTradingDate && (
                              <div>
                                <strong>First Trading</strong> —{" "}
                                {formatDateMedium(offering.firstTradingDate)}
                              </div>
                            )}
                          </div>
                          <div className="ipo-card-footnote">
                            The Board Morning Is Still to Come
                          </div>
                        </article>
                      );
                    })
                  )}
                </section>
              </div>

              {/* Middle Band: Standing Ahead — Announced Offerings */}
              {categorizedOfferings.standingAhead.length > 0 && (
                <section className="ipo-panel" style={{ marginTop: 14 }}>
                  <div className="ipo-panel-ribbon">
                    Standing Ahead — Announced Offerings
                  </div>
                  <div className="ipo-three-col">
                    {categorizedOfferings.standingAhead.map((offering) => (
                      <article key={offering.id} className="ipo-card compact">
                        <div className="ipo-card-head">
                          <div>
                            <h4>{offering.name}</h4>
                            <div className="ipo-card-sub">
                              {offering.tradeLine}
                            </div>
                          </div>
                          <span
                            className="ipo-mark mark-ahead"
                            aria-label="Standing Ahead"
                          >
                            ◌
                          </span>
                        </div>
                        <div className="ipo-meta-lines">
                          <div>
                            <strong>Offering Price</strong> —{" "}
                            {formatMoney(offering.offeringPriceCents)} a Share
                          </div>
                          <div>
                            <strong>Offering Morning</strong> —{" "}
                            {formatDateMedium(offering.offeringDate)}
                          </div>
                          <div>
                            <strong>
                              {offering.firstTradingDate
                                ? "First Trading"
                                : "Form"}
                            </strong>{" "}
                            —{" "}
                            {offering.firstTradingDate
                              ? formatDateMedium(offering.firstTradingDate)
                              : "Off-Roster Staged"}
                          </div>
                        </div>
                      </article>
                    ))}
                  </div>
                </section>
              )}

              {/* Lower 2-Column Band: Off the Roster + Withdrawn */}
              <div className="ipo-two-col" style={{ marginTop: 14 }}>
                <section className="ipo-panel">
                  <div className="ipo-panel-ribbon">
                    Off the Roster — Settled in Stages
                  </div>
                  {categorizedOfferings.offRoster.length === 0 ? (
                    <p className="ipo-empty-copy">
                      No active off-roster staged participations stand on the
                      book.
                    </p>
                  ) : (
                    categorizedOfferings.offRoster.map((offering) => {
                      const firmDec = getOfferingDecision(
                        state.newIssuesBook,
                        offering.id,
                        "firm"
                      );
                      return (
                        <article key={offering.id} className="ipo-card compact">
                          <h4>{offering.name}</h4>
                          <div className="ipo-card-sub">
                            {offering.tradeLine}
                          </div>
                          <div className="ipo-meta-lines">
                            <div>
                              <strong>Committed</strong> —{" "}
                              {formatMoney(firmDec?.costCents ?? 0)} ·{" "}
                              <strong>Fees Received</strong> —{" "}
                              {formatMoney(firmDec?.feesCollectedCents ?? 0)}
                            </div>
                            <div>
                              <strong>Standing Value</strong> —{" "}
                              {formatMoney(firmDec?.standingValueCents ?? 0)}
                            </div>
                          </div>
                          <div className="ipo-card-footnote">
                            This Name Joins No Board the Firm Follows · It Is
                            Never a Held Position
                          </div>
                        </article>
                      );
                    })
                  )}
                </section>

                <section className="ipo-panel">
                  <div className="ipo-panel-ribbon">
                    Withdrawn — The Offering Did Not Complete
                  </div>
                  {categorizedOfferings.withdrawn.length === 0 ? (
                    <p className="ipo-empty-copy">
                      No withdrawn offerings stand on the record yet.
                    </p>
                  ) : (
                    categorizedOfferings.withdrawn.map((offering) => {
                      const refundedList = state.newIssuesBook.decisions.filter(
                        (d) => d.offeringID === offering.id && d.refunded
                      );
                      return (
                        <article key={offering.id} className="ipo-card compact">
                          <div className="ipo-card-head">
                            <div>
                              <h4>{offering.name}</h4>
                              <div className="ipo-card-sub">
                                {offering.tradeLine}
                              </div>
                            </div>
                            <span
                              className="ipo-mark mark-withdrawn"
                              aria-label="Withdrawn"
                            >
                              −
                            </span>
                          </div>
                          <div className="ipo-meta-lines">
                            <div>
                              Announced for{" "}
                              {formatDateMedium(offering.offeringDate)} ·
                              Withdrawn{" "}
                              {offering.withdrawalDate
                                ? formatDateMedium(offering.withdrawalDate)
                                : ""}
                            </div>
                            {refundedList.length > 0 && (
                              <div>
                                <strong>Refunded Entire:</strong>{" "}
                                {formatMoney(
                                  refundedList.reduce(
                                    (s, d) => s + d.costCents,
                                    0
                                  )
                                )}
                              </div>
                            )}
                          </div>
                          <div className="ipo-card-footnote">
                            The Money Stands Returned Entire · No Share Was Ever
                            Issued
                          </div>
                        </article>
                      );
                    })
                  )}
                </section>
              </div>
            </>
          )}

          <p className="desk-footer-law">
            Firm allotments settle out of Firm Cash; Client Book allotments
            settle strictly out of each named client&apos;s segregated account.
            The two purses never mix.
          </p>
        </div>
      )}

      {/* ==================== TAB 2: THE VENTURE DESK (Mockup 23) ==================== */}
      {tab === "ventureDesk" && (
        <div className="venture-desk-body">
          {pendingElections.map(({ record, stage, election }) => (
            <section
              key={record.id}
              className="folio-panel rust-headed-panel"
              style={{ marginBottom: 16 }}
            >
              <h4 className="rust-panel-head">
                A Standing Election — {record.title}
              </h4>
              <p className="client-bio-para">{election.offerCopy}</p>
              <div className="slip-box" style={{ marginBottom: 10 }}>
                <div className="slip-row">
                  <span>Offer Effective</span>
                  <strong>{formatDateMedium(stage.date)}</strong>
                </div>
                <div className="slip-row">
                  <span>
                    Take the Adjustment — The New Bonds at the Desk&apos;s
                    Mark
                  </span>
                  <strong>{formatMoney(election.takenValueCents)}</strong>
                </div>
                <div className="slip-row">
                  <span>Hold Out — The Old Claim at Its Mark</span>
                  <strong>{formatMoney(stage.amountCents)}</strong>
                </div>
              </div>
              <p className="venture-pledge-note">
                The position stands unsettled until the firm answers. No
                week settles it unanswered, and the week&apos;s notices
                name it for as long as it stands.
              </p>
              <div className="ipo-btn-pair" style={{ marginTop: 8 }}>
                <button
                  type="button"
                  className="btn-era-green"
                  aria-label={`Take the Adjustment in ${record.title}`}
                  onClick={() => onDecideVentureElection(record.id, true)}
                >
                  Take the Adjustment
                </button>
                <button
                  type="button"
                  className="btn-cream"
                  aria-label={`Hold Out on ${record.title}`}
                  onClick={() => onDecideVentureElection(record.id, false)}
                >
                  Hold Out
                </button>
              </div>
            </section>
          ))}

          {(state.ventureBook.pendingPledges ?? []).length > 0 && (
            <section className="folio-panel" style={{ marginBottom: 16 }}>
              <h4>Pledges in the Post</h4>
              <div className="notice-box">
                {(state.ventureBook.pendingPledges ?? []).map((pledge) => (
                  <p key={pledge.ventureID} style={{ margin: "4px 0" }}>
                    {pledge.record.title} — pledge of{" "}
                    {formatMoney(pledge.record.allottedCents)} sent by post on{" "}
                    {formatDateMedium(pledge.pledgedDate)}; the syndicate's
                    written confirmation stands to reach the desk on{" "}
                    {formatDateMedium(pledge.confirmationDate)}, and the
                    participation seats then.
                  </p>
                ))}
              </div>
            </section>
          )}

          <section className="folio-panel" style={{ marginBottom: 16 }}>
            <h4>Current Circulars</h4>
            {openVentures.length === 0 ? (
              <div className="notice-box">
                No private venture circular stands open on the desk this
                morning. New circulars arrive on their dated offering mornings
                (none appear during the 1934 underwriting drought).
              </div>
            ) : (
              <div className="venture-circulars-grid">
                {openVentures.map((v) => (
                  <article key={v.id} className="venture-circular-card">
                    <div className="venture-circular-head">
                      <span className="desk-pill navy">New Issue Offering</span>
                      <span className="venture-circular-date">
                        Circular · {formatDateMedium(v.offerDate)}
                      </span>
                    </div>
                    <h4>{v.title}</h4>
                    <div className="ipo-card-sub">{v.instrumentLine}</div>
                    <p className="client-bio-para">{v.summary}</p>
                    <div className="slip-box" style={{ marginBottom: 10 }}>
                      <div className="slip-row">
                        <span>
                          <ConceptLink
                            term="Allotted Participation"
                            onOpenConcept={onOpenEncyclopedia}
                          />
                        </span>
                        <strong>{formatMoney(v.allottedCents)}</strong>
                      </div>
                      <div className="slip-row">
                        <span>
                          Role (
                          <ConceptLink
                            term="Participant"
                            onOpenConcept={onOpenEncyclopedia}
                          />{" "}
                          in the{" "}
                          <ConceptLink
                            term="Syndicate"
                            onOpenConcept={onOpenEncyclopedia}
                          >
                            syndicate
                          </ConceptLink>
                          )
                        </span>
                        <strong>{v.roleLabel}</strong>
                      </div>
                      <div className="slip-row">
                        <span>Closing Call Date</span>
                        <strong>{formatDateMedium(v.closingDate)}</strong>
                      </div>
                    </div>
                    <p className="venture-pledge-note">
                      Acceptance is a pledge — no cash leaves the house until
                      the closing calls the commitment on{" "}
                      {formatDateMedium(v.closingDate)}.
                    </p>
                    <div className="ipo-btn-pair" style={{ marginTop: 8 }}>
                      <button
                        type="button"
                        className="btn-era-green"
                        aria-label={`Accept Participation in ${v.title} for ${formatMoney(v.allottedCents)}`}
                        onClick={() => onDecideVentureCircular(v.id, true)}
                      >
                        Accept Participation
                      </button>
                      <button
                        type="button"
                        className="btn-cream"
                        aria-label={`Pass on ${v.title}`}
                        onClick={() => onDecideVentureCircular(v.id, false)}
                      >
                        Pass
                      </button>
                    </div>
                    <div className="ipo-source-line">{v.sourceNote}</div>
                  </article>
                ))}
              </div>
            )}
          </section>

          <section className="folio-panel">
            <h4>Venture Holdings</h4>
            {state.ventureBook.holdings.length === 0 ? (
              <div className="notice-box">
                No ventures stand on the firm&apos;s book yet. Participations
                accepted above will appear here in the order taken.
              </div>
            ) : (
              <table className="ledger-table venture-ruled-table">
                <thead>
                  <tr>
                    <th>Venture</th>
                    <th className="num">Committed</th>
                    <th>
                      <ConceptLink
                        term="Stage Reached"
                        onOpenConcept={onOpenEncyclopedia}
                      />
                    </th>
                    <th>Next Stage</th>
                    <th className="num">Value</th>
                  </tr>
                </thead>
                <tbody>
                  {state.ventureBook.holdings.map((h) => {
                    const rec =
                      h.record ??
                      data.ventureCatalog.find((v) => v.id === h.ventureID);
                    if (!rec) return null;
                    return (
                      <tr key={h.ventureID}>
                        <td>
                          <strong>{rec.title}</strong>
                          {h.owingCents > 0 && (
                            <div className="venture-owing-tag">
                              {formatMoney(h.owingCents)} owing
                            </div>
                          )}
                          {h.pendingElectionStageId && (
                            <div className="venture-owing-tag">
                              An election stands open on this holding — at
                              the head of the Venture Desk
                            </div>
                          )}
                        </td>
                        <td className="num">
                          {formatMoney(h.committedCents)}
                        </td>
                        <td>{getVentureStageReachedLabel(rec, h)}</td>
                        <td>{getVentureNextStageLabel(rec, h)}</td>
                        <td className="num">
                          <strong>{formatMoney(h.standingValueCents)}</strong>
                        </td>
                      </tr>
                    );
                  })}
                  <tr className="venture-totals-row">
                    <td>
                      <strong>Totals</strong>
                    </td>
                    <td className="num">
                      <strong>
                        {formatMoney(ventureTotals.totalCommittedCents)}
                      </strong>
                    </td>
                    <td colSpan={2} />
                    <td className="num">
                      <strong>
                        {formatMoney(ventureTotals.totalStandingValueCents)}
                      </strong>
                    </td>
                  </tr>
                </tbody>
              </table>
            )}
          </section>

          <p className="desk-footer-law">
            Ventures are carried on the capital of the firm alone. Client money
            is never used for a venture.
          </p>
        </div>
      )}

      {/* ==================== TAB 3: THE VENTURE LEDGER (Mockup 32, Book of Record) ==================== */}
      {tab === "ventureLedger" && (
        <div className="venture-ledger-body">
          <div className="venture-ledger-top">
            <p style={{ margin: 0, color: "#4b4a56", fontSize: "0.86rem" }}>
              The Venture Desk is where ventures are worked; this Ledger is
              where they are accounted, ordered by closing date.
            </p>
            <div className="standing-value-plaque">
              <span>Standing Value</span>
              <strong>
                {formatMoney(ventureTotals.totalStandingValueCents)}
              </strong>
            </div>
          </div>

          <section className="folio-panel" style={{ marginBottom: 14 }}>
            <h4>Holdings On The Book</h4>
            {ventureLedgerRows.length === 0 ? (
              <div className="notice-box">
                The Venture Ledger opens empty at the founding. Accepted
                participations from The Venture Desk are entered here in closing
                order.
              </div>
            ) : (
              <table className="ledger-table venture-ruled-table">
                <thead>
                  <tr>
                    <th>Venture</th>
                    <th className="num">Committed</th>
                    <th>
                      <ConceptLink
                        term="Stage Reached"
                        onOpenConcept={onOpenEncyclopedia}
                      />
                    </th>
                    <th className="num">Settled In Cash</th>
                    <th className="num">Standing Value</th>
                  </tr>
                </thead>
                <tbody>
                  {ventureLedgerRows.map(({ holding, record }) => (
                    <tr key={holding.ventureID}>
                      <td>
                        <strong>{record.title}</strong>
                        <div style={{ fontSize: "0.74rem", color: "#5c5a66" }}>
                          Closing {formatDateMedium(record.closingDate)}
                        </div>
                        {holding.owingCents > 0 && (
                          <div className="venture-owing-tag">
                            {formatMoney(holding.owingCents)} owing
                          </div>
                        )}
                        {holding.pendingElectionStageId && (
                          <div className="venture-owing-tag">
                            An election stands open on this holding
                          </div>
                        )}
                      </td>
                      <td className="num">
                        {formatMoney(holding.committedCents)}
                      </td>
                      <td>{getVentureStageReachedLabel(record, holding)}</td>
                      <td className="num">
                        {formatMoney(getVentureSettledInCashCents(holding))}
                      </td>
                      <td className="num">
                        <strong>
                          {formatMoney(holding.standingValueCents)}
                        </strong>
                      </td>
                    </tr>
                  ))}
                  <tr className="venture-totals-row">
                    <td>
                      <strong>Totals</strong>
                    </td>
                    <td className="num">
                      <strong>
                        {formatMoney(ventureTotals.totalCommittedCents)}
                      </strong>
                    </td>
                    <td />
                    <td className="num">
                      <strong>
                        {formatMoney(ventureTotals.totalSettledInCashCents)}
                      </strong>
                    </td>
                    <td className="num">
                      <strong>
                        {formatMoney(ventureTotals.totalStandingValueCents)}
                      </strong>
                    </td>
                  </tr>
                </tbody>
              </table>
            )}
          </section>

          <div className="ipo-two-col">
            <section className="folio-panel">
              <h4>What The Columns Mean</h4>
              <p className="client-bio-para">
                <strong>Committed:</strong> The allotted participation the firm
                pledged on the circular, called into cash at closing.
              </p>
              <p className="client-bio-para">
                <strong>Settled in Cash:</strong> Syndicate fees already paid at
                closing plus final outcome distributions once settled; interim
                marks pay nothing in cash.
              </p>
              <p className="client-bio-para" style={{ marginBottom: 0 }}>
                <strong>Standing Value:</strong> The current carrying valuation
                from the most recent landed mark or settled outcome.
              </p>
            </section>

            <section className="folio-panel rust-headed-panel">
              <h4 className="rust-panel-head">Carried To The Firm&apos;s Totals</h4>
              <div className="slip-row">
                <span>Ventures Committed</span>
                <strong>{formatMoney(ventureTotals.totalCommittedCents)}</strong>
              </div>
              <div className="slip-row">
                <span>Stages Settled In Cash</span>
                <strong>
                  {formatMoney(ventureTotals.totalSettledInCashCents)}
                </strong>
              </div>
              <div className="slip-row total">
                <span>Ventures At Standing Value</span>
                <strong>
                  {formatMoney(ventureTotals.totalStandingValueCents)}
                </strong>
              </div>
              <p className="client-bio-para" style={{ marginTop: 10, marginBottom: 0 }}>
                Open foreign obligations whose final settlements fall past
                December 1936 carry forward into Era 2 at their December 1936
                standing marks.
              </p>
            </section>
          </div>

          <p className="desk-footer-law">
            Ventures are carried on the capital of the firm alone. Client money
            is never used for a venture.
          </p>
        </div>
      )}
    </DeskFolioShell>
  );
};
