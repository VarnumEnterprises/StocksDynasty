import React, { useEffect, useMemo, useState } from "react";
import {
  getAssistantBriefing,
  getCompanyNameOnDate,
  getMarketMood,
  getNetWorthCents,
  getPreviousPriceBeforeDate,
  getPriceOnDate,
  getPublishedNews,
  isCrashPeriod,
  isTapeLateOn,
  isTransLuxAvailable,
  judgmentStands,
} from "../engine/marketEngine";
import { waitingWorkFor } from "../engine/waitingWork";
import {
  boardEnlarged,
  boardSeatedCompanyIds,
  quotationReadingFor,
} from "../engine/deskScreens";
import {
  assistantProfileFor,
  headBrokerAppearanceFor,
} from "../engine/characters";
import { brokerPayRuleOn, rosterOf } from "../engine/staffing";
import {
  convertCountToUnit,
  formatDateMedium,
  formatMoney,
  formatQuotationOnDate,
  formatSignedQuotationChangeOnDate,
  getCalendarParts,
} from "../engine/formatting";
import {
  boardBoundsFor,
  getHotspotById,
  getRoomLayoutForEra,
  type HotspotRect,
  type OfficeHotspotId,
} from "../config/roomLayouts";
import type { GameState, LoadedEraData, StepMode } from "../engine/types";
import { BrokerPortrait } from "./BrokerPortrait";

const PixiOfficeScene = React.lazy(() => import("./PixiOfficeScene"));

interface OfficeScreenProps {
  data: LoadedEraData;
  state: GameState;
  muted: boolean;
  reducedMotion: boolean;
  toastMessage: string | null;
  /** The plain words of a standing save failure (Step 12's pair, part two), or null where the last write landed. Unlike the toast, the line stands until a write lands and clears it. */
  saveFailureMessage: string | null;
  pulseTick: number;
  hasActiveOverlay: boolean;
  onAdvanceCalendar: () => void;
  onChangeStepMode: (mode: StepMode) => void;
  onToggleMute: () => void;
  onOpenPaper: () => void;
  onOpenLedger: () => void;
  onOpenEraReview: () => void;
  onOpenTrade: (companyID?: string) => void;
  onOpenClients: () => void;
  onOpenCircle: () => void;
  onOpenRivals: () => void;
  onOpenNewIssues: (tab?: "newIssues" | "ventureDesk" | "ventureLedger") => void;
  onOpenTray: () => void;
  onOpenTicker: () => void;
  onOpenCatalog: () => void;
  onOpenAssistant: () => void;
  onOpenEncyclopedia: (term?: string) => void;
  onOpenSettings: () => void;
  onSaveAndQuit: () => void;
  onQuitWithoutSaving: () => void;
}

export const OfficeScreen: React.FC<OfficeScreenProps> = ({
  data,
  state,
  muted,
  reducedMotion,
  toastMessage,
  saveFailureMessage,
  pulseTick,
  hasActiveOverlay,
  onAdvanceCalendar,
  onChangeStepMode,
  onToggleMute,
  onOpenPaper,
  onOpenLedger,
  onOpenEraReview,
  onOpenTrade,
  onOpenClients,
  onOpenCircle,
  onOpenRivals,
  onOpenNewIssues,
  onOpenTray,
  onOpenTicker,
  onOpenCatalog,
  onOpenAssistant,
  onOpenEncyclopedia,
  onOpenSettings,
  onSaveAndQuit,
  onQuitWithoutSaving,
}) => {
  const layout = useMemo(() => getRoomLayoutForEra(1), []);
  const [hovered, setHovered] = useState<OfficeHotspotId>(null);
  const [calendarTurning, setCalendarTurning] = useState(false);
  const [exitPopoverOpen, setExitPopoverOpen] = useState(false);

  const currentSegment =
    data.eraSegments.find(
      (s) => state.currentDate >= s.firstDate && state.currentDate <= s.lastDate
    ) ?? data.eraSegments[data.eraSegments.length - 1];
  const centuryStanding = data.eraSegments.length > 1;
  // The board's reading (Tech Remedy Family 1, Gregory's
  // rulings, Dec 29, 2026): the morning the board reads — the
  // week's standing the morning it prints where the
  // Teleregister stands, the Saturday close where it does
  // not — and the names it chalks, the firm's own, holdings
  // first then watched, cut at the board's measure.
  const quotationReading = useMemo(
    () => quotationReadingFor(data, state),
    [data, state]
  );
  const boardCompanyIds = useMemo(
    () => boardSeatedCompanyIds(data, state, quotationReading.date),
    [data, state, quotationReading]
  );

  const netWorthCents = useMemo(
    () => getNetWorthCents(data, state),
    [data, state]
  );

  // The firm's standing weekly salary bill, read from the
  // roster and the pay rule in force — the salary stands at
  // the rule's figure for EACH broker, and each broker's share
  // of their own book's commissions stands beside it (bug
  // sweep, Dec 28, 2026: the rail formerly named one broker's
  // salary as the firm's whole payroll, whatever the roster).
  const payRule = brokerPayRuleOn(state.currentDate);
  const weeklySalaryBillCents =
    payRule.weeklySalaryCents * rosterOf(state).brokers.length;

  const crashActive = isCrashPeriod(state.currentDate);
  // The tape's lateness stands on the engine's one rule
  // (isTapeLateOn): the crowded weeks of the 1929 break, and
  // never on or after the black-box conversion morning. No
  // instrument the house holds — the Trans-Lux projector among
  // them — cures it, so every surface reads this one figure.
  const tapeLate = isTapeLateOn(state.currentDate);
  const mood = getMarketMood(state.currentDate);
  const cal = getCalendarParts(state.currentDate);
  // The standing assistant of the character book (Step 13):
  // her own name, her title keyed at the standing year.
  const assistant = assistantProfileFor(state);
  const briefing = useMemo(
    () => getAssistantBriefing(data, state),
    [data, state]
  );

  const latestNewsDate = useMemo(() => {
    const items = getPublishedNews(data, state.currentDate);
    return items[0]?.isoDate ?? null;
  }, [data, state.currentDate]);

  const unreadPaper =
    latestNewsDate !== null &&
    (state.lastPaperReadDate === null ||
      latestNewsDate > state.lastPaperReadDate);

  // The one waiting-work reading (Bug Sweep 2): every surface
  // that counts the tray reads the same reader — signed client
  // orders, open venture circulars, standing elections, and
  // open new issues — so the office badge, the drawer's slip,
  // and her answer can never disagree about the tray.
  const waitingWork = waitingWorkFor(state, data);
  const pendingClientOrders = waitingWork.clientOrders;
  const openSyndicateItems =
    waitingWork.newIssues +
    waitingWork.ventureCirculars +
    waitingWork.elections;
  const pendingTrayItems = waitingWork.total;

  const transLuxReady = isTransLuxAvailable(state);
  const clockLocked = judgmentStands(state) || state.eraComplete;

  const boardRows = useMemo(() => {
    const { date, unit, prevUnit } = quotationReading;
    return boardCompanyIds.flatMap((companyId) => {
      const company = data.companiesById[companyId];
      if (!company) return [];
      const price = getPriceOnDate(data, company.id, date) ?? 0;
      const prev = getPreviousPriceBeforeDate(data, company.id, date);
      // The previous count stands in its own segment's unit; at a
      // unit seam the change reads across the conversion (exact
      // but for the one sixteenth-to-cent reading, which rounds to
      // the nearest cent — the era's own display grain).
      const delta =
        prev === null
          ? 0
          : price - Math.round(convertCountToUnit(prev, prevUnit, unit));
      const change = formatSignedQuotationChangeOnDate(delta, unit, date);
      return [
        {
          id: company.id,
          abbr:
            company.eraAbbreviation ??
            company.modernSymbol ??
            company.name.slice(0, 4).toUpperCase(),
          name: getCompanyNameOnDate(data, company.id, date),
          priceStr: formatQuotationOnDate(price, unit, date, false),
          change,
        },
      ];
    });
  }, [data, boardCompanyIds, quotationReading]);

  const tickerRibbonText = useMemo(() => {
    return boardRows
      .map((r) => `${r.abbr} ${r.priceStr} ${r.change.symbol}`)
      .join("   ·   ");
  }, [boardRows]);

  const triggerCalendarTurn = () => {
    if (clockLocked) return;
    setCalendarTurning(true);
    onAdvanceCalendar();
    window.setTimeout(() => setCalendarTurning(false), 260);
  };

  // Close Exit Door popover if another overlay opens
  useEffect(() => {
    if (hasActiveOverlay && exitPopoverOpen) {
      setExitPopoverOpen(false);
    }
  }, [hasActiveOverlay, exitPopoverOpen]);

  // Single-key shortcuts when no overlay or input is active
  useEffect(() => {
    const onKeyDown = (e: KeyboardEvent) => {
      if (
        e.target instanceof HTMLInputElement ||
        e.target instanceof HTMLTextAreaElement ||
        e.target instanceof HTMLSelectElement
      ) {
        return;
      }

      if (e.key === "Escape" && exitPopoverOpen && !hasActiveOverlay) {
        e.preventDefault();
        setExitPopoverOpen(false);
        return;
      }

      if (hasActiveOverlay) return;

      const key = e.key.toLowerCase();
      if (e.code === "Space" || key === "w") {
        e.preventDefault();
        if (key === "w" && state.stepMode !== "weekly") {
          onChangeStepMode("weekly");
        }
        triggerCalendarTurn();
      } else if (key === "m") {
        e.preventDefault();
        if (state.stepMode !== "monthly") {
          onChangeStepMode("monthly");
        }
        triggerCalendarTurn();
      } else if (key === "1" || key === "t") {
        e.preventDefault();
        onOpenTrade();
      } else if (key === "2" || key === "l") {
        e.preventDefault();
        onOpenLedger();
      } else if (key === "3" || key === "c") {
        e.preventDefault();
        onOpenClients();
      } else if (key === "4" || key === "v") {
        e.preventDefault();
        onOpenNewIssues("newIssues");
      } else if (key === "8") {
        e.preventDefault();
        onOpenTray();
      } else if (key === "5") {
        e.preventDefault();
        onOpenCatalog();
      } else if (key === "6") {
        e.preventDefault();
        onOpenTicker();
      } else if (key === "9") {
        e.preventDefault();
        onOpenEncyclopedia();
      } else if (key === "n" || key === "p") {
        e.preventDefault();
        onOpenPaper();
      } else if (key === "a") {
        e.preventDefault();
        onOpenAssistant();
      } else if (e.key === "Escape") {
        e.preventDefault();
        setExitPopoverOpen((open) => !open);
      }
    };
    window.addEventListener("keydown", onKeyDown);
    return () => window.removeEventListener("keydown", onKeyDown);
  });

  const brokerMood: "calm" | "worried" | "triumph" =
    crashActive || judgmentStands(state)
      ? "worried"
      : state.eraComplete || netWorthCents > state.startingCashCents * 1.25
        ? "triumph"
        : "calm";

  const activeHotspot: HotspotRect | null = useMemo(
    () => getHotspotById(layout, hovered),
    [layout, hovered]
  );

  const mirrorHotspots = useMemo(
    () =>
      layout.hotspots.filter(
        (h) => h.id !== "chalkboard" && h.id !== "calendar"
      ),
    [layout]
  );

  const activateHotspot = (hotspot: HotspotRect) => {
    switch (hotspot.surface) {
      case "trade":
        onOpenTrade();
        break;
      case "ledger":
        onOpenLedger();
        break;
      case "clients":
        onOpenClients();
        break;
      case "newIssues":
        onOpenNewIssues("newIssues");
        break;
      case "ticker":
        onOpenTicker();
        break;
      case "catalog":
        onOpenCatalog();
        break;
      case "tray":
        onOpenTray();
        break;
      case "paper":
        onOpenPaper();
        break;
      case "assistant":
        onOpenAssistant();
        break;
      case "encyclopedia":
        onOpenEncyclopedia();
        break;
      case "exit":
        setExitPopoverOpen((open) => !open);
        break;
      case "calendar":
        triggerCalendarTurn();
        break;
    }
  };

  const getHotspotTagText = (hotspot: HotspotRect): string => {
    if (hotspot.id === "phone") {
      return pendingClientOrders > 0
        ? `Client Book (${pendingClientOrders})`
        : "Client Book";
    }
    if (hotspot.id === "syndicate") {
      return openSyndicateItems > 0
        ? `New Issues (${openSyndicateItems})`
        : "New Issues";
    }
    if (hotspot.id === "ticker") {
      return state.transLuxOwned ? "Stock Ticker · Live" : "Stock Ticker";
    }
    if (hotspot.id === "catalog") {
      return transLuxReady ? "Supply Catalog · New" : "Supply Catalog";
    }
    if (hotspot.id === "tray") {
      return pendingTrayItems > 0
        ? `Message Tray (${pendingTrayItems})`
        : "Message Tray";
    }
    if (hotspot.id === "assistant") {
      return assistant.shortName;
    }
    return hotspot.label;
  };

  const hasHotspotAlertDot = (
    hotspot: HotspotRect
  ): "red" | "gold" | null => {
    if (hotspot.id === "paper" && unreadPaper) return "red";
    if (hotspot.id === "phone" && pendingClientOrders > 0) return "red";
    if (hotspot.id === "syndicate" && openSyndicateItems > 0) return "gold";
    if (hotspot.id === "tray" && pendingTrayItems > 0) return "red";
    if (hotspot.id === "catalog" && transLuxReady) return "gold";
    return null;
  };

  // The slate in the room stands at the measure the holding
  // gives it: the enlarged bounds — the board itself larger on
  // the wall — where A Larger Quotations Board is held.
  const boardBounds = boardBoundsFor(layout, boardEnlarged(state));
  const boardStyle: React.CSSProperties = {
    left: `${boardBounds.x * 100}%`,
    top: `${boardBounds.y * 100}%`,
    width: `${boardBounds.w * 100}%`,
    height: `${boardBounds.h * 100}%`,
  };

  const calendarStyle: React.CSSProperties = {
    left: `${layout.calendarBounds.x * 100}%`,
    top: `${layout.calendarBounds.y * 100}%`,
    width: `${layout.calendarBounds.w * 100}%`,
    height: `${layout.calendarBounds.h * 100}%`,
  };

  const doorGlassStyle: React.CSSProperties = {
    left: `${layout.doorGlassBounds.x * 100}%`,
    top: `${layout.doorGlassBounds.y * 100}%`,
    width: `${layout.doorGlassBounds.w * 100}%`,
    height: `${layout.doorGlassBounds.h * 100}%`,
  };

  const directoryStyle: React.CSSProperties = {
    left: `${layout.directoryBounds.x * 100}%`,
    top: `${layout.directoryBounds.y * 100}%`,
    width: `${layout.directoryBounds.w * 100}%`,
    height: `${layout.directoryBounds.h * 100}%`,
  };

  return (
    <div className={`office-shell ${reducedMotion ? "reduced-motion" : ""}`}>
      {/* Band 1: Top Frame Bar — No redundant Office Door button (the door itself is clickable) */}
      <header
        className={`top-frame-bar ${crashActive ? "crash-mode" : ""}`}
        aria-label="Firm Nameplate and Office Controls"
      >
        <div className="top-frame-left">
          <span className="era-chip">
            Era {currentSegment?.era ?? 1} ·{" "}
            {currentSegment?.firstDate.slice(0, 4) ?? "1926"}–
            {currentSegment?.lastDate.slice(0, 4) ?? "1936"}
          </span>
        </div>

        <div className="brass-nameplate" aria-label="Firm Nameplate">
          <div className="brass-nameplate-title">
            <img
              src="./art/logo-crown.png"
              alt=""
              aria-hidden="true"
              className="bar-crown"
            />
            <span>{state.firmName.toUpperCase()}</span>
          </div>
          <div className="brass-nameplate-sub">
            <span>{formatDateMedium(state.currentDate)}</span>
            <span aria-hidden="true">·</span>
            <span>House Cash {formatMoney(state.cashCents)}</span>
          </div>
        </div>

        <div className="top-frame-right">
          <button
            type="button"
            className="bar-icon-btn"
            onClick={() => onOpenEncyclopedia()}
            title="Open The Financial Encyclopedia (Shortcut 9)"
          >
            Encyclopedia (9)
          </button>

          <div
            className="advance-clock-pill"
            role="group"
            aria-label="Persistent Advance Clock"
          >
            <button
              type="button"
              className={`clock-mode-btn ${state.stepMode === "weekly" ? "active" : ""}`}
              aria-pressed={state.stepMode === "weekly"}
              onClick={() => onChangeStepMode("weekly")}
              title="Advance one Saturday at a time (Shortcut W)"
            >
              Week
            </button>
            <button
              type="button"
              className={`clock-mode-btn ${state.stepMode === "monthly" ? "active" : ""}`}
              aria-pressed={state.stepMode === "monthly"}
              onClick={() => onChangeStepMode("monthly")}
              title="Step every Saturday to month end, pausing on major market events (Shortcut M)"
            >
              Month
            </button>
            <button
              type="button"
              className="clock-step-btn"
              disabled={clockLocked}
              onClick={triggerCalendarTurn}
            >
              {state.eraComplete
                ? centuryStanding
                  ? "Century Complete"
                  : "Era Complete"
                : state.bankruptcy.closed
                  ? "Firm Closed"
                  : state.bankruptcy.pendingJudgment
                    ? "Judgment Stands"
                    : state.stepMode === "weekly"
                      ? "Advance Week →"
                      : "Advance Month →"}
            </button>
          </div>
        </div>
      </header>

      {/* Band 2: Interactive PixiJS 8 Straight-On Stage inside Dark Walnut Matting */}
      <main className="stage-viewport">
        {/* The standing live region (Decision 106): a trade's
            result and a step's report land here and are
            announced as they land. The region stands mounted
            whether or not a message stands in it, so the
            announcement never depends on the region arriving
            with its text; the visible pill comes and goes with
            the message, as it always has. */}
        <div role="status" aria-live="polite">
          {toastMessage && <div className="office-toast">{toastMessage}</div>}
        </div>

        {/* The save failure's standing line (Step 12's pair,
            part two): spoken in plain words from the moment a
            write fails, and standing — where the toast comes
            and goes — until a write lands and clears it. */}
        {saveFailureMessage && (
          <div className="office-save-notice" role="alert">
            {saveFailureMessage}
          </div>
        )}

        <div className="office-stage">
          <React.Suspense
            fallback={<div className="pixi-layer" aria-hidden="true" />}
          >
            <PixiOfficeScene
              layout={layout}
              assistantId={state.assistantId}
              dateIndex={state.dateIndex}
              crashActive={crashActive}
              transLuxOwned={state.transLuxOwned}
              tickerRibbonText={tickerRibbonText}
              reducedMotion={reducedMotion}
              hoveredHotspot={hovered}
              pulseTick={pulseTick}
            />
          </React.Suspense>

          {/* Layer 6: Accessible DOM Mirror + Flat 0-Degree Live Diegetic Instruments */}
          <div className="diegetic-layer">
            {tapeLate && (
              <div className="tape-late-banner" role="alert">
                EXCHANGE BULLETIN · TAPE RUNNING 48 MINUTES LATE
              </div>
            )}

            {/* Etched Firm Name on the Frosted Glass of the Office Entrance Door */}
            <div
              className="door-glass-etch"
              style={doorGlassStyle}
              aria-hidden="true"
            >
              <span className="door-glass-firm">
                {state.firmName.toUpperCase()}
              </span>
              <span className="door-glass-rule" />
              <span className="door-glass-sub">BROKERAGE OFFICE</span>
            </div>

            {/* Live Roster on the Pin-Card Staff Directory beside the Door:
                the head broker first, then every broker the firm has
                hired in roster order (Step 7 — Staffing and Broker
                Pay), then the assistant at the desk beside. */}
            <div
              className={`staff-directory-overlay${
                rosterOf(state).brokers.length > 1 ? " many" : ""
              }`}
              style={directoryStyle}
              aria-hidden="true"
            >
              <div className="dir-slot">
                <strong>Partner</strong>
                <span>Head Broker</span>
              </div>
              {rosterOf(state)
                .brokers.filter((broker) => !broker.isHeadBroker)
                .map((broker) => (
                  <div className="dir-slot" key={broker.id}>
                    <strong>{broker.name}</strong>
                    <span>Broker</span>
                  </div>
                ))}
              <div className="dir-slot">
                <strong>{assistant.shortName}</strong>
                <span>{assistant.roleTitle.split(" ")[0]}</span>
              </div>
            </div>

            {/* Dead-Flat 0-Degree Wall Chalkboard — QUOTATIONS */}
            <section
              className="chalkboard-overlay straight-on"
              aria-label="Quotation Board"
              onMouseEnter={() => setHovered("chalkboard")}
              onMouseLeave={() => setHovered(null)}
              onFocus={() => setHovered("chalkboard")}
              onBlur={() => setHovered(null)}
              style={boardStyle}
            >
              <div className="chalkboard-title">QUOTATIONS</div>
              {/* The board names the morning it reads, in the
                  trade folio's form: kept current by wire where
                  the Teleregister stands, the Saturday close
                  where it does not. */}
              <div
                className="chalkboard-title"
                style={{ borderBottom: "none", fontWeight: 400 }}
              >
                {quotationReading.byWire
                  ? "Quotations Kept Current By Wire"
                  : "Saturday Closing Quotations"}{" "}
                · {formatDateMedium(quotationReading.date)}
              </div>
              <div className="chalkboard-grid">
                {boardRows.map((row) => (
                  <button
                    key={row.id}
                    type="button"
                    className="chalk-row"
                    onClick={() => onOpenTrade(row.id)}
                    aria-label={`Trade ${row.name}, quoted at ${row.priceStr}, ${row.change.text}`}
                  >
                    <span className="chalk-abbr">{row.abbr}</span>
                    <span className="chalk-price">
                      <span>{row.priceStr}</span>
                      <span
                        className={
                          row.change.direction === "up"
                            ? "chalk-up"
                            : row.change.direction === "down"
                              ? "chalk-down"
                              : "chalk-flat"
                        }
                        aria-hidden="true"
                      >
                        {row.change.symbol}
                      </span>
                    </span>
                  </button>
                ))}
              </div>
            </section>

            {/* Dead-Flat 0-Degree Tear-Off Wall Calendar */}
            <button
              type="button"
              className={`wall-calendar-btn straight-on ${calendarTurning ? "turning" : ""}`}
              style={calendarStyle}
              disabled={clockLocked}
              onClick={triggerCalendarTurn}
              onMouseEnter={() => setHovered("calendar")}
              onMouseLeave={() => setHovered(null)}
              onFocus={() => setHovered("calendar")}
              onBlur={() => setHovered(null)}
              aria-label={
                state.eraComplete
                  ? centuryStanding
                    ? "The Century Is Complete on December 26, 2026"
                    : "Era 1 Complete on December 26, 1936"
                  : state.bankruptcy.closed
                    ? "Firm Closed by Judgment of Bankruptcy"
                    : state.bankruptcy.pendingJudgment
                      ? "Judgment of Bankruptcy Stands Against the Firm"
                      : state.stepMode === "weekly"
                      ? `Wall Calendar: ${cal.weekday}, ${cal.monthName} ${cal.day}, ${cal.year}. Activate to advance one week.`
                      : `Wall Calendar: ${cal.weekday}, ${cal.monthName} ${cal.day}, ${cal.year}. Activate to advance to month end.`
              }
            >
              <span className="cal-month-band">{cal.monthUpper}</span>
              <span className="cal-day-sheet">
                <span className="cal-day-num">{cal.day}</span>
                <span className="cal-weekday">{cal.year}</span>
              </span>
            </button>

            {/* Declarative Layer-6 Accessible Hotspot Mirror Buttons */}
            {mirrorHotspots.map((hotspot) => {
              const dot = hasHotspotAlertDot(hotspot);
              const tagText = getHotspotTagText(hotspot);
              const isTrayWithCount =
                hotspot.id === "tray" && pendingTrayItems > 0;
              return (
                <button
                  key={hotspot.id}
                  type="button"
                  className={`hotspot-btn hotspot-${hotspot.id} ${hovered === hotspot.id ? "is-hovered" : ""}`}
                  style={{
                    left: `${hotspot.x * 100}%`,
                    top: `${hotspot.y * 100}%`,
                    width: `${hotspot.w * 100}%`,
                    height: `${hotspot.h * 100}%`,
                  }}
                  onClick={() => activateHotspot(hotspot)}
                  onMouseEnter={() => setHovered(hotspot.id)}
                  onMouseLeave={() => setHovered(null)}
                  onFocus={() => setHovered(hotspot.id)}
                  onBlur={() => setHovered(null)}
                  aria-label={`${tagText}${hotspot.shortcut ? ` (Shortcut ${hotspot.shortcut})` : ""}: ${hotspot.helpLine}`}
                >
                  {isTrayWithCount && (
                    <span
                      className="tray-count-badge"
                      aria-hidden="true"
                    >
                      {pendingTrayItems}
                    </span>
                  )}
                  <span
                    className={`hotspot-tag ${
                      hotspot.id === "ticker" ||
                      hotspot.id === "catalog" ||
                      dot !== null
                        ? "always-subtle"
                        : ""
                    }`}
                  >
                    {dot && (
                      <span
                        className={`hotspot-dot ${dot === "gold" ? "gold" : ""}`}
                        aria-hidden="true"
                      />
                    )}
                    <span>{tagText}</span>
                    {hotspot.shortcut && (
                      <kbd className="hotspot-kbd" aria-hidden="true">
                        {hotspot.shortcut}
                      </kbd>
                    )}
                  </span>
                </button>
              );
            })}

            {/* Anchored Exit Door Popover beside the actual frosted-glass oak Office Door */}
            {exitPopoverOpen && (
              <div
                className="exit-door-popover door-anchored"
                role="dialog"
                aria-modal="false"
                aria-labelledby="exit-door-title"
              >
                <div className="exit-door-header">
                  <strong id="exit-door-title">Office Exit Door</strong>
                  <button
                    type="button"
                    className="exit-door-dismiss"
                    onClick={() => setExitPopoverOpen(false)}
                    aria-label="Close Exit Door menu"
                  >
                    ✕
                  </button>
                </div>
                <p className="exit-door-copy">
                  Leave {state.firmName} on {formatDateMedium(state.currentDate)}
                  ? Choose whether to record this session before returning to
                  the Title Screen.
                </p>
                <div className="exit-door-actions">
                  <button
                    type="button"
                    className="btn-brass"
                    onClick={() => {
                      setExitPopoverOpen(false);
                      onSaveAndQuit();
                    }}
                  >
                    Save And Quit To Menu
                  </button>
                  <button
                    type="button"
                    className="btn-danger"
                    onClick={() => {
                      setExitPopoverOpen(false);
                      onQuitWithoutSaving();
                    }}
                  >
                    Quit To Menu Without Saving
                  </button>
                  <button
                    type="button"
                    className="btn-ink"
                    onClick={() => setExitPopoverOpen(false)}
                  >
                    Stay At Desk
                  </button>
                </div>
              </div>
            )}

            {/* Bottom Mahogany Desk Apron Strip (Zero Prop Overlap): Layer-1 Help on Hover/Focus OR Quiet Assistant Briefing */}
            <div className="desk-apron-strip">
              {activeHotspot && !exitPopoverOpen ? (
                <div
                  className="apron-help-placard"
                  role="status"
                  aria-live="polite"
                >
                  <span className="layer1-help-label">
                    {activeHotspot.shortcut && (
                      <kbd className="layer1-help-kbd">
                        {activeHotspot.shortcut}
                      </kbd>
                    )}
                    <strong>{activeHotspot.label}</strong>
                  </span>
                  <span className="apron-help-sep" aria-hidden="true">
                    ·
                  </span>
                  <span className="layer1-help-text">
                    {activeHotspot.helpLine}
                  </span>
                </div>
              ) : (
                <button
                  type="button"
                  className={`apron-whisper-btn ${crashActive ? "panic" : ""}`}
                  onClick={onOpenAssistant}
                  aria-label={`Open conversation with ${assistant.fullName}, ${assistant.roleTitle}`}
                >
                  <span className="apron-portrait-wrap">
                    <BrokerPortrait
                      appearance={headBrokerAppearanceFor(state)}
                      mood={brokerMood}
                      size={30}
                      label={`Managing Partner of ${state.firmName}`}
                    />
                  </span>
                  <strong className="apron-assistant-name">
                    {assistant.fullName}:
                  </strong>
                  <span className="apron-briefing-text">{briefing}</span>
                  <span className="apron-week-pill">
                    Wk {state.dateIndex + 1}/{data.dates.length}
                  </span>
                </button>
              )}
            </div>
          </div>
        </div>
      </main>

      {/* Band 3: Slim 48px Bottom Foot Rail */}
      <footer
        className={`bottom-foot-rail ${crashActive ? "crash-mode" : ""}`}
        aria-label="Office Status Rail"
      >
        <div className="foot-rail-group">
          <div className="foot-stat">
            <span>Managing Partner</span>
            <strong>Head Broker</strong>
          </div>
          <div className="foot-stat">
            <span>Assistant</span>
            <strong>
              {assistant.fullName} ({assistant.roleTitle})
            </strong>
          </div>
          <div className="foot-stat">
            <span>Standing</span>
            <strong>{state.tier} Tier</strong>
          </div>
          <div className="foot-stat">
            <span>Payroll</span>
            <strong>
              {formatMoney(weeklySalaryBillCents)} / wk + Book Shares
            </strong>
          </div>
          <div className="foot-stat">
            <span>Firm Net Worth</span>
            <strong>{formatMoney(netWorthCents)}</strong>
          </div>
        </div>

        <div className="foot-rail-controls">
          <span className={`mood-badge ${crashActive ? "panic" : ""}`}>
            {crashActive
              ? tapeLate
                ? "Exchange Panic · Tape Late"
                : "Exchange Panic"
              : mood}
          </span>
          <button
            type="button"
            className="bar-icon-btn"
            onClick={onOpenEraReview}
          >
            Report Cards
          </button>
          <button
            type="button"
            className="bar-icon-btn"
            onClick={onOpenCircle}
          >
            Inner Circle
          </button>
          <button
            type="button"
            className="bar-icon-btn"
            onClick={onOpenRivals}
          >
            The Other Houses
          </button>
          <button
            type="button"
            className="bar-icon-btn"
            onClick={onOpenSettings}
          >
            Settings
          </button>
          <button
            type="button"
            className="bar-icon-btn"
            aria-pressed={!muted}
            onClick={onToggleMute}
          >
            {muted ? "Sound Off" : "Sound On"}
          </button>
          {/* No motion control stands on this rail (Decision
              106, reconciled at Step 14): Reduce Motion is the
              device's setting, the game honors it, and the
              Settings page states the fact. A switch here would
              be a second source of truth beside the device's. */}
        </div>
      </footer>
    </div>
  );
};
