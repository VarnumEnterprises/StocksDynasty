import React from "react";
import {
  TICKER_BLACK_BOX_CONVERSION_DATE,
  TICKER_LEASE_BLACK_BOX_CENTS,
  TICKER_LEASE_GLASS_DOME_CENTS,
  getNetWorthCents,
  tickerLeaseRateCentsOn,
} from "../../engine/marketEngine";
import {
  TECH_TREE_FAMILIES,
  techNodeById,
  type TechNode,
} from "../../data/techTree";
import {
  bloombergTermEndIso,
  techHoldingStandingBehind,
  techNodeRateCentsOn,
  techNodeStanding,
} from "../../engine/techTree";
import {
  formatDateLong,
  formatDateMedium,
  formatMoney,
} from "../../engine/formatting";
import type { GameState, LoadedEraData, StepMode } from "../../engine/types";
import { ConceptLink } from "../overlays/ConceptLink";
import { DeskFolioShell } from "../overlays/DeskFolioShell";

interface TickerCatalogModalProps {
  data: LoadedEraData;
  state: GameState;
  drawerOpen: boolean;
  onTakeTechNode: (nodeId: string) => void;
  onReturnTechNode: (nodeId: string) => void;
  onOpenTicker: () => void;
  onAdvanceCalendar: () => void;
  onChangeStepMode: (mode: StepMode) => void;
  onOpenEncyclopedia: (term?: string) => void;
  onClose: () => void;
}

/**
 * The Supply Catalog (Step 6 — Technology Tree; Decisions 191
 * and 230): the Fixture Catalog page become the tree entire.
 * The register stands as data (src/data/techTree.ts) — 55
 * nodes in 13 families, drawn whole (Decision 229: silhouettes
 * retired), families in their standing order, and every node's
 * standing stated in words on its face (Decision 202): held,
 * takable, or waiting on its named condition — its date, its
 * prerequisite, the desk's form, the size measure, the room's
 * seats, or the cash. The ticker service heads the first
 * family at its own panel: it is every firm's standing service
 * from its founding, never a node to take.
 */
export const TickerCatalogModal: React.FC<TickerCatalogModalProps> = ({
  data,
  state,
  drawerOpen,
  onTakeTechNode,
  onReturnTechNode,
  onOpenTicker,
  onAdvanceCalendar,
  onChangeStepMode,
  onOpenEncyclopedia,
  onClose,
}) => {
  const netWorthCents = getNetWorthCents(data, state);
  const converted = state.currentDate >= TICKER_BLACK_BOX_CONVERSION_DATE;
  const leaseOwed = state.fixtures?.leaseOwedCents ?? 0;

  return (
    <DeskFolioShell
      title="The Supply Catalog"
      subtitle="Building 1 Office Equipment, Wire Fixtures, And Era Upgrade Tree"
      titleId="catalog-folio-title"
      state={state}
      drawerOpen={drawerOpen}
      onAdvanceCalendar={onAdvanceCalendar}
      onChangeStepMode={onChangeStepMode}
      onOpenEncyclopedia={onOpenEncyclopedia}
      onClose={onClose}
    >
      <div className="notice-box">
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
            <strong>Wall Street Office Equipment And Telegraph Supply House:</strong>{" "}
            Requisition new fixtures directly out of house cash as each machine
            reaches commercial release. The great machines of the office stand
            on monthly leases, settled with the house settlements after the
            payroll; what was bought outright is bought for good. A lease may
            be given back at a settlement, and a stepped chain unwinds from
            its end. To read Saturday's live quotation tape, use the brass
            glass-dome Stock Ticker beside your desk.
          </div>
          <button
            type="button"
            className="btn-ink"
            style={{ padding: "5px 11px", fontSize: "0.78rem" }}
            onClick={onOpenTicker}
          >
            Open Live Stock Ticker
          </button>
        </div>
      </div>

      {TECH_TREE_FAMILIES.map((family, familyIndex) => (
        <section key={family.name}>
          <h3 style={{ margin: "18px 0 10px", color: "#121758" }}>
            {family.name}
          </h3>
          {family.note && (
            <p style={{ margin: "0 0 10px" }}>{family.note}</p>
          )}
          <div className="catalog-node-grid">
            {familyIndex === 0 && (
              <article className="catalog-node-card active-node">
                <div className="catalog-node-kicker">
                  The Standing Service
                </div>
                <h4>The Ticker Service</h4>
                <p>
                  The glass-dome ticker on the desk, leased from the wire house
                  from the founding morning of the firm. It is a standing service
                  and not a fixture to take: every house holds it, and its rent
                  settles monthly with the house settlements.
                </p>
                <div className="slip-row">
                  <span>Lease, Glass-Dome Form</span>
                  <strong>{formatMoney(TICKER_LEASE_GLASS_DOME_CENTS)} A Month</strong>
                </div>
                <div className="slip-row">
                  <span>Lease From January 1, 1930 (Western Union Black Box)</span>
                  <strong>{formatMoney(TICKER_LEASE_BLACK_BOX_CENTS)} A Month</strong>
                </div>
                <div className="slip-row">
                  <span>Status</span>
                  <strong>
                    {converted
                      ? `Black Box Standing (${formatMoney(tickerLeaseRateCentsOn(state.currentDate))} A Month)`
                      : `Glass Dome Standing (${formatMoney(tickerLeaseRateCentsOn(state.currentDate))} A Month)`}
                  </strong>
                </div>
                {leaseOwed > 0 && (
                  <div className="slip-row">
                    <span>Rent Standing Owing On The Leases</span>
                    <strong>{formatMoney(leaseOwed)}</strong>
                  </div>
                )}
                <p>
                  The black box is a conversion of this service and not a second
                  machine to buy: on January 1, 1930 the box takes over, the lease
                  steps up by five dollars, and the lag retires with the box.
                </p>
              </article>
            )}
            {family.nodeIds.map((nodeId) => {
              const node = techNodeById(nodeId);
              if (!node) return null;
              return (
                <TechNodeCard
                  key={node.id}
                  node={node}
                  state={state}
                  netWorthCents={netWorthCents}
                  onTakeTechNode={onTakeTechNode}
                  onReturnTechNode={onReturnTechNode}
                  onOpenEncyclopedia={onOpenEncyclopedia}
                />
              );
            })}
          </div>
        </section>
      ))}
    </DeskFolioShell>
  );
};

interface TechNodeCardProps {
  node: TechNode;
  state: GameState;
  netWorthCents: number;
  onTakeTechNode: (nodeId: string) => void;
  onReturnTechNode: (nodeId: string) => void;
  onOpenEncyclopedia: (term?: string) => void;
}

/** The road of a keyed lease, stated on its face: each rate with the morning it governs from. */
function leaseRoadText(node: TechNode): string | null {
  if (!node.leaseRateSeries) return null;
  const points = [...node.leaseRateSeries];
  if (!points.some((point) => point.from === node.availableFrom)) {
    points.unshift({
      from: node.availableFrom,
      monthlyLeaseCents: node.monthlyLeaseCents,
    });
  }
  return points
    .map(
      (point) =>
        `${formatMoney(point.monthlyLeaseCents)} A Month From ${formatDateMedium(point.from)}`
    )
    .join("; ");
}

const TechNodeCard: React.FC<TechNodeCardProps> = ({
  node,
  state,
  netWorthCents,
  onTakeTechNode,
  onReturnTechNode,
  onOpenEncyclopedia,
}) => {
  const standing = techNodeStanding(state, node, netWorthCents);
  const holding = standing.holding;
  const standingNow =
    standing.kind === "held" ||
    standing.kind === "takable" ||
    standing.kind === "seatCapReached";
  const rateNow = techNodeRateCentsOn(node, state.currentDate);
  const road = leaseRoadText(node);
  const behind =
    holding && node.form === "lease"
      ? techHoldingStandingBehind(state.techTree, node.id)
      : null;
  const termStanding =
    holding !== null &&
    node.deskForm === "bloomberg" &&
    state.currentDate < bloombergTermEndIso(holding);

  return (
    <article
      className={`catalog-node-card ${standingNow ? "active-node" : "upcoming-node"}`}
    >
      <div className="catalog-node-kicker">
        {node.registerNode ? "In The Register · " : ""}
        {node.form === "lease" ? "Monthly Lease" : "Single Purchase"}
        {node.perSeat ? " · Taken A Seat At A Time" : ""}
      </div>
      <h4>
        {node.id === "trans-lux" ? (
          <ConceptLink
            term="Trans-Lux Daylight Ticker"
            onOpenConcept={onOpenEncyclopedia}
          >
            {node.name}
          </ConceptLink>
        ) : (
          node.name
        )}
      </h4>
      <p>{node.description}</p>
      {node.form === "purchase" ? (
        <div className="slip-row">
          <span>Catalog Price (Single Payment)</span>
          <strong>{formatMoney(node.priceCents)}</strong>
        </div>
      ) : (
        <>
          <div className="slip-row">
            <span>Lease</span>
            <strong>{formatMoney(rateNow)} A Month</strong>
          </div>
          {road && (
            <div className="slip-row">
              <span>The Road Of The Charge</span>
              <strong>{road}</strong>
            </div>
          )}
          <div className="slip-row">
            <span>Charged On The Day The Lease Is Taken</span>
            <strong>
              {node.activationCents > 0
                ? formatMoney(node.activationCents)
                : "Nothing"}
            </strong>
          </div>
        </>
      )}
      {node.availableUntil !== null && (
        <div className="slip-row">
          <span>Open To New Purchase Until</span>
          <strong>{formatDateLong(node.availableUntil)}</strong>
        </div>
      )}
      {node.netWorthGateCents > 0 && (
        <div className="slip-row">
          <span>The Size Measure</span>
          <strong>
            Net Worth Past {formatMoney(node.netWorthGateCents)} — The Firm
            Stands At {formatMoney(netWorthCents)}
          </strong>
        </div>
      )}
      <div className="slip-row">
        <span>Status</span>
        <strong>{standing.words}</strong>
      </div>
      <div style={{ marginTop: 12, display: "grid", gap: 8 }}>
        {standing.kind === "takable" && (
          <button
            type="button"
            className="btn-brass"
            onClick={() => onTakeTechNode(node.id)}
          >
            {holding
              ? `Take Another Seat (${formatMoney(node.monthlyLeaseCents)} A Month)`
              : node.form === "lease"
                ? node.perSeat
                  ? `Take A Seat (${formatMoney(rateNow)} A Month)`
                  : `Take On Lease (${formatMoney(rateNow)} A Month)`
                : `Buy (${formatMoney(node.priceCents)})`}
          </button>
        )}
        {standing.kind !== "takable" && !holding && (
          <button type="button" className="btn-brass" disabled>
            {standing.words}
          </button>
        )}
        {holding && node.form === "purchase" && (
          <button type="button" className="btn-ink" disabled>
            A Purchase Stands Permanent
          </button>
        )}
        {holding && node.form === "lease" && behind && (
          <button type="button" className="btn-ink" disabled>
            The {behind.name} Goes First
          </button>
        )}
        {holding && node.form === "lease" && !behind && termStanding && (
          <button type="button" className="btn-ink" disabled>
            Inside Its Two-Year Term Until{" "}
            {formatDateMedium(bloombergTermEndIso(holding))}
          </button>
        )}
        {holding && node.form === "lease" && !behind && !termStanding && (
          <button
            type="button"
            className="btn-ink"
            onClick={() => onReturnTechNode(node.id)}
          >
            {node.perSeat && holding.seats > 1
              ? "Let One Seat Go"
              : "Return And End The Lease"}
          </button>
        )}
      </div>
      {holding && node.form === "lease" && (
        <p>
          A lease may be given back at a settlement: the rent stops from the
          next month, the fixture leaves the room, and no month paid stands
          repaid.
        </p>
      )}
    </article>
  );
};
