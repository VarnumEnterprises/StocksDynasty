import React, { useEffect, useMemo, useState } from "react";
import {
  buyEtfForFirm,
  buyIndexOption,
  buyOptionCall,
  closeIndexOption,
  closeOptionPosition,
  etfPriceCents,
  etfRecordsStanding,
  etfStandingLine,
  exerciseIndexOption,
  exerciseOptionPosition,
  getCompanyDescriptionOnDate,
  getCompanyNameOnDate,
  getListedCompanies,
  getMaxAffordableShares,
  getPackPriceUnit,
  getPreviousPriceBeforeDate,
  getPreviousTapePriceBeforeDate,
  getPriceOnDate,
  getTapePriceOnDate,
  isTapeLateOn,
  getVisiblePriceHistory,
  indexContractSpec,
  indexDeskStandingLine,
  indexExpiriesOn,
  indexLevelHundredthsForWeek,
  indexOptionsDeskOpen,
  indexPremiumCentsPerContract,
  indexStrikeLadder,
  instrumentsOf,
  optionsCallPremiumCentsPerShare,
  optionsCarriedOn,
  optionsDeskHelp,
  optionsDeskOpen,
  optionsExpiriesOn,
  optionsStrikeLadderCents,
  optionsVolatilityFor,
  previewFirmTrade,
  sellEtfForFirm,
  setIndexOptionExerciseByExceptionOff,
  setOptionExerciseByExceptionOff,
  spotCentsPerShare,
  writeIndexOption,
  writeOptionCall,
  type InstrumentResult,
} from "../../engine/marketEngine";
import { negotiatedRatesStanding } from "../../engine/commissions";
import { getStandingWord } from "../../engine/clientBook";
import {
  deskLineFor,
  quotationReadingFor,
} from "../../engine/deskScreens";
import { techHoldingFor } from "../../engine/techTree";
import {
  ALGO_NODE_ID,
  INSTINET_NODE_ID,
  isBlockOrder,
  standingInstructionsOf,
  type OrderRoute,
} from "../../engine/routingLine";
import { streetEstimateLine } from "../../engine/wireWebsite";
import { getCompanyOfferingStandingLine } from "../../engine/offeringsAndVentures";
import {
  HEAD_BROKER_ID,
  brokerIdOfAccount,
} from "../../engine/staffing";
import {
  convertCountToUnit,
  formatDateMedium,
  formatMoney,
  formatQuotationOnDate,
  formatSignedMoney,
  formatSignedQuotationChangeOnDate,
} from "../../engine/formatting";
import type { GameState, LoadedEraData, StepMode } from "../../engine/types";
import { CitationLink } from "../CitationLink";
import { ConceptLink } from "../overlays/ConceptLink";
import { DeskFolioShell } from "../overlays/DeskFolioShell";
import { DeskLineBlock } from "../overlays/DeskLineBlock";

interface TradeModalProps {
  data: LoadedEraData;
  state: GameState;
  initialCompanyId: string | null;
  drawerOpen: boolean;
  onExecuteTrade: (
    companyID: string,
    side: "buy" | "sell",
    shares: number,
    route?: OrderRoute
  ) => void;
  /** The standing instructions' doors (Family 8 — the Routing Line): the player's own acts on the house machine's book. */
  onSetStandingInstruction?: (
    companyID: string,
    kind: "accumulate" | "distribute",
    targetShares: number
  ) => void;
  onCancelStandingInstruction?: (instructionId: string) => void;
  onInstrumentCall: (
    call: (
      d: LoadedEraData,
      s: GameState
    ) => InstrumentResult
  ) => void;
  onAdvanceCalendar: () => void;
  onChangeStepMode: (mode: StepMode) => void;
  onOpenEncyclopedia: (term?: string) => void;
  onClose: () => void;
  /** The tour's hooks (Step 13 — Character Life): a priced company chosen on the board, and the ticket's quantity set. The walk reads them; nothing here knows the walk. */
  onTourCompanyChosen?: (companyID: string) => void;
  onTourQuantitySet?: () => void;
}

export const TradeModal: React.FC<TradeModalProps> = ({
  data,
  state,
  initialCompanyId,
  drawerOpen,
  onExecuteTrade,
  onSetStandingInstruction,
  onCancelStandingInstruction,
  onInstrumentCall,
  onAdvanceCalendar,
  onChangeStepMode,
  onOpenEncyclopedia,
  onClose,
  onTourCompanyChosen,
  onTourQuantitySet,
}) => {
  const unit = getPackPriceUnit(data, state.currentDate);
  const prevUnit = getPackPriceUnit(data, state.previousDate);
  const listed = useMemo(
    () => getListedCompanies(data, state.currentDate),
    [data, state.currentDate]
  );

  // The folio's quotation reading (Tech Remedy Family 1,
  // Gregory's rulings, Dec 29, 2026): the quoted issues read
  // the week's standing the morning it prints where the
  // Teleregister stands, and the Saturday close where it does
  // not. The order ticket below keeps the floor's own standing
  // — orders settle on the floor, as every settlement does —
  // and the desk line, where a screen serves the head desk,
  // carries the last sale at that same floor standing.
  const quotation = useMemo(
    () => quotationReadingFor(data, state),
    [data, state]
  );
  const headDeskLine = useMemo(
    () => deskLineFor(data, state, HEAD_BROKER_ID),
    [data, state]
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

  // Family 8 — the Routing Line: the road the firm ticket
  // travels (the floor, or the crossing for a block where the
  // house holds Instinet), and the standing instruction the
  // player may set on the name in view.
  const [route, setRoute] = useState<OrderRoute>("floor");
  const [instructionKind, setInstructionKind] = useState<
    "accumulate" | "distribute"
  >("accumulate");
  const [instructionTarget, setInstructionTarget] = useState<string>("500");

  // Step 10 — Instruments: the desks' own ticket state.
  const [optExpiryKey, setOptExpiryKey] = useState<string>("");
  const [optStrike, setOptStrike] = useState<string>("");
  const [optContracts, setOptContracts] = useState<string>("1");
  const [fundId, setFundId] = useState<string>("");
  const [fundShares, setFundShares] = useState<string>("10");
  const [idxSymbol, setIdxSymbol] = useState<string>("OEX");
  const [idxStrike, setIdxStrike] = useState<string>("");
  const [idxExpiryKey, setIdxExpiryKey] = useState<string>("");
  const [idxContracts, setIdxContracts] = useState<string>("1");
  const [idxIsPut, setIdxIsPut] = useState<boolean>(false);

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

  // The crossing stands only where the order is a block and
  // the house holds the network; every other ticket reads the
  // floor, whatever the toggle last stood at.
  const instinetHeld = techHoldingFor(state.techTree, INSTINET_NODE_ID) !== null;
  const crossAvailable = instinetHeld && isBlockOrder(parsedShares);
  const effectiveRoute: OrderRoute = crossAvailable ? route : "floor";

  const preview = useMemo(
    () =>
      previewFirmTrade(
        data,
        state,
        selectedId,
        side,
        parsedShares,
        effectiveRoute
      ),
    [data, state, selectedId, side, parsedShares, effectiveRoute]
  );

  const algoHeld = techHoldingFor(state.techTree, ALGO_NODE_ID) !== null;
  const standingInstructions = standingInstructionsOf(state);
  const selectedInstruction = selectedId
    ? (standingInstructions.find((i) => i.companyID === selectedId) ?? null)
    : null;
  const parsedInstructionTarget = Math.max(
    0,
    Math.floor(Number(instructionTarget) || 0)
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

  // The desk line's own elements at the head desk (Tech
  // Remedy Family 1): the last sale of the selected name at
  // the floor's standing — the screen's current quote, read
  // at the morning itself whatever the chalked list reads —
  // and the standing of the head desk's own clients in the
  // name. Both stand only where a screen serves the head
  // desk; headDeskLine above is null where none does.
  const deskQuote = useMemo(() => {
    if (!headDeskLine || !selectedId) return null;
    const price = getPriceOnDate(data, selectedId, state.currentDate);
    if (price === null) return null;
    const prev = getPreviousPriceBeforeDate(
      data,
      selectedId,
      state.currentDate
    );
    const delta =
      prev === null
        ? 0
        : price - Math.round(convertCountToUnit(prev, prevUnit, unit));
    const change = formatSignedQuotationChangeOnDate(
      delta,
      unit,
      state.currentDate
    );
    return {
      priceStr: formatQuotationOnDate(price, unit, state.currentDate, false),
      changeText: `${change.symbol} ${change.direction === "flat" ? "0" : change.text}`,
    };
  }, [data, headDeskLine, selectedId, state.currentDate, unit, prevUnit]);

  const deskClientsInName = useMemo(() => {
    if (!headDeskLine || !selectedId) return [];
    const lines: { name: string; shares: number; standingWord: string }[] =
      [];
    for (const account of state.clientBook.keyClients) {
      if (account.closedDate !== null) continue;
      if (brokerIdOfAccount(account) !== HEAD_BROKER_ID) continue;
      const shares = account.holdings[selectedId]?.shares ?? 0;
      if (shares <= 0) continue;
      lines.push({
        name:
          data.clientRoster.clients.find((c) => c.id === account.id)?.name ??
          account.id,
        shares,
        standingWord: getStandingWord(account.standing),
      });
    }
    return lines;
  }, [data, headDeskLine, selectedId, state]);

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
    onExecuteTrade(selectedId, side, parsedShares, effectiveRoute);
  };

  // ---- Step 10 — Instruments: the desks standing on this morning ----
  const today = state.currentDate;
  const book = instrumentsOf(state);
  const deskOpen = optionsDeskOpen(today);
  const selectedCarried = selectedId
    ? optionsCarriedOn(data, selectedId, today)
    : false;
  const selectedSpotCents = selectedId
    ? spotCentsPerShare(data, selectedId, today)
    : null;
  const optExpiries = selectedId
    ? optionsExpiriesOn(today, selectedId)
    : [];
  const optExpiry =
    optExpiries.find((e) => `${e.year}-${e.month}` === optExpiryKey) ??
    optExpiries[0] ??
    null;
  const optLadder =
    selectedSpotCents !== null
      ? optionsStrikeLadderCents({
          spotDollars: selectedSpotCents / 100,
          on: today,
        })
      : [];
  const optStrikeCents =
    optLadder.find((s) => String(s) === optStrike) ?? optLadder[0] ?? 0;
  const optContractsParsed = Math.max(
    0,
    Math.floor(Number(optContracts) || 0)
  );
  const optPremiumPerShare =
    selectedSpotCents !== null && optExpiry && selectedId
      ? optionsCallPremiumCentsPerShare({
          spotDollars: selectedSpotCents / 100,
          strikeCents: optStrikeCents,
          on: today,
          expiryYear: optExpiry.year,
          expiryMonth: optExpiry.month,
          volatility: optionsVolatilityFor(data, selectedId, today),
        })
      : 0;

  const idxDeskOpen = indexOptionsDeskOpen(today);
  const idxSpec = indexContractSpec(idxSymbol);
  const idxLevel =
    idxSpec !== null
      ? indexLevelHundredthsForWeek(data, idxSpec.seriesID, today)
      : null;
  const idxExpiries = indexExpiriesOn(today);
  const idxExpiry =
    idxExpiries.find((e) => `${e.year}-${e.month}` === idxExpiryKey) ??
    idxExpiries[0] ??
    null;
  const idxLadder = idxLevel !== null ? indexStrikeLadder(idxLevel) : [];
  const idxStrikeHundredths =
    idxLadder.find((s) => String(s) === idxStrike) ?? idxLadder[4] ?? 0;
  const idxContractsParsed = Math.max(
    0,
    Math.floor(Number(idxContracts) || 0)
  );
  const idxPremiumPerContract =
    idxSpec !== null && idxExpiry
      ? indexPremiumCentsPerContract({
          data,
          spec: idxSpec,
          isPut: idxIsPut,
          strikeHundredths: idxStrikeHundredths,
          on: today,
          expiryYear: idxExpiry.year,
          expiryMonth: idxExpiry.month,
        })
      : 0;

  const standingFunds = etfRecordsStanding(today);
  const selectedFund =
    standingFunds.find((r) => r.id === fundId) ?? standingFunds[0] ?? null;
  const fundSharesParsed = Math.max(
    0,
    Math.floor(Number(fundShares) || 0)
  );
  const selectedFundPrice = selectedFund
    ? etfPriceCents(data, selectedFund, today)
    : null;

  return (
    <DeskFolioShell
      title="Trading Floor · Order Execution"
      subtitle={`${
        quotation.byWire
          ? "Quotations Kept Current By Wire"
          : "Saturday Closing Quotations"
      } · ${
        negotiatedRatesStanding(today)
          ? "Negotiated Exchange Commissions"
          : "Fixed Exchange Commissions"
      }`}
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
                term="Fractional Eighths"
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
                const priceCount = getTapePriceOnDate(
                  data,
                  company.id,
                  quotation.date
                );
                const price = priceCount ?? 0;
                const prev = getPreviousTapePriceBeforeDate(
                  data,
                  company.id,
                  quotation.date
                );
                const chg = formatSignedQuotationChangeOnDate(
                  prev === null
                    ? 0
                    : price -
                        Math.round(
                          convertCountToUnit(
                            prev,
                            quotation.prevUnit,
                            quotation.unit
                          )
                        ),
                  quotation.unit,
                  quotation.date
                );
                const held = state.holdings[company.id]?.shares ?? 0;
                const isSelected = company.id === selectedId;
                return (
                  <tr
                    key={company.id}
                    className={`clickable-row ${isSelected ? "selected-row" : ""}`}
                    onClick={() => {
                      setSelectedId(company.id);
                      onTourCompanyChosen?.(company.id);
                    }}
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
                      <strong>
                        {priceCount === null
                          ? "—"
                          : formatQuotationOnDate(
                              price,
                              quotation.unit,
                              quotation.date,
                              false
                            )}
                      </strong>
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
                      {priceCount === null
                        ? "—"
                        : `${chg.symbol} ${chg.direction === "flat" ? "0" : chg.text}`}
                    </td>
                    <td className="num">{held > 0 ? held : "—"}</td>
                  </tr>
                );
              })}
            </tbody>
          </table>
          {/* The tape's lateness, on the engine's one rule: in
              a late week this folio fills at the printed
              figures, and its face says so, as the ticker's
              does. */}
          {isTapeLateOn(state.currentDate) && (
            <p className="tape-stale-line" role="note">
              These standings stand as the tape last printed them — the
              floor has traded past them, and orders worked from this
              desk fill at the printed figures until the tape catches
              up.
            </p>
          )}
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
                  term="Industry"
                  onOpenConcept={onOpenEncyclopedia}
                />
                : {selectedCompany.industry} ·{" "}
                <ConceptLink
                  term="Founded"
                  onOpenConcept={onOpenEncyclopedia}
                >
                  Listed
                </ConceptLink>{" "}
                {formatDateMedium(
                  `${selectedCompany.listingDate.year}-${String(selectedCompany.listingDate.month).padStart(2, "0")}-${String(selectedCompany.listingDate.day).padStart(2, "0")}`
                )}{" "}
                ·{" "}
                <ConceptLink
                  term="Dividend"
                  onOpenConcept={onOpenEncyclopedia}
                >
                  Dividends
                </ConceptLink>
              </div>

              {/* Family 9 — Research Distribution (Gregory's
                  ruling, Dec 29, 2026): the estimates line
                  stands beside the company's record while the
                  service stands — the Street's collected
                  estimate, an information surface the
                  encyclopedia does not duplicate. */}
              {streetEstimateLine(data, state, selectedCompany.id) && (
                <p
                  style={{
                    margin: "0 0 8px",
                    fontSize: "0.82rem",
                    lineHeight: 1.45,
                    color: "#2b2b36",
                  }}
                >
                  {streetEstimateLine(data, state, selectedCompany.id)}
                </p>
              )}

              {description && (
                <>
                  <p
                    style={{
                      margin: "0 0 4px",
                      fontSize: "0.85rem",
                      lineHeight: 1.48,
                      color: "#2b2b36",
                    }}
                  >
                    {description.text}
                  </p>
                  {description.citations.length > 0 && (
                    <p
                      style={{
                        margin: "0 0 10px",
                        fontSize: "0.75rem",
                        lineHeight: 1.4,
                        color: "#5a5148",
                      }}
                    >
                      Sources:{" "}
                      {description.citations.map((citation, idx) => (
                        <React.Fragment key={citation}>
                          {idx > 0 && "; "}
                          <CitationLink citation={citation} />
                        </React.Fragment>
                      ))}
                    </p>
                  )}
                </>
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

              {headDeskLine && (
                <DeskLineBlock
                  line={headDeskLine}
                  quote={
                    deskQuote ? (
                      <div style={{ marginTop: 4 }}>
                        <em>The last sale:</em> {deskQuote.priceStr} (
                        {deskQuote.changeText}) at the floor's standing
                        this morning.
                      </div>
                    ) : undefined
                  }
                  nameStanding={
                    <div style={{ marginTop: 4 }}>
                      <em>Your desk's clients in this name:</em>{" "}
                      {deskClientsInName.length > 0
                        ? deskClientsInName.map((client, idx) => (
                            <span key={idx} style={{ display: "block" }}>
                              {client.name} holds {client.shares}{" "}
                              {client.shares === 1 ? "share" : "shares"} —
                              standing {client.standingWord}.
                            </span>
                          ))
                        : "No client of your desk holds this name."}
                    </div>
                  }
                />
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
                    term="Shares Outstanding"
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
                    onChange={(e) => {
                      setSharesInput(e.target.value);
                      onTourQuantitySet?.();
                    }}
                  />
                  <button
                    type="button"
                    className="pill-btn"
                    onClick={() => {
                      setSharesInput("10");
                      onTourQuantitySet?.();
                    }}
                  >
                    10
                  </button>
                  <button
                    type="button"
                    className="pill-btn"
                    onClick={() => {
                      setSharesInput("50");
                      onTourQuantitySet?.();
                    }}
                  >
                    50
                  </button>
                  <button
                    type="button"
                    className="pill-btn"
                    onClick={() => {
                      setSharesInput(
                        String(
                          side === "buy"
                            ? Math.max(1, maxAffordable)
                            : Math.max(1, heldShares)
                        )
                      );
                      onTourQuantitySet?.();
                    }}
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
                      term="Fractional Eighths"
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
                      term="Fixed Exchange Commission"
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

              {crossAvailable && (
                <div
                  role="group"
                  aria-label="The road this block travels"
                  style={{ margin: "0 0 10px", display: "flex", gap: 8 }}
                >
                  <button
                    type="button"
                    className={`pill-btn ${effectiveRoute === "floor" ? "active" : ""}`}
                    onClick={() => setRoute("floor")}
                  >
                    Work It On The Floor
                  </button>
                  <button
                    type="button"
                    className={`pill-btn ${effectiveRoute === "cross" ? "active" : ""}`}
                    onClick={() => setRoute("cross")}
                  >
                    Cross It Off The Floor
                  </button>
                </div>
              )}

              {preview.executionNote && (
                <p
                  style={{
                    margin: "0 0 10px",
                    fontSize: "0.84rem",
                    lineHeight: 1.45,
                    color: "#4b4a56",
                  }}
                >
                  {preview.executionNote}
                </p>
              )}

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

      {/* ==================== FAMILY 8 — THE HOUSE MACHINE (Standing Instructions) ==================== */}
      {algoHeld && (
        <section className="folio-panel" style={{ marginTop: 16 }}>
          <h4>The House Machine — Standing Instructions</h4>
          <p className="client-bio-para">
            A standing instruction is your own rule, worked by the
            machine week by week at the standing prices: gather a name
            toward a standing of shares, or deal a name down to one.
            The machine works one order a week on each name, and the
            week's notices carry its work. A name under an instruction
            is the machine's to work — a broker assigned to the firm
            book leaves it alone — and your own hand is never bound
            by it.
          </p>
          {selectedCompany && (
            <div style={{ marginBottom: 10 }}>
              {selectedInstruction ? (
                <p style={{ fontSize: "0.86rem", lineHeight: 1.5 }}>
                  On{" "}
                  {getCompanyNameOnDate(data, selectedId, today)} the
                  machine stands instructed to{" "}
                  {selectedInstruction.kind === "accumulate"
                    ? "gather toward"
                    : "deal down to"}{" "}
                  a standing of {selectedInstruction.targetShares} shares
                  (the firm holds {heldShares}).{" "}
                  <button
                    type="button"
                    className="pill-btn"
                    onClick={() =>
                      onCancelStandingInstruction?.(selectedInstruction.id)
                    }
                  >
                    Cancel The Instruction
                  </button>
                </p>
              ) : (
                <div
                  style={{
                    display: "flex",
                    gap: 8,
                    alignItems: "center",
                    flexWrap: "wrap",
                  }}
                >
                  <span style={{ fontSize: "0.86rem" }}>
                    On {getCompanyNameOnDate(data, selectedId, today)}:
                  </span>
                  <button
                    type="button"
                    className={`pill-btn ${instructionKind === "accumulate" ? "active" : ""}`}
                    onClick={() => setInstructionKind("accumulate")}
                  >
                    Gather Toward
                  </button>
                  <button
                    type="button"
                    className={`pill-btn ${instructionKind === "distribute" ? "active" : ""}`}
                    onClick={() => setInstructionKind("distribute")}
                  >
                    Deal Down To
                  </button>
                  <input
                    type="number"
                    min={0}
                    value={instructionTarget}
                    onChange={(e) => setInstructionTarget(e.target.value)}
                    aria-label="The standing of shares the machine works toward"
                    style={{ width: 90 }}
                  />
                  <span style={{ fontSize: "0.86rem" }}>shares</span>
                  <button
                    type="button"
                    className="pill-btn"
                    disabled={
                      !onSetStandingInstruction ||
                      (instructionKind === "accumulate" &&
                        parsedInstructionTarget <= 0)
                    }
                    onClick={() =>
                      onSetStandingInstruction?.(
                        selectedId,
                        instructionKind,
                        parsedInstructionTarget
                      )
                    }
                  >
                    Set The Instruction
                  </button>
                </div>
              )}
            </div>
          )}
          {standingInstructions.length > 0 && (
            <ul style={{ margin: 0, paddingLeft: 18, fontSize: "0.86rem", lineHeight: 1.55 }}>
              {standingInstructions.map((instruction) => (
                <li key={instruction.id}>
                  {getCompanyNameOnDate(data, instruction.companyID, today)}
                  {" — "}
                  {instruction.kind === "accumulate"
                    ? "gather toward"
                    : "deal down to"}{" "}
                  {instruction.targetShares} shares (the firm holds{" "}
                  {state.holdings[instruction.companyID]?.shares ?? 0}).{" "}
                  <button
                    type="button"
                    className="pill-btn"
                    onClick={() =>
                      onCancelStandingInstruction?.(instruction.id)
                    }
                  >
                    Cancel
                  </button>
                </li>
              ))}
            </ul>
          )}
        </section>
      )}

      {/* ==================== STEP 10 — THE OPTIONS DESK (Decisions 121–135) ==================== */}
      {deskOpen && (
        <section className="folio-panel" style={{ marginTop: 16 }}>
          <h4>The Options Desk — Listed Calls</h4>
          <p className="client-bio-para">{optionsDeskHelp(today)}</p>
          {selectedCompany && !selectedCarried && (
            <div className="notice-box">
              No listed contracts stand on{" "}
              {getCompanyNameOnDate(data, selectedId, today)} on this
              morning: the Exchange lists calls on its record names only,
              and only where the name stands in the market of the day.
            </div>
          )}
          {selectedCompany && selectedCarried && optExpiry && (
            <>
              <div
                style={{
                  display: "flex",
                  gap: 8,
                  flexWrap: "wrap",
                  marginBottom: 8,
                }}
              >
                <label className="field-label">
                  Expiry
                  <select
                    className="text-input"
                    value={`${optExpiry.year}-${optExpiry.month}`}
                    onChange={(e) => setOptExpiryKey(e.target.value)}
                  >
                    {optExpiries.map((e) => (
                      <option
                        key={`${e.year}-${e.month}`}
                        value={`${e.year}-${e.month}`}
                      >
                        {formatDateMedium(
                          `${e.year}-${String(e.month).padStart(2, "0")}-01`
                        )}
                      </option>
                    ))}
                  </select>
                </label>
                <label className="field-label">
                  Strike (Per Share)
                  <select
                    className="text-input"
                    value={String(optStrikeCents)}
                    onChange={(e) => setOptStrike(e.target.value)}
                  >
                    {optLadder.map((s) => (
                      <option key={s} value={String(s)}>
                        {formatMoney(s)}
                      </option>
                    ))}
                  </select>
                </label>
                <label className="field-label">
                  Contracts (100 Shares Each)
                  <input
                    type="number"
                    min={1}
                    step={1}
                    className="text-input"
                    value={optContracts}
                    onChange={(e) => setOptContracts(e.target.value)}
                  />
                </label>
              </div>
              <p className="client-bio-para">
                The modeled premium stands at{" "}
                {formatMoney(optPremiumPerShare)} a share —{" "}
                {formatMoney(optPremiumPerShare * 100 * optContractsParsed)}{" "}
                for {optContractsParsed}{" "}
                {optContractsParsed === 1 ? "contract" : "contracts"}, paid in
                full at the purchase, with the standing commission.
              </p>
              <div style={{ display: "flex", gap: 8 }}>
                <button
                  type="button"
                  className="btn-brass"
                  disabled={optContractsParsed <= 0}
                  onClick={() =>
                    onInstrumentCall((d, s) =>
                      buyOptionCall(d, s, {
                        companyID: selectedId,
                        strikeCents: optStrikeCents,
                        expiryYear: optExpiry.year,
                        expiryMonth: optExpiry.month,
                        contracts: optContractsParsed,
                      })
                    )
                  }
                >
                  Buy Calls
                </button>
                <button
                  type="button"
                  className="pill-btn"
                  disabled={optContractsParsed <= 0}
                  onClick={() =>
                    onInstrumentCall((d, s) =>
                      writeOptionCall(d, s, {
                        companyID: selectedId,
                        strikeCents: optStrikeCents,
                        expiryYear: optExpiry.year,
                        expiryMonth: optExpiry.month,
                        contracts: optContractsParsed,
                      })
                    )
                  }
                >
                  Write Calls
                </button>
              </div>
            </>
          )}
          {book.options.length > 0 && (
            <table className="ledger-table" style={{ marginTop: 12 }}>
              <thead>
                <tr>
                  <th>Standing Contracts</th>
                  <th className="num">Contracts</th>
                  <th className="num">Premium</th>
                  <th>Standing</th>
                </tr>
              </thead>
              <tbody>
                {book.options.map((p, idx) => (
                  <tr key={`${p.companyID}-${p.side}-${p.strikeCents}-${p.expiryYear}-${p.expiryMonth}-${idx}`}>
                    <td>
                      {p.side === "long" || p.side === "longPut"
                        ? "Held"
                        : "Written"}{" "}
                      {p.side === "longPut" || p.side === "shortPut"
                        ? "put"
                        : "call"}{" "}
                      on {getCompanyNameOnDate(data, p.companyID, today)} at{" "}
                      {formatMoney(p.strikeCents)}, expiring{" "}
                      {formatDateMedium(
                        `${p.expiryYear}-${String(p.expiryMonth).padStart(2, "0")}-01`
                      )}
                      {p.covered ? " · covered" : ""}
                      {(p.marginHeldCents ?? 0) > 0
                        ? ` · margin held ${formatMoney(p.marginHeldCents ?? 0)}`
                        : ""}
                    </td>
                    <td className="num">{p.contracts}</td>
                    <td className="num">{formatMoney(p.premiumCents)}</td>
                    <td>
                      <div style={{ display: "flex", gap: 6, flexWrap: "wrap" }}>
                        <button
                          type="button"
                          className="pill-btn"
                          onClick={() =>
                            onInstrumentCall((d, s) =>
                              closeOptionPosition(d, s, idx)
                            )
                          }
                        >
                          Close
                        </button>
                        {(p.side === "long" || p.side === "longPut") && (
                          <>
                            <button
                              type="button"
                              className="pill-btn"
                              onClick={() =>
                                onInstrumentCall((d, s) =>
                                  exerciseOptionPosition(d, s, idx)
                                )
                              }
                            >
                              Exercise
                            </button>
                            <button
                              type="button"
                              className="pill-btn"
                              onClick={() =>
                                onInstrumentCall((_d, s) =>
                                  setOptionExerciseByExceptionOff(
                                    s,
                                    idx,
                                    !p.exerciseByExceptionOff
                                  )
                                )
                              }
                            >
                              {p.exerciseByExceptionOff
                                ? "Clear Contrary Instruction"
                                : "Stand Contrary Instruction"}
                            </button>
                          </>
                        )}
                      </div>
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          )}
        </section>
      )}

      {/* ==================== STEP 10 — THE INDEX DESK AND THE FUNDS (Decisions 144, 145, 155, 167) ==================== */}
      {(idxDeskOpen || standingFunds.length > 0) && (
        <section className="folio-panel" style={{ marginTop: 16 }}>
          <h4>The Index Desk And The Exchange-Traded Funds</h4>
          {idxDeskOpen && (
            <p className="client-bio-para">
              {indexDeskStandingLine(data, today)}
            </p>
          )}
          {idxDeskOpen && idxSpec && idxLevel !== null && idxExpiry && (
            <>
              <div
                style={{
                  display: "flex",
                  gap: 8,
                  flexWrap: "wrap",
                  marginBottom: 8,
                }}
              >
                <label className="field-label">
                  Contract
                  <select
                    className="text-input"
                    value={idxSymbol}
                    onChange={(e) => setIdxSymbol(e.target.value)}
                  >
                    <option value="OEX">OEX — Options on the S&amp;P 100</option>
                    <option value="SPX">SPX — Options on the S&amp;P 500</option>
                  </select>
                </label>
                <label className="field-label">
                  Side
                  <select
                    className="text-input"
                    value={idxIsPut ? "put" : "call"}
                    onChange={(e) => setIdxIsPut(e.target.value === "put")}
                  >
                    <option value="call">Call</option>
                    <option value="put">Put</option>
                  </select>
                </label>
                <label className="field-label">
                  Strike (Points)
                  <select
                    className="text-input"
                    value={String(idxStrikeHundredths)}
                    onChange={(e) => setIdxStrike(e.target.value)}
                  >
                    {idxLadder.map((s) => (
                      <option key={s} value={String(s)}>
                        {s / 100}
                      </option>
                    ))}
                  </select>
                </label>
                <label className="field-label">
                  Expiry
                  <select
                    className="text-input"
                    value={`${idxExpiry.year}-${idxExpiry.month}`}
                    onChange={(e) => setIdxExpiryKey(e.target.value)}
                  >
                    {idxExpiries.map((e) => (
                      <option
                        key={`${e.year}-${e.month}`}
                        value={`${e.year}-${e.month}`}
                      >
                        {formatDateMedium(
                          `${e.year}-${String(e.month).padStart(2, "0")}-01`
                        )}
                      </option>
                    ))}
                  </select>
                </label>
                <label className="field-label">
                  Contracts
                  <input
                    type="number"
                    min={1}
                    step={1}
                    className="text-input"
                    value={idxContracts}
                    onChange={(e) => setIdxContracts(e.target.value)}
                  />
                </label>
              </div>
              <p className="client-bio-para">
                The measure stands at {(idxLevel / 100).toFixed(2)} this
                week, and the modeled premium stands at{" "}
                {formatMoney(idxPremiumPerContract)} a contract, cash-settled
                at the measure times the $100 multiplier.
              </p>
              <div style={{ display: "flex", gap: 8 }}>
                <button
                  type="button"
                  className="btn-brass"
                  disabled={idxContractsParsed <= 0}
                  onClick={() =>
                    onInstrumentCall((d, s) =>
                      buyIndexOption(d, s, {
                        symbol: idxSymbol,
                        isPut: idxIsPut,
                        strikeHundredths: idxStrikeHundredths,
                        expiryYear: idxExpiry.year,
                        expiryMonth: idxExpiry.month,
                        contracts: idxContractsParsed,
                      })
                    )
                  }
                >
                  Buy Index Contracts
                </button>
                <button
                  type="button"
                  className="pill-btn"
                  disabled={idxContractsParsed <= 0}
                  onClick={() =>
                    onInstrumentCall((d, s) =>
                      writeIndexOption(d, s, {
                        symbol: idxSymbol,
                        isPut: idxIsPut,
                        strikeHundredths: idxStrikeHundredths,
                        expiryYear: idxExpiry.year,
                        expiryMonth: idxExpiry.month,
                        contracts: idxContractsParsed,
                      })
                    )
                  }
                >
                  Write Index Contracts
                </button>
              </div>
            </>
          )}
          {book.indexOptions.length > 0 && (
            <table className="ledger-table" style={{ marginTop: 12 }}>
              <thead>
                <tr>
                  <th>Standing Index Contracts</th>
                  <th className="num">Contracts</th>
                  <th className="num">Premium</th>
                  <th>Standing</th>
                </tr>
              </thead>
              <tbody>
                {book.indexOptions.map((p, idx) => (
                  <tr key={`${p.contractSymbol}-${p.side}-${p.strikeHundredths}-${p.expiryYear}-${p.expiryMonth}-${idx}`}>
                    <td>
                      {p.side === "long" || p.side === "longPut"
                        ? "Held"
                        : "Written"}{" "}
                      {p.side === "longPut" || p.side === "shortPut"
                        ? "put"
                        : "call"}{" "}
                      on {p.contractSymbol} at {p.strikeHundredths / 100},
                      expiring{" "}
                      {formatDateMedium(
                        `${p.expiryYear}-${String(p.expiryMonth).padStart(2, "0")}-01`
                      )}
                      {(p.escrowCents ?? 0) > 0
                        ? ` · escrow held ${formatMoney(p.escrowCents ?? 0)}`
                        : ""}
                    </td>
                    <td className="num">{p.contracts}</td>
                    <td className="num">{formatMoney(p.premiumCents)}</td>
                    <td>
                      <div style={{ display: "flex", gap: 6, flexWrap: "wrap" }}>
                        <button
                          type="button"
                          className="pill-btn"
                          onClick={() =>
                            onInstrumentCall((d, s) =>
                              closeIndexOption(d, s, idx)
                            )
                          }
                        >
                          Close
                        </button>
                        {(p.side === "long" || p.side === "longPut") && (
                          <>
                            <button
                              type="button"
                              className="pill-btn"
                              onClick={() =>
                                onInstrumentCall((d, s) =>
                                  exerciseIndexOption(d, s, idx)
                                )
                              }
                            >
                              Exercise
                            </button>
                            <button
                              type="button"
                              className="pill-btn"
                              onClick={() =>
                                onInstrumentCall((_d, s) =>
                                  setIndexOptionExerciseByExceptionOff(
                                    s,
                                    idx,
                                    !p.exerciseByExceptionOff
                                  )
                                )
                              }
                            >
                              {p.exerciseByExceptionOff
                                ? "Clear Contrary Instruction"
                                : "Stand Contrary Instruction"}
                            </button>
                          </>
                        )}
                      </div>
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          )}

          {standingFunds.length > 0 && (
            <>
              <h4 style={{ marginTop: 14 }}>The Funds On The Desk</h4>
              <div
                style={{
                  display: "flex",
                  gap: 8,
                  flexWrap: "wrap",
                  marginBottom: 8,
                }}
              >
                <label className="field-label">
                  Fund
                  <select
                    className="text-input"
                    value={selectedFund?.id ?? ""}
                    onChange={(e) => setFundId(e.target.value)}
                  >
                    {standingFunds.map((r) => (
                      <option key={r.id} value={r.id}>
                        {r.symbol} — {r.name}
                      </option>
                    ))}
                  </select>
                </label>
                <label className="field-label">
                  Whole Shares
                  <input
                    type="number"
                    min={1}
                    step={1}
                    className="text-input"
                    value={fundShares}
                    onChange={(e) => setFundShares(e.target.value)}
                  />
                </label>
              </div>
              {selectedFund && (
                <p className="client-bio-para">
                  {etfStandingLine(data, selectedFund, today)}
                  {selectedFundPrice !== null
                    ? ` The computed standing is ${formatMoney(selectedFundPrice)} a share, and the firm holds ${book.etfHoldings[selectedFund.id]?.shares ?? 0} shares.`
                    : ` The firm holds ${book.etfHoldings[selectedFund.id]?.shares ?? 0} shares.`}
                </p>
              )}
              <div style={{ display: "flex", gap: 8 }}>
                <button
                  type="button"
                  className="btn-brass"
                  disabled={!selectedFund || fundSharesParsed <= 0}
                  onClick={() =>
                    selectedFund &&
                    onInstrumentCall((d, s) =>
                      buyEtfForFirm(d, s, selectedFund.id, fundSharesParsed)
                    )
                  }
                >
                  Buy For The Firm
                </button>
                <button
                  type="button"
                  className="pill-btn"
                  disabled={!selectedFund || fundSharesParsed <= 0}
                  onClick={() =>
                    selectedFund &&
                    onInstrumentCall((d, s) =>
                      sellEtfForFirm(d, s, selectedFund.id, fundSharesParsed)
                    )
                  }
                >
                  Sell From The Firm
                </button>
              </div>
            </>
          )}
        </section>
      )}
    </DeskFolioShell>
  );
};
