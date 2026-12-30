import React, { useMemo, useState } from "react";
import { getClientInitials } from "../../engine/clientBook";
import { liveEraBands } from "../../engine/eraClose";
import {
  formatDateMedium,
  formatMoney,
  formatQuotationOnDate,
  formatSignedMoney,
} from "../../engine/formatting";
import {
  getHoldingsMarketValueCents,
  getListedCompanies,
  getNetWorthCents,
  getPackPriceUnit,
  getPriceOnDate,
  settleWholeTransactionCents,
} from "../../engine/marketEngine";
import {
  CIRCLE_BRIDGE_STANDING,
  circleCounselFieldIds,
  circleExitSubject,
  circleMemberOf,
  circleRosterForEra,
  circleRegardWord,
  circleWarmthHandedOn,
  getVisibleCircleBio,
  introductionStanding,
  standingCounselOf,
  wholeYearsBetween,
} from "../../engine/socialBooks";
import {
  HEAD_BROKER_ID,
  brokerIdOfAccount,
  rosterOf,
  staffBrokerFor,
} from "../../engine/staffing";
import type {
  CircleInvestorRecord,
  CounselAsk,
  GameState,
  LoadedEraData,
  StepMode,
} from "../../engine/types";
import { DeskFolioShell } from "../overlays/DeskFolioShell";
import { techHoldingFor } from "../../engine/techTree";
import { executionTermsOn } from "../../engine/marketEngine";
import {
  INSTINET_NODE_ID,
  isBlockOrder,
  type OrderRoute,
} from "../../engine/routingLine";

interface InnerCircleModalProps {
  data: LoadedEraData;
  state: GameState;
  drawerOpen: boolean;
  onMeetInvestor: (investorId: string) => void;
  onDeclineInvestor: (investorId: string) => void;
  onPlaceMemberTrade: (
    investorId: string,
    companyID: string,
    side: "buy" | "sell",
    shares: number,
    route?: OrderRoute
  ) => void;
  onAskCounsel: (
    investorId: string,
    ask: CounselAsk,
    companyID?: string
  ) => void;
  onWorkCounsel: (investorId: string) => void;
  onSeatMember: (investorId: string, brokerId: string | null) => void;
  onAdvanceCalendar: () => void;
  onChangeStepMode: (mode: StepMode) => void;
  onOpenEncyclopedia: (term?: string) => void;
  onClose: () => void;
}

const RegardSegments: React.FC<{ regard: number }> = ({ regard }) => {
  const filled = Math.round(regard / 10);
  const word = circleRegardWord(regard);
  const toneClass =
    word === "A Confidant"
      ? "trust-high"
      : word === "A Trusted House"
        ? "trust-steady"
        : "trust-shaky";
  return (
    <div
      className="trust-meter-row"
      aria-label={`Regard ${regard} out of 100, ${word}`}
    >
      <div className={`trust-segments ${toneClass}`} aria-hidden="true">
        {Array.from({ length: 10 }, (_, idx) => (
          <span
            key={idx}
            className={`trust-seg ${idx < filled ? "filled" : ""}`}
          />
        ))}
      </div>
      <span className={`trust-word ${toneClass}`}>
        {word} ({regard})
      </span>
    </div>
  );
};

export const InnerCircleModal: React.FC<InnerCircleModalProps> = ({
  data,
  state,
  drawerOpen,
  onMeetInvestor,
  onDeclineInvestor,
  onPlaceMemberTrade,
  onAskCounsel,
  onWorkCounsel,
  onSeatMember,
  onAdvanceCalendar,
  onChangeStepMode,
  onOpenEncyclopedia,
  onClose,
}) => {
  const [selectedInvestorId, setSelectedInvestorId] = useState<string | null>(
    null
  );
  const [tradeCompanyId, setTradeCompanyId] = useState<string>("");
  const [tradeSide, setTradeSide] = useState<"buy" | "sell">("buy");
  const [tradeShares, setTradeShares] = useState<string>("15");
  const [counselCompanyId, setCounselCompanyId] = useState<string>("");

  const circle = state.circle;
  const unit = getPackPriceUnit(data, state.currentDate);
  const netWorthCents = useMemo(
    () => getNetWorthCents(data, state),
    [data, state]
  );
  const listedCompanies = useMemo(
    () => getListedCompanies(data, state.currentDate),
    [data, state.currentDate]
  );

  if (!circle) {
    return (
      <DeskFolioShell
        title="The Inner Circle"
        subtitle="No Circle Book Stands"
        titleId="inner-circle-folio-title"
        state={state}
        drawerOpen={drawerOpen}
        onAdvanceCalendar={onAdvanceCalendar}
        onChangeStepMode={onChangeStepMode}
        onOpenEncyclopedia={onOpenEncyclopedia}
        onClose={onClose}
      >
        <div className="notice-box">
          No circle book stands in this save. The book seats when the save is
          next carried through the house's migration door.
        </div>
      </DeskFolioShell>
    );
  }

  const roster = circleRosterForEra(data, circle.era);
  const warmth = circleWarmthHandedOn(circle);
  const bands = liveEraBands(data, state);
  const openMembers = circle.members.filter(
    (m) => m.account.closedDate === null
  );
  const currentMonth = state.currentDate.slice(0, 7);

  const visibleInvestors = roster.investors.filter((investor) => {
    const member = circleMemberOf(circle, investor.id);
    if (member) return true;
    if (circle.withdrawnUntil[investor.id]) return true;
    return investor.spanStart <= currentMonth && investor.spanEnd >= currentMonth;
  });

  const selectedInvestor: CircleInvestorRecord | null = selectedInvestorId
    ? (roster.investors.find((inv) => inv.id === selectedInvestorId) ?? null)
    : null;
  const selectedMember = selectedInvestorId
    ? circleMemberOf(circle, selectedInvestorId)
    : null;
  const selectedStanding =
    selectedInvestor && !selectedMember
      ? introductionStanding(data, state, selectedInvestor, netWorthCents)
      : null;

  const effectiveTradeCompanyId =
    tradeCompanyId && listedCompanies.some((c) => c.id === tradeCompanyId)
      ? tradeCompanyId
      : (listedCompanies[0]?.id ?? "");
  const parsedShares = Math.max(0, Math.floor(Number(tradeShares) || 0));

  // Family 8 — the Routing Line: the road a member's block
  // travels. The crossing stands only where the order is a
  // block and the house holds the network.
  const [tradeRoute, setTradeRoute] = useState<OrderRoute>("floor");
  const crossAvailable =
    techHoldingFor(state.techTree, INSTINET_NODE_ID) !== null &&
    isBlockOrder(parsedShares);
  const effectiveTradeRoute: OrderRoute = crossAvailable ? tradeRoute : "floor";
  const tradeTerms =
    effectiveTradeCompanyId && parsedShares > 0
      ? executionTermsOn(
          data,
          state,
          effectiveTradeCompanyId,
          tradeSide,
          parsedShares,
          effectiveTradeRoute
        )
      : null;

  const counselField = selectedInvestor
    ? circleCounselFieldIds(data, selectedInvestor).filter(
        (id) => getPriceOnDate(data, id, state.currentDate) !== null
      )
    : [];
  const effectiveCounselCompanyId =
    counselCompanyId && counselField.includes(counselCompanyId)
      ? counselCompanyId
      : (counselField[0] ?? "");

  const handleTradeSubmit = (e: React.FormEvent) => {
    e.preventDefault();
    if (!selectedMember || !effectiveTradeCompanyId || parsedShares <= 0) {
      return;
    }
    onPlaceMemberTrade(
      selectedMember.investorId,
      effectiveTradeCompanyId,
      tradeSide,
      parsedShares,
      effectiveTradeRoute
    );
  };

  return (
    <DeskFolioShell
      title={
        selectedInvestor
          ? `Inner Circle · ${selectedInvestor.name}`
          : "The Inner Circle"
      }
      subtitle={
        selectedInvestor
          ? selectedInvestor.knownFor
          : `The Firm's Circle In Era ${circle.era} · Warmth ${warmth === null ? "Not Yet Standing" : `${warmth} — ${bands.innerCircle}`}`
      }
      titleId="inner-circle-folio-title"
      state={state}
      drawerOpen={drawerOpen}
      onAdvanceCalendar={onAdvanceCalendar}
      onChangeStepMode={onChangeStepMode}
      onOpenEncyclopedia={onOpenEncyclopedia}
      onClose={onClose}
    >
      {selectedInvestor ? (
        <div className="client-detail-view">
          <div className="client-detail-topbar">
            <button
              type="button"
              className="pill-btn"
              onClick={() => setSelectedInvestorId(null)}
            >
              ← Back To The Circle
            </button>
            <div className="client-detail-badges">
              {selectedMember?.account.closedDate ? (
                <span className="desk-pill rust">
                  {circleExitSubject(selectedInvestor.exitKind)} ·{" "}
                  {formatDateMedium(selectedMember.account.closedDate)}
                </span>
              ) : selectedMember ? (
                <span className="desk-pill navy">Standing Member</span>
              ) : selectedStanding?.withdrawn ? (
                <span className="desk-pill rust">
                  Withdrawn Until{" "}
                  {formatDateMedium(selectedStanding.withdrawnUntilDate!)}
                </span>
              ) : selectedStanding?.meetable ? (
                <span className="desk-pill brass">
                  An Introduction Stands Ready
                </span>
              ) : (
                <span className="desk-pill navy">Not Yet Met</span>
              )}
            </div>
          </div>

          <div className="client-detail-hero">
            <div className="client-medallion large" aria-hidden="true">
              {getClientInitials(selectedInvestor.name)}
            </div>
            <div className="client-hero-meta">
              <h3>{selectedInvestor.name}</h3>
              <div className="client-hero-sub">
                {selectedInvestor.connection}
              </div>
              {selectedMember && (
                <RegardSegments regard={selectedMember.account.standing} />
              )}
              <p className="client-control-explainer">
                {selectedInvestor.knownFor}
              </p>
            </div>
          </div>

          <div className="client-detail-grid">
            <div className="client-detail-col">
              <section className="folio-panel">
                <h4>
                  {selectedInvestor.pronoun === "she" ? "Her Story" : "His Story"}
                </h4>
                {getVisibleCircleBio(selectedInvestor, state.currentDate).map(
                  (seg, idx) => (
                    <p key={idx} className="client-bio-para">
                      {seg}
                    </p>
                  )
                )}
                {selectedInvestor.contraryNote && (
                  <p className="client-bio-para">
                    <strong>On His Counsel:</strong>{" "}
                    {selectedInvestor.contraryNote}
                  </p>
                )}
              </section>

              <section className="folio-panel">
                <h4>His Terms</h4>
                <p className="client-bio-para" style={{ marginBottom: 0 }}>
                  {selectedInvestor.terms}
                </p>
              </section>

              {!selectedMember && selectedStanding && (
                <section className="folio-panel">
                  <h4>The Roads To A Meeting</h4>
                  <table className="ledger-table">
                    <tbody>
                      <tr>
                        <td>By A Client's Word</td>
                        <td>
                          {selectedStanding.bridgeClientName
                            ? `Ready — ${selectedStanding.bridgeClientName} stands at a client's standing of ${CIRCLE_BRIDGE_STANDING} or better and bridges him in.`
                            : `Wanting — he names ${selectedInvestor.bridgesClients.length === 0 ? "no client of the book" : "a client of the book whose standing must reach " + CIRCLE_BRIDGE_STANDING} before the word carries.`}
                        </td>
                      </tr>
                      <tr>
                        <td>By A Member's Acquaintance</td>
                        <td>
                          {selectedStanding.bridgeMemberName
                            ? `Ready — ${selectedStanding.bridgeMemberName} stands in the circle and knows him.`
                            : "Wanting — no member of the circle who knows him stands in it yet."}
                        </td>
                      </tr>
                      <tr>
                        <td>On The Firm's Own Standing</td>
                        <td>
                          {selectedStanding.standingThreshold
                            ? selectedStanding.standingReady
                              ? `Ready — the firm stands at ${formatMoney(netWorthCents)} of net worth, its circle book has stood open ${wholeYearsBetween(circle.openedOn, state.currentDate)} ${wholeYearsBetween(circle.openedOn, state.currentDate) === 1 ? "season" : "seasons"}, and no judgment stains its record.`
                              : `Wanting — he asks a net worth of ${formatMoney(selectedStanding.standingThreshold.netWorthCents)} and ${selectedStanding.standingThreshold.seasons} ${selectedStanding.standingThreshold.seasons === 1 ? "season" : "seasons"} survived with no bankruptcy on the firm's record. The firm stands at ${formatMoney(netWorthCents)}, its circle book open ${wholeYearsBetween(circle.openedOn, state.currentDate)} ${wholeYearsBetween(circle.openedOn, state.currentDate) === 1 ? "season" : "seasons"}${(state.bankruptcy?.events.length ?? 0) > 0 ? ", and a judgment stands on its record" : ""}.`
                            : "The record carries no standing-alone terms for him in this era; the road does not stand."}
                        </td>
                      </tr>
                      <tr>
                        <td>By His Own Market</td>
                        <td>
                          {selectedInvestor.marketRouteLabel
                            ? selectedStanding.marketReady
                              ? `Ready — the firm holds a share of ${selectedStanding.marketCompanyNames.join(", ")}, the market he is known for: ${selectedInvestor.marketRouteLabel}.`
                              : `Wanting — the firm holds no share yet of the market he is known for: ${selectedInvestor.marketRouteLabel}.`
                            : "He is known for no single market the firm can hold a share of."}
                        </td>
                      </tr>
                    </tbody>
                  </table>
                  {selectedStanding.withdrawn ? (
                    <div className="notice-box" style={{ marginTop: 12 }}>
                      He stands withdrawn until{" "}
                      {formatDateMedium(selectedStanding.withdrawnUntilDate!)}
                      {selectedStanding.withdrawnToHouse
                        ? `, his introduction gone to ${selectedStanding.withdrawnToHouse}`
                        : ", his introduction gone to another house"}
                      . When the season runs out he may be met again on
                      whatever road then stands ready.
                    </div>
                  ) : selectedStanding.meetable ? (
                    <div style={{ display: "flex", gap: 8, marginTop: 12 }}>
                      <button
                        type="button"
                        className="btn-brass"
                        onClick={() => onMeetInvestor(selectedInvestor.id)}
                      >
                        Accept His Terms And Meet Him
                      </button>
                      <button
                        type="button"
                        className="btn-outline"
                        onClick={() => onDeclineInvestor(selectedInvestor.id)}
                      >
                        Decline The Meeting
                      </button>
                    </div>
                  ) : (
                    <div className="notice-box" style={{ marginTop: 12 }}>
                      No road stands ready yet. An introduction that stands
                      ready and is left ninety days untaken withdraws to
                      another house for ninety days.
                    </div>
                  )}
                </section>
              )}

              {selectedMember && (
                <section className="folio-panel">
                  <h4>Standing With The Firm</h4>
                  <table className="ledger-table">
                    <thead>
                      <tr>
                        <th>Date</th>
                        <th>Record</th>
                        <th className="num">His Cash</th>
                      </tr>
                    </thead>
                    <tbody>
                      {selectedMember.account.history.slice(0, 12).map((h) => (
                        <tr key={h.id}>
                          <td style={{ whiteSpace: "nowrap" }}>
                            {formatDateMedium(h.date)}
                          </td>
                          <td>{h.summary}</td>
                          <td className="num">
                            {h.cashDeltaCents === 0
                              ? "—"
                              : formatSignedMoney(h.cashDeltaCents)}
                          </td>
                        </tr>
                      ))}
                    </tbody>
                  </table>
                </section>
              )}
            </div>

            {selectedMember && (
              <div className="client-detail-col">
                <section className="folio-panel">
                  <h4>{selectedInvestor.name}&apos;s Segregated Account</h4>
                  <p className="purse-law-line" style={{ marginTop: 0 }}>
                    These funds and securities belong strictly to{" "}
                    {selectedInvestor.name}. They are carried apart from{" "}
                    {state.firmName}&apos;s capital; only commissions cross
                    to the firm.
                  </p>
                  {(() => {
                    const acct = selectedMember.account;
                    const holdingsEntries = Object.entries(
                      acct.holdings
                    ).filter(([, pos]) => pos.shares > 0);
                    const secVal = getHoldingsMarketValueCents(
                      data,
                      acct.holdings,
                      state.currentDate
                    );
                    return (
                      <>
                        <div
                          className="summary-grid"
                          style={{ marginBottom: 12 }}
                        >
                          <div className="summary-card">
                            <span>His Cash</span>
                            <strong>{formatMoney(acct.cashCents)}</strong>
                          </div>
                          <div className="summary-card">
                            <span>His Securities</span>
                            <strong>{formatMoney(secVal)}</strong>
                          </div>
                          <div className="summary-card">
                            <span>Commissions Earned</span>
                            <strong className="val-up">
                              {formatMoney(acct.commissionEarnedForFirmCents)}
                            </strong>
                          </div>
                        </div>
                        {holdingsEntries.length === 0 ? (
                          <div className="notice-box">
                            No shares currently held. Cash stands ready in his
                            segregated account.
                          </div>
                        ) : (
                          <table className="ledger-table">
                            <thead>
                              <tr>
                                <th>Company</th>
                                <th className="num">Shares</th>
                                <th className="num">Quote</th>
                                <th className="num">Market Value</th>
                              </tr>
                            </thead>
                            <tbody>
                              {holdingsEntries.map(([cid, pos]) => {
                                const co = data.companiesById[cid];
                                const p =
                                  getPriceOnDate(
                                    data,
                                    cid,
                                    state.currentDate
                                  ) ?? 0;
                                const val = settleWholeTransactionCents(
                                  p,
                                  pos.shares,
                                  unit
                                );
                                return (
                                  <tr key={cid}>
                                    <td>
                                      {co?.name ?? cid}
                                      {pos.urgedShares > 0 && (
                                        <span className="desk-pill brass">
                                          {" "}
                                          {pos.urgedShares} Urged On His
                                          Counsel
                                        </span>
                                      )}
                                    </td>
                                    <td className="num">{pos.shares}</td>
                                    <td className="num">
                                      {formatQuotationOnDate(
                                        p,
                                        unit,
                                        state.currentDate,
                                        false
                                      )}
                                    </td>
                                    <td className="num">
                                      <strong>{formatMoney(val)}</strong>
                                    </td>
                                  </tr>
                                );
                              })}
                            </tbody>
                          </table>
                        )}
                        <p
                          className="client-bio-para"
                          style={{ marginBottom: 0, marginTop: 8 }}
                        >
                          <strong>Served By:</strong>{" "}
                          {staffBrokerFor(
                            rosterOf(state),
                            brokerIdOfAccount(acct)
                          )?.name ?? "The Head Broker"}
                          {" — "}
                          <label>
                            Seat the account:{" "}
                            <select
                              value={brokerIdOfAccount(acct)}
                              onChange={(e) =>
                                onSeatMember(
                                  selectedMember.investorId,
                                  e.target.value === HEAD_BROKER_ID
                                    ? null
                                    : e.target.value
                                )
                              }
                            >
                              {rosterOf(state).brokers.map((broker) => (
                                <option key={broker.id} value={broker.id}>
                                  {broker.name}
                                </option>
                              ))}
                            </select>
                          </label>
                        </p>
                      </>
                    );
                  })()}
                </section>

                {selectedMember.account.closedDate === null && (
                  <section className="folio-panel">
                    <h4>His Counsel</h4>
                    {(() => {
                      const standing = standingCounselOf(selectedMember);
                      if (standing) {
                        return (
                          <div className="slip-box">
                            <div className="slip-heading">
                              Counsel Standing · Dealt{" "}
                              {formatDateMedium(standing.dealtOn)} · Stands
                              Until {formatDateMedium(standing.expiresOn)}
                            </div>
                            <p className="slip-quote">“{standing.text}”</p>
                            <div style={{ marginTop: 10 }}>
                              <button
                                type="button"
                                className="btn-brass"
                                style={{ width: "100%" }}
                                onClick={() =>
                                  onWorkCounsel(selectedMember.investorId)
                                }
                              >
                                {standing.inverted
                                  ? "Heed The Warning"
                                  : `Work The Order — Buy ${standing.shares} ${standing.companyName}`}
                              </button>
                            </div>
                          </div>
                        );
                      }
                      if (
                        selectedMember.account.standing >= 70
                      ) {
                        return (
                          <>
                            <p className="client-bio-para">
                              He stands at A Confidant, and counsel opens.
                              Ask, and he deals a name and a round lot from
                              his field; the counsel stands a fortnight.
                            </p>
                            <div style={{ display: "flex", gap: 8, flexWrap: "wrap" }}>
                              <button
                                type="button"
                                className="pill-btn"
                                onClick={() =>
                                  onAskCounsel(
                                    selectedMember.investorId,
                                    "market"
                                  )
                                }
                              >
                                Ask On The Market
                              </button>
                              <button
                                type="button"
                                className="pill-btn"
                                onClick={() =>
                                  onAskCounsel(
                                    selectedMember.investorId,
                                    "book"
                                  )
                                }
                              >
                                Ask On The Firm Book
                              </button>
                            </div>
                            {counselField.length > 0 && (
                              <div style={{ marginTop: 10, display: "flex", gap: 8, flexWrap: "wrap", alignItems: "center" }}>
                                <label>
                                  A Company He Knows:{" "}
                                  <select
                                    value={effectiveCounselCompanyId}
                                    onChange={(e) =>
                                      setCounselCompanyId(e.target.value)
                                    }
                                  >
                                    {counselField.map((id) => (
                                      <option key={id} value={id}>
                                        {data.companiesById[id]?.name ?? id}
                                      </option>
                                    ))}
                                  </select>
                                </label>
                                <button
                                  type="button"
                                  className="pill-btn"
                                  onClick={() =>
                                    onAskCounsel(
                                      selectedMember.investorId,
                                      "company",
                                      effectiveCounselCompanyId
                                    )
                                  }
                                >
                                  Ask On This Company
                                </button>
                              </div>
                            )}
                          </>
                        );
                      }
                      return (
                        <div className="notice-box">
                          Counsel opens only at A Confidant — regard of 70 or
                          better. He stands at{" "}
                          {selectedMember.account.standing} —{" "}
                          {circleRegardWord(selectedMember.account.standing)}.
                          Attention at the monthly judgment, executions
                          worked for him, and counsel followed well are the
                          roads up.
                        </div>
                      );
                    })()}
                  </section>
                )}

                {selectedMember.account.closedDate === null && (
                  <section className="folio-panel">
                    <h4>Place Trade In His Name</h4>
                    <form onSubmit={handleTradeSubmit}>
                      <div style={{ display: "flex", gap: 8, flexWrap: "wrap", alignItems: "center" }}>
                        <label>
                          Company{" "}
                          <select
                            value={effectiveTradeCompanyId}
                            onChange={(e) => setTradeCompanyId(e.target.value)}
                          >
                            {listedCompanies.map((co) => (
                              <option key={co.id} value={co.id}>
                                {co.name}
                              </option>
                            ))}
                          </select>
                        </label>
                        <div role="radiogroup" aria-label="Side">
                          <button
                            type="button"
                            role="radio"
                            aria-checked={tradeSide === "buy"}
                            className={`pill-btn ${tradeSide === "buy" ? "active" : ""}`}
                            onClick={() => setTradeSide("buy")}
                          >
                            Buy
                          </button>
                          <button
                            type="button"
                            role="radio"
                            aria-checked={tradeSide === "sell"}
                            className={`pill-btn ${tradeSide === "sell" ? "active" : ""}`}
                            onClick={() => setTradeSide("sell")}
                          >
                            Sell
                          </button>
                        </div>
                        <label>
                          Shares{" "}
                          <input
                            type="number"
                            min={1}
                            value={tradeShares}
                            onChange={(e) => setTradeShares(e.target.value)}
                            style={{ width: 80 }}
                          />
                        </label>
                        <button type="submit" className="btn-brass">
                          {tradeSide === "buy"
                            ? "Execute Purchase For Him"
                            : "Execute Sale For Him"}
                        </button>
                      </div>
                      {crossAvailable && (
                        <div
                          role="group"
                          aria-label="The road this block travels"
                          style={{ marginTop: 10, display: "flex", gap: 8 }}
                        >
                          <button
                            type="button"
                            className={`pill-btn ${effectiveTradeRoute === "floor" ? "active" : ""}`}
                            onClick={() => setTradeRoute("floor")}
                          >
                            Work It On The Floor
                          </button>
                          <button
                            type="button"
                            className={`pill-btn ${effectiveTradeRoute === "cross" ? "active" : ""}`}
                            onClick={() => setTradeRoute("cross")}
                          >
                            Cross It Off The Floor
                          </button>
                        </div>
                      )}
                      {tradeTerms?.faceNote && (
                        <p
                          style={{
                            margin: "10px 0 0",
                            fontSize: "0.84rem",
                            lineHeight: 1.45,
                            color: "#4b4a56",
                          }}
                        >
                          {tradeTerms.faceNote}
                        </p>
                      )}
                    </form>
                  </section>
                )}
              </div>
            )}
          </div>
        </div>
      ) : (
        <>
          {/* The first layer at the folio's head (Decision 251's
              audit, Dec 28, 2026): the roster view opened on its
              cards alone, and the audit seats the moment's
              sentence here, in the folio's own line form. */}
          <p className="purse-law-line" style={{ margin: "0 0 14px" }}>
            These are the era&apos;s standing investors, the firm&apos;s
            circle: each is met on his own roads, stated on his page,
            and served in his own name once he stands a member. Regard
            well kept opens his counsel at A Confidant.
          </p>

          <div className="summary-grid" style={{ marginBottom: 16 }}>
            <div className="summary-card">
              <span>Circle Warmth</span>
              <strong>
                {warmth === null
                  ? "No Circle Has Warmed"
                  : `${warmth} — ${bands.innerCircle}`}
              </strong>
            </div>
            <div className="summary-card">
              <span>Standing Members</span>
              <strong>{openMembers.length} In The Circle</strong>
            </div>
            <div className="summary-card">
              <span>Warmth Carried In</span>
              <strong>
                {circle.warmthCarriedIn === null
                  ? "None Came In"
                  : `${circle.warmthCarriedIn}`}
              </strong>
            </div>
            <div className="summary-card">
              <span>The Register</span>
              <strong>Era {circle.era} Of The Century</strong>
            </div>
          </div>

          <h3 className="folio-subhead">The Era's Circle</h3>
          <div className="client-cards-grid">
            {visibleInvestors.map((investor) => {
              const member = circleMemberOf(circle, investor.id);
              const standing = member
                ? null
                : introductionStanding(data, state, investor, netWorthCents);
              const accountValue = member
                ? member.account.cashCents +
                  getHoldingsMarketValueCents(
                    data,
                    member.account.holdings,
                    state.currentDate
                  )
                : 0;
              return (
                <button
                  key={investor.id}
                  type="button"
                  className={`client-book-card ${member?.account.closedDate ? "is-closed" : ""}`}
                  onClick={() => setSelectedInvestorId(investor.id)}
                >
                  <div className="client-card-top">
                    <span className="client-medallion" aria-hidden="true">
                      {getClientInitials(investor.name)}
                    </span>
                    <div className="client-card-head">
                      <strong>{investor.name}</strong>
                      <span className="client-card-focus">
                        {investor.knownFor}
                      </span>
                    </div>
                  </div>
                  {member ? (
                    <RegardSegments regard={member.account.standing} />
                  ) : (
                    <div className="trust-meter-row">
                      <span className="trust-word">
                        {standing?.withdrawn
                          ? `Withdrawn Until ${formatDateMedium(standing.withdrawnUntilDate!)}`
                          : standing?.meetable
                            ? "An Introduction Stands Ready"
                            : "Not Yet Met"}
                      </span>
                    </div>
                  )}
                  <div className="client-card-foot">
                    <span>
                      {member
                        ? member.account.closedDate
                          ? `${circleExitSubject(investor.exitKind)} · Closed ${formatDateMedium(member.account.closedDate)}`
                          : `Account: ${formatMoney(accountValue)}`
                        : standing?.withdrawn && standing.withdrawnToHouse
                          ? `Gone To ${standing.withdrawnToHouse}`
                          : "His Page States The Roads"}
                    </span>
                    <span className="client-open-link">Open Page →</span>
                  </div>
                </button>
              );
            })}
          </div>
          <p className="purse-law-line" style={{ marginTop: 14 }}>
            A member's money is his own, held apart under the same wall that
            guards the client book. The firm earns only the commission on
            the trades it works for him.
          </p>
        </>
      )}
    </DeskFolioShell>
  );
};
