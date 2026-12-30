import { describe, expect, it } from "vitest";
import {
  DEFAULT_BROKER_APPEARANCE,
  advanceOneWeek,
  computeCapitalTest,
  createNewGame,
  ensureFullGameBooks,
  getNetWorthCents,
  indexEraData,
} from "./marketEngine";
import { wireChargeCentsOn } from "./commissions";
import {
  buyEtfForClient,
  buyEtfForFirm,
  buyIndexOption,
  buyOptionCall,
  buyOptionPut,
  closeIndexOption,
  closeOptionPosition,
  createEmptyInstrumentsState,
  etfNameOn,
  etfPriceCents,
  etfRecord,
  etfRecordsStanding,
  exerciseIndexOption,
  exerciseOptionPosition,
  indexDeskStandingLine,
  indexFundHoldingValueCents,
  indexFundUnitValueCents,
  instrumentsOf,
  openWireAccount,
  optionsCallPremiumCentsPerShare,
  optionsCarriedOn,
  optionsExpiriesOn,
  optionsStrikeLadderCents,
  optionsWriterMarginCents,
  placeClientInIndexFund,
  redeemClientFromIndexFund,
  setOptionExerciseByExceptionOff,
  settleExpiredInstruments,
  wireBuyFractionalShares,
  wireBuyShares,
  wireSellFractionalShares,
  writeIndexOption,
  writeOptionCall,
} from "./instruments";
import type {
  CompanyRecord,
  GameState,
  LoadedEraData,
  MarketPack,
} from "./types";

/* ---------- Synthetic fixtures (the packs carry no record names
   but the two the desk's list names; the index series is a
   fixture set injected through the data, never ported) ---------- */

function saturdays(fromIso: string, toIso: string): string[] {
  const out: string[] = [];
  let t = Date.UTC(
    Number(fromIso.slice(0, 4)),
    Number(fromIso.slice(5, 7)) - 1,
    Number(fromIso.slice(8, 10))
  );
  const end = Date.UTC(
    Number(toIso.slice(0, 4)),
    Number(toIso.slice(5, 7)) - 1,
    Number(toIso.slice(8, 10))
  );
  while (t <= end) {
    out.push(new Date(t).toISOString().slice(0, 10));
    t += 7 * 86400000;
  }
  return out;
}

function dateObject(iso: string): { year: number; month: number; day: number } {
  return {
    year: Number(iso.slice(0, 4)),
    month: Number(iso.slice(5, 7)),
    day: Number(iso.slice(8, 10)),
  };
}

function company(id: string, name: string): CompanyRecord {
  return {
    id,
    name,
    eraAbbreviation: null,
    eraAbbreviationVerification: "fixture",
    modernSymbol: null,
    modernSymbolVerification: "fixture",
    industry: "Fixture Industry",
    listingDate: { year: 1970, month: 1, day: 3 },
    delisting: null,
    note: "fixture",
  };
}

function makePack(
  packID: string,
  companies: Array<{ record: CompanyRecord; priceCount: number }>,
  fromIso: string,
  toIso: string
): MarketPack {
  const dates = saturdays(fromIso, toIso);
  return {
    packID,
    packVersion: 1,
    priceUnit: "eighths",
    dataStatus: "fixture",
    companies: companies.map((c) => c.record),
    series: companies.map((c) => ({
      companyID: c.record.id,
      points: dates.map((d) => ({
        date: dateObject(d),
        closeEighths: c.priceCount,
        monthHighEighths: null,
        monthLowEighths: null,
        verification: "fixture",
      })),
    })),
    corporateActions: [],
    events: [],
  };
}

function makeData(pack: MarketPack): LoadedEraData {
  return indexEraData(
    pack,
    { packID: pack.packID, items: [] },
    { descriptions: [] }
  );
}

function stateAt(
  data: LoadedEraData,
  iso: string,
  cashCents: number
): GameState {
  const base = createNewGame(data, {
    firmName: "Fixture & Company",
    tier: "Standard",
    broker: DEFAULT_BROKER_APPEARANCE,
    assistantId: "mabel",
  });
  return {
    ...base,
    currentDate: iso,
    previousDate: iso,
    dateIndex: data.dates.indexOf(iso),
    cashCents,
  };
}

function withClientCash(state: GameState, cents: number): GameState {
  const keyClients = state.clientBook.keyClients.map((c, i) =>
    i === 0 ? { ...c, cashCents: cents } : c
  );
  return { ...state, clientBook: { ...state.clientBook, keyClients } };
}

function firstClientId(state: GameState): string {
  return state.clientBook.keyClients[0]!.id;
}

/* ---------- Pack A: the options years, 1973–1978 ---------- */

const packA = makePack(
  "pack-fixture-options",
  [
    { record: company("xerox-co", "Xerox"), priceCount: 240 }, // $30.00
    { record: company("apex-co", "Apex Widgets"), priceCount: 80 }, // $10.00
    {
      record: company(
        "ibm-co",
        "International Business Machines Corporation"
      ),
      priceCount: 2000, // $250.00
    },
  ],
  "1973-01-06",
  "1978-12-30"
);
const dataA = makeData(packA);

describe("Step 10 — the listed options desk (Decisions 121–135)", () => {
  it("stands closed before April 26, 1973, and opens on its morning", () => {
    const before = stateAt(dataA, "1973-04-21", 10_000_000);
    const refused = buyOptionCall(dataA, before, {
      companyID: "xerox-co",
      strikeCents: 2500,
      expiryYear: 1973,
      expiryMonth: 7,
      contracts: 1,
    });
    expect(refused.ok).toBe(false);
    expect(refused.message).toContain("April 26, 1973");

    const on = stateAt(dataA, "1973-04-28", 10_000_000);
    const expiry = optionsExpiriesOn("1973-04-28", "xerox-co")[0]!;
    const bought = buyOptionCall(dataA, on, {
      companyID: "xerox-co",
      strikeCents: 2500,
      expiryYear: expiry.year,
      expiryMonth: expiry.month,
      contracts: 1,
    });
    expect(bought.ok).toBe(true);
    expect(instrumentsOf(bought.state).options).toHaveLength(1);
  });

  it("carries contracts only on the record names, staged by their list mornings", () => {
    // Apex Widgets stands in the pack but on no record list.
    expect(optionsCarriedOn(dataA, "apex-co", "1973-05-05")).toBe(false);
    const refused = buyOptionCall(
      dataA,
      stateAt(dataA, "1973-05-05", 10_000_000),
      {
        companyID: "apex-co",
        strikeCents: 1000,
        expiryYear: 1973,
        expiryMonth: 7,
        contracts: 1,
      }
    );
    expect(refused.ok).toBe(false);
    expect(refused.message).toContain("No listed contracts stand");

    // The first sixteen stand from the opening; the second
    // sixteen only from November 14, 1973.
    expect(optionsCarriedOn(dataA, "xerox-co", "1973-04-28")).toBe(true);
    expect(optionsCarriedOn(dataA, "ibm-co", "1973-11-10")).toBe(false);
    expect(optionsCarriedOn(dataA, "ibm-co", "1973-11-17")).toBe(true);
  });

  it("pays the premium in full at the purchase, with the standing commission, and enforces the house limit", () => {
    const state = stateAt(dataA, "1973-05-05", 10_000_000);
    const expiry = optionsExpiriesOn("1973-05-05", "xerox-co")[0]!;
    const bought = buyOptionCall(dataA, state, {
      companyID: "xerox-co",
      strikeCents: 2500,
      expiryYear: expiry.year,
      expiryMonth: expiry.month,
      contracts: 2,
    });
    expect(bought.ok).toBe(true);
    const position = instrumentsOf(bought.state).options[0]!;
    expect(position.contracts).toBe(2);
    expect(position.premiumCents).toBeGreaterThan(0);
    // Cash fell by exactly the premium and a positive commission.
    const spent = 10_000_000 - bought.state.cashCents;
    expect(spent).toBeGreaterThan(position.premiumCents);
    expect(bought.state.cumulativeCommissionsPaidCents).toBe(
      spent - position.premiumCents
    );

    const tooMany = buyOptionCall(dataA, state, {
      companyID: "xerox-co",
      strikeCents: 2500,
      expiryYear: expiry.year,
      expiryMonth: expiry.month,
      contracts: 101,
    });
    expect(tooMany.ok).toBe(false);
    expect(tooMany.message).toContain("house limit");
  });

  it("reads the strike ladder in Commissioner Sommer's intervals, widening in 1978", () => {
    expect(
      optionsStrikeLadderCents({ spotDollars: 27, on: "1973-05-05" })
    ).toEqual([2500, 3000]);
    // A price standing exactly on a strike opens with that
    // strike standing between its two neighbors, on the
    // reference form entire.
    expect(
      optionsStrikeLadderCents({ spotDollars: 120, on: "1977-06-04" })
    ).toEqual([10000, 12000, 14000]);
    expect(
      optionsStrikeLadderCents({ spotDollars: 120, on: "1978-06-03" })
    ).toEqual([11000, 12000, 13000]);
  });

  it("prices the premium on the Black and Scholes form, never below intrinsic value", () => {
    const premium = optionsCallPremiumCentsPerShare({
      spotDollars: 30,
      strikeCents: 2500,
      on: "1973-05-05",
      expiryYear: 1973,
      expiryMonth: 7,
    });
    expect(premium).toBeGreaterThanOrEqual(500); // $5.00 intrinsic
    expect(premium).toBeLessThan(1500);
  });

  it("writes uncovered calls under the Era 4 house margin of 30 percent, and covered calls against the shares", () => {
    const state = stateAt(dataA, "1973-05-05", 10_000_000);
    const expiry = optionsExpiriesOn("1973-05-05", "xerox-co")[0]!;
    const written = writeOptionCall(dataA, state, {
      companyID: "xerox-co",
      strikeCents: 2500,
      expiryYear: expiry.year,
      expiryMonth: expiry.month,
      contracts: 1,
    });
    expect(written.ok).toBe(true);
    const position = instrumentsOf(written.state).options[0]!;
    expect(position.covered).toBe(false);
    // 30 percent of $30.00 a share on 100 shares.
    expect(position.marginHeldCents).toBe(90000);

    const holder: GameState = {
      ...state,
      holdings: {
        "xerox-co": { shares: 100, totalCostBasisCents: 300000 },
      },
    };
    const covered = writeOptionCall(dataA, holder, {
      companyID: "xerox-co",
      strikeCents: 2500,
      expiryYear: expiry.year,
      expiryMonth: expiry.month,
      contracts: 1,
    });
    expect(covered.ok).toBe(true);
    const coveredPosition = instrumentsOf(covered.state).options[0]!;
    expect(coveredPosition.covered).toBe(true);
    expect(coveredPosition.marginHeldCents).toBe(0);
  });

  it("reads the uniform Regulation T margin from January 1, 1977, with its cap and its $250 floor", () => {
    expect(
      optionsWriterMarginCents({
        spotCentsPerShare: 3000,
        strikeCents: 2500,
        isPut: false,
        on: "1977-01-01",
      })
    ).toBe(140000); // 30% of market + the in-the-money amount
    expect(
      optionsWriterMarginCents({
        spotCentsPerShare: 100,
        strikeCents: 100,
        isPut: false,
        on: "1977-01-01",
      })
    ).toBe(25000); // the floor
    expect(
      optionsWriterMarginCents({
        spotCentsPerShare: 3000,
        strikeCents: 2000,
        isPut: true,
        on: "1977-01-01",
      })
    ).toBe(25000); // the put's mirror terms run to the floor
    expect(
      optionsWriterMarginCents({
        spotCentsPerShare: 3000,
        strikeCents: 2500,
        isPut: false,
        on: "1976-12-31",
      })
    ).toBe(90000); // the house rule still stands the day before
  });

  it("refuses every put working at the put gate, naming no company, on both sides of June 3, 1977", () => {
    const before = buyOptionPut(
      dataA,
      stateAt(dataA, "1977-05-28", 10_000_000),
      {
        companyID: "xerox-co",
        strikeCents: 2500,
        expiryYear: 1977,
        expiryMonth: 10,
        contracts: 1,
      }
    );
    expect(before.ok).toBe(false);
    expect(before.message).toContain("June 3, 1977");

    const after = buyOptionPut(
      dataA,
      stateAt(dataA, "1977-06-04", 10_000_000),
      {
        companyID: "xerox-co",
        strikeCents: 2500,
        expiryYear: 1977,
        expiryMonth: 10,
        contracts: 1,
      }
    );
    expect(after.ok).toBe(false);
    expect(after.message).toContain("twenty-five");
    expect(after.message).not.toContain("Xerox");
  });

  it("closes a held contract at the morning's modeled premium, and exercises a call into the firm's book at the strike", () => {
    const state = stateAt(dataA, "1973-05-05", 10_000_000);
    const expiry = optionsExpiriesOn("1973-05-05", "xerox-co")[0]!;
    const bought = buyOptionCall(dataA, state, {
      companyID: "xerox-co",
      strikeCents: 2500,
      expiryYear: expiry.year,
      expiryMonth: expiry.month,
      contracts: 1,
    }).state;

    const closed = closeOptionPosition(dataA, bought, 0);
    expect(closed.ok).toBe(true);
    expect(instrumentsOf(closed.state).options).toHaveLength(0);

    const exercised = exerciseOptionPosition(dataA, bought, 0);
    expect(exercised.ok).toBe(true);
    expect(exercised.state.holdings["xerox-co"]?.shares).toBe(100);
    expect(
      exercised.state.holdings["xerox-co"]?.totalCostBasisCents
    ).toBe(250000);
    expect(instrumentsOf(exercised.state).options).toHaveLength(0);
  });

  it("lets an in-the-money Era 4 contract lapse unexercised at its expiry — no automatic exercise stands in that era", () => {
    const state = stateAt(dataA, "1973-05-05", 10_000_000);
    const expiry = optionsExpiriesOn("1973-05-05", "xerox-co")[0]!;
    const bought = buyOptionCall(dataA, state, {
      companyID: "xerox-co",
      strikeCents: 2500,
      expiryYear: expiry.year,
      expiryMonth: expiry.month,
      contracts: 1,
    }).state;
    const settled = settleExpiredInstruments(
      dataA,
      {
        cashCents: bought.cashCents,
        holdings: bought.holdings,
        instruments: instrumentsOf(bought),
      },
      "1973-07-28"
    );
    expect(settled.instruments.options).toHaveLength(0);
    expect(settled.cashCents).toBe(bought.cashCents);
    expect(settled.holdings["xerox-co"]).toBeUndefined();
    expect(settled.notices[0]?.text).toContain("lapsed unexercised");
  });

  it("exercises by exception from 1977, and honors the holder's contrary instruction", () => {
    const state = stateAt(dataA, "1977-06-04", 10_000_000);
    const expiry = optionsExpiriesOn("1977-06-04", "xerox-co")[0]!;
    const bought = buyOptionCall(dataA, state, {
      companyID: "xerox-co",
      strikeCents: 2500,
      expiryYear: expiry.year,
      expiryMonth: expiry.month,
      contracts: 1,
    });
    expect(bought.ok).toBe(true);
    const afterExpiry = "1977-10-29";
    const settled = settleExpiredInstruments(
      dataA,
      {
        cashCents: bought.state.cashCents,
        holdings: bought.state.holdings,
        instruments: instrumentsOf(bought.state),
      },
      afterExpiry
    );
    expect(settled.holdings["xerox-co"]?.shares).toBe(100);
    expect(settled.cashCents).toBe(bought.state.cashCents - 250000);
    expect(settled.notices[0]?.text).toContain("exercised by exception");

    const instructed = setOptionExerciseByExceptionOff(bought.state, 0, true);
    expect(instructed.ok).toBe(true);
    const lapsed = settleExpiredInstruments(
      dataA,
      {
        cashCents: instructed.state.cashCents,
        holdings: instructed.state.holdings,
        instruments: instrumentsOf(instructed.state),
      },
      afterExpiry
    );
    expect(lapsed.holdings["xerox-co"]).toBeUndefined();
    expect(lapsed.cashCents).toBe(instructed.state.cashCents);
    expect(lapsed.notices[0]?.text).toContain("contrary instruction");
  });

  it("settles expired contracts inside the weekly step itself", () => {
    const state = stateAt(dataA, "1973-05-05", 10_000_000);
    const expiry = optionsExpiriesOn("1973-05-05", "xerox-co")[0]!;
    const bought = buyOptionCall(dataA, state, {
      companyID: "xerox-co",
      strikeCents: 2500,
      expiryYear: expiry.year,
      expiryMonth: expiry.month,
      contracts: 1,
    }).state;
    const standing: GameState = {
      ...bought,
      currentDate: "1973-07-21",
      previousDate: "1973-07-14",
      dateIndex: dataA.dates.indexOf("1973-07-21"),
    };
    const stepped = advanceOneWeek(dataA, standing);
    expect(instrumentsOf(stepped.state).options).toHaveLength(0);
    expect(
      stepped.state.weekNotices.some((n) => n.text.includes("lapsed"))
    ).toBe(true);
  });
});

/* ---------- The index fund window (Decision 135, choice 7) ---------- */

describe("Step 10 — the First Index Investment Trust", () => {
  it("reads its unit value from the pack's own movement, less the documented expense", () => {
    // Prices stand constant in the fixture pack, so in the
    // fund's first days the unit stands at its opening 100
    // cents, the pro-rated expense not yet a whole cent.
    expect(indexFundUnitValueCents(dataA, "1976-09-04")).toBe(100);
    // Ten years on, the documented 0.20 percent a year has
    // taken its two cents: the unit reads 98 on a still pack.
    expect(indexFundUnitValueCents(dataA, "1986-09-06")).toBe(98);
    expect(indexFundUnitValueCents(dataA, "1976-08-28")).toBeNull();
  });

  it("places a client at the window in the first season: the load is the firm's, the units the client's, the firm's own book untouched", () => {
    const state = withClientCash(
      stateAt(dataA, "1976-09-04", 5_000_000),
      100_000
    );
    const clientId = firstClientId(state);
    const placed = placeClientInIndexFund(dataA, state, clientId, 10_000);
    expect(placed.ok).toBe(true);
    const account = placed.state.clientBook.keyClients[0]!;
    expect(account.cashCents).toBe(90_000);
    expect(account.indexFund?.unitsMilli).toBeGreaterThan(0);
    expect(account.indexFund?.costCents).toBe(10_000);
    // The 5 percent load crossed to the firm; nothing else did.
    expect(placed.state.cashCents).toBe(5_000_000 + 500);
    expect(placed.state.holdings).toEqual({});
    expect(instrumentsOf(placed.state).etfHoldings).toEqual({});
  });

  it("refuses placements before the fund stands and after the no-load turn", () => {
    const early = withClientCash(
      stateAt(dataA, "1976-08-28", 5_000_000),
      100_000
    );
    expect(
      placeClientInIndexFund(dataA, early, firstClientId(early), 10_000).ok
    ).toBe(false);
    const late = withClientCash(
      stateAt(dataA, "1977-02-05", 5_000_000),
      100_000
    );
    const refused = placeClientInIndexFund(
      dataA,
      late,
      firstClientId(late),
      10_000
    );
    expect(refused.ok).toBe(false);
    expect(refused.message).toContain("window stands closed");
  });

  it("redeems a standing in part at the mark, and the rest after: the money lands in the client's own account, and no firm money moves (Gregory's ruling, Dec 28, 2026)", () => {
    const state = withClientCash(
      stateAt(dataA, "1976-09-04", 5_000_000),
      100_000
    );
    const clientId = firstClientId(state);
    const placed = placeClientInIndexFund(dataA, state, clientId, 10_000);
    // 95.000 units at the morning's 100-cent unit value, on a
    // cost of the whole $100.00 placed.
    expect(placed.state.clientBook.keyClients[0]?.indexFund).toEqual({
      unitsMilli: 95_000,
      costCents: 10_000,
    });

    // In part, after the window has closed — the road stands
    // open past the no-load turn: $47.50 of the standing
    // $95.00, at the same morning's mark.
    const part = redeemClientFromIndexFund(
      dataA,
      { ...placed.state, currentDate: "1977-02-05" },
      clientId,
      4_750
    );
    expect(part.ok).toBe(true);
    const partAccount = part.state.clientBook.keyClients[0]!;
    expect(partAccount.cashCents).toBe(90_000 + 4_750);
    expect(partAccount.indexFund).toEqual({
      unitsMilli: 47_500,
      costCents: 5_000,
    });
    // No firm money moved: the firm's cash stands where the
    // placement's load left it, and its book is untouched.
    expect(part.state.cashCents).toBe(placed.state.cashCents);
    expect(part.state.holdings).toEqual({});

    // The rest, ten years on at the fixture's 98-cent unit:
    // the whole standing value retires every unit and every
    // cent of the remaining cost.
    const standingValue = indexFundHoldingValueCents(
      dataA,
      partAccount.indexFund!,
      "1986-09-06"
    );
    expect(standingValue).toBe(4_655);
    const rest = redeemClientFromIndexFund(
      dataA,
      { ...part.state, currentDate: "1986-09-06" },
      clientId,
      standingValue!
    );
    expect(rest.ok).toBe(true);
    const restAccount = rest.state.clientBook.keyClients[0]!;
    expect(restAccount.cashCents).toBe(94_750 + 4_655);
    expect(restAccount.indexFund).toEqual({
      unitsMilli: 0,
      costCents: 0,
    });
    expect(rest.state.cashCents).toBe(placed.state.cashCents);
  });

  it("refuses a redemption past the holding's standing value, and pays nothing where no fund value can be read", () => {
    const state = withClientCash(
      stateAt(dataA, "1976-09-04", 5_000_000),
      100_000
    );
    const clientId = firstClientId(state);
    const placed = placeClientInIndexFund(dataA, state, clientId, 10_000);
    const past = redeemClientFromIndexFund(
      dataA,
      placed.state,
      clientId,
      9_501
    );
    expect(past.ok).toBe(false);
    expect(past.state).toBe(placed.state);

    // The unpriced morning: a pack whose names carry no price
    // at the fund's first morning reads no unit value on any
    // morning, and a holding seated by hand redeems nothing
    // there — the road pays nothing it cannot price.
    const latePack = makePack(
      "pack-fixture-late",
      [{ record: company("late-co", "Late Listings"), priceCount: 800 }],
      "1980-01-05",
      "1990-12-29"
    );
    const lateData = makeData(latePack);
    expect(indexFundUnitValueCents(lateData, "1986-09-06")).toBeNull();
    const seated = withClientCash(
      stateAt(lateData, "1986-09-06", 5_000_000),
      100_000
    );
    const withHolding: GameState = {
      ...seated,
      clientBook: {
        ...seated.clientBook,
        keyClients: seated.clientBook.keyClients.map((c, i) =>
          i === 0
            ? {
                ...c,
                indexFund: { unitsMilli: 95_000, costCents: 10_000 },
              }
            : c
        ),
      },
    };
    const refused = redeemClientFromIndexFund(
      lateData,
      withHolding,
      firstClientId(withHolding),
      1_000
    );
    expect(refused.ok).toBe(false);
    expect(refused.message).toContain("No fund value can be read");
    expect(refused.state).toBe(withHolding);
  });
});

/* ---------- Pack B: the index years, with a fixture true series ---------- */

const packB = makePack(
  "pack-fixture-index",
  [{ record: company("xerox-co", "Xerox"), priceCount: 800 }],
  "1983-01-08",
  "2000-12-30"
);
const dataB = makeData(packB);

function fixtureIndexSeries(): NonNullable<LoadedEraData["indexSeries"]> {
  const weeks = saturdays("1983-01-08", "2000-12-30");
  const step = (start: string, base: number, weekly: number) =>
    weeks
      .filter((d) => d >= start)
      .map((d, i) => ({
        date: d,
        levelHundredths: base + i * weekly,
      }));
  return {
    "sp-500": step("1983-01-08", 14000, 10),
    "sp-100": step("1983-03-05", 15000, 10),
    "nasdaq-100": step("1997-01-04", 80000, 100),
    "dow-jones-industrial-average": step("1997-10-04", 780000, 500),
  };
}

const dataBWithSeries: LoadedEraData = {
  ...dataB,
  indexSeries: fixtureIndexSeries(),
};

describe("Step 10 — the index desk and the funds (Decisions 136/137, 144, 145)", () => {
  it("stands announced and unpriced in the Invented Century: no series stands in the packs, and no contract opens", () => {
    expect(dataB.indexSeries ?? null).toBeNull();
    expect(indexDeskStandingLine(dataB, "1983-03-12")).toContain(
      "announced in this century, and unpriced"
    );
    const state = stateAt(dataB, "1983-03-12", 10_000_000);
    const refused = buyIndexOption(dataB, state, {
      symbol: "OEX",
      isPut: false,
      strikeHundredths: 14500,
      expiryYear: 1983,
      expiryMonth: 6,
      contracts: 1,
    });
    expect(refused.ok).toBe(false);
    expect(refused.message).toContain("announced and unpriced");

    const spy = etfRecord("spy")!;
    expect(etfPriceCents(dataB, spy, "1993-01-30")).toBeNull();
    const fundRefused = buyEtfForFirm(
      dataB,
      stateAt(dataB, "1993-01-30", 10_000_000),
      "spy",
      10
    );
    expect(fundRefused.ok).toBe(false);
    expect(fundRefused.message).toContain("unpriced");
  });

  it("opens the OEX on March 11, 1983 and the SPX on July 1, 1983, where a series stands", () => {
    const early = stateAt(dataBWithSeries, "1983-03-05", 10_000_000);
    expect(
      buyIndexOption(dataBWithSeries, early, {
        symbol: "OEX",
        isPut: false,
        strikeHundredths: 14500,
        expiryYear: 1983,
        expiryMonth: 6,
        contracts: 1,
      }).ok
    ).toBe(false);

    const state = stateAt(dataBWithSeries, "1983-03-12", 10_000_000);
    const bought = buyIndexOption(dataBWithSeries, state, {
      symbol: "OEX",
      isPut: false,
      strikeHundredths: 14500,
      expiryYear: 1983,
      // May stands among the desk's three monthlies on this
      // morning (March, April, May); June does not — the
      // desk's expiry gate of the Dec 28, 2026 bug sweep reads
      // the desk's own list, where the loose gate before it
      // took any month named.
      expiryMonth: 5,
      contracts: 2,
    });
    expect(bought.ok).toBe(true);
    const position = instrumentsOf(bought.state).indexOptions[0]!;
    expect(position.contracts).toBe(2);
    expect(position.premiumCents).toBeGreaterThan(0);
    expect(bought.state.cashCents).toBeLessThan(10_000_000);

    // The SPX does not stand until July 1, 1983.
    const spxEarly = buyIndexOption(dataBWithSeries, state, {
      symbol: "SPX",
      isPut: false,
      strikeHundredths: 14000,
      expiryYear: 1983,
      expiryMonth: 9,
      contracts: 1,
    });
    expect(spxEarly.ok).toBe(false);
    const spxStanding = buyIndexOption(
      dataBWithSeries,
      stateAt(dataBWithSeries, "1983-07-02", 10_000_000),
      {
        symbol: "SPX",
        isPut: false,
        strikeHundredths: 14000,
        expiryYear: 1983,
        expiryMonth: 9,
        contracts: 1,
      }
    );
    expect(spxStanding.ok).toBe(true);
  });

  it("writes index contracts against cash escrow, and refuses an early exercise of the European SPX while the American OEX exercises", () => {
    const state = stateAt(dataBWithSeries, "1983-03-12", 10_000_000);
    const written = writeIndexOption(dataBWithSeries, state, {
      symbol: "OEX",
      isPut: false,
      strikeHundredths: 14500,
      expiryYear: 1983,
      expiryMonth: 5,
      contracts: 1,
    });
    expect(written.ok).toBe(true);
    const position = instrumentsOf(written.state).indexOptions[0]!;
    expect(position.escrowCents).toBeGreaterThan(0);

    const spxState = buyIndexOption(
      dataBWithSeries,
      stateAt(dataBWithSeries, "1983-07-02", 10_000_000),
      {
        symbol: "SPX",
        isPut: false,
        strikeHundredths: 14000,
        expiryYear: 1983,
        expiryMonth: 9,
        contracts: 1,
      }
    ).state;
    const spxExercise = exerciseIndexOption(dataBWithSeries, spxState, 0);
    expect(spxExercise.ok).toBe(false);
    expect(spxExercise.message).toContain("at its expiry alone");

    const oexState = buyIndexOption(
      dataBWithSeries,
      stateAt(dataBWithSeries, "1983-03-12", 10_000_000),
      {
        symbol: "OEX",
        isPut: false,
        strikeHundredths: 10000,
        expiryYear: 1983,
        expiryMonth: 5,
        contracts: 1,
      }
    ).state;
    const cashBefore = oexState.cashCents;
    const oexExercise = exerciseIndexOption(dataBWithSeries, oexState, 0);
    expect(oexExercise.ok).toBe(true);
    expect(oexExercise.state.cashCents).toBeGreaterThan(cashBefore);
    expect(instrumentsOf(oexExercise.state).indexOptions).toHaveLength(0);
  });

  it("settles a written index contract at its expiry against the escrow, and settles nothing in a week the series does not carry", () => {
    const state = stateAt(dataBWithSeries, "1983-03-12", 10_000_000);
    const written = writeIndexOption(dataBWithSeries, state, {
      symbol: "OEX",
      isPut: false,
      strikeHundredths: 14500,
      expiryYear: 1983,
      expiryMonth: 4,
      contracts: 1,
    }).state;
    const settled = settleExpiredInstruments(
      dataBWithSeries,
      {
        cashCents: written.cashCents,
        holdings: written.holdings,
        instruments: instrumentsOf(written),
      },
      "1983-04-23"
    );
    expect(settled.instruments.indexOptions).toHaveLength(0);
    // The escrow came back entire (the settlement at the April
    // level may have taken its part first).
    expect(settled.notices[0]?.text).toContain("escrow");

    // A series that stops before the expiry week settles nothing.
    const gapSeries: LoadedEraData = {
      ...dataB,
      indexSeries: {
        "sp-100": [{ date: "1983-03-12", levelHundredths: 15000 }],
      },
    };
    const gapState = stateAt(gapSeries, "1983-03-12", 10_000_000);
    const bought = buyIndexOption(gapSeries, gapState, {
      symbol: "OEX",
      isPut: false,
      strikeHundredths: 14500,
      expiryYear: 1983,
      expiryMonth: 5,
      contracts: 1,
    });
    expect(bought.ok).toBe(true);
    const gapSettled = settleExpiredInstruments(
      gapSeries,
      {
        cashCents: bought.state.cashCents,
        holdings: bought.state.holdings,
        instruments: instrumentsOf(bought.state),
      },
      "1983-06-25"
    );
    expect(gapSettled.instruments.indexOptions).toHaveLength(0);
    expect(gapSettled.cashCents).toBe(bought.state.cashCents);
    expect(gapSettled.notices[0]?.text).toContain("settled nothing");
  });

  it("prices the priced funds from their measures at their proportions, and trades them in both books", () => {
    const spy = etfRecord("spy")!;
    const price = etfPriceCents(dataBWithSeries, spy, "1993-01-30");
    expect(price).not.toBeNull();
    expect(price!).toBeGreaterThan(0);

    const qqq = etfRecord("qqq")!;
    // QQQ reads the Nasdaq-100 at the full proportion (1000).
    const qqqPrice = etfPriceCents(dataBWithSeries, qqq, "1999-03-13");
    expect(qqqPrice).not.toBeNull();
    expect(qqqPrice!).toBeGreaterThan(50_000);

    const state = stateAt(dataBWithSeries, "1993-01-30", 10_000_000);
    const bought = buyEtfForFirm(dataBWithSeries, state, "spy", 10);
    expect(bought.ok).toBe(true);
    expect(
      instrumentsOf(bought.state).etfHoldings["spy"]?.shares
    ).toBe(10);
    expect(bought.state.cashCents).toBe(
      10_000_000 -
        (price! * 10 + bought.state.cumulativeCommissionsPaidCents)
    );

    const clientState = withClientCash(
      stateAt(dataBWithSeries, "1993-01-30", 5_000_000),
      1_000_000
    );
    const clientBought = buyEtfForClient(
      dataBWithSeries,
      clientState,
      firstClientId(clientState),
      "spy",
      10
    );
    expect(clientBought.ok).toBe(true);
    const account = clientBought.state.clientBook.keyClients[0]!;
    expect(account.etfHoldings?.["spy"]?.shares).toBe(10);
    // Only the commission crossed the wall to the firm.
    expect(clientBought.state.cashCents).toBeGreaterThan(5_000_000);
    expect(clientBought.state.cashCents).toBe(
      5_000_000 + account.commissionEarnedForFirmCents
    );
    expect(account.cashCents).toBe(
      1_000_000 - (price! * 10 + account.commissionEarnedForFirmCents)
    );
  });

  it("stands the named and dated funds honestly unpriced where their measures are gaps, and renames WEBS on its morning", () => {
    const mdy = etfRecord("mdy")!;
    expect(etfPriceCents(dataBWithSeries, mdy, "1995-05-06")).toBeNull();
    const refused = buyEtfForFirm(
      dataBWithSeries,
      stateAt(dataBWithSeries, "1995-05-06", 10_000_000),
      "mdy",
      10
    );
    expect(refused.ok).toBe(false);
    expect(refused.message).toContain("unpriced");

    // The record list gates by morning: SPY stands from
    // January 29, 1993 and not the day before.
    expect(
      etfRecordsStanding("1993-01-28").some((r) => r.id === "spy")
    ).toBe(false);
    expect(
      etfRecordsStanding("1993-01-29").some((r) => r.id === "spy")
    ).toBe(true);
    // Era 9 brings no new dated records.
    expect(etfRecordsStanding("2020-06-06")).toHaveLength(
      etfRecordsStanding("2019-06-01").length
    );

    const webs = etfRecord("webs")!;
    expect(etfNameOn(webs, "2000-05-14")).toBe(
      "World Equity Benchmark Shares"
    );
    expect(etfNameOn(webs, "2000-05-15")).toBe("iShares MSCI Series");
  });
});

/* ---------- Pack C: the wire years, 1996–2026 ---------- */

const packC = makePack(
  "pack-fixture-wire",
  [{ record: company("xerox-co", "Xerox"), priceCount: 400 }], // $50.00
  "1996-01-06",
  "2026-12-19"
);
const dataC = makeData(packC);

function withConnection(state: GameState): GameState {
  // The wire's standing facts: a connection (Decision 189) and,
  // since Family 9 (Gregory's ruling, Dec 29, 2026), the firm's
  // own website — the channel stands behind the firm's presence
  // as well as its connection.
  return {
    ...state,
    techTree: {
      holdings: [
        { nodeId: "internet-connection", takenDate: "1996-01-06", seats: 1 },
        { nodeId: "firm-website", takenDate: "1996-01-06", seats: 1 },
      ],
    },
  };
}

describe("Step 10 — the wire (Decisions 146, 156, 168, 184, 189)", () => {
  it("keeps the Step 4 charge keyings standing ahead of the form", () => {
    expect(wireChargeCentsOn("1996-01-31")).toBeNull();
    expect(wireChargeCentsOn("1996-02-01")).toBe(1495);
    expect(wireChargeCentsOn("2004-01-01")).toBe(999);
    expect(wireChargeCentsOn("2017-03-03")).toBe(495);
    expect(wireChargeCentsOn("2019-10-07")).toBe(0);
  });

  it("refuses to open a wire account before a connection is taken (Decision 189), and opens it beside the advised account once one stands", () => {
    const state = withClientCash(
      stateAt(dataC, "1996-02-03", 5_000_000),
      500_000
    );
    const refused = openWireAccount(dataC, state, firstClientId(state));
    expect(refused.ok).toBe(false);
    expect(refused.message).toContain("no connection stands in the office");

    const opened = openWireAccount(
      dataC,
      withConnection(state),
      firstClientId(state)
    );
    expect(opened.ok).toBe(true);
    expect(opened.state.clientBook.keyClients[0]?.wireOpenedOn).toBe(
      "1996-02-03"
    );
  });

  it("fills the client's own orders at the flat charge, inside the client's account, with no standing movement", () => {
    let state = withClientCash(
      stateAt(dataC, "1996-02-03", 5_000_000),
      500_000
    );
    state = openWireAccount(dataC, withConnection(state), firstClientId(state)).state;
    const standingBefore = state.clientBook.keyClients[0]!.standing;
    const filled = wireBuyShares(
      dataC,
      state,
      firstClientId(state),
      "xerox-co",
      10
    );
    expect(filled.ok).toBe(true);
    const account = filled.state.clientBook.keyClients[0]!;
    // 10 shares at $50.00 plus the $14.95 flat charge, all
    // inside the client's own account.
    expect(account.cashCents).toBe(500_000 - 50_000 - 1495);
    expect(account.holdings["xerox-co"]?.shares).toBe(10);
    expect(account.standing).toBe(standingBefore);
    // The firm took the flat charge and nothing more.
    expect(filled.state.cashCents).toBe(5_000_000 + 1495);
  });

  it("charges the era's own flat charge as the keyings turn", () => {
    let state = withClientCash(
      stateAt(dataC, "2004-01-03", 5_000_000),
      500_000
    );
    state = {
      ...openWireAccount(dataC, withConnection(state), firstClientId(state))
        .state,
    };
    const filled = wireBuyShares(
      dataC,
      state,
      firstClientId(state),
      "xerox-co",
      10
    );
    expect(filled.state.cashCents).toBe(5_000_000 + 999);
  });

  it("closes the wire's running when the connection is let go", () => {
    let state = withClientCash(
      stateAt(dataC, "1996-02-03", 5_000_000),
      500_000
    );
    state = openWireAccount(dataC, withConnection(state), firstClientId(state)).state;
    const letGo: GameState = { ...state, techTree: { holdings: [] } };
    const refused = wireBuyShares(
      dataC,
      letGo,
      firstClientId(letGo),
      "xerox-co",
      10
    );
    expect(refused.ok).toBe(false);
    expect(refused.message).toContain("connection");
  });

  it("deals fractional shares at the wire only from January 29, 2020, settled half-up once per order, at the zero charge", () => {
    let early = withClientCash(
      stateAt(dataC, "2020-01-25", 5_000_000),
      500_000
    );
    early = openWireAccount(
      dataC,
      withConnection(early),
      firstClientId(early)
    ).state;
    const refused = wireBuyFractionalShares(
      dataC,
      early,
      firstClientId(early),
      "xerox-co",
      500
    );
    expect(refused.ok).toBe(false);
    expect(refused.message).toContain("January 2020");

    let state = withClientCash(
      stateAt(dataC, "2020-02-01", 5_000_000),
      500_000
    );
    state = openWireAccount(dataC, withConnection(state), firstClientId(state)).state;
    const bought = wireBuyFractionalShares(
      dataC,
      state,
      firstClientId(state),
      "xerox-co",
      500
    );
    expect(bought.ok).toBe(true);
    const account = bought.state.clientBook.keyClients[0]!;
    // Half a share at $50.00 is $25.00, and the charge stands at zero.
    expect(account.cashCents).toBe(500_000 - 2500);
    expect(account.wireFractionalMilliShares?.["xerox-co"]).toBe(500);
    expect(bought.state.cashCents).toBe(5_000_000);

    const sold = wireSellFractionalShares(
      dataC,
      bought.state,
      firstClientId(bought.state),
      "xerox-co",
      500
    );
    expect(sold.ok).toBe(true);
    expect(
      sold.state.clientBook.keyClients[0]?.wireFractionalMilliShares?.[
        "xerox-co"
      ]
    ).toBeUndefined();
    expect(sold.state.clientBook.keyClients[0]?.cashCents).toBe(500_000);
  });
});

/* ---------- The bug sweep of Dec 28, 2026: the desks' doors
   and the realized counter ---------- */

describe("Bug sweep (Dec 28, 2026) — the desks' doors and the realized counter", () => {
  it("enforces the house limit on writings as on purchases, across every record of the one position", () => {
    const state = stateAt(dataA, "1973-05-05", 100_000_000);
    const expiry = optionsExpiriesOn("1973-05-05", "xerox-co")[0]!;
    const args = {
      companyID: "xerox-co",
      strikeCents: 2500,
      expiryYear: expiry.year,
      expiryMonth: expiry.month,
    };
    const fiveHundred = writeOptionCall(dataA, state, {
      ...args,
      contracts: 500,
    });
    expect(fiveHundred.ok).toBe(false);
    expect(fiveHundred.message).toContain("house limit");

    const hundred = writeOptionCall(dataA, state, {
      ...args,
      contracts: 100,
    });
    expect(hundred.ok).toBe(true);
    const oneMore = writeOptionCall(dataA, hundred.state, {
      ...args,
      contracts: 1,
    });
    expect(oneMore.ok).toBe(false);
    expect(oneMore.message).toContain("house limit");

    const indexState = stateAt(dataBWithSeries, "1983-03-12", 2_000_000_000);
    const indexArgs = {
      symbol: "OEX",
      isPut: false,
      strikeHundredths: 14500,
      expiryYear: 1983,
      expiryMonth: 5,
    };
    const indexFiveHundred = writeIndexOption(dataBWithSeries, indexState, {
      ...indexArgs,
      contracts: 500,
    });
    expect(indexFiveHundred.ok).toBe(false);
    expect(indexFiveHundred.message).toContain("house limit");
    const indexHundred = writeIndexOption(dataBWithSeries, indexState, {
      ...indexArgs,
      contracts: 100,
    });
    expect(indexHundred.ok).toBe(true);
    const indexOneMore = writeIndexOption(
      dataBWithSeries,
      indexHundred.state,
      { ...indexArgs, contracts: 1 }
    );
    expect(indexOneMore.ok).toBe(false);
    expect(indexOneMore.message).toContain("house limit");
  });

  it("refuses index expiries the desk does not carry: past months, distant months, and LEAPS beyond five years", () => {
    const state = stateAt(dataBWithSeries, "1983-03-12", 10_000_000);
    const base = {
      symbol: "OEX",
      isPut: false,
      strikeHundredths: 14500,
      contracts: 1,
    };
    const past = buyIndexOption(dataBWithSeries, state, {
      ...base,
      expiryYear: 1983,
      expiryMonth: 2,
    });
    expect(past.ok).toBe(false);
    expect(past.message).toContain("does not stand on the index desk");
    const distant = buyIndexOption(dataBWithSeries, state, {
      ...base,
      expiryYear: 1999,
      expiryMonth: 1,
    });
    expect(distant.ok).toBe(false);
    expect(distant.message).toContain("does not stand on the index desk");
    const writtenDistant = writeIndexOption(dataBWithSeries, state, {
      ...base,
      expiryYear: 1999,
      expiryMonth: 1,
    });
    expect(writtenDistant.ok).toBe(false);

    // From 1993 the January LEAPS stand one to five years out:
    // January 1998 stands, January 1999 does not.
    const leapsState = stateAt(dataBWithSeries, "1993-06-05", 100_000_000);
    const leapsArgs = {
      symbol: "OEX",
      isPut: false,
      strikeHundredths: 20000,
      contracts: 1,
    };
    expect(
      buyIndexOption(dataBWithSeries, leapsState, {
        ...leapsArgs,
        expiryYear: 1998,
        expiryMonth: 1,
      }).ok
    ).toBe(true);
    expect(
      buyIndexOption(dataBWithSeries, leapsState, {
        ...leapsArgs,
        expiryYear: 1999,
        expiryMonth: 1,
      }).ok
    ).toBe(false);
  });

  it("refuses an equity expiry beyond the nine-month maximum life, though it stands on the name's cycle", () => {
    const state = stateAt(dataA, "1973-05-05", 10_000_000);
    // July 1974 stands on Xerox's cycle, fourteen months out.
    const refused = buyOptionCall(dataA, state, {
      companyID: "xerox-co",
      strikeCents: 2500,
      expiryYear: 1974,
      expiryMonth: 7,
      contracts: 1,
    });
    expect(refused.ok).toBe(false);
    expect(refused.message).toContain("nine-month maximum life");
  });

  it("refuses a strike off the desk's ladder at the engine door, on a purchase and a writing alike", () => {
    const state = stateAt(dataA, "1973-05-05", 10_000_000);
    const expiry = optionsExpiriesOn("1973-05-05", "xerox-co")[0]!;
    // Xerox stands at $30.00; its ladder reads [2500, 3000].
    const bought = buyOptionCall(dataA, state, {
      companyID: "xerox-co",
      strikeCents: 5137,
      expiryYear: expiry.year,
      expiryMonth: expiry.month,
      contracts: 1,
    });
    expect(bought.ok).toBe(false);
    expect(bought.message).toContain("ladder");
    const written = writeOptionCall(dataA, state, {
      companyID: "xerox-co",
      strikeCents: 5137,
      expiryYear: expiry.year,
      expiryMonth: expiry.month,
      contracts: 1,
    });
    expect(written.ok).toBe(false);
    expect(written.message).toContain("ladder");
  });

  it("books an index writing's premium once, at its ending: a same-morning round trip realizes the two commissions alone", () => {
    const state = stateAt(dataBWithSeries, "1983-03-12", 10_000_000);
    const written = writeIndexOption(dataBWithSeries, state, {
      symbol: "OEX",
      isPut: false,
      strikeHundredths: 14500,
      expiryYear: 1983,
      expiryMonth: 5,
      contracts: 1,
    });
    expect(written.ok).toBe(true);
    // At the writing, nothing of the premium stands realized:
    // the counter carries the opening commission alone.
    expect(written.state.cumulativeRealizedGainsCents).toBe(
      -written.state.cumulativeCommissionsPaidCents
    );
    const closed = closeIndexOption(dataBWithSeries, written.state, 0);
    expect(closed.ok).toBe(true);
    // The closing premium is the morning's own, so the round
    // trip's whole result is its two commissions — never the
    // premium counted a second time.
    expect(closed.state.cumulativeRealizedGainsCents).toBe(
      -closed.state.cumulativeCommissionsPaidCents
    );
  });

  it("books a written contract's kept premium and a held contract's lost premium at their expiries", () => {
    const state = stateAt(dataA, "1973-05-05", 10_000_000);
    const expiry = optionsExpiriesOn("1973-05-05", "xerox-co")[0]!;
    const settle = (s: GameState) =>
      settleExpiredInstruments(
        dataA,
        {
          cashCents: s.cashCents,
          holdings: s.holdings,
          instruments: instrumentsOf(s),
        },
        "1973-07-28"
      );

    const written = writeOptionCall(dataA, state, {
      companyID: "xerox-co",
      strikeCents: 3000,
      expiryYear: expiry.year,
      expiryMonth: expiry.month,
      contracts: 1,
    });
    expect(written.ok).toBe(true);
    const writtenPosition = instrumentsOf(written.state).options[0]!;
    const writtenSettled = settle(written.state);
    expect(writtenSettled.instruments.options).toHaveLength(0);
    expect(writtenSettled.realizedGainsDeltaCents).toBe(
      writtenPosition.premiumCents
    );

    const bought = buyOptionCall(dataA, state, {
      companyID: "xerox-co",
      strikeCents: 3000,
      expiryYear: expiry.year,
      expiryMonth: expiry.month,
      contracts: 1,
    });
    expect(bought.ok).toBe(true);
    const boughtPosition = instrumentsOf(bought.state).options[0]!;
    const boughtSettled = settle(bought.state);
    expect(boughtSettled.instruments.options).toHaveLength(0);
    expect(boughtSettled.realizedGainsDeltaCents).toBe(
      -boughtPosition.premiumCents
    );

    // The index desk keeps the same discipline at its endings.
    const indexState = stateAt(dataBWithSeries, "1983-03-12", 10_000_000);
    const indexSettle = (s: GameState) =>
      settleExpiredInstruments(
        dataBWithSeries,
        {
          cashCents: s.cashCents,
          holdings: s.holdings,
          instruments: instrumentsOf(s),
        },
        "1983-05-28"
      );
    const indexWritten = writeIndexOption(dataBWithSeries, indexState, {
      symbol: "OEX",
      isPut: false,
      strikeHundredths: 20000,
      expiryYear: 1983,
      expiryMonth: 5,
      contracts: 1,
    });
    expect(indexWritten.ok).toBe(true);
    const indexWrittenPosition =
      instrumentsOf(indexWritten.state).indexOptions[0]!;
    expect(indexSettle(indexWritten.state).realizedGainsDeltaCents).toBe(
      indexWrittenPosition.premiumCents
    );
    const indexBought = buyIndexOption(dataBWithSeries, indexState, {
      symbol: "OEX",
      isPut: false,
      strikeHundredths: 20000,
      expiryYear: 1983,
      expiryMonth: 5,
      contracts: 1,
    });
    expect(indexBought.ok).toBe(true);
    const indexBoughtPosition =
      instrumentsOf(indexBought.state).indexOptions[0]!;
    expect(indexSettle(indexBought.state).realizedGainsDeltaCents).toBe(
      -indexBoughtPosition.premiumCents
    );
  });

  it("carries a written equity contract through weekly steps to its expiry, booking the kept premium inside the step", () => {
    // A traversal over the era the desk exercises (Era 4's
    // fixture pack): the writing stands in the book while the
    // engine's own weekly step walks the calendar, and the
    // settlement lands inside a step — the road findings
    // 18–24's class travels, guarded standing.
    const state = stateAt(dataA, "1973-05-05", 10_000_000);
    const expiry = optionsExpiriesOn("1973-05-05", "xerox-co")[0]!;
    const written = writeOptionCall(dataA, state, {
      companyID: "xerox-co",
      strikeCents: 3000,
      expiryYear: expiry.year,
      expiryMonth: expiry.month,
      contracts: 1,
    });
    expect(written.ok).toBe(true);
    const premium = instrumentsOf(written.state).options[0]!.premiumCents;
    let walking = written.state;
    let settledRealizedDelta: number | null = null;
    for (let i = 0; i < 16 && settledRealizedDelta === null; i++) {
      const before = walking.cumulativeRealizedGainsCents;
      const stepped = advanceOneWeek(dataA, walking);
      walking = stepped.state;
      if (instrumentsOf(walking).options.length === 0) {
        settledRealizedDelta = walking.cumulativeRealizedGainsCents - before;
        expect(
          stepped.state.weekNotices.some((n) =>
            n.text.includes("expired out of the money")
          )
        ).toBe(true);
      }
    }
    expect(settledRealizedDelta).toBe(premium);
  });

  it("carries a written index contract through weekly steps to its expiry on a series-loaded road, booking the kept premium inside the step", () => {
    // The index desk stands unpriced on the trial packs by
    // design, so its traversal road is the series-loaded
    // fixture of this suite, walked by weekly steps over the
    // era it exercises.
    const state = stateAt(dataBWithSeries, "1983-03-12", 10_000_000);
    const written = writeIndexOption(dataBWithSeries, state, {
      symbol: "OEX",
      isPut: false,
      strikeHundredths: 20000,
      expiryYear: 1983,
      expiryMonth: 5,
      contracts: 1,
    });
    expect(written.ok).toBe(true);
    const premium = instrumentsOf(written.state).indexOptions[0]!.premiumCents;
    // At the writing the counter carries the commission alone.
    expect(written.state.cumulativeRealizedGainsCents).toBe(
      -written.state.cumulativeCommissionsPaidCents
    );
    let walking = written.state;
    let settledRealizedDelta: number | null = null;
    for (let i = 0; i < 16 && settledRealizedDelta === null; i++) {
      const before = walking.cumulativeRealizedGainsCents;
      const stepped = advanceOneWeek(dataBWithSeries, walking);
      walking = stepped.state;
      if (instrumentsOf(walking).indexOptions.length === 0) {
        settledRealizedDelta = walking.cumulativeRealizedGainsCents - before;
        expect(
          stepped.state.weekNotices.some((n) =>
            n.text.includes("expired out of the money")
          )
        ).toBe(true);
      }
    }
    expect(settledRealizedDelta).toBe(premium);
  });

  it("stands the firm's fund book in its net worth and its net capital at the week's price", () => {
    const spy = etfRecord("spy")!;
    // January's first Saturday: the morning the capital
    // computation itself stands, so both readers can be read.
    const state = stateAt(dataBWithSeries, "1994-01-01", 10_000_000);
    const price = etfPriceCents(dataBWithSeries, spy, "1994-01-01")!;
    const worthBefore = getNetWorthCents(dataBWithSeries, state);
    const capitalBefore = computeCapitalTest(dataBWithSeries, state);
    const bought = buyEtfForFirm(dataBWithSeries, state, "spy", 10);
    expect(bought.ok).toBe(true);
    const worthAfter = getNetWorthCents(dataBWithSeries, bought.state);
    const capitalAfter = computeCapitalTest(dataBWithSeries, bought.state);
    // The purchase moved cash into the fund; the firm's worth
    // and net capital fall by the commission alone, the fund
    // standing in both at its price.
    const commission =
      state.cashCents - bought.state.cashCents - price * 10;
    expect(commission).toBeGreaterThan(0);
    expect(worthBefore - worthAfter).toBe(commission);
    expect(
      (capitalBefore?.netCapitalCents ?? 0) -
        (capitalAfter?.netCapitalCents ?? 0)
    ).toBe(commission);
  });
});

/* ---------- The save door (no cent moved) ---------- */

describe("Step 10 — pre-Step-10 saves at the door", () => {
  it("seats the instruments book empty on a save written before it stood, with no cent moved", () => {
    const state = withClientCash(
      stateAt(dataA, "1976-09-04", 5_000_000),
      100_000
    );
    const placed = placeClientInIndexFund(
      dataA,
      state,
      firstClientId(state),
      10_000
    ).state;
    const legacy = { ...placed } as unknown as Record<string, unknown>;
    delete legacy.instruments;
    const clientBefore = JSON.stringify(placed.clientBook);
    const migrated = ensureFullGameBooks(
      dataA,
      legacy as unknown as GameState
    );
    expect(migrated.instruments).toEqual(createEmptyInstrumentsState());
    expect(migrated.cashCents).toBe(placed.cashCents);
    expect(migrated.holdings).toEqual(placed.holdings);
    expect(JSON.stringify(migrated.clientBook)).toBe(clientBefore);
    // The client's own instrument standings, written on the
    // accounts themselves, pass the door untouched.
    expect(migrated.clientBook.keyClients[0]?.indexFund?.unitsMilli).toBe(
      placed.clientBook.keyClients[0]?.indexFund?.unitsMilli
    );
  });
});
