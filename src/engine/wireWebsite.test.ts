import { readFileSync } from "node:fs";
import { resolve } from "node:path";
import { describe, expect, it } from "vitest";
import {
  applyConduct,
  reconcileClientBookStep,
  seedClientBook,
  type BookActionApplier,
} from "./clientBook";
import {
  advanceOneWeek,
  createNewGame,
  DEFAULT_BROKER_APPEARANCE,
  indexCenturyData,
  indexEraData,
  openWireAccount,
  wireAccountOpen,
  wireBuyShares,
} from "./marketEngine";
import { reconcileStaffingCapacity } from "./staffing";
import {
  blackberryAnsweredClientIds,
  clientSystemRecord,
  discoveryRoadsStanding,
  householdsOf,
  streetEstimateFor,
  streetEstimateLine,
  unattendedOrderWeeks,
} from "./wireWebsite";
import type {
  ClientBookState,
  CompanyDescriptionsFile,
  EraClientRosterFile,
  GameState,
  KeyClientBookAccount,
  LoadedEraData,
  MarketPack,
  NewsDeck,
  TechHolding,
} from "./types";

/**
 * Family 9 — the Wire and the Website (the tech-remedy walk;
 * Gregory's rulings, Dec 29, 2026). Each ruling proven both
 * ways: the benefit stands while its machine stands, and the
 * standing law entire governs without it.
 */

const root = resolve(process.cwd(), "public/data");
const read = (name: string) =>
  JSON.parse(readFileSync(resolve(root, name), "utf-8"));

function loadCenturyData(): LoadedEraData {
  const eras = [1, 2, 3, 4, 5, 6, 7, 8, 9].map((era) => ({
    pack: read(`pack-trial-era${era}.json`) as MarketPack,
    news: read(`news-deck-trial-era${era}.json`) as NewsDeck,
    clientRoster: read(`era${era}-clients.json`) as EraClientRosterFile,
    ventureCatalog: read(`era${era}-ventures.json`),
    circleRoster: read(`era${era}-circle.json`),
    rivalsRoster: read(`era${era}-rivals.json`),
  }));
  const descriptions = read(
    "company-descriptions-trial.json"
  ) as CompanyDescriptionsFile;
  return indexCenturyData(eras, descriptions);
}

function loadEra1Data(): LoadedEraData {
  return indexEraData(
    read("pack-trial-era1.json") as MarketPack,
    read("news-deck-trial-era1.json") as NewsDeck,
    read("company-descriptions-trial.json") as CompanyDescriptionsFile,
    read("era1-clients.json") as EraClientRosterFile,
    undefined,
    undefined,
    read("era1-ventures.json")
  );
}

const centuryData = loadCenturyData();
const era1Data = loadEra1Data();

function stateAt(
  data: LoadedEraData,
  iso: string,
  holdings: TechHolding[]
): GameState {
  const base = createNewGame(data, {
    firmName: "Family Nine House",
    tier: "Standard",
    broker: DEFAULT_BROKER_APPEARANCE,
    assistantId: "mabel",
  });
  return {
    ...base,
    currentDate: iso,
    previousDate: iso,
    dateIndex: data.dates.indexOf(iso),
    techTree: { holdings },
  };
}

const holding = (nodeId: string, seats = 1): TechHolding => ({
  nodeId,
  takenDate: "1926-01-02",
  seats,
});

/* ---------- Item 1: the website is the wire's root ---------- */

describe("Family 9, Item 1 — the Firm's Own Website", () => {
  it("refuses a wire opening behind a connection alone, and opens it once the firm's presence stands", () => {
    const connectionOnly = stateAt(centuryData, "1996-02-03", [
      holding("internet-connection"),
    ]);
    const clientId = connectionOnly.clientBook.keyClients[0]!.id;
    const refused = openWireAccount(centuryData, connectionOnly, clientId);
    expect(refused.ok).toBe(false);
    expect(refused.message).toContain("the Firm's Own Website");

    const withPresence = stateAt(centuryData, "1996-02-03", [
      holding("internet-connection"),
      holding("firm-website"),
    ]);
    const opened = openWireAccount(centuryData, withPresence, clientId);
    expect(opened.ok).toBe(true);
    const account = opened.state.clientBook.keyClients[0]!;
    expect(account.wireOpenedOn).toBe("1996-02-03");
    expect(wireAccountOpen(opened.state, account)).toBe(true);
  });

  it("keeps the connection refusal first where neither stands", () => {
    const bare = stateAt(centuryData, "1996-02-03", []);
    const clientId = bare.clientBook.keyClients[0]!.id;
    const refused = openWireAccount(centuryData, bare, clientId);
    expect(refused.ok).toBe(false);
    expect(refused.message).toContain("no connection stands in the office");
  });

  it("closes the channel while the website does not stand, the opened account's record untouched, and reopens it when one stands again", () => {
    const clientId = stateAt(centuryData, "1996-02-03", [])
      .clientBook.keyClients[0]!.id;
    const opened = openWireAccount(
      centuryData,
      stateAt(centuryData, "1996-02-03", [
        holding("internet-connection"),
        holding("firm-website"),
      ]),
      clientId
    ).state;
    const websiteGone: GameState = {
      ...opened,
      techTree: { holdings: [holding("internet-connection")] },
    };
    const account = websiteGone.clientBook.keyClients[0]!;
    // The record stands as it was written; the channel reads closed.
    expect(account.wireOpenedOn).toBe("1996-02-03");
    expect(wireAccountOpen(websiteGone, account)).toBe(false);
    const refused = wireBuyShares(
      centuryData,
      websiteGone,
      clientId,
      Object.keys(centuryData.companiesById)[0]!,
      1
    );
    expect(refused.ok).toBe(false);
    expect(refused.message).toContain("the firm's own website does not stand");

    const restored: GameState = {
      ...websiteGone,
      techTree: {
        holdings: [holding("internet-connection"), holding("firm-website")],
      },
    };
    expect(wireAccountOpen(restored, account)).toBe(true);
  });

  it("reads pooled discovery in the capacity judgment: each road standing adds one client to the month's growth, and no road moves drift's law", () => {
    const judge = (
      iso: string,
      seatedMonth: string,
      holdings: TechHolding[]
    ): number => {
      const base = stateAt(era1Data, iso, holdings);
      const state: GameState = {
        ...base,
        lastCapacityMonthKey: seatedMonth,
      };
      const book: ClientBookState = {
        ...base.clientBook,
        pooled: {
          ...base.clientBook.pooled,
          clientCount: 10,
          combinedFundsCents: 300_000,
          standing: 60,
        },
      };
      return reconcileStaffingCapacity(
        state,
        book,
        era1Data.clientRoster,
        iso,
        applyConduct
      ).pooledCountAfter;
    };

    // No road: the standing growth of two.
    expect(judge("1996-03-02", "1996-02", [])).toBe(12);
    // The website held before its morning counts for nothing.
    expect(judge("1995-03-04", "1995-02", [holding("firm-website")])).toBe(12);
    // The website from 1996: three.
    expect(judge("1996-03-02", "1996-02", [holding("firm-website")])).toBe(13);
    // Both roads from 2010: four.
    expect(
      judge("2010-03-06", "2010-02", [
        holding("firm-website"),
        holding("social-media-presence"),
      ])
    ).toBe(14);
    expect(
      discoveryRoadsStanding(
        stateAt(centuryData, "2010-03-06", [
          holding("firm-website"),
          holding("social-media-presence"),
        ])
      )
    ).toBe(2);
  });
});

/* ---------- Item 2: the portal's patience ---------- */

const echoActions: BookActionApplier = (
  _data,
  _bookName,
  holdings,
  cashInCents
) => ({
  holdings,
  cashCents: cashInCents,
  dividendsCents: 0,
  entries: [],
  notices: [],
});

function bookWithPendingOrder(weeksOpen: number): ClientBookState {
  const book = seedClientBook(era1Data.clientRoster, "Standard", "1926-01-02");
  const first = book.keyClients[0]!;
  const grafted: KeyClientBookAccount = {
    ...first,
    activeOrder: {
      id: "f9-order-1",
      date: "1926-01-02",
      companyID: "dunmore-telephone",
      side: "buy",
      shares: 5,
      note: "A standing instruction, in the client's own hand.",
      status: "pending",
      weeksOpen,
    },
  };
  return {
    ...book,
    keyClients: book.keyClients.map((c) => (c.id === first.id ? grafted : c)),
  };
}

describe("Family 9, Item 2 — the Client Portal", () => {
  it("reads six weeks while the portal stands, the standing four without it", () => {
    expect(
      unattendedOrderWeeks(stateAt(era1Data, "1926-01-02", []))
    ).toBe(4);
    expect(
      unattendedOrderWeeks(
        stateAt(era1Data, "1926-01-02", [holding("client-portal")])
      )
    ).toBe(6);
  });

  it("expires an unattended order at four weeks under the standing law, and lets it stand at four under the portal — expiring at six, its movement the same law's", () => {
    const step = (book: ClientBookState, weeks?: number) =>
      reconcileClientBookStep(
        era1Data,
        book,
        "Standard",
        "1926-01-02",
        "1926-01-02",
        "1926-01-09",
        echoActions,
        weeks === undefined ? undefined : { unattendedOrderWeeks: weeks }
      ).book.keyClients[0]!;

    const standingBefore = bookWithPendingOrder(3).keyClients[0]!.standing;

    const expired = step(bookWithPendingOrder(3));
    expect(expired.activeOrder?.status).toBe("expired");
    expect(expired.standing).toBeLessThan(standingBefore);

    const waited = step(bookWithPendingOrder(3), 6);
    expect(waited.activeOrder?.status).toBe("pending");
    expect(waited.activeOrder?.weeksOpen).toBe(4);
    expect(waited.standing).toBe(standingBefore);

    const expiredAtSix = step(bookWithPendingOrder(5), 6);
    expect(expiredAtSix.activeOrder?.status).toBe("expired");
    expect(expiredAtSix.standing).toBe(expired.standing);
    expect(
      expiredAtSix.history.some((h) => h.summary.includes("after six weeks"))
    ).toBe(true);
  });
});

/* ---------- Item 4: the estimates line ---------- */

describe("Family 9, Item 4 — Research Distribution", () => {
  it("stands an estimate beside a dividend-paying name while the service stands — derived, deterministic, and silent without it", () => {
    const withService = stateAt(centuryData, "1985-03-02", [
      holding("research-distribution"),
    ]);
    // A name the set's own record pays a dividend on inside the
    // trailing three years of the morning asked.
    const paying = Object.keys(centuryData.actionsById).find((id) =>
      (centuryData.actionsById[id] ?? []).some((a) => {
        if (a.kind !== "cashDividend") return false;
        const iso = `${a.date.year}-${String(a.date.month).padStart(2, "0")}-${String(a.date.day).padStart(2, "0")}`;
        return iso > "1982-03-02" && iso <= "1985-03-02";
      })
    );
    expect(paying).toBeDefined();

    const estimate = streetEstimateFor(centuryData, withService, paying!);
    expect(estimate).not.toBeNull();
    expect(estimate!.serviceName).toBe("First Call");
    expect(estimate!.fiscalYear).toBe(1985);
    expect(estimate!.estimateCentsPerShare).toBeGreaterThan(0);
    // The same morning reads the same figure on every reading.
    expect(streetEstimateFor(centuryData, withService, paying!)).toEqual(
      estimate
    );
    expect(streetEstimateLine(centuryData, withService, paying!)).toContain(
      "First Call"
    );

    const withoutService = stateAt(centuryData, "1985-03-02", []);
    expect(streetEstimateFor(centuryData, withoutService, paying!)).toBeNull();
    expect(streetEstimateLine(centuryData, withoutService, paying!)).toBeNull();
  });

  it("carries no estimate for a name whose record pays nothing, and none before the collecting began", () => {
    const withService = stateAt(centuryData, "1985-03-02", [
      holding("research-distribution"),
    ]);
    const silent = Object.keys(centuryData.companiesById).find(
      (id) =>
        !(centuryData.actionsById[id] ?? []).some(
          (a) => a.kind === "cashDividend"
        )
    );
    expect(silent).toBeDefined();
    expect(streetEstimateFor(centuryData, withService, silent!)).toBeNull();

    const early = stateAt(centuryData, "1970-03-07", [
      holding("research-distribution"),
    ]);
    const anyName = Object.keys(centuryData.companiesById)[0]!;
    expect(streetEstimateFor(centuryData, early, anyName)).toBeNull();
  });
});

/* ---------- Item 5: households and the system record ---------- */

describe("Family 9, Item 5 — the Client Relationship System", () => {
  const sharedRoster: EraClientRosterFile = {
    ...era1Data.clientRoster,
    clients: era1Data.clientRoster.clients.map((c) =>
      c.id === "clara-bowtie" ? { ...c, name: "Clara Ruff" } : c
    ),
  };

  it("groups the book's households by the surname its own names share, with combined figures on one face", () => {
    const book = seedClientBook(sharedRoster, "Classroom", "1926-01-02");
    const households = householdsOf(book, sharedRoster);
    expect(households).toHaveLength(1);
    const ruff = households[0]!;
    expect(ruff.surname).toBe("Ruff");
    expect(ruff.accounts.map((a) => a.id).sort()).toEqual([
      "babe-ruff",
      "clara-bowtie",
    ]);
    const combined = ruff.accounts.reduce((s, a) => s + a.cashCents, 0);
    expect(ruff.combinedCashCents).toBe(combined);
    // The standing roster as it stands carries no shared
    // surname: the view stands ready and honestly empty.
    const standingBook = seedClientBook(
      era1Data.clientRoster,
      "Classroom",
      "1926-01-02"
    );
    expect(householdsOf(standingBook, era1Data.clientRoster)).toEqual([]);
  });

  it("hands a client's whole record to the assistant where his broker's desk carries a seat, and withholds it where none does", () => {
    const book = seedClientBook(sharedRoster, "Classroom", "1926-01-02");
    const account = book.keyClients.find((c) => c.id === "babe-ruff")!;
    const base = stateAt(era1Data, "1926-01-02", [
      holding("client-relationship-system", 1),
    ]);
    const state: GameState = { ...base, clientBook: book };

    const record = clientSystemRecord(state, account, sharedRoster, [
      "head-broker",
      "second-broker",
    ]);
    expect(record).not.toBeNull();
    expect(record!.householdSurname).toBe("Ruff");
    expect(record!.householdSize).toBe(2);
    expect(record!.ordersExecuted).toBe(account.ordersExecuted);

    // The same account seated to a second broker, one seat
    // standing: the system does not reach his desk.
    const moved: KeyClientBookAccount = { ...account, brokerId: "second-broker" };
    expect(
      clientSystemRecord(state, moved, sharedRoster, [
        "head-broker",
        "second-broker",
      ])
    ).toBeNull();
    // A second seat reaches him.
    const twoSeats: GameState = {
      ...state,
      techTree: {
        holdings: [holding("client-relationship-system", 2)],
      },
    };
    expect(
      clientSystemRecord(twoSeats, moved, sharedRoster, [
        "head-broker",
        "second-broker",
      ])
    ).not.toBeNull();
    // No system at all: the green book's memory governs.
    const bare: GameState = { ...state, techTree: { holdings: [] } };
    expect(
      clientSystemRecord(bare, account, sharedRoster, ["head-broker"])
    ).toBeNull();
  });
});

/* ---------- Item 6: the BlackBerry ---------- */

describe("Family 9, Item 6 — the BlackBerry", () => {
  it("answers a covered broker's clients inside an event week — their orders do not age — and buys nothing in an ordinary week", () => {
    const withDevice = stateAt(era1Data, "1929-10-26", [
      holding("blackberry"),
    ]);
    const brokers = ["head-broker"];
    // The panic's week: the pack's own event stands inside it.
    const answered = blackberryAnsweredClientIds(
      era1Data,
      withDevice,
      "1929-10-19",
      "1929-10-26",
      brokers
    );
    expect(answered.size).toBeGreaterThan(0);
    // An ordinary week: the desk already does this work.
    expect(
      blackberryAnsweredClientIds(
        era1Data,
        withDevice,
        "1929-10-05",
        "1929-10-12",
        brokers
      ).size
    ).toBe(0);
    // No device: no answer, event week or not.
    expect(
      blackberryAnsweredClientIds(
        era1Data,
        stateAt(era1Data, "1929-10-26", []),
        "1929-10-19",
        "1929-10-26",
        brokers
      ).size
    ).toBe(0);

    // The held clock, in the reconciliation itself: the order
    // neither ages nor expires while its broker answers.
    const book = bookWithPendingOrder(3);
    const firstId = book.keyClients[0]!.id;
    const stepped = reconcileClientBookStep(
      era1Data,
      book,
      "Standard",
      "1926-01-02",
      "1926-01-02",
      "1926-01-09",
      echoActions,
      { holdOrderAgingClientIds: new Set([firstId]) }
    ).book.keyClients[0]!;
    expect(stepped.activeOrder?.status).toBe("pending");
    expect(stepped.activeOrder?.weeksOpen).toBe(3);
  });

  it("stays a counsel's lapse in an event week where the member's broker carries the device, and lets it lapse without one", () => {
    const investor = centuryData.circleRosters[1]!.investors[0]!;
    const graftCircle = (base: GameState): GameState => ({
      ...base,
      circle: {
        ...(base.circle ?? {
          era: 1,
          openedOn: "1926-01-02",
          members: [],
          meetableSince: {},
          withdrawnUntil: {},
          withdrawnTo: {},
          lastMonthlyKey: "1929-10",
          warmthCarriedIn: null,
        }),
        members: [
          {
            investorId: investor.id,
            era: 1,
            metOn: "1926-01-02",
            account: {
              id: investor.id,
              joinedDate: "1926-01-02",
              closedDate: null,
              standing: 80,
              cashCents: 1_000_000,
              holdings: {},
              ordersExecuted: 0,
              commissionEarnedForFirmCents: 0,
              history: [],
            },
            counsels: [
              {
                id: "f9-counsel-1",
                ask: "market",
                companyID: "dunmore-telephone",
                companyName: "Dunmore Telephone",
                shares: 10,
                priceCount: 100,
                priceUnitMultiplier: 8,
                text: "Counsel, in the member's own words.",
                dealtOn: "1929-10-12",
                expiresOn: "1929-10-26",
                followedOn: null,
                ignoredOn: null,
                inverted: false,
              },
            ],
          },
        ],
      },
    });

    const withDevice = graftCircle(
      stateAt(centuryData, "1929-10-19", [holding("blackberry")])
    );
    const stayed = advanceOneWeek(centuryData, withDevice).state;
    const stayedCounsel = stayed.circle!.members[0]!.counsels[0]!;
    expect(stayedCounsel.ignoredOn).toBeNull();
    expect(stayedCounsel.expiresOn).toBe("1929-11-02");
    expect(stayed.circle!.members[0]!.account.standing).toBe(80);

    const withoutDevice = graftCircle(stateAt(centuryData, "1929-10-19", []));
    const lapsed = advanceOneWeek(centuryData, withoutDevice).state;
    const lapsedCounsel = lapsed.circle!.members[0]!.counsels[0]!;
    expect(lapsedCounsel.ignoredOn).toBe("1929-10-26");
    expect(lapsed.circle!.members[0]!.account.standing).toBeLessThan(80);
  }, 120000);
});

/* ---------- Bug Sweep 2, A-6: the estimates window across an era seam ---------- */

describe("Bug Sweep 2, A-6 — the trailing window across an era seam", () => {
  const dividend = (year: number, month: number, day: number, eighths: number) => ({
    date: { year, month, day },
    kind: "cashDividend" as const,
    ratioNumerator: null,
    ratioDenominator: null,
    cashPerShareEighthsOfCent: eighths,
    successorCompanyID: null,
    newName: null,
    verification: "",
    note: "",
  });

  function seamData(segments: LoadedEraData["eraSegments"]): LoadedEraData {
    return {
      ...centuryData,
      eraSegments: segments,
      dates: ["1980-01-05", "1985-03-02"],
      actionsById: {
        "seam-company": [
          // Declared late in the earlier era, inside the
          // trailing window of 1985-03-02; and once inside the
          // later segment.
          dividend(1982, 6, 5, 2400),
          dividend(1984, 6, 2, 2400),
        ],
      },
    } as LoadedEraData;
  }

  it("reads the chained record entire across the seam where the handed data carries both eras", () => {
    const chained = seamData([
      { era: 4, packID: "a", firstDate: "1970-01-03", lastDate: "1982-12-25", priceUnit: "eighths" },
      { era: 5, packID: "b", firstDate: "1983-01-01", lastDate: "1999-12-25", priceUnit: "eighths" },
    ]);
    const state = stateAt(centuryData, "1985-03-02", [
      holding("research-distribution"),
    ]);
    const estimate = streetEstimateFor(chained, state, "seam-company");
    expect(estimate).not.toBeNull();
    // Both dividends stand in the window: (2400 + 2400) / 8 / 3
    // = 200 cents a year — the pre-seam declaration included.
    expect(estimate!.trailingDividendCentsPerShare).toBe(200);
  });

  it("stands silent where the handed data begins inside the window — no partial figure from the in-segment part alone", () => {
    const segmentOnly = seamData([
      { era: 5, packID: "b", firstDate: "1983-01-01", lastDate: "1999-12-25", priceUnit: "eighths" },
    ]);
    const state = stateAt(centuryData, "1985-03-02", [
      holding("research-distribution"),
    ]);
    // The in-segment record alone would figure 100 cents a
    // year; the window's earlier part is not in the handed
    // data, so the line does not stand at all.
    expect(streetEstimateFor(segmentOnly, state, "seam-company")).toBeNull();
    expect(streetEstimateLine(segmentOnly, state, "seam-company")).toBeNull();
  });
});
