import React, { useState } from "react";
import {
  getHoldingsMarketValueCents,
  getNetWorthCents,
  getPackPriceUnit,
  getPriceOnDate,
  settleWholeTransactionCents,
} from "../../engine/marketEngine";
import {
  formatDateMedium,
  formatMoney,
  formatPercent,
  formatQuotation,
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
  onClose,
}) => {
  const [tab, setTab] = useState<"holdings" | "history" | "summary">(
    state.eraComplete || state.insolvent ? "summary" : "holdings"
  );

  const unit = getPackPriceUnit(data);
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
        priceStr: formatQuotation(price, unit, false),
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
              <strong>Era 1 Complete (1926–1936):</strong> {state.firmName}{" "}
              navigated all 574 trading Saturdays through the boom, the 1929
              Panic, the 1932 trough, and the 1933 Bank Holiday.
            </div>
          )}
          {state.insolvent && (
            <div className="event-callout">
              <div className="event-callout-tag">Clearing House Notice</div>
              <h4>Firm Closed Under Insolvency</h4>
              <p style={{ margin: 0 }}>
                House capital fell to zero under {state.tier} rules. Open the
                Office Door to return to the Title Screen and found a new
                brokerage house.
              </p>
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
                  Installed
                </td>
                <td className="num">
                  {state.transLuxOwned
                    ? `Yes (${formatDateMedium(state.transLuxPurchasedDate ?? "1927-01-08")})`
                    : "Not Installed"}
                </td>
              </tr>
              <tr>
                <td>
                  Private{" "}
                  <ConceptLink
                    conceptId="syndicate"
                    onOpenConcept={onOpenEncyclopedia}
                  />{" "}
                  <ConceptLink
                    conceptId="stage-reached"
                    onOpenConcept={onOpenEncyclopedia}
                  />
                </td>
                <td className="num" style={{ textTransform: "capitalize" }}>
                  {state.venture.status}
                </td>
              </tr>
            </tbody>
          </table>
        </div>
      )}
    </DeskFolioShell>
  );
};
