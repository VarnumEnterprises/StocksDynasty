import { readFileSync } from "node:fs";
import { resolve } from "node:path";
import { describe, expect, it } from "vitest";
import {
  DEFAULT_BROKER_APPEARANCE,
  advanceOneWeek,
  createNewGame,
  ensureFullGameBooks,
  executeAllocatedOrder,
  executeFirmTrade,
  executionTermsOn,
  getPriceQuoteOnDate,
  indexEraData,
  placeKeyClientTrade,
  previewFirmTrade,
  settleWholeTransactionCents,
} from "./marketEngine";
import {
  reconcileBrokerAutonomy,
  type BrokerAutonomyDoors,
} from "./brokerAutonomy";
import { houseCommissionOn } from "./commissions";
import {
  ALGO_NODE_ID,
  COLOCATION_NODE_ID,
  DOT_NODE_ID,
  FIX_NODE_ID,
  INSTINET_NODE_ID,
  OMS_NODE_ID,
  PRIVATE_WIRE_NODE_ID,
  allocateOrderShares,
  cancelStandingInstruction,
  isStrainedWeek,
  setStandingInstruction,
  standingInstructionsOf,
} from "./routingLine";
import { takeTechNode } from "./techTree";
import {
  brokerActivityOf,
  hireBroker,
  seatKeyClient,
  setBrokerFirmBookAssignment,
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
 * Family 8 — the Routing Line (Gregory's rulings, Dec 29,
 * 2026; TECH-REMEDY-WALK Family 8). The execution-quality
 * foundation and its seven rulings, each proven both ways:
 * the slip in a strained week and the clean fill in a quiet
 * one; the wire holding the firm's terms; the block crossing
 * whole against the block moving the standing on the floor;
 * the small order's guaranteed landing; the FIX road under a
 * strained cross; the Order Management System's allocation
 * and its pre-trade refusal with the reason on its face; a
 * standing instruction worked, reported, and retired, with
 * the brokers' reservation of its names; the co-located
 * opening standing in a fast week; and the save door's
 * seating of the family's two fields on a pre-family save.
 *
 * Fixture note: where a ruling's system stands later than
 * the era under test (the Order Management System's own
 * prerequisite chain cannot stand in Era 1's calendar), the
 * holding is seated directly on the tree — the routing doors
 * read holdings, and the taking calendar is the tree's own
 * tested law. Where the calendar allows, the node is taken
 * through takeTechNode itself.
 */

function loadEra(
  era: number,
  withCircleAndVentures = true
): LoadedEraData {
  const root = resolve(process.cwd(), "public/data");
  const pack = JSON.parse(
    readFileSync(resolve(root, `pack-trial-era${era}.json`), "utf-8")
  ) as MarketPack;
  const news = JSON.parse(
    readFileSync(resolve(root, `news-deck-trial-era${era}.json`), "utf-8")
  ) as NewsDeck;
  const descriptions = JSON.parse(
    readFileSync(resolve(root, "company-descriptions-trial.json"), "utf-8")
  ) as CompanyDescriptionsFile;
  const clientRoster = JSON.parse(
    readFileSync(resolve(root, `era${era}-clients.json`), "utf-8")
  ) as EraClientRosterFile;
  const circle = withCircleAndVentures
    ? (JSON.parse(
        readFileSync(resolve(root, `era${era}-circle.json`), "utf-8")
      ) as unknown)
    : undefined;
  const rivals = withCircleAndVentures
    ? (JSON.parse(
        readFileSync(resolve(root, `era${era}-rivals.json`), "utf-8")
      ) as unknown)
    : undefined;
  const ventures = withCircleAndVentures
    ? (JSON.parse(
        readFileSync(resolve(root, `era${era}-ventures.json`), "utf-8")
      ) as unknown)
    : undefined;
  return indexEraData(
    pack,
    news,
    descriptions,
    clientRoster,
    circle as never,
    rivals as never,
    ventures as never
  );
}

const era1 = loadEra(1);

function foundFirm(
  data: LoadedEraData,
  firmName = "Routing House"
): GameState {
  return createNewGame(data, {
    firmName,
    tier: "Standard",
    broker: DEFAULT_BROKER_APPEARANCE,
    assistantId: "mabel",
  });
}

/** Seats routing holdings directly on the tree (see the fixture note above). */
function withHoldings(state: GameState, nodeIds: string[]): GameState {
  return {
    ...state,
    techTree: {
      holdings: nodeIds.map((nodeId) => ({
        nodeId,
        takenDate: state.currentDate,
        seats: 1,
      })),
    },
  };
}

/** Moves a founded state's morning to a named Saturday of its own data. */
function onDate(data: LoadedEraData, state: GameState, date: string): GameState {
  return { ...state, currentDate: date, dateIndex: data.dates.indexOf(date) };
}

/** The first company quoted on the morning, with a standing worth trading. */
function quotedCompany(data: LoadedEraData, date: string): string {
  for (const company of Object.values(data.companiesById)) {
    if (getPriceQuoteOnDate(data, company.id, date)) return company.id;
  }
  throw new Error(`no company quoted on ${date}`);
}

const PANIC_SATURDAY = "1929-11-02";
const QUIET_SATURDAY = "1926-06-05";

describe("the foundation — execution quality and the strained weeks", () => {
  it("names the strained set from the record: the panic Saturdays stand strained, their neighbours do not", () => {
    expect(isStrainedWeek("1929-10-19")).toBe(false);
    expect(isStrainedWeek("1929-10-26")).toBe(true);
    expect(isStrainedWeek(PANIC_SATURDAY)).toBe(true);
    expect(isStrainedWeek("1929-11-30")).toBe(true);
    expect(isStrainedWeek("1929-12-07")).toBe(false);
    expect(isStrainedWeek("1968-11-02")).toBe(true);
    expect(isStrainedWeek("1987-10-24")).toBe(true);
    expect(isStrainedWeek(QUIET_SATURDAY)).toBe(false);
  });

  it("fills at the standing entire in a quiet week, exactly as the game has always filled", () => {
    const state = onDate(era1, foundFirm(era1), QUIET_SATURDAY);
    const company = quotedCompany(era1, QUIET_SATURDAY);
    const terms = executionTermsOn(era1, state, company, "buy", 100, "floor");
    expect(terms).not.toBeNull();
    expect(terms!.kind).toBe("standing");
    expect(terms!.principalCents).toBe(terms!.standingPrincipalCents);
    expect(terms!.note).toBeNull();
    expect(terms!.faceNote).toBeNull();
  });

  it("slips in a strained week — the buy pays more, the sell receives less, and the slip is a share of the principal", () => {
    const state = onDate(era1, foundFirm(era1), PANIC_SATURDAY);
    const company = quotedCompany(era1, PANIC_SATURDAY);
    const buy = executionTermsOn(era1, state, company, "buy", 100, "floor")!;
    const sell = executionTermsOn(era1, state, company, "sell", 100, "floor")!;
    expect(buy.kind).toBe("slipped");
    expect(sell.kind).toBe("slipped");
    // TUNING: the slip takes 2 of every 100 of the principal.
    expect(buy.principalCents).toBe(
      buy.standingPrincipalCents +
        Math.round((buy.standingPrincipalCents * 2) / 100)
    );
    expect(sell.principalCents).toBe(
      sell.standingPrincipalCents -
        Math.round((sell.standingPrincipalCents * 2) / 100)
    );
    expect(buy.note).not.toBeNull();
    expect(buy.faceNote).not.toBeNull();
  });

  it("settles the slipped fill through the firm's own door, names it on the trade's record, and charges commission on the standing count alone", () => {
    const state = onDate(era1, foundFirm(era1), PANIC_SATURDAY);
    const company = quotedCompany(era1, PANIC_SATURDAY);
    const terms = executionTermsOn(era1, state, company, "buy", 100, "floor")!;
    const preview = previewFirmTrade(era1, state, company, "buy", 100);
    expect(preview.valid).toBe(true);
    expect(preview.executionNote).toBe(terms.faceNote);

    const res = executeFirmTrade(era1, state, company, "buy", 100);
    expect(res.ok).toBe(true);
    expect(res.state.cashCents).toBe(
      state.cashCents - terms.principalCents - preview.commissionCents
    );
    const entry = res.state.history.find((e) =>
      e.summary.includes(terms.note!)
    );
    expect(entry).toBeDefined();

    // The same trade on a quiet morning carries no such naming.
    const quiet = onDate(era1, foundFirm(era1), QUIET_SATURDAY);
    const quietCompany = quotedCompany(era1, QUIET_SATURDAY);
    const quietRes = executeFirmTrade(era1, quiet, quietCompany, "buy", 100);
    expect(quietRes.ok).toBe(true);
    expect(
      quietRes.state.history.some((e) =>
        e.summary.includes("slipped in the week's crush")
      )
    ).toBe(false);
  });
});

describe("ruling 1 — the Private Wire holds the firm's terms", () => {
  it("carries the firm's orders at the standing through a strained week", () => {
    // The wire stands in the tree from 1938, so its proof
    // rides the paperwork-crunch Saturdays of 1968 — the
    // first strained weeks of its own era. The firm is
    // founded on Era 1's book and its morning moved; the
    // routing doors read the state they are handed.
    const era4 = loadEra(4);
    const crunch = "1968-11-02";
    let state = onDate(era4, foundFirm(era1), "1968-06-05");
    const taken = takeTechNode(state, PRIVATE_WIRE_NODE_ID, 10_000_000_000);
    expect(taken.ok).toBe(true);
    state = onDate(era4, taken.state, crunch);
    const company = quotedCompany(era4, crunch);
    const terms = executionTermsOn(era4, state, company, "buy", 100, "floor")!;
    expect(terms.kind).toBe("standing");
    expect(terms.principalCents).toBe(terms.standingPrincipalCents);

    // The same order in the same week, from a house without
    // the wire, slips.
    const bare = onDate(era4, foundFirm(era1), crunch);
    const bareTerms = executionTermsOn(era4, bare, company, "buy", 100, "floor")!;
    expect(bareTerms.kind).toBe("slipped");
  });
});

describe("ruling 3 — DOT and SuperDOT land the small order on time", () => {
  it("guarantees the small order in a strained week, and only the small order", () => {
    // The system stands in the tree from March 1, 1976, so
    // its proof rides the crash Saturdays of October 1987.
    const era5 = loadEra(5);
    const crash = "1987-10-24";
    let state = onDate(era5, foundFirm(era1), "1987-10-03");
    const dot = takeTechNode(state, DOT_NODE_ID, 10_000_000_000);
    expect(dot.ok).toBe(true);
    state = onDate(era5, dot.state, crash);
    const company = quotedCompany(era5, crash);

    const small = executionTermsOn(era5, state, company, "buy", 100, "floor")!;
    expect(small.kind).toBe("standing");
    expect(small.principalCents).toBe(small.standingPrincipalCents);

    // A larger order in the same week still slips: the
    // guarantee is the small order's, not the week's.
    const larger = executionTermsOn(era5, state, company, "buy", 500, "floor")!;
    expect(larger.kind).toBe("slipped");

    // Without the system the small order slips with the rest.
    const bare = onDate(era5, foundFirm(era1), crash);
    const bareSmall = executionTermsOn(era5, bare, company, "buy", 100, "floor")!;
    expect(bareSmall.kind).toBe("slipped");
  });
});

describe("ruling 2 — Instinet crosses the block whole; the floor moves under it", () => {
  it("reads the block on the floor at a worsened standing, and across at the standing entire", () => {
    const era5 = loadEra(5);
    let state = onDate(era5, foundFirm(era1), "1980-06-07");
    const instinet = takeTechNode(state, INSTINET_NODE_ID, 10_000_000_000);
    expect(instinet.ok).toBe(true);
    state = instinet.state;
    const company = quotedCompany(era5, state.currentDate);

    // Below the block line the floor fills at the standing.
    const small = executionTermsOn(era5, state, company, "buy", 500, "floor")!;
    expect(small.kind).toBe("standing");

    // TUNING: a block is 1,000 shares. On the floor its own
    // weight moves the standing against the house by 3 of
    // every 100 of the principal.
    const block = executionTermsOn(era5, state, company, "buy", 1000, "floor")!;
    expect(block.kind).toBe("blockMoved");
    expect(block.principalCents).toBe(
      block.standingPrincipalCents +
        Math.round((block.standingPrincipalCents * 3) / 100)
    );

    // Across the network the same block executes whole at
    // the standing.
    const crossed = executionTermsOn(era5, state, company, "buy", 1000, "cross")!;
    expect(crossed.kind).toBe("crossed");
    expect(crossed.principalCents).toBe(crossed.standingPrincipalCents);

    // The crossing is refused to a house without the network,
    // and to an order under the block line.
    const bare = onDate(era5, foundFirm(era1), "1980-06-07");
    const refused = executionTermsOn(era5, bare, company, "buy", 1000, "cross")!;
    expect(refused.refusal).not.toBeNull();
    const underLine = executionTermsOn(era5, state, company, "buy", 500, "cross")!;
    expect(underLine.refusal).not.toBeNull();
  });
});

describe("ruling 4 — FIX is the road the crossing reads in a strained week", () => {
  it("slips a strained cross without FIX and holds it entire with FIX", () => {
    const era7 = loadEra(7);
    const strained = "2008-10-11";
    let state = onDate(era7, foundFirm(era1), "2008-06-07");
    const instinet = takeTechNode(state, INSTINET_NODE_ID, 10_000_000_000);
    expect(instinet.ok).toBe(true);
    state = onDate(era7, instinet.state, strained);
    const company = quotedCompany(era7, strained);

    const noFix = executionTermsOn(era7, state, company, "buy", 1000, "cross")!;
    expect(noFix.kind).toBe("crossedSlipped");
    expect(noFix.principalCents).toBeGreaterThan(noFix.standingPrincipalCents);

    const fix = takeTechNode(
      onDate(era7, instinet.state, "2008-06-07"),
      FIX_NODE_ID,
      10_000_000_000
    );
    expect(fix.ok).toBe(true);
    const fixed = onDate(era7, fix.state, strained);
    const withFix = executionTermsOn(era7, fixed, company, "buy", 1000, "cross")!;
    expect(withFix.kind).toBe("crossed");
    expect(withFix.principalCents).toBe(withFix.standingPrincipalCents);
  });
});

describe("ruling 7 — Co-Location executes at the week's opening standing in a fast week", () => {
  it("finds a fast week in the era's own record and fills the co-located firm at the opening standing", () => {
    let found: {
      data: LoadedEraData;
      date: string;
      company: string;
    } | null = null;
    for (const era of [8, 9]) {
      const data = loadEra(era);
      const base = withHoldings(foundFirm(era1), [COLOCATION_NODE_ID]);
      for (const date of data.dates) {
        if (date < "2010-09-25") continue;
        const state = onDate(data, base, date);
        for (const company of Object.values(data.companiesById)) {
          const terms = executionTermsOn(
            data,
            state,
            company.id,
            "buy",
            100,
            "floor"
          );
          if (terms && terms.kind === "opening") {
            found = { data, date, company: company.id };
            break;
          }
        }
        if (found) break;
      }
      if (found) break;
    }
    expect(found).not.toBeNull();
    const { data, date, company } = found!;

    const colocated = onDate(
      data,
      withHoldings(foundFirm(era1), [COLOCATION_NODE_ID]),
      date
    );
    const terms = executionTermsOn(data, colocated, company, "buy", 100, "floor")!;
    expect(terms.kind).toBe("opening");
    // The opening standing is the previous week's own: the
    // principal is the previous quotation's, settled whole.
    const previousDate =
      data.dates[data.dates.indexOf(date) - 1]!;
    const previous = getPriceQuoteOnDate(data, company, previousDate)!;
    expect(terms.principalCents).toBe(
      settleWholeTransactionCents(previous.count, 100, previous.unit)
    );
    expect(terms.principalCents).not.toBe(terms.standingPrincipalCents);

    // The same order from a house without the co-location
    // rack does not read the opening standing.
    const bare = onDate(data, foundFirm(era1), date);
    const bareTerms = executionTermsOn(data, bare, company, "buy", 100, "floor")!;
    expect(bareTerms.kind).not.toBe("opening");
  });
});

describe("ruling 5 — the Order Management System works one order across accounts", () => {
  it("allocates as the blotter allocates: equal lots, the remainder one each to the first accounts", () => {
    expect(allocateOrderShares(100, 3)).toEqual([34, 33, 33]);
    expect(allocateOrderShares(2, 3)).toEqual([1, 1, 0]);
    expect(allocateOrderShares(1000, 1)).toEqual([1000]);
    expect(allocateOrderShares(7, 2)).toEqual([4, 3]);
  });

  // The opening book at the Standard tier stands with Babe
  // Ruff (discretionary), Clara Bowtie (mandate), and Henry
  // Fjord (advisory) already in it; the system's holding is
  // seated directly (see the fixture note at the head).
  function omsHouse(): GameState {
    return withHoldings(foundFirm(era1), [OMS_NODE_ID]);
  }

  it("settles every leg through the client doors, the commissions standing in the firm's cash", () => {
    // Henry's account opens awaiting his wire; fund it by
    // hand so his leg can stand.
    const seated = omsHouse();
    const state: GameState = {
      ...seated,
      clientBook: {
        ...seated.clientBook,
        keyClients: seated.clientBook.keyClients.map((account) =>
          account.id === "henry-fjord"
            ? { ...account, cashCents: 600000 }
            : account
        ),
      },
    };
    const company = quotedCompany(era1, state.currentDate);
    const res = executeAllocatedOrder(era1, state, company, "buy", 100, [
      "babe-ruff",
      "henry-fjord",
    ]);
    expect(res.ok).toBe(true);
    const babe = res.state.clientBook.keyClients.find(
      (c) => c.id === "babe-ruff"
    )!;
    const henry = res.state.clientBook.keyClients.find(
      (c) => c.id === "henry-fjord"
    )!;
    expect(babe.holdings[company]?.shares).toBe(50);
    expect(henry.holdings[company]?.shares).toBe(50);
    expect(babe.ordersExecuted).toBe(1);
    expect(henry.ordersExecuted).toBe(1);
    // Client money stayed on the client accounts; the firm
    // gained only the commissions (Decision 98).
    expect(res.state.cashCents).toBeGreaterThan(state.cashCents);
    expect(res.state.cashCents - state.cashCents).toBe(
      babe.commissionEarnedForFirmCents + henry.commissionEarnedForFirmCents
    );
  });

  it("refuses the whole order before any leg goes when one leg would breach its account, with the reason on its face", () => {
    const seated = omsHouse();
    const company = quotedCompany(era1, seated.currentDate);
    // Henry's purse is emptied by hand: his leg of the order
    // cannot be paid for, so the order may not go at all.
    const broke: GameState = {
      ...seated,
      clientBook: {
        ...seated.clientBook,
        keyClients: seated.clientBook.keyClients.map((account) =>
          account.id === "henry-fjord"
            ? { ...account, cashCents: 0 }
            : account
        ),
      },
    };
    const res = executeAllocatedOrder(era1, broke, company, "buy", 100, [
      "babe-ruff",
      "henry-fjord",
    ]);
    expect(res.ok).toBe(false);
    expect(res.message).toContain("Henry");
    expect(res.message).toContain("segregated account holds");
    // Nothing settled: the state handed back is the state
    // handed in, Babe's leg included.
    expect(res.state).toBe(broke);
  });

  it("refuses a mandate account's leg: the rule stands on the order's face", () => {
    const state = omsHouse();
    const company = quotedCompany(era1, state.currentDate);
    const res = executeAllocatedOrder(era1, state, company, "buy", 100, [
      "babe-ruff",
      "clara-bowtie",
    ]);
    expect(res.ok).toBe(false);
    expect(res.message).toContain("Clara");
    expect(res.state).toBe(state);
  });

  it("is refused entire where the house keeps no such system", () => {
    const state = foundFirm(era1);
    const company = quotedCompany(era1, state.currentDate);
    const res = executeAllocatedOrder(era1, state, company, "buy", 100, [
      "babe-ruff",
    ]);
    expect(res.ok).toBe(false);
    expect(res.state).toBe(state);
  });
});

describe("ruling 6 — Algorithmic Trading works the player's standing instructions", () => {
  function algoHouse(): GameState {
    return withHoldings(foundFirm(era1), [ALGO_NODE_ID]);
  }

  it("gathers toward the standing week by week, reports the work in the week's notices, and retires at the standing", () => {
    const state = algoHouse();
    const company = quotedCompany(era1, state.currentDate);
    const set = setStandingInstruction(state, company, "accumulate", 100);
    expect(set.ok).toBe(true);

    const stepped = advanceOneWeek(era1, set.state).state;
    expect(stepped.holdings[company]?.shares).toBe(100);
    expect(standingInstructionsOf(stepped)).toEqual([]);
    const notice = stepped.weekNotices.find((n) =>
      n.text.includes("house machine worked its standing instruction")
    );
    expect(notice).toBeDefined();
    // The machine's trades are the firm's trades: one
    // settled trade stands in the count.
    expect(stepped.tradesSettled).toBe(1);
  });

  it("deals a name down to its standing and no further", () => {
    const state = algoHouse();
    const company = quotedCompany(era1, state.currentDate);
    const seeded: GameState = {
      ...state,
      holdings: {
        [company]: { shares: 150, totalCostBasisCents: 150 * 1000 },
      },
    };
    const set = setStandingInstruction(seeded, company, "distribute", 50);
    expect(set.ok).toBe(true);
    const stepped = advanceOneWeek(era1, set.state).state;
    expect(stepped.holdings[company]?.shares).toBe(50);
    expect(standingInstructionsOf(stepped)).toEqual([]);
  });

  it("stands silent and unworked in a week the door refuses — no cash, no trade, no notice, the rule standing", () => {
    const state = algoHouse();
    const company = quotedCompany(era1, state.currentDate);
    const set = setStandingInstruction(state, company, "accumulate", 100);
    expect(set.ok).toBe(true);
    const penniless: GameState = { ...set.state, cashCents: 1 };
    const stepped = advanceOneWeek(era1, penniless).state;
    expect(stepped.holdings[company]).toBeUndefined();
    expect(standingInstructionsOf(stepped).length).toBe(1);
    expect(
      stepped.weekNotices.some((n) =>
        n.text.includes("standing instruction")
      )
    ).toBe(false);
  });

  it("replaces one instruction with another on the same name, and cancels at the player's word", () => {
    const state = algoHouse();
    const company = quotedCompany(era1, state.currentDate);
    const first = setStandingInstruction(state, company, "accumulate", 100);
    const second = setStandingInstruction(
      first.state,
      company,
      "distribute",
      25
    );
    expect(second.ok).toBe(true);
    expect(second.message).toContain("replaced");
    expect(standingInstructionsOf(second.state)).toEqual([
      expect.objectContaining({ kind: "distribute", targetShares: 25 }),
    ]);
    const cancelled = cancelStandingInstruction(
      second.state,
      standingInstructionsOf(second.state)[0]!.id
    );
    expect(cancelled.ok).toBe(true);
    expect(standingInstructionsOf(cancelled.state)).toEqual([]);
  });

  it("refuses an instruction where the house keeps no algorithmic system", () => {
    const state = foundFirm(era1);
    const company = quotedCompany(era1, state.currentDate);
    const res = setStandingInstruction(state, company, "accumulate", 100);
    expect(res.ok).toBe(false);
    expect(res.state).toBe(state);
  });

  it("reserves the instructed name from the brokers' firm-book work: the soured holding stands untouched by the assigned broker while the machine's charge stands", () => {
    // A hired broker, assigned to the firm book, and a firm
    // holding soured past the ruled fall in one name alone —
    // the broker's certain sale on any ordinary week. The
    // firm's cash is set too low for any buy to settle, so
    // the firm book's only possible work is that sale. The
    // autonomy step is read directly, as its own tests read
    // it, so no other machinery of the week can move the
    // holding first.
    const toDate = "1926-01-09";
    const company = "apex-lakes-railway";
    const doors: BrokerAutonomyDoors = {
      quoteOn: (companyID) => getPriceQuoteOnDate(era1, companyID, toDate),
      settleCents: (priceCount, shares, unit) =>
        settleWholeTransactionCents(priceCount, shares, unit),
      commissionCentsOn: (doorState, companyID, shares) => {
        const quote = getPriceQuoteOnDate(era1, companyID, toDate);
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
      placeKeyClientTrade: (doorState, clientId, id, side, shares) =>
        placeKeyClientTrade(era1, doorState, clientId, id, side, shares),
      executeFirmTrade: (doorState, id, side, shares) =>
        executeFirmTrade(era1, doorState, id, side, shares),
    };
    const build = (withInstruction: boolean) => {
      let state = foundFirm(era1);
      const candidate = staffingBoard(state, state.currentDate)[0]!;
      state = hireBroker(state, candidate.id).state;
      state = seatKeyClient(state, "babe-ruff", candidate.id).state;
      state = setBrokerFirmBookAssignment(state, candidate.id, true).state;
      state = withHoldings(state, [ALGO_NODE_ID]);
      const quote = getPriceQuoteOnDate(era1, company, toDate)!;
      const perShare = settleWholeTransactionCents(quote.count, 1, quote.unit);
      const soured: GameState = {
        ...state,
        cashCents: 100,
        currentDate: toDate,
        dateIndex: era1.dates.indexOf(toDate),
        holdings: {
          [company]: {
            shares: 100,
            totalCostBasisCents: perShare * 3 * 100,
          },
        },
      };
      if (withInstruction) {
        const set = setStandingInstruction(soured, company, "accumulate", 200);
        expect(set.ok).toBe(true);
        return { state: set.state, brokerId: candidate.id };
      }
      return { state: soured, brokerId: candidate.id };
    };

    // Without an instruction the broker sells the soured
    // name off the firm book.
    const plain = build(false);
    const plainStep = reconcileBrokerAutonomy(
      era1,
      plain.state,
      toDate,
      doors
    );
    expect(plainStep.holdings[company]).toBeUndefined();
    expect(
      plainStep.firmEntries.some((e) =>
        e.summary.includes("working the firm book")
      )
    ).toBe(true);
    expect(
      brokerActivityOf(
        plainStep.staffing.brokers.find((b) => b.id === plain.brokerId)!
      ).firmOrdersWorked
    ).toBeGreaterThan(0);

    // With the machine's charge standing on the name, the
    // broker leaves it alone entire: the holding stands as
    // it stood, and no firm entry is written.
    const charged = build(true);
    const chargedStep = reconcileBrokerAutonomy(
      era1,
      charged.state,
      toDate,
      doors
    );
    expect(chargedStep.holdings[company]?.shares).toBe(100);
    expect(
      chargedStep.firmEntries.some((e) =>
        e.summary.includes("working the firm book")
      )
    ).toBe(false);
    expect(
      brokerActivityOf(
        chargedStep.staffing.brokers.find((b) => b.id === charged.brokerId)!
      ).firmOrdersWorked
    ).toBe(0);
  });
});

describe("the save door — the family's fields seat on a pre-family save", () => {
  it("seats standingInstructions and lastInstructionWorkDate with their defaults, and moves nothing else", () => {
    const founded = foundFirm(era1);
    const stripped = {
      ...founded,
      standingInstructions: undefined,
      lastInstructionWorkDate: undefined,
    } as GameState;
    const seated = ensureFullGameBooks(era1, stripped);
    expect(seated.standingInstructions).toEqual([]);
    expect(seated.lastInstructionWorkDate).toBeNull();
    const {
      standingInstructions: _a,
      lastInstructionWorkDate: _b,
      ...seatedRest
    } = seated;
    const {
      standingInstructions: _c,
      lastInstructionWorkDate: _d,
      ...strippedRest
    } = stripped;
    expect(seatedRest).toEqual(strippedRest);

    // A save already carrying the fields passes untouched.
    const carried = ensureFullGameBooks(era1, founded);
    expect(carried.standingInstructions).toEqual([]);
    expect(carried.lastInstructionWorkDate).toBeNull();
  });
});
