import { readFileSync } from "node:fs";
import { resolve } from "node:path";
import { describe, expect, it } from "vitest";
import { houseCommissionOn } from "./commissions";
import {
  reconcileBrokerAutonomy,
  type BrokerAutonomyDoors,
} from "./brokerAutonomy";
import {
  DEFAULT_BROKER_APPEARANCE,
  advanceOneWeek,
  createNewGame,
  ensureFullGameBooks,
  executeFirmTrade,
  getPriceQuoteOnDate,
  indexEraData,
  placeKeyClientTrade,
  settleWholeTransactionCents,
} from "./marketEngine";
import {
  HEAD_BROKER_ID,
  brokerActivityOf,
  createEmptyBrokerActivity,
  hireBroker,
  seatKeyClient,
  setBrokerFirmBookAssignment,
  staffBrokerFor,
  staffingBoard,
} from "./staffing";
import type {
  CompanyDescriptionsFile,
  EraClientRosterFile,
  GameState,
  LoadedEraData,
  MarketPack,
  NewsDeck,
} from "./types";

/**
 * Decision 262 — Brokers Work Their Own Books (Gregory's
 * ruling, Dec 29, 2026). The hired brokers' weekly work on
 * the books seated with them, and on the firm book under the
 * player's assignment alone: the activity itself in a played
 * game, its determinism across a reload, its idempotency by
 * morning, the closed and mandate accounts it never touches,
 * the signed slip it defers to, the firm book it leaves
 * alone until assigned, the commission's parity with the
 * player's own door to the cent, and the save door's seating
 * of the ruling's fields on a save written before it.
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
  return indexEraData(
    pack,
    news,
    descriptions,
    clientRoster,
    undefined,
    undefined,
    ventureCatalog
  );
}

const data = loadRealEra1Data();

function foundFirm(firmName = "Autonomy House"): GameState {
  return createNewGame(data, {
    firmName,
    tier: "Standard",
    broker: DEFAULT_BROKER_APPEARANCE,
    assistantId: "mabel",
  });
}

/** A founded firm with the board's first candidate hired and Babe Ruff's discretionary account seated in the hire's book. */
function hiredHouse(): { state: GameState; brokerId: string } {
  let state = foundFirm();
  const candidate = staffingBoard(state, state.currentDate)[0]!;
  state = hireBroker(state, candidate.id).state;
  state = seatKeyClient(state, "babe-ruff", candidate.id).state;
  return { state, brokerId: candidate.id };
}

function stepWeeks(state: GameState, weeks: number): GameState {
  let working = state;
  for (let i = 0; i < weeks; i++) {
    working = advanceOneWeek(data, working).state;
  }
  return working;
}

function accountOf(state: GameState, clientId: string) {
  return state.clientBook.keyClients.find((c) => c.id === clientId)!;
}

function brokerOf(state: GameState, brokerId: string) {
  return staffBrokerFor({ brokers: state.staffing.brokers }, brokerId)!;
}

/** The trade doors bound to the week's data, as the weekly chain binds them. */
function doorsFor(toDate: string): BrokerAutonomyDoors {
  return {
    quoteOn: (companyID) => getPriceQuoteOnDate(data, companyID, toDate),
    settleCents: (priceCount, shares, unit) =>
      settleWholeTransactionCents(priceCount, shares, unit),
    commissionCentsOn: (doorState, companyID, shares) => {
      const quote = getPriceQuoteOnDate(data, companyID, toDate);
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
  };
}

describe("Decision 262 — the brokers' own work", () => {
  it("works the seated book in a played game: orders settle, commissions accrue to the broker, and the week's notices name the work", () => {
    const { state, brokerId } = hiredHouse();
    const stepped = stepWeeks(state, 4);
    const broker = brokerOf(stepped, brokerId);
    const record = brokerActivityOf(broker);
    // The hire worked: more than one order across the month,
    // all of them on the client book, none on the firm book
    // (no assignment stands).
    expect(record.ordersWorked).toBeGreaterThan(1);
    expect(record.clientOrdersWorked).toBe(record.ordersWorked);
    expect(record.firmOrdersWorked).toBe(0);
    expect(record.commissionEarnedCents).toBeGreaterThan(0);
    expect(record.weeks.length).toBeGreaterThan(0);
    // The account the work fell on carries the same count of
    // settled orders and the same gross commissions: the
    // record and the book are the one work, read twice.
    const babe = accountOf(stepped, "babe-ruff");
    expect(babe.ordersExecuted).toBe(record.clientOrdersWorked);
    expect(babe.commissionEarnedForFirmCents).toBe(
      record.commissionEarnedCents
    );
    expect(Object.keys(babe.holdings).length).toBeGreaterThan(0);
    // The firm's own book was never touched: no holdings, no
    // settled trades.
    expect(stepped.holdings).toEqual({});
    expect(stepped.tradesSettled).toBe(0);
    // A week's notices named the work.
    const named = stepWeeks(state, 1).weekNotices.some(
      (notice) =>
        notice.text.includes(broker.name) &&
        notice.text.includes("was at work this week")
    );
    expect(named).toBe(true);
  });

  it("is deterministic entire, and a save restored at the door mid-run replays the run exactly", () => {
    const { state } = hiredHouse();
    const runA = stepWeeks(state, 6);
    const runB = stepWeeks(state, 6);
    expect(runB).toEqual(runA);

    const midway = stepWeeks(state, 3);
    const restored = ensureFullGameBooks(
      data,
      JSON.parse(JSON.stringify(midway)) as GameState
    );
    const resumed = stepWeeks(restored, 3);
    expect(resumed).toEqual(runA);
  });

  it("is idempotent by its morning: a morning already worked is never worked twice", () => {
    const { state, brokerId } = hiredHouse();
    const toDate = data.dates[state.dateIndex + 1]!;
    const facts: GameState = {
      ...state,
      currentDate: toDate,
      dateIndex: state.dateIndex + 1,
    };
    const first = reconcileBrokerAutonomy(data, facts, toDate, doorsFor(toDate));
    expect(
      first.staffing.brokers.find((b) => b.id === brokerId)?.activity
        ?.ordersWorked ?? 0
    ).toBeGreaterThan(0);
    const seated: GameState = {
      ...facts,
      cashCents: first.cashCents,
      holdings: first.holdings,
      clientBook: first.clientBook,
      staffing: first.staffing,
      lastBrokerWorkDate: first.lastBrokerWorkDate,
    };
    const second = reconcileBrokerAutonomy(
      data,
      seated,
      toDate,
      doorsFor(toDate)
    );
    expect(second.firmEntries).toEqual([]);
    expect(second.notices).toEqual([]);
    expect(second.clientCommissionsDeltaCents).toBe(0);
    expect(second.cashCents).toBe(first.cashCents);
    expect(second.clientBook).toEqual(first.clientBook);
    expect(second.staffing).toEqual(first.staffing);
    expect(second.holdings).toEqual(first.holdings);
  });

  it("never works a closed account, and never works a mandate account at all", () => {
    const { state } = hiredHouse();
    const closed: GameState = {
      ...state,
      clientBook: {
        ...state.clientBook,
        keyClients: state.clientBook.keyClients.map((account) =>
          account.id === "babe-ruff"
            ? { ...account, closedDate: "1926-01-05" }
            : account
        ),
      },
    };
    const steppedClosed = stepWeeks(closed, 4);
    const babeClosed = accountOf(steppedClosed, "babe-ruff");
    expect(babeClosed.ordersExecuted).toBe(0);
    expect(babeClosed.cashCents).toBe(600000);
    expect(babeClosed.holdings).toEqual({});

    // Clara Bowtie's mandate account, seated with the hire
    // and funded at the founding, stands untouched across the
    // same weeks — her signed slip of January 9 included: the
    // autonomy never answers a slip.
    let mandate = foundFirm("Mandate House");
    const candidate = staffingBoard(mandate, mandate.currentDate)[0]!;
    mandate = hireBroker(mandate, candidate.id).state;
    mandate = seatKeyClient(mandate, "clara-bowtie", candidate.id).state;
    const steppedMandate = stepWeeks(mandate, 4);
    const clara = accountOf(steppedMandate, "clara-bowtie");
    expect(clara.ordersExecuted).toBe(0);
    expect(clara.cashCents).toBe(750000);
    expect(clara.holdings).toEqual({});
    expect(
      brokerActivityOf(brokerOf(steppedMandate, candidate.id)).ordersWorked
    ).toBe(0);
  });

  it("defers to a signed slip standing unanswered: the account is left to the player's hand while the slip stands", () => {
    const { state, brokerId } = hiredHouse();
    // Babe Ruff's signed slip of February 6, 1926 arrives in
    // that week's reconciliation and stands pending; the
    // broker's hand stays off the account while it stands.
    const stepped = stepWeeks(state, 5);
    expect(stepped.currentDate).toBe("1926-02-06");
    const babe = accountOf(stepped, "babe-ruff");
    expect(babe.activeOrder?.status).toBe("pending");
    const record = brokerActivityOf(brokerOf(stepped, brokerId));
    expect(record.weeks.some((week) => week.date === "1926-02-06")).toBe(
      false
    );
    expect(record.lastWorkedDate).not.toBe("1926-02-06");
  });

  it("leaves the firm book alone until the player assigns it, then works it and names the trades to the broker", () => {
    const { state, brokerId } = hiredHouse();
    const unassigned = stepWeeks(state, 6);
    expect(
      brokerActivityOf(brokerOf(unassigned, brokerId)).firmOrdersWorked
    ).toBe(0);
    expect(unassigned.holdings).toEqual({});

    // The assignment door refuses the head broker: the firm
    // book already stands in that hand.
    const refused = setBrokerFirmBookAssignment(state, HEAD_BROKER_ID, true);
    expect(refused.ok).toBe(false);

    const assigned = setBrokerFirmBookAssignment(
      unassigned,
      brokerId,
      true
    ).state;
    const worked = stepWeeks(assigned, 3);
    const record = brokerActivityOf(brokerOf(worked, brokerId));
    expect(record.firmOrdersWorked).toBeGreaterThan(0);
    expect(Object.keys(worked.holdings).length).toBeGreaterThan(0);
    expect(worked.tradesSettled).toBe(record.firmOrdersWorked);
    const broker = brokerOf(worked, brokerId);
    const namedEntries = worked.history.filter(
      (entry) =>
        entry.summary.includes(broker.name) &&
        entry.summary.includes("working the firm book")
    );
    expect(namedEntries.length).toBeGreaterThan(0);

    // Standing the broker down stops the firm work; the
    // client work continues.
    const stood = setBrokerFirmBookAssignment(worked, brokerId, false).state;
    const after = stepWeeks(stood, 3);
    expect(brokerActivityOf(brokerOf(after, brokerId)).firmOrdersWorked).toBe(
      record.firmOrdersWorked
    );
  });

  it("settles a soured holding's sale at the player's own commission, to the cent", () => {
    const { state, brokerId } = hiredHouse();
    const toDate = "1926-01-09";
    // Babe's account by hand: no cash to buy with, and two
    // whole positions carried at three times their standing
    // prices — soured past the ruled fall, both of them, so
    // the week's budget of two is spent selling and no buy
    // follows the sales.
    const soured = (companyID: string, shares: number) => {
      const quote = getPriceQuoteOnDate(data, companyID, toDate)!;
      const perShare = settleWholeTransactionCents(quote.count, 1, quote.unit);
      return { shares, totalCostBasisCents: perShare * 3 * shares };
    };
    const handSet: GameState = {
      ...state,
      clientBook: {
        ...state.clientBook,
        keyClients: state.clientBook.keyClients.map((account) =>
          account.id === "babe-ruff"
            ? {
                ...account,
                cashCents: 0,
                holdings: {
                  "apex-lakes-railway": soured("apex-lakes-railway", 100),
                  "dunmore-telephone": soured("dunmore-telephone", 100),
                },
              }
            : account
        ),
      },
    };
    const expectedCommission = (companyID: string) => {
      const quote = getPriceQuoteOnDate(data, companyID, toDate)!;
      return houseCommissionOn(quote.count, 100, quote.unit, toDate, 100)
        .cents;
    };
    const expectedTotal =
      expectedCommission("apex-lakes-railway") +
      expectedCommission("dunmore-telephone");

    const stepped = advanceOneWeek(data, handSet).state;
    const babe = accountOf(stepped, "babe-ruff");
    expect(babe.holdings).toEqual({});
    expect(babe.ordersExecuted).toBe(2);
    expect(babe.commissionEarnedForFirmCents).toBe(expectedTotal);
    const broker = brokerOf(stepped, brokerId);
    // The payroll settled before the work in the step, so the
    // tally standing after it is the week's commissions
    // entire — the share on them falls due next week.
    expect(broker.periodCommissionCents).toBe(expectedTotal);
    expect(brokerActivityOf(broker).commissionEarnedCents).toBe(
      expectedTotal
    );

    // The player's own door, worked by hand on the same
    // morning over the same account, charges the same
    // commissions to the cent and leaves the same book.
    const clone: GameState = {
      ...handSet,
      currentDate: toDate,
      dateIndex: data.dates.indexOf(toDate),
    };
    let byHand = placeKeyClientTrade(
      data,
      clone,
      "babe-ruff",
      "apex-lakes-railway",
      "sell",
      100
    );
    expect(byHand.ok).toBe(true);
    byHand = placeKeyClientTrade(
      data,
      byHand.state,
      "babe-ruff",
      "dunmore-telephone",
      "sell",
      100
    );
    expect(byHand.ok).toBe(true);
    const handBabe = accountOf(byHand.state, "babe-ruff");
    expect(handBabe.commissionEarnedForFirmCents).toBe(expectedTotal);
    expect(handBabe.cashCents).toBe(babe.cashCents);
    expect(handBabe.holdings).toEqual(babe.holdings);
  });

  it("seats the ruling's fields at the save door on a pre-ruling save — and moves nothing else", () => {
    const founded = foundFirm("Old Save House");
    const stripped: GameState = {
      ...founded,
      lastBrokerWorkDate: undefined,
      staffing: {
        brokers: founded.staffing.brokers.map((broker) => {
          const { firmBookAssigned: _a, activity: _b, ...rest } = broker;
          return rest;
        }),
      },
    } as GameState;
    const seated = ensureFullGameBooks(data, stripped);
    expect(seated.lastBrokerWorkDate).toBeNull();
    for (const broker of seated.staffing.brokers) {
      expect(broker.firmBookAssigned).toBe(false);
      expect(broker.activity).toEqual(createEmptyBrokerActivity());
    }
    // Field for field: apart from the fields the ruling adds,
    // the door's output is the save it was handed.
    const {
      lastBrokerWorkDate: _seatedMark,
      staffing: _seatedStaffing,
      ...seatedRest
    } = seated;
    const {
      lastBrokerWorkDate: _strippedMark,
      staffing: _strippedStaffing,
      ...strippedRest
    } = stripped;
    expect(seatedRest).toEqual(strippedRest);
    expect(seated.staffing.brokers.length).toBe(
      stripped.staffing.brokers.length
    );

    // A save already carrying the fields passes untouched.
    const carried = ensureFullGameBooks(data, founded);
    expect(carried.lastBrokerWorkDate).toBeNull();
    expect(carried.staffing).toEqual(founded.staffing);
  });

  it("never works the head broker's book: a firm with no hires sees no broker's work", () => {
    const state = foundFirm("Solo House");
    const stepped = stepWeeks(state, 6);
    const head = brokerOf(stepped, HEAD_BROKER_ID);
    expect(brokerActivityOf(head).ordersWorked).toBe(0);
    expect(
      stepped.weekNotices.some((notice) =>
        notice.text.includes("was at work this week")
      )
    ).toBe(false);
  });
});
