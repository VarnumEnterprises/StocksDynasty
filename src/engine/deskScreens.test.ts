import { readFileSync } from "node:fs";
import { resolve } from "node:path";
import { describe, expect, it } from "vitest";
import {
  ERA1_ROOM_LAYOUT,
  boardBoundsFor,
} from "../config/roomLayouts";
import {
  BOARD_NAMES_ENLARGED,
  BOARD_NAMES_STANDING,
  boardEnlarged,
  boardNameCap,
  boardSeatedCompanyIds,
  deskLineFor,
  deskScreenSeatFor,
  deskScreenSeats,
  quotationDateFor,
  quotationReadingFor,
  teleregisterHeld,
} from "./deskScreens";
import {
  DEFAULT_BROKER_APPEARANCE,
  advanceOneWeek,
  createNewGame,
  ensureFullGameBooks,
  executeFirmTrade,
  getListedCompanies,
  indexCenturyData,
  indexEraData,
} from "./marketEngine";
import {
  HEAD_BROKER_ID,
  createEmptyBrokerActivity,
  createStaffingState,
} from "./staffing";
import type {
  CompanyDescriptionsFile,
  EraClientRosterFile,
  GameState,
  KeyClientBookAccount,
  LoadedEraData,
  MarketPack,
  NewsDeck,
  StaffBroker,
  TechHolding,
} from "./types";

/**
 * Tech Remedy Walk, Family 1 — the Quotation Screens
 * (Gregory's rulings, Dec 29, 2026): the board's measure
 * enforced at eight and at fourteen with the slate itself
 * larger while the enlargement stands; the Teleregister's
 * currency on the board and the folio's reading; the desk
 * screens' fuller line at the desk each serves and nowhere
 * else; the Bloomberg wire at its desk and not at a plain
 * screen's; and the seats counted honestly — a screen past
 * the room's last desk seats nothing. Every reading in the
 * module under test derives from the standing books, so the
 * door proof at the end runs the derivations across
 * ensureFullGameBooks and finds them unchanged: this build
 * seats no field of its own on any save.
 */

function loadCenturyData(): LoadedEraData {
  const root = resolve(process.cwd(), "public/data");
  const read = (name: string) =>
    JSON.parse(readFileSync(resolve(root, name), "utf-8"));
  const eras = [1, 2, 3, 4, 5, 6, 7, 8, 9].map((era) => ({
    pack: read(`pack-trial-era${era}.json`) as MarketPack,
    news: read(`news-deck-trial-era${era}.json`) as NewsDeck,
    clientRoster: read(`era${era}-clients.json`) as EraClientRosterFile,
    circleRoster: read(`era${era}-circle.json`),
    rivalsRoster: read(`era${era}-rivals.json`),
    ventureCatalog: read(`era${era}-ventures.json`),
  }));
  const descriptions = read(
    "company-descriptions-trial.json"
  ) as CompanyDescriptionsFile;
  return indexCenturyData(eras, descriptions);
}

function loadEra1Data(): LoadedEraData {
  const root = resolve(process.cwd(), "public/data");
  const read = (name: string) =>
    JSON.parse(readFileSync(resolve(root, name), "utf-8"));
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

function foundFirm(data: LoadedEraData): GameState {
  return createNewGame(data, {
    firmName: "Quotation House",
    tier: "Classroom",
    broker: DEFAULT_BROKER_APPEARANCE,
    assistantId: "mabel",
  });
}

function withHoldings(state: GameState, nodeIds: string[]): GameState {
  const holdings: TechHolding[] = nodeIds.map((nodeId) => ({
    nodeId,
    takenDate: state.currentDate,
    seats: 1,
  }));
  return { ...state, techTree: { holdings } };
}

function hireRecord(id: string, name: string, hiredOn: string): StaffBroker {
  return {
    id,
    name,
    isHeadBroker: false,
    hiredOn,
    periodCommissionCents: 0,
    salaryOwedCents: 0,
    shareOwedCents: 0,
    firmBookAssigned: false,
    activity: createEmptyBrokerActivity(),
  };
}

function withRoster(state: GameState, hires: StaffBroker[]): GameState {
  const base = createStaffingState(state.currentDate);
  return { ...state, staffing: { brokers: [...base.brokers, ...hires] } };
}

function keyAccount(
  state: GameState,
  opts: {
    id: string;
    brokerId?: string | null;
    standing?: number;
    holdings?: Record<string, { shares: number; totalCostBasisCents: number }>;
  }
): KeyClientBookAccount {
  return {
    id: opts.id,
    joinedDate: state.currentDate,
    closedDate: null,
    brokerId: opts.brokerId ?? null,
    standing: opts.standing ?? 50,
    cashCents: 100000,
    holdings: opts.holdings ?? {},
    ordersExecuted: 0,
    commissionEarnedForFirmCents: 0,
    activeOrder: null,
    lastOrderIssuedDate: null,
    history: [],
  };
}

/* ==================== THE BOARD'S MEASURE ==================== */

describe("Family 1 — the board's measure (Ruling 1)", () => {
  const BOARD_MORNING = "2000-04-15";

  function boardState(ownFirm: number, ownClient: number): GameState {
    const base = foundFirm(centuryData);
    const listed = getListedCompanies(centuryData, BOARD_MORNING);
    expect(listed.length).toBeGreaterThanOrEqual(ownFirm + ownClient);
    const holdings: GameState["holdings"] = {};
    for (const company of listed.slice(0, ownFirm)) {
      holdings[company.id] = { shares: 5, totalCostBasisCents: 1000 };
    }
    const clientHoldings: KeyClientBookAccount["holdings"] = {};
    for (const company of listed.slice(ownFirm, ownFirm + ownClient)) {
      clientHoldings[company.id] = { shares: 3, totalCostBasisCents: 500 };
    }
    const account = keyAccount(base, {
      id: centuryData.clientRoster.clients[0]!.id,
      holdings: clientHoldings,
    });
    return {
      ...base,
      holdings,
      clientBook: { ...base.clientBook, keyClients: [account] },
    };
  }

  it("chalks eight names as it stands — holdings first, then watched — and no name the firm does not hold", () => {
    const state = boardState(10, 6);
    const listed = getListedCompanies(centuryData, BOARD_MORNING);
    const ownInOrder = listed.slice(0, 16).map((c) => c.id);
    const seated = boardSeatedCompanyIds(centuryData, state, BOARD_MORNING);
    expect(boardNameCap(state)).toBe(BOARD_NAMES_STANDING);
    expect(seated).toEqual(ownInOrder.slice(0, 8));
    // A listed name the firm holds nowhere never reaches the board.
    const unheld = listed[20] ?? listed[listed.length - 1]!;
    if (!ownInOrder.includes(unheld.id)) {
      expect(seated).not.toContain(unheld.id);
    }
  });

  it("chalks fourteen with the enlargement held, the watched tier following the holdings entire", () => {
    const base = boardState(10, 6);
    const state = withHoldings(base, ["board-enlargement"]);
    const listed = getListedCompanies(centuryData, BOARD_MORNING);
    const ownInOrder = listed.slice(0, 16).map((c) => c.id);
    expect(boardEnlarged(state)).toBe(true);
    expect(boardNameCap(state)).toBe(BOARD_NAMES_ENLARGED);
    expect(boardSeatedCompanyIds(centuryData, state, BOARD_MORNING)).toEqual(
      ownInOrder.slice(0, 14)
    );
  });

  it("stands short where the firm's own names run short of the measure", () => {
    const state = boardState(3, 0);
    const seated = boardSeatedCompanyIds(centuryData, state, BOARD_MORNING);
    expect(seated.length).toBe(3);
  });

  it("seats a client-held name only while the account stands open", () => {
    const base = boardState(2, 2);
    const closed: GameState = {
      ...base,
      clientBook: {
        ...base.clientBook,
        keyClients: base.clientBook.keyClients.map((a) => ({
          ...a,
          closedDate: "2000-04-01",
        })),
      },
    };
    expect(
      boardSeatedCompanyIds(centuryData, closed, BOARD_MORNING)
    ).toEqual(boardSeatedCompanyIds(centuryData, base, BOARD_MORNING).slice(0, 2));
    expect(
      boardSeatedCompanyIds(centuryData, closed, BOARD_MORNING).length
    ).toBe(2);
  });

  it("keeps the layout's measure and the engine's cap in one figure, and the enlarged slate strictly larger", () => {
    expect(ERA1_ROOM_LAYOUT.boardBounds.maxRows).toBe(BOARD_NAMES_STANDING);
    expect(ERA1_ROOM_LAYOUT.boardBoundsEnlarged.maxRows).toBe(
      BOARD_NAMES_ENLARGED
    );
    const standing = boardBoundsFor(ERA1_ROOM_LAYOUT, false);
    const enlarged = boardBoundsFor(ERA1_ROOM_LAYOUT, true);
    expect(standing).toBe(ERA1_ROOM_LAYOUT.boardBounds);
    expect(enlarged).toBe(ERA1_ROOM_LAYOUT.boardBoundsEnlarged);
    expect(enlarged.w).toBeGreaterThan(standing.w);
    expect(enlarged.h).toBeGreaterThan(standing.h);
    expect(enlarged.maxRows).toBe(BOARD_NAMES_ENLARGED);
  });
});

/* ==================== THE TELEREGISTER'S CURRENCY ==================== */

describe("Family 1 — the Teleregister's currency (Ruling 2)", () => {
  it("reads the Saturday close without the board, and the morning it prints with it", () => {
    const founded = foundFirm(era1Data);
    const stepped = advanceOneWeek(era1Data, founded).state;
    expect(stepped.previousDate < stepped.currentDate).toBe(true);

    expect(teleregisterHeld(stepped)).toBe(false);
    expect(quotationDateFor(stepped)).toBe(stepped.previousDate);
    const handReading = quotationReadingFor(era1Data, stepped);
    expect(handReading.byWire).toBe(false);
    expect(handReading.date).toBe(stepped.previousDate);

    const wired = withHoldings(stepped, ["teleregister-board"]);
    expect(teleregisterHeld(wired)).toBe(true);
    expect(quotationDateFor(wired)).toBe(wired.currentDate);
    const wireReading = quotationReadingFor(era1Data, wired);
    expect(wireReading.byWire).toBe(true);
    expect(wireReading.date).toBe(wired.currentDate);
  });

  it("reads the founding morning itself on the founding morning, wired or not", () => {
    const founded = foundFirm(era1Data);
    expect(quotationDateFor(founded)).toBe(founded.currentDate);
    const wired = withHoldings(founded, ["teleregister-board"]);
    expect(quotationDateFor(wired)).toBe(wired.currentDate);
  });
});

/* ==================== THE DESK SEATS ==================== */

describe("Family 1 — the desk seats (Rulings 3 and 4)", () => {
  const hire1 = hireRecord("hire-1", "First Hire", "1926-01-02");
  const hire2 = hireRecord("hire-2", "Second Hire", "1926-01-02");

  it("seats the head desk first, then each hire's desk, in the register's order", () => {
    const base = withRoster(foundFirm(centuryData), [hire1, hire2]);

    expect(deskScreenSeats(withHoldings(base, ["trans-video"]))).toEqual([
      {
        brokerId: HEAD_BROKER_ID,
        nodeId: "trans-video",
        screenName: "Trans-Lux Trans-Video Closed-Circuit System",
        wire: false,
      },
    ]);
    expect(
      deskScreenSeatFor(withHoldings(base, ["trans-video"]), hire1.id)
    ).toBeNull();

    const two = withHoldings(base, ["trans-video", "quotron-desk-unit"]);
    expect(deskScreenSeats(two).map((s) => s.brokerId)).toEqual([
      HEAD_BROKER_ID,
      hire1.id,
    ]);
    expect(deskScreenSeatFor(two, hire2.id)).toBeNull();
  });

  it("seats a chain's multiples on further desks in chain order", () => {
    const base = withRoster(foundFirm(centuryData), [hire1, hire2]);
    const state = withHoldings(base, [
      "desk-workstation",
      "desk-workstation-second",
      "desk-workstation-third",
    ]);
    expect(
      deskScreenSeats(state).map((s) => `${s.brokerId}:${s.nodeId}`)
    ).toEqual([
      `${HEAD_BROKER_ID}:desk-workstation`,
      `${hire1.id}:desk-workstation-second`,
      `${hire2.id}:desk-workstation-third`,
    ]);
  });

  it("counts the seats honestly: a third screen with two brokers seats nothing", () => {
    const base = withRoster(foundFirm(centuryData), [hire1]);
    const state = withHoldings(base, [
      "desk-workstation",
      "desk-workstation-second",
      "desk-workstation-third",
    ]);
    const seats = deskScreenSeats(state);
    expect(seats.length).toBe(2);
    expect(seats.some((s) => s.nodeId === "desk-workstation-third")).toBe(
      false
    );
  });

  it("seats the Bloomberg wire on its own desks, in chain order behind the early screens", () => {
    const base = withRoster(foundFirm(centuryData), [hire1, hire2]);

    const one = withHoldings(base, ["bloomberg-terminal"]);
    expect(deskScreenSeatFor(one, HEAD_BROKER_ID)?.wire).toBe(true);

    const two = withHoldings(base, [
      "bloomberg-terminal",
      "bloomberg-terminal-second",
    ]);
    expect(deskScreenSeats(two).map((s) => s.wire)).toEqual([true, true]);

    // The register's standing order: the early screen stands
    // first in the queue, the Bloomberg branch behind it.
    const mixed = withHoldings(base, ["quotron-desk-unit", "bloomberg-terminal"]);
    expect(deskScreenSeatFor(mixed, HEAD_BROKER_ID)?.nodeId).toBe(
      "quotron-desk-unit"
    );
    expect(deskScreenSeatFor(mixed, hire1.id)?.wire).toBe(true);
  });
});

/* ==================== THE DESK LINE AND THE WIRE ==================== */

describe("Family 1 — the desk line and the wire (Rulings 3 and 4)", () => {
  it("stands no desk line where no screen serves the desk", () => {
    const state = foundFirm(centuryData);
    expect(deskLineFor(centuryData, state, HEAD_BROKER_ID)).toBeNull();
  });

  it("carries the head desk's book of the day from the firm's own settled history", () => {
    const founded = foundFirm(era1Data);
    const listed = getListedCompanies(era1Data, founded.currentDate);
    const bought = executeFirmTrade(
      era1Data,
      founded,
      listed[0]!.id,
      "buy",
      1
    );
    expect(bought.ok).toBe(true);
    const state = withHoldings(bought.state, ["trans-video"]);
    const line = deskLineFor(era1Data, state, HEAD_BROKER_ID);
    expect(line).not.toBeNull();
    expect(line!.wire).toBe(false);
    expect(line!.bookOfDay.length).toBeGreaterThan(0);
    expect(line!.bookOfDay[0]).toContain("Bought");
    expect(line!.wireNews).toEqual([]);
    expect(line!.wireMessages).toEqual([]);
  });

  it("carries a hire's clients' standing at his own desk, and not at the head desk", () => {
    const hire1 = hireRecord("hire-1", "First Hire", "1926-01-02");
    const base = withRoster(foundFirm(centuryData), [hire1]);
    const clientId = centuryData.clientRoster.clients[0]!.id;
    const account = keyAccount(base, {
      id: clientId,
      brokerId: hire1.id,
      standing: 82,
    });
    const state = withHoldings(
      {
        ...base,
        clientBook: { ...base.clientBook, keyClients: [account] },
      },
      ["trans-video", "quotron-desk-unit"]
    );
    const hireLine = deskLineFor(centuryData, state, hire1.id);
    expect(hireLine).not.toBeNull();
    expect(hireLine!.screenName).toBe("Quotron Desk Quotation System");
    expect(hireLine!.clientStanding).toEqual([
      {
        name: centuryData.clientRoster.clients[0]!.name,
        standing: 82,
        standingWord: "High",
      },
    ]);
    const headLine = deskLineFor(centuryData, state, HEAD_BROKER_ID);
    expect(headLine).not.toBeNull();
    expect(
      headLine!.clientStanding.some((c) => c.name === hireLine!.clientStanding[0]!.name)
    ).toBe(false);
  });

  it("lands the week's news and the Street's messages on a Bloomberg desk, and nowhere else", () => {
    const founded = createNewGame(centuryData, {
      firmName: "Quotation House",
      tier: "Classroom",
      broker: DEFAULT_BROKER_APPEARANCE,
      assistantId: "mabel",
      rivalCount: 3,
    });
    expect(founded.rivals.houses.length).toBeGreaterThan(0);
    const morning = "2000-04-15";
    const idx = centuryData.dates.indexOf(morning);
    expect(idx).toBeGreaterThan(0);
    const previous = centuryData.dates[idx - 1]!;
    const investor = Object.values(centuryData.circleRosters)[0]!
      .investors[0]!;
    const house = founded.rivals.houses[0]!;
    const wired: GameState = {
      ...founded,
      currentDate: morning,
      previousDate: previous,
      dateIndex: idx,
      techTree: {
        holdings: [
          { nodeId: "bloomberg-terminal", takenDate: morning, seats: 1 },
        ],
      },
      circle: {
        ...founded.circle,
        members: [
          {
            investorId: investor.id,
            era: founded.circle.era,
            metOn: "2000-01-01",
            account: {
              id: `circle-${investor.id}`,
              joinedDate: "2000-01-01",
              closedDate: null,
              standing: 80,
              cashCents: 0,
              holdings: {},
              ordersExecuted: 0,
              commissionEarnedForFirmCents: 0,
              history: [],
            },
            counsels: [
              {
                id: "counsel-wire-1",
                ask: "market",
                companyID: "wire-company",
                companyName: "Wire Company",
                shares: 10,
                priceCount: 100,
                priceUnitMultiplier: 1,
                text: "The wire carries the counsel of the house guest.",
                dealtOn: "2000-04-08",
                expiresOn: "2000-04-22",
                followedOn: null,
                ignoredOn: null,
                inverted: false,
              },
            ],
          },
        ],
      },
      rivals: {
        ...founded.rivals,
        inheritances: [
          {
            date: morning,
            kind: "pooledDrift",
            subjectName: "A Departed Client",
            rivalId: house.id,
            count: 1,
          },
        ],
      },
    };

    const line = deskLineFor(centuryData, wired, HEAD_BROKER_ID);
    expect(line).not.toBeNull();
    expect(line!.wire).toBe(true);
    expect(line!.wireNews.some((n) => n.headline === "The Technology Break")).toBe(
      true
    );
    expect(
      line!.wireMessages.some((m) =>
        m.includes("The wire carries the counsel of the house guest.")
      )
    ).toBe(true);
    expect(
      line!.wireMessages.some(
        (m) => m.includes(house.name) && m.includes("Pooled Custom Drifted")
      )
    ).toBe(true);

    // The same morning at a plain screen's desk: the fuller
    // line stands, and the wire does not.
    const plain: GameState = {
      ...wired,
      techTree: {
        holdings: [
          { nodeId: "quotron-desk-unit", takenDate: morning, seats: 1 },
        ],
      },
    };
    const plainLine = deskLineFor(centuryData, plain, HEAD_BROKER_ID);
    expect(plainLine).not.toBeNull();
    expect(plainLine!.wire).toBe(false);
    expect(plainLine!.wireNews).toEqual([]);
    expect(plainLine!.wireMessages).toEqual([]);
  });
});

/* ==================== THE SURFACES ==================== */

describe("Family 1 — the surfaces stand wired to the readings", () => {
  const readSource = (rel: string) =>
    readFileSync(resolve(process.cwd(), rel), "utf-8");

  it("seats the board's names, reading, and bounds in the office", () => {
    const office = readSource("src/components/OfficeScreen.tsx");
    expect(office).toContain("boardSeatedCompanyIds");
    expect(office).toContain("quotationReadingFor");
    expect(office).toContain("boardBoundsFor");
    expect(office).toContain("boardEnlarged");
  });

  it("seats the currency and the head desk's line in the trade folio", () => {
    const folio = readSource("src/components/modals/TradeModal.tsx");
    expect(folio).toContain("quotationReadingFor");
    expect(folio).toContain("Quotations Kept Current By Wire");
    expect(folio).toContain("deskLineFor");
    expect(folio).toContain("DeskLineBlock");
  });

  it("seats a hire's desk line in the Ledger's Staffing tab", () => {
    const ledger = readSource("src/components/modals/LedgerModal.tsx");
    expect(ledger).toContain("deskLineFor");
    expect(ledger).toContain("DeskLineBlock");
  });
});

/* ==================== THE DOOR ==================== */

describe("Family 1 — the save door", () => {
  it("reads every derivation entire across the door, with no field seated of its own", () => {
    const hire1 = hireRecord("hire-1", "First Hire", "1926-01-02");
    const base = withRoster(foundFirm(centuryData), [hire1]);
    const state = withHoldings(base, ["trans-video", "quotron-desk-unit"]);
    const revived = ensureFullGameBooks(
      centuryData,
      JSON.parse(JSON.stringify(state)) as GameState
    );
    expect(deskScreenSeats(revived)).toEqual(deskScreenSeats(state));
    expect(quotationDateFor(revived)).toBe(quotationDateFor(state));
    expect(boardSeatedCompanyIds(centuryData, revived, revived.currentDate)).toEqual(
      boardSeatedCompanyIds(centuryData, state, state.currentDate)
    );
    expect(deskLineFor(centuryData, revived, hire1.id)).toEqual(
      deskLineFor(centuryData, state, hire1.id)
    );
  });
});

describe("Bug Sweep 2 — Sub-Build B: the wire's counsel window and departed members", () => {
  function wiredState(args: {
    dealtOn: string;
    closedDate: string | null;
  }): GameState {
    const founded = createNewGame(centuryData, {
      firmName: "Quotation House",
      tier: "Classroom",
      broker: DEFAULT_BROKER_APPEARANCE,
      assistantId: "mabel",
      rivalCount: 3,
    });
    const morning = "2000-04-15";
    const idx = centuryData.dates.indexOf(morning);
    const previous = centuryData.dates[idx - 1]!;
    const investor = Object.values(centuryData.circleRosters)[0]!
      .investors[0]!;
    return {
      ...founded,
      currentDate: morning,
      previousDate: previous,
      dateIndex: idx,
      techTree: {
        holdings: [
          { nodeId: "bloomberg-terminal", takenDate: morning, seats: 1 },
        ],
      },
      circle: {
        ...founded.circle,
        members: [
          {
            investorId: investor.id,
            era: founded.circle.era,
            metOn: "2000-01-01",
            account: {
              id: `circle-${investor.id}`,
              joinedDate: "2000-01-01",
              closedDate: args.closedDate,
              standing: 80,
              cashCents: 0,
              holdings: {},
              ordersExecuted: 0,
              commissionEarnedForFirmCents: 0,
              history: [],
            },
            counsels: [
              {
                id: "counsel-sweep2",
                ask: "market" as const,
                companyID: "wire-company",
                companyName: "Wire Company",
                shares: 10,
                priceCount: 100,
                priceUnitMultiplier: 1,
                text: "The wire carries the counsel of the house guest.",
                dealtOn: args.dealtOn,
                expiresOn: "2000-12-30",
                followedOn: null,
                ignoredOn: null,
                inverted: false,
              },
            ],
          },
        ],
      },
    };
  }

  it("D-4: old standing counsel still prints at the desk, but is not counted as brought this week; counsel dealt this week is", () => {
    const old = deskLineFor(
      centuryData,
      wiredState({ dealtOn: "2000-01-08", closedDate: null }),
      HEAD_BROKER_ID
    )!;
    expect(
      old.wireMessages.some((m) =>
        m.includes("The wire carries the counsel of the house guest.")
      )
    ).toBe(true);
    expect(old.wireMessagesBroughtThisWeek).toBe(0);

    const fresh = deskLineFor(
      centuryData,
      wiredState({ dealtOn: "2000-04-15", closedDate: null }),
      HEAD_BROKER_ID
    )!;
    expect(fresh.wireMessagesBroughtThisWeek).toBe(1);
  });

  it("D-U5: a departed member's standing counsel does not print — the departed state is reachable (the exit closes the account and clears no counsel), and the wire reads standing members only", () => {
    const departed = deskLineFor(
      centuryData,
      wiredState({ dealtOn: "2000-04-15", closedDate: "2000-04-01" }),
      HEAD_BROKER_ID
    )!;
    expect(
      departed.wireMessages.some((m) =>
        m.includes("The wire carries the counsel of the house guest.")
      )
    ).toBe(false);
    expect(departed.wireMessagesBroughtThisWeek).toBe(0);
  });
});
