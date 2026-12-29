import React, { useMemo } from "react";
import {
  getListedCompanies,
  getMarketMood,
  getPackPriceUnit,
  getPreviousTapePriceBeforeDate,
  getTapePriceOnDate,
  isCrashPeriod,
  isTapeLateOn,
} from "../../engine/marketEngine";
import {
  convertCountToUnit,
  formatDateMedium,
  formatQuotationOnDate,
  formatSignedQuotationChangeOnDate,
} from "../../engine/formatting";
import type { GameState, LoadedEraData, StepMode } from "../../engine/types";
import { ConceptLink } from "../overlays/ConceptLink";
import { DeskFolioShell } from "../overlays/DeskFolioShell";

interface StockTickerModalProps {
  data: LoadedEraData;
  state: GameState;
  drawerOpen: boolean;
  onTradeCompany: (companyID: string) => void;
  onOpenCatalog: () => void;
  onAdvanceCalendar: () => void;
  onChangeStepMode: (mode: StepMode) => void;
  onOpenEncyclopedia: (term?: string) => void;
  onClose: () => void;
}

export const StockTickerModal: React.FC<StockTickerModalProps> = ({
  data,
  state,
  drawerOpen,
  onTradeCompany,
  onOpenCatalog,
  onAdvanceCalendar,
  onChangeStepMode,
  onOpenEncyclopedia,
  onClose,
}) => {
  const unit = getPackPriceUnit(data, state.currentDate);
  const prevUnit = getPackPriceUnit(data, state.previousDate);
  const crashActive = isCrashPeriod(state.currentDate);
  const tapeLate = isTapeLateOn(state.currentDate);
  const mood = getMarketMood(state.currentDate);

  const rows = useMemo(() => {
    const listed = getListedCompanies(data, state.currentDate);
    return listed.map((company) => {
      const price = getTapePriceOnDate(data, company.id, state.currentDate) ?? 0;
      const prev = getPreviousTapePriceBeforeDate(
        data,
        company.id,
        state.currentDate
      );
      // The previous count stands in its own segment's unit; the
      // percentage reads across the conversion exactly, and the
      // change count rounds only where a sixteenth-to-cent reading
      // forces it (the era's own display grain).
      const prevInUnit =
        prev === null ? null : convertCountToUnit(prev, prevUnit, unit);
      const delta =
        prevInUnit === null ? 0 : price - Math.round(prevInUnit);
      const pct =
        prevInUnit !== null && prevInUnit > 0
          ? ((price - prevInUnit) / prevInUnit) * 100
          : 0;
      const change = formatSignedQuotationChangeOnDate(
        delta,
        unit,
        state.currentDate
      );
      return {
        company,
        abbr:
          company.eraAbbreviation ??
          company.modernSymbol ??
          company.name.slice(0, 4).toUpperCase(),
        price,
        priceStr: formatQuotationOnDate(price, unit, state.currentDate, false),
        prevStr:
          prev === null
            ? "—"
            : formatQuotationOnDate(prev, prevUnit, state.currentDate, false),
        delta,
        pct,
        change,
      };
    });
  }, [data, state.currentDate, unit, prevUnit]);

  const tapeString = useMemo(() => {
    return rows
      .map((r) => `${r.abbr}  ${r.priceStr} ${r.change.symbol}`)
      .join("   ·   ");
  }, [rows]);

  const advancingCount = rows.filter((r) => r.delta > 0).length;
  const decliningCount = rows.filter((r) => r.delta < 0).length;
  const unchangedCount = rows.length - advancingCount - decliningCount;

  const topMover = useMemo(() => {
    if (rows.length === 0) return null;
    return [...rows].sort((a, b) => Math.abs(b.pct) - Math.abs(a.pct))[0];
  }, [rows]);

  return (
    <DeskFolioShell
      title="Edison Stock Ticker · Live Exchange Wire"
      subtitle={
        tapeLate
          ? `Paper Tape As Last Printed · ${formatDateMedium(state.currentDate)}`
          : `Saturday Closing Paper Tape · ${formatDateMedium(state.currentDate)}`
      }
      titleId="ticker-folio-title"
      state={state}
      drawerOpen={drawerOpen}
      onAdvanceCalendar={onAdvanceCalendar}
      onChangeStepMode={onChangeStepMode}
      onOpenEncyclopedia={onOpenEncyclopedia}
      onClose={onClose}
    >
      <div className={`notice-box ${crashActive ? "panic-notice" : ""}`}>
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
            <strong>
              {state.transLuxOwned
                ? "Trans-Lux Daylight Wire Active"
                : "Western Union Glass-Dome Brass Ticker"}
            </strong>{" "}
            —{" "}
            {crashActive
              ? "Heavy Exchange floor volume: paper tape running forty-eight minutes behind live executions."
              : `Market Mood: ${mood}. Quotations printed in `}
            {!crashActive && (
              <>
                <ConceptLink
                  term="Fractional Eighths"
                  onOpenConcept={onOpenEncyclopedia}
                >
                  Fractional Eighths
                </ConceptLink>
                .
              </>
            )}
          </div>
          {!state.transLuxOwned && (
            <button
              type="button"
              className="btn-ink"
              style={{ padding: "5px 11px", fontSize: "0.78rem" }}
              onClick={onOpenCatalog}
            >
              Inspect Supply Catalog
            </button>
          )}
        </div>

        <div className="catalog-tape-strip" aria-label="Printed ticker paper tape">
          {tapeString}
        </div>
      </div>

      <div className="summary-cards" style={{ marginBottom: 14 }}>
        <div className="summary-card">
          <span>Issues On Wire</span>
          <strong>{rows.length} Listed</strong>
        </div>
        <div className="summary-card">
          <span>Advancing / Declining</span>
          <strong>
            {advancingCount} ▲ · {decliningCount} ▼ · {unchangedCount} —
          </strong>
        </div>
        <div className="summary-card">
          <span>Most Active Move</span>
          <strong>
            {topMover
              ? `${topMover.abbr} (${topMover.change.text})`
              : "Opening Tape"}
          </strong>
        </div>
        <div className="summary-card">
          <span>Wall Projector</span>
          <strong>
            {state.transLuxOwned ? (
              <ConceptLink
                term="Trans-Lux Daylight Ticker"
                onOpenConcept={onOpenEncyclopedia}
              >
                Trans-Lux Installed
              </ConceptLink>
            ) : (
              "Paper Tape Only"
            )}
          </strong>
        </div>
      </div>

      <table className="ledger-table" aria-label="Live Stock Ticker Quotations">
        <thead>
          <tr>
            <th>Tape Symbol</th>
            <th>Listed Company</th>
            <th>Industry</th>
            <th className="num">Prior Close</th>
            <th className="num">
              {tapeLate ? "Last Print (As Printed)" : "Last Print"}
            </th>
            <th className="num">Weekly Change</th>
            <th className="num">Floor Ticket</th>
          </tr>
        </thead>
        <tbody>
          {rows.map((r) => (
            <tr key={r.company.id}>
              <td>
                <strong>{r.abbr}</strong>
              </td>
              <td>{r.company.name}</td>
              <td>{r.company.industry}</td>
              <td className="num">{r.prevStr}</td>
              <td className="num">
                <strong>{r.priceStr}</strong>
              </td>
              <td className="num">
                <span
                  className={
                    r.change.direction === "up"
                      ? "val-up"
                      : r.change.direction === "down"
                        ? "val-down"
                        : ""
                  }
                >
                  {r.change.symbol} {r.change.text}
                </span>
              </td>
              <td className="num">
                <button
                  type="button"
                  className="btn-brass"
                  style={{ padding: "6px 10px", fontSize: "0.8rem" }}
                  onClick={() => onTradeCompany(r.company.id)}
                >
                  Trade
                </button>
              </td>
            </tr>
          ))}
        </tbody>
      </table>

      {tapeLate && (
        <p className="tape-stale-line" role="note">
          These standings stand as the tape last printed them — the
          floor has traded past them, and orders worked from this
          desk fill at the printed figures until the tape catches
          up.
        </p>
      )}
    </DeskFolioShell>
  );
};
