import React, { useState } from "react";
import {
  getAssistantBriefing,
  getHoldingsMarketValueCents,
  getNetWorthCents,
  isCrashPeriod,
  judgmentStands,
  isTransLuxAvailable,
} from "../../engine/marketEngine";
import {
  appearanceForCharacter,
  assistantProfileFor,
} from "../../engine/characters";
import { getAssistantReport } from "../../engine/assistantReport";
import { getReadingMachineReadings } from "../../engine/readingMachine";
import { waitingWorkFor } from "../../engine/waitingWork";
import {
  brokerIdOfPooled,
  brokerOverCapacity,
  brokerPayRuleOn,
  keyLoadForBroker,
  pooledCapacityOf,
  rosterOf,
} from "../../engine/staffing";
import { negotiatedRatesStanding } from "../../engine/commissions";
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
  onOpenCircle?: () => void;
  onOpenRivals?: () => void;
  onOpenCharacters?: () => void;
  onOpenConcept: (term: string) => void;
  onClose: () => void;
}

type HelpTopicId =
  | "priorities"
  | "trading"
  | "clients"
  | "catalog"
  | "conversation";

type ConversationTopicId =
  | "house"
  | "posture"
  | "answering"
  | "paper"
  | "how"
  | "circle"
  | "rivals";

export const AssistantDrawer: React.FC<AssistantDrawerProps> = ({
  data,
  state,
  hasOpenFolio,
  onOpenTrade,
  onOpenLedger,
  onOpenTray,
  onOpenCatalog,
  onOpenPaper,
  onOpenCircle,
  onOpenRivals,
  onOpenCharacters,
  onOpenConcept,
  onClose,
}) => {
  const [topic, setTopic] = useState<HelpTopicId>("priorities");
  const [askedTopic, setAskedTopic] = useState<ConversationTopicId>("house");
  // The assistant of the character book (Step 13 — Character
  // Life): her own name, and her title keyed at the standing year.
  const assistant = assistantProfileFor(state);
  const briefing = getAssistantBriefing(data, state);
  // The Assistant's Report (Capstone Build 1 — Gregory's
  // directive, Dec 29, 2026): her summary of the house and
  // her recommendations, standing at the head of Today's
  // Desk — the round still opens with the Morning Paper
  // (Decision 83 stands), and this is the first thing her
  // desk shows after it. The weekly form stands on every
  // morning; on a morning whose step crossed a month's
  // boundary, the fuller monthly form carries the closed
  // month's ledger. Its depth is the information technology
  // the firm holds, read off the remedy families' finished
  // surfaces; she prepares and recommends, and executes
  // nothing (Decision 97).
  const report = getAssistantReport(data, state);
  // The reading machine's first pass (Family 7 — the Reading
  // Machine): where a seat of the service stands, the machine's
  // readings over this morning's documents stand in the
  // briefing, dealt to the desks whose seats stand, each
  // reading named to the document it read. The machine
  // prepares a reading; the assistant presents it — the
  // dispatches and bulletins check against the Morning Paper,
  // and a filing's reading is the register's own note, word
  // for word — and executes nothing (Decision 97).
  const readingDesks = getReadingMachineReadings(data, state);
  const crashActive = isCrashPeriod(state.currentDate);
  const netWorth = getNetWorthCents(data, state);
  const transLuxReady = isTransLuxAvailable(state);
  // The tray reads the one waiting-work reader (Bug Sweep 2):
  // signed client orders, open venture circulars, standing
  // elections, and open new issues — the same count the office
  // badge carries, restated on her desk.
  const waitingWork = waitingWorkFor(state, data);
  const pendingTrayItems = waitingWork.total;
  // Her answer names the kinds that stand, each in its own
  // words — an election or a new issue is never folded into
  // another kind's name.
  const waitingKindLines: string[] = [];
  if (waitingWork.clientOrders > 0) {
    waitingKindLines.push(
      `${waitingWork.clientOrders} signed client ${waitingWork.clientOrders === 1 ? "order stands" : "orders stand"} waiting`
    );
  }
  if (waitingWork.ventureCirculars > 0) {
    waitingKindLines.push(
      `${waitingWork.ventureCirculars} venture ${waitingWork.ventureCirculars === 1 ? "circular stands" : "circulars stand"} open`
    );
  }
  if (waitingWork.elections > 0) {
    waitingKindLines.push(
      `${waitingWork.elections} venture ${waitingWork.elections === 1 ? "election stands" : "elections stand"} unanswered`
    );
  }
  if (waitingWork.newIssues > 0) {
    waitingKindLines.push(
      `${waitingWork.newIssues} new ${waitingWork.newIssues === 1 ? "issue stands" : "issues stand"} open`
    );
  }
  const waitingKindsLine =
    waitingKindLines.length > 1
      ? `${waitingKindLines.slice(0, -1).join(", ")}, and ${waitingKindLines[waitingKindLines.length - 1]}`
      : (waitingKindLines[0] ?? "");

  // The staff, in her state-of-the-house answer (Decision 34;
  // the reference build's own gain to that answer): the roster
  // from real state, and the strain stated in her own words
  // where it stands.
  const staffing = rosterOf(state);
  // The firm's standing weekly salary bill, read from the
  // roster and the pay rule in force, as the office rail reads
  // it (bug sweep, Dec 28, 2026).
  const weeklySalaryBillCents = staffing.brokers.reduce(
    (sum, broker) =>
      sum +
      (broker.agreedWeeklySalaryCents ??
        brokerPayRuleOn(state.currentDate).weeklySalaryCents),
    0
  );
  const staffSentence = `The staff stands at ${staffing.brokers.length}: ${staffing.brokers
    .map((broker) => {
      const load = keyLoadForBroker(state.clientBook, broker.id);
      const servesPooled =
        brokerIdOfPooled(state.clientBook.pooled) === broker.id;
      return `${broker.name} serves ${load} key ${load === 1 ? "client" : "clients"}${servesPooled ? " and the pooled book" : ""}`;
    })
    .join("; ")}.`;
  const strainedBrokers = staffing.brokers.filter((broker) =>
    brokerOverCapacity(state.clientBook, broker)
  );
  const strainSentence =
    strainedBrokers.length > 0
      ? ` ${strainedBrokers.map((broker) => `${broker.name}'s book`).join(" and ")} stand${strainedBrokers.length === 1 ? "s" : ""} over the key clients that broker serves well, and the service is strained.`
      : "";
  const pooledStrainSentence =
    state.clientBook.pooled.clientCount > pooledCapacityOf(staffing)
      ? " The pooled book stands over the staff's capacity, and clients drift away at the month's judgment."
      : "";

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
            appearance={
              state.characters
                ? appearanceForCharacter(
                    state.characters.assistant,
                    Number(state.currentDate.slice(0, 4)) || 1926
                  )
                : state.broker
            }
            mood={brokerMood}
            size={62}
            label={`${assistant.fullName}, ${assistant.roleTitle} of ${state.firmName}`}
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
        <button
          type="button"
          role="tab"
          aria-selected={topic === "conversation"}
          className={`tab-btn ${topic === "conversation" ? "active" : ""}`}
          onClick={() => setTopic("conversation")}
        >
          Conversation
        </button>
      </div>

      {topic === "priorities" && (
        <div className="assistant-topic-stack">
          <div className="morning-report-box">
            <strong>
              {report.kind === "monthly"
                ? "The Month’s Report"
                : "The Morning Report"}
            </strong>
            <p className="assistant-guidance-copy" style={{ marginTop: 6 }}>
              {report.kind === "monthly"
                ? "The monthly settlement has been struck, and her report this morning is the fuller one: the month just closed stands in it beside the week's standing. She prepares and recommends; the decisions remain yours."
                : "Her summary of the house as the week opens, and her recommendations. She prepares and recommends; the decisions remain yours."}
            </p>
            {report.summaryLines.map((line, idx) => (
              <p key={`summary-${idx}`}>{line}</p>
            ))}
            {report.monthLines.length > 0 && (
              <div className="morning-report-entry">
                <div className="morning-report-seat">
                  The Month Just Closed
                </div>
                {report.monthLines.map((line, idx) => (
                  <p key={`month-${idx}`}>{line}</p>
                ))}
              </div>
            )}
            {report.depthLines.map((line, idx) => (
              <div
                className="morning-report-entry"
                key={`depth-${line.seat}-${idx}`}
              >
                <div className="morning-report-seat">{line.seat}</div>
                <p>{line.text}</p>
              </div>
            ))}
            <div className="morning-report-entry">
              <div className="morning-report-seat">Her Recommendations</div>
              {report.recommendations.length > 0 ? (
                report.recommendations.map((rec) => (
                  <p key={rec.key}>{rec.text}</p>
                ))
              ) : (
                <p>
                  She has no recommendation to lay before you this morning.
                </p>
              )}
            </div>
          </div>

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
              <strong>
                {formatMoney(weeklySalaryBillCents)} / Saturday + Book Shares
              </strong>
            </div>
          </div>

          {readingDesks.length > 0 && (
            <div className="reading-machine-box">
              <strong>The Reading Machine&rsquo;s First Pass</strong>
              <p className="assistant-guidance-copy" style={{ marginTop: 6 }}>
                The machine has made its first pass over this morning&rsquo;s
                documents. Its readings stand here as the machine made them,
                each with the document it read named beside it. The
                morning&rsquo;s dispatches and the exchange&rsquo;s bulletins
                stand in the Morning Paper, where they can be checked; a
                filing&rsquo;s reading is the register&rsquo;s own note for
                it, carried word for word. The machine prepares a reading;
                the confirming hand remains yours.
              </p>
              {readingDesks.map((desk) => (
                <div key={desk.brokerId}>
                  <div className="reading-desk-label">
                    {desk.isHeadBroker
                      ? "At Your Desk"
                      : `At ${desk.brokerName}’s Desk`}
                  </div>
                  {desk.readings.map((reading, idx) => (
                    <article
                      key={`${reading.documentName}-${reading.date}-${idx}`}
                      className="reading-entry"
                    >
                      <div>
                        <strong>{reading.documentName}</strong> ·{" "}
                        {formatDateMedium(reading.date)}
                      </div>
                      <p>{reading.summary}</p>
                      <div className="reading-source">
                        {reading.source === "paper" &&
                          `Read in the Morning Paper of ${formatDateMedium(reading.date)}.`}
                        {reading.source === "bulletin" &&
                          `Read on the exchange’s bulletin of ${formatDateMedium(reading.date)}.`}
                        {reading.source === "register" &&
                          `Read on the company’s filing on the register, ${formatDateMedium(reading.date)}.`}
                      </div>
                    </article>
                  ))}
                </div>
              ))}
            </div>
          )}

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
            {onOpenCharacters ? (
              <button type="button" className="btn-ink" onClick={onOpenCharacters}>
                The People Of The House
                {state.characters?.pendingChangeover
                  ? " · A Changeover Stands"
                  : ""}
              </button>
            ) : null}
          </div>
        </div>
      )}

      {topic === "trading" && (
        <div className="assistant-topic-stack">
          <p className="assistant-guidance-copy">
            Click any issue on the Quotations Board or press <strong>1</strong>{" "}
            to open the Trading Floor. Every Saturday close is quoted in{" "}
            <ConceptLink
              term="Fractional Eighths"
              onOpenConcept={onOpenConcept}
            />{" "}
            and settles under the commission schedule in force on the
            morning —{" "}
            {negotiatedRatesStanding(state.currentDate) ? (
              "negotiated rates, in force since May 1, 1975"
            ) : (
              <>
                the{" "}
                <ConceptLink
                  term="Fixed Exchange Commission"
                  onOpenConcept={onOpenConcept}
                />{" "}
                schedule, fixed until May 1, 1975 and negotiated from
                that morning
              </>
            )}
            .
          </p>
          <p className="assistant-guidance-copy">
            Watch the Morning Paper for quarterly{" "}
            <ConceptLink term="Dividend" onOpenConcept={onOpenConcept} />{" "}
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
              term="Segregated Client Account"
              onOpenConcept={onOpenConcept}
            />{" "}
            strictly separate from house capital. Executing their signed
            orders earns house brokerage commissions without risking firm
            cash. Pick up the desk telephone to read the book.
          </p>
          <p className="assistant-guidance-copy">
            Private{" "}
            <ConceptLink term="Syndicate" onOpenConcept={onOpenConcept} />{" "}
            circulars stand on the Venture Desk inside the syndicate folder,
            each with its{" "}
            <ConceptLink
              term="Allotted Participation"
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
            The Supply Catalog tracks period office technology. From
            January 1, 1927, your firm can take the{" "}
            <ConceptLink term="Trans-Lux Daylight Ticker" onOpenConcept={onOpenConcept} />{" "}
            on a lease at $50.00 a month, projecting live amber quotations
            directly across the upper office wall.
          </p>
          <button type="button" className="btn-brass" onClick={onOpenCatalog}>
            Open The Supply Catalog
          </button>
        </div>
      )}

      {topic === "conversation" && (
        <div className="assistant-topic-stack">
          {/* The conversation (Step 13 — Character Life): the
              assistant is the firm's memory, and every figure she
              speaks is read from the firm's real state at the
              morning asked. She prepares and explains; she
              executes nothing (Decision 97). */}
          <div
            className="pill-group"
            role="group"
            aria-label="Ask the Assistant"
          >
            {(
              [
                ["house", "The State of the House"],
                ["posture", "The Firm's Posture"],
                ["answering", "Who Wants Answering"],
                ["paper", "The Morning Paper"],
                ["how", "How Things Work"],
                ["circle", "The Inner Circle"],
                ["rivals", "The Other Houses"],
              ] as Array<[ConversationTopicId, string]>
            ).map(([id, label]) => (
              <button
                key={id}
                type="button"
                className={`pill-btn ${askedTopic === id ? "active" : ""}`}
                aria-pressed={askedTopic === id}
                onClick={() => setAskedTopic(id)}
              >
                {label}
              </button>
            ))}
          </div>

          {askedTopic === "house" && (
            <p className="assistant-guidance-copy">
              The house stands on {formatDateMedium(state.currentDate)} with{" "}
              {formatMoney(state.cashCents)} in cash, holdings worth{" "}
              {formatMoney(
                getHoldingsMarketValueCents(
                  data,
                  state.holdings,
                  state.currentDate
                )
              )}
              , and a net worth of {formatMoney(netWorth)} against the{" "}
              {formatMoney(state.startingCashCents)} the firm opened with.{" "}
              {state.tradesSettled} trades stand settled in the book.{" "}
              {staffSentence}
              {strainSentence}
              {pooledStrainSentence}
            </p>
          )}
          {askedTopic === "posture" && (
            <p className="assistant-guidance-copy">
              The Client Book's pooled standing reads{" "}
              {state.clientBook.pooled.standing}, with{" "}
              {state.clientBook.pooled.clientCount} clients and{" "}
              {formatMoney(state.clientBook.pooled.combinedFundsCents)} of
              client funds held apart from house money, as the law of the
              house requires.
            </p>
          )}
          {askedTopic === "answering" && (
            <p className="assistant-guidance-copy">
              {pendingTrayItems === 0
                ? "Nothing wants answering this morning: no signed client order stands waiting, no venture circular stands open, no venture election stands unanswered, and no new issue stands open in the tray."
                : `${pendingTrayItems} ${pendingTrayItems === 1 ? "item wants" : "items want"} answering in the Message Tray: ${waitingKindsLine}. I have them ready; the answering itself is yours, at the desk they stand on.`}
            </p>
          )}
          {askedTopic === "paper" && (
            <p className="assistant-guidance-copy">
              {state.lastPaperReadDate === state.currentDate
                ? "You have read this morning's paper. Its headlines stand behind the day's prices, and the next edition comes with the next week."
                : "This morning's paper stands unread on the desk. Read it before you trade: every step of the week opens with the newspaper, and its headlines stand behind the day's prices."}
            </p>
          )}
          {askedTopic === "how" && (
            <p className="assistant-guidance-copy">
              Ask me at any desk and I will explain the step in front of
              you. The walkthrough stands ready in the office until it is
              taken or declined, and the Encyclopedia carries the lessons
              of the house in full, in every era.
            </p>
          )}
          {askedTopic === "circle" && (
            <>
              <p className="assistant-guidance-copy">
                {state.circle && state.circle.members.length > 0
                  ? `${state.circle.members.length} ${state.circle.members.length === 1 ? "member stands" : "members stand"} met in the Inner Circle this era. Counsel given there is worth following: a member's private word, followed, is remembered.`
                  : "No member of the Inner Circle stands met yet this era. Introductions come through the book's own doors, and counsel comes with standing."}
              </p>
              {onOpenCircle ? (
                <button type="button" className="btn-brass" onClick={onOpenCircle}>
                  Open The Inner Circle
                </button>
              ) : null}
            </>
          )}
          {askedTopic === "rivals" && (
            <>
              <p className="assistant-guidance-copy">
                {state.rivals && state.rivals.houses.length > 0
                  ? `${state.rivals.houses.length} rival ${state.rivals.houses.length === 1 ? "house stands" : "houses stand"} on the street. Their standings stand in the rivals book, and the business this firm turns away is named to them there.`
                  : "The street stands empty: no rival house was dealt at the founding. Business the firm turns away goes to another house, unnamed."}
              </p>
              {onOpenRivals ? (
                <button type="button" className="btn-brass" onClick={onOpenRivals}>
                  Open The Other Houses
                </button>
              ) : null}
            </>
          )}
        </div>
      )}
    </SideDrawerShell>
  );
};
