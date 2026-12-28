import { readFileSync } from "node:fs";
import { resolve } from "node:path";
import { describe, expect, it } from "vitest";
import { applyConduct } from "./clientBook";
import {
  DEFAULT_BROKER_APPEARANCE,
  advanceOneWeek,
  createNewGame,
  ensureFullGameBooks,
  indexEraData,
} from "./marketEngine";
import {
  CAPACITY_STRAIN_LINE,
  KEY_CLIENTS_PER_BROKER,
  POOLED_CLIENTS_PER_BROKER,
  POOLED_FUNDS_PER_CLIENT_CENTS,
  hireBroker,
  reconcileStaffingCapacity,
  seatKeyClient,
  staffingBoard,
} from "./staffing";
import type {
  CompanyDescriptionsFile,
  EraClientRosterFile,
  GameState,
  KeyClientBookAccount,
  LoadedEraData,
  MarketPack,
  NewsDeck,
} from "./types";

/**
 * Decision 34 — the monthly capacity judgment, built on the
 * figures Gregory settled on Dec 28, 2026 (the tuning walk,
 * Item 1): one broker serves 5 key clients well, the firm
 * serves 30 pooled clients per broker on staff, and the
 * pooled book grows or drifts by 2 clients in a judged month
 * at the roster seeds' own rate of $300 a client. The shape is
 * the reference build's (STAFFING-BUILD-2026-12-08-v1): key
 * strain moves standing under the conduct law and closes no
 * account, pooled drift lays the "Clients Drift Away"
 * memorandum once a month and stands named to a rival house
 * where one stands seated (Decision 88), pooled growth is
 * quiet, and the first sight of a household seats its month
 * silently. Every figure asserted stands in the decision, the
 * tuning walk, or the reference build's record.
 */

function loadRealEra1Data(): LoadedEraData {
  const root = resolve(process.cwd(), "public/data");
  const pack = JSON.parse(
    readFileSync(resolve(root, "pack-trial-era1.json"), "utf-8")
  ) as MarketPack;
  const news = JSON.parse(
    readFileSync(resolve(root, "news-deck-trial-era1.json"), "utf-8")
  ) as NewsDeck;
  const descriptions = JSON.parse(
    readFileSync(resolve(root, "company-descriptions-trial.json"), "utf-8")
  ) as CompanyDescriptionsFile;
  const clientRoster = JSON.parse(
    readFileSync(resolve(root, "era1-clients.json"), "utf-8")
  ) as EraClientRosterFile;
  const ventureCatalog = JSON.parse(
    readFileSync(resolve(root, "era1-ventures.json"), "utf-8")
  ) as unknown;
  const rivalsRoster = JSON.parse(
    readFileSync(resolve(root, "era1-rivals.json"), "utf-8")
  ) as unknown;
  return indexEraData(
    pack,
    news,
    descriptions,
    clientRoster,
    undefined,
    rivalsRoster,
    ventureCatalog
  );
}

const data = loadRealEra1Data();
const roster = data.clientRoster;

function foundFirm(
  tier: GameState["tier"] = "Classroom",
  rivalCount = 0
): GameState {
  return createNewGame(data, {
    firmName: "Capacity House",
    tier,
    broker: DEFAULT_BROKER_APPEARANCE,
    assistantId: "mabel",
    rivalCount,
  });
}

function stepTo(state: GameState, target: string): GameState {
  let s = state;
  let guard = 0;
  while (s.currentDate < target && guard < 600) {
    s = advanceOneWeek(data, s).state;
    guard += 1;
  }
  return s;
}

/** A key account in the Client Book's own shape, standing at the standing its roster record opens with. */
function accountOf(clientId: string, standing: number): KeyClientBookAccount {
  return {
    id: clientId,
    joinedDate: "1926-01-02",
    closedDate: null,
    standing,
    cashCents: 0,
    holdings: {},
    ordersExecuted: 0,
    commissionEarnedForFirmCents: 0,
    activeOrder: null,
    lastOrderIssuedDate: null,
    history: [],
  };
}

describe("Decision 34 — the monthly capacity judgment", () => {
  it("seats the founding month at the founding, and a founded Classroom firm judges its first months unstrained", () => {
    const state = foundFirm("Classroom");
    expect(state.lastCapacityMonthKey).toBe("1926-01");
    // Five key clients on one broker — exactly his capacity —
    // and thirty pooled clients against a pooled capacity of
    // thirty: the February judgment runs and moves nothing.
    const judged = reconcileStaffingCapacity(
      state,
      state.clientBook,
      roster,
      "1926-02-06",
      applyConduct
    );
    expect(judged.monthKey).toBe("1926-02");
    expect(judged.driftedClients).toBe(0);
    expect(judged.book).toBe(state.clientBook);

    // End to end within the founding month: no month has
    // turned, so no judgment runs in the step at all, and the
    // pooled book stands exactly as seeded.
    const stepped = stepTo(state, "1926-01-30");
    expect(stepped.clientBook.pooled.clientCount).toBe(30);
    expect(stepped.clientBook.pooled.combinedFundsCents).toBe(900000);
    expect(stepped.lastCapacityMonthKey).toBe("1926-01");
  });

  it("serves a broker's book strained at six key clients: every open client takes the tempered neglect, the line stands, and a hire's client and a closed account stand untouched", () => {
    let state = foundFirm("Classroom");
    const candidate = staffingBoard(state, state.currentDate)[0]!;
    state = hireBroker(state, candidate.id).state;

    // Two more era faces join the book by hand: Scott
    // Fitzgarland and Will Rogerson in the head broker's book,
    // Charlie Chaplain seated with the hire. Josie Bacon's
    // account stands closed — history, not load.
    const withFaces: GameState = {
      ...state,
      clientBook: {
        ...state.clientBook,
        keyClients: [
          ...state.clientBook.keyClients.map((account) =>
            account.id === "josie-bacon"
              ? { ...account, closedDate: "1926-01-15" }
              : account
          ),
          accountOf("scott-fitzgarland", 62),
          accountOf("will-rogerson", 72),
          accountOf("charlie-chaplain", 48),
        ],
      },
    };
    state = seatKeyClient(withFaces, "charlie-chaplain", candidate.id).state;

    const judged = reconcileStaffingCapacity(
      state,
      state.clientBook,
      roster,
      "1926-02-06",
      applyConduct
    );
    expect(judged.driftedClients).toBe(0);
    const byId = new Map(
      judged.book.keyClients.map((account) => [account.id, account])
    );
    // The head broker's six open clients, each moved by the
    // conduct law's neglect tempered by his own temperament:
    // measured −3, slow −2, quick −5 (Decision 94).
    const strained: Record<string, number> = {
      "babe-ruff": 52,
      "clara-bowtie": 75,
      "henry-fjord": 50,
      "louie-strongarm": 25,
      "scott-fitzgarland": 57,
      "will-rogerson": 69,
    };
    for (const [id, standing] of Object.entries(strained)) {
      const account = byId.get(id)!;
      expect(account.standing).toBe(standing);
      expect(account.history[0]?.summary).toBe(CAPACITY_STRAIN_LINE);
      expect(account.history[0]?.date).toBe("1926-02-06");
      expect(account.history[0]?.id).toBe(`cb-strain-${id}-1926-02`);
      expect(account.closedDate).toBeNull();
    }
    // The hire's one client stands untouched at his opening
    // standing, his history empty: his broker is not strained.
    const charlie = byId.get("charlie-chaplain")!;
    expect(charlie.standing).toBe(48);
    expect(charlie.history).toEqual([]);
    // The closed account is not load and is not judged.
    const josie = byId.get("josie-bacon")!;
    expect(josie.standing).toBe(80);
    expect(
      josie.history.some((entry) => entry.summary === CAPACITY_STRAIN_LINE)
    ).toBe(false);
  });

  it("drifts the pooled book by exactly two in a judged month, lays the memorandum once, and judges nothing twice in the month", () => {
    let state = foundFirm("Classroom");
    state = {
      ...state,
      clientBook: {
        ...state.clientBook,
        pooled: {
          ...state.clientBook.pooled,
          clientCount: 62,
          combinedFundsCents: 62 * POOLED_FUNDS_PER_CLIENT_CENTS,
          standing: 60,
        },
      },
    };
    // The crossing into February judges the month: exactly two
    // clients drift at $300 a client, and the book's standing
    // takes the neglect whole (−3, untempered).
    const crossed = stepTo(state, "1926-02-06");
    expect(crossed.clientBook.pooled.clientCount).toBe(60);
    expect(crossed.clientBook.pooled.combinedFundsCents).toBe(
      60 * POOLED_FUNDS_PER_CLIENT_CENTS
    );
    expect(crossed.clientBook.pooled.standing).toBe(57);
    const memo = crossed.weekNotices.find((notice) =>
      notice.text.startsWith("Clients Drift Away")
    );
    expect(memo).toBeTruthy();
    expect(memo?.text).toContain("2 of its clients drifted away this month");
    expect(memo?.text).toContain("now counts 60 clients");
    // No rival stands seated in this firm, so no house is named.
    expect(memo?.text).not.toContain("drifted away this month, to");

    // The rest of February judges nothing: the count stands,
    // and no second memorandum stands in the month's later
    // weeks.
    const lateFebruary = stepTo(crossed, "1926-02-27");
    expect(lateFebruary.clientBook.pooled.clientCount).toBe(60);
    expect(
      lateFebruary.weekNotices.some((notice) =>
        notice.text.startsWith("Clients Drift Away")
      )
    ).toBe(false);
    // The same discipline at the function's own door: a second
    // reading inside the seated month returns the book untouched.
    const again = reconcileStaffingCapacity(
      crossed,
      crossed.clientBook,
      roster,
      "1926-02-13",
      applyConduct
    );
    expect(again.book).toBe(crossed.clientBook);
    expect(again.driftedClients).toBe(0);
  });

  it("names the drift to a rival house where one stands seated, and keeps the street's ledger (Decision 88)", () => {
    let state = foundFirm("Classroom", 3);
    expect(state.rivals.houses.length).toBe(3);
    state = {
      ...state,
      clientBook: {
        ...state.clientBook,
        pooled: {
          ...state.clientBook.pooled,
          clientCount: 62,
          combinedFundsCents: 62 * POOLED_FUNDS_PER_CLIENT_CENTS,
          standing: 60,
        },
      },
    };
    const crossed = stepTo(state, "1926-02-06");
    const memo = crossed.weekNotices.find((notice) =>
      notice.text.startsWith("Clients Drift Away")
    );
    expect(memo?.text).toContain("drifted away this month, to ");
    const inheritances = crossed.rivals.inheritances.filter(
      (entry) => entry.kind === "pooledDrift"
    );
    expect(inheritances.length).toBe(1);
    expect(inheritances[0]?.subjectName).toBe("The pooled book");
    expect(inheritances[0]?.count).toBe(2);
    const house = crossed.rivals.houses.find(
      (h) => h.id === inheritances[0]?.rivalId
    );
    expect(house).toBeTruthy();
    expect(memo?.text).toContain(`to ${house?.name}.`);
  });

  it("grows the pooled book by two in a judged month where spare capacity stands — quietly, at the same rate", () => {
    const state = foundFirm("Standard");
    // Twenty pooled clients against a capacity of thirty: the
    // February judgment grows the book by two at $300 a
    // client, and lays no memorandum.
    const crossed = stepTo(state, "1926-02-06");
    expect(crossed.clientBook.pooled.clientCount).toBe(22);
    expect(crossed.clientBook.pooled.combinedFundsCents).toBe(660000);
    expect(crossed.clientBook.pooled.standing).toBe(60);
    expect(
      crossed.weekNotices.some((notice) =>
        notice.text.startsWith("Clients Drift Away")
      )
    ).toBe(false);

    // The room caps the growth: a book one under its capacity
    // gains the one, and a book at its capacity stands.
    const oneRoom: GameState = {
      ...state,
      clientBook: {
        ...state.clientBook,
        pooled: { ...state.clientBook.pooled, clientCount: 29 },
      },
    };
    const grown = reconcileStaffingCapacity(
      oneRoom,
      oneRoom.clientBook,
      roster,
      "1926-02-06",
      applyConduct
    );
    expect(grown.book.pooled.clientCount).toBe(POOLED_CLIENTS_PER_BROKER);
    const atCapacity = reconcileStaffingCapacity(
      { ...oneRoom, clientBook: grown.book },
      grown.book,
      roster,
      "1926-03-06",
      applyConduct
    );
    expect(atCapacity.book).toBe(grown.book);
  });

  it("seats the month silently at the first sight of a household: no retroactive judgment, at the function's door and at the save door", () => {
    // A state carrying no seated month, its book far over
    // capacity: the first reading seats the month and judges
    // nothing, however the book stands.
    const founded = foundFirm("Classroom");
    const unseated: GameState = {
      ...founded,
      lastCapacityMonthKey: undefined,
      clientBook: {
        ...founded.clientBook,
        pooled: {
          ...founded.clientBook.pooled,
          clientCount: 62,
          combinedFundsCents: 62 * POOLED_FUNDS_PER_CLIENT_CENTS,
        },
      },
    };
    const seated = reconcileStaffingCapacity(
      unseated,
      unseated.clientBook,
      roster,
      "1926-03-06",
      applyConduct
    );
    expect(seated.monthKey).toBe("1926-03");
    expect(seated.book).toBe(unseated.clientBook);
    expect(seated.driftedClients).toBe(0);
    // The turning of the next month judges as it always has.
    const judged = reconcileStaffingCapacity(
      { ...unseated, lastCapacityMonthKey: seated.monthKey },
      unseated.clientBook,
      roster,
      "1926-04-03",
      applyConduct
    );
    expect(judged.driftedClients).toBe(2);

    // The save door: a save written before the judgment stood
    // seats its standing month and nothing else — no cent
    // moved, no standing moved, the rest of the state standing
    // exactly as written.
    const raw = JSON.parse(JSON.stringify(founded)) as GameState;
    delete (raw as unknown as Record<string, unknown>).lastCapacityMonthKey;
    const repaired = ensureFullGameBooks(data, raw);
    expect(repaired.lastCapacityMonthKey).toBe("1926-01");
    const strip = (s: GameState) => {
      const clone = JSON.parse(JSON.stringify(s)) as Record<string, unknown>;
      delete clone.lastCapacityMonthKey;
      return JSON.stringify(clone);
    };
    expect(strip(repaired)).toBe(strip(founded));
    expect(repaired.cashCents).toBe(founded.cashCents);
    // A save already carrying its month passes untouched.
    const again = ensureFullGameBooks(data, repaired);
    expect(again).toBe(repaired);
  });

  it("keeps the settled figures in one place: five key clients, thirty pooled, two a month, three hundred dollars a pooled client", () => {
    expect(KEY_CLIENTS_PER_BROKER).toBe(5);
    expect(POOLED_CLIENTS_PER_BROKER).toBe(30);
    expect(POOLED_FUNDS_PER_CLIENT_CENTS).toBe(30000);
  });
});
