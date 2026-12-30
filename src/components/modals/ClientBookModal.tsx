import React, { useMemo, useState } from "react";
import {
  getClientInitials,
  getControlStyleExplainer,
  getControlStyleLabel,
  getRosterRecordById,
  getStandingWord,
  getTemperamentLabel,
  getTotalClientFundsCents,
  getVisibleClientBio,
} from "../../engine/clientBook";
import {
  buyEtfForClient,
  computeFixedNyseCommission,
  etfPriceCents,
  etfRecordsStanding,
  executionTermsOn,
  getHoldingsMarketValueCents,
  getListedCompanies,
  getPackPriceUnit,
  getPriceOnDate,
  getTapePriceOnDate,
  indexFundHoldingValueCents,
  indexFundStanding,
  indexFundUnitValueCents,
  indexFundWindowOpen,
  openWireAccount,
  placeClientInIndexFund,
  redeemClientFromIndexFund,
  sellEtfForClient,
  settleWholeTransactionCents,
  wireAccountOpen,
  wireBuyFractionalShares,
  wireBuyShares,
  wireConnectionHeld,
  websiteHeld,
  clientPortalLine,
  householdsOf,
  clientSystemRecord,
  techSeatsOf,
  CLIENT_RELATIONSHIP_NODE_ID,
  wireFractionalStanding,
  wireSellFractionalShares,
  wireSellShares,
  wireStanding,
  wireStandingLine,
  type InstrumentResult,
} from "../../engine/marketEngine";
import {
  formatDateMedium,
  formatMoney,
  formatQuotationOnDate,
  formatSignedMoney,
} from "../../engine/formatting";
import {
  circleRegardWord,
  circleWarmthHandedOn,
} from "../../engine/socialBooks";
import { techHoldingFor } from "../../engine/techTree";
import {
  INSTINET_NODE_ID,
  OMS_NODE_ID,
  isBlockOrder,
  type OrderRoute,
} from "../../engine/routingLine";
import {
  HEAD_BROKER_ID,
  brokerIdOfAccount,
  rosterOf,
  staffBrokerFor,
} from "../../engine/staffing";
import type { GameState, LoadedEraData, StepMode } from "../../engine/types";
import { ConceptLink } from "../overlays/ConceptLink";
import { DeskFolioShell } from "../overlays/DeskFolioShell";

interface ClientBookModalProps {
  data: LoadedEraData;
  state: GameState;
  drawerOpen: boolean;
  onOpenCircle: () => void;
  onExecutePendingOrder: (clientId: string) => void;
  onPlaceClientTrade: (
    clientId: string,
    companyID: string,
    side: "buy" | "sell",
    shares: number,
    route?: OrderRoute
  ) => void;
  /** The Order Management System's door (Family 8 — the Routing Line): one order worked across the named accounts in a single act. */
  onAllocateClientOrder?: (
    companyID: string,
    side: "buy" | "sell",
    totalShares: number,
    clientIds: string[]
  ) => void;
  onInstrumentCall: (
    call: (d: LoadedEraData, s: GameState) => InstrumentResult
  ) => void;
  onTradeCompany: (companyID: string) => void;
  onAdvanceCalendar: () => void;
  onChangeStepMode: (mode: StepMode) => void;
  onOpenEncyclopedia: (term?: string) => void;
  onClose: () => void;
}

const TrustSegments: React.FC<{ standing: number }> = ({ standing }) => {
  const filled = Math.round(standing / 10);
  const word = getStandingWord(standing);
  const toneClass =
    word === "High"
      ? "trust-high"
      : word === "Steady"
        ? "trust-steady"
        : "trust-shaky";
  return (
    <div
      className="trust-meter-row"
      aria-label={`Relationship standing ${standing} out of 100, ${word}`}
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
        {word} ({standing})
      </span>
    </div>
  );
};

export const ClientBookModal: React.FC<ClientBookModalProps> = ({
  data,
  state,
  drawerOpen,
  onOpenCircle,
  onExecutePendingOrder,
  onPlaceClientTrade,
  onAllocateClientOrder,
  onInstrumentCall,
  onTradeCompany,
  onAdvanceCalendar,
  onChangeStepMode,
  onOpenEncyclopedia,
  onClose,
}) => {
  const [selectedClientId, setSelectedClientId] = useState<string | null>(null);
  const [tradeCompanyId, setTradeCompanyId] = useState<string>("");
  const [tradeSide, setTradeSide] = useState<"buy" | "sell">("buy");
  const [tradeShares, setTradeShares] = useState<string>("15");

  // Family 8 — the Routing Line: the road a client block
  // travels, and the Order Management System's one order
  // across accounts.
  const [tradeRoute, setTradeRoute] = useState<OrderRoute>("floor");
  const [omsCompanyId, setOmsCompanyId] = useState<string>("");
  const [omsSide, setOmsSide] = useState<"buy" | "sell">("buy");
  const [omsShares, setOmsShares] = useState<string>("100");
  const [omsClientIds, setOmsClientIds] = useState<string[]>([]);

  // Step 10 — Instruments: the client-side desks' ticket state.
  const [indexFundAmount, setIndexFundAmount] = useState<string>("1000");
  const [indexFundRedeemAmount, setIndexFundRedeemAmount] =
    useState<string>("1000");
  const [clientFundId, setClientFundId] = useState<string>("");
  const [clientFundShares, setClientFundShares] = useState<string>("10");
  const [wireSharesInput, setWireSharesInput] = useState<string>("10");
  const [wireMilliInput, setWireMilliInput] = useState<string>("500");

  const unit = getPackPriceUnit(data, state.currentDate);
  const listedCompanies = useMemo(
    () => getListedCompanies(data, state.currentDate),
    [data, state.currentDate]
  );

  const clientBook = state.clientBook;
  const totalClientFundsCents = useMemo(
    () => getTotalClientFundsCents(clientBook),
    [clientBook]
  );

  const activeClients = clientBook.keyClients.filter(
    (c) => c.closedDate === null
  );
  const closedClients = clientBook.keyClients.filter(
    (c) => c.closedDate !== null
  );
  const totalClientCommissions = clientBook.keyClients.reduce(
    (sum, c) => sum + c.commissionEarnedForFirmCents,
    0
  );

  const selectedAccount = selectedClientId
    ? (clientBook.keyClients.find((c) => c.id === selectedClientId) ?? null)
    : null;
  const selectedRecord = selectedClientId
    ? getRosterRecordById(data.clientRoster, selectedClientId)
    : null;

  // Family 9 — the Wire and the Website (Gregory's rulings,
  // Dec 29, 2026): the relationship system's households and the
  // selected account's system record, read from the book's own
  // records where the system's seats reach.
  const staffBrokerIds = rosterOf(state).brokers.map((b) => b.id);
  const households =
    techSeatsOf(state, CLIENT_RELATIONSHIP_NODE_ID) > 0
      ? householdsOf(clientBook, data.clientRoster)
      : [];
  const selectedSystemRecord = selectedAccount
    ? clientSystemRecord(
        state,
        selectedAccount,
        data.clientRoster,
        staffBrokerIds
      )
    : null;

  const effectiveTradeCompanyId =
    tradeCompanyId && listedCompanies.some((c) => c.id === tradeCompanyId)
      ? tradeCompanyId
      : (listedCompanies[0]?.id ?? "");

  const parsedShares = Math.max(0, Math.floor(Number(tradeShares) || 0));
  const tradePriceCount = effectiveTradeCompanyId
    ? getTapePriceOnDate(data, effectiveTradeCompanyId, state.currentDate)
    : null;
  // The execution standing (Family 8): the ticket's principal
  // is the principal the order fills at, on the road it
  // travels — the crossing standing only where the order is a
  // block and the house holds the network.
  const instinetHeld =
    techHoldingFor(state.techTree, INSTINET_NODE_ID) !== null;
  const crossAvailable = instinetHeld && isBlockOrder(parsedShares);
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
  const tradePrincipalCents =
    tradeTerms !== null
      ? tradeTerms.principalCents
      : tradePriceCount !== null && parsedShares > 0
        ? settleWholeTransactionCents(tradePriceCount, parsedShares, unit)
        : 0;
  const tradeCommission =
    tradePriceCount !== null && parsedShares > 0
      ? computeFixedNyseCommission(tradePriceCount, parsedShares, unit)
      : { cents: 0, rateLabel: "" };

  const handleDirectClientTradeSubmit = (e: React.FormEvent) => {
    e.preventDefault();
    if (!selectedAccount || !effectiveTradeCompanyId || parsedShares <= 0) {
      return;
    }
    onPlaceClientTrade(
      selectedAccount.id,
      effectiveTradeCompanyId,
      tradeSide,
      parsedShares,
      effectiveTradeRoute
    );
  };

  const omsHeld = techHoldingFor(state.techTree, OMS_NODE_ID) !== null;
  const omsCompanyEffective =
    omsCompanyId && listedCompanies.some((c) => c.id === omsCompanyId)
      ? omsCompanyId
      : (listedCompanies[0]?.id ?? "");
  const omsParsedShares = Math.max(0, Math.floor(Number(omsShares) || 0));
  const toggleOmsClient = (clientId: string) => {
    setOmsClientIds((current) =>
      current.includes(clientId)
        ? current.filter((id) => id !== clientId)
        : [...current, clientId]
    );
  };
  const handleOmsSubmit = (e: React.FormEvent) => {
    e.preventDefault();
    if (!onAllocateClientOrder || !omsCompanyEffective) return;
    onAllocateClientOrder(
      omsCompanyEffective,
      omsSide,
      omsParsedShares,
      omsClientIds
    );
  };

  return (
    <DeskFolioShell
      title={
        selectedRecord
          ? `Client Detail · ${selectedRecord.name}`
          : "The Client Book · Your Clients"
      }
      subtitle={
        selectedRecord
          ? `${selectedRecord.investsIn} · ${getControlStyleLabel(selectedRecord.controlStyle)} Account`
          : "Segregated Key Accounts And The Pooled Book · The Standing Street Roster"
      }
      titleId="client-book-folio-title"
      state={state}
      drawerOpen={drawerOpen}
      onAdvanceCalendar={onAdvanceCalendar}
      onChangeStepMode={onChangeStepMode}
      onOpenEncyclopedia={onOpenEncyclopedia}
      onClose={onClose}
    >
      {/* Two Purses Side-by-Side (Mockup 9 v2, Decision 98) */}
      <div className="two-purses-header">
        <div className="purse-card firm-purse">
          <span>Firm Cash (House Capital)</span>
          <strong>{formatMoney(state.cashCents)}</strong>
        </div>
        <div className="purse-card client-purse">
          <span>
            Client Funds Held (
            <ConceptLink
              term="Segregated Client Account"
              onOpenConcept={onOpenEncyclopedia}
            >
              Segregated Wall
            </ConceptLink>
            )
          </span>
          <strong>{formatMoney(totalClientFundsCents)}</strong>
        </div>
      </div>
      <p className="purse-law-line">
        Client funds belong to the clients and are never the money of the firm.
        Executing client orders earns the house only the{" "}
        <ConceptLink
          term="Fixed Exchange Commission"
          onOpenConcept={onOpenEncyclopedia}
        />
        .
      </p>
      {/* Step 10 — Instruments: the wire's standing statement
          stands on the book from its morning (Decisions 146,
          156, 168, 184, 185). */}
      {wireStandingLine(state.currentDate) && (
        <p className="purse-law-line">
          {wireStandingLine(state.currentDate)}
        </p>
      )}
      {/* Family 9 — the Client Portal (Item 2): the book's
          second road stands named on its face while the portal
          stands. */}
      {clientPortalLine(state) && (
        <p className="purse-law-line">{clientPortalLine(state)}</p>
      )}

      {/* Family 8 — the Routing Line: the Order Management
          System's one order across accounts, standing only
          where the house holds the system. The order is
          checked before it goes, every leg against its
          account, and a refusal names its reason. */}
      {omsHeld && (
        <section className="folio-panel" style={{ marginBottom: 14 }}>
          <h4>The Order Management System — One Order Across Accounts</h4>
          <p className="client-bio-para">
            One order, created once: name the issue, the side, and the
            whole quantity, and name the accounts it stands across.
            The system allocates it as the blotter allocates it —
            equal lots, the remainder one share each to the first
            accounts named — and checks every leg against its account
            before any leg goes. A leg that would breach its
            account&apos;s cash, its holding, or its posture refuses
            the whole order, with the reason on its face.
          </p>
          <form onSubmit={handleOmsSubmit}>
            <div className="side-toggle">
              <button
                type="button"
                className={`side-btn ${omsSide === "buy" ? "active-buy" : ""}`}
                onClick={() => setOmsSide("buy")}
              >
                Buy For The Named Accounts
              </button>
              <button
                type="button"
                className={`side-btn ${omsSide === "sell" ? "active-sell" : ""}`}
                onClick={() => setOmsSide("sell")}
              >
                Sell For The Named Accounts
              </button>
            </div>
            <div style={{ marginBottom: 8 }}>
              <label htmlFor="oms-company" className="field-label">
                Listed Issue
              </label>
              <select
                id="oms-company"
                className="text-input"
                value={omsCompanyEffective}
                onChange={(e) => setOmsCompanyId(e.target.value)}
              >
                {listedCompanies.map((c) => (
                  <option key={c.id} value={c.id}>
                    {c.eraAbbreviation ?? c.name} ({c.industry})
                  </option>
                ))}
              </select>
            </div>
            <div style={{ marginBottom: 10 }}>
              <label htmlFor="oms-shares" className="field-label">
                Whole Shares, Across All The Named Accounts
              </label>
              <input
                id="oms-shares"
                type="number"
                min={1}
                step={1}
                className="text-input"
                value={omsShares}
                onChange={(e) => setOmsShares(e.target.value)}
              />
            </div>
            <div style={{ marginBottom: 10 }}>
              <span className="field-label">The Accounts It Stands Across</span>
              {clientBook.keyClients
                .filter((account) => account.closedDate === null)
                .map((account) => {
                  const record = getRosterRecordById(
                    data.clientRoster,
                    account.id
                  );
                  return (
                    <label
                      key={account.id}
                      style={{
                        display: "block",
                        fontSize: "0.86rem",
                        lineHeight: 1.6,
                      }}
                    >
                      <input
                        type="checkbox"
                        checked={omsClientIds.includes(account.id)}
                        onChange={() => toggleOmsClient(account.id)}
                      />{" "}
                      {record?.name ?? account.id} —{" "}
                      {record
                        ? getControlStyleLabel(record.controlStyle)
                        : ""}{" "}
                      · cash {formatMoney(account.cashCents)} · holds{" "}
                      {account.holdings[omsCompanyEffective]?.shares ?? 0} of
                      the named issue
                    </label>
                  );
                })}
            </div>
            <button
              type="submit"
              className="btn-brass"
              style={{ width: "100%" }}
              disabled={
                !onAllocateClientOrder ||
                omsParsedShares <= 0 ||
                omsClientIds.length === 0
              }
            >
              Check The Order And Work It
            </button>
          </form>
        </section>
      )}

      {selectedAccount && selectedRecord ? (
        /* ==================== CLIENT DETAIL VIEW (Mockup 11) ==================== */
        <div className="client-detail-view">
          <div className="client-detail-topbar">
            <button
              type="button"
              className="pill-btn"
              onClick={() => setSelectedClientId(null)}
            >
              ← Back To Your Clients
            </button>
            <div className="client-detail-badges">
              <span className="desk-pill navy">
                {getControlStyleLabel(selectedRecord.controlStyle)}
              </span>
              <span className="desk-pill brass">
                {getTemperamentLabel(selectedRecord.patience)}
              </span>
              {selectedAccount.closedDate && (
                <span className="desk-pill rust">
                  Account Closed · {formatDateMedium(selectedAccount.closedDate)}
                </span>
              )}
            </div>
          </div>

          <div className="client-detail-hero">
            <div className="client-medallion large" aria-hidden="true">
              {getClientInitials(selectedRecord.name)}
            </div>
            <div className="client-hero-meta">
              <h3>{selectedRecord.name}</h3>
              <div className="client-hero-sub">
                Invests In: <strong>{selectedRecord.investsIn}</strong> · Joined{" "}
                {formatDateMedium(selectedAccount.joinedDate)}
              </div>
              <TrustSegments standing={selectedAccount.standing} />
              <p className="client-control-explainer">
                <strong>
                  {getControlStyleLabel(selectedRecord.controlStyle)}:
                </strong>{" "}
                {getControlStyleExplainer(selectedRecord.controlStyle)}
              </p>
            </div>
          </div>

          {selectedAccount.closedDate && selectedRecord.exitLine && (
            <div className="notice-box" style={{ marginBottom: 14 }}>
              <strong>Account Record Preserved:</strong>{" "}
              {selectedRecord.exitLine}
            </div>
          )}

          {/* Family 9 — the Client Relationship System (Item 5):
              where the system's seats reach this account's
              broker, the client's whole record stands at hand on
              his page; without the system the green book's
              memory governs and no record stands. */}
          {selectedSystemRecord && (
            <div className="notice-box" style={{ marginBottom: 14 }}>
              <strong>The System Record:</strong> On the book since{" "}
              {formatDateMedium(selectedSystemRecord.joinedDate)} · Standing{" "}
              {selectedSystemRecord.standing} (
              {getStandingWord(selectedSystemRecord.standing)}) ·{" "}
              {selectedSystemRecord.ordersExecuted}{" "}
              {selectedSystemRecord.ordersExecuted === 1 ? "order" : "orders"}{" "}
              worked · {formatMoney(selectedSystemRecord.commissionEarnedForFirmCents)}{" "}
              of commissions earned for the house ·{" "}
              {selectedSystemRecord.holdingsCount}{" "}
              {selectedSystemRecord.holdingsCount === 1 ? "name" : "names"}{" "}
              presently held · {selectedSystemRecord.historyEntries} entries
              in the account's own history
              {selectedSystemRecord.wireOpenedOn
                ? ` · the wire account open since ${formatDateMedium(selectedSystemRecord.wireOpenedOn)}`
                : ""}
              {selectedSystemRecord.householdSurname
                ? ` · stands in the ${selectedSystemRecord.householdSurname} household, ${selectedSystemRecord.householdSize} accounts on one face in the book's Households.`
                : "."}
            </div>
          )}

          {/* Pending Signed Order Slip (if any) */}
          {selectedAccount.closedDate === null &&
            selectedAccount.activeOrder?.status === "pending" && (() => {
              const ord = selectedAccount.activeOrder;
              const ordCo = data.companiesById[ord.companyID];
              const ordPrice = ordCo
                ? getTapePriceOnDate(data, ord.companyID, state.currentDate)
                : null;
              if (!ordCo || ordPrice === null) return null;
              const ordPrincipal = settleWholeTransactionCents(
                ordPrice,
                ord.shares,
                unit
              );
              const ordComm = computeFixedNyseCommission(
                ordPrice,
                ord.shares,
                unit
              );
              return (
                <div className="slip-box" style={{ marginBottom: 14 }}>
                  <div className="slip-heading">
                    Signed Client Order Slip · {formatDateMedium(ord.date)} (Open{" "}
                    {ord.weeksOpen} {ord.weeksOpen === 1 ? "week" : "weeks"})
                  </div>
                  <p className="slip-quote">“{ord.note}”</p>
                  <div className="slip-row">
                    <span>Instruction</span>
                    <strong>
                      {ord.side === "buy" ? "Buy" : "Sell"} {ord.shares}{" "}
                      {ordCo.eraAbbreviation ?? ordCo.name}
                    </strong>
                  </div>
                  <div className="slip-row">
                    <span>Verified Quotation</span>
                    <span>{formatQuotationOnDate(ordPrice, unit, state.currentDate, true)}</span>
                  </div>
                  <div className="slip-row">
                    <span>Client Principal</span>
                    <span>{formatMoney(ordPrincipal)}</span>
                  </div>
                  <div className="slip-row total">
                    <span>Brokerage Commission Earned By Firm</span>
                    <span className="val-up">+{formatMoney(ordComm.cents)}</span>
                  </div>
                  <div style={{ marginTop: 10 }}>
                    <button
                      type="button"
                      className="btn-brass"
                      style={{ width: "100%" }}
                      onClick={() => onExecutePendingOrder(selectedAccount.id)}
                    >
                      Execute Signed Client Order (+{formatMoney(ordComm.cents)})
                    </button>
                  </div>
                </div>
              );
            })()}

          <div className="client-detail-grid">
            {/* Left Column: Biography, Style, Instructions, Relationship History */}
            <div className="client-detail-col">
              <section className="folio-panel">
                <h4>
                  {selectedRecord.pronoun === "she" ? "Her Story" : "His Story"}
                </h4>
                {getVisibleClientBio(selectedRecord, state.currentDate).map(
                  (seg, idx) => (
                    <p key={idx} className="client-bio-para">
                      {seg}
                    </p>
                  )
                )}
              </section>

              <section className="folio-panel">
                <h4>Style And Standing Instructions</h4>
                <p className="client-bio-para">
                  <strong>Temperament:</strong>{" "}
                  {getTemperamentLabel(selectedRecord.patience)} —{" "}
                  {selectedRecord.style}
                </p>
                <p className="client-bio-para" style={{ marginBottom: 0 }}>
                  <strong>Standing Instructions:</strong>{" "}
                  {selectedRecord.instruction}
                </p>
                <p
                  className="client-bio-para"
                  style={{ marginBottom: 0, marginTop: 8 }}
                >
                  <strong>Served By:</strong>{" "}
                  {staffBrokerFor(
                    rosterOf(state),
                    brokerIdOfAccount(selectedAccount)
                  )?.name ?? "The Head Broker"}
                  {" — "}
                  the account stands in{" "}
                  {brokerIdOfAccount(selectedAccount) === HEAD_BROKER_ID
                    ? "the head broker's"
                    : "this broker's"}{" "}
                  book, and its commissions follow it. The seating is
                  kept in the Ledger's Staffing book.
                </p>
              </section>

              <section className="folio-panel">
                <h4>Standing With The Firm</h4>
                <table className="ledger-table">
                  <thead>
                    <tr>
                      <th>Date</th>
                      <th>Record</th>
                      <th className="num">Client Cash</th>
                    </tr>
                  </thead>
                  <tbody>
                    {selectedAccount.history.slice(0, 12).map((h) => (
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
            </div>

            {/* Right Column: Segregated Account Holdings + Direct Client Order Ticket */}
            <div className="client-detail-col">
              <section className="folio-panel">
                <h4>
                  {selectedRecord.name}&apos;s Segregated Account
                </h4>
                <p className="purse-law-line" style={{ marginTop: 0 }}>
                  These funds and securities belong strictly to{" "}
                  {selectedRecord.name}. They are carried apart from{" "}
                  {state.firmName}&apos;s capital.
                </p>

                {(() => {
                  const holdingsEntries = Object.entries(
                    selectedAccount.holdings
                  ).filter(([, pos]) => pos.shares > 0);
                  const secVal = getHoldingsMarketValueCents(
                    data,
                    selectedAccount.holdings,
                    state.currentDate
                  );
                  const pronounPos =
                    selectedRecord.pronoun === "she" ? "her" : "his";

                  if (
                    selectedAccount.cashCents === 0 &&
                    holdingsEntries.length === 0
                  ) {
                    return (
                      <div className="notice-box">
                        No funds placed yet. Shares bought for {pronounPos}{" "}
                        account will stand here.
                      </div>
                    );
                  }

                  return (
                    <>
                      <div className="summary-grid" style={{ marginBottom: 12 }}>
                        <div className="summary-card">
                          <span>Client Cash</span>
                          <strong>
                            {formatMoney(selectedAccount.cashCents)}
                          </strong>
                        </div>
                        <div className="summary-card">
                          <span>Client Securities</span>
                          <strong>{formatMoney(secVal)}</strong>
                        </div>
                        <div className="summary-card">
                          <span>Commissions Earned</span>
                          <strong className="val-up">
                            {formatMoney(
                              selectedAccount.commissionEarnedForFirmCents
                            )}
                          </strong>
                        </div>
                      </div>

                      {holdingsEntries.length === 0 ? (
                        <div className="notice-box">
                          No shares currently held. Cash stands ready in{" "}
                          {pronounPos} segregated account.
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
                                getPriceOnDate(data, cid, state.currentDate) ??
                                0;
                              const val = settleWholeTransactionCents(
                                p,
                                pos.shares,
                                unit
                              );
                              return (
                                <tr key={cid}>
                                  <td>
                                    <button
                                      type="button"
                                      className="inline-company-door"
                                      onClick={() => onTradeCompany(cid)}
                                      title="Open this company on the Trading Floor"
                                    >
                                      {co?.name ?? cid}
                                    </button>
                                  </td>
                                  <td className="num">{pos.shares}</td>
                                  <td className="num">
                                    {formatQuotationOnDate(p, unit, state.currentDate, false)}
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
                    </>
                  );
                })()}
              </section>

              {/* Direct Client Order Ticket (for active Discretionary / Advisory accounts) */}
              {selectedAccount.closedDate === null && (
                <section className="folio-panel">
                  <h4>Place Trade In Client Name</h4>
                  {selectedRecord.controlStyle === "mandate" ? (
                    <div className="notice-box">
                      {selectedRecord.name} holds a <strong>Mandate</strong>{" "}
                      account. Execute signed order slips above when they arrive
                      and never trade without written instruction.
                    </div>
                  ) : selectedAccount.cashCents === 0 &&
                    Object.keys(selectedAccount.holdings).length === 0 ? (
                    <div className="notice-box">
                      Awaiting client wire deposit before trades may be placed
                      in {selectedRecord.name}&apos;s name.
                    </div>
                  ) : (
                    <form onSubmit={handleDirectClientTradeSubmit}>
                      <div className="side-toggle">
                        <button
                          type="button"
                          className={`side-btn ${tradeSide === "buy" ? "active-buy" : ""}`}
                          onClick={() => setTradeSide("buy")}
                        >
                          Buy For Client
                        </button>
                        <button
                          type="button"
                          className={`side-btn ${tradeSide === "sell" ? "active-sell" : ""}`}
                          onClick={() => setTradeSide("sell")}
                        >
                          Sell Client Shares (
                          {selectedAccount.holdings[effectiveTradeCompanyId]
                            ?.shares ?? 0}{" "}
                          Held)
                        </button>
                      </div>

                      <div style={{ marginBottom: 8 }}>
                        <label
                          htmlFor="client-trade-company"
                          className="field-label"
                        >
                          Listed Issue
                        </label>
                        <select
                          id="client-trade-company"
                          className="text-input"
                          value={effectiveTradeCompanyId}
                          onChange={(e) => setTradeCompanyId(e.target.value)}
                        >
                          {listedCompanies.map((c) => {
                            const p =
                              getPriceOnDate(data, c.id, state.currentDate) ??
                              0;
                            return (
                              <option key={c.id} value={c.id}>
                                {c.eraAbbreviation ?? c.name} —{" "}
                                {formatQuotationOnDate(p, unit, state.currentDate, false)} ({c.industry})
                              </option>
                            );
                          })}
                        </select>
                      </div>

                      <div style={{ marginBottom: 10 }}>
                        <label
                          htmlFor="client-trade-shares"
                          className="field-label"
                        >
                          Whole Shares
                        </label>
                        <div style={{ display: "flex", gap: 6 }}>
                          <input
                            id="client-trade-shares"
                            type="number"
                            min={1}
                            step={1}
                            className="text-input"
                            value={tradeShares}
                            onChange={(e) => setTradeShares(e.target.value)}
                          />
                          <button
                            type="button"
                            className="pill-btn"
                            onClick={() => setTradeShares("10")}
                          >
                            10
                          </button>
                          <button
                            type="button"
                            className="pill-btn"
                            onClick={() => setTradeShares("25")}
                          >
                            25
                          </button>
                        </div>
                      </div>

                      <div className="slip-box">
                        <div className="slip-row">
                          <span>Client Principal</span>
                          <span>{formatMoney(tradePrincipalCents)}</span>
                        </div>
                        <div className="slip-row">
                          <span>Firm Commission ({tradeCommission.rateLabel})</span>
                          <span className="val-up">
                            +{formatMoney(tradeCommission.cents)}
                          </span>
                        </div>
                        <div className="slip-row total">
                          <span>
                            {tradeSide === "buy"
                              ? "Client Cash Debit"
                              : "Client Cash Credit"}
                          </span>
                          <span>
                            {tradeSide === "buy"
                              ? formatMoney(
                                  tradePrincipalCents + tradeCommission.cents
                                )
                              : formatMoney(
                                  Math.max(
                                    0,
                                    tradePrincipalCents - tradeCommission.cents
                                  )
                                )}
                          </span>
                        </div>
                      </div>

                      {crossAvailable && (
                        <div
                          role="group"
                          aria-label="The road this block travels"
                          style={{ margin: "0 0 10px", display: "flex", gap: 8 }}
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
                            margin: "0 0 10px",
                            fontSize: "0.84rem",
                            lineHeight: 1.45,
                            color: "#4b4a56",
                          }}
                        >
                          {tradeTerms.faceNote}
                        </p>
                      )}

                      <button
                        type="submit"
                        className="btn-brass"
                        style={{ width: "100%" }}
                        disabled={
                          parsedShares <= 0 ||
                          (tradeSide === "buy" &&
                            selectedAccount.cashCents <
                              tradePrincipalCents + tradeCommission.cents) ||
                          (tradeSide === "sell" &&
                            (selectedAccount.holdings[effectiveTradeCompanyId]
                              ?.shares ?? 0) < parsedShares)
                        }
                      >
                        {tradeSide === "buy"
                          ? `Execute Purchase For ${selectedRecord.name}`
                          : `Execute Sale For ${selectedRecord.name}`}
                      </button>
                    </form>
                  )}
                </section>
              )}

              {/* Step 10 — Instruments: the index fund window, the
                  funds in the client's own account, and the wire
                  (Decisions 135, 145, 146, 189). Each stands only
                  from its own morning. */}
              {selectedAccount.closedDate === null &&
                (indexFundStanding(state.currentDate) ||
                  wireStanding(state.currentDate) ||
                  etfRecordsStanding(state.currentDate).length > 0) && (
                  <section className="folio-panel">
                    <h4>Funds And The Wire</h4>

                    {indexFundStanding(state.currentDate) && (
                      <>
                        <p className="client-bio-para">
                          <strong>
                            The First Index Investment Trust.
                          </strong>{" "}
                          {selectedAccount.indexFund &&
                          selectedAccount.indexFund.unitsMilli > 0
                            ? `${selectedRecord.name} holds ${(selectedAccount.indexFund.unitsMilli / 1000).toFixed(3)} units, standing at ${formatMoney(indexFundHoldingValueCents(data, selectedAccount.indexFund, state.currentDate) ?? 0)} on this morning's unit value of ${formatMoney(indexFundUnitValueCents(data, state.currentDate) ?? 0)}.`
                            : "No standing in the fund stands in this account."}
                        </p>
                        {indexFundWindowOpen(state.currentDate) ? (
                          <div
                            style={{
                              display: "flex",
                              gap: 6,
                              marginBottom: 10,
                            }}
                          >
                            <input
                              type="number"
                              min={1}
                              step={1}
                              className="text-input"
                              aria-label="Placement amount in cents"
                              value={indexFundAmount}
                              onChange={(e) =>
                                setIndexFundAmount(e.target.value)
                              }
                            />
                            <button
                              type="button"
                              className="btn-brass"
                              onClick={() =>
                                onInstrumentCall((d, s) =>
                                  placeClientInIndexFund(
                                    d,
                                    s,
                                    selectedAccount.id,
                                    Math.floor(
                                      Number(indexFundAmount) || 0
                                    )
                                  )
                                )
                              }
                            >
                              Place At The Window (Amount In Cents)
                            </button>
                          </div>
                        ) : (
                          <p className="client-bio-para">
                            The window stands closed: since the no-load
                            turn of early 1977 the fund is held directly,
                            and the desk places no client in it. A holding
                            already standing may be redeemed at the desk
                            below — the fund redeems on demand, at the
                            morning{"'"}s unit value, in whole or in part.
                          </p>
                        )}
                        {selectedAccount.indexFund &&
                          selectedAccount.indexFund.unitsMilli > 0 && (
                            <div
                              style={{
                                display: "flex",
                                gap: 6,
                                marginBottom: 10,
                              }}
                            >
                              <input
                                type="number"
                                min={1}
                                step={1}
                                className="text-input"
                                aria-label="Redemption amount in cents"
                                value={indexFundRedeemAmount}
                                onChange={(e) =>
                                  setIndexFundRedeemAmount(e.target.value)
                                }
                              />
                              <button
                                type="button"
                                className="btn-brass"
                                onClick={() =>
                                  onInstrumentCall((d, s) =>
                                    redeemClientFromIndexFund(
                                      d,
                                      s,
                                      selectedAccount.id,
                                      Math.floor(
                                        Number(indexFundRedeemAmount) || 0
                                      )
                                    )
                                  )
                                }
                              >
                                Redeem At The Desk (Amount In Cents)
                              </button>
                            </div>
                          )}
                      </>
                    )}

                    {etfRecordsStanding(state.currentDate).length > 0 &&
                      (() => {
                        const funds = etfRecordsStanding(state.currentDate);
                        const fund =
                          funds.find((r) => r.id === clientFundId) ??
                          funds[0]!;
                        const price = etfPriceCents(
                          data,
                          fund,
                          state.currentDate
                        );
                        const held =
                          selectedAccount.etfHoldings?.[fund.id]?.shares ??
                          0;
                        const sharesParsed = Math.max(
                          0,
                          Math.floor(Number(clientFundShares) || 0)
                        );
                        return (
                          <>
                            <p className="client-bio-para">
                              <strong>Exchange-Traded Funds.</strong>{" "}
                              {price !== null
                                ? `${fund.symbol} stands at the computed standing of ${formatMoney(price)} a share this week, and this account holds ${held} shares.`
                                : `${fund.symbol} stands named and dated, and unpriced: no measure stands for this week, and nothing trades on silence. This account holds ${held} shares.`}
                            </p>
                            <div
                              style={{
                                display: "flex",
                                gap: 6,
                                flexWrap: "wrap",
                                marginBottom: 10,
                              }}
                            >
                              <select
                                className="text-input"
                                aria-label="Fund"
                                value={fund.id}
                                onChange={(e) =>
                                  setClientFundId(e.target.value)
                                }
                              >
                                {funds.map((r) => (
                                  <option key={r.id} value={r.id}>
                                    {r.symbol} — {r.name}
                                  </option>
                                ))}
                              </select>
                              <input
                                type="number"
                                min={1}
                                step={1}
                                className="text-input"
                                aria-label="Fund shares"
                                value={clientFundShares}
                                onChange={(e) =>
                                  setClientFundShares(e.target.value)
                                }
                              />
                              <button
                                type="button"
                                className="pill-btn"
                                disabled={sharesParsed <= 0}
                                onClick={() =>
                                  onInstrumentCall((d, s) =>
                                    buyEtfForClient(
                                      d,
                                      s,
                                      selectedAccount.id,
                                      fund.id,
                                      sharesParsed
                                    )
                                  )
                                }
                              >
                                Buy Fund Shares
                              </button>
                              <button
                                type="button"
                                className="pill-btn"
                                disabled={sharesParsed <= 0}
                                onClick={() =>
                                  onInstrumentCall((d, s) =>
                                    sellEtfForClient(
                                      d,
                                      s,
                                      selectedAccount.id,
                                      fund.id,
                                      sharesParsed
                                    )
                                  )
                                }
                              >
                                Sell Fund Shares
                              </button>
                            </div>
                          </>
                        );
                      })()}

                    {wireStanding(state.currentDate) && (
                      <>
                        <p className="client-bio-para">
                          <strong>The Wire.</strong>{" "}
                          {selectedAccount.wireOpenedOn &&
                          wireAccountOpen(state, selectedAccount)
                            ? `The wire account stands open beside the advised account since ${formatDateMedium(selectedAccount.wireOpenedOn)}. The orders there are ${selectedRecord.name}'s own: no recommendation stands behind one, and the account's standing does not move on one.`
                            : selectedAccount.wireOpenedOn
                              ? `The wire account stands opened beside the advised account since ${formatDateMedium(selectedAccount.wireOpenedOn)}, and its record stands untouched — but the channel stands closed this morning: the wire stands behind the firm's own website as well as its connection, and ${!wireConnectionHeld(state) ? "no connection stands in the office" : "the firm's website does not stand"}. It opens again the morning both stand.`
                              : !wireConnectionHeld(state)
                                ? "The wire runs on the firm's connection, and no connection stands in the office: take the Internet Connection, the T1 Line, or the Broadband Connection at the Supply Catalog first."
                                : !websiteHeld(state)
                                  ? "The wire is the firm's own presence on the web, and no website stands for the firm: take the Firm's Own Website at the Supply Catalog first — the channel stands behind the firm's presence as well as its connection."
                                  : "No wire account stands open for this client yet. The wire account opens beside the advised account, and the orders there are the client's own."}
                        </p>
                        {!selectedAccount.wireOpenedOn ? (
                          <button
                            type="button"
                            className="btn-brass"
                            style={{ marginBottom: 10 }}
                            onClick={() =>
                              onInstrumentCall((d, s) =>
                                openWireAccount(d, s, selectedAccount.id)
                              )
                            }
                          >
                            Open The Wire Account
                          </button>
                        ) : (
                          <>
                            <div
                              style={{
                                display: "flex",
                                gap: 6,
                                flexWrap: "wrap",
                                marginBottom: 8,
                              }}
                            >
                              <input
                                type="number"
                                min={1}
                                step={1}
                                className="text-input"
                                aria-label="Wire whole shares"
                                value={wireSharesInput}
                                onChange={(e) =>
                                  setWireSharesInput(e.target.value)
                                }
                              />
                              <button
                                type="button"
                                className="pill-btn"
                                onClick={() =>
                                  onInstrumentCall((d, s) =>
                                    wireBuyShares(
                                      d,
                                      s,
                                      selectedAccount.id,
                                      effectiveTradeCompanyId,
                                      Math.floor(
                                        Number(wireSharesInput) || 0
                                      )
                                    )
                                  )
                                }
                              >
                                Wire Buy (Issue Above)
                              </button>
                              <button
                                type="button"
                                className="pill-btn"
                                onClick={() =>
                                  onInstrumentCall((d, s) =>
                                    wireSellShares(
                                      d,
                                      s,
                                      selectedAccount.id,
                                      effectiveTradeCompanyId,
                                      Math.floor(
                                        Number(wireSharesInput) || 0
                                      )
                                    )
                                  )
                                }
                              >
                                Wire Sell (Issue Above)
                              </button>
                            </div>
                            {wireFractionalStanding(state.currentDate) && (
                              <div
                                style={{
                                  display: "flex",
                                  gap: 6,
                                  flexWrap: "wrap",
                                }}
                              >
                                <input
                                  type="number"
                                  min={1}
                                  step={1}
                                  className="text-input"
                                  aria-label="Wire fractional thousandths of a share"
                                  value={wireMilliInput}
                                  onChange={(e) =>
                                    setWireMilliInput(e.target.value)
                                  }
                                />
                                <button
                                  type="button"
                                  className="pill-btn"
                                  onClick={() =>
                                    onInstrumentCall((d, s) =>
                                      wireBuyFractionalShares(
                                        d,
                                        s,
                                        selectedAccount.id,
                                        effectiveTradeCompanyId,
                                        Math.floor(
                                          Number(wireMilliInput) || 0
                                        )
                                      )
                                    )
                                  }
                                >
                                  Wire Buy Fraction (Thousandths)
                                </button>
                                <button
                                  type="button"
                                  className="pill-btn"
                                  onClick={() =>
                                    onInstrumentCall((d, s) =>
                                      wireSellFractionalShares(
                                        d,
                                        s,
                                        selectedAccount.id,
                                        effectiveTradeCompanyId,
                                        Math.floor(
                                          Number(wireMilliInput) || 0
                                        )
                                      )
                                    )
                                  }
                                >
                                  Wire Sell Fraction (Thousandths)
                                </button>
                              </div>
                            )}
                            {selectedAccount.wireFractionalMilliShares &&
                              Object.entries(
                                selectedAccount.wireFractionalMilliShares
                              ).length > 0 && (
                                <p className="client-bio-para">
                                  Fractional standings:{" "}
                                  {Object.entries(
                                    selectedAccount.wireFractionalMilliShares
                                  )
                                    .map(
                                      ([cid, milli]) =>
                                        `${data.companiesById[cid]?.name ?? cid} ${(milli / 1000).toFixed(3)}`
                                    )
                                    .join(" · ")}
                                  . Fractions do not travel between houses.
                                </p>
                              )}
                          </>
                        )}
                      </>
                    )}
                  </section>
                )}
            </div>
          </div>
        </div>
      ) : (
        /* ==================== CLIENT BOOK DESK OVERVIEW (Mockup 9 v2) ==================== */
        <>
          <div className="summary-grid" style={{ marginBottom: 16 }}>
            <div className="summary-card">
              <span>Key Clients On Book</span>
              <strong>
                {activeClients.length} Active
                {closedClients.length > 0
                  ? ` · ${closedClients.length} Closed`
                  : ""}
              </strong>
            </div>
            <div className="summary-card">
              <span>Pooled Book</span>
              <strong>{clientBook.pooled.clientCount} Clients</strong>
            </div>
            <div className="summary-card">
              <span>Key Client Commissions</span>
              <strong className="val-up">
                {formatMoney(totalClientCommissions)}
              </strong>
            </div>
            <div className="summary-card">
              <span>Active Channel</span>
              <strong>Street &amp; Telephone Book</strong>
            </div>
          </div>

          {/* Family 9 — the Client Relationship System (Item 5):
              the household view stands while the system stands —
              clients grouped by the surname the roster's own
              names share, their combined standing on one face. */}
          {households.length > 0 && (
            <>
              <h3 className="folio-subhead">Households</h3>
              {households.map((household) => (
                <div
                  key={household.surname}
                  className="pooled-book-card"
                  aria-label={`The ${household.surname} household`}
                >
                  <div className="pooled-card-left">
                    <strong>The {household.surname} Household</strong>
                    <p>
                      {household.accounts
                        .map(
                          (a) =>
                            getRosterRecordById(data.clientRoster, a.id)
                              ?.name ?? a.id
                        )
                        .join(" · ")}
                    </p>
                    <TrustSegments standing={household.combinedStanding} />
                  </div>
                  <div className="pooled-card-right">
                    <span>Combined Standing</span>
                    <strong>{household.combinedStanding}</strong>
                    <span>Combined Funds</span>
                    <strong>
                      {formatMoney(household.combinedCashCents)}
                    </strong>
                  </div>
                </div>
              ))}
            </>
          )}

          {/* The Inner Circle's door (Decision 98; Step 8 — Social
              Books): the circle stands in its own row above the key
              clients, never among them — no client page, tray letter,
              or capacity count meets a member by accident. */}
          <h3 className="folio-subhead">The Inner Circle</h3>
          <div
            className="pooled-book-card"
            aria-label="The Inner Circle summary card"
          >
            <div className="pooled-card-left">
              <strong>
                {state.circle
                  ? `${state.circle.members.filter((m) => m.account.closedDate === null).length} Standing Members In The Firm's Circle`
                  : "No Circle Book Stands"}
              </strong>
              <p>
                The men and women whose regard the firm keeps closest —
                met on their own terms, served in segregated accounts of
                their own, and read in the circle's own folio.
              </p>
            </div>
            <div className="pooled-card-right">
              <span>Circle Warmth</span>
              <strong>
                {state.circle
                  ? (() => {
                      const warmth = circleWarmthHandedOn(state.circle);
                      return warmth === null
                        ? "Not Yet Standing"
                        : `${warmth} — ${circleRegardWord(warmth)}`;
                    })()
                  : "—"}
              </strong>
              <button
                type="button"
                className="pill-btn"
                style={{ marginTop: 8 }}
                onClick={onOpenCircle}
              >
                Open The Inner Circle →
              </button>
            </div>
          </div>

          <h3 className="folio-subhead" style={{ marginTop: 18 }}>
            Key Client Accounts
          </h3>
          <div className="client-cards-grid">
            {clientBook.keyClients.map((acct) => {
              const rec = getRosterRecordById(data.clientRoster, acct.id);
              if (!rec) return null;
              const hasPending =
                acct.closedDate === null &&
                acct.activeOrder?.status === "pending";
              const holdingsVal = getHoldingsMarketValueCents(
                data,
                acct.holdings,
                state.currentDate
              );
              const totalClientVal = acct.cashCents + holdingsVal;

              return (
                <button
                  key={acct.id}
                  type="button"
                  className={`client-book-card ${acct.closedDate ? "is-closed" : ""} ${hasPending ? "has-pending" : ""}`}
                  onClick={() => setSelectedClientId(acct.id)}
                >
                  <div className="client-card-top">
                    <span className="client-medallion" aria-hidden="true">
                      {getClientInitials(rec.name)}
                    </span>
                    <div className="client-card-head">
                      <strong>{rec.name}</strong>
                      <span className="client-card-focus">{rec.investsIn}</span>
                    </div>
                    <span className="desk-pill navy">
                      {getControlStyleLabel(rec.controlStyle)}
                    </span>
                  </div>

                  <TrustSegments standing={acct.standing} />

                  <div className="client-card-foot">
                    <span>
                      {totalClientVal > 0
                        ? `Account: ${formatMoney(totalClientVal)}`
                        : "No funds placed yet"}
                    </span>
                    {hasPending ? (
                      <span className="desk-pill red">Order Slip Waiting</span>
                    ) : acct.closedDate ? (
                      <span className="desk-pill rust">Closed Record</span>
                    ) : (
                      <span className="client-open-link">Open Account →</span>
                    )}
                  </div>
                </button>
              );
            })}
          </div>

          {/* ONE Pooled Book Summary Card (Decision 44 — not a clickable door) */}
          <h3 className="folio-subhead" style={{ marginTop: 18 }}>
            The Pooled Book
          </h3>
          <div
            className="pooled-book-card"
            aria-label="The Pooled Book summary card"
          >
            <div className="pooled-card-left">
              <strong>
                {clientBook.pooled.clientCount} Small-Lot Clients Investing
                Together
              </strong>
              <p>{clientBook.pooled.flavor}</p>
              <TrustSegments standing={clientBook.pooled.standing} />
            </div>
            <div className="pooled-card-right">
              <span>Combined Pooled Funds</span>
              <strong>{formatMoney(clientBook.pooled.combinedFundsCents)}</strong>
              <small>
                Carried as one book of record — not an individual account.
              </small>
            </div>
          </div>
        </>
      )}
    </DeskFolioShell>
  );
};
