import React, { useEffect, useMemo, useState } from "react";
import {
  getCompanyDescriptionOnDate,
  getCompanyNameOnDate,
  getListedCompanies,
  getMaxAffordableShares,
  getPackPriceUnit,
  getPreviousPriceBeforeDate,
  getPriceOnDate,
  getVisiblePriceHistory,
  previewFirmTrade,
} from "../../engine/marketEngine";
import { getCompanyOfferingStandingLine } from "../../engine/offeringsAndVentures";
import {
  convertCountToUnit,
  formatDateMedium,
  formatMoney,
  formatQuotationOnDate,
  formatSignedMoney,
  formatSignedQuotationChangeOnDate,
} from "../../engine/formatting";
import type { GameState, LoadedEraData, StepMode } from "../../engine/types";
import { ConceptLink } from "../overlays/ConceptLink";
import { DeskFolioShell } from "../overlays/DeskFolioShell";

interface TradeModalProps {
  data: LoadedEraData;
  state: GameState;
  initialCompanyId: string | null;
  drawerOpen: boolean;
  onExecuteTrade: (
    companyID: string,
    side: "buy" | "sell",
    shares: number
  ) => void;
  onAdvanceCalendar: () => void;
  onChangeStepMode: (mode: StepMode) => void;
  onOpenEncyclopedia: (conceptId?: string) => void;
  onClose: () => void;
}

export const TradeModal: React.FC<TradeModalProps> = ({
  data,
  state,
  initialCompanyId,
  drawerOpen,
  onExecuteTrade,
  onAdvanceCalendar,
  onChangeStepMode,
  onOpenEncyclopedia,
  onClose,
}) => {
  const unit = getPackPriceUnit(data, state.currentDate);
  const prevUnit = getPackPriceUnit(data, state.previousDate);
  const listed = useMemo(
    () => getListedCompanies(data, state.currentDate),
    [data, state.currentDate]
  );

  const [selectedId, setSelectedId] = useState<string>(() => {
    if (
      initialCompanyId &&
      listed.some((c) => c.id === initialCompanyId)
    ) {
      return initialCompanyId;
    }
    return listed[0]?.id ?? "";
  });

  const [side, setSide] = useState<"buy" | "sell">("buy");
  const [sharesInput, setSharesInput] = useState<string>("25");

  useEffect(() => {
    if (initialCompanyId && listed.some((c) => c.id === initialCompanyId)) {
      setSelectedId(initialCompanyId);
    }
  }, [initialCompanyId, listed]);

  useEffect(() => {
    if (selectedId && !listed.some((c) => c.id === selectedId)) {
      setSelectedId(listed[0]?.id ?? "");
    }
  }, [listed, selectedId]);

  const selectedCompany = data.companiesById[selectedId];
  const parsedShares = Math.max(0, Math.floor(Number(sharesInput) || 0));
  const heldShares = state.holdings[selectedId]?.shares ?? 0;

  const preview = useMemo(
    () => previewFirmTrade(data, state, selectedId, side, parsedShares),
    [data, state, selectedId, side, parsedShares]
  );

  const maxAffordable = useMemo(
    () => (selectedId ? getMaxAffordableShares(data, state, selectedId) : 0),
    [data, state, selectedId]
  );

  const history = useMemo(
    () =>
      selectedId
        ? getVisiblePriceHistory(data, selectedId, state.currentDate)
        : [],
    [data, selectedId, state.currentDate]
  );

  const description = useMemo(
    () =>
      selectedId
        ? getCompanyDescriptionOnDate(data, selectedId, state.currentDate)
        : null,
    [data, selectedId, state.currentDate]
  );

  const offeringStandingLine = useMemo(
    () =>
      selectedId
        ? getCompanyOfferingStandingLine(data, state, selectedId)
        : null,
    [data, state, selectedId]
  );

  const chartData = useMemo(() => {
    if (history.length === 0) return null;
    const sample = history.slice(-60);
    const closes = sample.map((p) => p.close);
    const min = Math.min(...closes);
    const max = Math.max(...closes);
    const span = Math.max(1, max - min);
    const w = 360;
    const h = 92;
    const padX = 8;
    const padY = 10;

    const coords = sample.map((pt, idx) => {
      const x =
        sample.length === 1
          ? w / 2
          : padX + (idx / (sample.length - 1)) * (w - padX * 2);
      const y = h - padY - ((pt.close - min) / span) * (h - padY * 2);
      return `${x.toFixed(1)},${y.toFixed(1)}`;
    });

    return {
      pointsAttr: coords.join(" "),
      minLabel: formatQuotationOnDate(min, unit, state.currentDate, false),
      maxLabel: formatQuotationOnDate(max, unit, state.currentDate, false),
      firstDate: sample[0]?.date ?? state.currentDate,
      lastDate: sample[sample.length - 1]?.date ?? state.currentDate,
      count: sample.length,
    };
  }, [history, state.currentDate, unit]);

  const handleSubmit = (e: React.FormEvent) => {
    e.preventDefault();
    if (!preview.valid || !selectedId) return;
    onExecuteTrade(selectedId, side, parsedShares);
  };

  return (
    <DeskFolioShell
      title="Trading Floor · Order Execution"
      subtitle="Saturday Closing Quotations · 1924–1937 Fixed Exchange Commissions"
      titleId="trade-folio-title"
      state={state}
      drawerOpen={drawerOpen}
      onAdvanceCalendar={onAdvanceCalendar}
      onChangeStepMode={onChangeStepMode}
      onOpenEncyclopedia={onOpenEncyclopedia}
      onClose={onClose}
    >
      <div className="trade-layout">
        <div>
          <div className="folio-section-bar">
            <h3 style={{ margin: 0, color: "#121758", fontSize: "1rem" }}>
              Quoted Issues ({listed.length} Listed)
            </h3>
            <span className="folio-inline-tip">
              Quoted in{" "}
              <ConceptLink
                conceptId="fractional-eighths"
                onOpenConcept={onOpenEncyclopedia}
              />
            </span>
          </div>
          <table className="ledger-table">
            <thead>
              <tr>
                <th>Issue</th>
                <th className="num">Quote</th>
                <th className="num">Change</th>
                <th className="num">Held</th>
              </tr>
            </thead>
            <tbody>
              {listed.map((company) => {
                const price =
                  getPriceOnDate(data, company.id, state.currentDate) ?? 0;
                const prev = getPreviousPriceBeforeDate(
                  data,
                  company.id,
                  state.currentDate
                );
                const chg = formatSignedQuotationChangeOnDate(
                  prev === null
                    ? 0
                    : price -
                        Math.round(
                          convertCountToUnit(prev, prevUnit, unit)
                        ),
                  unit,
                  state.currentDate
                );
                const held = state.holdings[company.id]?.shares ?? 0;
                const isSelected = company.id === selectedId;
                return (
                  <tr
                    key={company.id}
                    className={`clickable-row ${isSelected ? "selected-row" : ""}`}
                    onClick={() => setSelectedId(company.id)}
                  >
                    <td>
                      <strong>
                        {company.eraAbbreviation ?? company.modernSymbol}
                      </strong>
                      <div style={{ fontSize: "0.75rem", color: "#4b4a56" }}>
                        {getCompanyNameOnDate(data, company.id, state.currentDate)}
                      </div>
                    </td>
                    <td className="num">
                      <strong>{formatQuotationOnDate(price, unit, state.currentDate, false)}</strong>
                    </td>
                    <td
                      className={`num ${
                        chg.direction === "up"
                          ? "val-up"
                          : chg.direction === "down"
                            ? "val-down"
                            : ""
                      }`}
                    >
                      {chg.symbol} {chg.direction === "flat" ? "0" : chg.text}
                    </td>
                    <td className="num">{held > 0 ? held : "—"}</td>
                  </tr>
                );
              })}
            </tbody>
          </table>
        </div>

        <div>
          {selectedCompany ? (
            <form onSubmit={handleSubmit}>
              <h3 style={{ margin: "0 0 2px", color: "#121758" }}>
                {selectedCompany.name} (
                {selectedCompany.eraAbbreviation ?? selectedCompany.modernSymbol}
                )
              </h3>
              <div
                style={{
                  fontSize: "0.82rem",
                  color: "#4b4a56",
                  marginBottom: 8,
                }}
              >
                <ConceptLink
                  conceptId="industry"
                  onOpenConcept={onOpenEncyclopedia}
                />
                : {selectedCompany.industry} ·{" "}
                <ConceptLink
                  conceptId="founded"
                  onOpenConcept={onOpenEncyclopedia}
                >
                  Listed
                </ConceptLink>{" "}
                {formatDateMedium(
                  `${selectedCompany.listingDate.year}-${String(selectedCompany.listingDate.month).padStart(2, "0")}-${String(selectedCompany.listingDate.day).padStart(2, "0")}`
                )}{" "}
                ·{" "}
                <ConceptLink
                  conceptId="dividend"
                  onOpenConcept={onOpenEncyclopedia}
                >
                  Dividends
                </ConceptLink>
              </div>

              {description && (
                <p
                  style={{
                    margin: "0 0 10px",
                    fontSize: "0.85rem",
                    lineHeight: 1.48,
                    color: "#2b2b36",
                  }}
                >
                  {description.text}
                </p>
              )}

              {offeringStandingLine && (
                <div
                  className="notice-box"
                  style={{ marginBottom: 10, fontSize: "0.82rem" }}
                >
                  {offeringStandingLine}
                </div>
              )}

              {chartData && (
                <div className="chart-box">
                  <div
                    style={{
                      display: "flex",
                      justifyContent: "space-between",
                      fontSize: "0.75rem",
                      color: "#4b4a56",
                      marginBottom: 4,
                    }}
                  >
                    <span>
                      Observed Range ({chartData.count}{" "}
                      {chartData.count === 1 ? "week" : "weeks"} to date)
                    </span>
                    <span>
                      Low {chartData.minLabel} · High {chartData.maxLabel}
                    </span>
                  </div>
                  <svg
                    viewBox="0 0 360 92"
                    width="100%"
                    height="92"
                    role="img"
                    aria-label={`Price history for ${selectedCompany.name} through ${formatDateMedium(state.currentDate)}`}
                  >
                    <line
                      x1="8"
                      y1="82"
                      x2="352"
                      y2="82"
                      stroke="#d4c7af"
                      strokeWidth="1"
                    />
                    <line
                      x1="8"
                      y1="10"
                      x2="352"
                      y2="10"
                      stroke="#e6dcc9"
                      strokeWidth="1"
                      strokeDasharray="3 3"
                    />
                    {chartData.count > 1 ? (
                      <polyline
                        fill="none"
                        stroke="#121758"
                        strokeWidth="2.4"
                        points={chartData.pointsAttr}
                      />
                    ) : (
                      <circle cx="180" cy="46" r="4" fill="#121758" />
                    )}
                  </svg>
                </div>
              )}

              <div className="side-toggle">
                <button
                  type="button"
                  className={`side-btn ${side === "buy" ? "active-buy" : ""}`}
                  onClick={() => setSide("buy")}
                >
                  Buy For House
                </button>
                <button
                  type="button"
                  className={`side-btn ${side === "sell" ? "active-sell" : ""}`}
                  onClick={() => setSide("sell")}
                >
                  Sell ({heldShares} Held)
                </button>
              </div>

              <div>
                <label htmlFor="shares-input" className="field-label">
                  Whole Shares (
                  <ConceptLink
                    conceptId="shares-outstanding"
                    onOpenConcept={onOpenEncyclopedia}
                  />
                  )
                </label>
                <div style={{ display: "flex", gap: 6 }}>
                  <input
                    id="shares-input"
                    type="number"
                    min={1}
                    step={1}
                    className="text-input"
                    value={sharesInput}
                    onChange={(e) => setSharesInput(e.target.value)}
                  />
                  <button
                    type="button"
                    className="pill-btn"
                    onClick={() => setSharesInput("10")}
                  >
                    10
                  </button>
                  <button
                    type="button"
                    className="pill-btn"
                    onClick={() => setSharesInput("50")}
                  >
                    50
                  </button>
                  <button
                    type="button"
                    className="pill-btn"
                    onClick={() =>
                      setSharesInput(
                        String(
                          side === "buy"
                            ? Math.max(1, maxAffordable)
                            : Math.max(1, heldShares)
                        )
                      )
                    }
                  >
                    Max
                  </button>
                </div>
              </div>

              <div className="slip-box">
                <div className="slip-row">
                  <span>
                    Quoted Close (
                    <ConceptLink
                      conceptId="fractional-eighths"
                      onOpenConcept={onOpenEncyclopedia}
                    >
                      Eighths
                    </ConceptLink>
                    )
                  </span>
                  <strong>
                    {formatQuotationOnDate(preview.priceCount, unit, state.currentDate, true)}
                  </strong>
                </div>
                <div className="slip-row">
                  <span>Principal ({parsedShares} shares)</span>
                  <span>{formatMoney(preview.principalCents)}</span>
                </div>
                <div className="slip-row">
                  <span>
                    <ConceptLink
                      conceptId="fixed-commission"
                      onOpenConcept={onOpenEncyclopedia}
                    >
                      Fixed Commission
                    </ConceptLink>{" "}
                    ({preview.commissionRateLabel})
                  </span>
                  <span>{formatMoney(preview.commissionCents)}</span>
                </div>
                <div className="slip-row total">
                  <span>
                    {side === "buy" ? "Total Cash Debit" : "Net Cash Proceeds"}
                  </span>
                  <span>{formatSignedMoney(preview.netCashDeltaCents)}</span>
                </div>
              </div>

              {preview.reason && (
                <p
                  style={{
                    margin: "0 0 10px",
                    fontSize: "0.84rem",
                    color: "#9E3B25",
                    fontWeight: 700,
                  }}
                  role="alert"
                >
                  {preview.reason}
                </p>
              )}

              <button
                type="submit"
                className="btn-brass"
                style={{ width: "100%" }}
                disabled={!preview.valid}
              >
                {side === "buy"
                  ? "Stamp And Execute Purchase"
                  : "Stamp And Execute Sale"}
              </button>
            </form>
          ) : (
            <p>Select a listed company on the left to inspect its quotation.</p>
          )}
        </div>
      </div>
    </DeskFolioShell>
  );
};
