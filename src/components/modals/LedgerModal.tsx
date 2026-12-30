import React, { useEffect, useState } from "react";
import {
  BANKRUPTCY_WAGE_PRIORITY_CAP_CENTS,
  CAPITAL_ALTERNATIVE_FLOOR_CENTS,
  CAPITAL_ALTERNATIVE_PERCENT_BEFORE_1982,
  CAPITAL_ALTERNATIVE_PERCENT_DATE,
  CAPITAL_ALTERNATIVE_PERCENT_FROM_1982,
  CAPITAL_CEILING_1943_PERCENT,
  CAPITAL_CEILING_1975_PERCENT,
  CAPITAL_CEILING_FIRST_YEAR_PERCENT,
  CAPITAL_FLOOR_1975_CENTS,
  CAPITAL_REKEY_DATE,
  getHoldingsMarketValueCents,
  getNetWorthCents,
  getPackPriceUnit,
  getPriceOnDate,
  getVentureRaisableCents,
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
import { liveEraBands } from "../../engine/eraClose";
import {
  bookkeepingCovered,
  bookkeepingOf,
  heldBookkeepingMachines,
  monthLabelOf,
  statementMachineHeld,
  statementMachineNameForEra,
} from "../../engine/bookkeeping";
import {
  circleInvestorById,
  circleRegardWord,
  circleWarmthHandedOn,
  rivalStandingWord,
} from "../../engine/socialBooks";
import {
  KEY_CLIENTS_PER_BROKER,
  POOLED_CLIENTS_PER_BROKER,
  SKILL_MAX_LEVEL,
  brokerActivityOf,
  brokerIdOfAccount,
  brokerIdOfPooled,
  brokerOverCapacity,
  brokerPayRuleOn,
  brokerSkillWord,
  brokerWorksFirmBook,
  keyCapacityOf,
  keyClientsServedWell,
  pooledCapacityOf,
  rosterOf,
  skillLevelOf,
  staffPoolStandsOn,
  staffingBoard,
} from "../../engine/staffing";
import { trainingCostCentsOn } from "../../engine/staffMarket";
import { deskLineFor } from "../../engine/deskScreens";
import type { GameState, LoadedEraData, StepMode } from "../../engine/types";
import { ConceptLink } from "../overlays/ConceptLink";
import { DeskFolioShell } from "../overlays/DeskFolioShell";
import { DeskLineBlock } from "../overlays/DeskLineBlock";

interface LedgerModalProps {
  data: LoadedEraData;
  state: GameState;
  drawerOpen: boolean;
  onTradeCompany: (companyID: string) => void;
  onAdvanceCalendar: () => void;
  onChangeStepMode: (mode: StepMode) => void;
  onOpenEncyclopedia: (term?: string) => void;
  onOpenEraReview: () => void;
  onCarryOn: () => void;
  onBeginAgain: () => void;
  /** The house's capital-standard election (Decision 109; Gregory's ruling, Dec 28, 2026): the Ledger's capital-rule seat writes it on the bankruptcy record, from the uniform rule's morning. */
  onElectCapitalStandard: (election: "basic" | "alternative") => void;
  onHireBroker: (candidateId: string) => void;
  /** The staff market's answers (Gregory's directive, Dec 29, 2026): meeting a broker's demand at the demanded wage, refusing it — the broker takes the other house's offer — and buying a grade of training, all seated in the Staffing tab where the demand stands. */
  onMeetBrokerDemand: (brokerId: string) => void;
  onRefuseBrokerDemand: (brokerId: string) => void;
  onTrainBroker: (brokerId: string) => void;
  onSeatKeyClient: (clientId: string, brokerId: string) => void;
  onSeatPooled: (brokerId: string) => void;
  /** The firm-book assignment (Decision 262): the player's one control over the brokers' own work, seated in the Staffing tab beside the seating of the books. */
  onSetBrokerFirmBookAssignment: (brokerId: string, assigned: boolean) => void;
  /** The posting of a bookkeeping correction (the Bookkeeping Machines remedy; Gregory's ruling, Dec 29, 2026): the assistant prepares the correction and flags it in the Summary; the posting is the house's own act, taken here. */
  onPostBookkeepingCorrection: () => void;
  onOpenCircle: () => void;
  onOpenRivals: () => void;
  onClose: () => void;
  /** The tour's hook (Step 13 — Character Life): the holdings view — Your Portfolio — stands open. */
  onTourPortfolioOpened?: () => void;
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
  onElectCapitalStandard,
  onHireBroker,
  onMeetBrokerDemand,
  onRefuseBrokerDemand,
  onTrainBroker,
  onSeatKeyClient,
  onSeatPooled,
  onSetBrokerFirmBookAssignment,
  onPostBookkeepingCorrection,
  onOpenCircle,
  onOpenRivals,
  onClose,
  onTourPortfolioOpened,
}) => {
  const [tab, setTab] = useState<
    "holdings" | "history" | "summary" | "staffing" | "social"
  >(state.eraComplete || judgmentStands(state) ? "summary" : "holdings");

  // The tour reads the portfolio's opening (Step 13): the
  // holdings view standing open is the walk's portfolio step.
  useEffect(() => {
    if (tab === "holdings") onTourPortfolioOpened?.();
  }, [tab, onTourPortfolioOpened]);
  const judgment = state.bankruptcy.pendingJudgment;

  // The capital rule's standing (Decision 109): the test stands
  // from the first morning of 1943, and the election seat from
  // the uniform rule's morning, September 1, 1975 (Gregory's
  // ruling, Dec 28, 2026 — the computation read the election
  // and no surface could set it). The election stands on the
  // bankruptcy record until the house changes it.
  const capitalTestStands = state.currentDate >= "1943-01-01";
  const capitalElectionStands = state.currentDate >= CAPITAL_REKEY_DATE;
  const capitalElection =
    state.bankruptcy.capitalStandardElection ?? "basic";
  const alternativePercent =
    state.currentDate >= CAPITAL_ALTERNATIVE_PERCENT_DATE
      ? CAPITAL_ALTERNATIVE_PERCENT_FROM_1982
      : CAPITAL_ALTERNATIVE_PERCENT_BEFORE_1982;

  // The books' standing (the Bookkeeping Machines remedy;
  // Gregory's ruling, Dec 29, 2026): whether the monthly
  // closings are figured by machine or by hand, the entry
  // standing posted in error where one stands, and the era's
  // statement machine's standing — all read off the
  // bookkeeping book.
  const bookkeeping = bookkeepingOf(state);
  const pendingMisposting = bookkeeping.pendingMisposting;
  const booksFiguredByMachine = bookkeepingCovered(state);
  const heldMachines = heldBookkeepingMachines(state);
  const statementMachineName = statementMachineNameForEra(
    state.eraBaseline.era
  );
  const statementMachineStands = statementMachineHeld(
    state,
    state.eraBaseline.era
  );

  // The staffing standing (Step 7 — Staffing and Broker Pay): the
  // roster, this month's board, and the seating of the books, all
  // read off the standing state.
  const staffing = rosterOf(state);
  const payRule = brokerPayRuleOn(state.currentDate);
  const board = staffingBoard(state, state.currentDate);
  const clientNameOf = (clientId: string) =>
    data.clientRoster.clients.find((c) => c.id === clientId)?.name ??
    clientId;
  const bookServedLine = (brokerId: string): string => {
    const parts: string[] = [];
    for (const account of state.clientBook.keyClients) {
      if (
        account.closedDate === null &&
        brokerIdOfAccount(account) === brokerId
      ) {
        parts.push(clientNameOf(account.id));
      }
    }
    if (brokerIdOfPooled(state.clientBook.pooled) === brokerId) {
      parts.push("the pooled book");
    }
    return parts.length > 0 ? parts.join(", ") : "No accounts seated yet";
  };
  const owingLine = (salaryOwed: number, shareOwed: number): string => {
    if (salaryOwed <= 0 && shareOwed <= 0) return "—";
    const parts: string[] = [];
    if (salaryOwed > 0) parts.push(`${formatMoney(salaryOwed)} salary`);
    if (shareOwed > 0) parts.push(`${formatMoney(shareOwed)} share`);
    return parts.join(" · ");
  };
  // The brokers' own work (Decision 262): the running record
  // each broker's hand has made — the orders settled by that
  // hand and the commissions they earned the firm — read off
  // the roster's activity records, in plain words.
  const brokerWorkLine = (brokerId: string): string => {
    const broker = staffing.brokers.find((b) => b.id === brokerId);
    if (!broker) return "";
    const record = brokerActivityOf(broker);
    if (record.ordersWorked <= 0) {
      return "No orders settled by the broker's own hand yet.";
    }
    const parts = [
      `${record.ordersWorked} ${record.ordersWorked === 1 ? "order" : "orders"} settled by the broker's own hand`,
    ];
    if (record.clientOrdersWorked > 0) {
      parts.push(
        `${record.clientOrdersWorked} on the client book, earning ${formatMoney(record.commissionEarnedCents)} in commissions for the firm`
      );
    }
    if (record.firmOrdersWorked > 0) {
      parts.push(`${record.firmOrdersWorked} on the firm book`);
    }
    if (record.lastWorkedDate) {
      parts.push(
        `last at work ${formatDateMedium(record.lastWorkedDate)}`
      );
    }
    return `${parts.join(" · ")}.`;
  };
  // The capacity standing (Decision 34; the figures Gregory
  // settled Dec 28, 2026): the books read against the staff
  // that serves them, and the strain stated in words where it
  // stands — the monthly judgment's own facts, read live.
  const openKeyCount = state.clientBook.keyClients.filter(
    (account) => account.closedDate === null
  ).length;
  const pooledOverCapacity =
    state.clientBook.pooled.clientCount > pooledCapacityOf(staffing);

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
        <button
          type="button"
          role="tab"
          aria-selected={tab === "staffing"}
          className={`tab-btn ${tab === "staffing" ? "active" : ""}`}
          onClick={() => setTab("staffing")}
        >
          Staffing ({staffing.brokers.length})
        </button>
        <button
          type="button"
          role="tab"
          aria-selected={tab === "social"}
          className={`tab-btn ${tab === "social" ? "active" : ""}`}
          onClick={() => setTab("social")}
        >
          Social Standing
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
                term="Segregated Client Account"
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
        <>
          {/* The first layer at the journal's head (Decision
              251's audit, Dec 28, 2026): the tab stood as a bare
              table in every state, and the audit seats the
              moment's sentence here. */}
          <p style={{ margin: "0 0 8px" }}>
            Every movement of the house&apos;s cash stands written here
            as it landed — trades, dividends, payroll, and the
            settlements — the newest first.
            {state.history.length > 140
              ? ` The journal carries ${state.history.length} entries in all; the newest 140 stand on this page.`
              : ""}
          </p>
          <table className="ledger-table">
          <thead>
            <tr>
              <th>Date</th>
              <th>Entry</th>
              <th className="num">Cash Impact</th>
            </tr>
          </thead>
          <tbody>
            {state.history.slice(0, 140).map((entry) => {
              // The entry standing posted in error (the
              // Bookkeeping Machines remedy) reads at its posted
              // figure while the error stands, flagged on its
              // face: the journal shows the book as the book was
              // kept, and the Summary carries the correction the
              // assistant prepared.
              const postedInError =
                pendingMisposting !== null &&
                pendingMisposting.entryId === entry.id;
              const shownDelta = postedInError
                ? pendingMisposting.postedCents
                : entry.cashDeltaCents;
              return (
                <tr key={entry.id}>
                  <td style={{ whiteSpace: "nowrap" }}>
                    {formatDateMedium(entry.date)}
                  </td>
                  <td>
                    {entry.summary}
                    {postedInError && (
                      <div>
                        <strong>Posted in error</strong> — the figure is{" "}
                        {formatMoney(pendingMisposting.trueCents)}; the
                        correction stands prepared in the Summary.
                      </div>
                    )}
                  </td>
                  <td
                    className={`num ${
                      shownDelta > 0
                        ? "val-up"
                        : shownDelta < 0
                          ? "val-down"
                          : ""
                    }`}
                  >
                    {shownDelta === 0
                      ? "—"
                      : formatSignedMoney(shownDelta)}
                  </td>
                </tr>
              );
            })}
          </tbody>
          </table>
        </>
      )}

      {tab === "staffing" && (
        <div>
          <div className="notice-box">
            House pay, under the rules in force today:{" "}
            {formatMoney(payRule.weeklySalaryCents)} a week in salary to
            each broker on the roster, and{" "}
            {payRule.shareNumerator === 1 && payRule.shareDenominator === 3
              ? "one third"
              : `${payRule.shareNumerator} of every ${payRule.shareDenominator}`}{" "}
            of the commissions on the broker's own book. The payroll
            settles every week, broker by broker: salary owing first,
            then the share.
          </div>

          <table className="ledger-table">
            <thead>
              <tr>
                <th>Broker</th>
                <th>Book Served</th>
                <th className="num">Commissions This Period</th>
                <th className="num">Standing Owing</th>
              </tr>
            </thead>
            <tbody>
              {staffing.brokers.map((broker) => (
                <tr key={broker.id}>
                  <td>
                    <strong>{broker.name}</strong>
                    {broker.isHeadBroker ? " · Head Broker" : " · Broker"}
                    {/* The staff market's record on the broker
                        (Gregory's directive, Dec 29, 2026): the
                        seasoning the broker stands at, the service
                        behind it, the agreed wage where a demand
                        was met, and the training the firm can buy —
                        the head broker stands outside the market,
                        and carries none of it. */}
                    {!broker.isHeadBroker && (
                      <div>
                        {brokerSkillWord(skillLevelOf(broker))} ·{" "}
                        {broker.serviceWeeks ?? 0}{" "}
                        {(broker.serviceWeeks ?? 0) === 1
                          ? "week"
                          : "weeks"}{" "}
                        at the desk
                        {broker.agreedWeeklySalaryCents != null
                          ? ` · engaged at ${formatMoney(broker.agreedWeeklySalaryCents)} a week`
                          : ""}
                      </div>
                    )}
                    {!broker.isHeadBroker &&
                      skillLevelOf(broker) < SKILL_MAX_LEVEL && (
                        <div style={{ marginTop: 6 }}>
                          <button
                            type="button"
                            className="pill-btn"
                            onClick={() => onTrainBroker(broker.id)}
                          >
                            Send for Training —{" "}
                            {formatMoney(
                              trainingCostCentsOn(
                                state.currentDate,
                                skillLevelOf(broker)
                              )
                            )}
                          </button>
                        </div>
                      )}
                  </td>
                  <td>
                    {bookServedLine(broker.id)}
                    {brokerOverCapacity(state.clientBook, broker)
                      ? ` The book stands over the ${keyClientsServedWell(broker)} key clients this broker serves well, and the service is strained.`
                      : ""}
                  </td>
                  <td className="num">
                    {formatMoney(broker.periodCommissionCents)}
                  </td>
                  <td className="num">
                    {owingLine(broker.salaryOwedCents, broker.shareOwedCents)}
                  </td>
                </tr>
              ))}
            </tbody>
          </table>

          {/* The demands standing (Gregory's directive, Dec 29,
              2026): another house's offer laid in front of the
              player, with the house's two answers. Meeting it
              engages the broker at the demanded wage under the
              standing payroll; refusing it — or leaving it
              unanswered at its deadline morning — sends the
              broker to the offering house, and the book is dealt
              between that house and the head broker's. */}
          {staffing.brokers.some((broker) => broker.standingDemand) && (
            <>
              <h4 style={{ margin: "18px 0 6px" }}>Demands at the Desk</h4>
              <table className="ledger-table">
                <tbody>
                  {staffing.brokers
                    .filter((broker) => broker.standingDemand)
                    .map((broker) => (
                      <tr key={broker.id}>
                        <td>
                          <strong>{broker.name}</strong>
                          <div>
                            An offer from {broker.standingDemand!.houseName}{" "}
                            at{" "}
                            {formatMoney(
                              broker.standingDemand!
                                .demandedWeeklySalaryCents
                            )}{" "}
                            a week, laid before the house on{" "}
                            {formatDateMedium(
                              broker.standingDemand!.presentedOn
                            )}
                            . Meet it and the broker stays at that wage;
                            refuse it, or let it stand unanswered at{" "}
                            {formatDateMedium(
                              broker.standingDemand!.deadlineDate
                            )}
                            , and the broker takes the offer and goes.
                          </div>
                        </td>
                        <td className="num">
                          <button
                            type="button"
                            className="pill-btn"
                            onClick={() => onMeetBrokerDemand(broker.id)}
                          >
                            Meet the Demand
                          </button>{" "}
                          <button
                            type="button"
                            className="pill-btn"
                            onClick={() => onRefuseBrokerDemand(broker.id)}
                          >
                            Refuse It
                          </button>
                        </td>
                      </tr>
                    ))}
                </tbody>
              </table>
            </>
          )}

          <h4 style={{ margin: "18px 0 6px" }}>The Brokers' Own Work</h4>
          <p style={{ margin: "0 0 6px" }}>
            Every hired broker works the client book seated with the
            broker at the week's step — the trades settled by that
            hand, at the house commission, with the broker's share
            read at the payroll as any commission's is. A broker
            assigned to the firm book works it beside the client
            book; the assignment is yours to give and to take back.
            Where a desk screen stands at a broker's desk — the
            screens seat the desks in the register's order, the
            head desk first — the desk's fuller line stands under
            his name: the book of the day and the client's standing
            of his book, and the wire itself where a Bloomberg
            terminal serves the desk.
          </p>
          <table className="ledger-table">
            <tbody>
              {staffing.brokers.map((broker) => (
                <tr key={broker.id}>
                  <td>
                    <strong>{broker.name}</strong>
                    <div>{brokerWorkLine(broker.id)}</div>
                    {/* The desk's own face in the roster's record
                        (Tech Remedy Family 1): where a screen
                        serves this broker's desk, its fuller
                        line stands here — the book of the day
                        and the client's standing of his book,
                        and the wire where a Bloomberg terminal
                        serves the desk. The head desk's face
                        stands on the trade folio itself. */}
                    {!broker.isHeadBroker &&
                      (() => {
                        const line = deskLineFor(data, state, broker.id);
                        return line ? (
                          <div style={{ marginTop: 8 }}>
                            <DeskLineBlock line={line} />
                          </div>
                        ) : null;
                      })()}
                  </td>
                  <td className="num">
                    {broker.isHeadBroker ? (
                      "The firm book stands in the head broker's own hand."
                    ) : brokerWorksFirmBook(broker) ? (
                      <button
                        type="button"
                        className="pill-btn"
                        onClick={() =>
                          onSetBrokerFirmBookAssignment(broker.id, false)
                        }
                      >
                        Stand Down from the Firm Book
                      </button>
                    ) : (
                      <button
                        type="button"
                        className="pill-btn"
                        onClick={() =>
                          onSetBrokerFirmBookAssignment(broker.id, true)
                        }
                      >
                        Assign to the Firm Book
                      </button>
                    )}
                  </td>
                </tr>
              ))}
            </tbody>
          </table>

          <h4 style={{ margin: "18px 0 6px" }}>Client Capacity</h4>
          <p style={{ margin: "0 0 6px" }}>
            One broker serves {KEY_CLIENTS_PER_BROKER} key clients well,
            and one more for every grade of seasoning the broker
            carries; {POOLED_CLIENTS_PER_BROKER} pooled clients stand
            to a broker. The staff serves {keyCapacityOf(staffing)} key
            clients and {pooledCapacityOf(staffing)} pooled:{" "}
            {openKeyCount} key{" "}
            {openKeyCount === 1 ? "client stands" : "clients stand"} open,
            and the pooled book counts{" "}
            {state.clientBook.pooled.clientCount}.
            {pooledOverCapacity
              ? " The pooled book stands larger than the staff can serve well, and clients drift away at the month's judgment."
              : ""}
          </p>

          <h4 style={{ margin: "18px 0 6px" }}>
            Looking For A Place — This Month's Board
          </h4>
          {board.length === 0 ? (
            <div className="notice-box">
              {staffPoolStandsOn(state.currentDate)
                ? "Every candidate in the pool stands placed — on this roster, or at another house. The pool is a market, and a name passed on may be gone when next looked for."
                : "The board stands empty in this era: the candidate pool belongs to the game's first era, and no pool of this era's own stands gathered."}
            </div>
          ) : (
            <table className="ledger-table">
              <tbody>
                {board.map((candidate) => (
                  <tr key={candidate.id}>
                    <td>
                      <strong>{candidate.name}</strong>
                      <div>{candidate.note}</div>
                    </td>
                    <td className="num">
                      <button
                        type="button"
                        className="pill-btn"
                        onClick={() => onHireBroker(candidate.id)}
                      >
                        Hire
                      </button>
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          )}

          {/* The street's takings, named on the face (Bug Sweep
              2, B-6): a candidate the player passed on may stand
              at a rival house, and the record of the taking —
              the name, the house, and the morning — stands here
              beside the board it was taken from. */}
          {(staffing.marketTaken ?? []).length > 0 && (
            <>
              <h4 style={{ margin: "18px 0 6px" }}>
                Taken By The Street
              </h4>
              <table className="ledger-table">
                <tbody>
                  {(staffing.marketTaken ?? []).map((taking) => (
                    <tr key={taking.candidateId}>
                      <td>
                        <strong>{taking.candidateName}</strong>
                        <div>
                          Taken by {taking.houseName} on{" "}
                          {formatDateMedium(taking.takenOn)}.
                        </div>
                      </td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </>
          )}

          <h4 style={{ margin: "18px 0 6px" }}>The Seating Of The Books</h4>
          <table className="ledger-table">
            <tbody>
              {state.clientBook.keyClients
                .filter((account) => account.closedDate === null)
                .map((account) => (
                  <tr key={account.id}>
                    <td>{clientNameOf(account.id)}</td>
                    <td className="num">
                      <select
                        aria-label={`Broker serving ${clientNameOf(account.id)}`}
                        value={brokerIdOfAccount(account)}
                        onChange={(e) =>
                          onSeatKeyClient(account.id, e.target.value)
                        }
                      >
                        {staffing.brokers.map((broker) => (
                          <option key={broker.id} value={broker.id}>
                            {broker.name}
                          </option>
                        ))}
                      </select>
                    </td>
                  </tr>
                ))}
              <tr>
                <td>The Pooled Book</td>
                <td className="num">
                  <select
                    aria-label="Broker serving the pooled book"
                    value={brokerIdOfPooled(state.clientBook.pooled)}
                    onChange={(e) => onSeatPooled(e.target.value)}
                  >
                    {staffing.brokers.map((broker) => (
                      <option key={broker.id} value={broker.id}>
                        {broker.name}
                      </option>
                    ))}
                  </select>
                </td>
              </tr>
            </tbody>
          </table>

          <p style={{ margin: "12px 0 0" }}>
            A broker leaves this roster only by the broker's own act:
            taking another house's offer, at a demand refused or left
            unanswered. No control here lets a broker go — the house
            rules no terms for that, and none stands until they are
            settled.
          </p>
        </div>
      )}

      {tab === "social" && (
        <div>
          {/* The Social Standing (Step 8 — Social Books; Decisions
              99/101): the firm's band in the era's own voice over its
              live figures, the circle's warmth with its members, and
              the street's standings — figures primary, the band a
              word beside them. */}
          {(() => {
            const bands = liveEraBands(data, state);
            const circle = state.circle;
            const warmth = circle ? circleWarmthHandedOn(circle) : null;
            const rivals = state.rivals;
            return (
              <>
                <div className="summary-grid" style={{ marginBottom: 16 }}>
                  <div className="summary-card">
                    <span>The Firm In This Era</span>
                    <strong>{bands.firm}</strong>
                    <small>
                      Net worth {formatMoney(netWorth)} against the era's
                      opening {formatMoney(state.eraBaseline.netWorthCents)}
                    </small>
                  </div>
                  <div className="summary-card">
                    <span>The Inner Circle</span>
                    <strong>
                      {warmth === null
                        ? bands.innerCircle
                        : `${bands.innerCircle} · Warmth ${warmth}`}
                    </strong>
                    <small>
                      {circle
                        ? `${circle.members.filter((m) => m.account.closedDate === null).length} standing members`
                        : "No circle book stands"}
                    </small>
                  </div>
                  <div className="summary-card">
                    <span>The Client Book</span>
                    <strong>
                      {bands.clientBook} · Standing{" "}
                      {state.clientBook.pooled.standing}
                    </strong>
                    <small>The pooled book's standing, as the book keeps it</small>
                  </div>
                  <div className="summary-card">
                    <span>The House</span>
                    <strong>
                      {bands.house} · {staffing.brokers.length}{" "}
                      {staffing.brokers.length === 1 ? "Broker" : "Brokers"}
                    </strong>
                    <small>The roster as it stands this morning</small>
                  </div>
                </div>

                <h3 className="folio-subhead">The Inner Circle</h3>
                {circle && circle.members.length > 0 ? (
                  <table className="ledger-table">
                    <thead>
                      <tr>
                        <th>Member</th>
                        <th className="num">Regard</th>
                        <th>Standing</th>
                        <th>Account</th>
                      </tr>
                    </thead>
                    <tbody>
                      {circle.members.map((member) => {
                        const investor = circleInvestorById(
                          data,
                          member.investorId
                        );
                        return (
                          <tr key={member.investorId}>
                            <td>
                              <strong>
                                {investor?.name ?? member.investorId}
                              </strong>
                            </td>
                            <td className="num">{member.account.standing}</td>
                            <td>
                              {member.account.closedDate !== null
                                ? `Departed ${formatDateMedium(member.account.closedDate)}`
                                : circleRegardWord(member.account.standing)}
                            </td>
                            <td>
                              {member.account.closedDate !== null
                                ? "Closed"
                                : formatMoney(
                                    member.account.cashCents +
                                      getHoldingsMarketValueCents(
                                        data,
                                        member.account.holdings,
                                        state.currentDate
                                      )
                                  )}
                            </td>
                          </tr>
                        );
                      })}
                    </tbody>
                  </table>
                ) : (
                  <div className="notice-box">
                    No member has been met yet. The circle's folio states
                    the roads to each meeting — a client's word, a member's
                    acquaintance, the firm's own standing, or a share of
                    the market a man is known for.
                  </div>
                )}
                <div style={{ marginTop: 10 }}>
                  <button
                    type="button"
                    className="pill-btn"
                    onClick={onOpenCircle}
                  >
                    Open The Inner Circle →
                  </button>
                </div>

                <h3 className="folio-subhead" style={{ marginTop: 18 }}>
                  The Other Houses
                </h3>
                {rivals && rivals.houses.length > 0 ? (
                  <>
                    <table className="ledger-table">
                      <thead>
                        <tr>
                          <th>House</th>
                          <th className="num">Repute</th>
                          <th>Standing</th>
                          <th className="num">Taken From The Firm</th>
                        </tr>
                      </thead>
                      <tbody>
                        {rivals.houses.map((house) => (
                          <tr key={house.id}>
                            <td>
                              <strong>{house.name}</strong>
                            </td>
                            <td className="num">{house.standing}</td>
                            <td>{rivalStandingWord(house.standing)}</td>
                            <td className="num">
                              {rivals.inheritances
                                .filter((e) => e.rivalId === house.id)
                                .reduce((sum, e) => sum + e.count, 0)}{" "}
                              accounts
                            </td>
                          </tr>
                        ))}
                      </tbody>
                    </table>
                    <div style={{ marginTop: 10 }}>
                      <button
                        type="button"
                        className="pill-btn"
                        onClick={onOpenRivals}
                      >
                        Open The Other Houses →
                      </button>
                    </div>
                  </>
                ) : (
                  <div className="notice-box">
                    {rivals?.seatedFromStandingConfig
                      ? "This save was written before the founding choice of a street stood in the game, and no street was ever called for in it."
                      : "None were called for at the founding, and the street stands empty. Business the firm turns away goes to another house, unnamed."}
                  </div>
                )}
              </>
            );
          })()}
        </div>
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
          {capitalTestStands && (
            <div className="notice-box">
              <strong>The Capital Rule.</strong>{" "}
              {!capitalElectionStands ? (
                <>
                  Since January 1, 1943 the house stands under Rule
                  X-15C3-1: at the annual computation each January, a
                  house whose aggregate indebtedness stands beyond{" "}
                  {CAPITAL_CEILING_1943_PERCENT.toLocaleString()} percent
                  of its net capital is judged on the computation,
                  without the payment test{"'"}s grace. The rule offers
                  the house no election: every house is read on the
                  rule{"'"}s own standard.
                </>
              ) : (
                <>
                  Since September 1, 1975 the house stands under the
                  uniform net capital rule, Rule 15c3-1: at the annual
                  computation each January, a house whose aggregate
                  indebtedness stands beyond{" "}
                  {CAPITAL_CEILING_1975_PERCENT.toLocaleString()} percent
                  of its net capital —{" "}
                  {CAPITAL_CEILING_FIRST_YEAR_PERCENT} percent in a
                  house{"'"}s first twelve months — or whose net capital
                  stands below {formatMoney(CAPITAL_FLOOR_1975_CENTS)},
                  is judged on the computation. The rule offers an
                  election: a house may stand under the alternative
                  standard instead, under which its net capital must not
                  stand below the greater of{" "}
                  {formatMoney(CAPITAL_ALTERNATIVE_FLOOR_CENTS)} or{" "}
                  {alternativePercent} percent of its aggregate debit
                  items — which stand at none while the firm carries
                  no margin book, so the standard stands at the{" "}
                  {formatMoney(CAPITAL_ALTERNATIVE_FLOOR_CENTS)} figure
                  itself. The house stands under{" "}
                  {capitalElection === "alternative"
                    ? "the alternative standard"
                    : "the rule's own standard"}
                  .
                  <div style={{ display: "flex", gap: 6, marginTop: 8 }}>
                    <button
                      type="button"
                      className="pill-btn"
                      disabled={capitalElection === "basic"}
                      onClick={() => onElectCapitalStandard("basic")}
                    >
                      Stand Under The Rule{"'"}s Own Standard
                    </button>
                    <button
                      type="button"
                      className="pill-btn"
                      disabled={capitalElection === "alternative"}
                      onClick={() => onElectCapitalStandard("alternative")}
                    >
                      Elect The Alternative Standard
                    </button>
                  </div>
                </>
              )}
            </div>
          )}
          {pendingMisposting ? (
            <div className="event-callout">
              <div className="event-callout-tag">The Books Do Not Foot</div>
              <h4>An Entry Stands Posted in Error</h4>
              <p style={{ margin: "0 0 8px" }}>
                In figuring the {monthLabelOf(pendingMisposting.monthKey)}{" "}
                closing by hand, the assistant found an entry posted in
                error: the entry of{" "}
                {formatDateMedium(pendingMisposting.entryDate)} —{" "}
                {pendingMisposting.entrySummary} — stands posted at{" "}
                {formatMoney(pendingMisposting.postedCents)}, where the
                figure is {formatMoney(pendingMisposting.trueCents)}. The
                cash settled on the true figure and stands as it stands;
                the correction below is the assistant&apos;s preparation,
                and the posting of it is the house&apos;s act.
              </p>
              <div style={{ display: "flex", gap: 6, marginTop: 8 }}>
                <button
                  type="button"
                  className="pill-btn"
                  onClick={() => onPostBookkeepingCorrection()}
                >
                  Post the Correction
                </button>
              </div>
            </div>
          ) : (
            <div className="notice-box">
              <strong>The Books.</strong>{" "}
              {booksFiguredByMachine ? (
                <>
                  The house&apos;s monthly closings are figured by
                  machine —{" "}
                  {heldMachines.map((machine) => machine.name).join(", ")}
                  {heldMachines.length === 1 ? " stands" : " stand"} in
                  the office — and the books foot as they stand.
                </>
              ) : (
                <>
                  The house&apos;s monthly closings are figured by hand.
                  A hand-figured closing can find an entry posted in
                  error; the assistant&apos;s figuring is the catch, and
                  any error she finds stands flagged here until the
                  house posts its correction.
                </>
              )}{" "}
              This era&apos;s figured annual statement is struck by the{" "}
              {statementMachineName}:{" "}
              {statementMachineStands
                ? "the machine stands in the office, and the statement will stand at the era's close where the books foot."
                : "no such machine stands in the office, and no figured statement will stand at the era's close."}
            </div>
          )}
          {judgment && (
            <div className="event-callout">
              <div className="event-callout-tag">Judgment of Bankruptcy</div>
              <h4>The Firm Cannot Meet Its Obligations</h4>
              <p style={{ margin: "0 0 8px" }}>
                Judgment fell on {formatDateMedium(judgment.judgedOn)}. The
                payroll stands owing at{" "}
                {formatMoney(
                  judgment.salaryOwedCents + judgment.shareOwedCents
                )}
                {judgment.shareOwedCents > 0
                  ? ` — ${formatMoney(judgment.salaryOwedCents)} of salary and ${formatMoney(judgment.shareOwedCents)} of commission share`
                  : ""}
                {judgment.leaseOwedCents > 0
                  ? ` and the rent on the fixture leases at ${formatMoney(judgment.leaseOwedCents)}`
                  : ""}
                , the cash stands at {formatMoney(judgment.cashCents)}, and
                everything the firm can raise — its own holdings at sacrifice
                prices and its ventures at their standing marks — comes to{" "}
                {formatMoney(
                  judgment.cashCents +
                    judgment.holdingsValueCents +
                    getVentureRaisableCents(state)
                )}
                .
                Client money stands behind the wall of this house and is no
                part of the settlement.
              </p>
              {judgment.capitalTest && (
                <p style={{ margin: "0 0 8px" }}>
                  This judgment stands on the capital test: at the firm's
                  annual computation, its aggregate indebtedness stood
                  beyond what the era's capital rule allows against its
                  net capital, and judgment fell on that computation,
                  without the payment test's grace.
                </p>
              )}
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
                    term="Dividend"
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
                    term="Fixed Exchange Commission"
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
                <td>Broker Pay Settled (Salary And Commission Share)</td>
                <td className="num val-down">
                  -{formatMoney(state.cumulativeSalariesPaidCents)}
                </td>
              </tr>
              <tr>
                <td>
                  <ConceptLink
                    term="Trans-Lux Daylight Ticker"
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
