import {
  addMonthsToIso,
  dateObjectToIso,
  formatDateMedium,
  formatMoney,
  formatQuotationOnDate,
  wholeMonthsBetweenIso,
} from "./formatting";
import {
  houseCommissionOn,
  scheduledCommissionCents,
} from "./commissions";
import {
  DEFAULT_ERA1_CLIENT_ROSTER,
  applyConduct,
  executeKeyClientTrade,
  getPendingKeyClientOrdersCount,
  reconcileClientBookStep,
  seedClientBook,
} from "./clientBook";
import {
  convertPackOfferings,
  createEmptyNewIssuesBook,
  createEmptyVentureBook,
  decideOfferingAllotment,
  decideVentureCatalogCircular,
  decideVentureCatalogElection,
  getOfferingStandingOnDate,
  getOpenVentureCirculars,
  normalizeVentureCatalog,
  reconcileNewIssuesStep,
  reconcileVentureBookStep,
} from "./offeringsAndVentures";
import {
  RETIRED_OFFERING_TERMS,
  RETIRED_VENTURE_TERMS,
  reconstructRetiredRosterOffering,
} from "./legacyTerms";
import {
  HEAD_BROKER_ID,
  HEAD_BROKER_NAME,
  brokerPayRuleOn,
  createEmptyBrokerActivity,
  createStaffingState,
  firmSeedFor,
  payrollOwingTotals,
  reconcileStaffingCapacity,
  rosterOf,
  variationHash,
  settleWeeklyPayroll,
  wageClaimsFromRoster,
  wagePriorityClaimCents,
} from "./staffing";
import { reconcileBrokerAutonomy } from "./brokerAutonomy";
import { reconcileStaffMarket } from "./staffMarket";
import { reconcileSecurityGuard } from "./securityGuard";
import { reconcileOrderDisputes } from "./telephones";
import {
  createEmptyBackOfficeState,
  reconcileBacklogWeek,
  reconcileExaminationWeek,
  seatBackOfficeAtDoor,
} from "./backOffice";
import {
  createEmptyBookkeepingState,
  figuredStatementForClose,
  reconcileMonthlyBookkeeping,
} from "./bookkeeping";
import {
  blackberryAnsweredClientIds,
  unattendedOrderWeeks,
} from "./wireWebsite";
import {
  COLOCATION_NODE_ID,
  FAST_WEEK_BOARD_FALL_DENOMINATOR,
  FAST_WEEK_BOARD_FALL_NUMERATOR,
  executionTermsFor,
  executeAllocatedClientOrder,
  reconcileStandingInstructions,
  routingNodeHeld,
  type ExecutionTerms,
  type OrderRoute,
} from "./routingLine";
import {
  acceptCircleMeeting,
  circleInvestorById,
  circleWarmthHandedOn,
  createEmptyCircleBook,
  dealCircleCounsel,
  declineCircleMeeting,
  executeCircleMemberTrade,
  followCircleCounsel,
  inheritingHouse,
  introductionStanding,
  normalizeCircleRoster,
  normalizeRivalRoster,
  reconcileCircleStep,
  recordRivalInheritance,
  rivalRosterForEra,
  seatCircleMember,
  seatRivals,
  standingCounselOf,
  turnCircleBookToEra,
} from "./socialBooks";
import {
  createEmptyInstrumentsState,
  etfPriceCents,
  etfRecord,
  getFirmEtfHoldingsValueCents,
  indexContractSpec,
  indexPremiumCentsPerContract,
  instrumentsOf,
  optionPositionMarkCents,
  settleExpiredInstruments,
} from "./instruments";

// Step 10 — Instruments: the desks' workings stand in
// instruments.ts and are re-exported here, at the engine's one
// door, as the other books' workings are.
export * from "./instruments";
export * from "./characters";
// Family 9 — the Wire and the Website: the client-facing
// branch's workings stand in wireWebsite.ts, re-exported at
// the same door.
export * from "./wireWebsite";
import {
  ASSISTANT_SUCCESSIONS,
  CHARACTER_PRESETS,
  applyCharacterChangeover,
  assistantProfileFor,
  characterLifeOf,
  createCharacterLife,
  presetForCharacter,
} from "./characters";
import { techNodeById } from "../data/techTree";
import {
  createEmptyTechTreeState,
  legacyFixtureFields,
  returnTechNode,
  seatTechTreeFromLegacyFields,
  takeTechNode,
  techHoldingFor,
  techLeaseChargeCents,
  techLeaseLine,
  techNodeStanding,
} from "./techTree";
import {
  broadcastMomentForEvent,
  broadcastNoticeText,
  faxMachineHeld,
  wireArrivalNotices,
} from "./roomFixtures";
import type {
  AssistantId,
  BankruptcyJudgment,
  BankruptcyState,
  BenchmarkStanding,
  BrokerAppearance,
  CharacterCustomization,
  CompanyCorporateActions,
  CompanyDescriptionEntry,
  CompanyDescriptionsFile,
  CompanyRecord,
  CorporateActionEntry,
  CounselAsk,
  DataSetId,
  EraBaseline,
  EraClientRosterFile,
  EraClientRosterRecord,
  EraCloseRecord,
  EraSegment,
  FixtureState,
  GameState,
  HoldingPosition,
  LedgerEntry,
  LoadedEraData,
  MarketEventRecord,
  MarketMood,
  MarketPack,
  NewsDeck,
  NewsItem,
  OfferingRecord,
  PricePoint,
  PriceUnit,
  StartingTier,
  StepMode,
  StepResult,
  TechHolding,
  TechTreeState,
  TradePreview,
  WageClaim,
  WeekNotice,
} from "./types";
import {
  mergeEncyclopediaBook,
  parseEncyclopediaEntries,
  type EncyclopediaEntryRecord,
} from "./encyclopedia";

export const WEEKLY_BROKER_SALARY_CENTS = 1000; // $10.00 per week

/* ==================== BANKRUPTCY ROAD (Decisions 8, 98–106, 253–255) ==================== */

/**
 * The share of a holding's standing price that its sale at a bankruptcy
 * realizes (Decision 104): nine tenths — the era's sacrifice prices, the
 * forced sale's own discount. The judgment reads the firm's holdings at
 * this realization and the Carry On sale takes it, through the one
 * computation below, so the two agree to the cent.
 */
export const BANKRUPTCY_SACRIFICE_NUMERATOR = 9;
export const BANKRUPTCY_SACRIFICE_DENOMINATOR = 10;

/** What one figure raises at a bankruptcy sale, in cents: nine tenths of its standing value, settled round-half-up to the cent (Decision 104). */
export function bankruptcySacrificeCents(standingCents: number): number {
  return Math.floor(
    (standingCents * BANKRUPTCY_SACRIFICE_NUMERATOR +
      BANKRUPTCY_SACRIFICE_DENOMINATOR / 2) /
      BANKRUPTCY_SACRIFICE_DENOMINATOR
  );
}

/**
 * The wage priority's cap for one broker, in cents, keyed by the
 * judgment's date at this one choice point (Decision 105): Era 1's
 * figure is the era statute's own — six hundred dollars for wages
 * earned within three months, under Section 64(b) of the Bankruptcy
 * Act. Later eras key their own figures at this same point as their
 * statutes are researched (1938, 1979, and after, per the brief).
 */
export const BANKRUPTCY_WAGE_PRIORITY_CAP_CENTS = 60000; // $600.00 per broker, Era 1

/**
 * The wage priority's standing window, in weekly paydays (Decision 105):
 * the era's statute counts the wages of the three months before the
 * failure, and the game's payroll runs on weekly paydays — thirteen of
 * them make the window.
 */
export const BANKRUPTCY_PRIORITY_WINDOW_WEEKS = 13;

/**
 * The wage priority's cap for one broker, in cents, keyed by the
 * judgment's date at this one choice point (Decision 105, with the
 * era rulings that key its later figures: Decisions 129, 142, 152,
 * 163, and 178, read from the reference build's bankruptcy record,
 * which transcribed each figure from its statute or its Judicial
 * Conference notice). Six hundred dollars stands through September
 * 30, 1979 — the Chandler Act of 1938 renumbered the section and
 * widened the covered class without moving the figure — then the
 * Code's figures key on their mornings: $2,000 from October 1,
 * 1979; $4,000 from October 22, 1994; and the triennial Section
 * 104(b) adjustments from April 1, 1998 onward, each read from
 * its notice and not computed. BANKRUPTCY_WAGE_PRIORITY_CAP_CENTS
 * above stands as the Era 1 figure of this same table.
 */
export function wagePriorityCapCentsOn(isoDate: string): number {
  if (isoDate >= "2025-04-01") return 1715000; // $17,150
  if (isoDate >= "2022-04-01") return 1515000; // $15,150
  if (isoDate >= "2019-04-01") return 1365000; // $13,650
  if (isoDate >= "2016-04-01") return 1285000; // $12,850
  if (isoDate >= "2013-04-01") return 1247500; // $12,475
  if (isoDate >= "2010-04-01") return 1172500; // $11,725
  if (isoDate >= "2007-04-01") return 1095000; // $10,950
  if (isoDate >= "2005-04-20") return 1000000; // $10,000
  if (isoDate >= "2004-04-01") return 492500; // $4,925
  if (isoDate >= "2001-04-01") return 465000; // $4,650
  if (isoDate >= "1998-04-01") return 430000; // $4,300
  if (isoDate >= "1994-10-22") return 400000; // $4,000
  if (isoDate >= "1979-10-01") return 200000; // $2,000
  return BANKRUPTCY_WAGE_PRIORITY_CAP_CENTS; // $600.00
}

/**
 * The wage priority's window in weekly paydays, keyed by the
 * judgment's date at the same choice point: thirteen paydays
 * under the Act's three months and the Code's ninety days alike,
 * twenty-six under the one hundred eighty days from April 20,
 * 2005 (Decision 152).
 */
export function wagePriorityWindowWeeksOn(isoDate: string): number {
  return isoDate >= "2005-04-20" ? 26 : BANKRUPTCY_PRIORITY_WINDOW_WEEKS;
}

/** The wage priority's window in the statute's own words, keyed by the judgment's date (Decisions 105, 129, 152). */
export function wagePriorityWindowWordsOn(isoDate: string): string {
  if (isoDate >= "2005-04-20") return "the last one hundred eighty days";
  if (isoDate >= "1979-10-01") return "the last ninety days";
  return "the last three months";
}

/**
 * The wage priority's citation as a judgment's morning reads it
 * (Decisions 110, 129, and 152): Section 64(b) before the
 * Chandler Act, Section 64(a)(2) from September 22, 1938,
 * Section 507(a)(3) from October 1, 1979, and Section 507(a)(4)
 * from October 17, 2005 — the 2005 cap and period keyed six
 * months earlier, on April 20, on the split keying the record
 * states.
 */
export function wagePriorityCitationOn(isoDate: string): string {
  if (isoDate >= "2005-10-17") return "Section 507(a)(4)";
  if (isoDate >= "1979-10-01") return "Section 507(a)(3)";
  if (isoDate >= "1938-09-22") return "Section 64(a)(2)";
  return "Section 64(b)";
}

/**
 * The standing no client stands above after a firm carries on
 * (Decisions 101 and 105's sitting): the Shaky band's ceiling, read
 * from Mockup 18's "standing with clients and with the street is lost."
 * Every open key client's standing is cut to this figure where it stood
 * higher, and the pooled book's with it.
 */
export const BANKRUPTCY_STANDING_CEILING = 20;

/** A fresh bankruptcy record for a newly founded firm: nothing owing, no watch, no judgment, no failures carried. */
export function createEmptyBankruptcyState(): BankruptcyState {
  return {
    payrollOwedCents: 0,
    shareOwedCents: 0,
    owingWatchSince: null,
    owingWatchSettledThrough: null,
    pendingJudgment: null,
    closed: false,
    events: [],
    judgmentsTaken: 0,
  };
}

/**
 * Whether the choice of roads stands in front of the firm: a judgment
 * awaits the player's choice, or a judgment has closed the firm
 * (Decision 255). While either stands, no step is taken and no order
 * is placed — the choice is the only way forward.
 */
export function judgmentStands(state: GameState): boolean {
  return state.bankruptcy.pendingJudgment !== null || state.bankruptcy.closed;
}

/** Everything the firm's own holdings raise at a bankruptcy sale, in cents: every position at its sacrifice realization (Decision 104). A holding with no price on the morning raises nothing. */
export function getHoldingsSacrificeValueCents(
  data: LoadedEraData,
  holdings: Record<string, HoldingPosition>,
  date: string
): number {
  let total = 0;
  for (const [companyID, pos] of Object.entries(holdings)) {
    if (pos.shares <= 0) continue;
    const quote = getPriceQuoteOnDate(data, companyID, date);
    if (quote === null) continue;
    total += bankruptcySacrificeCents(
      settleWholeTransactionCents(quote.count, pos.shares, quote.unit)
    );
  }
  return total;
}

/**
 * Everything the firm's venture book raises at a Carry On settlement,
 * in cents: every closed, unsettled venture holding at its full
 * standing mark — the one reading of the venture book's raisable
 * worth, shared by the closing test, the judgment's stated figure,
 * and the Carry On settlement itself, so the three can never
 * disagree about what the firm can raise.
 */
export function getVentureRaisableCents(state: GameState): number {
  let total = 0;
  for (const holding of state.ventureBook?.holdings ?? []) {
    if (holding.closed && !holding.settled && holding.standingValueCents > 0) {
      total += holding.standingValueCents;
    }
  }
  return total;
}

/**
 * Everything the Back Office backlog raises at a Carry On
 * settlement, in cents: the settlements standing over in the
 * book, struck on the firm book and not yet landed (Bug
 * Sweep 2, Ruling 1 — Gregory's ruling, Dec 29, 2026). The
 * one reading of the backlog's raisable worth, shared by
 * the closing test, the judgment's stated figure, and the
 * Carry On settlement itself, so the three can never
 * disagree about what the firm can raise — the venture
 * book's own reading's shape, kept for the book the remedy
 * walk added. Client money never stands in the backlog
 * (Decision 98): the book wraps the firm book's settlements
 * alone.
 */
export function getBacklogRaisableCents(state: GameState): number {
  return state.backOffice?.pendingSettlementCents ?? 0;
}

/**
 * Whether the firm stands with nothing left to settle with
 * (Decision 255): no cash, and nothing the Carry On settlement could
 * raise — its own holdings at their sacrifice realization come to
 * nothing, and no venture of its book stands unsettled at a mark.
 * While the firm holds anything to settle with or to earn on, this
 * reads false and the roads stand untouched.
 */
export function bankruptcyFirmStandsEmpty(
  data: LoadedEraData,
  state: GameState,
  date: string
): boolean {
  if (state.cashCents > 0) return false;
  if (getHoldingsSacrificeValueCents(data, state.holdings, date) > 0) {
    return false;
  }
  if (getVentureRaisableCents(state) > 0) {
    return false;
  }
  // The backlog stands with the ventures (Ruling 1): a firm
  // whose struck settlements stand over in its back office
  // holds something the Carry On settlement lands, and does
  // not stand empty while it stands there.
  if (getBacklogRaisableCents(state) > 0) {
    return false;
  }
  return true;
}
/**
 * The morning the adopted demo's Trans-Lux card unlocked, kept
 * through Step 3. Since Step 6 the register governs the node's
 * availability entire: the 'trans-lux' node stands available
 * from 1927-01-01 in the register (src/data/techTree.ts), and
 * this constant remains only as the record of the demo's
 * morning — no road reads it.
 */
export const TRANS_LUX_UNLOCK_DATE = "1927-01-08";

/* ==================== FIXTURE ECONOMICS (Step 3; Decisions 95, 107, 192–194) ==================== */

/** The ticker service lease in its glass-dome form: $25.00 a month (Decision 107 — bracket-documented across the record; the 1926 New York rate card itself was not found, and the figure is never dressed as found). */
export const TICKER_LEASE_GLASS_DOME_CENTS = 2500; // $25.00 a month

/** The ticker service lease after the Western Union black-box conversion: $30.00 a month (Decision 107 — the step documented twice, independently). */
export const TICKER_LEASE_BLACK_BOX_CENTS = 3000; // $30.00 a month

/** The morning of the black-box conversion (Decision 107, State 4): a conversion of the standing ticker service, not a purchase — the lease steps up on this date whether or not any other technology event fires, and the lag retires with the box. */
export const TICKER_BLACK_BOX_CONVERSION_DATE = "1930-01-01";

/** The Trans-Lux projection service lease: $50.00 a month (Decision 107 — documented at January 1935 and carried with its date). A lease, never a purchase: the $1,200 purchase price the demo carried stands removed entire. */
export const TRANS_LUX_LEASE_CENTS = 5000; // $50.00 a month

/**
 * The stated run of unpaid settlements after which an unpaid
 * recurring charge's taken services are cut off (Decision 194):
 * three consecutive lease settlements closing with rent still
 * owing. No run of months stands in any source read; the figure
 * stands here, at this one choice point, under its TUNING label
 * in the design record — the build's set point, carried as such
 * and never dressed as record.
 */
export const FIXTURE_LEASE_CUT_OFF_RUN = 3;

/** The radio console's availability morning (Decision 107, State 5): January 1, 1931. */
export const RADIO_AVAILABLE_DATE = "1931-01-01";

/** The radio console's single price: $150.00 once — a purchase, not a lease (Decision 107: the Philco Model 15X documented list price, standing for its class). Purchases are permanent (Decision 193). */
export const RADIO_PRICE_CENTS = 15000; // $150.00 once

/** A fresh fixture book for a newly founded firm: the lease anchor seats at the founding morning, nothing owing, no unpaid run, nothing paid. */
export function createEmptyFixtureState(openingDate: string): FixtureState {
  return {
    leaseSettledThrough: openingDate,
    leaseOwedCents: 0,
    leaseUnpaidRun: 0,
    cumulativeLeasePaidCents: 0,
  };
}

/** The ticker service lease rate standing on a morning, in cents: the black-box rate from the conversion morning, the glass-dome rate before it. */
export function tickerLeaseRateCentsOn(date: string): number {
  return date >= TICKER_BLACK_BOX_CONVERSION_DATE
    ? TICKER_LEASE_BLACK_BOX_CENTS
    : TICKER_LEASE_GLASS_DOME_CENTS;
}

function monthsPhrase(months: number): string {
  return months === 1 ? "one month" : `${months} months`;
}

/**
 * One monthly settlement of the fixture leases (Step 3 — Fixture
 * Economics; Decisions 95, 107, 194), run inside the weekly step
 * after the payroll in the era order: wages before rent.
 *
 * Charges fall due for the whole months standing between the
 * fixture book's anchor and the step's morning — the ticker
 * service from the founding morning, at the rate of its standing
 * form, its charge splitting at the black-box conversion morning
 * where a period straddles it; and each lease the firm has
 * taken on the Technology Tree (Step 6) for the whole months
 * it has held it inside the period, at the register's figures
 * — a keyed road splitting at its keying mornings, a per-seat
 * service read once for each seat standing. No month is charged
 * twice or skipped: the anchor advances by exactly the months
 * settled. The settlement pays what the cash covers, after the
 * payroll has taken its share, and what it cannot cover stands
 * owing in the fixture book — stated in the settlement's ledger
 * entry, never hidden, never forgiven, paid first at the next
 * settlement after the payroll — where the bankruptcy reading
 * reads it beside the payroll owing. A run of settlements
 * closing with rent still owing ends the taken leases at the
 * stated run's close (Decision 194): the services are cut off,
 * the owing stands entire, and the run reads back to nothing.
 * The ticker service stands outside the cut-off: it is every
 * firm's standing service from its founding, never a lease the
 * firm took at a control, and its rent is the charge the owing
 * rides on.
 */
export function settleFixtureLeases(
  state: GameState,
  toDate: string,
  cashCents: number
): {
  fixtures: FixtureState;
  cashCents: number;
  transLuxOwned: boolean;
  transLuxLeasedSince: string | null;
  techTree: TechTreeState;
  entries: LedgerEntry[];
  notices: WeekNotice[];
} {
  const book =
    state.fixtures ?? createEmptyFixtureState(state.currentDate);
  // The tree book governs the leases: a state written before
  // the tree stood (or built by hand without one) seats its
  // book from its older fixture fields, so no standing lease
  // is ever read twice — the holding charges, and the older
  // fields read as its view.
  const tree: TechTreeState =
    state.techTree ?? seatTechTreeFromLegacyFields(state);
  const anchor = book.leaseSettledThrough;
  const months = wholeMonthsBetweenIso(anchor, toDate);
  const standing = {
    fixtures: book,
    cashCents,
    transLuxOwned: state.transLuxOwned,
    transLuxLeasedSince: state.transLuxLeasedSince,
    techTree: tree,
    entries: [] as LedgerEntry[],
    notices: [] as WeekNotice[],
  };
  if (months <= 0) {
    return standing;
  }

  const lines: string[] = [];
  let charged = book.leaseOwedCents;
  if (book.leaseOwedCents > 0) {
    lines.push(
      `Rent of ${formatMoney(book.leaseOwedCents)} stood owing from the last settlement.`
    );
  }

  // The ticker service: the whole months before the conversion
  // morning at the glass-dome rate, the months from it at the
  // black-box rate.
  const monthsBeforeConversion = Math.min(
    months,
    wholeMonthsBetweenIso(anchor, TICKER_BLACK_BOX_CONVERSION_DATE)
  );
  const tickerSegments: Array<{ months: number; rateCents: number }> = [];
  if (monthsBeforeConversion > 0) {
    tickerSegments.push({
      months: monthsBeforeConversion,
      rateCents: TICKER_LEASE_GLASS_DOME_CENTS,
    });
  }
  if (months - monthsBeforeConversion > 0) {
    tickerSegments.push({
      months: months - monthsBeforeConversion,
      rateCents: TICKER_LEASE_BLACK_BOX_CENTS,
    });
  }
  let tickerChargeCents = 0;
  for (const segment of tickerSegments) {
    tickerChargeCents += segment.months * segment.rateCents;
  }
  charged += tickerChargeCents;
  const tickerLineParts = tickerSegments.map(
    (segment) =>
      `${monthsPhrase(segment.months)} at ${formatMoney(segment.rateCents)} a month`
  );
  lines.push(
    `The ticker service, ${tickerLineParts.join(" and ")}: ${formatMoney(tickerChargeCents)}.`
  );

  // Every lease the firm has taken on the Technology Tree, for
  // the whole months it has held it inside the settled period,
  // at the register's figures.
  const transLuxHolding = techHoldingFor(tree, "trans-lux");
  for (const holding of tree.holdings) {
    const node = techNodeById(holding.nodeId);
    if (!node || node.form !== "lease") continue;
    const heldFrom =
      holding.takenDate > anchor ? holding.takenDate : anchor;
    const heldMonths = wholeMonthsBetweenIso(heldFrom, toDate);
    if (heldMonths <= 0) continue;
    const { chargeCents, segments } = techLeaseChargeCents(
      node,
      holding,
      heldFrom,
      toDate,
      heldMonths
    );
    charged += chargeCents;
    lines.push(techLeaseLine(node, segments, holding.seats, chargeCents));
  }
  // A standing Trans-Lux lease with no holding behind it — a
  // state carried on the older fields alone — charges on its
  // older road, and never beside its holding.
  if (state.transLuxOwned && state.transLuxLeasedSince && !transLuxHolding) {
    const heldFrom =
      state.transLuxLeasedSince > anchor ? state.transLuxLeasedSince : anchor;
    const heldMonths = wholeMonthsBetweenIso(heldFrom, toDate);
    if (heldMonths > 0) {
      const transLuxChargeCents = heldMonths * TRANS_LUX_LEASE_CENTS;
      charged += transLuxChargeCents;
      lines.push(
        `The Trans-Lux projection service, ${monthsPhrase(heldMonths)} at ${formatMoney(TRANS_LUX_LEASE_CENTS)} a month: ${formatMoney(transLuxChargeCents)}.`
      );
    }
  }

  const paidCents = Math.min(Math.max(cashCents, 0), charged);
  const nextCashCents = cashCents - paidCents;
  const owedCents = charged - paidCents;

  // The cut-off (Decision 194): at the stated run's close every
  // taken lease ends and is named in the order it stood;
  // purchases stand, the ticker service stands outside it
  // entire, and the owing stands.
  let run = owedCents > 0 ? book.leaseUnpaidRun + 1 : 0;
  let nextTree = tree;
  let fallbackLeaseCut = false;
  const notices: WeekNotice[] = [];
  if (run >= FIXTURE_LEASE_CUT_OFF_RUN) {
    run = 0;
    const cutNames: string[] = [];
    const keptHoldings: TechHolding[] = [];
    for (const holding of tree.holdings) {
      const node = techNodeById(holding.nodeId);
      if (node && node.form === "lease") {
        cutNames.push(node.name);
      } else {
        keptHoldings.push(holding);
      }
    }
    if (state.transLuxOwned && !transLuxHolding) {
      fallbackLeaseCut = true;
      cutNames.push("Trans-Lux Projection Service");
    }
    if (cutNames.length > 0) {
      nextTree = { holdings: keptHoldings };
      const cutParts = cutNames.map((name) => `the ${name}`);
      const cutList =
        cutParts.length === 1
          ? cutParts[0]
          : cutParts.length === 2
            ? `${cutParts[0]} and ${cutParts[1]}`
            : `${cutParts.slice(0, -1).join(", ")}, and ${cutParts[cutParts.length - 1]}`;
      const cutLine = `The run of unpaid settlements reached its close: the leased services stand cut off — ${cutList} — and the owing stands entire in the house book.`;
      lines.push(cutLine);
      notices.push({ date: toDate, kind: "event", text: cutLine });
    }
  }
  const syncedFields = legacyFixtureFields(nextTree.holdings);
  const nextTransLuxOwned =
    syncedFields.transLuxOwned ||
    (state.transLuxOwned && !transLuxHolding && !fallbackLeaseCut);
  const nextTransLuxLeasedSince = syncedFields.transLuxOwned
    ? syncedFields.transLuxLeasedSince
    : nextTransLuxOwned
      ? state.transLuxLeasedSince
      : null;

  const summary =
    `The fixture leases of ${monthsPhrase(months)} were settled. ${lines.join(" ")} ` +
    `The firm paid ${formatMoney(paidCents)} of the rent.` +
    (owedCents > 0
      ? ` The cash could not cover the whole of it: ${formatMoney(owedCents)} stands owing on the leases, and it stands in the house book until the cash covers it.`
      : "");

  return {
    fixtures: {
      leaseSettledThrough: addMonthsToIso(anchor, months),
      leaseOwedCents: owedCents,
      leaseUnpaidRun: run,
      cumulativeLeasePaidCents: book.cumulativeLeasePaidCents + paidCents,
    },
    cashCents: nextCashCents,
    transLuxOwned: nextTransLuxOwned,
    transLuxLeasedSince: nextTransLuxLeasedSince,
    techTree: nextTree,
    entries: [
      {
        id: `fixture-leases-${toDate}`,
        date: toDate,
        category: "technology",
        summary,
        cashDeltaCents: -paidCents,
      },
    ],
    notices,
  };
}

export const TIER_CONFIG: Record<
  StartingTier,
  {
    startingCashCents: number;
    label: string;
    subtitle: string;
  }
> = {
  Classroom: {
    startingCashCents: 2500000,
    label: "Classroom",
    subtitle: "Generous reserve for classroom exploration and steady study.",
  },
  Standard: {
    startingCashCents: 1400000,
    label: "Standard",
    subtitle: "Balanced Era 1 capital built for careful brokerage discipline.",
  },
  Hardcore: {
    startingCashCents: 1400000,
    label: "Hardcore",
    subtitle: "Strict capital discipline, and the bankruptcy road stands the same for every house.",
  },
};

export interface AssistantProfile {
  id: AssistantId;
  fullName: string;
  shortName: string;
  tagline: string;
  roleTitle: string;
  /**
   * The office scene's sprite seat for this assistant — the
   * three seats are the scene painter's own (Step 13 keeps them
   * as seats: a created assistant's portrait stands on the seat
   * her preset deals, and the character herself is the book's).
   */
  portraitId: AssistantId;
}

export const ASSISTANTS: Record<AssistantId, AssistantProfile> = {
  mabel: {
    id: "mabel",
    fullName: "Mabel Finch",
    shortName: "Mabel",
    tagline: "Careful and quick — keeps the quotation board spotless.",
    roleTitle: "Senior Floor Clerk",
    portraitId: "mabel",
  },
  elias: {
    id: "elias",
    fullName: "Elias Reed",
    shortName: "Elias",
    tagline: "Patient and exact — checks every eighth before ink dries.",
    roleTitle: "Head Bookkeeper",
    portraitId: "elias",
  },
  clara: {
    id: "clara",
    fullName: "Clara Bell",
    shortName: "Clara",
    tagline: "Bold and observant — reads the ticker tape ahead of the room.",
    roleTitle: "Wire Desk Associate",
    portraitId: "clara",
  },
};

export const DEFAULT_BROKER_APPEARANCE: BrokerAppearance = {
  skinTone: "ivory",
  hairStyle: "parted",
  hairColor: "espresso",
  suitColor: "navy",
  eyewear: "round",
  accent: "mustache",
};

/**
 * The descriptions file's structural validation (Step 11 —
 * Encyclopedia and Descriptions; Decision 60, with the parser
 * discipline of the Flutter reference line): every record
 * carries its company, a true calendar date, its text, and its
 * citations as a list of text, and no company carries two
 * records dated the same morning — the dated chain the reading
 * walks must be unambiguous. A file that does not cohere is a
 * load fault, stated plainly, never a set quietly stood on
 * broken records. Fields the reading does not use (the file's
 * word counts, its own bookkeeping) are passed over, never
 * trusted, as the reference parser passes over them.
 */
export function validateCompanyDescriptionsFile(
  descriptions: CompanyDescriptionsFile
): void {
  const seen = new Set<string>();
  for (const entry of descriptions.descriptions) {
    if (!entry || typeof entry.companyID !== "string" || entry.companyID.length === 0) {
      throw new Error("Company descriptions: a record carries no company.");
    }
    if (typeof entry.asOf !== "string" || !/^\d{4}-\d{2}-\d{2}$/.test(entry.asOf)) {
      throw new Error(
        `Company descriptions: the record for ${entry.companyID} carries no calendar date.`
      );
    }
    const parsed = new Date(`${entry.asOf}T00:00:00Z`);
    if (Number.isNaN(parsed.getTime()) || parsed.toISOString().slice(0, 10) !== entry.asOf) {
      throw new Error(
        `Company descriptions: the record for ${entry.companyID} carries no calendar date.`
      );
    }
    if (typeof entry.text !== "string" || entry.text.length === 0) {
      throw new Error(
        `Company descriptions: the record for ${entry.companyID} carries no text.`
      );
    }
    if (
      !Array.isArray(entry.citations) ||
      entry.citations.some((citation) => typeof citation !== "string")
    ) {
      throw new Error(
        `Company descriptions: the record for ${entry.companyID} carries citations that are not a list of text.`
      );
    }
    const key = `${entry.companyID}|${entry.asOf}`;
    if (seen.has(key)) {
      throw new Error(
        `Company descriptions: ${entry.companyID} carries two records dated ${entry.asOf}.`
      );
    }
    seen.add(key);
  }
}

/** The encyclopedia entries one pack carries of its own, parsed by the book's loader (Step 11; Decision 242's second carrier). A pack carrying none stands with an empty list. */
function packEncyclopediaEntries(pack: MarketPack): EncyclopediaEntryRecord[] {
  if (!pack.encyclopediaEntries || pack.encyclopediaEntries.length === 0) {
    return [];
  }
  return parseEncyclopediaEntries(pack.encyclopediaEntries);
}

export function indexEraData(
  pack: MarketPack,
  news: NewsDeck,
  descriptions: CompanyDescriptionsFile,
  clientRoster: EraClientRosterFile = DEFAULT_ERA1_CLIENT_ROSTER,
  circleRosterRaw?: unknown,
  rivalsRosterRaw?: unknown,
  ventureCatalogRaw?: unknown
): LoadedEraData {
  const companiesById: Record<string, CompanyRecord> = {};
  for (const c of pack.companies) {
    companiesById[c.id] = c;
  }

  const seriesById: Record<string, PricePoint[]> = {};
  const dateSet = new Set<string>();
  for (const s of pack.series) {
    const sorted = [...s.points].sort((a, b) =>
      dateObjectToIso(a.date).localeCompare(dateObjectToIso(b.date))
    );
    seriesById[s.companyID] = sorted;
    for (const pt of sorted) {
      dateSet.add(dateObjectToIso(pt.date));
    }
  }

  const dates = Array.from(dateSet).sort();

  const actionsById: Record<string, CorporateActionEntry[]> = {};
  for (const rec of pack.corporateActions as CompanyCorporateActions[]) {
    actionsById[rec.companyID] = [...rec.actions].sort((a, b) =>
      dateObjectToIso(a.date).localeCompare(dateObjectToIso(b.date))
    );
  }

  validateCompanyDescriptionsFile(descriptions);
  const descriptionsById: Record<string, CompanyDescriptionEntry[]> = {};
  for (const entry of descriptions.descriptions) {
    if (!companiesById[entry.companyID]) continue; // Never expose companies outside the active pack
    const list = descriptionsById[entry.companyID] ?? [];
    list.push(entry);
    descriptionsById[entry.companyID] = list;
  }
  for (const key of Object.keys(descriptionsById)) {
    descriptionsById[key]?.sort((a, b) => a.asOf.localeCompare(b.asOf));
  }

  return {
    pack,
    news,
    descriptions,
    dates,
    eraSegments: [
      {
        era: eraNumberOfPack(pack),
        packID: pack.packID,
        firstDate: dates[0] ?? "1926-01-02",
        lastDate: dates[dates.length - 1] ?? "1926-01-02",
        priceUnit: pack.priceUnit ?? "eighths",
      },
    ],
    companiesById,
    seriesById,
    actionsById,
    descriptionsById,
    clientRoster,
    // Step 9 — Population Provenance: the desk reads the pack's
    // own offering records and nothing else; a pack carrying
    // none (Era 1's among them) stands with an empty desk.
    offerings: convertPackOfferings(
      (pack as { offerings?: unknown }).offerings
    ),
    ventureCatalog: normalizeVentureCatalog(
      ventureCatalogRaw,
      eraNumberOfPack(pack)
    ),
    benchmarkSeries: pack.benchmarkSeries ?? null,
    // The pack's own encyclopedia entries (Step 11; Decision
    // 242), parsed by the book's loader. The app layer stands
    // them over the book pack's entries to make the one book.
    encyclopediaBook: packEncyclopediaEntries(pack),
    // The social registers (Step 8 — Social Books): the pack's own
    // era's circle and rivals registers, where the caller carries
    // them; a single-era load without them reads empty registers.
    circleRosters:
      circleRosterRaw !== undefined
        ? {
            [eraNumberOfPack(pack)]: normalizeCircleRoster(
              circleRosterRaw,
              eraNumberOfPack(pack)
            ),
          }
        : {},
    rivalRosters:
      rivalsRosterRaw !== undefined
        ? {
            [eraNumberOfPack(pack)]: normalizeRivalRoster(
              rivalsRosterRaw,
              eraNumberOfPack(pack)
            ),
          }
        : {},
  };
}

/** The era number a pack belongs to, read from its own identifier ("pack-trial-era4" reads 4); a pack that does not name its era reads as the first. */
export function eraNumberOfPack(pack: MarketPack): number {
  const match = /era(\d+)/.exec(pack.packID);
  return match ? Number(match[1]) : 1;
}

/** The era segment a date stands in, or null where the date stands outside every segment. */
export function eraSegmentOnDate(
  data: LoadedEraData,
  isoDate: string
): EraSegment | null {
  for (const segment of data.eraSegments) {
    if (isoDate >= segment.firstDate && isoDate <= segment.lastDate) {
      return segment;
    }
  }
  return null;
}

/**
 * The pack sequence a morning carries (Decision 253, its
 * letter): the ordered identities of the data set's packs as
 * the game has loaded them along the chain to that morning —
 * every era segment whose first morning has come, in era
 * order. A morning before the chain's first segment carries
 * the empty sequence; every standing morning of the chain
 * carries at least its first pack.
 */
export function packSequenceForDate(
  data: LoadedEraData,
  isoDate: string
): string[] {
  const sequence: string[] = [];
  for (const segment of data.eraSegments) {
    if (segment.firstDate !== "" && segment.firstDate <= isoDate) {
      sequence.push(segment.packID);
    }
  }
  return sequence;
}

/**
 * The restore's check of a save's carried pack sequence
 * (Decision 253, its letter built on Gregory's ruling of
 * Dec 28, 2026): the carried sequence must stand equal,
 * identity for identity and in order, to the sequence the
 * save's own morning implies against the chain standing
 * loaded. A save carrying no sequence — one written before
 * the field stood — passes the check and gains its sequence
 * at the save door, derived from its date; a save carrying a
 * sequence that is not a sequence of identities at all, or
 * one that disagrees with its own morning's implication —
 * a save of another data set, or of a revised chain, or one
 * whose run of packs was altered after its writing — is
 * refused in the open, in the refusal idiom the import door
 * keeps: plain words, and nothing read against the wrong
 * packs.
 */
export function checkPackSequence(
  data: LoadedEraData,
  state: GameState
): { ok: true } | { ok: false; message: string } {
  const carried = state.packSequence;
  if (carried === undefined) return { ok: true };
  const implied = packSequenceForDate(data, state.currentDate);
  const agrees =
    Array.isArray(carried) &&
    carried.length === implied.length &&
    carried.every(
      (packID, index) =>
        typeof packID === "string" && packID === implied[index]
    );
  if (agrees) return { ok: true };
  return {
    ok: false,
    message:
      "That save was written against a different run of the century's packs than the one standing loaded, and the game will not read it against the wrong packs.",
  };
}

/** The era a date stands in (1 where the date precedes the first segment, the last era where it runs past the last). */
export function eraNumberOnDate(data: LoadedEraData, isoDate: string): number {
  const segment = eraSegmentOnDate(data, isoDate);
  if (segment) return segment.era;
  const first = data.eraSegments[0];
  if (first && isoDate < first.firstDate) return first.era;
  const last = data.eraSegments[data.eraSegments.length - 1];
  return last ? last.era : 1;
}

/**
 * One era's raw files as the century loader receives them: the
 * pack, its news deck, and its client roster file, each as parsed
 * JSON. The packs stand in the build's own shapes already; the
 * news decks and roster files arrive in the compiled files' own
 * shapes and are normalized at this one door.
 */
export interface EraChainInput {
  pack: MarketPack;
  news: unknown;
  clientRoster: unknown;
  /** The era's Inner Circle register file (eraN-circle.json), as parsed JSON (Step 8 — Social Books); absent reads as an empty register. */
  circleRoster?: unknown;
  /** The era's rivals register file (eraN-rivals.json), as parsed JSON (Step 8); absent reads as an empty register. */
  rivalsRoster?: unknown;
  /** The era's venture register file (eraN-ventures.json), as parsed JSON (Step 9 — Population Provenance); absent reads as an empty register. */
  ventureCatalog?: unknown;
}

function normalizeNewsDeck(raw: unknown, packID: string): NewsDeck {
  const file = (raw ?? {}) as { items?: unknown[] };
  const items: NewsItem[] = [];
  for (const entry of file.items ?? []) {
    const item = entry as {
      date?: unknown;
      kind?: string;
      headline?: string;
      body?: string;
      companies?: unknown;
    };
    let date: NewsItem["date"] | null = null;
    if (typeof item.date === "string") {
      const [y, m, d] = item.date.split("-").map(Number);
      if (y && m && d) date = { year: y, month: m, day: d };
    } else if (item.date && typeof item.date === "object") {
      date = item.date as NewsItem["date"];
    }
    if (!date) continue;
    items.push({
      date,
      kind: item.kind === "company" ? "company" : "market",
      headline: typeof item.headline === "string" ? item.headline : "",
      body: typeof item.body === "string" ? item.body : "",
      // The companies the dispatch names, carried through the
      // load (Family 7 — the Reading Machine): the deck file
      // has always carried them, and the reading machine's
      // first pass reads a company dispatch at the desk whose
      // book carries the name.
      companies: Array.isArray(item.companies)
        ? item.companies.filter(
            (c): c is string => typeof c === "string" && c.length > 0
          )
        : [],
    });
  }
  return { packID, items };
}

/**
 * The century's merged client roster (Step 4 — Era Progression).
 * Each era's roster file stands as the full standing roster of
 * its era — the carried clients under their standing ids with
 * their records grown (bios lengthened, exits set), the era's
 * own new faces beside them — and the files' own rule is that a
 * carried record in a later file wins over the earlier file at
 * load. The merged roster follows that rule entire: for each
 * client id the latest era's record stands, in first-appearance
 * order across the files. Era truth is preserved by the record's
 * own gates, which the book already reads: biography segments
 * stand dated by their `from` month and never show early, spans
 * gate arrivals, and exits close on their own dates. The opening
 * counts, the pooled flavor, and the pooled seeds stand only in
 * Era 1's file — the one founding record — and the merged roster
 * carries them from there; the later eras' pooled flavor is a
 * collecting gap for the Data lane, not a figure this loader
 * invents.
 */
export function mergeClientRosters(
  rosterFiles: unknown[]
): EraClientRosterFile {
  const base = (rosterFiles[0] ?? {}) as Partial<EraClientRosterFile>;
  const order: string[] = [];
  const byId = new Map<string, EraClientRosterRecord>();
  rosterFiles.forEach((raw, idx) => {
    const file = (raw ?? {}) as { clients?: EraClientRosterRecord[] };
    for (const record of file.clients ?? []) {
      if (!byId.has(record.id)) order.push(record.id);
      byId.set(record.id, record);
    }
    void idx;
  });
  return {
    schema: base.schema ?? "stocks-dynasty.era-clients",
    version: base.version ?? 1,
    era: 1,
    openingCounts: base.openingCounts ?? {
      classroom: 5,
      standard: 3,
      hardcore: 2,
    },
    pooledFlavor: base.pooledFlavor ?? "",
    pooledSeeds: base.pooledSeeds ?? {
      classroom: { clientCount: 30, combinedFundsCents: 900000, standing: 60 },
      standard: { clientCount: 20, combinedFundsCents: 600000, standing: 60 },
      hardcore: { clientCount: 12, combinedFundsCents: 360000, standing: 60 },
    },
    clients: order
      .map((id) => byId.get(id))
      .filter((c): c is EraClientRosterRecord => c !== undefined),
  };
}

/**
 * THE LOADER (Step 4 — Era Progression; Decision 253: packs
 * chain at changeovers). Builds the one data set the whole
 * century runs on from the nine Invented Century era packs, in
 * era order:
 *
 * - Companies stand by their earliest pack's record — the
 *   listing, the delisting, and the standing name the century
 *   opens with. The three records the packs carry under changed
 *   names (Harborlight, Ironclad, Zephyr) differ across packs
 *   only in the name a dated nameChange action itself carries,
 *   and getCompanyNameOnDate reads the name through those
 *   actions, so no era ever shows a name before its date.
 * - Series concatenate segment by segment, each point tagged
 *   with its own segment's unit, so a price's value is always
 *   read in the unit its count was denominated in — exact
 *   through eighths of a cent at every seam, including the two
 *   seams where the unit itself changes (eras 6 to 7, 7 to 8).
 * - Corporate actions merge by company across the packs, so an
 *   action dated in the seam week between two packs (the
 *   Ironclad name change of January 2, 1975, which stands in
 *   Era 5's book ahead of its first Saturday) lands on the
 *   step that crosses it, never lost between the books.
 * - News decks merge whole; every read of the paper is gated
 *   by date, so no headline stands readable before its morning.
 * - The client roster merges under its own win rule (above).
 * - Offerings stand as the packs carry them and nothing else
 *   (Step 9 — Population Provenance): the two compiled pack
 *   records — Varnum Enterprises (Era 6) and MCK Records
 *   (Era 8) — converted from the pack schema, figures untouched.
 *   No offering is synthesized for any era: the verified
 *   population fills era by era, and an invented population is
 *   exactly what Decision 240's machinery waits on data for.
 * - The venture catalog stands as the settled per-era registers
 *   (Step 9), normalized into one century catalog: the three
 *   R-3 records' stages run the century inside it, and every
 *   era's circulars stand on their own dates.
 *
 * The merged data carries the nine era segments, and the weekly
 * step reads them at the changeovers: the incoming pack takes
 * over on its own opening morning because its dates, prices,
 * actions, headlines, and faces simply stand next in the one
 * chain — the M-1 lesson, that an incoming pack's opening
 * mornings are never skipped, holds by construction, and the
 * seam tests prove it.
 */
export function indexCenturyData(
  eras: EraChainInput[],
  descriptions: CompanyDescriptionsFile
): LoadedEraData {
  const sorted = [...eras].sort(
    (a, b) => eraNumberOfPack(a.pack) - eraNumberOfPack(b.pack)
  );

  const companiesById: Record<string, CompanyRecord> = {};
  const seriesById: Record<string, PricePoint[]> = {};
  const actionsById: Record<string, CorporateActionEntry[]> = {};
  const eraSegments: EraSegment[] = [];
  const dateSet = new Set<string>();
  const newsItems: NewsItem[] = [];
  const mergedCompanies: CompanyRecord[] = [];
  const mergedEvents: MarketPack["events"] = [];
  const offerings: OfferingRecord[] = [];

  for (const input of sorted) {
    const pack = input.pack;
    const unit = pack.priceUnit ?? "eighths";
    const packDates = new Set<string>();

    for (const company of pack.companies) {
      if (!companiesById[company.id]) {
        companiesById[company.id] = company;
        mergedCompanies.push(company);
      }
    }
    for (const series of pack.series) {
      const tagged = [...series.points]
        .sort((a, b) =>
          dateObjectToIso(a.date).localeCompare(dateObjectToIso(b.date))
        )
        .map((pt) => ({ ...pt, unit }));
      const existing = seriesById[series.companyID] ?? [];
      seriesById[series.companyID] = [...existing, ...tagged].sort((a, b) =>
        dateObjectToIso(a.date).localeCompare(dateObjectToIso(b.date))
      );
      for (const pt of tagged) {
        const iso = dateObjectToIso(pt.date);
        packDates.add(iso);
        dateSet.add(iso);
      }
    }
    for (const rec of pack.corporateActions as CompanyCorporateActions[]) {
      const existing = actionsById[rec.companyID] ?? [];
      actionsById[rec.companyID] = [...existing, ...rec.actions].sort(
        (a, b) => dateObjectToIso(a.date).localeCompare(dateObjectToIso(b.date))
      );
    }
    mergedEvents.push(...pack.events);
    newsItems.push(...normalizeNewsDeck(input.news, pack.packID).items);

    const packDateList = Array.from(packDates).sort();
    eraSegments.push({
      era: eraNumberOfPack(pack),
      packID: pack.packID,
      firstDate: packDateList[0] ?? "",
      lastDate: packDateList[packDateList.length - 1] ?? "",
      priceUnit: unit,
    });
  }

  // The desk's offerings (Step 9 — Population Provenance): the
  // compiled pack records wherever a pack carries them, Era 1
  // included, converted from the pack schema with figures
  // untouched — and nothing else. No era's desk is synthesized:
  // the trial chain carries exactly two records (Varnum
  // Enterprises in Era 6, MCK Records in Era 8), and the eras
  // without population stand empty until the Data research
  // fills them (Decision 240).
  for (const input of sorted) {
    offerings.push(
      ...convertPackOfferings(
        (input.pack as { offerings?: unknown }).offerings
      )
    );
  }
  offerings.sort((a, b) => a.offeringDate.localeCompare(b.offeringDate));

  validateCompanyDescriptionsFile(descriptions);
  const descriptionsById: Record<string, CompanyDescriptionEntry[]> = {};
  for (const entry of descriptions.descriptions) {
    if (!companiesById[entry.companyID]) continue;
    const list = descriptionsById[entry.companyID] ?? [];
    list.push(entry);
    descriptionsById[entry.companyID] = list;
  }
  for (const key of Object.keys(descriptionsById)) {
    descriptionsById[key]?.sort((a, b) => a.asOf.localeCompare(b.asOf));
  }

  const firstPack = sorted[0]?.pack;
  const mergedPack: MarketPack = {
    packID: "pack-trial-century",
    packVersion: 1,
    priceUnit: firstPack?.priceUnit ?? "eighths",
    dataStatus: firstPack?.dataStatus ?? "",
    companies: mergedCompanies,
    series: Object.entries(seriesById).map(([companyID, points]) => ({
      companyID,
      points,
    })),
    corporateActions: Object.entries(actionsById).map(
      ([companyID, actions]) => ({ companyID, actions })
    ),
    events: [...mergedEvents].sort((a, b) =>
      dateObjectToIso(a.date).localeCompare(dateObjectToIso(b.date))
    ),
  };

  return {
    pack: mergedPack,
    news: { packID: "news-deck-trial-century", items: newsItems },
    descriptions,
    dates: Array.from(dateSet).sort(),
    eraSegments,
    companiesById,
    seriesById,
    actionsById,
    descriptionsById,
    clientRoster: mergeClientRosters(sorted.map((e) => e.clientRoster)),
    offerings,
    // The venture registers of every era in the chain, normalized
    // in era order (Step 9): one catalog for the century, as the
    // source's own whole-catalog list stands — a holding taken in
    // any era resolves against its record in every later one.
    ventureCatalog: sorted.flatMap((input) =>
      normalizeVentureCatalog(input.ventureCatalog, eraNumberOfPack(input.pack))
    ),
    // The social registers (Step 8 — Social Books), kept per era:
    // the circle deals from the standing era's register and the
    // street is dealt from the founding era's, so the registers
    // are never merged into a century pool.
    circleRosters: Object.fromEntries(
      sorted.map((e) => [
        eraNumberOfPack(e.pack),
        normalizeCircleRoster(e.circleRoster, eraNumberOfPack(e.pack)),
      ])
    ),
    rivalRosters: Object.fromEntries(
      sorted.map((e) => [
        eraNumberOfPack(e.pack),
        normalizeRivalRoster(e.rivalsRoster, eraNumberOfPack(e.pack)),
      ])
    ),
    // The century's benchmark series stands where a pack in the
    // chain carries one (Step 5 — Era Close); the trial chain
    // carries none, and the reading stands null entire.
    benchmarkSeries:
      sorted.map((e) => e.pack.benchmarkSeries ?? null).find((s) => s) ??
      null,
    // The packs' own encyclopedia entries (Step 11; Decision
    // 242), parsed by the book's loader and merged in era
    // order, a later era's pack entry standing over an earlier
    // one's by term. The trial chain carries none.
    encyclopediaBook: sorted.reduce<EncyclopediaEntryRecord[]>(
      (book, input) =>
        mergeEncyclopediaBook(book, packEncyclopediaEntries(input.pack)),
      []
    ),
  };
}

/**
 * The quotation unit a morning's prices stand denominated in:
 * the unit of the era segment the morning stands in. On
 * single-era data the segment is the pack, and the reading is
 * the pack's own unit, as it always was. Where a date is given
 * and the data carries segments, the segment governs — a price
 * is settled in the unit of the segment its point stands in,
 * and the surfaces quote it through the date law (formatting's
 * unitInForceOn) at display.
 */
export function getPackPriceUnit(
  data: LoadedEraData,
  isoDate?: string
): PriceUnit {
  if (isoDate) {
    const segment = eraSegmentOnDate(data, isoDate);
    if (segment) return segment.priceUnit;
  }
  return data.pack.priceUnit ?? "eighths";
}

/**
 * A company's standing name on a date: the record's own name,
 * read through the dated nameChange actions the packs carry —
 * Ironclad Steel Corporation stands as Ironclad Industries,
 * Inc. from January 2, 1975, Zephyr Computing Systems as Zephyr
 * Systems from its 2015 change, Harborlight Brewing as
 * Harborlight Beverage from its change — and never before the
 * change's own morning (era truth for names, Step 4).
 */
export function getCompanyNameOnDate(
  data: LoadedEraData,
  companyID: string,
  isoDate: string
): string {
  const company = data.companiesById[companyID];
  if (!company) return companyID;
  let name = company.name;
  for (const action of data.actionsById[companyID] ?? []) {
    if (action.kind === "nameChange" && action.newName) {
      if (dateObjectToIso(action.date) <= isoDate) {
        name = action.newName;
      } else {
        break;
      }
    }
  }
  return name;
}

export function unitEighthsOfCent(priceUnit: PriceUnit): number {
  switch (priceUnit) {
    case "eighths":
      return 100; // 1/8 dollar = 12.5 cents = 100 eighths of a cent
    case "sixteenths":
      return 50; // 1/16 dollar = 6.25 cents = 50 eighths of a cent
    case "cents":
      return 8; // 1 cent = 8 eighths of a cent
  }
}

/**
 * Exact settlement rounding rule from 02-DATA-FORMAT.md (Specification v12):
 * Carried in eighths of a cent and rounded half-up ONCE for the whole transaction.
 */
export function settleWholeTransactionCents(
  priceCount: number,
  shares: number,
  priceUnit: PriceUnit = "eighths"
): number {
  const exactEoc = priceCount * unitEighthsOfCent(priceUnit) * shares;
  return Math.floor((exactEoc + 4) / 8);
}

/**
 * Exact cash dividend rounding rule from 02-DATA-FORMAT.md:
 * cashPerShareEighthsOfCent * shares, converted to cents ONCE, round-half-up.
 */
export function settleCashDividendCents(
  cashPerShareEighthsOfCent: number,
  shares: number
): number {
  const exactEoc = cashPerShareEighthsOfCent * shares;
  return Math.floor((exactEoc + 4) / 8);
}

/**
 * The fixed NYSE schedule in its Era 1 form — the revision of
 * October 30, 1924, in force at the founding — kept under its
 * standing name for the surfaces and proofs that read the Era 1
 * schedule directly. The dated schedule entire, and the
 * negotiated standing that succeeds it on May 1, 1975, stand in
 * commissions.ts (Step 4 — Era Progression): this wrapper reads
 * the researched schedule at the founding morning, so the Era 1
 * figures and the century's figures come from the one schedule.
 * The demo's $1.00 per-order minimum stands removed: the 1924
 * revision carries no such minimum (band minima stand only from
 * 1959), and the record governs.
 */
export function computeFixedNyseCommission(
  priceCount: number,
  shares: number,
  priceUnit: PriceUnit = "eighths"
): { cents: number; rateLabel: string } {
  return {
    cents: scheduledCommissionCents(priceCount, shares, priceUnit, "1926-01-02"),
    rateLabel: "NYSE fixed schedule — the form of 1924-10-30",
  };
}

export function isCompanyDelistedOn(
  company: CompanyRecord,
  date: string
): boolean {
  if (!company.delisting) return false;
  if (company.delisting.cause === "exchangeMove") return false;
  return dateObjectToIso(company.delisting.date) <= date;
}

export function isCompanyTradableOn(
  company: CompanyRecord,
  date: string
): boolean {
  const listingIso = dateObjectToIso(company.listingDate);
  if (listingIso > date) return false;
  if (isCompanyDelistedOn(company, date)) return false;
  return true;
}

/**
 * Returns the latest verified price count strictly on or before `date`,
 * or null if the company is not yet listed, already delisted, or unpriced.
 */
export function getPriceOnDate(
  data: LoadedEraData,
  companyID: string,
  date: string,
  allowDelistedLookup = false
): number | null {
  const company = data.companiesById[companyID];
  if (!company) return null;
  if (dateObjectToIso(company.listingDate) > date) return null;
  if (!allowDelistedLookup && isCompanyDelistedOn(company, date)) return null;

  const points = data.seriesById[companyID];
  if (!points || points.length === 0) return null;

  // Binary search for latest point with point.date <= date
  let lo = 0;
  let hi = points.length - 1;
  let best = -1;
  while (lo <= hi) {
    const mid = (lo + hi) >> 1;
    const pt = points[mid];
    if (!pt) break;
    const ptDate = dateObjectToIso(pt.date);
    if (ptDate <= date) {
      best = mid;
      lo = mid + 1;
    } else {
      hi = mid - 1;
    }
  }

  if (best < 0) return null;
  const chosen = points[best];
  return chosen ? chosen.closeEighths : null;
}

/**
 * A price quote on a date: the count and the unit the count
 * stands denominated in — the unit of the pack segment the
 * found point stands in, tagged on the point at the century
 * load, or the pack's own unit on single-era data. Settlement
 * reads the quote, never a bare count beside a global unit, so
 * a holding carried across a unit seam settles in its own
 * segment's unit at every date (Step 4 — Era Progression).
 */
export function getPriceQuoteOnDate(
  data: LoadedEraData,
  companyID: string,
  date: string,
  allowDelistedLookup = false
): { count: number; unit: PriceUnit } | null {
  const company = data.companiesById[companyID];
  if (!company) return null;
  if (dateObjectToIso(company.listingDate) > date) return null;
  if (!allowDelistedLookup && isCompanyDelistedOn(company, date)) return null;

  const points = data.seriesById[companyID];
  if (!points || points.length === 0) return null;

  let lo = 0;
  let hi = points.length - 1;
  let best = -1;
  while (lo <= hi) {
    const mid = (lo + hi) >> 1;
    const pt = points[mid];
    if (!pt) break;
    if (dateObjectToIso(pt.date) <= date) {
      best = mid;
      lo = mid + 1;
    } else {
      hi = mid - 1;
    }
  }
  if (best < 0) return null;
  const chosen = points[best];
  if (!chosen) return null;
  return {
    count: chosen.closeEighths,
    unit: chosen.unit ?? getPackPriceUnit(data),
  };
}

/**
 * The latest price quote standing strictly before a date (Family 8 —
 * the Routing Line): the standing the week opened at, in its own
 * count and unit, with the morning it stood on. The co-location
 * ruling reads it: in a fast week the co-located firm's orders
 * execute at the week's opening standing, which is the previous
 * week's own.
 */
export function getPreviousPriceQuoteBeforeDate(
  data: LoadedEraData,
  companyID: string,
  date: string
): { count: number; unit: PriceUnit; isoDate: string } | null {
  const company = data.companiesById[companyID];
  if (!company) return null;
  const points = data.seriesById[companyID];
  if (!points || points.length === 0) return null;
  let found: { count: number; unit: PriceUnit; isoDate: string } | null = null;
  for (const pt of points) {
    const d = dateObjectToIso(pt.date);
    if (d < date) {
      found = {
        count: pt.closeEighths,
        unit: pt.unit ?? getPackPriceUnit(data),
        isoDate: d,
      };
    } else {
      break;
    }
  }
  return found;
}

/**
 * The board's mean move into a morning, as a share (Family 8):
 * every name quoted on both this morning and the chain's previous
 * morning, its per-share cents read in each point's own unit, the
 * moves averaged. Null where no name stands quoted on both.
 */
function boardMeanMoveShare(
  data: LoadedEraData,
  date: string
): number | null {
  let previousDate: string | null = null;
  for (const d of data.dates) {
    if (d < date) {
      previousDate = d;
    } else {
      break;
    }
  }
  if (previousDate === null) return null;
  let total = 0;
  let counted = 0;
  for (const companyID of Object.keys(data.companiesById)) {
    const current = getPriceQuoteOnDate(data, companyID, date);
    const previous = getPriceQuoteOnDate(data, companyID, previousDate);
    if (!current || !previous) continue;
    const currentCents = settleWholeTransactionCents(current.count, 100, current.unit);
    const previousCents = settleWholeTransactionCents(previous.count, 100, previous.unit);
    if (previousCents <= 0) continue;
    total += (currentCents - previousCents) / previousCents;
    counted += 1;
  }
  return counted > 0 ? total / counted : null;
}

/**
 * Whether a morning stands a fast week of the co-location era
 * (Family 8, ruling 7): the board's standing fell sharply into
 * it, read off the price record itself — the flash weeks the
 * decks carry, in the only form the record carries them. Read
 * only where the question can matter: the co-location node's
 * own morning (September 21, 2010, the register's date) must
 * have come.
 */
export function isFastWeek(data: LoadedEraData, date: string): boolean {
  if (date < "2010-09-21") return false;
  const move = boardMeanMoveShare(data, date);
  if (move === null) return false;
  return (
    move <=
    -(FAST_WEEK_BOARD_FALL_NUMERATOR / FAST_WEEK_BOARD_FALL_DENOMINATOR)
  );
}

/**
 * One order's execution standing at this door (Family 8 — the
 * Routing Line): the readings taken here, where the prices
 * stand — the standing principal, the opening principal where
 * an earlier standing stands, and the week's fast standing
 * where the firm holds the co-location node — and the law
 * read on them in routingLine.ts. Null where no quotation
 * stands for the name this morning.
 */
export function executionTermsOn(
  data: LoadedEraData,
  state: GameState,
  companyID: string,
  side: "buy" | "sell",
  shares: number,
  route: OrderRoute
): ExecutionTerms | null {
  // The standing an order fills against is the tape's printed
  // figure (Family 2, Item 2): in a late week that is the last
  // printed standing, not the floor's — so the execution terms,
  // and the slip Family 8 reads on them, are computed on the
  // printed principal entire, exactly as the doors charge.
  // Outside the late weeks the tape and the floor are the same
  // figure and the composition is exact. (Bug Sweep 2, A-1.)
  const quote = getTapePriceQuoteOnDate(data, companyID, state.currentDate);
  if (!quote) return null;
  const standingPrincipalCents = settleWholeTransactionCents(
    quote.count,
    shares,
    quote.unit
  );
  const previous = getPreviousPriceQuoteBeforeDate(
    data,
    companyID,
    state.currentDate
  );
  const openingPrincipalCents =
    previous !== null &&
    !(previous.count === quote.count && previous.unit === quote.unit)
      ? settleWholeTransactionCents(previous.count, shares, previous.unit)
      : null;
  const fastWeek =
    routingNodeHeld(state, COLOCATION_NODE_ID) &&
    isFastWeek(data, state.currentDate);
  return executionTermsFor(state, side, shares, route, {
    standingPrincipalCents,
    openingPrincipalCents,
    fastWeek,
  });
}

/**
 * The Order Management System's allocated order, bound at this
 * door (Family 8, ruling 5): one order across several client
 * accounts, checked before it goes, its legs settled through
 * the client trade door itself. The law stands in
 * routingLine.ts; the doors are bound here, where the prices
 * and the client door stand.
 */
export function executeAllocatedOrder(
  data: LoadedEraData,
  state: GameState,
  companyID: string,
  side: "buy" | "sell",
  totalShares: number,
  clientIds: string[]
): { state: GameState; ok: boolean; message: string } {
  return executeAllocatedClientOrder(
    data,
    state,
    companyID,
    side,
    totalShares,
    clientIds,
    {
      executionOn: (doorState, id, legSide, legShares) => {
        const terms = executionTermsOn(
          data,
          doorState,
          id,
          legSide,
          legShares,
          "floor"
        );
        if (!terms || terms.refusal) return null;
        const quote = getTapePriceQuoteOnDate(data, id, doorState.currentDate);
        if (!quote) return null;
        const { cents } = houseCommissionOn(
          quote.count,
          legShares,
          quote.unit,
          doorState.currentDate,
          doorState.commissionRatePercent ?? 100
        );
        return { principalCents: terms.principalCents, commissionCents: cents };
      },
      placeKeyClientTrade: (doorState, clientId, id, legSide, legShares) =>
        placeKeyClientTrade(data, doorState, clientId, id, legSide, legShares),
    }
  );
}

/* ==================== THE TAPE'S LAG (Tech Remedy Family 2; Gregory's ruling, Dec 29, 2026) ==================== */

/**
 * Whether the paper tape runs late on a morning: the crowded
 * weeks of the 1929 break — the game's own crash window, the
 * standing Saturdays of October 26 through November 30, 1929 —
 * and never on or after the black-box conversion morning
 * (January 1, 1930), which retires the lag for every crowded
 * day after it, the later panics included. Outside the window
 * the tape stands current and this reads false.
 */
export function isTapeLateOn(date: string): boolean {
  return isCrashPeriod(date) && date < TICKER_BLACK_BOX_CONVERSION_DATE;
}

/**
 * The quotation the tape has actually printed by a morning:
 * on a current morning, the floor's own standing entire; on a
 * late morning, the last printed standing — the point the tape
 * had reached before the floor's latest — because that is the
 * only quotation this desk has seen. Where nothing has printed
 * before the floor's first point, no tape quotation stands.
 * Every trade door reads this quote, so an order worked in a
 * late week fills at the printed figure, as the ruling seats
 * it; the books' valuations keep reading the floor's standing
 * through getPriceQuoteOnDate, as they always have.
 */
export function getTapePriceQuoteOnDate(
  data: LoadedEraData,
  companyID: string,
  date: string,
  allowDelistedLookup = false
): { count: number; unit: PriceUnit } | null {
  const floor = getPriceQuoteOnDate(
    data,
    companyID,
    date,
    allowDelistedLookup
  );
  if (floor === null || !isTapeLateOn(date)) return floor;
  const history = getVisiblePriceHistory(data, companyID, date);
  if (history.length < 2) return null;
  const printed = history[history.length - 2]!;
  const point = (data.seriesById[companyID] ?? []).find(
    (pt) => dateObjectToIso(pt.date) === printed.date
  );
  return {
    count: printed.close,
    unit: point?.unit ?? getPackPriceUnit(data),
  };
}

/** The tape's printed price count on a date, or null where no printed quotation stands. */
export function getTapePriceOnDate(
  data: LoadedEraData,
  companyID: string,
  date: string
): number | null {
  return getTapePriceQuoteOnDate(data, companyID, date)?.count ?? null;
}

/**
 * The printed standing before the tape's printed price: on a
 * current morning, the ordinary previous standing; on a late
 * morning, the point before the printed one, so the folio's
 * change column reads print against print.
 */
export function getPreviousTapePriceBeforeDate(
  data: LoadedEraData,
  companyID: string,
  date: string
): number | null {
  if (!isTapeLateOn(date)) {
    return getPreviousPriceBeforeDate(data, companyID, date);
  }
  if (getPriceQuoteOnDate(data, companyID, date) === null) return null;
  const history = getVisiblePriceHistory(data, companyID, date);
  if (history.length < 3) return null;
  return history[history.length - 3]!.close;
}

export function getPreviousPriceBeforeDate(
  data: LoadedEraData,
  companyID: string,
  date: string
): number | null {
  const points = data.seriesById[companyID];
  if (!points || points.length === 0) return null;

  let prev: number | null = null;
  for (const pt of points) {
    const d = dateObjectToIso(pt.date);
    if (d < date) {
      prev = pt.closeEighths;
    } else {
      break;
    }
  }
  return prev;
}

/**
 * Strictly era-truthful price history up to and including `currentDate`.
 * Never returns any price point from after `currentDate`.
 */
export function getVisiblePriceHistory(
  data: LoadedEraData,
  companyID: string,
  currentDate: string
): Array<{ date: string; close: number }> {
  const company = data.companiesById[companyID];
  if (!company) return [];
  if (dateObjectToIso(company.listingDate) > currentDate) return [];

  const points = data.seriesById[companyID] ?? [];
  const result: Array<{ date: string; close: number }> = [];
  for (const pt of points) {
    const d = dateObjectToIso(pt.date);
    if (d > currentDate) break;
    result.push({ date: d, close: pt.closeEighths });
  }
  return result;
}

/**
 * Strictly era-truthful list of companies currently trading on `date`.
 */
export function getListedCompanies(
  data: LoadedEraData,
  date: string
): CompanyRecord[] {
  return data.pack.companies.filter(
    (c) => isCompanyTradableOn(c, date) && getPriceOnDate(data, c.id, date) !== null
  );
}

/**
 * Strictly era-truthful company description (`asOf <= currentDate`),
 * returning null if no description is dated on or before `currentDate`.
 */
export function getCompanyDescriptionOnDate(
  data: LoadedEraData,
  companyID: string,
  date: string
): CompanyDescriptionEntry | null {
  const company = data.companiesById[companyID];
  if (!company || dateObjectToIso(company.listingDate) > date) return null;
  const list = data.descriptionsById[companyID];
  if (!list || list.length === 0) return null;

  let best: CompanyDescriptionEntry | null = null;
  for (const entry of list) {
    if (entry.asOf <= date) {
      best = entry;
    } else {
      break;
    }
  }
  return best;
}

/**
 * Strictly era-truthful news items dated on or before `currentDate`.
 */
export function getPublishedNews(
  data: LoadedEraData,
  currentDate: string
): Array<NewsItem & { isoDate: string }> {
  const items: Array<NewsItem & { isoDate: string }> = [];
  for (const item of data.news.items) {
    const isoDate = dateObjectToIso(item.date);
    if (isoDate <= currentDate) {
      items.push({ ...item, isoDate });
    }
  }
  items.sort((a, b) => b.isoDate.localeCompare(a.isoDate));
  return items;
}

/** Whether the Dow Jones Broad Tape stands in the office: the news wire taken and standing in the technology book. */
export function broadTapeHeld(state: GameState): boolean {
  return techHoldingFor(state.techTree, "dow-jones-broad-tape") !== null;
}

/**
 * The Morning Paper's dispatches as this desk receives them
 * (Tech Remedy Family 2; Gregory's ruling, Dec 29, 2026):
 * with the Broad Tape standing, the paper carries the full
 * wire — every dispatch in its depth, as the packs carry it.
 * Without the tape, the paper carries the headlines alone;
 * the firm's own reporting (the week's notices, the Exchange
 * Bulletins, the standings) stands apart from the wire and
 * prints entire either way.
 */
export function getPaperDispatches(
  data: LoadedEraData,
  state: GameState
): Array<NewsItem & { isoDate: string }> {
  const items = getPublishedNews(data, state.currentDate);
  if (broadTapeHeld(state)) return items;
  return items.map((item) => ({ ...item, body: "" }));
}

export function getActivePackEvents(
  data: LoadedEraData,
  currentDate: string
): Array<MarketEventRecord & { isoDate: string }> {
  return data.pack.events
    .map((ev) => ({ ...ev, isoDate: dateObjectToIso(ev.date) }))
    .filter((ev) => ev.isoDate <= currentDate)
    .sort((a, b) => b.isoDate.localeCompare(a.isoDate));
}

export function isCrashPeriod(date: string): boolean {
  return date >= "1929-10-26" && date <= "1929-11-30";
}

export function getMarketMood(date: string): MarketMood {
  if (date === "1926-01-02") return "Opening Week";
  if (isCrashPeriod(date)) return "Exchange Panic";
  if (date >= "1933-03-04" && date <= "1933-03-25") return "Bank Holiday";
  if (date >= "1932-06-18" && date <= "1932-08-27") return "Depression Low";
  if (date >= "1928-01-01" && date < "1929-10-26") return "Bull Market";
  // The later eras' panic mornings stand on their own packs'
  // event records (Step 4 — Era Progression): the October break
  // of 1987, the deepening financial crisis of October 2008, and
  // the pandemic crash of March 2020 each read as the panic they
  // were, in a window around the pack's own event date. The mood
  // is atmosphere only — the events themselves pause the clock
  // from the packs — and the windows are named here as this
  // build's judgment, not as record.
  if (date >= "1987-10-17" && date <= "1987-10-31") return "Exchange Panic";
  if (date >= "2008-10-04" && date <= "2008-10-25") return "Exchange Panic";
  if (date >= "2020-03-07" && date <= "2020-03-28") return "Exchange Panic";
  if (date >= "1934-01-01" && date < "1937-01-01") return "Measured Recovery";
  return "Steady Tape";
}

export function getHoldingsMarketValueCents(
  data: LoadedEraData,
  holdings: Record<string, HoldingPosition>,
  date: string
): number {
  let total = 0;
  for (const [companyID, pos] of Object.entries(holdings)) {
    if (pos.shares <= 0) continue;
    const quote = getPriceQuoteOnDate(data, companyID, date);
    if (quote === null) continue;
    total += settleWholeTransactionCents(quote.count, pos.shares, quote.unit);
  }
  return total;
}

export function getNetWorthCents(data: LoadedEraData, state: GameState): number {
  const holdingsValue = getHoldingsMarketValueCents(
    data,
    state.holdings,
    state.currentDate
  );
  const openFirmOfferingsValue = (state.newIssuesBook?.decisions ?? []).reduce(
    (sum, dec) =>
      dec.bookKey === "firm" && dec.action === "taken" && !dec.settled
        ? sum + dec.standingValueCents
        : sum,
    0
  );
  const openVentureHoldingsValue = (state.ventureBook?.holdings ?? []).reduce(
    (sum, h) =>
      h.closed && !h.settled
        ? sum + Math.max(0, h.standingValueCents - h.owingCents)
        : sum,
    0
  );
  // The firm's fund book stands in its worth at its computed
  // standings (bug sweep, Dec 28, 2026).
  const etfHoldingsValue = getFirmEtfHoldingsValueCents(
    data,
    state,
    state.currentDate
  );
  return (
    state.cashCents +
    holdingsValue +
    openFirmOfferingsValue +
    openVentureHoldingsValue +
    etfHoldingsValue
  );
}

/* ==================== ERA CLOSE (Step 5 — Era Close) ==================== */

/**
 * Seats an era's opening baseline from a living state (Step 5 —
 * Era Close): the founding seats it in createNewGame's own terms,
 * each changeover seats the incoming era's from the same state the
 * closing era's card froze from, a Begin Again checkpoint seats the
 * new book's at its founding, and a save written before this step
 * seats one fresh at its standing date. Because the closing card
 * and the next baseline read the one state, the eras tile exactly:
 * an era's closing net worth is the next era's opening net worth,
 * and the era figures sum to the century's.
 */
export function seatEraBaseline(
  data: LoadedEraData,
  state: GameState
): EraBaseline {
  const holdingsCostBasisCents = Object.values(state.holdings).reduce(
    (sum, pos) => sum + pos.totalCostBasisCents,
    0
  );
  return {
    era: eraNumberOnDate(data, state.currentDate),
    openingDate: state.currentDate,
    cashCents: state.cashCents,
    holdingsValueCents: getHoldingsMarketValueCents(
      data,
      state.holdings,
      state.currentDate
    ),
    holdingsCostBasisCents,
    netWorthCents: getNetWorthCents(data, state),
    realizedGainsCents: state.cumulativeRealizedGainsCents ?? 0,
    dividendsReceivedCents: state.cumulativeDividendsCents ?? 0,
    clientCommissionsEarnedCents: state.cumulativeClientCommissionsCents ?? 0,
    ventureFeesCollectedCents:
      state.ventureBook?.cumulativeFeesCollectedCents ?? 0,
    ventureOutcomesSettledCents:
      state.ventureBook?.cumulativeOutcomesSettledCents ?? 0,
    pooled: {
      clientCount: state.clientBook.pooled.clientCount,
      fundsCents: state.clientBook.pooled.combinedFundsCents,
      standing: state.clientBook.pooled.standing,
    },
  };
}

/**
 * Reads the benchmark standing an era's card carries, from the
 * loaded data's own benchmark series (Step 5 — Era Close): the
 * last level standing on or before the era's opening morning
 * against the last level standing on or before its closing
 * morning. Where the packs carry no benchmark series — the
 * standing of all nine trial packs — the reading is null and the
 * card states the comparison the data supports: none stands, and
 * the firm's own growth stands as the measure. No benchmark is
 * ever invented, and no other data set's series is read across
 * the founding selection's wall (Decisions 136 and 137).
 */
export function readBenchmarkStanding(
  data: LoadedEraData,
  openingDate: string,
  closingDate: string
): BenchmarkStanding | null {
  const series = data.benchmarkSeries ?? null;
  if (!series || series.points.length === 0) return null;
  const sorted = [...series.points].sort((a, b) =>
    a.date.localeCompare(b.date)
  );
  let opening: number | null = null;
  let closing: number | null = null;
  for (const point of sorted) {
    if (point.date <= openingDate) opening = point.levelHundredths;
    if (point.date <= closingDate) closing = point.levelHundredths;
  }
  if (opening === null || closing === null) return null;
  return {
    name: series.name,
    openingLevelHundredths: opening,
    closingLevelHundredths: closing,
  };
}

/**
 * Computes an era's closing record from a living state and its
 * standing baseline (Step 5 — Era Close). Every figure is the
 * engine's own ledger read two ways: the closing state itself, and
 * the difference of the lifetime counters against the baseline's.
 * The judgment window runs from the baseline's opening morning
 * through the era's own last morning, so a judgment landing on a
 * changeover morning counts in the era it opens, never in the era
 * it closes — the boundary morning belongs to the new era entire.
 */
export function computeEraClose(
  data: LoadedEraData,
  state: GameState,
  options: {
    era: number;
    closingDate: string;
    closedByJudgment: boolean;
    judgmentDate: string | null;
    /**
     * The assistant changeover standing at this close (Step 13 —
     * Character Life), where the close is a changeover: the
     * departed assistant and her title at the close, and the
     * successor's name, frozen into the record with the era.
     */
    succession?: {
      departedAssistantName: string;
      departedAssistantRoleTitle: string;
      successorAssistantName: string;
    };
  }
): EraCloseRecord {
  const baseline = state.eraBaseline;
  const segment = data.eraSegments.find((s) => s.era === options.era);
  const windowEnd = options.closedByJudgment
    ? (options.judgmentDate ?? options.closingDate)
    : (segment?.lastDate ?? options.closingDate);

  const closingHoldingsValueCents = getHoldingsMarketValueCents(
    data,
    state.holdings,
    state.currentDate
  );
  const closingCostBasisCents = Object.values(state.holdings).reduce(
    (sum, pos) => sum + pos.totalCostBasisCents,
    0
  );
  const ventureStandingValueCents = (
    state.ventureBook?.holdings ?? []
  ).reduce(
    (sum, h) =>
      h.closed && !h.settled
        ? sum + Math.max(0, h.standingValueCents - h.owingCents)
        : sum,
    0
  );

  const inWindow = (date: string) =>
    date >= baseline.openingDate && date <= windowEnd;
  let judgmentsInEra = 0;
  let carryOnsInEra = 0;
  for (const event of state.bankruptcy?.events ?? []) {
    if (inWindow(event.judgment.judgedOn)) {
      judgmentsInEra += 1;
      if (event.road === "carryOn") carryOnsInEra += 1;
    }
  }
  const pending = state.bankruptcy?.pendingJudgment ?? null;
  if (pending && inWindow(pending.judgedOn)) {
    judgmentsInEra += 1;
  }

  const rosterName = (id: string) =>
    data.clientRoster.clients.find((c) => c.id === id)?.name ?? id;
  const keyClientsOpenedNames: string[] = [];
  const keyClientsClosedNames: string[] = [];
  for (const account of state.clientBook.keyClients) {
    if (
      account.joinedDate > baseline.openingDate &&
      account.joinedDate <= windowEnd
    ) {
      keyClientsOpenedNames.push(rosterName(account.id));
    }
    if (
      account.closedDate !== null &&
      account.closedDate > baseline.openingDate &&
      account.closedDate <= windowEnd
    ) {
      keyClientsClosedNames.push(rosterName(account.id));
    }
  }

  return {
    era: options.era,
    spanFirstDate: segment?.firstDate ?? baseline.openingDate,
    spanLastDate: segment?.lastDate ?? options.closingDate,
    openingDate: baseline.openingDate,
    closingDate: options.closingDate,
    closedByJudgment: options.closedByJudgment,
    judgmentDate: options.judgmentDate,
    openingCashCents: baseline.cashCents,
    closingCashCents: state.cashCents,
    openingHoldingsValueCents: baseline.holdingsValueCents,
    closingHoldingsValueCents,
    openingNetWorthCents: baseline.netWorthCents,
    closingNetWorthCents: getNetWorthCents(data, state),
    realizedGainsCents:
      (state.cumulativeRealizedGainsCents ?? 0) - baseline.realizedGainsCents,
    unrealizedGainAtCloseCents:
      closingHoldingsValueCents - closingCostBasisCents,
    dividendsReceivedCents:
      (state.cumulativeDividendsCents ?? 0) -
      baseline.dividendsReceivedCents,
    clientCommissionsEarnedCents:
      (state.cumulativeClientCommissionsCents ?? 0) -
      baseline.clientCommissionsEarnedCents,
    ventureFeesCollectedCents:
      (state.ventureBook?.cumulativeFeesCollectedCents ?? 0) -
      baseline.ventureFeesCollectedCents,
    ventureOutcomesSettledCents:
      (state.ventureBook?.cumulativeOutcomesSettledCents ?? 0) -
      baseline.ventureOutcomesSettledCents,
    ventureStandingValueCents,
    pooledAtOpen: { ...baseline.pooled },
    pooledAtClose: {
      clientCount: state.clientBook.pooled.clientCount,
      fundsCents: state.clientBook.pooled.combinedFundsCents,
      standing: state.clientBook.pooled.standing,
    },
    keyClientsOpenedNames,
    keyClientsClosedNames,
    judgmentsInEra,
    carryOnsInEra,
    // The House standing's count, frozen with the record
    // (Step 7): the roster as the era's close leaves it.
    brokerCountAtClose: rosterOf(state).brokers.length,
    // The era's figured annual statement (the Bookkeeping
    // Machines remedy; Gregory's ruling, Dec 29, 2026), frozen
    // with the record from the bookkeeping book as the close
    // leaves it: standing where the era's statement machine
    // stood and the era's books foot, withheld where an entry
    // of the era's months stands posted in error, and
    // hand-figured where no statement machine stood.
    figuredStatement: figuredStatementForClose(state, options.era),
    // The circle's close, frozen with the record (Step 8 —
    // Social Books): the warmth the era hands on, read from the
    // living circle at the freeze, and the closing era's met
    // members with their final regards — so the card's Circle
    // line reads the built machinery entire, and a record frozen
    // before this step, carrying neither field, keeps the Step 5
    // plain statement.
    circleWarmthAtClose: state.circle
      ? circleWarmthHandedOn(state.circle)
      : null,
    circleMembersAtClose: state.circle
      ? state.circle.members
          .filter((m) => m.era === options.era)
          .map((m) => ({
            name: circleInvestorById(data, m.investorId)?.name ?? m.investorId,
            regard: m.account.standing,
            departed: m.account.closedDate !== null,
          }))
      : [],
    benchmark: readBenchmarkStanding(
      data,
      baseline.openingDate,
      options.closingDate
    ),
    // The assistant changeover, frozen with the record where the
    // caller carries one (Step 13 — Character Life).
    ...(options.succession
      ? {
          departedAssistantName: options.succession.departedAssistantName,
          departedAssistantRoleTitle:
            options.succession.departedAssistantRoleTitle,
          successorAssistantName: options.succession.successorAssistantName,
        }
      : {}),
  };
}

/**
 * Freezes an era's record onto a state (Step 5 — Era Close).
 * Returns null where a record for the same era already stands
 * frozen at the same closing morning, so no close is ever taken
 * twice — a judgment resolved at the century's close, where the
 * final era already stands frozen, adds no second card.
 */
export function freezeEraClose(
  data: LoadedEraData,
  state: GameState,
  options: {
    era: number;
    closingDate: string;
    closedByJudgment: boolean;
    judgmentDate: string | null;
    succession?: {
      departedAssistantName: string;
      departedAssistantRoleTitle: string;
      successorAssistantName: string;
    };
  }
): { state: GameState; record: EraCloseRecord } | null {
  const already = (state.eraCloseRecords ?? []).some(
    (r) => r.era === options.era && r.closingDate === options.closingDate
  );
  if (already) return null;
  const record = computeEraClose(data, state, options);
  return {
    state: {
      ...state,
      eraCloseRecords: [...(state.eraCloseRecords ?? []), record],
    },
    record,
  };
}

export function createNewGame(
  data: LoadedEraData,
  options: {
    firmName: string;
    tier: StartingTier;
    broker: BrokerAppearance;
    assistantId: AssistantId;
    /** The founding data-set selection (Decision 257); the Invented Century stands where the founding screen does not say otherwise. */
    dataSetId?: DataSetId;
    /**
     * The morning the new book opens on. The founding morning of
     * the data set stands where none is given; the Begin Again
     * road gives the current era's checkpoint — the first morning
     * of the era the judgment fell in (Step 4 — Era Progression).
     */
    openingDate?: string;
    /**
     * The founding's rival houses (Step 8 — Social Books;
     * Decision 23): none, or one through ten, dealt from the
     * founding era's own register. None stands where the founding
     * does not say otherwise.
     */
    rivalCount?: number;
    /**
     * The founding's created people (Step 13 — Character Life;
     * Decisions 15, 35): the head broker and the assistant as
     * the design page created them. A founding that creates
     * neither stands on the standing views' people, as every
     * founding before this step did.
     */
    headBroker?: CharacterCustomization;
    assistant?: CharacterCustomization;
  }
): GameState {
  const firstDate = options.openingDate ?? data.dates[0] ?? "1926-01-02";
  const openingIndex = Math.max(0, data.dates.indexOf(firstDate));
  const cleanName = options.firmName.trim() || "Varnum & Company";
  const startingCash = TIER_CONFIG[options.tier].startingCashCents;
  const atFounding = firstDate === (data.dates[0] ?? "1926-01-02");
  const seededBook = seedClientBook(
    data.clientRoster,
    options.tier,
    firstDate,
    !atFounding
  );
  const listedCount = getListedCompanies(data, firstDate).length;

  const founded: GameState = {
    schemaVersion: 1,
    dataSetId: options.dataSetId ?? "invented-century",
    // The pack sequence the save carries (Decision 253, its
    // letter): the founding morning's own sequence — the one
    // pack the chain has loaded as the book opens, or the
    // checkpoint era's run of packs where Begin Again opens
    // the new book deeper in the century.
    packSequence: packSequenceForDate(data, firstDate),
    commissionRatePercent: 100,
    firmName: cleanName,
    tier: options.tier,
    startingCashCents: startingCash,
    broker: { ...options.broker },
    assistantId: options.assistantId,
    // The character book (Step 13 — Character Life): the created
    // people where the founding created them, the standing
    // views' people where it did not; the assistant's sprite
    // seat follows the created assistant's preset where she was
    // created (see below), the founding's chosen seat otherwise.
    characters: createCharacterLife({
      openingYear: Number(firstDate.slice(0, 4)) || 1926,
      brokerAppearance: options.broker,
      assistantId: options.assistantId,
      headBroker: options.headBroker,
      assistant: options.assistant,
    }),
    dateIndex: openingIndex,
    currentDate: firstDate,
    previousDate: firstDate,
    stepMode: "weekly",
    cashCents: startingCash,
    holdings: {},
    history: [
      {
        id: "open-firm",
        date: firstDate,
        category: "event",
        summary: `${cleanName} opened its doors under the ${options.tier} tier with ${formatMoney(startingCash)} capital.`,
        cashDeltaCents: startingCash,
      },
    ],
    weekNotices: [
      {
        date: firstDate,
        kind: "event",
        text: `${listedCount} listed companies open on the quotation board for ${formatDateMedium(firstDate)}.`,
      },
    ],
    carriedActNotices: [],
    cumulativeDividendsCents: 0,
    cumulativeCommissionsPaidCents: 0,
    cumulativeSalariesPaidCents: 0,
    cumulativeClientCommissionsCents: 0,
    // The roster (Step 7 — Staffing and Broker Pay): the head
    // broker alone at the founding, his line clean.
    staffing: createStaffingState(firstDate),
    // The capacity judgment's clock (Decision 34): the founding
    // month seats silently, so the firm is judged first at the
    // turning of the next month, on the book as it then stands.
    lastCapacityMonthKey: firstDate.slice(0, 7),
    // The brokers' work's clock (Decision 262): no morning
    // stands worked at the founding — the first week's step
    // works the first week's books.
    lastBrokerWorkDate: null,
    // The standing guard's clock (Family 11 of the tech-remedy
    // walk): no morning stands read at the founding — the
    // first week's step reads the first week's morning.
    lastSecurityAttemptDate: null,
    // The routing line's books (Family 8): no standing
    // instruction stands at the founding — the machine works
    // only what the player sets — and no morning stands worked
    // by it.
    standingInstructions: [],
    lastInstructionWorkDate: null,
    // The staff market's clock (Gregory's directive, Dec 29,
    // 2026): no morning stands read at the founding — the
    // first week's step reads the first week's market.
    lastStaffMarketDate: null,
    // The Back Office book (Tech Remedy Family 10): empty at
    // the founding — no backlog stands over, no examination
    // has stood, and no fine stands owing.
    backOffice: createEmptyBackOfficeState(),
    // The bookkeeping book (the Bookkeeping Machines remedy;
    // Gregory's ruling, Dec 29, 2026): the founding month seats
    // silently, as the capacity judgment's does, so the first
    // closing figures the first full month at its turning.
    bookkeeping: createEmptyBookkeepingState(firstDate),
    tradesSettled: 0,
    transLuxOwned: false,
    transLuxLeasedSince: null,
    fixtures: createEmptyFixtureState(firstDate),
    techTree: createEmptyTechTreeState(),
    radioOwned: false,
    radioPurchasedDate: null,
    clientBook: {
      ...seededBook,
      era: eraNumberOnDate(data, firstDate),
    },
    // The social books (Step 8 — Social Books): the circle opens
    // fresh on the founding morning of the standing era, no warmth
    // carried in; the street is dealt at the founding from that
    // era's own register, at the count the founding chose, under
    // the firm's seed — the variation hash of its name, the same
    // seed the staffing board derives (firmSeedFor reads the name
    // alone, and the name stands settled above).
    circle: createEmptyCircleBook(
      eraNumberOnDate(data, firstDate),
      firstDate,
      null
    ),
    rivals: seatRivals(
      rivalRosterForEra(data, eraNumberOnDate(data, firstDate)),
      variationHash(cleanName).toString(),
      options.rivalCount ?? 0,
      firstDate,
      false
    ),
    newIssuesBook: createEmptyNewIssuesBook(firstDate),
    ventureBook: createEmptyVentureBook(firstDate),
    // The instruments book (Step 10 — Instruments): no contract
    // standing and no fund held at the founding — the desks open
    // on their own mornings, decades into the run.
    instruments: createEmptyInstrumentsState(),
    lastPaperReadDate: null,
    seenEvents: [],
    bankruptcy: createEmptyBankruptcyState(),
    cumulativeRealizedGainsCents: 0,
    // The founding baseline (Step 5 — Era Close): the new book
    // opens with the tier's capital in cash, no holdings, no
    // ventures, and the seeded Client Book standing as seeded —
    // every figure the general seating reads from a living state
    // reads exactly this on the founding morning.
    eraBaseline: {
      era: eraNumberOnDate(data, firstDate),
      openingDate: firstDate,
      cashCents: startingCash,
      holdingsValueCents: 0,
      holdingsCostBasisCents: 0,
      netWorthCents: startingCash,
      realizedGainsCents: 0,
      dividendsReceivedCents: 0,
      clientCommissionsEarnedCents: 0,
      ventureFeesCollectedCents: 0,
      ventureOutcomesSettledCents: 0,
      pooled: {
        clientCount: seededBook.pooled.clientCount,
        fundsCents: seededBook.pooled.combinedFundsCents,
        standing: seededBook.pooled.standing,
      },
    },
    eraCloseRecords: [],
    eraComplete: false,
  };

  if (options.assistant) {
    // The created assistant's sprite seat follows her preset:
    // the seat her preset's place in the creator's row deals
    // (Step 13 — Character Life). The scene reads the seat; the
    // character herself is the book's.
    const presetIndex = CHARACTER_PRESETS.indexOf(
      presetForCharacter(options.assistant)
    );
    const seats: AssistantId[] = ["mabel", "elias", "clara"];
    founded.assistantId = seats[Math.max(0, presetIndex) % 3]!;
  }

  return founded;
}

export function previewFirmTrade(
  data: LoadedEraData,
  state: GameState,
  companyID: string,
  side: "buy" | "sell",
  shares: number,
  route: OrderRoute = "floor"
): TradePreview {
  const company = data.companiesById[companyID];

  if (!company || !isCompanyTradableOn(company, state.currentDate)) {
    return {
      companyID,
      side,
      shares,
      priceCount: 0,
      principalCents: 0,
      commissionCents: 0,
      commissionRateLabel: "Not quoted",
      netCashDeltaCents: 0,
      valid: false,
      reason: "That company is not listed on the board today.",
    };
  }

  const priceQuote = getTapePriceQuoteOnDate(data, companyID, state.currentDate);
  if (priceQuote === null) {
    return {
      companyID,
      side,
      shares,
      priceCount: 0,
      principalCents: 0,
      commissionCents: 0,
      commissionRateLabel: "Unpriced",
      netCashDeltaCents: 0,
      valid: false,
      reason: "No verified quotation stands for this company today.",
    };
  }
  const priceCount = priceQuote.count;
  const unit = priceQuote.unit;

  if (!Number.isInteger(shares) || shares <= 0) {
    return {
      companyID,
      side,
      shares: 0,
      priceCount,
      principalCents: 0,
      commissionCents: 0,
      commissionRateLabel: "Minimum 1 share",
      netCashDeltaCents: 0,
      valid: false,
      reason: "Enter a whole number of shares greater than zero.",
    };
  }

  const principalCents = settleWholeTransactionCents(priceCount, shares, unit);
  const { cents: commissionCents, rateLabel } = houseCommissionOn(
    priceCount,
    shares,
    unit,
    state.currentDate,
    state.commissionRatePercent ?? 100
  );

  // The execution standing (Family 8 — the Routing Line): the
  // principal this order fills at, read on the road it travels.
  // The commission stands on the standing count, as it always
  // has — the Exchange's commission reads the standing, not the
  // fill. A road the order may not travel refuses it here, on
  // its face, before any figure is struck.
  const terms = executionTermsOn(data, state, companyID, side, shares, route);
  if (terms?.refusal) {
    return {
      companyID,
      side,
      shares,
      priceCount,
      principalCents,
      commissionCents,
      commissionRateLabel: rateLabel,
      netCashDeltaCents: 0,
      valid: false,
      reason: terms.refusal,
      executionNote: null,
    };
  }
  const executionPrincipalCents = terms ? terms.principalCents : principalCents;
  const executionNote = terms?.faceNote ?? null;

  if (side === "buy") {
    const totalCost = executionPrincipalCents + commissionCents;
    const valid = state.cashCents >= totalCost && !judgmentStands(state);
    return {
      companyID,
      side,
      shares,
      priceCount,
      principalCents: executionPrincipalCents,
      commissionCents,
      commissionRateLabel: rateLabel,
      netCashDeltaCents: -totalCost,
      valid,
      reason: valid
        ? null
        : judgmentStands(state)
          ? "A judgment stands against the firm, and the choice of roads comes before any order."
          : "The cashier cannot clear an order above cash on hand.",
      executionNote,
    };
  }

  const held = state.holdings[companyID]?.shares ?? 0;
  const netProceeds = executionPrincipalCents - commissionCents;
  const valid = held >= shares && !judgmentStands(state);
  return {
    companyID,
    side,
    shares,
    priceCount,
    principalCents: executionPrincipalCents,
    commissionCents,
    commissionRateLabel: rateLabel,
    netCashDeltaCents: netProceeds,
    valid,
    reason: valid
      ? null
      : judgmentStands(state)
        ? "A judgment stands against the firm, and the choice of roads comes before any order."
        : "The ledger holds fewer shares than that order requests.",
    executionNote,
  };
}

export function getMaxAffordableShares(
  data: LoadedEraData,
  state: GameState,
  companyID: string
): number {
  const priceQuote = getTapePriceQuoteOnDate(data, companyID, state.currentDate);
  if (priceQuote === null || priceQuote.count <= 0 || state.cashCents <= 0)
    return 0;
  const priceCount = priceQuote.count;
  const unit = priceQuote.unit;

  // Upper bound without commission
  const roughPerShareCents = Math.max(
    1,
    Math.floor((priceCount * unitEighthsOfCent(unit)) / 8)
  );
  let hi = Math.floor(state.cashCents / roughPerShareCents) + 1;
  let lo = 0;
  while (lo < hi) {
    const mid = Math.ceil((lo + hi) / 2);
    const preview = previewFirmTrade(data, state, companyID, "buy", mid);
    if (preview.valid) {
      lo = mid;
    } else {
      hi = mid - 1;
    }
  }
  return lo;
}

export function executeFirmTrade(
  data: LoadedEraData,
  state: GameState,
  companyID: string,
  side: "buy" | "sell",
  shares: number,
  route: OrderRoute = "floor"
): { state: GameState; ok: boolean; message: string } {
  const preview = previewFirmTrade(data, state, companyID, side, shares, route);
  if (!preview.valid) {
    return {
      state,
      ok: false,
      message: preview.reason ?? "The order could not be settled.",
    };
  }

  const company = data.companiesById[companyID];
  const label = company?.eraAbbreviation ?? company?.name ?? companyID;
  const executedQuote = getTapePriceQuoteOnDate(
    data,
    companyID,
    state.currentDate
  );
  const priceDisplay = formatQuotationOnDate(
    preview.priceCount,
    executedQuote?.unit ?? getPackPriceUnit(data),
    state.currentDate,
    false
  );

  const nextHoldings: Record<string, HoldingPosition> = {};
  for (const [k, v] of Object.entries(state.holdings)) {
    nextHoldings[k] = { ...v };
  }

  const current = nextHoldings[companyID] ?? {
    shares: 0,
    totalCostBasisCents: 0,
  };

  let entrySummary: string;
  let realizedThisTradeCents = 0;
  if (side === "buy") {
    current.shares += shares;
    current.totalCostBasisCents +=
      preview.principalCents + preview.commissionCents;
    nextHoldings[companyID] = current;
    entrySummary = `Bought ${shares} ${label} at ${priceDisplay} (commission ${formatMoney(preview.commissionCents)}).`;
  } else {
    // Proportional cost basis removal (round-half-up)
    const basisRemoved = Math.floor(
      (current.totalCostBasisCents * shares * 2 + current.shares) /
        (current.shares * 2)
    );
    const realized =
      preview.principalCents - preview.commissionCents - basisRemoved;
    realizedThisTradeCents = realized;
    current.shares -= shares;
    current.totalCostBasisCents -= basisRemoved;
    if (current.shares <= 0) {
      delete nextHoldings[companyID];
    } else {
      nextHoldings[companyID] = current;
    }
    const gainNote =
      realized >= 0
        ? `realized gain ${formatMoney(realized)}`
        : `realized loss ${formatMoney(Math.abs(realized))}`;
    entrySummary = `Sold ${shares} ${label} at ${priceDisplay} (commission ${formatMoney(preview.commissionCents)}; ${gainNote}).`;
  }

  // The execution standing's words ride on the trade's own
  // record (Family 8 — the Routing Line): a fill away from the
  // standing is named where it settled, never left silent in
  // the figures.
  const settledTerms = executionTermsOn(
    data,
    state,
    companyID,
    side,
    shares,
    route
  );
  if (settledTerms?.note) {
    entrySummary = `${entrySummary} ${settledTerms.note}`;
  }

  const entry: LedgerEntry = {
    id: `trade-${state.currentDate}-${state.tradesSettled + 1}`,
    date: state.currentDate,
    category: "trade",
    summary: entrySummary,
    cashDeltaCents: preview.netCashDeltaCents,
  };

  const nextState: GameState = {
    ...state,
    cashCents: state.cashCents + preview.netCashDeltaCents,
    holdings: nextHoldings,
    history: [entry, ...state.history],
    cumulativeCommissionsPaidCents:
      state.cumulativeCommissionsPaidCents + preview.commissionCents,
    cumulativeRealizedGainsCents:
      (state.cumulativeRealizedGainsCents ?? 0) + realizedThisTradeCents,
    tradesSettled: state.tradesSettled + 1,
  };

  return {
    state: nextState,
    ok: true,
    message: `Order settled in the firm ledger: ${entrySummary}`,
  };
}

/**
 * The tree book seated where a state carries none (Step 6): the
 * two Era 1 roads below serve states written before the tree
 * stood, and they read and write the book like every other road
 * — a state without one seats its book from its older fixture
 * fields first, so the book governs from the first touch.
 */
function withTreeBookSeated(state: GameState): GameState {
  return state.techTree
    ? state
    : { ...state, techTree: seatTechTreeFromLegacyFields(state) };
}

export function isTransLuxAvailable(state: GameState): boolean {
  const node = techNodeById("trans-lux");
  if (!node) return false;
  // Neither node these two roads serve carries the size measure
  // (their register entries read zero), so the standing never
  // turns on the net-worth figure passed here; the Supply
  // Catalog's own road passes the firm's true net worth.
  return (
    techNodeStanding(withTreeBookSeated(state), node, state.cashCents)
      .kind === "takable"
  );
}

/**
 * Takes the Trans-Lux projection service on its lease (Step 3 —
 * Fixture Economics; Decision 107): $50.00 a month, settled with
 * the monthly fixture leases. A lease charges nothing on the day
 * it is taken (Decision 192's form for the catalog's leases): no
 * cash moves here, and the first rent falls due at the first
 * monthly settlement a whole month after the taking. The $1,200
 * purchase the demo carried stands removed entire. Since Step 6
 * the taking runs on the Technology Tree's own road — the
 * service stands in the register as the 'trans-lux' node, at the
 * register's terms entire — and this road carries its settled
 * words onto that road.
 */
export function leaseTransLux(state: GameState): {
  state: GameState;
  ok: boolean;
  message: string;
} {
  const result = takeTechNode(
    withTreeBookSeated(state),
    "trans-lux",
    state.cashCents,
    {
      entryId: `tech-translux-lease-${state.currentDate}`,
      summary: `Took the Trans-Lux projection service on its lease of ${formatMoney(TRANS_LUX_LEASE_CENTS)} a month. Nothing was charged on the day of the taking; the rent falls due with the monthly settlements.`,
      noticeText:
        "The Trans-Lux projection service now illuminates the upper wall with live quotations, on its lease of $50.00 a month.",
      message:
        "The Trans-Lux projection service stands on the wall under its lease of $50.00 a month.",
      refusalMessages: {
        held: "The Trans-Lux projection service already stands on the wall under its lease.",
        notYetOfDate:
          "The Trans-Lux projection service is not available in the supply catalog until 1927.",
      },
    }
  );
  return { state: result.state, ok: result.ok, message: result.message };
}

/**
 * Ends the Trans-Lux lease (Decision 193 — leases are returnable,
 * purchases are permanent): the fixture leaves the room, the rent
 * stops from the next month, and no month paid stands repaid.
 * Whole months already settled while the lease stood stay
 * settled; the month standing open at the return is never
 * charged.
 */
export function returnTransLuxLease(state: GameState): {
  state: GameState;
  ok: boolean;
  message: string;
} {
  const seated = withTreeBookSeated(state);
  if (!seated.transLuxOwned) {
    return {
      state,
      ok: false,
      message: "No Trans-Lux lease stands to return.",
    };
  }
  const result = returnTechNode(seated, "trans-lux", {
    entryId: `tech-translux-return-${state.currentDate}`,
    summary:
      "Returned the Trans-Lux projection service and ended its lease. The rent stops from the next month, and no month paid stands repaid.",
    noticeText:
      "The Trans-Lux projector has gone back to the supply house, and its lease is ended.",
    message:
      "The projector has gone back to the supply house, and the lease is ended.",
  });
  return { state: result.state, ok: result.ok, message: result.message };
}

export function isRadioAvailable(state: GameState): boolean {
  const node = techNodeById("radio-console");
  if (!node) return false;
  return (
    techNodeStanding(withTreeBookSeated(state), node, state.cashCents)
      .kind === "takable"
  );
}

/**
 * Buys the radio console (Decision 107, State 5): $150.00 once —
 * a purchase, not a lease. The Philco Model 15X list price stands
 * for the class of console set. A purchase is permanent
 * (Decision 193): no rent ever falls due on it, and it is never
 * returned.
 */
export function purchaseRadio(state: GameState): {
  state: GameState;
  ok: boolean;
  message: string;
} {
  const result = takeTechNode(
    withTreeBookSeated(state),
    "radio-console",
    state.cashCents,
    {
      entryId: `tech-radio-${state.currentDate}`,
      summary: `Bought the radio console for ${formatMoney(RADIO_PRICE_CENTS)}, a single payment. The set stands in the room from this morning.`,
      noticeText:
        "The radio console stands in the room, bought and paid for at $150.00.",
      message: "The radio console stands in the room, bought and paid for.",
      refusalMessages: {
        held: "The radio console already stands in the room, and a purchase stands permanent.",
        notYetOfDate:
          "The radio console is not available in the supply catalog until 1931.",
        shortOfCash: `The supply house requires ${formatMoney(RADIO_PRICE_CENTS)} cash on delivery.`,
      },
    }
  );
  return { state: result.state, ok: result.ok, message: result.message };
}

/**
 * Applies crossed corporate actions and delistings to a book (firm OR client)
 * between `fromDate` (exclusive) and `toDate` (inclusive).
 */
function applyActionsToBook(
  data: LoadedEraData,
  bookName: "firm" | "client",
  holdingsIn: Record<string, HoldingPosition>,
  cashInCents: number,
  fromDate: string,
  toDate: string
): {
  holdings: Record<string, HoldingPosition>;
  cashCents: number;
  dividendsCents: number;
  realizedGainsCents: number;
  entries: LedgerEntry[];
  notices: WeekNotice[];
} {
  const holdings: Record<string, HoldingPosition> = {};
  for (const [k, v] of Object.entries(holdingsIn)) {
    holdings[k] = { ...v };
  }

  let cashCents = cashInCents;
  let dividendsCents = 0;
  let realizedGainsCents = 0;
  const entries: LedgerEntry[] = [];
  const notices: WeekNotice[] = [];

  // 1. Corporate actions (chronological per company)
  for (const company of data.pack.companies) {
    const actions = data.actionsById[company.id];
    if (!actions || actions.length === 0) continue;

    const label = company.eraAbbreviation ?? company.name;
    for (const action of actions) {
      const actionDate = dateObjectToIso(action.date);
      if (actionDate <= fromDate || actionDate > toDate) continue;

      const pos = holdings[company.id];
      if (!pos || pos.shares <= 0) continue;

      if (
        action.kind === "cashDividend" &&
        action.cashPerShareEighthsOfCent !== null
      ) {
        const payout = settleCashDividendCents(
          action.cashPerShareEighthsOfCent,
          pos.shares
        );
        cashCents += payout;
        dividendsCents += payout;
        const text = `Cash dividend from ${label} on ${pos.shares} shares: ${formatMoney(payout)}.`;
        entries.push({
          id: `${bookName}-div-${company.id}-${actionDate}`,
          date: actionDate,
          category: "dividend",
          summary: text,
          cashDeltaCents: payout,
        });
        if (bookName === "firm") {
          notices.push({ date: actionDate, kind: "dividend", text });
        }
      } else if (
        (action.kind === "split" || action.kind === "stockDividend") &&
        action.ratioNumerator !== null &&
        action.ratioDenominator !== null &&
        action.ratioDenominator > 0
      ) {
        const oldShares = pos.shares;
        const totalNum = oldShares * action.ratioNumerator;
        const newShares = Math.floor(totalNum / action.ratioDenominator);
        const remNum = totalNum % action.ratioDenominator;

        let cashInLieuCents = 0;
        let basisRemoved = 0;
        let realizedGain = 0;

        if (remNum > 0) {
          const quoteOnDate = getPriceQuoteOnDate(
            data,
            company.id,
            actionDate,
            true
          );
          const priceOnDate = quoteOnDate?.count ?? 0;
          const unitEoc = unitEighthsOfCent(
            quoteOnDate?.unit ?? getPackPriceUnit(data)
          );
          cashInLieuCents = Math.floor(
            (remNum * priceOnDate * unitEoc * 2 +
              action.ratioDenominator * 8) /
              (action.ratioDenominator * 16)
          );
          basisRemoved = Math.floor(
            (pos.totalCostBasisCents * remNum * 2 + totalNum) / (totalNum * 2)
          );
          realizedGain = cashInLieuCents - basisRemoved;
          cashCents += cashInLieuCents;
          realizedGainsCents += realizedGain;
          pos.totalCostBasisCents -= basisRemoved;
        }

        pos.shares = newShares;
        if (pos.shares <= 0) {
          delete holdings[company.id];
        } else {
          holdings[company.id] = pos;
        }

        const kindWord =
          action.kind === "split" ? "Stock split" : "Stock dividend";
        const lieuPart =
          remNum > 0
            ? ` Plus ${formatMoney(cashInLieuCents)} cash in lieu (${realizedGain >= 0 ? "gain" : "loss"} ${formatMoney(Math.abs(realizedGain))}).`
            : "";
        const text = `${kindWord} on ${label} (${action.ratioNumerator}:${action.ratioDenominator}): ${oldShares} shares became ${newShares} shares.${lieuPart}`;
        entries.push({
          id: `${bookName}-act-${company.id}-${actionDate}`,
          date: actionDate,
          category: "action",
          summary: text,
          cashDeltaCents: cashInLieuCents,
        });
        if (bookName === "firm") {
          notices.push({ date: actionDate, kind: "action", text });
        }
      } else {
        // rights, externalRights, externalDistribution, merger, nameChange — recorded only
        const text = `Corporate notice for ${label} (${action.kind}): ${action.note || "Recorded on the register."}`;
        entries.push({
          id: `${bookName}-notice-${company.id}-${actionDate}-${action.kind}`,
          date: actionDate,
          category: "action",
          summary: text,
          cashDeltaCents: 0,
        });
        if (bookName === "firm") {
          notices.push({ date: actionDate, kind: "action", text });
        }
      }
    }
  }

  // 2. Delistings crossed between fromDate and toDate
  for (const company of data.pack.companies) {
    if (!company.delisting) continue;
    const delistDate = dateObjectToIso(company.delisting.date);
    if (delistDate <= fromDate || delistDate > toDate) continue;

    const label = company.eraAbbreviation ?? company.name;
    if (company.delisting.cause === "exchangeMove") {
      if (bookName === "firm") {
        notices.push({
          date: delistDate,
          kind: "delisting",
          text: `${label} moved exchanges; holdings remain open and tradable.`,
        });
      }
      continue;
    }

    const pos = holdings[company.id];
    if (pos && pos.shares > 0) {
      const payout = pos.shares * company.delisting.valuePerShareCents;
      const realized = payout - pos.totalCostBasisCents;
      cashCents += payout;
      realizedGainsCents += realized;
      delete holdings[company.id];

      const causeWord =
        company.delisting.cause === "bankruptcy"
          ? "bankruptcy"
          : company.delisting.cause === "mergerOrAcquisition"
            ? "merger settlement"
            : company.delisting.cause;

      const text = `Delisting of ${label} (${causeWord}): ${pos.shares} shares settled at ${formatMoney(company.delisting.valuePerShareCents)} per share for ${formatMoney(payout)} (${realized >= 0 ? "gain" : "loss"} ${formatMoney(Math.abs(realized))}).`;
      entries.push({
        id: `${bookName}-delist-${company.id}-${delistDate}`,
        date: delistDate,
        category: "delisting",
        summary: text,
        cashDeltaCents: payout,
      });
      if (bookName === "firm") {
        notices.push({ date: delistDate, kind: "delisting", text });
      }
    } else if (bookName === "firm") {
      notices.push({
        date: delistDate,
        kind: "delisting",
        text: `${company.name} (${label}) left the quotation board (${company.delisting.cause}).`,
      });
    }
  }

  return {
    holdings,
    cashCents,
    dividendsCents,
    realizedGainsCents,
    entries,
    notices,
  };
}

/**
 * Advances the simulation strictly ONE trading week (one Saturday in the pack).
 */
export function advanceOneWeek(
  data: LoadedEraData,
  state: GameState
): StepResult {
  if (judgmentStands(state)) {
    // A standing judgment is presented before any step can be taken:
    // the choice of roads is the only way forward from it.
    return {
      state,
      weeksStepped: 0,
      pausedByEvent: null,
      newNewsPublished: false,
      enteredEra: null,
      closedEraRecord: null,
    };
  }
  if (state.dateIndex >= data.dates.length - 1) {
    // A state already standing at the data's last morning — a save
    // written before this step among them — takes its final era's
    // close here if the record does not stand yet (Step 5 — Era
    // Close): the card freezes from the standing state, with no
    // boundary invented behind it.
    let standing: GameState = { ...state, eraComplete: true };
    let closedEraRecord: EraCloseRecord | null = null;
    const lastSegment = data.eraSegments[data.eraSegments.length - 1];
    if (
      lastSegment &&
      state.eraBaseline &&
      state.eraBaseline.era === lastSegment.era
    ) {
      const frozen = freezeEraClose(data, standing, {
        era: lastSegment.era,
        closingDate: state.currentDate,
        closedByJudgment: false,
        judgmentDate: null,
      });
      if (frozen) {
        standing = frozen.state;
        closedEraRecord = frozen.record;
      }
    }
    return {
      state: standing,
      weeksStepped: 0,
      pausedByEvent: null,
      newNewsPublished: false,
      enteredEra: null,
      closedEraRecord,
    };
  }

  const fromDate = state.currentDate;
  const nextIndex = state.dateIndex + 1;
  const toDate = data.dates[nextIndex] ?? fromDate;

  const newNotices: WeekNotice[] = [];
  const newFirmEntries: LedgerEntry[] = [];

  // 0. The era changeover (Step 4 — Era Progression; Decision 253:
  // packs chain at changeovers). Where this step crosses into the
  // next era's segment, the incoming pack takes over on its own
  // opening morning — this very morning: its prices, listings,
  // actions, headlines, descriptions, and roster stand readable
  // from here and not one morning earlier, by the chain's own
  // construction. What carries across is the house book entire,
  // exactly as the closing settlements leave it: the cash, the
  // holdings at their cost, the Client Book's accounts and
  // standings (departed faces already stand closed on the book
  // under Decision 90, and stay), and the Venture Desk's open
  // standings at their marks, the carried foreign obligations
  // among them (Ruling R-3; Decisions 181 and 182). The crossing
  // itself moves no cent and settles nothing: the week's ordinary
  // settlements below are the week's, in the new era as in the old.
  const eraFrom = eraNumberOnDate(data, fromDate);
  const eraTo = eraNumberOnDate(data, toDate);
  const enteredEra = eraTo !== eraFrom ? eraTo : null;
  if (enteredEra !== null) {
    // The people turn with the era (Step 13 — Character Life;
    // Decisions 39, 47): the morning's notice names the
    // assistant's happy departure and the new hand's arrival, as
    // the settled record names them; the succession itself is
    // seated on the settled state below, beside the era's close.
    const succession = ASSISTANT_SUCCESSIONS[eraTo];
    const lifeBefore = state.characters ? characterLifeOf(state) : null;
    const peopleText =
      succession && lifeBefore
        ? ` ${lifeBefore.assistant.customization.displayName} ${succession.departureReason}. ${succession.arrivalHeading}: a new assistant takes the desk this morning, and the character design page stands open in the office.`
        : "";
    const changeoverText = `Era ${eraTo} opens this morning, ${formatDateMedium(toDate)}. The house book carries across entire: the cash, the holdings, the Client Book's standings, and the Venture Desk's open standings stand exactly as the closing ledger of Era ${eraFrom} left them.${peopleText}`;
    newNotices.push({ date: toDate, kind: "event", text: changeoverText });
    newFirmEntries.push({
      id: `era-changeover-${eraTo}-${toDate}`,
      date: toDate,
      category: "event",
      summary: changeoverText,
      cashDeltaCents: 0,
    });
  }

  // 0b. The capital rule's announcement (Decision 109, under
  // Decision 42's principle): on the first standing Saturday of
  // the autumn of 1942 the week's notices carry the new rule in
  // the same form the dated machinery of this step uses — the
  // black-box conversion's notice is its standing kin. The deck
  // itself is the packs' own data and carries no seat for a
  // code-side announcement; the notice channel is where this
  // build's dated announcements run, and the choice stands named
  // in the build report as a judgment call.
  if (fromDate < CAPITAL_TEST_ANNOUNCEMENT_DATE && toDate >= CAPITAL_TEST_ANNOUNCEMENT_DATE) {
    const announcementText = `The Commission has adopted a capital rule for brokerage houses: from the first morning of 1943, a house whose aggregate indebtedness exceeds 2,000 percent of its net capital stands judged on the capital test at its annual computation, as surely as on a failure to pay. Net capital is counted in the rule's own way, without the firm's fixtures and without the value of its Exchange seat. The house's computation will be read each January from 1943.`;
    newNotices.push({
      date: toDate,
      kind: "event",
      text: announcementText,
    });
    newFirmEntries.push({
      id: `capital-test-announcement-${toDate}`,
      date: toDate,
      category: "event",
      summary: announcementText,
      cashDeltaCents: 0,
    });
  }

  // 1. The weekly payroll settlement (Decisions 93, 98–106; Step 7 —
  // Staffing and Broker Pay): the roster settles per broker, in
  // roster order — standing salary owing and the week's salary first,
  // then standing share owing and the period's share of the broker's
  // own book — from the cash as it stands; what the cash cannot cover
  // stands owing on the broker's own line, in its salary and share
  // parts: the payroll owing the bankruptcy road reads at step 10, in
  // the aggregates the settlement returns. The settlement never takes
  // the cash below nothing for the payroll's sake: an unpaid
  // settlement accrues as owing instead of driving the cash negative.
  const openingBankruptcy =
    state.bankruptcy ?? createEmptyBankruptcyState();
  const payroll = settleWeeklyPayroll(state, toDate);
  let nextCash = payroll.cashCents;
  let nextStaffing = payroll.staffing;
  let nextPayrollOwedCents = payroll.salaryOwedCents;
  let nextPayrollShareOwedCents = payroll.shareOwedCents;
  const nextSalaries =
    state.cumulativeSalariesPaidCents + payroll.paidCents;
  newFirmEntries.push(payroll.entry);

  // 1b. The fixture lease settlement (Step 3 — Fixture Economics;
  // Decisions 95, 107, 194): the rents settle monthly with the
  // house settlements, after the payroll in the era order — wages
  // before rent. Whole months fall due after the fixture book's
  // anchor; what the cash cannot cover stands owing in the
  // fixture book, on its own track: the bankruptcy reading does
  // not read it (the trigger reads the payroll owing alone,
  // Gregory's ruling, Dec 27, 2026). A taken lease whose unpaid
  // run reaches its close is cut off inside the settlement.
  const fixtureSettlement = settleFixtureLeases(state, toDate, nextCash);
  nextCash = fixtureSettlement.cashCents;
  const nextFixtures = fixtureSettlement.fixtures;
  const nextTechTree = fixtureSettlement.techTree;
  const nextTransLuxOwned = fixtureSettlement.transLuxOwned;
  const nextTransLuxLeasedSince = fixtureSettlement.transLuxLeasedSince;
  newFirmEntries.push(...fixtureSettlement.entries);
  newNotices.push(...fixtureSettlement.notices);

  // The black-box conversion (Decision 107, State 4): the ticker
  // service converts on its date, whether or not any other
  // technology event fires, and the lease steps up with it.
  if (
    fromDate < TICKER_BLACK_BOX_CONVERSION_DATE &&
    toDate >= TICKER_BLACK_BOX_CONVERSION_DATE
  ) {
    newNotices.push({
      date: TICKER_BLACK_BOX_CONVERSION_DATE,
      kind: "tech",
      text: `The Western Union black box takes over the ticker service this morning: the lease steps up to ${formatMoney(TICKER_LEASE_BLACK_BOX_CENTS)} a month, and the lag retires with the box.`,
    });
  }

  // 2. New company listings crossed this week
  for (const c of data.pack.companies) {
    const listIso = dateObjectToIso(c.listingDate);
    if (listIso > fromDate && listIso <= toDate) {
      newNotices.push({
        date: listIso,
        kind: "listing",
        text: `New listing joins the board: ${c.name} (${c.eraAbbreviation ?? c.modernSymbol ?? c.id}) in ${c.industry}.`,
      });
    }
  }

  // 3. Apply corporate actions & delistings to the FIRM book
  const cashBeforeActions = nextCash;
  const firmBook = applyActionsToBook(
    data,
    "firm",
    state.holdings,
    nextCash,
    fromDate,
    toDate
  );
  // 3b. The Back Office backlog (Tech Remedy Family 10 —
  // Gregory's rulings, Dec 29, 2026): the settlements struck
  // at step 3 are the week's settlement work, and in a
  // strained week — the paperwork crisis of 1968–70, the
  // record's panic windows — a house holding no processing
  // capacity (its own computer, the bureau's service, or the
  // cloud, each on its register terms) watches them stand
  // over in the backlog: struck on the book, stated plainly,
  // and landed the first week the office can clear them. The
  // settlements run through this standing door entire; no
  // parallel economy stands, and client money is never the
  // backlog's (Decision 98) — the Client Book's own
  // settlements at step 4 run on their own road untouched.
  const backlogStep = reconcileBacklogWeek({
    book: state.backOffice ?? createEmptyBackOfficeState(),
    state: { ...state, techTree: nextTechTree },
    toDate,
    weekCashDeltaCents: firmBook.cashCents - cashBeforeActions,
    weekDividendsCents: firmBook.dividendsCents,
    weekRealizedCents: firmBook.realizedGainsCents,
  });
  let nextBackOffice = backlogStep.book;
  nextCash = firmBook.cashCents + backlogStep.cashAdjustmentCents;
  let nextHoldings = firmBook.holdings;
  const nextDividends =
    state.cumulativeDividendsCents +
    firmBook.dividendsCents +
    backlogStep.dividendsAdjustmentCents;
  const firmActionsRealizedCents =
    firmBook.realizedGainsCents + backlogStep.realizedAdjustmentCents;
  newFirmEntries.push(...firmBook.entries);
  if (!backlogStep.deferred) {
    newNotices.push(...firmBook.notices);
  } else {
    // Only the notices carrying cash defer with the money
    // (Bug Sweep 2, D-5): a notice whose own ledger entry
    // moved no cash — the exchange-move and board-leaving
    // delisting notices among them, which write no entry at
    // all, and the share-side notices whose settlements moved
    // shares alone — stands in its week entire, because the
    // delisting window never recurs and a deferred notice
    // would be a lost one. A notice is cash-bearing exactly
    // where the entry that carries its text moved cash.
    const cashBearingTexts = new Set(
      firmBook.entries
        .filter((entry) => entry.cashDeltaCents !== 0)
        .map((entry) => entry.summary)
    );
    newNotices.push(
      ...firmBook.notices.filter((notice) => !cashBearingTexts.has(notice.text))
    );
  }
  newFirmEntries.push(...backlogStep.entries);
  newNotices.push(...backlogStep.notices);

  // 4. Full-game Client Book reconciliation (Muse era-clients roster, arrivals, exits, corporate actions, signed orders)
  const openingDate = data.dates[0] ?? "1926-01-02";
  const clientBookStep = reconcileClientBookStep(
    data,
    state.clientBook ?? seedClientBook(data.clientRoster, state.tier, openingDate),
    state.tier,
    openingDate,
    fromDate,
    toDate,
    applyActionsToBook,
    {
      // Family 9 (Gregory's rulings, Dec 29, 2026): the portal's
      // longer unattended-order window (Item 2), and the
      // accounts a BlackBerry answers inside an event week,
      // whose unattended clock does not run (Item 6).
      unattendedOrderWeeks: unattendedOrderWeeks({
        ...state,
        techTree: nextTechTree,
      }),
      holdOrderAgingClientIds: blackberryAnsweredClientIds(
        data,
        { ...state, techTree: nextTechTree },
        fromDate,
        toDate,
        rosterOf(state).brokers.map((b) => b.id)
      ),
      // Family 5: the room's lines as the week opens, for the
      // telephone flow's capacity.
      techTree: nextTechTree,
    }
  );
  let nextClientBook = clientBookStep.book;
  newNotices.push(...clientBookStep.notices);

  // 4b. The monthly capacity judgment (Decision 34; the figures
  // Gregory settled Dec 28, 2026): the books are judged against
  // the staff's capacity once a month, inside the step's chain
  // between the Client Book's own reconciliation and the desks
  // that read the judged book, so the week's later readings
  // already read the book as judged. A strained broker's open
  // key clients take the conduct law's neglect in their own
  // histories; the pooled book drifts or grows at the roster
  // seeds' own rate of funds; and the judgment is idempotent
  // by its month key — the seated month on the state is its
  // whole clock, and a month already judged moves nothing.
  const capacityStep = reconcileStaffingCapacity(
    state,
    nextClientBook,
    data.clientRoster,
    toDate,
    applyConduct
  );
  nextClientBook = capacityStep.book;
  let nextRivalsStanding = state.rivals;
  if (capacityStep.driftedClients > 0) {
    // The drift's warning stands among the week's notices as a
    // house memorandum, one to a judged month — and where a
    // rival stands seated, the drift goes somewhere the
    // morning can name (Decision 88): the house the dealing
    // chooses takes the drifted clients, the street's ledger
    // keeps the count, and the memorandum names it. With no
    // rival seated, the drift stands as it always has — away,
    // to no named house.
    const driftHouse = inheritingHouse(
      state.rivals,
      firmSeedFor(state),
      `drift-${capacityStep.monthKey}`
    );
    if (driftHouse) {
      nextRivalsStanding = recordRivalInheritance(state.rivals, {
        date: toDate,
        kind: "pooledDrift",
        subjectName: "The pooled book",
        rivalId: driftHouse.id,
        count: capacityStep.driftedClients,
      });
    }
    newNotices.push({
      date: toDate,
      kind: "client",
      text: driftHouse
        ? `Clients Drift Away — The pooled book stood larger than the staff could serve well, and ${capacityStep.driftedClients} of its clients drifted away this month, to ${driftHouse.name}. The book now counts ${capacityStep.pooledCountAfter} clients, and its standing felt the strain.`
        : `Clients Drift Away — The pooled book stood larger than the staff could serve well, and ${capacityStep.driftedClients} of its clients drifted away this month. The book now counts ${capacityStep.pooledCountAfter} clients, and its standing felt the strain.`,
    });
  }

  // The telephone's turned-away orders (Family 5 — The
  // Telephones): the client book's step worked the week's
  // flow against the lines the room holds, and a call that
  // found every line engaged went to another house. The
  // naming follows the drift's own road (Decision 88): the
  // house the dealing chooses takes the order, the street's
  // ledger keeps the record, and the week's notices name
  // it. With no rival seated, the order stands as gone to
  // another house, unnamed.
  for (const turned of clientBookStep.telephone.turnedAway) {
    const turnedHouse = inheritingHouse(
      nextRivalsStanding,
      firmSeedFor(state),
      `turned-away-${turned.clientId}-${turned.date}`
    );
    if (turnedHouse) {
      nextRivalsStanding = recordRivalInheritance(nextRivalsStanding, {
        date: turned.date,
        kind: "telephoneTurnedAway",
        subjectName: turned.clientName,
        rivalId: turnedHouse.id,
        count: 1,
      });
    }
    const turnedCompany = data.companiesById[turned.companyID];
    const turnedLabel =
      turnedCompany?.eraAbbreviation ?? turnedCompany?.name ?? turned.companyID;
    newNotices.push({
      date: turned.date,
      kind: "client",
      text: turnedHouse
        ? `${turned.clientName} telephoned an order — ${turned.side === "buy" ? "Buy" : "Sell"} ${turned.shares} ${turnedLabel} — while every line into the office stood engaged; the order went to ${turnedHouse.name}.`
        : `${turned.clientName} telephoned an order — ${turned.side === "buy" ? "Buy" : "Sell"} ${turned.shares} ${turnedLabel} — while every line into the office stood engaged; the order went to another house.`,
    });
  }

  // 4c. The brokers' own work (Decision 262; Gregory's ruling,
  // Dec 29, 2026): the prices stand for the week and the Client
  // Book stands reconciled and judged, and the hired brokers
  // work the books seated with them — and the firm book, where
  // the player has assigned a broker to it — through the same
  // trade doors the player's hand settles through, bound here.
  // The work is idempotent by its morning, as the capacity
  // judgment is by its month: a morning already worked is
  // never worked twice. The commissions the client work earns
  // land in the week's cash and accrue to the serving brokers'
  // tallies on the roster the payroll settled at step 1 — the
  // share on them falls due at next week's settlement, as any
  // commission's does — and the firm trades settle on the
  // week's holdings ahead of the desks that read them.
  const autonomyFactsState: GameState = {
    ...state,
    dateIndex: nextIndex,
    currentDate: toDate,
    cashCents: nextCash,
    holdings: nextHoldings,
    clientBook: nextClientBook,
    staffing: nextStaffing,
    history: state.history,
  };
  const autonomyStep = reconcileBrokerAutonomy(
    data,
    autonomyFactsState,
    toDate,
    {
      // The autonomy step's readings stand on the tape's
      // printed figure in a late week, as every trade door's
      // fill does (Family 2, Item 2; Bug Sweep 2, B-1): the
      // sizing, the soured judgment, and the commission record
      // all read the quote the trades themselves charge on.
      quoteOn: (companyID) => getTapePriceQuoteOnDate(data, companyID, toDate),
      settleCents: (priceCount, shares, unit) =>
        settleWholeTransactionCents(priceCount, shares, unit),
      commissionCentsOn: (doorState, companyID, shares) => {
        const quote = getTapePriceQuoteOnDate(data, companyID, toDate);
        return quote
          ? houseCommissionOn(
              quote.count,
              shares,
              quote.unit,
              toDate,
              doorState.commissionRatePercent ?? 100
            ).cents
          : null;
      },
      placeKeyClientTrade: (doorState, clientId, companyID, side, shares) =>
        placeKeyClientTrade(data, doorState, clientId, companyID, side, shares),
      executeFirmTrade: (doorState, companyID, side, shares) =>
        executeFirmTrade(data, doorState, companyID, side, shares),
    }
  );
  nextCash = autonomyStep.cashCents;
  nextHoldings = autonomyStep.holdings;
  nextClientBook = autonomyStep.clientBook;
  nextStaffing = autonomyStep.staffing;
  newFirmEntries.push(...autonomyStep.firmEntries);
  newNotices.push(...autonomyStep.notices);

  // 4d. The house machine's work (Family 8 — the Routing Line;
  // ruling 6): the player's standing instructions on the firm
  // book, worked by the machine at the week's standing prices
  // through the firm trade door itself, after the brokers'
  // own work — the brokers judge first, and the machine obeys
  // what stands. The instructed names are the machine's to
  // work: the autonomy step above already leaves them alone
  // on the firm book (the reservation stands in
  // brokerAutonomy.ts). Idempotent by its morning, as the
  // autonomy step is by its own. A firm with no instructions
  // standing — every firm before the routing line, and most
  // after it — passes through this step untouched.
  const instructionFactsState: GameState = {
    ...state,
    dateIndex: nextIndex,
    currentDate: toDate,
    cashCents: nextCash,
    holdings: nextHoldings,
    clientBook: nextClientBook,
    staffing: nextStaffing,
    history: state.history,
  };
  const instructionStep = reconcileStandingInstructions(
    instructionFactsState,
    toDate,
    {
      labelOf: (companyID) =>
        data.companiesById[companyID]?.eraAbbreviation ??
        data.companiesById[companyID]?.name ??
        companyID,
      executeFirmTrade: (doorState, companyID, side, shares) =>
        executeFirmTrade(data, doorState, companyID, side, shares),
    }
  );
  nextCash = instructionStep.cashCents;
  nextHoldings = instructionStep.holdings;
  const nextStandingInstructions = instructionStep.instructions;
  newFirmEntries.push(...instructionStep.firmEntries);
  newNotices.push(...instructionStep.notices);

  // 4e. The disputed orders (Family 5 — The Telephones;
  // Gregory's ruling, Dec 29, 2026): on the week's settled
  // books — the Client Book reconciled and judged, the
  // brokers' work done, the house machine's work done — a
  // client may swear a settled order was otherwise. The
  // dealing lines' tape settles it where the firm has taken
  // the recorded lines; without the tape, the firm makes the
  // client whole on the difference and eats it. The step
  // reads only trades settled before this morning, in the
  // window the ruling allows, and telephones.ts carries the
  // settlement entire.
  const disputeFactsState: GameState = {
    ...state,
    dateIndex: nextIndex,
    currentDate: toDate,
    cashCents: nextCash,
    holdings: nextHoldings,
    clientBook: nextClientBook,
    staffing: nextStaffing,
    techTree: nextTechTree,
    standingInstructions: nextStandingInstructions,
    lastInstructionWorkDate: instructionStep.lastInstructionWorkDate,
    history: state.history,
  };
  const disputeStep = reconcileOrderDisputes(
    data,
    disputeFactsState,
    toDate,
    {
      quoteOn: (companyID) => getPriceQuoteOnDate(data, companyID, toDate),
      settleCents: (priceCount, shares, unit) =>
        settleWholeTransactionCents(priceCount, shares, unit),
      applyConduct,
    }
  );
  nextCash = disputeStep.cashCents;
  nextHoldings = disputeStep.holdings;
  nextClientBook = disputeStep.clientBook;
  newFirmEntries.push(...disputeStep.firmEntries);
  newNotices.push(...disputeStep.notices);

  // 4f. The standing guard (Family 11 of the tech-remedy walk;
  // Gregory's ruling, Dec 29, 2026): from Era 8, the era's
  // security attempts arrive on the week's step — a fraudulent
  // wire instruction, an intrusion at the connection — dealt
  // by the seed. With the Cybersecurity holding standing, each
  // attempt is stopped and the week's notices carry the stop;
  // without it, an attempt that lands takes the FIRM's own
  // cash and its standing with its clients, and no client's
  // money is read or moved at any point (Decision 98). The
  // reading is idempotent by its morning, as the brokers' work
  // is by theirs.
  const securityFactsState: GameState = {
    ...state,
    dateIndex: nextIndex,
    currentDate: toDate,
    cashCents: nextCash,
    holdings: nextHoldings,
    clientBook: nextClientBook,
    staffing: nextStaffing,
    techTree: nextTechTree,
    history: state.history,
  };
  const securityStep = reconcileSecurityGuard(
    data,
    securityFactsState,
    data.clientRoster,
    toDate,
    { applyConduct }
  );
  nextCash = securityStep.cashCents;
  nextClientBook = securityStep.clientBook;
  newFirmEntries.push(...securityStep.firmEntries);
  newNotices.push(...securityStep.notices);

  // 4g. The staff market (Staff Competition and Skills —
  // Gregory's directive, Dec 29, 2026): on the week's settled
  // books — the payroll settled at step 1, the books judged,
  // the brokers' work done — the market reads the roster.
  // The hired brokers' service is counted and their
  // seasoning read; a demand left unanswered past its
  // morning settles the departure it promised, the broker's
  // owing paid at the door and the book dealt between the
  // offering house and the head broker's book on Decision
  // 88's road; the street deals its new demands; and at the
  // month's turn it takes its passed-on candidate out of
  // the pool. Client money is never the market's to move
  // (Decision 98): a following account closes with its money
  // standing on its own record. The reading is idempotent
  // by its morning, as the brokers' work is by theirs.
  const staffMarketFactsState: GameState = {
    ...state,
    dateIndex: nextIndex,
    currentDate: toDate,
    cashCents: nextCash,
    holdings: nextHoldings,
    clientBook: nextClientBook,
    staffing: nextStaffing,
    rivals: nextRivalsStanding,
    history: state.history,
  };
  const staffMarketStep = reconcileStaffMarket(
    data,
    staffMarketFactsState,
    toDate
  );
  nextCash = staffMarketStep.cashCents;
  nextClientBook = staffMarketStep.clientBook;
  nextStaffing = staffMarketStep.staffing;
  nextRivalsStanding = staffMarketStep.rivals;
  newFirmEntries.push(...staffMarketStep.firmEntries);
  newNotices.push(...staffMarketStep.notices);
  // The bankruptcy record's payroll aggregates are the
  // roster's sums, by the payroll settlement's own discipline
  // — and the staff market is the one writer that changes the
  // roster's owing after step 1 took them: a departure at 4g
  // pays or strikes the departed broker's owing entire, so the
  // record the reading at step 10 stands on is recomputed from
  // the roster as the departure left it (Bug Sweep 2, C-1).
  {
    const owingAfterDeparture = payrollOwingTotals(nextStaffing);
    nextPayrollOwedCents = owingAfterDeparture.salaryOwedCents;
    nextPayrollShareOwedCents = owingAfterDeparture.shareOwedCents;
  }

  // 5. Full-game New Issues Desk reconciliation (withdrawn refunds, roster seating, off-roster stages)
  const newIssuesStep = reconcileNewIssuesStep(
    data,
    state.newIssuesBook ?? createEmptyNewIssuesBook(openingDate),
    nextCash,
    nextHoldings,
    nextClientBook.keyClients,
    fromDate,
    toDate
  );
  const nextNewIssuesBook = newIssuesStep.book;
  nextCash = newIssuesStep.firmCashCents;
  const nextHoldingsAfterIpo = newIssuesStep.firmHoldings;
  nextClientBook = {
    ...nextClientBook,
    keyClients: newIssuesStep.keyClients,
  };
  newFirmEntries.push(...newIssuesStep.firmEntries);
  newNotices.push(...newIssuesStep.notices);

  // 6. Full-game Staged Venture Desk & Ledger reconciliation (closing calls, owing repayments, dated stages)
  // The venture desk reads the fax machine's standing with the
  // step (Tech Remedy Family 3 — the fax ruling): a circular's
  // arrival line takes the wire's form where the machine stands.
  const ventureBookStep = reconcileVentureBookStep(
    data,
    state.ventureBook ?? createEmptyVentureBook(openingDate),
    nextCash,
    fromDate,
    toDate,
    faxMachineHeld(state)
  );
  const nextVentureBook = ventureBookStep.book;
  nextCash = ventureBookStep.firmCashCents;
  newFirmEntries.push(...ventureBookStep.firmEntries);
  newNotices.push(...ventureBookStep.notices);

  // 6, continued. The fax machine's own arrivals (Tech Remedy Family 3 —
  // the fax ruling; Gregory's ruling, Dec 29, 2026): with a fax
  // machine standing, the week's offering circulars arrive by
  // wire on their announcement mornings and stand in the
  // week's notices; without one, an announcement reaches the
  // desk silently and no notice stands. The venture circulars'
  // wire form rode the venture step's own arrival line above.
  newNotices.push(...wireArrivalNotices(data, state, fromDate, toDate));

  // 6a. The instruments settlement (Step 10 — Instruments):
  // every listed and index contract whose expiry has passed by
  // this morning settles on the week's settled books — lapses,
  // Exercise by Exception, assignments, escrow and margin
  // returns — before the social books read the week, in the
  // standing settlement order. A week with no expiry crossed
  // moves nothing and says nothing.
  const instrumentsStep = settleExpiredInstruments(
    data,
    {
      cashCents: nextCash,
      holdings: nextHoldingsAfterIpo,
      instruments: instrumentsOf(state),
    },
    toDate
  );
  nextCash = instrumentsStep.cashCents;
  const nextHoldingsAfterInstruments = instrumentsStep.holdings;
  const nextInstruments = instrumentsStep.instruments;
  newFirmEntries.push(...instrumentsStep.entries);
  newNotices.push(...instrumentsStep.notices);

  // 6b. The Social Books reconciliation (Step 8 — Social Books):
  // member accounts settle their crossed actions, the record's
  // exits close, standing counsel lapses, the monthly judgment
  // lands, and the introduction watch stamps and withdraws — read
  // on the week's settled books, with the firm's net worth taken
  // from the state as it stands at this point in the step.
  const circleFactsState: GameState = {
    ...state,
    cashCents: nextCash,
    holdings: nextHoldingsAfterInstruments,
    clientBook: nextClientBook,
    instruments: nextInstruments,
    rivals: nextRivalsStanding,
    // The settled tree of step 1b, as the dispute step at 4e
    // already reads it (Bug Sweep 2, C-4): a lease the fixture
    // settlement cut this morning — Electronic Mail among
    // them — grants no benefit in the week it left.
    techTree: nextTechTree,
    currentDate: toDate,
  };
  const circleStep = reconcileCircleStep(
    data,
    circleFactsState,
    fromDate,
    toDate,
    getNetWorthCents(data, circleFactsState),
    applyActionsToBook,
    (companyID) => getPriceQuoteOnDate(data, companyID, toDate),
    (companyID, shares) => {
      const quote = getPriceQuoteOnDate(data, companyID, toDate);
      return quote
        ? settleWholeTransactionCents(quote.count, shares, quote.unit)
        : null;
    }
  );
  const nextCircle = circleStep.circle;
  const nextRivals = circleStep.rivals;
  newNotices.push(...circleStep.notices);

  // 6c. The records examinations (Tech Remedy Family 10 —
  // Gregory's rulings, Dec 29, 2026): a standing examination
  // fine is paid down from the house cash as it stands, and
  // where this step crosses the first morning of an
  // examination year on the firm's seeded calendar, the
  // Commission's examiners read the books — clean where the
  // WORM archive stands held, findings and a fine where the
  // paper road is all the firm can show them. Firm money
  // only, throughout (Decision 98).
  const examinationStep = reconcileExaminationWeek({
    book: nextBackOffice,
    state: { ...state, techTree: nextTechTree },
    fromDate,
    toDate,
    cashCents: nextCash,
  });
  nextBackOffice = examinationStep.book;
  nextCash = examinationStep.cashCents;
  newFirmEntries.push(...examinationStep.entries);
  newNotices.push(...examinationStep.notices);

  // 7. 1927 Trans-Lux technology beat notice: the node's own
  // register morning and terms (Step 6 — the node stands in the
  // Supply Catalog's register, and the beat reads them from it).
  const transLuxNode = techNodeById("trans-lux");
  if (
    transLuxNode &&
    !nextTransLuxOwned &&
    transLuxNode.availableFrom > fromDate &&
    transLuxNode.availableFrom <= toDate
  ) {
    newNotices.push({
      date: transLuxNode.availableFrom,
      kind: "tech",
      text: `The ${transLuxNode.name} is now available in the Supply Catalog on its lease of ${formatMoney(transLuxNode.monthlyLeaseCents)} a month.`,
    });
  }

  // 8. Pack market events (pause clock per 02-DATA-FORMAT.md)
  let pausedByEvent: MarketEventRecord | null = null;
  const nextSeenEvents = [...state.seenEvents];
  for (const ev of data.pack.events) {
    const evDate = dateObjectToIso(ev.date);
    if (evDate > fromDate && evDate <= toDate) {
      pausedByEvent = ev;
      if (!nextSeenEvents.includes(evDate)) {
        nextSeenEvents.push(evDate);
      }
      const text = `SPECIAL EDITION — ${ev.title}: ${ev.summary}`;
      newFirmEntries.push({
        id: `event-${evDate}`,
        date: evDate,
        category: "event",
        summary: text,
        cashDeltaCents: 0,
      });
      newNotices.push({ date: evDate, kind: "event", text });
      // The room hears the moment where a set stands (Tech
      // Remedy Family 3 — the broadcast rulings; Gregory's
      // rulings, Dec 29, 2026): the record's public moments
      // reach every house in print, in the notice above; a
      // house with the era's set standing — the wireless in
      // its years, the television in its own — hears this one
      // as it happens, and the week's notices carry the
      // hearing beside the printed word. The set the step
      // reads is the set standing as the week began, the
      // state's own holdings, as every dated reading in this
      // step reads the state it was given.
      const moment = broadcastMomentForEvent(state, ev);
      if (moment) {
        newNotices.push({
          date: evDate,
          kind: "event",
          text: broadcastNoticeText(moment),
        });
      }
    }
  }

  // 9. Check if a new Morning Paper issue arrived this week
  let newNewsPublished = pausedByEvent !== null;
  for (const item of data.news.items) {
    const d = dateObjectToIso(item.date);
    if (d > fromDate && d <= toDate) {
      newNewsPublished = true;
      break;
    }
  }

  // 10. The bankruptcy reading (Decisions 8, 98–106, 109, 253–255), read on
  // the settled week, and the era's close. The tier-flag insolvency test
  // that stood here is replaced entire: the payment road runs on the
  // payroll owing, at every tier alike, and the capital road reads at
  // its annual computation mornings from 1943.
  const eraComplete = nextIndex >= data.dates.length - 1;

  const assembledState: GameState = {
    ...state,
    dateIndex: nextIndex,
    previousDate: fromDate,
    currentDate: toDate,
    // The pack sequence kept standing (Decision 253, its
    // letter): the run of packs the chain has loaded as the
    // calendar stands on the new morning, so the save the
    // step writes carries the sequence its own morning
    // implies — a crossing into the next era's segment is
    // where the run grows.
    packSequence: packSequenceForDate(data, toDate),
    cashCents: nextCash,
    holdings: nextHoldingsAfterInstruments,
    instruments: nextInstruments,
    history: [...newFirmEntries.reverse(), ...state.history],
    // The player-act notices carried into this week's
    // paper (Bug Sweep 2, Ruling 7 — Gregory's ruling, Dec
    // 30, 2026): the acts taken since the last assembly
    // wrote their notices into a store this assembly
    // replaces, and the Morning Paper — the store's only
    // reader — opens only at an advance, so those lines
    // were never read. They stand at the head of the new
    // week's store in the order the acts left them (the
    // latest act first, as the acts prepend), each dated
    // with the morning of its act as the paper prints it,
    // and the carry clears as it lands.
    weekNotices: [...(state.carriedActNotices ?? []), ...newNotices],
    carriedActNotices: [],
    cumulativeDividendsCents: nextDividends,
    cumulativeRealizedGainsCents:
      (state.cumulativeRealizedGainsCents ?? 0) +
      firmActionsRealizedCents +
      instrumentsStep.realizedGainsDeltaCents +
      autonomyStep.firmRealizedDeltaCents +
      instructionStep.firmRealizedDeltaCents,
    cumulativeSalariesPaidCents: nextSalaries,
    // The brokers' work's counters (Decision 262): the client
    // commissions the week's work earned, the commissions the
    // firm paid on its firm-book work, and the trades that
    // work settled — each the step's own delta on the standing
    // counter, as the instruments settlement's stands above.
    // The house machine's counters (Family 8) fold beside
    // them on the same terms: its commissions paid and its
    // settled trades are the step's own deltas.
    cumulativeClientCommissionsCents:
      state.cumulativeClientCommissionsCents +
      autonomyStep.clientCommissionsDeltaCents,
    cumulativeCommissionsPaidCents:
      state.cumulativeCommissionsPaidCents +
      autonomyStep.firmCommissionsPaidDeltaCents +
      instructionStep.firmCommissionsPaidDeltaCents,
    tradesSettled:
      state.tradesSettled +
      autonomyStep.tradesSettledDelta +
      instructionStep.tradesSettledDelta,
    staffing: nextStaffing,
    lastCapacityMonthKey: capacityStep.monthKey,
    lastBrokerWorkDate: autonomyStep.lastBrokerWorkDate,
    lastSecurityAttemptDate: securityStep.lastSecurityAttemptDate,
    lastStaffMarketDate: staffMarketStep.lastStaffMarketDate,
    standingInstructions: nextStandingInstructions,
    lastInstructionWorkDate: instructionStep.lastInstructionWorkDate,
    backOffice: nextBackOffice,
    clientBook:
      enteredEra !== null
        ? { ...nextClientBook, era: enteredEra }
        : nextClientBook,
    circle: nextCircle,
    rivals: nextRivals,
    newIssuesBook: nextNewIssuesBook,
    ventureBook: nextVentureBook,
    fixtures: nextFixtures,
    techTree: nextTechTree,
    transLuxOwned: nextTransLuxOwned,
    transLuxLeasedSince: nextTransLuxLeasedSince,
    seenEvents: nextSeenEvents,
    bankruptcy: {
      ...openingBankruptcy,
      payrollOwedCents: nextPayrollOwedCents,
      shareOwedCents: nextPayrollShareOwedCents,
    },
    eraComplete,
  };

  const evaluation = evaluateBankruptcy(data, assembledState);
  let nextState: GameState = {
    ...assembledState,
    bankruptcy: evaluation.bankruptcy,
  };

  if (evaluation.judgmentLanded) {
    const judgment = evaluation.bankruptcy.pendingJudgment;
    if (judgment) {
      // Everything the firm can raise is everything the Carry On
      // settlement raises: the cash, the holdings at sacrifice, and
      // the venture book's unsettled marks entire — the figure the
      // choice of roads is made from must be the figure the road
      // itself settles by. The settlements standing over in the
      // back office backlog count in it from the start (Bug
      // Sweep 2, Ruling 1 — Gregory's ruling, Dec 29, 2026):
      // they are the firm's own struck settlements, the road
      // lands them in the reduced firm's hand, and a figure
      // that left them out would price the choice of roads
      // from less than the road itself settles.
      const raisableCents =
        judgment.cashCents +
        judgment.holdingsValueCents +
        getVentureRaisableCents(nextState) +
        getBacklogRaisableCents(nextState);
      const payrollOwingText =
        judgment.shareOwedCents > 0
          ? `the payroll stands owing at ${formatMoney(judgment.salaryOwedCents + judgment.shareOwedCents)} — ${formatMoney(judgment.salaryOwedCents)} of salary and ${formatMoney(judgment.shareOwedCents)} of commission share`
          : `the payroll stands owing at ${formatMoney(judgment.salaryOwedCents)}`;
      const owingText =
        judgment.leaseOwedCents > 0
          ? `${payrollOwingText} and the rent on the fixture leases at ${formatMoney(judgment.leaseOwedCents)}`
          : payrollOwingText;
      // A judgment on the capital test (Decision 109) speaks its
      // own computation: the annual reading that fell, in the
      // era's figures — the ceiling the house stood beyond, the
      // floor it stood below, or the requirement of the standard
      // it elected. The roads sentence is the standing one.
      const computation = evaluation.capitalComputation;
      let judgmentText: string;
      if (judgment.capitalTest && computation) {
        const roadsText = judgment.closesFirm
          ? ` There is nothing left to settle with, and the firm is closed: the new book is the road there is.`
          : ` The choice of roads stands in front of the firm.`;
        if (computation.failedLeg === "floor") {
          judgmentText = `The firm's annual computation stands against it: the house's net capital stands at ${formatMoney(computation.netCapitalCents)}, below the ${formatMoney(computation.floorCents ?? 0)} the capital rule requires of a house in the general securities business, and judgment falls on the capital test.${roadsText}`;
        } else if (computation.failedLeg === "alternative") {
          judgmentText = `The firm's annual computation stands against it: the house's net capital stands at ${formatMoney(computation.netCapitalCents)}, below the ${formatMoney(computation.alternativeRequiredCents ?? 0)} the standard it elected requires, and judgment falls on the capital test.${roadsText}`;
        } else if (computation.netCapitalCents > 0) {
          const ratioPercent = Math.round(
            (computation.indebtednessCents * 100) /
              computation.netCapitalCents
          );
          judgmentText = `The firm's annual computation stands against it: the house's aggregate indebtedness of ${formatMoney(computation.indebtednessCents)} stands at ${ratioPercent.toLocaleString("en-US")} percent of its net capital of ${formatMoney(computation.netCapitalCents)}, beyond the ${(computation.ceilingPercent ?? 0).toLocaleString("en-US")} percent the capital rule allows, and judgment falls on the capital test.${roadsText}`;
        } else {
          judgmentText = `The firm's annual computation stands against it: the house's net capital stands at ${formatMoney(computation.netCapitalCents)} against aggregate indebtedness of ${formatMoney(computation.indebtednessCents)}, and judgment falls on the capital test.${roadsText}`;
        }
      } else {
        judgmentText = judgment.closesFirm
          ? `The firm cannot meet its obligations: ${owingText}, the cash stands at ${formatMoney(judgment.cashCents)}, and everything the firm can raise comes to ${formatMoney(raisableCents)}. There is nothing left to settle with, and the firm is closed: the new book is the road there is.`
          : `The firm cannot meet its obligations: ${owingText}, the cash stands at ${formatMoney(judgment.cashCents)}, and everything the firm can raise comes to ${formatMoney(raisableCents)}. The choice of roads stands in front of the firm.`;
      }
      nextState = {
        ...nextState,
        history: [
          {
            id: `bankruptcy-judgment-${toDate}`,
            date: toDate,
            category: "event",
            summary: judgmentText,
            cashDeltaCents: 0,
          },
          ...nextState.history,
        ],
        weekNotices: [
          ...nextState.weekNotices,
          { date: toDate, kind: "event", text: judgmentText },
        ],
      };
    }
  }

  // 10a. The monthly bookkeeping closing (the Bookkeeping
  // Machines remedy; Gregory's ruling, Dec 29, 2026): on the
  // first step whose morning turns the month, the closing
  // figures the month just ended — by machine where a
  // bookkeeping machine of the family stands in the office,
  // by hand where none does, and a hand figuring can find an
  // entry posted in error, which the assistant's catch states
  // plainly in the week's notices and the journal. The closing
  // reads the settled week entire (the journal as assembled,
  // the judgment's own lines among it) and moves no cent: its
  // entry is a statement of the books, and the correction it
  // prepares is the house's to post from the Ledger. It runs
  // ahead of the era's close below, so a record freezing this
  // morning reads the bookkeeping book as the closing leaves
  // it. Idempotent by its month key, as the capacity judgment
  // is by its own.
  {
    const seatedMonth = nextState.bookkeeping?.lastJudgedMonthKey ?? null;
    const closing = reconcileMonthlyBookkeeping(
      nextState,
      toDate,
      seatedMonth
        ? eraNumberOnDate(data, `${seatedMonth}-15`)
        : eraNumberOnDate(data, toDate)
    );
    if (closing.judgedMonthKey !== null) {
      nextState = {
        ...nextState,
        bookkeeping: closing.bookkeeping,
        ...(closing.entry
          ? { history: [closing.entry, ...nextState.history] }
          : {}),
        ...(closing.notice
          ? { weekNotices: [...nextState.weekNotices, closing.notice] }
          : {}),
      };
    } else if (closing.bookkeeping !== nextState.bookkeeping) {
      nextState = { ...nextState, bookkeeping: closing.bookkeeping };
    }
  }

  // 10b. The character changeover (Step 13 — Character Life;
  // Decisions 38, 39, 47, 48): where the step crossed into a new
  // era, the people turn on the settled state, before the closed
  // era's card freezes — the new assistant takes the desk (the
  // dealt successor stands until the design page's hand confirms
  // her), the departure joins the dynasty's line, and the head
  // broker's retirement is judged at the closed era's last year.
  // The movement is cosmetic entire (Decision 40): no figure of
  // any book is read or moved, and the departed assistant's name
  // and title are carried into the freeze below so the closed
  // era's card names the assistant who kept its desk.
  let successionFreeze:
    | {
        departedAssistantName: string;
        departedAssistantRoleTitle: string;
        successorAssistantName: string;
      }
    | undefined;
  if (enteredEra !== null && nextState.characters) {
    const closedSegment = data.eraSegments.find(
      (s) => s.era === enteredEra - 1
    );
    const closedEraLastYear = closedSegment
      ? Number(closedSegment.lastDate.slice(0, 4))
      : Number(toDate.slice(0, 4)) - 1;
    const before = characterLifeOf(nextState);
    const turned = applyCharacterChangeover(before, {
      closedEra: enteredEra - 1,
      openedEra: enteredEra,
      date: toDate,
      closedEraLastYear,
      firmName: nextState.firmName,
    });
    successionFreeze = {
      departedAssistantName: before.assistant.customization.displayName,
      departedAssistantRoleTitle:
        // The title she held at the closed era's close.
        assistantProfileFor(nextState, closedEraLastYear).roleTitle,
      successorAssistantName: turned.assistant.customization.displayName,
    };
    nextState = { ...nextState, characters: turned };
  }

  // 11. The era's close (Step 5 — Era Close), read on the settled
  // week after the bankruptcy reading, as the reference build read
  // it: where the step crossed a changeover, the closed era's card
  // freezes from this state — the living state on the boundary
  // morning, after the week's settlements — and the incoming era's
  // baseline seats from that same state, so the two eras tile to
  // the cent. Where the step landed on the data's last morning,
  // the final era closes the same way, and with it the century.
  // A judgment that landed on the boundary morning stands counted
  // in the era it opens, by the window rule in computeEraClose.
  let closedEraRecord: EraCloseRecord | null = null;
  if (enteredEra !== null) {
    const frozen = freezeEraClose(data, nextState, {
      era: enteredEra - 1,
      closingDate: toDate,
      closedByJudgment: false,
      judgmentDate: null,
      succession: successionFreeze,
    });
    if (frozen) {
      closedEraRecord = frozen.record;
      nextState = {
        ...frozen.state,
        eraBaseline: seatEraBaseline(data, frozen.state),
        // The circle turns with the era (Step 8 — Social Books):
        // the new era's register stands, and the warmth the closed
        // era handed on — frozen into its record at this same
        // morning — comes in as the new circle's opening warmth.
        circle: turnCircleBookToEra(
          frozen.state.circle ?? nextCircle,
          enteredEra,
          frozen.record.circleWarmthAtClose ?? null
        ),
      };
    }
  } else if (eraComplete) {
    const lastSegment = data.eraSegments[data.eraSegments.length - 1];
    if (lastSegment && nextState.eraBaseline.era === lastSegment.era) {
      const frozen = freezeEraClose(data, nextState, {
        era: lastSegment.era,
        closingDate: toDate,
        closedByJudgment: false,
        judgmentDate: null,
      });
      if (frozen) {
        closedEraRecord = frozen.record;
        nextState = frozen.state;
      }
    }
  }

  return {
    state: nextState,
    weeksStepped: 1,
    pausedByEvent,
    newNewsPublished,
    enteredEra,
    closedEraRecord,
  };
}

/**
 * Advances time according to `state.stepMode`:
 * - "weekly": steps exactly 1 Saturday.
 * - "monthly" (02-DATA-FORMAT.md fast speed): steps week-by-week through every
 *   intermediate Saturday up to the last Saturday of the target month so all
 *   $10 salaries, dividends, stock dividends, and delistings settle identically,
 *   and pauses immediately on any pack market event (such as October 26, 1929).
 */
export function advanceByStepMode(
  data: LoadedEraData,
  state: GameState,
  overrideMode?: StepMode
): StepResult {
  const mode = overrideMode ?? state.stepMode;
  if (mode === "weekly") {
    return advanceOneWeek(data, state);
  }

  if (judgmentStands(state) || state.dateIndex >= data.dates.length - 1) {
    return advanceOneWeek(data, state);
  }

  // Determine the target month-end Saturday index:
  // If more Saturdays remain in the current month, land on the last Saturday of this month;
  // otherwise land on the last Saturday of the next month.
  const currentMonth = state.currentDate.slice(0, 7);
  let targetIndex = state.dateIndex;

  // Check if there is a later Saturday in the current month
  let probe = state.dateIndex + 1;
  while (
    probe < data.dates.length &&
    data.dates[probe]?.slice(0, 7) === currentMonth
  ) {
    targetIndex = probe;
    probe += 1;
  }

  if (targetIndex === state.dateIndex && probe < data.dates.length) {
    const nextMonth = data.dates[probe]?.slice(0, 7) ?? "";
    while (
      probe < data.dates.length &&
      data.dates[probe]?.slice(0, 7) === nextMonth
    ) {
      targetIndex = probe;
      probe += 1;
    }
  }

  let working = state;
  let totalWeeks = 0;
  let pausedByEvent: MarketEventRecord | null = null;
  let anyNewNews = false;
  let enteredEra: number | null = null;
  let closedEraRecord: EraCloseRecord | null = null;
  const aggregatedNotices: WeekNotice[] = [];

  while (
    working.dateIndex < targetIndex &&
    !judgmentStands(working) &&
    !working.eraComplete
  ) {
    const step = advanceOneWeek(data, working);
    if (step.weeksStepped === 0) break;
    working = step.state;
    totalWeeks += step.weeksStepped;
    aggregatedNotices.push(...working.weekNotices);
    if (step.newNewsPublished) anyNewNews = true;
    if (step.enteredEra !== null) enteredEra = step.enteredEra;
    if (step.closedEraRecord !== null) closedEraRecord = step.closedEraRecord;
    if (step.pausedByEvent) {
      pausedByEvent = step.pausedByEvent;
      break; // Market events pause the clock per 02-DATA-FORMAT.md
    }
  }

  return {
    state: {
      ...working,
      weekNotices: aggregatedNotices,
    },
    weeksStepped: totalWeeks,
    pausedByEvent,
    newNewsPublished: anyNewNews,
    enteredEra,
    closedEraRecord,
  };
}

/* ==================== THE CAPITAL TEST (Decision 109) ==================== */

/**
 * Decision 109 — The Capital Test (Gregory, Dec 13, 2026), built
 * entire on its ruled terms. Era 1's bankruptcy knows one road to
 * judgment: the payment test below. From January 1, 1943 a second
 * road stands: a house whose aggregate indebtedness exceeds the
 * era's ceiling percent of its net capital stands judged on the
 * capital test as it would on the payment test, and the standing
 * settlement follows — the same roads, the same wage order, the
 * same closing terminus. The form is the era's own: Rule X-15C3-1
 * (adopted October 27, 1942), keyed at 2,000 percent from 1943,
 * and re-keyed to the uniform net capital rule, Rule 15c3-1, at
 * September 1, 1975 on the later ruling's terms (Decision 122's
 * confirmation and the Era 5 keying): the ceiling falls to 1,500
 * percent, an 800 percent ceiling stands for a house in its first
 * twelve months of business, a net capital floor of $25,000 stands
 * for a house in the general securities business, and the elective
 * alternative standard stands as the rule offers it — net capital
 * not less than the greater of $100,000 or 4 percent of aggregate
 * debit items, the percentage lowered to 2 percent effective
 * May 1, 1982.
 *
 * The judgment falls at each annual report computation, and this
 * build's cadence (TUNING, labeled as such under the decision's
 * own label for the mapping) reads the computation at the first
 * standing Saturday of each calendar year from 1943. No grace
 * watch and no cure window stand on this road: a failing
 * computation judges at once, where the payment test's watch has
 * no counterpart.
 */

/** The first calendar year whose January computation the capital test reads: the test stands from January 1, 1943 (Decision 109). */
export const CAPITAL_TEST_FIRST_YEAR = 1943;
/** The morning the rule's announcement runs in the week's notices: the first standing Saturday of the autumn of 1942 (Decision 109, under Decision 42's principle). */
export const CAPITAL_TEST_ANNOUNCEMENT_DATE = "1942-09-05";
/** The 1943 ceiling: aggregate indebtedness shall not exceed 2,000 percent of net capital (Rule X-15C3-1). */
export const CAPITAL_CEILING_1943_PERCENT = 2000;
/** The morning the test re-keys to the uniform net capital rule (Rule 15c3-1, effective September 1, 1975). */
export const CAPITAL_REKEY_DATE = "1975-09-01";
/** The uniform rule's ceiling from its effective date: 1,500 percent. */
export const CAPITAL_CEILING_1975_PERCENT = 1500;
/** The uniform rule's ceiling for a house in its first twelve months of business: 800 percent. */
export const CAPITAL_CEILING_FIRST_YEAR_PERCENT = 800;
/** The uniform rule's floor for a house in the general securities business: net capital of not less than $25,000. */
export const CAPITAL_FLOOR_1975_CENTS = 2_500_000;
/** The alternative standard's own floor: net capital of not less than $100,000. */
export const CAPITAL_ALTERNATIVE_FLOOR_CENTS = 10_000_000;
/** The alternative standard's percentage of aggregate debit items before May 1, 1982: 4 percent. */
export const CAPITAL_ALTERNATIVE_PERCENT_BEFORE_1982 = 4;
/** The alternative standard's percentage from May 1, 1982 (Release No. 34-18417): 2 percent. */
export const CAPITAL_ALTERNATIVE_PERCENT_FROM_1982 = 2;
/** The morning the alternative percentage lowers. */
export const CAPITAL_ALTERNATIVE_PERCENT_DATE = "1982-05-01";

/**
 * Whether a morning is an annual computation morning: the first
 * standing Saturday of a calendar year from 1943 — a January
 * Saturday standing in the month's first seven days, the standing
 * dates tiling every Saturday of the century, so exactly one such
 * morning stands in each year.
 */
export function isCapitalComputationMorning(dateIso: string): boolean {
  const year = Number(dateIso.slice(0, 4));
  const month = Number(dateIso.slice(5, 7));
  const day = Number(dateIso.slice(8, 10));
  return year >= CAPITAL_TEST_FIRST_YEAR && month === 1 && day <= 7;
}

/**
 * The morning the standing book opened — the founding the "first
 * twelve months of business" runs from (TUNING derivation, under
 * Decision 109's label): the dynasty's first era record opens the
 * account, and a Begin Again book opens at its own first record
 * after the judgment-closed record that ended the book before it;
 * where no record of the standing book stands frozen yet, the
 * standing era baseline's opening morning is the book's own —
 * a fresh founding's baseline seats at the founding, and a Begin
 * Again book's at its checkpoint. A Carry On opens no new book
 * and moves nothing here, as it should not: the house that carries
 * on is the same house, in business since its own opening.
 */
export function capitalBookOpenedOn(state: GameState): string {
  const records = state.eraCloseRecords ?? [];
  let lastJudgmentClose = -1;
  for (let i = 0; i < records.length; i++) {
    if (records[i]!.closedByJudgment) lastJudgmentClose = i;
  }
  const firstStanding = records[lastJudgmentClose + 1];
  if (firstStanding) return firstStanding.openingDate;
  return state.eraBaseline?.openingDate ?? state.currentDate;
}

/** Whether the standing book stands in its first twelve months of business on the given morning. */
function capitalBookInFirstYear(state: GameState, dateIso: string): boolean {
  const openedOn = capitalBookOpenedOn(state);
  const anniversary = `${Number(openedOn.slice(0, 4)) + 1}${openedOn.slice(4)}`;
  return dateIso >= openedOn && dateIso < anniversary;
}

/**
 * One annual computation of the capital test, as the computation
 * read it: the two figures of the rule, the standard the house
 * stands under, the leg that failed where one did, and the terms
 * the reading keyed on. Stands as the step's notice text's source
 * and the proofs' reading of the terms.
 */
export interface CapitalTestComputation {
  /** The computation morning. */
  date: string;
  /** Aggregate indebtedness, in cents, on the mapping stated at computeCapitalTest. */
  indebtednessCents: number;
  /** Net capital, in cents, on the same mapping: the firm's own assets at their standing values, less aggregate indebtedness, fixed assets excluded entire. */
  netCapitalCents: number;
  /** The standard the house stood under at the computation: its standing election, read from the bankruptcy book. */
  standard: "basic" | "alternative";
  /** The ceiling percent the basic standard keyed on, or null under the alternative standard, which carries no ratio. */
  ceilingPercent: number | null;
  /** The dollar floor the basic standard carried, in cents, or null where the era's rule carries none (before September 1, 1975) or under the alternative standard. */
  floorCents: number | null;
  /** The alternative standard's percentage of aggregate debit items, or null under the basic standard. */
  alternativePercent: number | null;
  /** Aggregate debit items, in cents: the ledger carries no client margin debit balances in this build, so the leg reads zero and the alternative standard's dollar floor stands alone (a named gap, carried in the build report). */
  debitItemsCents: number;
  /** The net capital the alternative standard required, in cents, or null under the basic standard. */
  alternativeRequiredCents: number | null;
  /** Whether the computation failed — the house stands judged on the capital test. */
  fails: boolean;
  /** The leg the failure stands on, or null where the house stands. */
  failedLeg: "ceiling" | "floor" | "alternative" | null;
}

/**
 * Reads the standing book once for the capital test (Decision 109).
 * Returns null on any morning that is not an annual computation
 * morning — before 1943 entire, and on every other morning of the
 * year: pre-1943 play reads exactly as it read before this build.
 *
 * THE MAPPING (TUNING, under Decision 109's own label — the
 * decision settles the figures and the dates; the mapping of its
 * two quantities onto the game's ledger is this build's, stated
 * here entire and kept out of the player's text):
 *
 * Aggregate indebtedness is the firm's own standing obligations:
 * the payroll owing, salary and commission share alike, standing
 * on the bankruptcy record; the fixture rent standing owing in
 * the fixture book; and the unpaid closing calls standing owing
 * on the venture book's closed, unsettled holdings. The ledger
 * carries no other firm borrowing: the options desk's writer
 * margin is held out of the firm's cash as it is written, so it
 * already stands out of the capital below and is no second leg.
 * Client money and client obligations stand outside the reading
 * entire (Decision 98): no client purse, no client account, and
 * no circle member's money is read as the firm's debt, or as the
 * firm's asset, at any point of this computation.
 *
 * Net capital is the firm's own assets at their standing values,
 * less aggregate indebtedness: the cash; the firm's own holdings
 * at the morning's standing prices (their full market value, not
 * the payment test's sacrifice realization — the capital test
 * reads the book as it stands, not as a sale would leave it); the
 * taken, unsettled firm offerings at their standing values, and
 * the closed, unsettled venture holdings at theirs — the same
 * populations the house's own net-worth reading counts, so the
 * two readings never disagree about what stands on the book.
 * Fixed assets stand excluded entire, in the rule's own
 * exclusions: no fixture's value is counted — the rooms' machines
 * are leased in this build, and the one owned set, the radio,
 * stands in no figure here — and the value of the Exchange
 * membership stands in no figure either, the game carrying none.
 *
 * Aggregate debit items read zero in this build (see the
 * computation record): the alternative standard's percentage leg
 * therefore requires nothing beyond its $100,000 floor, which
 * stands entire.
 */
export function computeCapitalTest(
  data: LoadedEraData,
  state: GameState
): CapitalTestComputation | null {
  const date = state.currentDate;
  if (!isCapitalComputationMorning(date)) return null;
  const record = state.bankruptcy ?? createEmptyBankruptcyState();

  const payrollOwingCents =
    record.payrollOwedCents + (record.shareOwedCents ?? 0);
  const leaseOwingCents = state.fixtures?.leaseOwedCents ?? 0;
  const ventureOwingCents = (state.ventureBook?.holdings ?? []).reduce(
    (sum, h) =>
      h.closed && !h.settled ? sum + Math.max(0, h.owingCents) : sum,
    0
  );
  const indebtednessCents =
    payrollOwingCents + leaseOwingCents + ventureOwingCents;

  const holdingsValueCents = getHoldingsMarketValueCents(
    data,
    state.holdings,
    date
  );
  const offeringsValueCents = (state.newIssuesBook?.decisions ?? []).reduce(
    (sum, dec) =>
      dec.bookKey === "firm" && dec.action === "taken" && !dec.settled
        ? sum + dec.standingValueCents
        : sum,
    0
  );
  const ventureValueCents = (state.ventureBook?.holdings ?? []).reduce(
    (sum, h) =>
      h.closed && !h.settled ? sum + Math.max(0, h.standingValueCents) : sum,
    0
  );
  const netCapitalCents =
    state.cashCents +
    holdingsValueCents +
    offeringsValueCents +
    ventureValueCents +
    // The firm's fund book stands in its net capital at its
    // computed standings, as it stands in its net worth
    // (bug sweep, Dec 28, 2026).
    getFirmEtfHoldingsValueCents(data, state, date) -
    indebtednessCents;

  const standard = record.capitalStandardElection ?? "basic";
  const rekeyed = date >= CAPITAL_REKEY_DATE;

  if (standard === "alternative" && rekeyed) {
    // The elective standard stands in the ratio's place entire:
    // no ceiling and no $25,000 floor read on an elected house —
    // its own requirement is the greater of its dollar floor and
    // its percentage of aggregate debit items.
    const alternativePercent =
      date >= CAPITAL_ALTERNATIVE_PERCENT_DATE
        ? CAPITAL_ALTERNATIVE_PERCENT_FROM_1982
        : CAPITAL_ALTERNATIVE_PERCENT_BEFORE_1982;
    const debitItemsCents = 0;
    const alternativeRequiredCents = Math.max(
      CAPITAL_ALTERNATIVE_FLOOR_CENTS,
      Math.floor((debitItemsCents * alternativePercent) / 100)
    );
    const fails = netCapitalCents < alternativeRequiredCents;
    return {
      date,
      indebtednessCents,
      netCapitalCents,
      standard,
      ceilingPercent: null,
      floorCents: null,
      alternativePercent,
      debitItemsCents,
      alternativeRequiredCents,
      fails,
      failedLeg: fails ? "alternative" : null,
    };
  }

  // The basic standard: the era's ceiling, and from the uniform
  // rule's morning its floor beside it. An election recorded
  // before the uniform rule stands has no alternative to read —
  // the rule that offers it is not yet the law — and the house
  // reads on the basic standard of its day, as a house that never
  // elected would.
  const ceilingPercent = !rekeyed
    ? CAPITAL_CEILING_1943_PERCENT
    : capitalBookInFirstYear(state, date)
      ? CAPITAL_CEILING_FIRST_YEAR_PERCENT
      : CAPITAL_CEILING_1975_PERCENT;
  const floorCents = rekeyed ? CAPITAL_FLOOR_1975_CENTS : null;
  const ceilingFails =
    indebtednessCents * 100 > ceilingPercent * netCapitalCents;
  const floorFails = floorCents !== null && netCapitalCents < floorCents;
  const fails = ceilingFails || floorFails;
  return {
    date,
    indebtednessCents,
    netCapitalCents,
    standard: "basic",
    ceilingPercent,
    floorCents,
    alternativePercent: null,
    debitItemsCents: 0,
    alternativeRequiredCents: null,
    fails,
    failedLeg: fails ? (ceilingFails ? "ceiling" : "floor") : null,
  };
}

/**
 * The house's election between the capital rule's standards
 * (Decision 109; the seat ruled by Gregory, Dec 28, 2026, on
 * the bug sweep's second finding — the computation read the
 * field and nothing in play could write it). The election is
 * an act of the house, taken in the Ledger: from the uniform
 * rule's morning, September 1, 1975, the house may stand under
 * the rule's own (basic) standard or elect the alternative
 * standard the rule offers in its place. Before that morning
 * the election does not stand to be taken — the rule that
 * offers it is not yet the law — and the call returns the
 * state untouched. The election stands on the bankruptcy
 * record until the house changes it; each annual computation
 * reads the election then standing, as computeCapitalTest
 * reads it above.
 */
export function electCapitalStandard(
  state: GameState,
  election: "basic" | "alternative"
): GameState {
  if (state.currentDate < CAPITAL_REKEY_DATE) return state;
  const record = state.bankruptcy ?? createEmptyBankruptcyState();
  if ((record.capitalStandardElection ?? "basic") === election) return state;
  return {
    ...state,
    bankruptcy: { ...record, capitalStandardElection: election },
  };
}

/**
 * The bankruptcy reading entire (Decisions 8, 98–106, 109,
 * 253–255), called at the close of each weekly step: the payment
 * test reads first, on its standing terms, and where it lands no
 * judgment the capital test reads on a computation morning
 * (Decision 109) — a second road to the same judgment, its record
 * marked with the test it fell on, flowing through the standing
 * roads unchanged. The capital reading runs on the payment
 * reading's own record, so a watch the payment test opened that
 * morning stands as it stood; a capital judgment supersedes the
 * watch, as any judgment does.
 */
export function evaluateBankruptcy(
  data: LoadedEraData,
  state: GameState
): {
  bankruptcy: BankruptcyState;
  judgmentLanded: boolean;
  capitalComputation?: CapitalTestComputation;
} {
  const payment = readPaymentTest(data, state);
  if (payment.judgmentLanded) return payment;
  const record = payment.bankruptcy;
  if (record.pendingJudgment !== null || record.closed) return payment;
  const computation = computeCapitalTest(data, state);
  if (computation === null || !computation.fails) return payment;

  const closesFirm = bankruptcyFirmStandsEmpty(data, state, state.currentDate);
  const holdingsValue = getHoldingsSacrificeValueCents(
    data,
    state.holdings,
    state.currentDate
  );
  const judgment: BankruptcyJudgment = {
    judgedOn: state.currentDate,
    cashCents: state.cashCents,
    holdingsValueCents: holdingsValue,
    salaryOwedCents: record.payrollOwedCents,
    leaseOwedCents: state.fixtures?.leaseOwedCents ?? 0,
    shareOwedCents: record.shareOwedCents ?? 0,
    wageClaims: wageClaimsFromRoster(state),
    capitalTest: true,
    closesFirm,
  };
  return {
    bankruptcy: {
      ...record,
      owingWatchSince: null,
      owingWatchSettledThrough: null,
      pendingJudgment: judgment,
      closed: closesFirm,
      judgmentsTaken: record.judgmentsTaken + 1,
    },
    judgmentLanded: true,
    capitalComputation: computation,
  };
}

/**
 * The payment test's own reading (Decisions 8, 98–106, 253–255): one
 * settlement read for a bankruptcy, and the judgment recorded where
 * the settlement has earned it. Called by the bankruptcy reading at
 * the close of each weekly step, after that step's payroll settlement
 * has run, so a judgment it records stands in the state the step writes.
 *
 * The reading, in order: a judgment already standing is left alone — the
 * choice is the only way forward from it. No owing, no watch and no
 * judgment. An owing the firm can raise — its cash and its holdings at
 * their sacrifice realization (Decision 104) together covering what
 * stands owing — clears the watch: the house is pressed, not fallen. An
 * owing beyond everything the firm can raise starts the watch; only
 * where a FURTHER settlement has run since the watch began and the
 * owing still stands beyond raising does the judgment land — the
 * one-further-settlement grace watch, examined in the sitting of
 * December 11, 2026 and standing as built (Decision 103 stands reversed;
 * it is never a ruling and no part of this reading rests on it). No
 * reserve stands anywhere in the reading (Decision 102): the insolvency
 * test alone judges. And a judgment that lands on a firm with nothing
 * left to settle with is recorded as a closing judgment (Decision 255).
 * Client money stands outside the reading entire (Decision 98): the
 * raisable counts the firm's cash and the firm's own holdings, and no
 * client's purse is ever read as the firm's to settle with.
 */
function readPaymentTest(
  data: LoadedEraData,
  state: GameState
): { bankruptcy: BankruptcyState; judgmentLanded: boolean } {
  const record = state.bankruptcy ?? createEmptyBankruptcyState();
  if (record.pendingJudgment !== null || record.closed) {
    return { bankruptcy: record, judgmentLanded: false };
  }
  // The settlement trigger reads the payroll owing alone —
  // salary and commission share alike, the share standing on the
  // roster's own lines since Step 7. The fixture rent owing does
  // not open the watch and does not land a judgment (Gregory's
  // ruling, Dec 27, 2026, decisions walk Item 4: the trigger
  // matches the Flutter reference build, payroll only). The rent
  // owing keeps its own consequences inside the fixture book —
  // the lease cut-off reads it there — and a judgment, when the
  // payroll lands one, still carries the rent owing on its
  // record as part of the firm's stated obligations.
  const owing =
    record.payrollOwedCents + (record.shareOwedCents ?? 0);
  if (owing <= 0) {
    return {
      bankruptcy: {
        ...record,
        owingWatchSince: null,
        owingWatchSettledThrough: null,
      },
      judgmentLanded: false,
    };
  }
  const holdingsValue = getHoldingsSacrificeValueCents(
    data,
    state.holdings,
    state.currentDate
  );
  const raisable = state.cashCents + holdingsValue;
  if (raisable >= owing) {
    return {
      bankruptcy: {
        ...record,
        owingWatchSince: null,
        owingWatchSettledThrough: null,
      },
      judgmentLanded: false,
    };
  }
  if (record.owingWatchSince === null) {
    return {
      bankruptcy: {
        ...record,
        owingWatchSince: state.currentDate,
        owingWatchSettledThrough: state.currentDate,
      },
      judgmentLanded: false,
    };
  }
  const settledThrough =
    record.owingWatchSettledThrough ?? record.owingWatchSince;
  if (state.currentDate <= settledThrough) {
    return { bankruptcy: record, judgmentLanded: false };
  }
  const closesFirm = bankruptcyFirmStandsEmpty(data, state, state.currentDate);
  const judgment: BankruptcyJudgment = {
    judgedOn: state.currentDate,
    cashCents: state.cashCents,
    holdingsValueCents: holdingsValue,
    salaryOwedCents: record.payrollOwedCents,
    leaseOwedCents: state.fixtures?.leaseOwedCents ?? 0,
    // The share owing stands on the judgment beside the salary
    // (Step 7): the record's aggregate is the roster's own sum,
    // and the claims the judgment freezes carry each broker's
    // parts for the Carry On priority to read.
    shareOwedCents: record.shareOwedCents ?? 0,
    wageClaims: wageClaimsFromRoster(state),
    capitalTest: false,
    closesFirm,
  };
  return {
    bankruptcy: {
      ...record,
      owingWatchSince: null,
      owingWatchSettledThrough: null,
      pendingJudgment: judgment,
      closed: closesFirm,
      judgmentsTaken: record.judgmentsTaken + 1,
    },
    judgmentLanded: true,
  };
}

/**
 * The Carry On road (Decision 8, road (a); Decisions 102, 104, 105):
 * the dynasty survives under its name, reduced. Everything the firm can
 * raise is raised — its own holdings sold at sacrifice prices (nine
 * tenths of the judgment morning's standing prices, no commission: a
 * settlement, not a trade), its unsettled ventures realized at their
 * standing marks — and the wage priority is paid first from what the
 * sale raised (Decision 105): the payroll owing of the last three
 * months, capped per broker at the era statute's figure, under
 * Section 64(b) of the Bankruptcy Act. No reserve is held back
 * (Decision 102): what remains after the priority is the reduced firm's
 * capital. The rest of the owing is discharged; the fixtures go with
 * the old rooms and the office steps down; and every open client's
 * standing falls to the ceiling of 20, the pooled book's with it.
 * Client money is never touched (Decision 98): no client purse is
 * debited, credited, or read at any point of the settlement.
 */
export function applyCarryOn(
  data: LoadedEraData,
  state: GameState
): { state: GameState; ok: boolean; message: string } {
  const record = state.bankruptcy ?? createEmptyBankruptcyState();
  const judgment = record.pendingJudgment;
  if (!judgment) {
    return {
      state,
      ok: false,
      message: "No judgment stands to carry on from.",
    };
  }
  if (judgment.closesFirm) {
    // The terminus (Decision 255): a judgment that closes the firm
    // leaves no firm to carry on — the settlement would raise nothing,
    // pay nothing, and open the same empty firm to the same judgment.
    return {
      state,
      ok: false,
      message:
        "A judgment that closes the firm leaves no firm to carry on.",
    };
  }

  const judgedOn = judgment.judgedOn;
  let nextCash = state.cashCents;

  // Everything the firm can raise, raised: each holding sold at its
  // sacrifice realization, taken through the one computation the
  // judgment reads, so what the judgment stated the firm could raise
  // and what the sale credits agree to the cent. A holding with no
  // price on the morning contributes nothing and goes with the rest —
  // the creditors take the book as it stands, and the reduced firm
  // opens with no positions.
  let saleProceedsCents = 0;
  let liquidatedBasisCents = 0;
  for (const [companyID, pos] of Object.entries(state.holdings)) {
    if (pos.shares <= 0) continue;
    liquidatedBasisCents += pos.totalCostBasisCents;
    const quote = getPriceQuoteOnDate(data, companyID, judgedOn);
    if (quote === null) continue;
    saleProceedsCents += bankruptcySacrificeCents(
      settleWholeTransactionCents(quote.count, pos.shares, quote.unit)
    );
  }
  nextCash += saleProceedsCents;

  // The instruments book settles with the equity book (Bug
  // Sweep 2, C-3): the old firm's options, index options, and
  // fund standings belong to the book the judgment fell on, and
  // none of them crosses into the reduced firm standing. A
  // position with a standing price liquidates on the road's
  // own sacrifice terms — nine tenths of its standing value,
  // through the one computation above — into the road's cash;
  // a written position's obligation is discharged with the old
  // book's other debts, as the payroll beyond the priority is;
  // and a position with no standing price is struck from the
  // book and stated in the road's record below. The reduced
  // firm opens with the instruments book empty, as it opens
  // with no share holdings.
  const instrumentsBook = instrumentsOf(state);
  let instrumentsProceedsCents = 0;
  let instrumentsBasisCents = 0;
  let instrumentsLiquidatedCount = 0;
  let instrumentsStruckCount = 0;
  let instrumentsDischargedCount = 0;
  for (const [fundId, pos] of Object.entries(instrumentsBook.etfHoldings)) {
    if (pos.shares <= 0) continue;
    const record = etfRecord(fundId);
    const price = record ? etfPriceCents(data, record, judgedOn) : null;
    if (price === null) {
      instrumentsStruckCount += 1;
      continue;
    }
    instrumentsBasisCents += pos.totalCostBasisCents;
    instrumentsProceedsCents += bankruptcySacrificeCents(price * pos.shares);
    instrumentsLiquidatedCount += 1;
  }
  for (const position of instrumentsBook.options) {
    const mark = optionPositionMarkCents(data, position, judgedOn);
    if (mark === null) {
      instrumentsStruckCount += 1;
      continue;
    }
    if (position.side === "short" || position.side === "shortPut") {
      instrumentsDischargedCount += 1;
      continue;
    }
    instrumentsBasisCents += position.premiumCents;
    instrumentsProceedsCents += bankruptcySacrificeCents(Math.max(mark, 0));
    instrumentsLiquidatedCount += 1;
  }
  for (const position of instrumentsBook.indexOptions) {
    const spec = indexContractSpec(position.contractSymbol);
    if (!spec) {
      instrumentsStruckCount += 1;
      continue;
    }
    if (position.side === "short" || position.side === "shortPut") {
      instrumentsDischargedCount += 1;
      continue;
    }
    const perContract = indexPremiumCentsPerContract({
      data,
      spec,
      isPut: position.side === "longPut",
      strikeHundredths: position.strikeHundredths,
      on: judgedOn,
      expiryYear: position.expiryYear,
      expiryMonth: position.expiryMonth,
    });
    instrumentsBasisCents += position.premiumCents;
    instrumentsProceedsCents += bankruptcySacrificeCents(
      Math.max(perContract, 0) * position.contracts
    );
    instrumentsLiquidatedCount += 1;
  }
  nextCash += instrumentsProceedsCents;
  const instrumentsSentence =
    instrumentsLiquidatedCount + instrumentsStruckCount + instrumentsDischargedCount >
    0
      ? ` Its instruments book was settled with the rest: ${instrumentsLiquidatedCount === 1 ? "one position" : `${instrumentsLiquidatedCount} positions`} with a standing price ${instrumentsLiquidatedCount === 1 ? "was" : "were"} sold at sacrifice prices for ${formatMoney(instrumentsProceedsCents)}${instrumentsStruckCount > 0 ? `, and ${instrumentsStruckCount === 1 ? "one position" : `${instrumentsStruckCount} positions`} with no standing price ${instrumentsStruckCount === 1 ? "was" : "were"} struck from the book` : ""}${instrumentsDischargedCount > 0 ? `, and the written positions' obligations were discharged with the old book` : ""}.`
      : "";

  // The ventures are realized with the firm's own book: an unsettled
  // holding is worth what it stands marked at on the judgment morning,
  // and that value is raised into the firm's cash before the wage
  // priority is computed. A settled holding is history and raises
  // nothing. A holding's unpaid pledge is discharged with the rest of
  // the old book's debts, and the reduced firm opens with no venture
  // standing.
  const ventureRealizedCents = getVentureRaisableCents(state);
  nextCash += ventureRealizedCents;

  // The backlog lands with the rest (Bug Sweep 2, Ruling 1 —
  // Gregory's ruling, Dec 29, 2026): the settlements standing
  // over in the back office are the firm's own struck
  // settlements — a composition marshals the debtor's
  // receivables with the rest of the estate — and the
  // judgment's stated figure counted them from the start, so
  // the road settles by the figure the choice of roads was
  // made from. Their dividends and realized parts land on
  // the counters the weekly release lands them on, and the
  // book opens with nothing standing over. Client money
  // never stands in the backlog (Decision 98): the book
  // wraps the firm book's settlements alone, as it was
  // built to.
  const backlogBook = state.backOffice ?? createEmptyBackOfficeState();
  const backlogLandedCents = getBacklogRaisableCents(state);
  nextCash += backlogLandedCents;
  const nextBackOffice: GameState["backOffice"] = {
    ...backlogBook,
    pendingSettlementCents: 0,
    pendingDividendsCents: 0,
    pendingRealizedCents: 0,
    pendingSettlementSince: null,
    // The book's debt side settles here beside its asset
    // side (Bug Sweep 2, C-2): an examination fine standing
    // owing is a debt of the old book, discharged on this
    // road as its other debts are, and never collected from
    // the reduced firm.
    examinationFineOwedCents: 0,
  };
  const nextVentureBook: GameState["ventureBook"] = {
    ...(state.ventureBook ?? createEmptyVentureBook(state.currentDate)),
    holdings: [],
    // A pledge still in the post is the old book's unseated word:
    // it is discharged with the rest of the old book's debts, and
    // no confirmation seats it for the reduced firm (Family 6).
    pendingPledges: [],
  };

  // The wage priority is paid first (Decision 105): each broker's
  // claim is the owing of the standing window — the window's weekly
  // paydays at the standing wage — with the share owing beside it,
  // capped per broker at the era statute's figure; the claims are
  // paid in roster order from the cash the sale raised, before the
  // firm keeps anything, and what the raised cash cannot reach is
  // discharged with the rest. The judgment carries the claims it
  // froze (Step 7 — Staffing and Broker Pay), and the cap and the
  // window key at their choice points above. A judgment written
  // before the roster stood carries no claims: its two owing
  // figures read as the one claim in the head broker's name — the
  // single-line reading this road was built under, kept entire.
  const wageClaims: WageClaim[] = judgment.wageClaims ?? [
    {
      brokerId: HEAD_BROKER_ID,
      brokerName: HEAD_BROKER_NAME,
      salaryOwedCents: judgment.salaryOwedCents,
      shareOwedCents: judgment.shareOwedCents,
    },
  ];
  const wageCapCents = wagePriorityCapCentsOn(judgedOn);
  const wageWindowWeeks = wagePriorityWindowWeeksOn(judgedOn);
  const wageWeeklyCents = brokerPayRuleOn(judgedOn).weeklySalaryCents;
  let priorityPaidCents = 0;
  for (const claim of wageClaims) {
    const claimCents = wagePriorityClaimCents(
      claim,
      wageCapCents,
      wageWindowWeeks,
      wageWeeklyCents
    );
    const paidHere = Math.min(claimCents, Math.max(nextCash, 0));
    nextCash -= paidHere;
    priorityPaidCents += paidHere;
  }
  const totalOwedCents = wageClaims.reduce(
    (sum, claim) => sum + claim.salaryOwedCents + claim.shareOwedCents,
    0
  );
  const dischargedCents = totalOwedCents - priorityPaidCents;

  // The standing is lost: every open key client's standing falls to the
  // ceiling, and the pooled book's with it. A closed account's record is
  // history and is not rewritten. No client's cash or holdings move —
  // the wall of Decision 98 stands entire.
  const nextClientBook: GameState["clientBook"] = {
    ...state.clientBook,
    keyClients: state.clientBook.keyClients.map((account) =>
      account.closedDate === null &&
      account.standing > BANKRUPTCY_STANDING_CEILING
        ? { ...account, standing: BANKRUPTCY_STANDING_CEILING }
        : account
    ),
    pooled: {
      ...state.clientBook.pooled,
      standing: Math.min(
        state.clientBook.pooled.standing,
        BANKRUPTCY_STANDING_CEILING
      ),
    },
  };

  // The circle feels the fall with the rest (Step 8 — Social
  // Books; Decision 86): every standing member's regard is capped
  // at the same ceiling, once, at the taking of this road — the
  // reference build reads the cap off the bankruptcy record in its
  // reconcile; this build's road is taken once per judgment, and
  // the cap lands here, at the same moment and on the same terms.
  // Member money does not move: the wall of Decision 98 stands
  // entire for the circle as for the client book.
  let circleCappedCount = 0;
  const nextCircle: GameState["circle"] = state.circle
    ? {
        ...state.circle,
        members: state.circle.members.map((member) => {
          if (
            member.account.closedDate !== null ||
            member.account.standing <= BANKRUPTCY_STANDING_CEILING
          ) {
            return member;
          }
          circleCappedCount += 1;
          return {
            ...member,
            account: {
              ...member.account,
              standing: BANKRUPTCY_STANDING_CEILING,
              history: [
                {
                  id: `circle-judgment-cap-${member.investorId}-${judgedOn}`,
                  date: state.currentDate,
                  category: "client" as const,
                  summary:
                    "The firm's judgment capped his standing in the circle at the ceiling the road sets, to be earned back.",
                  cashDeltaCents: 0,
                },
                ...member.account.history,
              ],
            },
          };
        }),
      }
    : state.circle;

  const priorityClause = `under the wage priority of ${wagePriorityCitationOn(judgedOn)} — no broker more than ${formatMoney(wagePriorityCapCentsOn(judgedOn))}, and only the owing of ${wagePriorityWindowWordsOn(judgedOn)} counted`;
  const prioritySentence =
    priorityPaidCents > 0 && dischargedCents > 0
      ? `Of the payroll owing, ${formatMoney(priorityPaidCents)} was paid first ${priorityClause} — and the remaining ${formatMoney(dischargedCents)} was discharged.`
      : priorityPaidCents > 0
        ? `The whole payroll owing of ${formatMoney(priorityPaidCents)} was paid first ${priorityClause}.`
        : `The wage priority could not be paid — the sale raised nothing the priority could reach — and the whole payroll owing of ${formatMoney(totalOwedCents)} was discharged.`;
  const ventureSentence =
    ventureRealizedCents > 0
      ? ` Its ventures were realized at their standing marks for ${formatMoney(ventureRealizedCents)}, and the pledges unpaid were discharged with the rest.`
      : "";
  const backlogSentence =
    backlogLandedCents !== 0
      ? ` The settlements standing over in the back office backlog, ${formatMoney(backlogLandedCents)}, landed in the firm's hand with the rest.`
      : "";
  const instructionCount = (state.standingInstructions ?? []).length;
  const instructionSentence =
    instructionCount > 0
      ? ` The house machine's standing ${instructionCount === 1 ? "instruction was" : "instructions were"} struck with the old book — ${instructionCount === 1 ? "its charge does" : "their charges do"} not carry into the reduced firm.`
      : "";
  const leaseSentence =
    judgment.leaseOwedCents > 0
      ? ` The rent owing of ${formatMoney(judgment.leaseOwedCents)} on the fixture leases was discharged with the rest of the old book, and the leases ended with the rooms.`
      : "";
  const circleSentence =
    circleCappedCount > 0
      ? ` The circle felt the fall: the regard of ${circleCappedCount === 1 ? "its one standing member" : `each of its ${circleCappedCount} standing members`} stands capped at the ceiling.`
      : "";
  // The Back Office book's debt side settles with the old
  // book (Bug Sweep 2, C-2): an examination fine standing
  // owing is a debt of the old book, discharged on this road
  // as its other debts are, and never collected from the
  // reduced firm. The backlog's standing settlements are NOT
  // the fine: they are the book's asset side, and they land
  // in the reduced firm's hand under Ruling 1 of the same
  // sweep, settled beside this discharge in the one book
  // above.
  const examinationFineDischargedCents =
    state.backOffice?.examinationFineOwedCents ?? 0;
  const fineSentence =
    examinationFineDischargedCents > 0
      ? ` The examination fine of ${formatMoney(examinationFineDischargedCents)} standing against the old book was discharged with it.`
      : "";
  const summary =
    `The firm carries on under the judgment of ${formatDateMedium(judgedOn)}. ` +
    `Its own holdings were sold at sacrifice prices for ${formatMoney(saleProceedsCents)}.${ventureSentence}${instrumentsSentence}${backlogSentence} ` +
    `${prioritySentence}${leaseSentence}${fineSentence} ` +
    `The office stands in plainer rooms, the capital stands at ${formatMoney(nextCash)}, and the standing with clients stands Shaky, to be earned back.${circleSentence}${instructionSentence}`;

  const nextState: GameState = {
    ...state,
    cashCents: nextCash,
    holdings: {},
    instruments: createEmptyInstrumentsState(),
    clientBook: nextClientBook,
    circle: nextCircle,
    ventureBook: nextVentureBook,
    // The fixtures go with the old rooms: the office steps down to
    // plainer rooms (Decision 8, road (a)). The taken leases end
    // with the rooms and their charges are discharged with the
    // rest of the old book (Step 3 — Fixture Economics, carrying
    // Step 1 judgment call 9 onto the fixture book entire): the
    // Trans-Lux lease ends, the radio purchase goes with the
    // rooms as the reference settlement clears the fixtures
    // whole, and the fixture book opens owing nothing — while its
    // anchor stands where it stood, the ticker service being a
    // standing service that no judgment ends, its months falling
    // due in the new rooms as in the old.
    transLuxOwned: false,
    transLuxLeasedSince: null,
    radioOwned: false,
    radioPurchasedDate: null,
    fixtures: {
      ...(state.fixtures ?? createEmptyFixtureState(state.currentDate)),
      leaseOwedCents: 0,
      leaseUnpaidRun: 0,
    },
    // The Technology Tree book clears with the fixtures whole
    // (Step 6): every taking the old rooms held — leases and
    // purchases alike — goes with the rooms, and the new rooms
    // open with nothing taken.
    techTree: createEmptyTechTreeState(),
    // The Back Office book as the road leaves it: the backlog
    // landed entire above, so nothing stands over into the
    // reduced firm (Ruling 1), and its examination fine
    // stands discharged in the same book (C-2). The
    // examination clock and the book's tallies stand as they
    // stood — they are the firm's own record, not a charge
    // on the new rooms.
    backOffice: nextBackOffice,
    // The instruction book clears with the old book (Bug
    // Sweep 2, Ruling 2 — Gregory's ruling, Dec 29, 2026):
    // a reorganized firm trades on fresh authority, and no
    // instruction set under the old book wakes in the
    // reduced firm if the house machine's node is taken
    // again. The machine's work mark stands as it stands —
    // a morning the chain has read, not a charge on any
    // name — and the road's record above names the strike.
    standingInstructions: [],
    // The payroll's own book opens clean (Step 7): the priority
    // paid what it paid and the rest of the owing stands
    // discharged with the rest of the old book — every roster
    // line's owing reads zero and every tally stands cleared,
    // the roster itself standing entire into the new rooms.
    staffing: {
      ...rosterOf(state),
      brokers: rosterOf(state).brokers.map((broker) => ({
        ...broker,
        periodCommissionCents: 0,
        salaryOwedCents: 0,
        shareOwedCents: 0,
      })),
    },
    cumulativeSalariesPaidCents:
      state.cumulativeSalariesPaidCents + priorityPaidCents,
    // The backlog's dividends part lands on the counter the
    // weekly release lands it on (Ruling 1).
    cumulativeDividendsCents:
      state.cumulativeDividendsCents + backlogBook.pendingDividendsCents,
    // The liquidation realizes the book's gains and losses entire:
    // the sacrifice proceeds against the whole cost basis of the
    // positions extinguished (Step 5 — Era Close). The ventures
    // realized at their marks stand in the venture account, not
    // here, exactly as their fees and outcomes always have.
    cumulativeRealizedGainsCents:
      (state.cumulativeRealizedGainsCents ?? 0) +
      (saleProceedsCents - liquidatedBasisCents) +
      (instrumentsProceedsCents - instrumentsBasisCents) +
      backlogBook.pendingRealizedCents,
    bankruptcy: {
      ...record,
      payrollOwedCents: 0,
      shareOwedCents: 0,
      owingWatchSince: null,
      owingWatchSettledThrough: null,
      pendingJudgment: null,
      events: [
        ...record.events,
        { judgment, resolvedOn: state.currentDate, road: "carryOn" },
      ],
    },
    history: [
      {
        id: `bankruptcy-carry-on-${judgedOn}`,
        date: state.currentDate,
        category: "event",
        summary,
        cashDeltaCents:
          saleProceedsCents +
          ventureRealizedCents +
          instrumentsProceedsCents +
          backlogLandedCents -
          priorityPaidCents,
      },
      ...state.history,
    ],
  };

  return {
    state: nextState,
    ok: true,
    message: `The name over the door stays: ${state.firmName} carries on, reduced, with ${formatMoney(nextCash)} in hand.`,
  };
}

/**
 * The Begin Again road (Decision 8, road (b)): the old book closes and
 * a new one opens at the era's checkpoint — the start of the current
 * era — under the name that carries over, with the founding tier, the
 * head broker, and the assistant the firm was founded with. A judgment
 * that closes the firm (Decision 255) leaves this as the only road.
 * Returns null where no judgment stands to begin again from.
 */
export function applyBeginAgain(
  data: LoadedEraData,
  state: GameState
): GameState | null {
  const record = state.bankruptcy ?? createEmptyBankruptcyState();
  if (record.pendingJudgment === null && !record.closed) {
    return null;
  }
  // The checkpoint is the first morning of the era the judgment
  // fell in (Step 4 — Era Progression): on the chained century a
  // failure in Era 5 opens the new book on Era 5's opening
  // morning, not back at 1926. The new book carries the founding
  // selection with it.
  const segment = eraSegmentOnDate(data, state.currentDate);

  // The old book's era closes at the judgment (Step 5 — Era
  // Close): its Era Report Card freezes here, marked with the
  // judgment that closed it, before the new book opens. The
  // dynasty's account survives the restart entire — the frozen
  // records carry across into the new book, where the Legacy
  // Report at the century's close reads them with the new book's
  // own. A judgment that closes the firm (Decision 255) takes
  // this same road: its era always closes at the judgment.
  const judgmentDate =
    record.pendingJudgment?.judgedOn ?? state.currentDate;
  const frozen = freezeEraClose(data, state, {
    era: state.eraBaseline?.era ?? segment?.era ?? 1,
    closingDate: judgmentDate,
    closedByJudgment: true,
    judgmentDate,
  });
  const carriedRecords = frozen
    ? frozen.state.eraCloseRecords
    : (state.eraCloseRecords ?? []);

  const fresh = createNewGame(data, {
    firmName: state.firmName,
    tier: state.tier,
    broker: state.broker,
    assistantId: state.assistantId,
    // The new book's people are the founding people (Step 13 —
    // Character Life): createNewGame seats its character book
    // from the standing views above, which never move across a
    // run's successions — the head broker and the assistant the
    // firm was founded with, as the road's own text has always
    // said. The new book's tour stands fresh, as a founding's does.
    dataSetId: state.dataSetId ?? "invented-century",
    openingDate: segment?.firstDate ?? data.dates[0] ?? "1926-01-02",
    // The street is dealt again at the closed firm's chosen count
    // (Step 8 — Social Books): the new book opens on a fresh street
    // of the checkpoint era's own register, its inheritance ledger
    // empty — the namings of the old book stand in its own records.
    rivalCount: state.rivals?.chosenCount ?? 0,
  });
  return {
    ...fresh,
    eraCloseRecords: carriedRecords,
    // The dynasty's warmed name outlives the book (Decision 90):
    // the fresh circle opens on the warmth the closed era handed
    // on, frozen into its record at the judgment above.
    circle: {
      ...fresh.circle,
      warmthCarriedIn: frozen?.record.circleWarmthAtClose ?? null,
    },
  };
}

/**
 * Era-aware Assistant commentary in character.
 * Full forms only, zero contractions.
 */
export function getAssistantBriefing(
  data: LoadedEraData,
  state: GameState
): string {
  const mood = getMarketMood(state.currentDate);
  const pendingBookOrders = state.clientBook
    ? getPendingKeyClientOrdersCount(state.clientBook)
    : 0;
  const openIpoCount = data.offerings.filter(
    (o) =>
      getOfferingStandingOnDate(o, state.newIssuesBook, state.currentDate) ===
      "open"
  ).length;
  const openVentureCirculars = state.ventureBook
    ? getOpenVentureCirculars(
        data.ventureCatalog,
        state.ventureBook,
        state.currentDate
      ).length
    : 0;
  const transLuxReady = isTransLuxAvailable(state);

  if (state.bankruptcy?.closed) {
    return "The judgment found the firm with nothing left to settle with, and the firm is closed. Its account stands read in the ledger, and a new book is the road there is.";
  }

  if (state.bankruptcy?.pendingJudgment) {
    return "A judgment of bankruptcy stands against the firm. The choice of roads — Carry On under the judgment, or Begin Again — stands in the ledger, and nothing else moves until the choice is taken.";
  }

  if (state.eraComplete) {
    return data.eraSegments.length > 1
      ? "December 2026 has closed, and this firm has weathered the full century. Open the ledger to review the house record."
      : "December 1936 has closed, and this firm has weathered the full opening decade. Open the ledger to review the house record.";
  }

  if (mood === "Exchange Panic") {
    switch (state.assistantId) {
      case "mabel":
        return "The ticker is running forty-eight minutes behind the floor, and telephones will not stop ringing. Keep cash close and read the Extra Edition at once.";
      case "elias":
        return "Panic has seized the quotation board. Check every position in the ledger before acting, and do not neglect the Client Book.";
      case "clara":
        return "The tape is a blur of red eighths from wall to wall. Steady hands survive weeks like this — verify our cash reserve before touching the board.";
    }
  }

  if (mood === "Bank Holiday") {
    return "The banks have closed across the country, and the exchange has shut its doors. Read the Morning Paper and guard the house cash carefully.";
  }

  if (mood === "Depression Low") {
    return "Quotations stand at the lowest ebb of the decade. Companies with thin reserves are failing; watch the ledger and every delisting notice.";
  }

  if (pendingBookOrders > 0) {
    return `${pendingBookOrders === 1 ? "One signed key-client order awaits" : `${pendingBookOrders} signed key-client orders await`} execution in the Client Book. Pick up the desk telephone to settle inside segregated client funds.`;
  }

  // The circle's standing calls (Step 8 — Social Books): counsel
  // standing unfollowed first, then an introduction standing
  // ready, then a member whose regard stands low.
  if (state.circle) {
    for (const member of state.circle.members) {
      if (member.account.closedDate !== null) continue;
      if (standingCounselOf(member)) {
        const name =
          circleInvestorById(data, member.investorId)?.name ??
          member.investorId;
        return `${name} has sent counsel that stands unfollowed in the Inner Circle. It stands a fortnight from the morning it was dealt, and the neglect lands when the fortnight runs.`;
      }
    }
    const netWorthCents = getNetWorthCents(data, state);
    for (const investor of data.circleRosters?.[state.circle.era]
      ?.investors ?? []) {
      const member = state.circle.members.find(
        (m) => m.investorId === investor.id
      );
      if (member && member.account.closedDate === null) continue;
      if (
        introductionStanding(data, state, investor, netWorthCents).meetable
      ) {
        return `An introduction stands ready in the Inner Circle: ${investor.name} may be met on the circle page, and an introduction left ninety days untaken withdraws.`;
      }
    }
    for (const member of state.circle.members) {
      if (member.account.closedDate !== null) continue;
      if (member.account.standing < 35) {
        const name =
          circleInvestorById(data, member.investorId)?.name ??
          member.investorId;
        return `${name} stands low in the Inner Circle, his regard at ${member.account.standing}. The circle page states what his regard is wanting.`;
      }
    }
  }

  if (openIpoCount > 0 && state.dateIndex > 0) {
    return `${openIpoCount === 1 ? "A new issue stands open" : `${openIpoCount} new issues stand open`} this morning on the New Issues Desk. Open the syndicate folder before advancing the calendar.`;
  }

  if (openVentureCirculars > 0 && state.dateIndex > 0) {
    return `${openVentureCirculars === 1 ? "A private venture circular awaits" : `${openVentureCirculars} private venture circulars await`} your pledge or pass on the Venture Desk inside the syndicate folder.`;
  }

  if (transLuxReady) {
    return "Word from the supply house: the new Trans-Lux Daylight Ticker Projector is ready for 1927. Open the brass ticker to inspect the catalog.";
  }

  if (state.transLuxOwned && state.transLuxLeasedSince === state.currentDate) {
    return "Look at that amber ribbon moving across the upper wall. Every clerk in the corridor can read the tape without leaving the desk.";
  }

  if (state.dateIndex === 0) {
    switch (state.assistantId) {
      case "mabel":
        return "The chalk is fresh, eight companies stand on the quotation board, and the first Morning Paper is on your desk. Click the wall calendar when you are ready for next Saturday.";
      case "elias":
        return "Every ledger page is ruled and balanced. Remember that office salaries settle at ten dollars each week, and every quotation trades in exact eighths.";
      case "clara":
        return "The opening bell is minutes away. Inspect the Morning Paper, place your first trade from the desk plaque, and turn the wall calendar to advance the week.";
    }
  }

  if (mood === "Bull Market") {
    return state.transLuxOwned
      ? "The Trans-Lux ribbon is racing and new listings are drawing crowds to the board. Prosperity feels effortless right now — that is when prudence pays."
      : "Volumes are rising across the board and new industrial issues are arriving. Keep an eye on valuation and cash reserves.";
  }

  if (mood === "Measured Recovery") {
    return "The room is steadier now, and new industries such as aviation are joining the list. Keep building the house capital toward the close of Era 1.";
  }

  return "The quotation board is current to Saturday's close, with zero figures from the future. Turn the wall calendar whenever you are ready to step forward.";
}


/**
 * Full-game Client Book trade execution wrapper (Decision 98 segregated wall).
 */
export function placeKeyClientTrade(
  data: LoadedEraData,
  state: GameState,
  clientId: string,
  companyID: string,
  side: "buy" | "sell",
  shares: number,
  fromPendingOrder = false,
  route: OrderRoute = "floor"
): { state: GameState; ok: boolean; message: string } {
  const company = data.companiesById[companyID];
  if (!company || !isCompanyTradableOn(company, state.currentDate)) {
    return {
      state,
      ok: false,
      message: "That company is not currently quoted on the board.",
    };
  }
  const priceQuote = getTapePriceQuoteOnDate(data, companyID, state.currentDate);
  if (priceQuote === null) {
    return {
      state,
      ok: false,
      message: "No verified quotation stands for this company today.",
    };
  }
  const priceCount = priceQuote.count;
  const unit = priceQuote.unit;
  const principalCents = settleWholeTransactionCents(priceCount, shares, unit);
  const { cents: commissionCents } = houseCommissionOn(
    priceCount,
    shares,
    unit,
    state.currentDate,
    state.commissionRatePercent ?? 100
  );
  // The execution standing (Family 8 — the Routing Line): the
  // client's order fills on the same roads as the firm's, the
  // principal read on the road it travels, the slip named on
  // the trade's own record inside the client's account.
  const terms = executionTermsOn(data, state, companyID, side, shares, route);
  if (terms?.refusal) {
    return { state, ok: false, message: terms.refusal };
  }
  return executeKeyClientTrade(
    data,
    state,
    clientId,
    companyID,
    side,
    shares,
    priceCount,
    terms ? terms.principalCents : principalCents,
    commissionCents,
    fromPendingOrder,
    terms?.note ?? null
  );
}

export function executeKeyClientPendingOrder(
  data: LoadedEraData,
  state: GameState,
  clientId: string
): { state: GameState; ok: boolean; message: string } {
  const acct = state.clientBook.keyClients.find((c) => c.id === clientId);
  if (!acct || !acct.activeOrder || acct.activeOrder.status !== "pending") {
    return {
      state,
      ok: false,
      message: "No pending order slip stands for that client today.",
    };
  }
  return placeKeyClientTrade(
    data,
    state,
    clientId,
    acct.activeOrder.companyID,
    acct.activeOrder.side,
    acct.activeOrder.shares,
    true
  );
}

/* ==================== THE SOCIAL BOOKS' DOORS (Step 8) ==================== */

/** Accepts an investor's terms and seats him in the Inner Circle, the firm's net worth read at this door for the standing-alone road. */
export function meetCircleInvestor(
  data: LoadedEraData,
  state: GameState,
  investorId: string
): { state: GameState; ok: boolean; message: string } {
  return acceptCircleMeeting(
    data,
    state,
    investorId,
    getNetWorthCents(data, state)
  );
}

/** Declines a circle meeting: the ninety-day withdrawal and its naming, where a rival stands seated. */
export function declineCircleInvestor(
  data: LoadedEraData,
  state: GameState,
  investorId: string
): { state: GameState; ok: boolean; message: string } {
  return declineCircleMeeting(data, state, investorId);
}

/** Seats a circle member's account in a broker's book (null reads as the head broker). */
export function seatCircleMemberBroker(
  state: GameState,
  investorId: string,
  brokerId: string | null
): { state: GameState; ok: boolean; message: string } {
  return seatCircleMember(state, investorId, brokerId);
}

/**
 * Full-game Inner Circle trade execution wrapper (Decision 98
 * segregated wall), priced at this one door exactly as the client
 * book's trades are priced at theirs.
 */
export function placeCircleMemberTrade(
  data: LoadedEraData,
  state: GameState,
  investorId: string,
  companyID: string,
  side: "buy" | "sell",
  shares: number,
  route: OrderRoute = "floor"
): { state: GameState; ok: boolean; message: string } {
  const company = data.companiesById[companyID];
  if (!company || !isCompanyTradableOn(company, state.currentDate)) {
    return {
      state,
      ok: false,
      message: "That company is not currently quoted on the board.",
    };
  }
  const priceQuote = getTapePriceQuoteOnDate(data, companyID, state.currentDate);
  if (priceQuote === null) {
    return {
      state,
      ok: false,
      message: "No verified quotation stands for this company today.",
    };
  }
  const principalCents = settleWholeTransactionCents(
    priceQuote.count,
    shares,
    priceQuote.unit
  );
  const { cents: commissionCents } = houseCommissionOn(
    priceQuote.count,
    shares,
    priceQuote.unit,
    state.currentDate,
    state.commissionRatePercent ?? 100
  );
  // The execution standing (Family 8 — the Routing Line): the
  // circle's paper is the out-of-town flow, and it travels the
  // same roads — the public road's strain, and the firm's own
  // wire where the house holds it (ruling 1).
  const terms = executionTermsOn(data, state, companyID, side, shares, route);
  if (terms?.refusal) {
    return { state, ok: false, message: terms.refusal };
  }
  return executeCircleMemberTrade(
    data,
    state,
    investorId,
    companyID,
    side,
    shares,
    priceQuote.count,
    terms ? terms.principalCents : principalCents,
    commissionCents,
    terms?.note ?? null
  );
}

/** Asks a confidant for counsel on one of the three asks (Decision 87), dealt at this door with the morning's quotations. */
export function askCircleCounsel(
  data: LoadedEraData,
  state: GameState,
  investorId: string,
  ask: CounselAsk,
  companyID?: string
): {
  state: GameState;
  ok: boolean;
  message: string;
} {
  const result = dealCircleCounsel(
    data,
    state,
    investorId,
    ask,
    companyID,
    (id) => getTapePriceQuoteOnDate(data, id, state.currentDate),
    (id, shares) => {
      const quote = getTapePriceQuoteOnDate(data, id, state.currentDate);
      return quote
        ? settleWholeTransactionCents(quote.count, shares, quote.unit)
        : null;
    }
  );
  return { state: result.state, ok: result.ok, message: result.message };
}

/** Works the counsel standing on a member's page at this morning's price for the named company (an inverted counsel is heeded, and no money moves). */
export function workCircleCounsel(
  data: LoadedEraData,
  state: GameState,
  investorId: string
): { state: GameState; ok: boolean; message: string } {
  const member = state.circle?.members.find(
    (m) => m.investorId === investorId
  );
  const offer = member ? standingCounselOf(member) : null;
  if (!member || !offer) {
    return {
      state,
      ok: false,
      message: "No counsel stands on that member's page.",
    };
  }
  if (offer.inverted) {
    return followCircleCounsel(data, state, investorId, 0, 0, 0);
  }
  const company = data.companiesById[offer.companyID];
  if (!company || !isCompanyTradableOn(company, state.currentDate)) {
    return {
      state,
      ok: false,
      message: "The company his counsel named is not quoted on the board today.",
    };
  }
  const priceQuote = getTapePriceQuoteOnDate(
    data,
    offer.companyID,
    state.currentDate
  );
  if (priceQuote === null) {
    return {
      state,
      ok: false,
      message: "No verified quotation stands for the company his counsel named today.",
    };
  }
  const principalCents = settleWholeTransactionCents(
    priceQuote.count,
    offer.shares,
    priceQuote.unit
  );
  const { cents: commissionCents } = houseCommissionOn(
    priceQuote.count,
    offer.shares,
    priceQuote.unit,
    state.currentDate,
    state.commissionRatePercent ?? 100
  );
  return followCircleCounsel(
    data,
    state,
    investorId,
    priceQuote.count,
    principalCents,
    commissionCents
  );
}

export function decideNewIssue(
  data: LoadedEraData,
  state: GameState,
  offeringID: string,
  bookKey: string,
  take: boolean,
  requestedShares?: number
): { state: GameState; ok: boolean; message: string } {
  return decideOfferingAllotment(
    data,
    state,
    offeringID,
    bookKey,
    take,
    requestedShares
  );
}

export function decideVentureCircular(
  data: LoadedEraData,
  state: GameState,
  ventureID: string,
  accept: boolean
): { state: GameState; ok: boolean; message: string } {
  return decideVentureCatalogCircular(data, state, ventureID, accept);
}

/**
 * Decision 113: the firm answers an election standing on a
 * venture holding — takes the adjustment on the record's terms
 * (Peru's new three percent bonds, par for par), or holds out
 * on the old claim at its mark.
 */
export function decideVentureElection(
  data: LoadedEraData,
  state: GameState,
  ventureID: string,
  take: boolean
): { state: GameState; ok: boolean; message: string } {
  return decideVentureCatalogElection(data, state, ventureID, take);
}

/**
 * Ensures saves created prior to the Client Book / New Issues / Venture Desk build
 * hydrate cleanly without refusing the firm or inventing past history.
 * Also retires the demo's legacy client account and syndicate ticket
 * (Step 2 — Legacy Deduplication, register row R18): a save written
 * before the retirement still carries both beside the real books, and
 * this function is the one door every loaded save passes through.
 */
export function ensureFullGameBooks(
  data: LoadedEraData,
  state: GameState
): GameState {
  const openingDate = data.dates[0] ?? "1926-01-02";
  let next = state;

  // Step 4 — Era Progression: a save written before the founding
  // selection and the negotiated standing stood carries neither
  // field. It reads as what it was written under — the Invented
  // Century, the only set that has ever run — and its negotiated
  // standing reads 100, the rate card itself, no discount
  // invented behind it. And a save written against a shorter
  // chain (an Era 1 save before the century loaded) carries a
  // dateIndex into the old chain: the index is repaired to the
  // save's own morning in the standing chain, so the calendar
  // resumes on the morning the save names.
  if (next.dataSetId === undefined || next.commissionRatePercent === undefined) {
    next = {
      ...next,
      dataSetId: next.dataSetId ?? "invented-century",
      commissionRatePercent: next.commissionRatePercent ?? 100,
    };
  }
  // Decision 253's letter (Gregory's ruling, Dec 28, 2026): a
  // save written before the pack sequence stood carries none,
  // and gains at this door exactly the sequence its own date
  // implies against the standing chain — the field seated,
  // and nothing else moved. A save carrying a sequence keeps
  // it as carried: whether it agrees with its morning is the
  // restore check's business (checkPackSequence), read before
  // the door at the opening, never repaired here — a door
  // that silently rewrote a disagreeing sequence would
  // unmake the check the ruling builds.
  if (next.packSequence === undefined) {
    next = {
      ...next,
      packSequence: packSequenceForDate(data, next.currentDate),
    };
  }
  if (data.dates[next.dateIndex] !== next.currentDate) {
    const repairedIndex = data.dates.indexOf(next.currentDate);
    if (repairedIndex >= 0) {
      next = { ...next, dateIndex: repairedIndex };
    } else {
      // A save whose morning stands in no chain this build has
      // shipped (bug sweep, Dec 28, 2026 — the suspicion settled
      // by probe): no writer of this build can produce one, but
      // met at the door it formerly kept whatever stale index
      // it carried, and the next step settled from that seat,
      // possibly behind the save's own morning. The index seats
      // at the last chain morning on or before the save's own,
      // so the calendar resumes forward from where the save
      // stands.
      let seat = 0;
      for (let i = 0; i < data.dates.length; i += 1) {
        if (data.dates[i]! <= next.currentDate) {
          seat = i;
        } else {
          break;
        }
      }
      next = { ...next, dateIndex: seat };
    }
  }

  // Step 2 retirement of the legacy demo systems. The legacy client's
  // cash and holdings were segregated client property at every moment
  // (Decision 98): they are returned to the client and leave with the
  // account — no cent of them enters firm cash, and no cent enters any
  // roster client's purse or the pooled book, where it would commingle.
  // A pending legacy order lapses with the account. The legacy
  // syndicate ticket is firm money, and its treatment follows the law
  // for an offering that never came (Decision 238): a subscription
  // standing taken is returned to house cash entire, on the record;
  // a ticket never taken moved no cash, and a ticket already resolved
  // settled into house cash in its own day, so neither is touched.
  const raw = state as unknown as Record<string, unknown>;
  if ("client" in raw || "venture" in raw) {
    const legacyVenture = raw.venture as
      | { status?: string; ticketCents?: number }
      | undefined;
    const cleaned: Record<string, unknown> = { ...raw };
    delete cleaned.client;
    delete cleaned.venture;
    next = cleaned as unknown as GameState;
    if (
      legacyVenture?.status === "taken" &&
      typeof legacyVenture.ticketCents === "number" &&
      legacyVenture.ticketCents > 0
    ) {
      const returnedCents = legacyVenture.ticketCents;
      next = {
        ...next,
        cashCents: next.cashCents + returnedCents,
        history: [
          {
            id: `venture-retired-${next.currentDate}`,
            date: next.currentDate,
            category: "venture",
            summary: `The retired syndicate subscription of ${formatMoney(returnedCents)} was returned to house cash in full, and the instrument was struck from the books.`,
            cashDeltaCents: returnedCents,
          },
          ...next.history,
        ],
      };
    }
  }
  // Step 3 — Fixture Economics: a save written while the
  // Trans-Lux stood as a $1,200 purchase carries the old
  // purchased-date field and no fixture book. The conversion
  // treatment: the service stands leased from the morning it
  // was installed; the fixture book opens with its anchor at
  // the save's own morning, so no rent is charged backward for
  // the months the purchase form covered; and no part of the
  // purchase price is refunded — the record directs neither a
  // back-charge nor a refund, and the months the firm held the
  // machine under the old form stand as the consideration for
  // what was paid (compare Decision 193: no month paid stands
  // repaid). The rent runs from the next monthly settlement
  // forward. A save already carrying the fixture book in the
  // new shape passes this door untouched.
  const rawFixtureShape = next as unknown as Record<string, unknown>;
  if (
    !("fixtures" in rawFixtureShape) ||
    "transLuxPurchasedDate" in rawFixtureShape
  ) {
    const legacyTransLux = rawFixtureShape as {
      transLuxOwned?: boolean;
      transLuxPurchasedDate?: string | null;
      fixtures?: FixtureState;
    };
    const cleanedFixtureShape: Record<string, unknown> = {
      ...rawFixtureShape,
    };
    delete cleanedFixtureShape.transLuxPurchasedDate;
    next = {
      ...(cleanedFixtureShape as unknown as GameState),
      fixtures:
        legacyTransLux.fixtures ?? createEmptyFixtureState(next.currentDate),
      transLuxLeasedSince: legacyTransLux.transLuxOwned
        ? (legacyTransLux.transLuxPurchasedDate ?? next.currentDate)
        : null,
      radioOwned:
        (rawFixtureShape.radioOwned as boolean | undefined) ?? false,
      radioPurchasedDate:
        (rawFixtureShape.radioPurchasedDate as string | null | undefined) ??
        null,
    };
  }
  // Step 6 — Technology Tree: a save written before the tree
  // stood carries the Trans-Lux lease and the radio purchase on
  // their own fields and no tree book. Those standings seat as
  // holdings at their own mornings — the lease from the morning
  // it was taken, the purchase from the morning it was bought —
  // so the tree governs them from this door forward: no cent
  // moves, no rent is charged backward (the fixture book's
  // anchor already stands where the Step 3 door set it), and no
  // standing is invented for a service the save never took. A
  // save already carrying the tree book passes untouched.
  if (!next.techTree) {
    next = { ...next, techTree: seatTechTreeFromLegacyFields(next) };
  }
  // Step 7 — Staffing and Broker Pay: a save written while the
  // payroll stood as one line carries no roster, and its whole
  // standing payroll owing stands on the bankruptcy record's
  // single aggregate. The roster seats onto the save at this
  // door: the head broker alone — the only broker such a save
  // has ever had — carrying the standing aggregate as his own
  // salary owing, so the next settlement pays it on his line
  // exactly as the single-line settlement would have paid it.
  // No cent moves at the seating: the aggregate and the line
  // read the same figure, and the record's share part — which
  // no save of that era carries — opens at zero. A save already
  // carrying the roster passes untouched; a record carrying the
  // roster but no share part reads its share as zero.
  if (!next.staffing) {
    const standingOwing = next.bankruptcy?.payrollOwedCents ?? 0;
    const headBroker = createStaffingState(next.currentDate).brokers[0]!;
    next = {
      ...next,
      staffing: {
        brokers: [{ ...headBroker, salaryOwedCents: standingOwing }],
      },
      bankruptcy: {
        ...(next.bankruptcy ?? createEmptyBankruptcyState()),
        shareOwedCents: next.bankruptcy?.shareOwedCents ?? 0,
      },
    };
  } else if (
    next.bankruptcy &&
    next.bankruptcy.shareOwedCents === undefined
  ) {
    next = {
      ...next,
      bankruptcy: { ...next.bankruptcy, shareOwedCents: 0 },
    };
  }
  if (!next.clientBook) {
    const seeded = seedClientBook(data.clientRoster, next.tier, openingDate);
    const reconciled =
      next.currentDate > openingDate
        ? reconcileClientBookStep(
            data,
            seeded,
            next.tier,
            openingDate,
            openingDate,
            next.currentDate,
            applyActionsToBook
          ).book
        : seeded;
    next = { ...next, clientBook: reconciled };
  }
  // Tech Remedy Family 3 — the Selectric ruling (Gregory's
  // ruling, Dec 29, 2026): a save written before the office's
  // typed paper carried a pace carries no struck
  // confirmations standing on its client book. The empty desk
  // seats at this door: no confirmation is invented for a
  // trade the save's own history does not record, no line is
  // written into any client's history, and no cent moves —
  // the save's trades stand exactly as the save left them,
  // and the queue governs only the trades worked from this
  // morning forward. A book already carrying its queue
  // passes untouched, field for field.
  if (next.clientBook.pendingConfirmations === undefined) {
    next = {
      ...next,
      clientBook: { ...next.clientBook, pendingConfirmations: [] },
    };
  }
  // Bug Sweep 2, Ruling 3 — the dispute record's keeping
  // (Gregory's ruling, Dec 29, 2026): a save written before
  // the account's record kept the window's trades carries
  // only its standing last-settled trade. The door seats the
  // record from it entire: the trade the save carries
  // becomes the record's single entry, standing in the
  // window it stands in, disputable on the standing terms —
  // no trade is invented, no window is widened, and no cent
  // moves. An account carrying no settled trade gains no
  // record, and a book already carrying its records passes
  // untouched, field for field.
  if (
    next.clientBook.keyClients.some(
      (account) =>
        account.settledTrades === undefined &&
        account.lastSettledTrade != null
    )
  ) {
    next = {
      ...next,
      clientBook: {
        ...next.clientBook,
        keyClients: next.clientBook.keyClients.map((account) =>
          account.settledTrades === undefined && account.lastSettledTrade
            ? { ...account, settledTrades: [account.lastSettledTrade] }
            : account
        ),
      },
    };
  }
  if (!next.newIssuesBook) {
    next = { ...next, newIssuesBook: createEmptyNewIssuesBook(next.currentDate) };
  }
  if (!next.ventureBook) {
    next = { ...next, ventureBook: createEmptyVentureBook(next.currentDate) };
  }
  if (!next.bankruptcy) {
    next = { ...next, bankruptcy: createEmptyBankruptcyState() };
  }
  // Step 5 — Era Close: a save written before the era close stood
  // carries no lifetime venture totals on its venture book, no
  // realized-gains counter, no era baseline, and no frozen
  // records. The venture totals seat from the standing holdings'
  // own totals, exactly what the reconcile's differences would
  // have carried. The era baseline seats fresh at the save's own
  // standing morning from the living state — the reference
  // build's fresh-seat pattern: no boundary is invented behind
  // it, and the standing era's card reads from this morning
  // forward. The realized-gains counter opens at nothing: gains
  // realized before this morning stand inside the firm's cash
  // and cost basis already, and none is reconstructed.
  // Family 6 — the Messages: a save written before pledges stood
  // in the post carries no pending pledges on its venture book;
  // the field seats empty, and nothing else on the book moves.
  if (next.ventureBook.pendingPledges === undefined) {
    next = {
      ...next,
      ventureBook: { ...next.ventureBook, pendingPledges: [] },
    };
  }
  // Peru's election announcement (Gregory's ruling, Dec 29,
  // 2026): a save written before the announcement stood may
  // carry an election already standing on a holding — raised
  // in that save's own past, in weeks when the assistant's
  // line did not exist to speak it. The door seats the
  // announcement due on such a holding, and the next weekly
  // reconcile speaks it once. A holding whose announcement
  // stands recorded either way keeps it as recorded, and a
  // holding with no election standing is untouched — a save
  // whose Peru claim already landed on its holdout branch
  // under the old build keeps its decided past, exactly as
  // the election machinery's own door left it.
  if (
    next.ventureBook.holdings.some(
      (h) =>
        h.pendingElectionStageId !== undefined &&
        !h.settled &&
        h.electionAnnouncementDue === undefined
    )
  ) {
    next = {
      ...next,
      ventureBook: {
        ...next.ventureBook,
        holdings: next.ventureBook.holdings.map((h) =>
          h.pendingElectionStageId !== undefined &&
          !h.settled &&
          h.electionAnnouncementDue === undefined
            ? { ...h, electionAnnouncementDue: true }
            : h
        ),
      },
    };
  }
  if (
    next.ventureBook.cumulativeFeesCollectedCents === undefined ||
    next.ventureBook.cumulativeOutcomesSettledCents === undefined
  ) {
    next = {
      ...next,
      ventureBook: {
        ...next.ventureBook,
        cumulativeFeesCollectedCents:
          next.ventureBook.cumulativeFeesCollectedCents ??
          next.ventureBook.holdings.reduce(
            (sum, h) => sum + h.feesCollectedCents,
            0
          ),
        cumulativeOutcomesSettledCents:
          next.ventureBook.cumulativeOutcomesSettledCents ??
          next.ventureBook.holdings.reduce(
            (sum, h) => sum + (h.settled ? h.settledOutcomeCents : 0),
            0
          ),
      },
    };
  }
  if (
    next.cumulativeRealizedGainsCents === undefined ||
    next.eraBaseline === undefined ||
    next.eraCloseRecords === undefined
  ) {
    next = {
      ...next,
      cumulativeRealizedGainsCents: next.cumulativeRealizedGainsCents ?? 0,
      eraCloseRecords: next.eraCloseRecords ?? [],
    };
    next = { ...next, eraBaseline: seatEraBaseline(data, next) };
  }
  // Step 8 — Social Books: a save written before the social books
  // stood carries neither. The books seat onto the save at this
  // door, from the state it carries: the circle opens fresh at the
  // save's own standing morning, in the era the save stands in, no
  // warmth carried in — no circle stood in that save's past to
  // warm one. The street seats as it stands in such a save: no
  // founding choice was ever put to it, so no street was called
  // for and none stands, and the book says so on its face
  // (seatedFromStandingConfig), where a street dealt later can be
  // told from a street never chosen. No cent moves at the seating:
  // the social books hold no firm money, and no member account
  // exists to seat money into.
  if (!next.circle || !next.rivals) {
    const standingEra = eraNumberOnDate(data, next.currentDate);
    next = {
      ...next,
      circle:
        next.circle ??
        createEmptyCircleBook(standingEra, next.currentDate, null),
      rivals:
        next.rivals ??
        seatRivals(
          rivalRosterForEra(data, standingEra),
          firmSeedFor(next),
          0,
          next.currentDate,
          true
        ),
    };
  }
  // Step 9 — Population Provenance: a save written before this
  // step holds standings taken under the population the engine
  // authored in its own code, and those standings carry no terms
  // of their own. The door seats each taken standing's record
  // into the save, so the standing settles on the terms it was
  // taken under, entire. A venture holding seats from the
  // retired catalog's terms of record first (the annex in
  // legacyTerms.ts — the standings were taken under those
  // records, stage ids and all), then from the standing register
  // where the record stands there. An offering decision seats
  // from the retired desk's terms, from the packs' own standing
  // records where the offering stands there still, or — for the
  // retired desk's generated roster offerings — from a
  // reconstruction off the decision's own figures and the
  // company's own record. No cent moves at the seating and no
  // figure is repriced: the seated record is the standing's own
  // past, carried forward. A save whose standings all carry
  // their terms passes this door untouched.
  {
    let seatedAny = false;
    const nextHoldings = next.ventureBook.holdings.map((h) => {
      if (h.record) return h;
      const terms =
        RETIRED_VENTURE_TERMS.find((v) => v.id === h.ventureID) ??
        data.ventureCatalog.find((v) => v.id === h.ventureID);
      if (!terms) return h;
      seatedAny = true;
      return {
        ...h,
        record: { ...terms, stages: terms.stages.map((s) => ({ ...s })) },
      };
    });
    const nextDecisions = next.newIssuesBook.decisions.map((d) => {
      if (d.action !== "taken" || d.offering) return d;
      const terms =
        RETIRED_OFFERING_TERMS.find((o) => o.id === d.offeringID) ??
        data.offerings.find((o) => o.id === d.offeringID) ??
        reconstructRetiredRosterOffering(data, d);
      if (!terms) return d;
      seatedAny = true;
      return {
        ...d,
        offering: {
          ...terms,
          stages: terms.stages?.map((s) => ({ ...s })),
        },
      };
    });
    if (seatedAny) {
      next = {
        ...next,
        ventureBook: { ...next.ventureBook, holdings: nextHoldings },
        newIssuesBook: { ...next.newIssuesBook, decisions: nextDecisions },
      };
    }
  }
  // Step 10 — Instruments: a save written before the instruments
  // book stood carries none of it — no options desk, no index
  // desk, no fund standings, and no client-side instrument
  // fields (those read as absent on the accounts themselves, the
  // shape they were written in). The book seats empty at this
  // door: no contract is invented for a past the save never
  // held, no position is repriced, and no cent moves — the
  // firm's cash, every holding, and every client account stand
  // exactly as the save left them. A save already carrying the
  // book passes untouched.
  if (!next.instruments) {
    next = { ...next, instruments: createEmptyInstrumentsState() };
  }
  // Step 13 — Character Life: a save written before the
  // character book stood carries none of it — the head broker
  // stands in it only as the portrait bundle, and the assistant
  // only as her seat. The door seats the book from the save's
  // own standing views: the head broker read back from the
  // portrait the save carries, at the tenure the era's own
  // opening gives, and the assistant as the character her seat
  // has always named. No cent moves and no standing changes:
  // the people the save played with are the people it opens
  // with. A save already carrying the book passes untouched.
  if (!next.characters) {
    const standingSegment = eraSegmentOnDate(data, next.currentDate);
    next = {
      ...next,
      characters: createCharacterLife({
        openingYear: standingSegment
          ? Number(standingSegment.firstDate.slice(0, 4))
          : Number(next.currentDate.slice(0, 4)) || 1926,
        brokerAppearance: next.broker,
        assistantId: next.assistantId,
      }),
    };
  }
  // Decision 34 — the capacity judgment: a save written before
  // the judgment stood carries no seated month. The first
  // sight of the household seats its month silently, as the
  // reference build's late-seated tray invents no letters
  // behind itself: the firm is judged first at the turning of
  // the next month, on the book as it then stands. No cent
  // moves and no standing moves at the seating. A save already
  // carrying its month passes untouched.
  if (
    next.lastCapacityMonthKey === undefined ||
    next.lastCapacityMonthKey === null
  ) {
    next = {
      ...next,
      lastCapacityMonthKey: next.currentDate.slice(0, 7),
    };
  }
  // Decision 262 — the brokers' own work (Gregory's ruling,
  // Dec 29, 2026): a save written before the brokers worked
  // their books carries no firm-book assignment on any
  // broker, no activity record, and no worked-week mark. The
  // door seats the established defaults entire: every broker
  // stands unassigned — no broker is made an assignee behind
  // the player's back — with an empty record of work, and the
  // mark seats at the honest never (null), the weekly chain
  // working each morning once as it reaches it and no week
  // behind the save standing worked twice, the chain's own
  // forward motion being the guard. No cent moves and no
  // order is worked at the seating: the save's books stand
  // exactly as the save left them, and the brokers' first
  // work falls at the next week's step. A save already
  // carrying the fields passes untouched, field for field.
  // Family 11 of the tech-remedy walk — the standing guard
  // (Gregory's ruling, Dec 29, 2026): a save written before
  // the guard's attempts stood carries no read-morning mark.
  // The door seats the established default: the mark at the
  // honest never (null), the weekly chain reading each
  // morning once as it reaches it and no week behind the
  // save read behind its back. No cent moves and no standing
  // moves at the seating. A save already carrying the mark
  // passes untouched.
  if (next.lastSecurityAttemptDate === undefined) {
    next = { ...next, lastSecurityAttemptDate: null };
  }
  if (
    next.lastBrokerWorkDate === undefined ||
    next.staffing.brokers.some(
      (broker) =>
        broker.firmBookAssigned === undefined || broker.activity === undefined
    )
  ) {
    next = {
      ...next,
      lastBrokerWorkDate: next.lastBrokerWorkDate ?? null,
      staffing: {
        ...next.staffing,
        brokers: next.staffing.brokers.map((broker) => ({
          ...broker,
          firmBookAssigned: broker.firmBookAssigned ?? false,
          activity: broker.activity ?? createEmptyBrokerActivity(),
        })),
      },
    };
  }
  // Staff Competition and Skills (Gregory's directive, Dec
  // 29, 2026): a save written before the staff market stood
  // carries no read-morning mark, no takings record, and no
  // market fields on any broker. The door seats the
  // established defaults entire: the mark at the honest
  // never (null) — the monthly taking waits for a seated
  // mark, so no month behind the save is harvested behind
  // its back; the takings record empty — no candidate is
  // un-taken by the seating; and every broker at the first
  // grade, no weeks of the market's service counted, no
  // training bought, no agreed wage, and no demand standing
  // — no broker is made seasoned, engaged, or courted
  // behind the player's back. The service the save's own
  // past holds is not reconstructed: the market counts from
  // this morning forward, as the capacity judgment seats
  // its month. No cent moves and no order is worked at the
  // seating: the save's books stand exactly as the save left
  // them. A save already carrying the fields passes
  // untouched, field for field.
  if (
    next.lastStaffMarketDate === undefined ||
    next.staffing.marketTaken === undefined ||
    next.staffing.brokers.some(
      (broker) =>
        broker.skillLevel === undefined ||
        broker.serviceWeeks === undefined ||
        broker.trainedLevels === undefined ||
        broker.agreedWeeklySalaryCents === undefined ||
        broker.standingDemand === undefined
    )
  ) {
    next = {
      ...next,
      lastStaffMarketDate: next.lastStaffMarketDate ?? null,
      staffing: {
        ...next.staffing,
        marketTaken: next.staffing.marketTaken ?? [],
        brokers: next.staffing.brokers.map((broker) => ({
          ...broker,
          skillLevel: broker.skillLevel ?? 0,
          serviceWeeks: broker.serviceWeeks ?? 0,
          trainedLevels: broker.trainedLevels ?? 0,
          agreedWeeklySalaryCents: broker.agreedWeeklySalaryCents ?? null,
          standingDemand: broker.standingDemand ?? null,
        })),
      },
    };
  }
  // Family 8 — the Routing Line (Gregory's rulings, Dec 29,
  // 2026): a save written before the routing line stood carries
  // no standing instructions and no instruction-work mark. The
  // door seats the established defaults entire: the instruction
  // book stands empty — no rule is invented behind the player's
  // back, and no name stands worked that the player did not
  // name — and the mark seats at the honest never (null). No
  // cent moves and no order is worked at the seating: the
  // save's books stand exactly as the save left them, and the
  // machine's first work falls at the next week's step, on
  // instructions the player sets after the save opens. A save
  // already carrying the fields passes untouched, field for
  // field.
  if (
    next.standingInstructions === undefined ||
    next.lastInstructionWorkDate === undefined
  ) {
    next = {
      ...next,
      standingInstructions: next.standingInstructions ?? [],
      lastInstructionWorkDate: next.lastInstructionWorkDate ?? null,
    };
  }
  // Tech Remedy Family 10 — the Back Office book (Gregory's
  // rulings, Dec 29, 2026): a save written before the back
  // office stood carries no book. The door seats the empty
  // book entire, its examination clock seated at the last
  // examination year behind the save's own morning, so no
  // firm is examined for a year behind itself and no
  // settlement behind the save stands over. No cent moves
  // and no standing moves at the seating. A save already
  // carrying the book passes untouched.
  if (next.backOffice === undefined) {
    next = { ...next, backOffice: seatBackOfficeAtDoor(next) };
  }
  // Bug Sweep 2, Ruling 7 — the act-notice carry (Gregory's
  // ruling, Dec 30, 2026): a save written before the carry
  // stood carries none. The door seats the empty carry: no
  // notice is invented for an act behind the save, no cent
  // moves, and the first acts taken after the save opens
  // carry into its next paper entire. A save already
  // carrying the field passes untouched.
  if (next.carriedActNotices === undefined) {
    next = { ...next, carriedActNotices: [] };
  }
  // The Bookkeeping Machines remedy (Gregory's ruling,
  // Dec 29, 2026): a save written before the bookkeeping book
  // stood carries none of it — no closing clock, no standing
  // error, no tallies. The door seats the book entire with
  // the established defaults: its month the save's own month,
  // silently, as the capacity judgment's month seats — so no
  // firm is ever figured for a month behind itself, no error
  // is invented for a past the save never figured, and no cent
  // moves. A save already carrying the book passes untouched,
  // field for field.
  if (!next.bookkeeping) {
    next = {
      ...next,
      bookkeeping: createEmptyBookkeepingState(next.currentDate),
    };
  }
  return next;
}

// The save store itself — the firm book of multiple saved
// firms, its legacy-slot adoption, and its portable form —
// stands in engine/saves.ts (Step 12 — Saves and Settings;
// register row R39). The single slot this file kept before
// that step is adopted into the book there; the save door
// above (ensureFullGameBooks) is unchanged, and every save
// still passes through it at its opening.
