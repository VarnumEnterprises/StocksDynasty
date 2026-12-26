import React, { useState } from "react";
import {
  ASSISTANTS,
  getAssistantBriefing,
  getNetWorthCents,
  isCrashPeriod,
  judgmentStands,
  isTransLuxAvailable,
} from "../../engine/marketEngine";
import { getPendingKeyClientOrdersCount } from "../../engine/clientBook";
import { getOpenVentureCirculars } from "../../engine/offeringsAndVentures";
import { formatDateMedium, formatMoney } from "../../engine/formatting";
import type { GameState, LoadedEraData } from "../../engine/types";
import { BrokerPortrait } from "../BrokerPortrait";
import { ConceptLink } from "./ConceptLink";
import { SideDrawerShell } from "./SideDrawerShell";

interface AssistantDrawerProps {
  data: LoadedEraData;
  state: GameState;
  hasOpenFolio: boolean;
  onOpenTrade: () => void;
  onOpenLedger: () => void;
  onOpenTray: () => void;
  onOpenCatalog: () => void;
  onOpenPaper: () => void;
  onOpenConcept: (conceptId: string) => void;
  onClose: () => void;
}

type HelpTopicId = "priorities" | "trading" | "clients" | "catalog";

export const AssistantDrawer: React.FC<AssistantDrawerProps> = ({
  data,
  state,
  hasOpenFolio,
  onOpenTrade,
  onOpenLedger,
  onOpenTray,
  onOpenCatalog,
  onOpenPaper,
  onOpenConcept,
  onClose,
}) => {
  const [topic, setTopic] = useState<HelpTopicId>("priorities");
  const assistant = ASSISTANTS[state.assistantId];
  const briefing = getAssistantBriefing(data, state);
  const crashActive = isCrashPeriod(state.currentDate);
  const netWorth = getNetWorthCents(data, state);
  const transLuxReady = isTransLuxAvailable(state);
  // The tray reads the real books alone (Step 2): signed key-client
  // orders standing in the Client Book, plus open venture circulars.
  const pendingTrayItems =
    getPendingKeyClientOrdersCount(state.clientBook) +
    getOpenVentureCirculars(
      data.ventureCatalog,
      state.ventureBook,
      state.currentDate
    ).length;

  const brokerMood: "calm" | "worried" | "triumph" =
    crashActive || judgmentStands(state)
      ? "worried"
      : state.eraComplete || netWorth > state.startingCashCents * 1.25
        ? "triumph"
        : "calm";

  return (
    <SideDrawerShell
      title={assistant.fullName}
      subtitle={`${assistant.roleTitle} · ${state.firmName}`}
      titleId="assistant-drawer-title"
      accent="brass"
      hasOpenFolio={hasOpenFolio}
      onClose={onClose}
    >
      <div className="assistant-drawer-profile">
        <div style={{ flexShrink: 0 }}>
          <BrokerPortrait
            appearance={state.broker}
            mood={brokerMood}
            size={62}
            label={`Managing Partner of ${state.firmName}`}
          />
        </div>
        <div style={{ minWidth: 0, flex: 1 }}>
          <div className="assistant-drawer-date">
            {formatDateMedium(state.currentDate)} · Week {state.dateIndex + 1} of{" "}
            {data.dates.length}
          </div>
          <p className="assistant-drawer-quote">“{briefing}”</p>
        </div>
      </div>

      <div className="tab-strip" role="tablist" aria-label="Assistant Desk Topics">
        <button
          type="button"
          role="tab"
          aria-selected={topic === "priorities"}
          className={`tab-btn ${topic === "priorities" ? "active" : ""}`}
          onClick={() => setTopic("priorities")}
        >
          Today's Desk
        </button>
        <button
          type="button"
          role="tab"
          aria-selected={topic === "trading"}
          className={`tab-btn ${topic === "trading" ? "active" : ""}`}
          onClick={() => setTopic("trading")}
        >
          Trading
        </button>
        <button
          type="button"
          role="tab"
          aria-selected={topic === "clients"}
          className={`tab-btn ${topic === "clients" ? "active" : ""}`}
          onClick={() => setTopic("clients")}
        >
          Clients
        </button>
        <button
          type="button"
          role="tab"
          aria-selected={topic === "catalog"}
          className={`tab-btn ${topic === "catalog" ? "active" : ""}`}
          onClick={() => setTopic("catalog")}
        >
          Fixtures
        </button>
      </div>

      {topic === "priorities" && (
        <div className="assistant-topic-stack">
          <div className="slip-box">
            <div className="slip-row">
              <span>House Cash On Hand</span>
              <strong>{formatMoney(state.cashCents)}</strong>
            </div>
            <div className="slip-row">
              <span>Firm Net Worth</span>
              <strong>{formatMoney(netWorth)}</strong>
            </div>
            <div className="slip-row">
              <span>Items Waiting In Message Tray</span>
              <strong>{pendingTrayItems}</strong>
            </div>
            <div className="slip-row">
              <span>Weekly Office Payroll</span>
              <strong>$10.00 / Saturday</strong>
            </div>
          </div>

          <div className="assistant-quick-actions">
            <button type="button" className="btn-brass" onClick={onOpenTrade}>
              Open Trading Floor (1)
            </button>
            <button type="button" className="btn-ink" onClick={onOpenLedger}>
              Open Firm Ledger (2)
            </button>
            <button type="button" className="btn-ink" onClick={onOpenTray}>
              Open Message Tray (8)
              {pendingTrayItems > 0 ? ` · ${pendingTrayItems}` : ""}
            </button>
            <button type="button" className="btn-ink" onClick={onOpenPaper}>
              Read Morning Paper (N)
            </button>
            <button type="button" className="btn-ink" onClick={onOpenCatalog}>
              The Supply Catalog (5)
              {transLuxReady ? " · New" : ""}
            </button>
          </div>
        </div>
      )}

      {topic === "trading" && (
        <div className="assistant-topic-stack">
          <p className="assistant-guidance-copy">
            Click any issue on the Quotations Board or press <strong>1</strong>{" "}
            to open the Trading Floor. Every Saturday close is quoted in{" "}
            <ConceptLink
              conceptId="fractional-eighths"
              onOpenConcept={onOpenConcept}
            />{" "}
            and settles under the 1924 to 1937{" "}
            <ConceptLink
              conceptId="fixed-commission"
              onOpenConcept={onOpenConcept}
            />{" "}
            schedule.
          </p>
          <p className="assistant-guidance-copy">
            Watch the Morning Paper for quarterly{" "}
            <ConceptLink conceptId="dividend" onOpenConcept={onOpenConcept} />{" "}
            announcements, railroad freight reports, and corporate actions such
            as stock dividends or delistings.
          </p>
          <button type="button" className="btn-brass" onClick={onOpenTrade}>
            Go To Trading Floor
          </button>
        </div>
      )}

      {topic === "clients" && (
        <div className="assistant-topic-stack">
          <p className="assistant-guidance-copy">
            Every key client in the Client Book keeps a{" "}
            <ConceptLink
              conceptId="segregated-client-account"
              onOpenConcept={onOpenConcept}
            />{" "}
            strictly separate from house capital. Executing their signed
            orders earns house brokerage commissions without risking firm
            cash. Pick up the desk telephone to read the book.
          </p>
          <p className="assistant-guidance-copy">
            Private{" "}
            <ConceptLink conceptId="syndicate" onOpenConcept={onOpenConcept} />{" "}
            circulars stand on the Venture Desk inside the syndicate folder,
            each with its{" "}
            <ConceptLink
              conceptId="allotted-participation"
              onOpenConcept={onOpenConcept}
            />{" "}
            and dated stages. The Message Tray only reports what stands
            open; the pledge or pass is given at the desk.
          </p>
          <button type="button" className="btn-brass" onClick={onOpenTray}>
            Inspect Message Tray
          </button>
        </div>
      )}

      {topic === "catalog" && (
        <div className="assistant-topic-stack">
          <p className="assistant-guidance-copy">
            The Supply Catalog tracks period office technology. Starting January
            8, 1927, your firm can install the{" "}
            <ConceptLink conceptId="trans-lux" onOpenConcept={onOpenConcept} />{" "}
            for $500 cash on delivery, projecting live amber quotations directly
            across the upper office wall.
          </p>
          <button type="button" className="btn-brass" onClick={onOpenCatalog}>
            Open The Supply Catalog
          </button>
        </div>
      )}
    </SideDrawerShell>
  );
};
