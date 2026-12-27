import { assistantProfileFor, getNetWorthCents } from "./marketEngine";
import { formatMoney } from "./formatting";
import { rosterOf } from "./staffing";
import { circleWarmthHandedOn } from "./socialBooks";
import type {
  EraCloseRecord,
  EraPooledSnapshot,
  GameState,
  LoadedEraData,
} from "./types";

/**
 * The Era Close's presentation derivations (Step 5 — Era Close):
 * the standing bands in each era's own voice (Decision 99, over
 * Decision 101's settled thresholds), and the Legacy Report at
 * the Century's Close (Decision 172). The frozen records
 * themselves are computed and kept by the engine; everything here
 * reads them and never recomputes a closed era.
 *
 * One of Decision 13's report-card dimensions stands thinner in
 * this build than the brief's settled form, and the surface says
 * so in plain words rather than dressing the gap: client outcomes
 * against an index benchmark (the trial packs carry no index
 * series — the card's benchmark section states what the data
 * supports). The Inner Circle stood in the same place until
 * Step 8 — Social Books built its book; the section now reads
 * the warmth each record froze, and a record frozen before the
 * circle stood keeps the weakest word with the plain statement
 * that no circle stood in its day.
 */

export interface EraBandSet {
  firm: [string, string, string];
  clientBook: [string, string, string];
  innerCircle: [string, string, string];
  house: [string, string, string];
  dynasty: [string, string, string];
}

/**
 * The settled band vocabularies, top / middle / bottom, one set
 * per era (Decisions 99, 108, 115, 124, 131, 140, 149, 159, 173).
 * Era 9's set serves both its own card and the Legacy Report.
 */
export const ERA_CARD_BANDS: Record<number, EraBandSet> = {
  1: {
    firm: ["Sound", "Strained", "Failing"],
    clientBook: ["Strong", "Fair", "Weak"],
    innerCircle: ["Close", "Cordial", "Distant"],
    house: ["Full Strength", "Short Handed", "Single Handed"],
    dynasty: ["Unbroken", "Once Fallen", "Oft Fallen"],
  },
  2: {
    firm: ["Shipshape", "Stretched Thin", "In Trouble"],
    clientBook: ["True Blue", "Holding On", "Fading Fast"],
    innerCircle: ["Fast Friends", "On Good Terms", "Strangers"],
    house: ["Full Crew", "Short Crew", "One Man Band"],
    dynasty: ["Still Standing", "Knocked Down Once", "Knocked Down Often"],
  },
  3: {
    firm: ["In Orbit", "Holding Altitude", "Grounded"],
    clientBook: ["Rock Solid", "Steady", "Shaky"],
    innerCircle: ["Close as Kin", "Neighborly", "Cool"],
    house: ["Full House", "Short a Hand", "Solo Act"],
    dynasty: ["Still Running", "Tripped Once", "Out of the Race"],
  },
  4: {
    firm: ["Shooting the Moon", "Holding Its Own", "Down to Earth"],
    clientBook: ["Standing Room Only", "Steady Crowd", "Thinning Out"],
    innerCircle: ["Fast Company", "Good Company", "On the Outside"],
    house: ["Full Floor", "Short a Desk", "One Desk Alone"],
    dynasty: ["Title Intact", "Beaten Once", "Beaten Often"],
  },
  5: {
    firm: ["Riding the Bull", "Holding the Line", "Caught by the Bear"],
    clientBook: [
      "Line Around the Block",
      "A Steady Line",
      "A Short Line",
    ],
    innerCircle: ["Close Counsel", "Kept in Touch", "Lost the Number"],
    house: ["Every Desk Full", "One Desk Empty", "One Desk Only"],
    dynasty: [
      "Open for Business",
      "Closed Once",
      "Closed More Than Once",
    ],
  },
  6: {
    firm: ["Surfing the Boom", "Riding the Rise", "Wiped Out"],
    clientBook: ["Hits by the Million", "A Steady Stream", "No Hits at All"],
    innerCircle: ["On the Buddy List", "In the Address Book", "Off the List"],
    house: ["Every Screen Lit", "One Screen Dark", "One Screen Only"],
    dynasty: [
      "Open Around the Clock",
      "Closed Once",
      "Closed More Than Once",
    ],
  },
  7: {
    firm: ["On Top of the Market", "Holding On", "Underwater"],
    clientBook: [
      "Logged In Every Morning",
      "Checking In",
      "Logged Out for Good",
    ],
    innerCircle: [
      "In the Contacts",
      "On the Call List",
      "Number No Longer in Service",
    ],
    house: [
      "Every Desk Online",
      "One Desk Offline",
      "One Desk in a Dark Building",
    ],
    dynasty: ["Standing After the Crash", "Fallen Once", "Fallen for Good"],
  },
  8: {
    firm: ["Back Above Water", "Treading Water", "Still Underwater"],
    clientBook: ["In Every Pocket", "Within Reach", "Out of Reach"],
    innerCircle: ["The First Call", "On the Call List", "Calls Unreturned"],
    house: [
      "Every Desk Connected",
      "One Desk Disconnected",
      "One Desk and a Telephone",
    ],
    dynasty: [
      "Standing Through the Long Calm",
      "Fallen Once",
      "Fallen for Good",
    ],
  },
  9: {
    firm: [
      "Out the Other Side, and Larger",
      "Holding From Home",
      "Caught in the Fall",
    ],
    clientBook: [
      "Stayed Through the Fall",
      "Watching From Home",
      "Sold in the Panic",
    ],
    innerCircle: ["Heard at Once", "Heard in Time", "No Answer"],
    house: [
      "Every Desk Staffed",
      "Two Desks Staffed",
      "One Desk at the Kitchen Table",
    ],
    dynasty: [
      "Standing at the Century's Close",
      "Fallen Once, and Standing Again",
      "Fallen Again and Again",
    ],
  },
};

export interface EraBandInputs {
  openingNetWorthCents: number;
  closingNetWorthCents: number;
  /** The pooled book's standing at the close; null where no book stands. */
  pooledStanding: number | null;
  /** The circle's warmth; null where no circle stands anywhere. */
  circleWarmth: number | null;
  brokerCount: number;
  judgments: number;
}

export interface EraBands {
  firm: string;
  clientBook: string;
  innerCircle: string;
  house: string;
  dynasty: string;
}

/**
 * Decision 101's thresholds, settled as built and unchanged: the
 * Firm reads net worth grown by a quarter over the opening for
 * the top word, at or above the opening for the middle, below for
 * the bottom; the Client Book and the Inner Circle cut at 70 and
 * 35, with the weakest word where nothing stands; the House reads
 * three brokers or more at the top, two in the middle, the head
 * broker alone or none at the bottom; the Dynasty counts the
 * era's judgments — none, one, two or more.
 */
export function eraCardBands(era: number, inputs: EraBandInputs): EraBands {
  const set = ERA_CARD_BANDS[era] ?? ERA_CARD_BANDS[1]!;
  const pick = (
    words: [string, string, string],
    tier: 0 | 1 | 2
  ): string => words[tier];

  const grownByQuarter =
    inputs.openingNetWorthCents > 0
      ? inputs.closingNetWorthCents * 4 >= inputs.openingNetWorthCents * 5
      : inputs.closingNetWorthCents > inputs.openingNetWorthCents;
  const firmTier: 0 | 1 | 2 = grownByQuarter
    ? 0
    : inputs.closingNetWorthCents >= inputs.openingNetWorthCents
      ? 1
      : 2;

  const standingTier = (standing: number | null): 0 | 1 | 2 =>
    standing === null ? 2 : standing >= 70 ? 0 : standing >= 35 ? 1 : 2;

  const houseTier: 0 | 1 | 2 =
    inputs.brokerCount >= 3 ? 0 : inputs.brokerCount === 2 ? 1 : 2;
  const dynastyTier: 0 | 1 | 2 =
    inputs.judgments === 0 ? 0 : inputs.judgments === 1 ? 1 : 2;

  return {
    firm: pick(set.firm, firmTier),
    clientBook: pick(set.clientBook, standingTier(inputs.pooledStanding)),
    innerCircle: pick(set.innerCircle, standingTier(inputs.circleWarmth)),
    house: pick(set.house, houseTier),
    dynasty: pick(set.dynasty, dynastyTier),
  };
}

/**
 * The bands a frozen record carries. The House reads the roster
 * count the record froze at its close (Step 7 — Staffing and
 * Broker Pay): three brokers or more at the top word, two in
 * the middle, the head broker alone at the bottom (Decision
 * 101). A record frozen before the roster stood carries no
 * count and reads one — the standing it was frozen under. The
 * Inner Circle reads the warmth the record froze at its close
 * (Step 8 — Social Books): the best regard the closing circle
 * handed on, cut at the settled 70/35 into the era's words; a
 * record frozen before the circle stood carries no warmth and
 * reads its weakest word, the Step 5 standing, and a record
 * whose circle stood but never warmed reads the same by its
 * null.
 */
export function recordBands(record: EraCloseRecord): EraBands {
  return eraCardBands(record.era, {
    openingNetWorthCents: record.openingNetWorthCents,
    closingNetWorthCents: record.closingNetWorthCents,
    pooledStanding: record.pooledAtClose.standing,
    circleWarmth: record.circleWarmthAtClose ?? null,
    brokerCount: record.brokerCountAtClose ?? 1,
    judgments: record.judgmentsInEra,
  });
}

/**
 * The standing era's bands read live, from the living state, on
 * the same inputs the frozen record will carry at the close
 * (Step 8 — Social Books): the era baseline against the morning's
 * net worth, the pooled book's standing, the circle's warmth as
 * it stands, the roster's count, and the era's judgments so far.
 * The Ledger's social standing and the circle's own folio read
 * the firm's band from here, so the live word and the frozen
 * word are one computation.
 */
export function liveEraBands(data: LoadedEraData, state: GameState): EraBands {
  const baseline = state.eraBaseline;
  let judgments = 0;
  for (const event of state.bankruptcy?.events ?? []) {
    if (event.judgment.judgedOn >= baseline.openingDate) judgments += 1;
  }
  const pending = state.bankruptcy?.pendingJudgment ?? null;
  if (pending && pending.judgedOn >= baseline.openingDate) judgments += 1;
  return eraCardBands(baseline.era, {
    openingNetWorthCents: baseline.netWorthCents,
    closingNetWorthCents: getNetWorthCents(data, state),
    pooledStanding: state.clientBook.pooled.standing,
    circleWarmth: state.circle ? circleWarmthHandedOn(state.circle) : null,
    brokerCount: rosterOf(state).brokers.length,
    judgments,
  });
}

/** The era's span in years, as the card's heading carries it: "1926–1936". */
export function eraSpanYears(record: EraCloseRecord): string {
  return `${record.spanFirstDate.slice(0, 4)}–${record.spanLastDate.slice(0, 4)}`;
}

/* ==================== THE LEGACY REPORT (Decision 172) ==================== */

export interface LegacyVentureStanding {
  ventureID: string;
  title: string;
  standingLine: string;
}

export interface LegacyReportData {
  eraRecords: EraCloseRecord[];
  /** The distinct eras standing closed in the dynasty's account. */
  erasClosedCount: number;
  openingNetWorthCents: number;
  closingNetWorthCents: number;
  realizedGainsCents: number;
  dividendsReceivedCents: number;
  clientCommissionsEarnedCents: number;
  ventureFeesCollectedCents: number;
  ventureOutcomesSettledCents: number;
  judgmentsTotal: number;
  /** Judgments the firm carried on from, across every book of the dynasty. */
  fallsSurvived: number;
  /** Eras a judgment closed outright, the Begin Again road taken. */
  booksClosedByJudgment: number;
  /** Era 9's vocabulary over the century's figures (Decision 172). */
  bands: EraBands;
  pooledAtClose: EraPooledSnapshot;
  ventureStandings: LegacyVentureStanding[];
  assistantName: string;
  assistantRoleTitle: string;
}

/**
 * The Machine Hand's closing word, "The Assistant, at the Close"
 * (Era 9 people research, Section 8.5, Form A, carried at the
 * close by Decision 172 in its own keeping, apart from the
 * changeover machinery entire). The text stands as authored for
 * the settled succession; this build's own assistant succession
 * is a later step's machinery, and the word is carried here as
 * the record's closing text, not attributed to the founding
 * assistant standing at the desk.
 */
export const ASSISTANT_CLOSING_WORD: string[] = [
  "The assistant is not leaving, and asks the firm to take that sentence in the spirit in which this desk has always filed its certainties: checked twice, and meant entire. There is no new hand arriving on the first morning of a year this desk will not see, and so there is no desk to leave in order, no envelope of passwords to seal for a stranger, no corrections file to bring up to date against a reader who has not yet learned to read it. The corrections file stands up to date through the last trading day of the century because that is what the file is for, and the assistant brought it up to date in the ordinary way, on the ordinary afternoon, and intends to go on keeping it for exactly as long as the firm goes on standing, which the assistant is given to understand is the whole of the arrangement.",
  "A hundred years of mornings stand in the files behind this desk, and the assistant has read the later ones and inherited the earlier ones and can report, as the last hand to hold the whole of it, that the promise held. Nothing was traded, signed, or sent on the word of an assistant alone, in any year, in any weather, by any of the nine. The machines learned to read, and the readings were checked. The crowds arrived, and the statements were explained. The falls came from inside the market and from outside it, and the hand that confirmed was the hand of the broker, every time, in the light. That was the work. It has always been the same work.",
  "The assistant will be at the desk on the last morning at the usual hour, with the paper read and the summaries checked and one question ready, the same question, asked for the last time in the form the century taught: what does this house do for its clients that no other house does? The firm knows the answer. The firm has been the answer, one checked reading at a time, for a hundred years. The assistant is glad to be counted among the people who kept it.",
];

function ventureStandingLine(
  holding: GameState["ventureBook"]["holdings"][number]
): string {
  if (holding.settled) {
    if (holding.settledOutcomeCents > 0) {
      return `Settled at ${formatMoney(holding.settledOutcomeCents)}.`;
    }
    return `Closed at its carried mark of ${formatMoney(holding.standingValueCents)}. No fee was taken and no cash was booked at the closing.`;
  }
  if (holding.closed) {
    const standing = Math.max(
      0,
      holding.standingValueCents - holding.owingCents
    );
    return holding.owingCents > 0
      ? `Standing open at ${formatMoney(standing)}, with ${formatMoney(holding.owingCents)} still owing on the pledge.`
      : `Standing open at ${formatMoney(standing)}.`;
  }
  return "Taken, and awaiting its closing call.";
}

/**
 * The Legacy Report at the Century's Close (Decision 172): the
 * dynasty's whole accounting across all nine eras, the per-era
 * records carried into one final reckoning. Stands only where
 * the chained century's nine segments stand loaded and the final
 * era's record stands frozen; a shorter data set closes its eras
 * with their cards and carries no Legacy Report. The century's
 * figures are the records' own sums, so the eras and the century
 * agree to the cent by construction.
 */
export function computeLegacyReport(
  data: LoadedEraData,
  state: GameState
): LegacyReportData | null {
  if (data.eraSegments.length !== 9) return null;
  const records = state.eraCloseRecords ?? [];
  const finalRecord = records[records.length - 1];
  if (!finalRecord || finalRecord.era !== 9) return null;
  const firstRecord = records[0];
  if (!firstRecord) return null;

  const sum = (pick: (r: EraCloseRecord) => number) =>
    records.reduce((total, r) => total + pick(r), 0);

  const judgmentsTotal = sum((r) => r.judgmentsInEra);
  // The assistant of the close is the ninth of the line, standing
  // at her desk (Decision 172): her own name from the character
  // book, her title keyed at the closing year (Step 13).
  const assistant = assistantProfileFor(state, 2026);

  return {
    eraRecords: records,
    erasClosedCount: new Set(records.map((r) => r.era)).size,
    openingNetWorthCents: firstRecord.openingNetWorthCents,
    closingNetWorthCents: finalRecord.closingNetWorthCents,
    realizedGainsCents: sum((r) => r.realizedGainsCents),
    dividendsReceivedCents: sum((r) => r.dividendsReceivedCents),
    clientCommissionsEarnedCents: sum(
      (r) => r.clientCommissionsEarnedCents
    ),
    ventureFeesCollectedCents: sum((r) => r.ventureFeesCollectedCents),
    ventureOutcomesSettledCents: sum(
      (r) => r.ventureOutcomesSettledCents
    ),
    judgmentsTotal,
    fallsSurvived: sum((r) => r.carryOnsInEra),
    booksClosedByJudgment: records.filter((r) => r.closedByJudgment)
      .length,
    bands: eraCardBands(9, {
      openingNetWorthCents: firstRecord.openingNetWorthCents,
      closingNetWorthCents: finalRecord.closingNetWorthCents,
      pooledStanding: finalRecord.pooledAtClose.standing,
      // The century's circle reads the final era's handed-on
      // warmth, frozen in its record (Step 8 — Social Books); a
      // final record frozen before the circle stood carries none
      // and reads the weakest word, as its own card does.
      circleWarmth: finalRecord.circleWarmthAtClose ?? null,
      // The dynasty's House reads the roster as the final
      // record froze it (Step 7), under the same discipline as
      // the era cards read their own.
      brokerCount: finalRecord.brokerCountAtClose ?? 1,
      judgments: judgmentsTotal,
    }),
    pooledAtClose: finalRecord.pooledAtClose,
    ventureStandings: (state.ventureBook?.holdings ?? []).map(
      (holding) => ({
        ventureID: holding.ventureID,
        title:
          data.ventureCatalog.find((v) => v.id === holding.ventureID)
            ?.title ?? holding.ventureID,
        standingLine: ventureStandingLine(holding),
      })
    ),
    assistantName: assistant.fullName,
    assistantRoleTitle: assistant.roleTitle,
  };
}
