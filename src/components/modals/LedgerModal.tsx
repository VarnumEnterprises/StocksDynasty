import React, { useState } from "react";
import {
  BANKRUPTCY_WAGE_PRIORITY_CAP_CENTS,
  getHoldingsMarketValueCents,
  getNetWorthCents,
  getPackPriceUnit,
  getPriceOnDate,
  judgmentStands,
  settleWholeTransactionCents,
} from "../../engine/marketEngine";
import {
  formatDateMedium,
  formatMoney,
  formatPercent,
  formatQuotationOnDate,
  formatSignedMoney,
} from "../../engine/formatting";
import type { GameState, LoadedEraData, StepMode } from "../../engine/types";
import { ConceptLink } from "../overlays/ConceptLink";
import { DeskFolioShell } from "../overlays/DeskFolioShell";

interface LedgerModalProps {
  data: LoadedEraData;
  state: GameState;
  drawerOpen: boolean;
  onTradeCompany: (companyID: string) => void;
  onAdvanceCalendar: () => void;
  onChangeStepMode: (mode: StepMode) => void;
  onOpenEncyclopedia: (conceptId?: string) => void;
  onOpenEraReview: () => void;
  onCarryOn: () => void;
  onBeginAgain: () => void;
  onClose: () => void;
}

export const LedgerModal: React.FC<LedgerModalProps> = ({
  data,
  state,
  drawerOpen,
  onTradeCompany,
  onAdvanceCalendar,
  onChangeStepMode,
  onOpenEncyclopedia,
  onOpenEraReview,
  onCarryOn,
  onBeginAgain,
  onClose,
}) => {
  const [tab, setTab] = useState<"holdings" | "history" | "summary">(
    state.eraComplete || judgmentStands(state) ? "summary" : "holdings"
  );
  const judgment = state.bankruptcy.pendingJudgment;

  const unit = getPackPriceUnit(data, state.currentDate);
  const holdingsValue = getHoldingsMarketValueCents(
    data,
    state.holdings,
    state.currentDate
  );
  const netWorth = getNetWorthCents(data, state);
  const totalReturn = netWorth - state.startingCashCents;

  const holdingRows = Object.entries(state.holdings)
    .filter(([, pos]) => pos.shares > 0)
    .map(([companyID, pos]) => {
      const company = data.companiesById[companyID];
      const price = getPriceOnDate(data, companyID, state.currentDate) ?? 0;
      const marketValue = settleWholeTransactionCents(price, pos.shares, unit);
      const gain = marketValue - pos.totalCostBasisCents;
      return {
        companyID,
        name: company?.name ?? companyID,
        abbr: company?.eraAbbreviation ?? company?.modernSymbol ?? companyID,
        shares: pos.shares,
        priceStr: formatQuotationOnDate(price, unit, state.currentDate, false),
        costBasis: pos.totalCostBasisCents,
        marketValue,
        gain,
      };
    });

  return (
    <DeskFolioShell
      title={`${state.firmName} · Firm Portfolio And Ledger`}
      subtitle="House Capital Balanced Weekly · Strictly Separate From Client Accounts"
      titleId="ledger-folio-title"
      state={state}
      drawerOpen={drawerOpen}
      onAdvanceCalendar={onAdvanceCalendar}
      onChangeStepMode={onChangeStepMode}
      onOpenEncyclopedia={onOpenEncyclopedia}
      onClose={onClose}
    >
      <div className="summary-cards">
        <div className="summary-card">
          <span>House Cash</span>
          <strong>{formatMoney(state.cashCents)}</strong>
        </div>
        <div className="summary-card">
          <span>Securities Value</span>
          <strong>{formatMoney(holdingsValue)}</strong>
        </div>
        <div className="summary-card">
          <span>Total Net Worth</span>
          <strong>{formatMoney(netWorth)}</strong>
        </div>
        <div className="summary-card">
          <span>Return Since 1926</span>
          <strong className={totalReturn >= 0 ? "val-up" : "val-down"}>
            {formatSignedMoney(totalReturn)} (
            {formatPercent(totalReturn, state.startingCashCents)})
          </strong>
        </div>
      </div>

      <div className="tab-strip" role="tablist">
        <button
          type="button"
          role="tab"
          aria-selected={tab === "holdings"}
          className={`tab-btn ${tab === "holdings" ? "active" : ""}`}
          onClick={() => setTab("holdings")}
        >
          House Holdings ({holdingRows.length})
        </button>
        <button
          type="button"
          role="tab"
          aria-selected={tab === "history"}
          className={`tab-btn ${tab === "history" ? "active" : ""}`}
          onClick={() => setTab("history")}
        >
          Cash Journal ({state.history.length})
        </button>
        <button
          type="button"
          role="tab"
          aria-selected={tab === "summary"}
          className={`tab-btn ${tab === "summary" ? "active" : ""}`}
          onClick={() => setTab("summary")}
        >
          Era Standing
        </button>
      </div>

      {tab === "holdings" && (
        <>
          {holdingRows.length === 0 ? (
            <div className="notice-box">
              The house holds no listed shares today. Open the Trading Floor or
              click any quotation on the chalkboard to establish a position.
              Client assets remain in a{" "}
              <ConceptLink
                conceptId="segregated-client-account"
                onOpenConcept={onOpenEncyclopedia}
              />
              .
            </div>
          ) : (
            <table className="ledger-table">
              <thead>
                <tr>
                  <th>Company</th>
                  <th className="num">Shares</th>
                  <th className="num">Quote</th>
                  <th className="num">Cost Basis</th>
                  <th className="num">Market Value</th>
                  <th className="num">Unrealized</th>
                  <th className="num">Action</th>
                </tr>
              </thead>
              <tbody>
                {holdingRows.map((row) => (
                  <tr key={row.companyID}>
                    <td>
                      <strong>{row.abbr}</strong> · {row.name}
                    </td>
                    <td className="num">{row.shares}</td>
                    <td className="num">{row.priceStr}</td>
                    <td className="num">{formatMoney(row.costBasis)}</td>
                    <td className="num">{formatMoney(row.marketValue)}</td>
                    <td
                      className={`num ${row.gain >= 0 ? "val-up" : "val-down"}`}
                    >
                      {row.gain > 0 ? "▲ " : row.gain < 0 ? "▼ " : "— "}
                      {formatSignedMoney(row.gain)}
                    </td>
                    <td className="num">
                      <button
                        type="button"
                        className="pill-btn"
                        onClick={() => onTradeCompany(row.companyID)}
                      >
                        Trade
                      </button>
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          )}
        </>
      )}

      {tab === "history" && (
        <table className="ledger-table">
          <thead>
            <tr>
              <th>Date</th>
              <th>Entry</th>
              <th className="num">Cash Impact</th>
            </tr>
          </thead>
          <tbody>
            {state.history.slice(0, 140).map((entry) => (
              <tr key={entry.id}>
                <td style={{ whiteSpace: "nowrap" }}>
                  {formatDateMedium(entry.date)}
                </td>
                <td>{entry.summary}</td>
                <td
                  className={`num ${
                    entry.cashDeltaCents > 0
                      ? "val-up"
                      : entry.cashDeltaCents < 0
                        ? "val-down"
                        : ""
                  }`}
                >
                  {entry.cashDeltaCents === 0
                    ? "—"
                    : formatSignedMoney(entry.cashDeltaCents)}
                </td>
              </tr>
            ))}
          </tbody>
        </table>
      )}

      {tab === "summary" && (
        <div>
          {state.eraComplete && (
            <div className="notice-box">
              {data.eraSegments.length > 1 ? (
                <>
                  <strong>The Century Is Complete (1926–2026):</strong>{" "}
                  {state.firmName} navigated all {data.dates.length} trading
                  Saturdays across nine eras, through the boom, the 1929
                  Panic, the long postwar rise, the October Break, the
                  Financial Crisis, and the Pandemic Crash.
                </>
              ) : (
                <>
                  <strong>Era 1 Complete (1926–1936):</strong> {state.firmName}{" "}
                  navigated all 574 trading Saturdays through the boom, the 1929
                  Panic, the 1932 trough, and the 1933 Bank Holiday.
                </>
              )}
            </div>
          )}
          {judgment && (
            <div className="event-callout">
              <div className="event-callout-tag">Judgment of Bankruptcy</div>
              <h4>The Firm Cannot Meet Its Obligations</h4>
              <p style={{ margin: "0 0 8px" }}>
                Judgment fell on {formatDateMedium(judgment.judgedOn)}. The
                payroll stands owing at {formatMoney(judgment.salaryOwedCents)}
                {judgment.leaseOwedCents > 0
                  ? ` and the rent on the fixture leases at ${formatMoney(judgment.leaseOwedCents)}`
                  : ""}
                , the cash stands at {formatMoney(judgment.cashCents)}, and
                everything the firm can raise, its own holdings at sacrifice
                prices, comes to{" "}
                {formatMoney(judgment.cashCents + judgment.holdingsValueCents)}.
                Client money stands behind the wall of this house and is no
                part of the settlement.
              </p>
              {judgment.closesFirm ? (
                <>
                  <p style={{ margin: "0 0 8px" }}>
                    There is nothing left to settle with, and the firm is
                    closed. Its account stands read here, and a new book is
                    the road there is.
                  </p>
                  <button
                    type="button"
                    className="pill-btn"
                    onClick={onBeginAgain}
                  >
                    Begin Again
                  </button>
                </>
              ) : (
                <>
                  <p style={{ margin: "0 0 8px" }}>
                    The roads stand open. Carry On, and the firm sells its
                    own holdings at sacrifice prices — nine tenths of the
                    standing prices — pays the payroll owing first under the
                    wage priority of Section 64(b), no broker more than{" "}
                    {formatMoney(BANKRUPTCY_WAGE_PRIORITY_CAP_CENTS)} and only
                    the owing of the last three months counted, and keeps
                    what remains, its standing with clients fallen and its
                    rooms plainer. Begin Again, and the old book closes and
                    a new one opens at January 1926 under the same name.
                  </p>
                  <div style={{ display: "flex", gap: "8px", flexWrap: "wrap" }}>
                    <button
                      type="button"
                      className="pill-btn"
                      onClick={onCarryOn}
                    >
                      Carry On
                    </button>
                    <button
                      type="button"
                      className="pill-btn"
                      onClick={onBeginAgain}
                    >
                      Begin Again
                    </button>
                  </div>
                </>
              )}
            </div>
          )}

          <table className="ledger-table">
            <tbody>
              <tr>
                <td>Starting Capital ({state.tier} Tier)</td>
                <td className="num">{formatMoney(state.startingCashCents)}</td>
              </tr>
              <tr>
                <td>Trades Settled</td>
                <td className="num">{state.tradesSettled}</td>
              </tr>
              <tr>
                <td>
                  Cumulative Cash{" "}
                  <ConceptLink
                    conceptId="dividend"
                    onOpenConcept={onOpenEncyclopedia}
                  >
                    Dividends
                  </ConceptLink>{" "}
                  Collected
                </td>
                <td className="num val-up">
                  {formatMoney(state.cumulativeDividendsCents)}
                </td>
              </tr>
              <tr>
                <td>
                  Client{" "}
                  <ConceptLink
                    conceptId="fixed-commission"
                    onOpenConcept={onOpenEncyclopedia}
                  >
                    Brokerage Commissions
                  </ConceptLink>{" "}
                  Earned
                </td>
                <td className="num val-up">
                  {formatMoney(state.cumulativeClientCommissionsCents)}
                </td>
              </tr>
              <tr>
                <td>House Trading Commissions Paid</td>
                <td className="num val-down">
                  -{formatMoney(state.cumulativeCommissionsPaidCents)}
                </td>
              </tr>
              <tr>
                <td>Office Salaries Settled ($10.00 / Week)</td>
                <td className="num val-down">
                  -{formatMoney(state.cumulativeSalariesPaidCents)}
                </td>
              </tr>
              <tr>
                <td>
                  <ConceptLink
                    conceptId="trans-lux"
                    onOpenConcept={onOpenEncyclopedia}
                  />{" "}
                  Standing
                </td>
                <td className="num">
                  {state.transLuxOwned
                    ? `On Lease Since ${formatDateMedium(state.transLuxLeasedSince ?? "1927-01-08")} At $50.00 A Month`
                    : "Not Leased"}
                </td>
              </tr>
              <tr>
                <td>Radio Console Standing</td>
                <td className="num">
                  {state.radioOwned
                    ? `Bought ${formatDateMedium(state.radioPurchasedDate ?? "1931-01-01")} For $150.00`
                    : "Not Bought"}
                </td>
              </tr>
              <tr>
                <td>Fixture Rent Settled</td>
                <td className="num val-down">
                  -{formatMoney(state.fixtures?.cumulativeLeasePaidCents ?? 0)}
                </td>
              </tr>
              {(state.fixtures?.leaseOwedCents ?? 0) > 0 && (
                <tr>
                  <td>Rent Standing Owing On The Leases</td>
                  <td className="num val-down">
                    {formatMoney(state.fixtures?.leaseOwedCents ?? 0)}
                  </td>
                </tr>
              )}
            </tbody>
          </table>

          <div style={{ marginTop: "14px" }}>
            <button
              type="button"
              className="pill-btn"
              onClick={onOpenEraReview}
            >
              The Era Report Cards
            </button>
          </div>
        </div>
      )}
    </DeskFolioShell>
  );
};
