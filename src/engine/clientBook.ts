import {
  dateObjectToIso,
  formatMoney,
  formatQuotationOnDate,
} from "./formatting";
import {
  accrueCommissionToBroker,
  brokerIdOfAccount,
  rosterOf,
} from "./staffing";
import {
  settledTradesOf,
  settledTradesWithinWindow,
  telephoneFlowDecision,
  telephoneWeeklyCapacity,
  type TelephoneTurnedAway,
} from "./telephones";
import { techHoldingFor } from "./techTree";
import type {
  ClientBookState,
  ClientControlStyle,
  ClientOrder,
  ClientSettledTradeRecord,
  ClientTemperament,
  ConductDriver,
  EraClientRosterFile,
  EraClientRosterRecord,
  GameState,
  HoldingPosition,
  KeyClientBookAccount,
  LedgerEntry,
  LoadedEraData,
  PendingClientConfirmation,
  StartingTier,
  TechTreeState,
  WeekNotice,
} from "./types";

/**
 * Fallback Era 1 client roster matching public/data/era1-clients.json
 * (used if indexEraData is invoked without an external roster file).
 */
export const DEFAULT_ERA1_CLIENT_ROSTER: EraClientRosterFile = {
  schema: "stocks-dynasty.era-clients",
  version: 1,
  era: 1,
  openingCounts: { classroom: 5, standard: 3, hardcore: 2 },
  pooledFlavor:
    "Schoolteachers, shopkeepers, widows, and clerks, saving in small lots.",
  pooledSeeds: {
    classroom: { clientCount: 30, combinedFundsCents: 900000, standing: 60 },
    standard: { clientCount: 20, combinedFundsCents: 600000, standing: 60 },
    hardcore: { clientCount: 12, combinedFundsCents: 360000, standing: 60 },
  },
  clients: [
    {
      id: "babe-ruff",
      name: "Babe Ruff",
      pronoun: "he",
      investsIn: "Railroads",
      controlStyle: "discretionary",
      patience: "measured",
      startingStanding: 55,
      spanStart: "1926-01",
      spanEnd: "1935-06",
      exitDate: "1935-06",
      exitLine:
        "Retired from baseball in June 1935 and moved his investments into annuities. His account closed on good terms.",
      style: "Big-hearted and impulsive. Trusts his broker once he likes him.",
      instruction:
        "The firm trades on its own judgment and answers for the results.",
      bio: [
        {
          from: "1926-01",
          text: "Babe Ruff is the most famous ballplayer in America, drawing crowds wherever the Yankees travel. He prefers to leave the ledger to his broker.",
        },
        {
          from: "1927-10",
          text: "He hit sixty home runs in the 1927 season, setting a record the whole country followed in the morning papers.",
        },
      ],
    },
    {
      id: "clara-bowtie",
      name: "Clara Bowtie",
      pronoun: "she",
      investsIn: "Steady Dividends",
      controlStyle: "mandate",
      patience: "measured",
      startingStanding: 78,
      spanStart: "1926-01",
      spanEnd: "1933-12",
      exitDate: "1933-12",
      exitLine:
        "Retired from pictures at the close of 1933 and settled her holdings into a family trust.",
      style:
        "Bright, direct, and careful with what she earned. Expects every instruction honored to the letter.",
      instruction:
        "Follow her written instructions exactly. Never place an order without her word.",
      bio: [
        {
          from: "1926-01",
          text: "Clara Bowtie rose from Brooklyn to become one of Hollywood's highest-paid picture stars. She wants steady dividend-paying stocks.",
        },
        {
          from: "1927-07",
          text: "Her picture It made her the most talked-about actress in America.",
        },
      ],
    },
    {
      id: "henry-fjord",
      name: "Henry Fjord",
      pronoun: "he",
      investsIn: "Public Utilities",
      controlStyle: "advisory",
      patience: "slow",
      startingStanding: 52,
      spanStart: "1926-01",
      spanEnd: "1936-12",
      exitDate: null,
      exitLine: null,
      style:
        "Stubborn, exacting, and skeptical of Wall Street. Slow to grant trust and slow to forget a slight.",
      instruction:
        "Bring him sound utility and industrial proposals. He decides every trade himself.",
      bio: [
        {
          from: "1926-01",
          text: "Henry Fjord built the assembly line that put America on wheels. He keeps his own counsel and watches every broker closely.",
        },
      ],
    },
  ],
};

/**
 * Scheduled segregated client wires so key clients fund their own accounts
 * cleanly on known mornings (client funds never come from firm cash).
 * Henry Fjord intentionally opens at $0 until March 1926 so Decision 62's
 * honest empty-account state is represented at founding.
 */
const SCHEDULED_CLIENT_WIRES: Array<{
  clientId: string;
  date: string;
  amountCents: number;
  note: string;
}> = [
  {
    clientId: "babe-ruff",
    date: "1926-01-02",
    amountCents: 600000,
    note: "Opening segregated wire deposited by Babe Ruff ($6,000.00).",
  },
  {
    clientId: "clara-bowtie",
    date: "1926-01-02",
    amountCents: 750000,
    note: "Opening segregated wire deposited by Clara Bowtie ($7,500.00).",
  },
  {
    clientId: "louie-strongarm",
    date: "1926-01-02",
    amountCents: 450000,
    note: "Opening segregated wire deposited by Louie Strongarm ($4,500.00).",
  },
  {
    clientId: "josie-bacon",
    date: "1926-01-02",
    amountCents: 550000,
    note: "Opening segregated wire deposited by Josie Bacon ($5,500.00).",
  },
  {
    clientId: "henry-fjord",
    date: "1926-03-06",
    amountCents: 1000000,
    note: "Segregated wire received from Henry Fjord for utility purchases ($10,000.00).",
  },
  {
    clientId: "charlie-chaplain",
    date: "1926-06-05",
    amountCents: 800000,
    note: "Segregated studio remittance deposited by Charlie Chaplain ($8,000.00).",
  },
  {
    clientId: "scott-fitzgarland",
    date: "1926-07-03",
    amountCents: 400000,
    note: "Segregated royalty remittance deposited by Scott Fitzgarland ($4,000.00).",
  },
  {
    clientId: "will-rogerson",
    date: "1926-08-07",
    amountCents: 700000,
    note: "Segregated syndicate remittance deposited by Will Rogerson ($7,000.00).",
  },
  {
    clientId: "alfred-sloane",
    date: "1926-09-04",
    amountCents: 1200000,
    note: "Segregated executive account wire from Alfred Sloane ($12,000.00).",
  },
  {
    clientId: "duke-ellingworth",
    date: "1927-12-03",
    amountCents: 500000,
    note: "Segregated Cotton Club engagement deposit from Duke Ellingworth ($5,000.00).",
  },
  {
    clientId: "mae-westbrook",
    date: "1928-04-07",
    amountCents: 650000,
    note: "Segregated Broadway box-office wire from Mae Westbrook ($6,500.00).",
  },
  {
    clientId: "amelia-airheart",
    date: "1928-06-02",
    amountCents: 500000,
    note: "Segregated lecture and prize wire from Amelia Airheart ($5,000.00).",
  },
];

export interface KeyClientScheduledOrder {
  clientId: string;
  date: string;
  companyID: string;
  side: "buy" | "sell";
  shares: number;
  note: string;
}

/**
 * Signed order slips sent by Era 1 key clients, referencing only companies
 * genuinely listed on those Saturdays in pack-trial-era1.json.
 */
const KEY_CLIENT_ORDER_SCHEDULE: KeyClientScheduledOrder[] = [
  {
    clientId: "clara-bowtie",
    date: "1926-01-09",
    companyID: "dunmore-telephone",
    side: "buy",
    shares: 20,
    note: "Please purchase twenty shares of Dunmore Telephone for my personal account. I want steady dividends that arrive on time.",
  },
  {
    clientId: "babe-ruff",
    date: "1926-02-06",
    companyID: "apex-lakes-railway",
    side: "buy",
    shares: 25,
    note: "The trains have been packed all winter. Pick up twenty-five shares of Apex and Lakes Railway for my book.",
  },
  {
    clientId: "henry-fjord",
    date: "1926-03-13",
    companyID: "dunmore-telephone",
    side: "buy",
    shares: 30,
    note: "I have examined the wires and the ledger. Purchase thirty shares of Dunmore Telephone and Telegraph for my account.",
  },
  {
    clientId: "clara-bowtie",
    date: "1927-03-05",
    companyID: "lakeshore-chemical",
    side: "buy",
    shares: 20,
    note: "Kindly add twenty shares of Lakeshore Chemical Works to my holdings at Saturday's close.",
  },
  {
    clientId: "will-rogerson",
    date: "1928-06-16",
    companyID: "liberty-radio",
    side: "buy",
    shares: 35,
    note: "Every ranch house between Oklahoma and New York has a radio set now. Buy thirty-five shares of Liberty Radio for me.",
  },
  {
    clientId: "alfred-sloane",
    date: "1929-03-16",
    companyID: "hartwell-motor-car",
    side: "buy",
    shares: 40,
    note: "Instruction numbered one: purchase forty shares of Hartwell Motor Car Company for my segregated ledger.",
  },
  {
    clientId: "clara-bowtie",
    date: "1929-10-26",
    companyID: "dunmore-telephone",
    side: "sell",
    shares: 10,
    note: "The headlines from Wall Street are frightening. Please sell ten shares of my Dunmore Telephone and hold the proceeds in cash.",
  },
  {
    clientId: "amelia-airheart",
    date: "1934-05-19",
    companyID: "skylark-airways",
    side: "buy",
    shares: 30,
    note: "Skylark Airways has joined the board. Please buy thirty shares for my personal account.",
  },
];

/**
 * Decision 94 Conduct Law:
 * One conduct law tempered per client by temperament (slow 0.5x, measured 1.0x, quick 1.5x).
 * A movement that tempers below one point still lands as one point in its own direction.
 */
export function applyConduct(
  standing: number,
  driver: ConductDriver,
  temperament: ClientTemperament
): number {
  const baseDelta: Record<ConductDriver, number> = {
    attention: 4,
    execution: 6,
    urgedGain: 5,
    urgedLoss: -9,
    neglect: -3,
  };
  const multiplier: Record<ClientTemperament, number> = {
    slow: 0.5,
    measured: 1.0,
    quick: 1.5,
  };

  const raw = baseDelta[driver];
  if (raw === 0) return standing;
  const scaled = raw * multiplier[temperament];
  const delta = Math.sign(scaled) * Math.max(1, Math.round(Math.abs(scaled)));
  return Math.max(0, Math.min(100, standing + delta));
}

export function getStandingWord(standing: number): "High" | "Steady" | "Shaky" {
  if (standing >= 70) return "High";
  if (standing >= 35) return "Steady";
  return "Shaky";
}

export function getTemperamentLabel(temperament: ClientTemperament): string {
  switch (temperament) {
    case "slow":
      return "Slow to Move";
    case "measured":
      return "Even Tempered";
    case "quick":
      return "Quick to Move";
  }
}

export function getControlStyleLabel(style: ClientControlStyle): string {
  switch (style) {
    case "mandate":
      return "Mandate";
    case "discretionary":
      return "Discretionary";
    case "advisory":
      return "Advisory";
  }
}

export function getControlStyleExplainer(style: ClientControlStyle): string {
  switch (style) {
    case "mandate":
      return "The client sends written instructions. Execute signed orders to the letter and never trade without instruction.";
    case "discretionary":
      return "The client entrusts trading judgment to the firm within the stated focus and holds the house answerable for results.";
    case "advisory":
      return "The firm selects suitable issues for the client's focus and executes approved orders inside the client's own account.";
  }
}

export function getClientInitials(name: string): string {
  const parts = name.trim().split(/\s+/);
  if (parts.length === 0) return "CL";
  if (parts.length === 1) return parts[0]!.slice(0, 2).toUpperCase();
  return `${parts[0]![0] ?? ""}${parts[parts.length - 1]![0] ?? ""}`.toUpperCase();
}

export function getVisibleClientBio(
  record: EraClientRosterRecord,
  currentDate: string
): string[] {
  const monthPrefix = currentDate.slice(0, 7);
  return record.bio
    .filter((seg) => seg.from <= monthPrefix)
    .map((seg) => seg.text);
}

/**
 * Day-precision exit closes on that exact day;
 * month-precision exit closes on the first morning after the exit month.
 */
export function getClientClosingIsoDate(exitDate: string | null): string | null {
  if (!exitDate) return null;
  if (exitDate.length === 10) return exitDate;
  const [yStr, mStr] = exitDate.split("-");
  const y = Number(yStr);
  const m = Number(mStr);
  if (!y || !m) return null;
  const nextYear = m === 12 ? y + 1 : y;
  const nextMonth = m === 12 ? 1 : m + 1;
  return `${nextYear}-${String(nextMonth).padStart(2, "0")}-01`;
}

function getTierKey(tier: StartingTier): "classroom" | "standard" | "hardcore" {
  switch (tier) {
    case "Classroom":
      return "classroom";
    case "Standard":
      return "standard";
    case "Hardcore":
      return "hardcore";
  }
}

function createKeyClientAccount(
  record: EraClientRosterRecord,
  joinedDate: string,
  wireWindowFrom: string
): KeyClientBookAccount {
  let openingCash = 0;
  const history: LedgerEntry[] = [
    {
      id: `cb-open-${record.id}-${joinedDate}`,
      date: joinedDate,
      category: "client",
      summary: `${record.name} opened a segregated account with the firm.`,
      cashDeltaCents: 0,
    },
  ];

  // Apply any scheduled wire of this book's own era dated on or
  // before joinedDate. The schedule is Era 1's founding furniture:
  // a seating in a later era — a Begin Again checkpoint above all —
  // must not gather 1926's wires into that era's book merely
  // because a later roster reuses a client's id (bug sweep,
  // Dec 28, 2026). The window opens at the era's own opening
  // morning, which every caller carries.
  for (const wire of SCHEDULED_CLIENT_WIRES) {
    if (
      wire.clientId === record.id &&
      wire.date <= joinedDate &&
      wire.date >= wireWindowFrom
    ) {
      openingCash += wire.amountCents;
      history.unshift({
        id: `cb-wire-${record.id}-${wire.date}`,
        date: wire.date,
        category: "client",
        summary: wire.note,
        cashDeltaCents: wire.amountCents,
      });
    }
  }

  return {
    id: record.id,
    joinedDate,
    closedDate: null,
    standing: record.startingStanding,
    cashCents: openingCash,
    holdings: {},
    ordersExecuted: 0,
    commissionEarnedForFirmCents: 0,
    activeOrder: null,
    lastOrderIssuedDate: null,
    history,
  };
}

/**
 * Seats the Client Book at firm founding per Decision 18 & Decision 44.
 *
 * At the founding morning (1926) the seating is the record's own:
 * the tier's opening count of the faces whose spans have opened.
 * At a later era checkpoint — the Begin Again road re-founding at
 * the current era's opening (Step 4 — Era Progression) — the book
 * seats every face whose span covers the checkpoint morning and
 * whose account has not already closed: the era's standing book,
 * as a firm re-founded at that morning would hold it. No record
 * carries opening counts for the later eras, so the checkpoint
 * seating stands as a named judgment call in the Step 4 report;
 * the pooled book seeds from the one pooled record the roster
 * carries, at either morning.
 */
export function seedClientBook(
  roster: EraClientRosterFile,
  tier: StartingTier,
  openingDate: string,
  seatAllStanding = false
): ClientBookState {
  const tierKey = getTierKey(tier);
  const openingCount = roster.openingCounts[tierKey];
  const openingMonth = openingDate.slice(0, 7);

  const eligibleAtStart = roster.clients.filter((c) => {
    if (c.spanStart > openingMonth) return false;
    if (!seatAllStanding) return true;
    if (c.spanEnd < openingMonth) return false;
    const closing = getClientClosingIsoDate(c.exitDate);
    return closing === null || closing > openingDate;
  });
  const initialRecords = seatAllStanding
    ? eligibleAtStart
    : eligibleAtStart.slice(0, openingCount);

  const keyClients = initialRecords.map((record) =>
    createKeyClientAccount(record, openingDate, openingDate)
  );

  const pooledSeed = roster.pooledSeeds[tierKey];
  return {
    era: roster.era,
    keyClients,
    pooled: {
      clientCount: pooledSeed.clientCount,
      combinedFundsCents: pooledSeed.combinedFundsCents,
      standing: pooledSeed.standing,
      flavor: roster.pooledFlavor,
    },
    lastReconciledDate: openingDate,
    pendingConfirmations: [],
  };
}

export function getTotalClientFundsCents(book: ClientBookState): number {
  const keyCash = book.keyClients.reduce((sum, c) => sum + c.cashCents, 0);
  return keyCash + book.pooled.combinedFundsCents;
}

export function getPendingKeyClientOrdersCount(book: ClientBookState): number {
  return book.keyClients.filter(
    (c) => c.closedDate === null && c.activeOrder?.status === "pending"
  ).length;
}

export function getRosterRecordById(
  roster: EraClientRosterFile,
  clientId: string
): EraClientRosterRecord | null {
  return roster.clients.find((c) => c.id === clientId) ?? null;
}

function monthsBetween(fromIso: string, toIso: string): number {
  const fy = Number(fromIso.slice(0, 4));
  const fm = Number(fromIso.slice(5, 7));
  const ty = Number(toIso.slice(0, 4));
  const tm = Number(toIso.slice(5, 7));
  return Math.max(0, (ty - fy) * 12 + (tm - fm));
}

export interface BookActionApplier {
  (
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
    entries: LedgerEntry[];
    notices: WeekNotice[];
  };
}

/**
 * Reconciles the full Client Book from `fromDate` (exclusive) to `toDate` (inclusive):
 * - Monthly arrivals of era-open clients & span-start arrivals of late-era clients
 * - Scheduled segregated client wire deposits
 * - Exits on exact/month-precision closing dates (name and record preserved per Decision 90)
 * - Crossed corporate actions & delistings per segregated account
 * - Aging & issuance of signed key-client order slips
 */
/**
 * The Family 9 standings the reconciliation reads where the
 * caller hands them in (Gregory's rulings, Dec 29, 2026): the
 * portal's longer unattended-order window (Item 2) and the
 * accounts a BlackBerry answers inside an event week (Item 6).
 * Both are the caller's morning facts, read from the state the
 * step itself does not carry; a caller that hands neither —
 * the save door's catch-up over mornings already lived, where
 * today's machines say nothing about yesterday's — reconciles
 * under the standing law entire.
 */
export interface ClientBookStepOptions {
  /** The weeks an unattended signed order waits before it expires: six while the Client Portal stands, the standing four without it. */
  unattendedOrderWeeks?: number;
  /** The accounts whose unattended clock does not run this week: a BlackBerry on their broker's desk answers them inside an event week. */
  holdOrderAgingClientIds?: ReadonlySet<string>;
  /** The room's technology as the week opens, for the telephone flow's count of the room's lines (Family 5). Absent — as at the save door — the flow reads the standing line alone. */
  techTree?: TechTreeState;
}

export function reconcileClientBookStep(
  data: LoadedEraData,
  book: ClientBookState,
  tier: StartingTier,
  openingDate: string,
  fromDate: string,
  toDate: string,
  applyActions: BookActionApplier,
  options?: ClientBookStepOptions
): {
  book: ClientBookState;
  notices: WeekNotice[];
  telephone: { takenCount: number; turnedAway: TelephoneTurnedAway[] };
} {
  const roster = data.clientRoster;
  const notices: WeekNotice[] = [];
  // The wire schedule's window for accounts seated by this step:
  // the opening morning of the era the book stands in, so a face
  // seated mid-play gathers only its own era's wires at seating
  // (the catch-up in createKeyClientAccount reads the window).
  const wireWindowFrom =
    data.eraSegments.find((s) => s.era === book.era)?.firstDate ??
    openingDate;
  const tierKey = getTierKey(tier);
  const openingCount = roster.openingCounts[tierKey];
  const openingMonth = openingDate.slice(0, 7);
  const toMonth = toDate.slice(0, 7);

  const existingIds = new Set(book.keyClients.map((c) => c.id));
  const nextClients: KeyClientBookAccount[] = book.keyClients.map((c) => ({
    ...c,
    holdings: Object.fromEntries(
      Object.entries(c.holdings).map(([k, v]) => [k, { ...v }])
    ),
    activeOrder: c.activeOrder ? { ...c.activeOrder } : null,
    history: [...c.history],
  }));

  // 0. The office's struck confirmations land (Tech Remedy
  // Family 3 — the Selectric ruling; Gregory's ruling, Dec 29,
  // 2026): a confirmation struck in a week already stepped
  // past — at the hand machines' pace, while no machine of
  // the Selectric's class stood in the office — is sent into
  // its client's own history, dated this morning. The trade
  // it confirms settled entire on its own morning; only the
  // office's paper waited, and the record it lands in stands
  // whether the account has since closed or stands open —
  // the book keeps the record, and the confirmation is owed
  // to the record either way. A confirmation struck this
  // very week (its morning inside the span) waits for the
  // next step, as a letter struck Saturday waits for the
  // week's post.
  const stillPending: PendingClientConfirmation[] = [];
  for (const pending of book.pendingConfirmations ?? []) {
    const target =
      pending.struckDate <= fromDate
        ? nextClients.find((c) => c.id === pending.clientId)
        : undefined;
    if (target) {
      target.history = [
        {
          id: pending.id,
          date: toDate,
          category: "client",
          summary: pending.summary,
          cashDeltaCents: 0,
        },
        ...target.history,
      ];
    } else {
      stillPending.push(pending);
    }
  }

  // 1. Era-open faces arrive one per month after founding until all era-open faces have joined.
  // A face whose account already closed before the founding morning
  // (a later era checkpoint's book, Step 4 — Era Progression) never
  // arrives: its record stands in the eras behind the checkpoint.
  const eraOpenRecords = roster.clients.filter((c) => {
    if (c.spanStart > openingMonth) return false;
    const closing = getClientClosingIsoDate(c.exitDate);
    return closing === null || closing > openingDate;
  });
  const monthsElapsed = monthsBetween(openingDate, toDate);
  const targetEraOpenCount = Math.min(
    eraOpenRecords.length,
    openingCount + monthsElapsed
  );
  for (let i = 0; i < targetEraOpenCount; i++) {
    const rec = eraOpenRecords[i];
    if (rec && !existingIds.has(rec.id)) {
      const acct = createKeyClientAccount(rec, toDate, wireWindowFrom);
      nextClients.push(acct);
      existingIds.add(rec.id);
      notices.push({
        date: toDate,
        kind: "client",
        text: `New key client joined the Client Book: ${rec.name} (${rec.investsIn}).`,
      });
    }
  }

  // 2. Late-entering faces arrive on their spanStart month
  for (const rec of roster.clients) {
    if (rec.spanStart > openingMonth && rec.spanStart <= toMonth && !existingIds.has(rec.id)) {
      const acct = createKeyClientAccount(rec, toDate, wireWindowFrom);
      nextClients.push(acct);
      existingIds.add(rec.id);
      notices.push({
        date: toDate,
        kind: "client",
        text: `New key client opened a segregated account: ${rec.name} (${rec.investsIn}).`,
      });
    }
  }

  // 3. Reconcile each key client account
  for (let i = 0; i < nextClients.length; i++) {
    let acct = nextClients[i]!;
    const rec = getRosterRecordById(roster, acct.id);
    if (!rec) continue;

    // 3a. Scheduled segregated wires crossed this week (if account open)
    if (acct.closedDate === null) {
      for (const wire of SCHEDULED_CLIENT_WIRES) {
        if (
          wire.clientId === acct.id &&
          wire.date > fromDate &&
          wire.date <= toDate &&
          wire.date > acct.joinedDate
        ) {
          acct = {
            ...acct,
            cashCents: acct.cashCents + wire.amountCents,
            history: [
              {
                id: `cb-wire-${acct.id}-${wire.date}`,
                date: wire.date,
                category: "client",
                summary: wire.note,
                cashDeltaCents: wire.amountCents,
              },
              ...acct.history,
            ],
          };
          notices.push({
            date: wire.date,
            kind: "client",
            text: `${rec.name} wired ${formatMoney(wire.amountCents)} into ${rec.pronoun === "she" ? "her" : "his"} segregated client account.`,
          });
        }
      }
    }

    // 3b. Crossed corporate actions & delistings on segregated
    // holdings — open accounts only, as every sibling step reads
    // them: a closed account's record stands frozen entire, and
    // its positions collect nothing further (bug sweep, Dec 28,
    // 2026 — this step alone settled closed accounts, so a closed
    // client's cash grew for the rest of the century).
    if (acct.closedDate === null) {
      const applied = applyActions(
        data,
        "client",
        acct.holdings,
        acct.cashCents,
        fromDate,
        toDate
      );
      if (applied.entries.length > 0) {
        acct = {
          ...acct,
          cashCents: applied.cashCents,
          holdings: applied.holdings,
          history: [...applied.entries, ...acct.history],
        };
      }
    }

    // 3c. Account exit date (Decision 90: keep name & record on the book)
    const closingIso = getClientClosingIsoDate(rec.exitDate);
    if (acct.closedDate === null && closingIso && toDate >= closingIso) {
      acct = {
        ...acct,
        closedDate: toDate,
        activeOrder:
          acct.activeOrder?.status === "pending"
            ? { ...acct.activeOrder, status: "expired" }
            : acct.activeOrder,
        history: [
          {
            id: `cb-exit-${acct.id}-${toDate}`,
            date: toDate,
            category: "client",
            summary:
              rec.exitLine ??
              `${rec.name}'s account closed on ${toDate}. The firm keeps the record on its book.`,
            cashDeltaCents: 0,
          },
          ...acct.history,
        ],
      };
      notices.push({
        date: toDate,
        kind: "client",
        text: `Client account closed: ${rec.name}. ${rec.exitLine ?? "The firm keeps the record on its book."}`,
      });
    }

    // 3d. Pending order aging (the unattended window unattended
    // -> expires & applies Decision 94 neglect). The window is
    // the standing four weeks, or six while the Client Portal
    // stands (Family 9, Item 2: a client who can see his own
    // standing waits longer — the window lengthens, the conduct
    // law's movement when it runs out does not). An account a
    // BlackBerry answers this week (Family 9, Item 6) does not
    // age at all: the broker answered inside the week.
    if (
      acct.closedDate === null &&
      acct.activeOrder &&
      acct.activeOrder.status === "pending" &&
      !(options?.holdOrderAgingClientIds?.has(acct.id) ?? false)
    ) {
      const aged = acct.activeOrder.weeksOpen + 1;
      if (aged >= (options?.unattendedOrderWeeks ?? 4)) {
        const nextStanding = applyConduct(
          acct.standing,
          "neglect",
          rec.patience
        );
        acct = {
          ...acct,
          standing: nextStanding,
          activeOrder: {
            ...acct.activeOrder,
            status: "expired",
            weeksOpen: aged,
          },
          history: [
            {
              id: `cb-exp-${acct.activeOrder.id}`,
              date: toDate,
              category: "client",
              summary: `${rec.name} withdrew an unanswered order after ${(options?.unattendedOrderWeeks ?? 4) === 6 ? "six" : "four"} weeks (standing moved to ${nextStanding}).`,
              cashDeltaCents: 0,
            },
            ...acct.history,
          ],
        };
        notices.push({
          date: toDate,
          kind: "client",
          text: `${rec.name} withdrew an unanswered order slip. Relationship standing eased to ${nextStanding}.`,
        });
      } else {
        acct = {
          ...acct,
          activeOrder: { ...acct.activeOrder, weeksOpen: aged },
        };
      }
    }

    nextClients[i] = acct;
  }

  // 3e. Scheduled signed order slips, through the telephone
  // flow (Family 5 — The Telephones; Gregory's ruling,
  // Dec 29, 2026). The slips are the week's telephone
  // calls: they are gathered in the order they came, by
  // their morning, and the room takes them up to the lines
  // it holds (telephones.ts carries the figures). A taken
  // slip seats exactly as it always has. A turned-away
  // call seats nothing: the client's order went to another
  // house — the chain names the house on the street's
  // inheritance road from this step's report — and the
  // account takes the conduct law's neglect, as an
  // unanswered order has always landed it, with the
  // refusal written into the account's own history. The
  // week's notices state the flow plainly: the calls taken,
  // and any that went elsewhere.
  const telephoneTurnedAway: TelephoneTurnedAway[] = [];
  let telephoneTakenCount = 0;
  {
    const arrivalsByDate = new Map<
      string,
      { spec: KeyClientScheduledOrder; index: number }[]
    >();
    for (const spec of KEY_CLIENT_ORDER_SCHEDULE) {
      if (spec.date <= fromDate || spec.date > toDate) continue;
      const index = nextClients.findIndex((c) => c.id === spec.clientId);
      if (index < 0) continue;
      if (nextClients[index]!.closedDate !== null) continue;
      const group = arrivalsByDate.get(spec.date) ?? [];
      group.push({ spec, index });
      arrivalsByDate.set(spec.date, group);
    }
    const capacity = telephoneWeeklyCapacity(options?.techTree);
    for (const [date, group] of arrivalsByDate) {
      const { taken, turnedAway } = telephoneFlowDecision(group, capacity);
      let seatedInGroup = 0;
      for (const { spec, index } of taken) {
        const acct = nextClients[index]!;
        const rec = getRosterRecordById(roster, acct.id);
        if (!rec) continue;
        const company = data.companiesById[spec.companyID];
        const isListed =
          company &&
          dateObjectToIso(company.listingDate) <= toDate &&
          (!company.delisting ||
            company.delisting.cause === "exchangeMove" ||
            dateObjectToIso(company.delisting.date) > toDate);
        const hasSharesForSell =
          spec.side === "buy" ||
          (acct.holdings[spec.companyID]?.shares ?? 0) >= spec.shares;

        if (company && isListed && hasSharesForSell) {
          // The call counts as taken only where it seats
          // (Bug Sweep 2, A-3): a slip that fails the checks
          // above seats nothing, and the week's count and its
          // notice words must agree with the book.
          telephoneTakenCount += 1;
          seatedInGroup += 1;
          const newOrder: ClientOrder = {
            id: `cb-ord-${acct.id}-${spec.date}`,
            date: spec.date,
            companyID: spec.companyID,
            side: spec.side,
            shares: spec.shares,
            note: spec.note,
            status: "pending",
            weeksOpen: 0,
          };
          nextClients[index] = {
            ...acct,
            activeOrder: newOrder,
            lastOrderIssuedDate: spec.date,
          };
          notices.push({
            date: spec.date,
            kind: "client",
            text: `Signed order slip arrived from ${rec.name}: ${spec.side === "buy" ? "Buy" : "Sell"} ${spec.shares} ${company.eraAbbreviation ?? company.name}.`,
          });
        }
      }
      for (const { spec, index } of turnedAway) {
        const company = data.companiesById[spec.companyID];
        const label =
          company?.eraAbbreviation ?? company?.name ?? spec.companyID;
        const turned = applyTurnedAwaySlip(
          nextClients,
          nextClients[index]!.id,
          spec,
          roster,
          label
        );
        if (turned) telephoneTurnedAway.push(turned);
      }
      if (group.length > 0 && turnedAway.length === 0 && seatedInGroup > 0) {
        // The summary stands only where no order was turned
        // away (Bug Sweep 2, D-20): a turned-away order is
        // announced once, by the weekly chain's per-order
        // notice for the same event, and this book's summary
        // does not announce it a second time in the same
        // week's notices.
        const takenWord = seatedInGroup === 1 ? "call" : "calls";
        notices.push({
          date,
          kind: "client",
          text: `The telephone took ${seatedInGroup} ${takenWord} this week, and the orders that came by it stand on the book.`,
        });
      }
    }
  }

  return {
    book: {
      ...book,
      keyClients: nextClients,
      lastReconciledDate: toDate,
      pendingConfirmations: stillPending,
    },
    notices,
    telephone: {
      takenCount: telephoneTakenCount,
      turnedAway: telephoneTurnedAway,
    },
  };
}

/**
 * Turns one scheduled slip away at the telephone (Family 5
 * — The Telephones): the account takes the conduct law's
 * neglect, the refusal is written into the account's own
 * history, and the slip's morning stands as the last order
 * the client issued. Returns the turned-away record the
 * weekly chain names a house from, or null where the
 * account or its roster record does not stand. Exported
 * for the step's proofs: the shipped schedule never sends
 * two slips in one week, so the flow's cap is exercised
 * here directly, on a real slip and a real book.
 */
export function applyTurnedAwaySlip(
  accounts: KeyClientBookAccount[],
  clientId: string,
  spec: KeyClientScheduledOrder,
  roster: EraClientRosterFile,
  companyLabel: string
): TelephoneTurnedAway | null {
  const index = accounts.findIndex((c) => c.id === clientId);
  if (index < 0) return null;
  const acct = accounts[index]!;
  const rec = getRosterRecordById(roster, acct.id);
  if (!rec) return null;
  const nextStanding = applyConduct(acct.standing, "neglect", rec.patience);
  accounts[index] = {
    ...acct,
    standing: nextStanding,
    lastOrderIssuedDate: spec.date,
    history: [
      {
        id: `cb-turned-${acct.id}-${spec.date}`,
        date: spec.date,
        category: "client",
        summary: `${rec.name} telephoned an order — ${spec.side === "buy" ? "Buy" : "Sell"} ${spec.shares} ${companyLabel} — but every line into the office stood engaged, and the order went to another house (standing moved to ${nextStanding}).`,
        cashDeltaCents: 0,
      },
      ...acct.history,
    ],
  };
  return {
    clientId: acct.id,
    clientName: rec.name,
    date: spec.date,
    companyID: spec.companyID,
    side: spec.side,
    shares: spec.shares,
  };
}

/**
 * Executes a whole-share trade strictly inside a segregated Key Client Account.
 * Decision 98 Wall: client cash settles principal + commission; Firm Cash receives ONLY commission.
 */
export function executeKeyClientTrade(
  data: LoadedEraData,
  state: GameState,
  clientId: string,
  companyID: string,
  side: "buy" | "sell",
  shares: number,
  priceCount: number,
  principalCents: number,
  commissionCents: number,
  fromPendingOrder = false,
  executionNote: string | null = null
): { state: GameState; ok: boolean; message: string } {
  const idx = state.clientBook.keyClients.findIndex((c) => c.id === clientId);
  if (idx < 0) {
    return {
      state,
      ok: false,
      message: "That client account was not found in the Client Book.",
    };
  }

  const acct = state.clientBook.keyClients[idx]!;
  const rec = getRosterRecordById(data.clientRoster, clientId);
  const clientName = rec?.name ?? clientId;

  if (acct.closedDate !== null) {
    return {
      state,
      ok: false,
      message: `${clientName}'s account is closed and cannot accept new trades.`,
    };
  }

  if (
    !fromPendingOrder &&
    rec?.controlStyle === "mandate"
  ) {
    return {
      state,
      ok: false,
      message: `${clientName} holds a Mandate account. Execute signed order slips only and never trade without written instruction.`,
    };
  }

  const company = data.companiesById[companyID];
  if (!company) {
    return { state, ok: false, message: "That issue is not listed on the board." };
  }

  if (!Number.isInteger(shares) || shares <= 0) {
    return {
      state,
      ok: false,
      message: "Enter a whole number of shares greater than zero.",
    };
  }

  const segment = data.eraSegments.find(
    (s) => state.currentDate >= s.firstDate && state.currentDate <= s.lastDate
  );
  const unit = segment?.priceUnit ?? data.pack.priceUnit ?? "eighths";
  const label = company.eraAbbreviation ?? company.name;
  const priceStr = formatQuotationOnDate(
    priceCount,
    unit,
    state.currentDate,
    false
  );

  const nextHoldings: Record<string, HoldingPosition> = {};
  for (const [k, v] of Object.entries(acct.holdings)) {
    nextHoldings[k] = { ...v };
  }

  const existing = nextHoldings[companyID] ?? {
    shares: 0,
    totalCostBasisCents: 0,
  };

  let nextClientCash = acct.cashCents;
  let conductDriver: ConductDriver = "execution";
  // The cost basis this trade itself moves — what it adds on
  // a buy, what it takes out on a sale — seated on the
  // account's settled-trade record below, so a later dispute
  // over the trade (Family 5 — The Telephones) unwinds its
  // own figures and no others.
  let tradeBasisCents = 0;

  if (side === "buy") {
    const totalNeeded = principalCents + commissionCents;
    if (nextClientCash < totalNeeded) {
      return {
        state,
        ok: false,
        message: `${clientName}'s segregated account holds ${formatMoney(nextClientCash)}, which is below the ${formatMoney(totalNeeded)} needed for this purchase.`,
      };
    }
    nextClientCash -= totalNeeded;
    existing.shares += shares;
    existing.totalCostBasisCents += totalNeeded;
    tradeBasisCents = totalNeeded;
    nextHoldings[companyID] = existing;
  } else {
    if (existing.shares < shares) {
      return {
        state,
        ok: false,
        message: `${clientName}'s account holds ${existing.shares} shares of ${label}, fewer than the ${shares} requested.`,
      };
    }
    const basisRemoved = Math.floor(
      (existing.totalCostBasisCents * shares * 2 + existing.shares) /
        (existing.shares * 2)
    );
    tradeBasisCents = basisRemoved;
    const realized = principalCents - commissionCents - basisRemoved;
    if (!fromPendingOrder) {
      conductDriver = realized >= 0 ? "urgedGain" : "urgedLoss";
    }
    nextClientCash += principalCents - commissionCents;
    existing.shares -= shares;
    existing.totalCostBasisCents -= basisRemoved;
    if (existing.shares <= 0) {
      delete nextHoldings[companyID];
    } else {
      nextHoldings[companyID] = existing;
    }
  }

  const nextStanding = rec
    ? applyConduct(acct.standing, conductDriver, rec.patience)
    : acct.standing;

  const clientEntry: LedgerEntry = {
    id: `cb-trade-${clientId}-${state.currentDate}-${acct.ordersExecuted + 1}`,
    date: state.currentDate,
    category: "client",
    summary: `${side === "buy" ? "Bought" : "Sold"} ${shares} ${label} at ${priceStr} inside ${clientName}'s segregated account (commission ${formatMoney(commissionCents)} paid to firm).${executionNote ? ` ${executionNote}` : ""}`,
    cashDeltaCents:
      side === "buy"
        ? -(principalCents + commissionCents)
        : principalCents - commissionCents,
  };

  const firmEntry: LedgerEntry = {
    id: `firm-cb-comm-${clientId}-${state.currentDate}-${acct.ordersExecuted + 1}`,
    date: state.currentDate,
    category: "client",
    summary: `Brokerage commission earned on ${clientName}'s account (${side === "buy" ? "Buy" : "Sell"} ${shares} ${label}): ${formatMoney(commissionCents)}.`,
    cashDeltaCents: commissionCents,
  };

  // The office's typed confirmation of the trade (Tech Remedy
  // Family 3 — the Selectric ruling; Gregory's ruling, Dec 29,
  // 2026): every client trade this door settles — the player's
  // hand and the brokers' alike, for this is the one door both
  // settle through — is confirmed to the client in writing.
  // With a machine of the Selectric's class standing in the
  // office (the register carries the one machine of its class,
  // the Selectric itself), the confirmation is struck and
  // sent the week the trade is worked, and stands in the
  // client's own history beside the trade. Without one, the
  // confirmation is struck at the hand machines' pace and
  // stands on the desk unsent, for the weekly reconciliation
  // to send into the client's history dated the Saturday it
  // lands — a week's turn on the office's paper, and on
  // nothing else: the trade's money, shares, and standing
  // settled entire above, at their own morning, either way.
  const confirmationSummary = `Confirmation of the ${side === "buy" ? "purchase" : "sale"} of ${shares} ${label} at ${priceStr} struck and sent to ${clientName}.`;
  const confirmationId = `cb-conf-${clientId}-${state.currentDate}-${acct.ordersExecuted + 1}`;
  const selectricHeld =
    techHoldingFor(state.techTree, "ibm-selectric") !== null;
  const confirmationEntry: LedgerEntry = {
    id: confirmationId,
    date: state.currentDate,
    category: "client",
    summary: confirmationSummary,
    cashDeltaCents: 0,
  };

  // The settled-trade record (Family 5 — The Telephones;
  // the record's keeping ruled in Bug Sweep 2, Ruling 3 —
  // Gregory's ruling, Dec 29, 2026): every trade this door
  // settles stands recorded in its own figures, and the
  // account's record keeps every trade standing inside the
  // dispute window — the new trade takes its place at the
  // record's end, and the trades the window has closed on
  // fall off it, so a dispute may reach any trade inside
  // its own 28 days and not the last alone. The standing
  // last-settled reading follows the record's latest entry.
  const settledRecord: ClientSettledTradeRecord = {
    id: clientEntry.id,
    date: state.currentDate,
    companyID,
    side,
    shares,
    principalCents,
    commissionCents,
    basisCents: tradeBasisCents,
    disputeSettledOn: null,
  };
  const settledTrades = settledTradesWithinWindow(
    [...settledTradesOf(acct), settledRecord],
    state.currentDate
  );

  const updatedAcct: KeyClientBookAccount = {
    ...acct,
    cashCents: nextClientCash,
    holdings: nextHoldings,
    standing: nextStanding,
    ordersExecuted: acct.ordersExecuted + 1,
    lastSettledTrade: settledRecord,
    settledTrades,
    commissionEarnedForFirmCents:
      acct.commissionEarnedForFirmCents + commissionCents,
    activeOrder:
      fromPendingOrder && acct.activeOrder
        ? { ...acct.activeOrder, status: "executed" }
        : acct.activeOrder,
    history: selectricHeld
      ? [confirmationEntry, clientEntry, ...acct.history]
      : [clientEntry, ...acct.history],
  };

  const nextKeyClients = [...state.clientBook.keyClients];
  nextKeyClients[idx] = updatedAcct;

  return {
    state: {
      ...state,
      cashCents: state.cashCents + commissionCents,
      cumulativeClientCommissionsCents:
        state.cumulativeClientCommissionsCents + commissionCents,
      // The commission follows the account (Decision 93): the
      // serving broker's period tally takes it, and the payroll
      // settlement pays the share on his own book. Every client
      // trade settles through this one door — the direct trade
      // and the pending-order execution alike — so the tally
      // lives here and nowhere else.
      staffing: accrueCommissionToBroker(
        rosterOf(state),
        brokerIdOfAccount(acct),
        commissionCents
      ),
      history: [firmEntry, ...state.history],
      clientBook: {
        ...state.clientBook,
        keyClients: nextKeyClients,
        // The struck confirmation stands on the desk where no
        // machine of the Selectric's class stands (the ruling
        // above); with the machine, it already stands in the
        // client's history and the desk keeps only what it held.
        pendingConfirmations: selectricHeld
          ? state.clientBook.pendingConfirmations
          : [
              ...(state.clientBook.pendingConfirmations ?? []),
              {
                id: confirmationId,
                clientId,
                struckDate: state.currentDate,
                summary: confirmationSummary,
              },
            ],
      },
    },
    ok: true,
    message: `Settled ${side === "buy" ? "purchase" : "sale"} of ${shares} ${label} for ${clientName}. Firm earned ${formatMoney(commissionCents)} in commission.`,
  };
}
