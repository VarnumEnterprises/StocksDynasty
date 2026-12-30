import { readFileSync } from "node:fs";
import { resolve } from "node:path";
import { describe, expect, it } from "vitest";
import { formatMoney, formatQuotation } from "./formatting";
import {
  BANKRUPTCY_WAGE_PRIORITY_CAP_CENTS,
  DEFAULT_BROKER_APPEARANCE,
  FIXTURE_LEASE_CUT_OFF_RUN,
  RADIO_PRICE_CENTS,
  TICKER_BLACK_BOX_CONVERSION_DATE,
  TICKER_LEASE_BLACK_BOX_CENTS,
  TICKER_LEASE_GLASS_DOME_CENTS,
  TRANS_LUX_LEASE_CENTS,
  WEEKLY_BROKER_SALARY_CENTS,
  advanceByStepMode,
  advanceOneWeek,
  applyBeginAgain,
  applyCarryOn,
  bankruptcyFirmStandsEmpty,
  getBacklogRaisableCents,
  getVentureRaisableCents,
  createEmptyBankruptcyState,
  createEmptyFixtureState,
  getHoldingsSacrificeValueCents,
  computeFixedNyseCommission,
  createNewGame,
  decideNewIssue,
  decideVentureCircular,
  ensureFullGameBooks,
  executeFirmTrade,
  executeKeyClientPendingOrder,
  getCompanyDescriptionOnDate,
  getListedCompanies,
  getMarketMood,
  getPriceOnDate,
  getPublishedNews,
  getVisiblePriceHistory,
  indexEraData,
  leaseTransLux,
  placeKeyClientTrade,
  purchaseRadio,
  returnTransLuxLease,
  settleCashDividendCents,
  settleFixtureLeases,
  settleWholeTransactionCents,
  tickerLeaseRateCentsOn,
} from "./marketEngine";
import {
  applyConduct,
  getStandingWord,
  getTotalClientFundsCents,
  getVisibleClientBio,
} from "./clientBook";
import { createEmptyBackOfficeState } from "./backOffice";
import { takeTechNode } from "./techTree";
import {
  ALGO_NODE_ID,
  reconcileStandingInstructions,
  setStandingInstruction,
} from "./routingLine";
import {
  getCompanyOfferingStandingLine,
  getOfferingStandingOnDate,
  getVentureLedgerRowsInClosingOrder,
  getVentureLedgerTotals,
} from "./offeringsAndVentures";
import type {
  CompanyDescriptionsFile,
  EraClientRosterFile,
  GameState,
  LoadedEraData,
  MarketPack,
  NewsDeck,
  OfferingRecord,
} from "./types";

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

describe("Stocks Dynasty Era 1 Financial Engine", () => {
  const data = loadRealEra1Data();

  it("loads the unmodified Era 1 pack with 15 companies and 574 Saturdays (1926–1936)", () => {
    expect(data.pack.packID).toBe("pack-trial-era1");
    expect(data.pack.priceUnit).toBe("eighths");
    expect(data.pack.companies.length).toBe(15);
    expect(data.pack.series.length).toBe(15);
    expect(data.dates.length).toBe(574);
    expect(data.dates[0]).toBe("1926-01-02");
    expect(data.dates[data.dates.length - 1]).toBe("1936-12-26");
  });

  it("implements 02-DATA-FORMAT.md exact integer eighths-of-a-cent round-half-up settlement", () => {
    // Official examples from 02-DATA-FORMAT.md lines 145 and 293:
    expect(settleWholeTransactionCents(1, 1, "eighths")).toBe(13);
    expect(settleWholeTransactionCents(1, 3, "eighths")).toBe(38);
    expect(settleWholeTransactionCents(83, 10, "eighths")).toBe(10375);
    expect(settleWholeTransactionCents(1, 1, "sixteenths")).toBe(6);
    expect(settleWholeTransactionCents(1, 3, "sixteenths")).toBe(19);

    expect(settleCashDividendCents(300, 10)).toBe(375);
    expect(settleCashDividendCents(300, 3)).toBe(113);
    expect(settleCashDividendCents(300, 1)).toBe(38);

    // Formatting checks (all 7 Unicode eighth glyphs + signed money)
    expect(formatQuotation(339, "eighths")).toBe("42⅜");
    expect(formatQuotation(1, "eighths")).toBe("⅛");
    expect(formatQuotation(2, "eighths")).toBe("¼");
    expect(formatQuotation(4, "eighths")).toBe("½");
    expect(formatQuotation(5, "eighths")).toBe("⅝");
    expect(formatQuotation(6, "eighths")).toBe("¾");
    expect(formatQuotation(7, "eighths")).toBe("⅞");
    expect(formatMoney(1400000)).toBe("$14,000.00");
    expect(formatMoney(-50)).toBe("-$0.50");
    expect(formatMoney(-1000)).toBe("-$10.00");
  });

  it("enforces strict era truth on January 2, 1926 (no future listings, prices, news, or descriptions)", () => {
    const listedJan1926 = getListedCompanies(data, "1926-01-02");
    expect(listedJan1926.length).toBe(8);

    // Future companies must never appear or quote on 1926-01-02
    expect(getPriceOnDate(data, "skylark-airways", "1926-01-02")).toBeNull();
    expect(getPriceOnDate(data, "ironclad-steel", "1926-01-02")).toBeNull();
    expect(
      getCompanyDescriptionOnDate(data, "skylark-airways", "1926-01-02")
    ).toBeNull();
    expect(
      getVisiblePriceHistory(data, "dunmore-telephone", "1926-01-02").length
    ).toBe(1);

    // Only news dated <= 1926-01-02 is visible
    const newsJan1926 = getPublishedNews(data, "1926-01-02");
    expect(newsJan1926.length).toBe(1);
    expect(newsJan1926[0]?.isoDate).toBe("1926-01-02");
  });

  it("settles trades with exact 1924–1937 NYSE fixed commissions and updates average cost basis", () => {
    let state = createNewGame(data, {
      firmName: "Varnum & Company",
      tier: "Standard",
      broker: DEFAULT_BROKER_APPEARANCE,
      assistantId: "mabel",
    });

    const price = getPriceOnDate(data, "dunmore-telephone", "1926-01-02");
    expect(price).not.toBeNull();
    const expectedPrincipal = settleWholeTransactionCents(
      price ?? 0,
      10,
      "eighths"
    );
    const expectedComm = computeFixedNyseCommission(
      price ?? 0,
      10,
      "eighths"
    ).cents;

    const buy = executeFirmTrade(data, state, "dunmore-telephone", "buy", 10);
    expect(buy.ok).toBe(true);
    state = buy.state;
    expect(state.cashCents).toBe(1400000 - expectedPrincipal - expectedComm);
    expect(state.holdings["dunmore-telephone"]?.shares).toBe(10);
    expect(state.holdings["dunmore-telephone"]?.totalCostBasisCents).toBe(
      expectedPrincipal + expectedComm
    );

    // Future company trade must be rejected
    const futureBuy = executeFirmTrade(
      data,
      state,
      "skylark-airways",
      "buy",
      5
    );
    expect(futureBuy.ok).toBe(false);
  });

  it("traverses ALL 574 Saturdays (1926–1936), verifying dividends, 1927 Trans-Lux, 1929 Panic, 1932 Empire Grain bankruptcy delisting, and 1936 Dunmore 21:20 stock dividend", () => {
    let state = createNewGame(data, {
      firmName: "Varnum & Company",
      tier: "Classroom", // $25,000 starting capital
      broker: DEFAULT_BROKER_APPEARANCE,
      assistantId: "elias",
    });

    // Buy 10 shares of Empire Grain Milling (will go bankrupt 1932-08-01)
    // and 15 shares of Dunmore Telephone (21:20 stock dividend on 1936-12-12 -> 15 * 21 / 20 = 15 whole + 15/20 fractional cash in lieu!)
    const buyEmpire = executeFirmTrade(
      data,
      state,
      "empire-grain-milling",
      "buy",
      10
    );
    expect(buyEmpire.ok).toBe(true);
    state = buyEmpire.state;

    const buyDunmore = executeFirmTrade(
      data,
      state,
      "dunmore-telephone",
      "buy",
      15
    );
    expect(buyDunmore.ok).toBe(true);
    state = buyDunmore.state;

    let sawTransLuxLeased = false;
    let sawCrashEvent = false;
    let sawEmpireDelisted = false;
    let sawDunmoreStockDiv = false;

    for (let step = 0; step < 573; step++) {
      const result = advanceOneWeek(data, state);
      expect(result.weeksStepped).toBe(1);
      state = result.state;

      // Take the 1927 Trans-Lux lease as soon as unlocked: a lease
      // charges nothing on the day it is taken (Step 3 — Fixture
      // Economics), so the cash stands exactly where it stood.
      if (state.currentDate === "1927-01-08" && !sawTransLuxLeased) {
        const cashBefore = state.cashCents;
        const tRes = leaseTransLux(state);
        expect(tRes.ok).toBe(true);
        state = tRes.state;
        expect(state.cashCents).toBe(cashBefore);
        expect(state.transLuxOwned).toBe(true);
        expect(state.transLuxLeasedSince).toBe("1927-01-08");
        sawTransLuxLeased = true;
      }

      // Verify October 26, 1929 Panic event & mood
      if (state.currentDate === "1929-10-26") {
        expect(result.pausedByEvent).not.toBeNull();
        expect(getMarketMood(state.currentDate)).toBe("Exchange Panic");
        sawCrashEvent = true;
      }

      // Verify Empire Grain Milling bankruptcy delisting (1932-08-01 crossed on 1932-08-06)
      if (state.currentDate === "1932-08-06") {
        expect(state.holdings["empire-grain-milling"]).toBeUndefined();
        expect(
          getPriceOnDate(data, "empire-grain-milling", state.currentDate)
        ).toBeNull();
        sawEmpireDelisted = true;
      }

      // Verify Dunmore Telephone 21:20 stock dividend on 1936-12-12
      if (state.currentDate === "1936-12-12") {
        // 15 * 21 / 20 = 15 whole shares + 15/20 fractional share paid as cash in lieu
        expect(state.holdings["dunmore-telephone"]?.shares).toBe(15);
        const stockDivEntry = state.history.find(
          (h) =>
            h.date === "1936-12-12" &&
            h.category === "action" &&
            h.summary.includes("Stock dividend")
        );
        expect(stockDivEntry).toBeDefined();
        expect(stockDivEntry?.cashDeltaCents).toBeGreaterThan(0);
        sawDunmoreStockDiv = true;
      }
    }

    expect(state.currentDate).toBe("1936-12-26");
    expect(state.eraComplete).toBe(true);
    expect(state.cumulativeSalariesPaidCents).toBe(
      573 * WEEKLY_BROKER_SALARY_CENTS
    );
    expect(state.cumulativeDividendsCents).toBeGreaterThan(0);
    expect(sawTransLuxLeased).toBe(true);
    expect(sawCrashEvent).toBe(true);
    expect(sawEmpireDelisted).toBe(true);
    expect(sawDunmoreStockDiv).toBe(true);
  });

  it("matches weekly accounting identically when using Monthly fast step and pauses on October 26, 1929", () => {
    let weeklyState = createNewGame(data, {
      firmName: "Weekly House",
      tier: "Standard",
      broker: DEFAULT_BROKER_APPEARANCE,
      assistantId: "clara",
    });
    let monthlyState = createNewGame(data, {
      firmName: "Weekly House",
      tier: "Standard",
      broker: DEFAULT_BROKER_APPEARANCE,
      assistantId: "clara",
    });
    monthlyState = { ...monthlyState, stepMode: "monthly" };

    // Buy 20 shares of Dunmore Telephone on both
    weeklyState = executeFirmTrade(
      data,
      weeklyState,
      "dunmore-telephone",
      "buy",
      20
    ).state;
    monthlyState = executeFirmTrade(
      data,
      monthlyState,
      "dunmore-telephone",
      "buy",
      20
    ).state;

    // Step monthly until it pauses on the October 26, 1929 Panic event
    let pausedOnCrash = false;
    for (let i = 0; i < 60; i++) {
      const res = advanceByStepMode(data, monthlyState, "monthly");
      monthlyState = res.state;
      if (res.pausedByEvent && monthlyState.currentDate === "1929-10-26") {
        pausedOnCrash = true;
        break;
      }
    }
    expect(pausedOnCrash).toBe(true);
    expect(monthlyState.currentDate).toBe("1929-10-26");

    // Step weekly to the exact same dateIndex
    while (weeklyState.dateIndex < monthlyState.dateIndex) {
      weeklyState = advanceOneWeek(data, weeklyState).state;
    }

    expect(monthlyState.cashCents).toBe(weeklyState.cashCents);
    expect(monthlyState.cumulativeDividendsCents).toBe(
      weeklyState.cumulativeDividendsCents
    );
    expect(monthlyState.cumulativeSalariesPaidCents).toBe(
      weeklyState.cumulativeSalariesPaidCents
    );
  });

  it("implements the full Client Book (Muse era1-clients.json, Decision 94 conduct law, arrivals/exits, date-gated bios, and Decision 98 segregated wall)", () => {
    // 1. Opening counts per difficulty (Classroom 5, Standard 3, Hardcore 2)
    const classroom = createNewGame(data, {
      firmName: "Classroom House",
      tier: "Classroom",
      broker: DEFAULT_BROKER_APPEARANCE,
      assistantId: "mabel",
    });
    const standard = createNewGame(data, {
      firmName: "Standard House",
      tier: "Standard",
      broker: DEFAULT_BROKER_APPEARANCE,
      assistantId: "mabel",
    });
    const hardcore = createNewGame(data, {
      firmName: "Hardcore House",
      tier: "Hardcore",
      broker: DEFAULT_BROKER_APPEARANCE,
      assistantId: "mabel",
    });

    expect(data.clientRoster.clients.length).toBe(12);
    expect(classroom.clientBook.keyClients.length).toBe(5);
    expect(standard.clientBook.keyClients.length).toBe(3);
    expect(hardcore.clientBook.keyClients.length).toBe(2);
    expect(standard.clientBook.pooled.clientCount).toBe(20);
    expect(getTotalClientFundsCents(standard.clientBook)).toBe(
      600000 + 750000 + 600000
    );

    // 2. Date-gated biographies show zero hindsight on 1926-01-02
    const ruffRec = data.clientRoster.clients.find((c) => c.id === "babe-ruff")!;
    expect(getVisibleClientBio(ruffRec, "1926-01-02").length).toBe(1);
    expect(getVisibleClientBio(ruffRec, "1927-10-08").length).toBe(2);

    // 3. Decision 94 Conduct Law tempering (slow 0.5x, measured 1.0x, quick 1.5x, min 1 pt)
    expect(applyConduct(50, "execution", "slow")).toBe(53);
    expect(applyConduct(50, "execution", "measured")).toBe(56);
    expect(applyConduct(50, "execution", "quick")).toBe(59);
    expect(applyConduct(50, "neglect", "slow")).toBe(48);
    expect(applyConduct(98, "execution", "quick")).toBe(100);
    expect(getStandingWord(70)).toBe("High");
    expect(getStandingWord(50)).toBe("Steady");
    expect(getStandingWord(25)).toBe("Shaky");

    // 4. Decision 98 segregated wall: Mandate account rejects uninstructed trade; Discretionary account trades inside client cash
    const rejectedMandate = placeKeyClientTrade(
      data,
      standard,
      "clara-bowtie",
      "dunmore-telephone",
      "buy",
      10
    );
    expect(rejectedMandate.ok).toBe(false);

    const firmBefore = standard.cashCents;
    const ruffBefore = standard.clientBook.keyClients.find(
      (c) => c.id === "babe-ruff"
    )!.cashCents;
    const ruffBuy = placeKeyClientTrade(
      data,
      standard,
      "babe-ruff",
      "apex-lakes-railway",
      "buy",
      10
    );
    expect(ruffBuy.ok).toBe(true);
    const ruffAfter = ruffBuy.state.clientBook.keyClients.find(
      (c) => c.id === "babe-ruff"
    )!;
    // Firm received ONLY fixed NYSE commission; Babe Ruff paid principal + commission
    expect(ruffBuy.state.cashCents).toBeGreaterThan(firmBefore);
    expect(ruffBuy.state.cashCents - firmBefore).toBeLessThan(500);
    expect(ruffAfter.cashCents).toBeLessThan(ruffBefore);
    expect(ruffAfter.holdings["apex-lakes-railway"]?.shares).toBe(10);

    // 5. Step to 1926-01-09: Clara Bowtie's signed order arrives and executes behind the wall
    let state = advanceOneWeek(data, ruffBuy.state).state;
    expect(state.currentDate).toBe("1926-01-09");
    const claraPending = state.clientBook.keyClients.find(
      (c) => c.id === "clara-bowtie"
    )!.activeOrder;
    expect(claraPending?.status).toBe("pending");
    const claraExec = executeKeyClientPendingOrder(data, state, "clara-bowtie");
    expect(claraExec.ok).toBe(true);
    state = claraExec.state;
    expect(
      state.clientBook.keyClients.find((c) => c.id === "clara-bowtie")!
        .holdings["dunmore-telephone"]?.shares
    ).toBe(20);
  });

  it("implements The New Issues Desk (Mockup 50, Decisions 231–240): fixed ticket, offer range, client allotments, off-roster stages, withdrawn refund, and company-screen standing", () => {
    // The machinery is proven on fixture population supplied as
    // data: since Step 9 the desk's population is the packs' own
    // records and nothing else, and Era 1's pack carries none —
    // the real desk stands empty (proven in the Step 9 suite),
    // and the desk's acts are exercised here against records the
    // test itself carries, exactly as a pack would carry them.
    const fixtureOfferings: OfferingRecord[] = [
      {
        id: "off-klamath-timber-1926",
        name: "Klamath Timber and Land Company",
        tradeLine: "Timber Lands in the Pacific Northwest · Off-Roster Staged Participation",
        companyID: null,
        populationKind: "offRoster",
        completes: true,
        offeringPriceCents: 2000,
        allotment: { kind: "fixed", shares: 100 },
        roleLabel: "Selling Group Member",
        announcementLeadDays: 0,
        offeringDate: "1926-01-02",
        firstTradingDate: null,
        withdrawalDate: null,
        withdrawalNote: null,
        dateStanding: "exact",
        dateStandingNote: null,
        sourceNote: "Test fixture population, carried as data.",
        stages: [
          { id: "klamath-fees", date: "1926-02-06", kind: "fees", label: "Selling Group Fees at Closing", amountCents: 8000 },
          { id: "klamath-mark", date: "1926-08-07", kind: "mark", label: "Mid-Year Stumpage Valuation Mark", amountCents: 215000 },
          { id: "klamath-outcome", date: "1927-02-05", kind: "outcome", label: "Final Distribution Settled", amountCents: 232000 },
        ],
      },
      {
        id: "off-interstate-vending-1926",
        name: "Interstate Vending Machine Company",
        tradeLine: "Coin Vending Machines for Stations and Theatres",
        companyID: null,
        populationKind: "withdrawn",
        completes: false,
        offeringPriceCents: 1500,
        allotment: { kind: "fixed", shares: 100 },
        roleLabel: "Syndicate Participant",
        announcementLeadDays: 0,
        offeringDate: "1926-01-02",
        firstTradingDate: null,
        withdrawalDate: "1926-01-16",
        withdrawalNote:
          "The underwriting syndicate withdrew the issue before allotment. Every subscription dollar stands returned entire with no loss booked.",
        dateStanding: "exact",
        dateStandingNote: null,
        sourceNote: "Test fixture population, carried as data.",
      },
      {
        id: "ipo-ironclad-steel",
        name: "Ironclad Steel",
        tradeLine: "Steel · A New Company Coming to Market",
        companyID: "ironclad-steel",
        populationKind: "roster",
        completes: true,
        offeringPriceCents: 2500,
        allotment: { kind: "range", minShares: 20, maxShares: 120, stepShares: 10 },
        roleLabel: "Co-Underwriter",
        announcementLeadDays: 28,
        offeringDate: "1927-12-31",
        firstTradingDate: "1928-01-07",
        withdrawalDate: null,
        withdrawalNote: null,
        dateStanding: "exact",
        dateStandingNote: null,
        sourceNote: "Test fixture population, carried as data.",
      },
    ];
    const deskData: LoadedEraData = { ...data, offerings: fixtureOfferings };

    let state = createNewGame(deskData, {
      firmName: "Syndicate House",
      tier: "Classroom",
      broker: DEFAULT_BROKER_APPEARANCE,
      assistantId: "clara",
    });

    // 1. Opening morning: Klamath (off-roster) & Interstate Vending (withdrawn) are open
    const klamath = deskData.offerings.find(
      (o) => o.id === "off-klamath-timber-1926"
    )!;
    const vending = deskData.offerings.find(
      (o) => o.id === "off-interstate-vending-1926"
    )!;
    expect(
      getOfferingStandingOnDate(klamath, state.newIssuesBook, state.currentDate)
    ).toBe("open");
    expect(
      getOfferingStandingOnDate(vending, state.newIssuesBook, state.currentDate)
    ).toBe("open");

    // Off-roster rejects client book take; Firm book takes Klamath ($2,000)
    expect(
      decideNewIssue(deskData, state, klamath.id, "babe-ruff", true).ok
    ).toBe(false);
    const takeKlamath = decideNewIssue(deskData, state, klamath.id, "firm", true);
    expect(takeKlamath.ok).toBe(true);
    state = takeKlamath.state;

    // Both Firm Book and Babe Ruff take Interstate Vending ($1,500 each) -> will refund 100% on 1926-01-16
    const firmCashBeforeVend = state.cashCents;
    const ruffCashBeforeVend = state.clientBook.keyClients.find(
      (c) => c.id === "babe-ruff"
    )!.cashCents;
    state = decideNewIssue(deskData, state, vending.id, "firm", true).state;
    state = decideNewIssue(deskData, state, vending.id, "babe-ruff", true).state;
    expect(state.cashCents).toBe(firmCashBeforeVend - 150000);
    expect(
      state.clientBook.keyClients.find((c) => c.id === "babe-ruff")!.cashCents
    ).toBe(ruffCashBeforeVend - 150000);

    // Advance 2 Saturdays to 1926-01-16 -> Interstate Vending withdraws & refunds ENTIRE to both purses!
    state = advanceOneWeek(deskData, state).state;
    state = advanceOneWeek(deskData, state).state;
    expect(state.currentDate).toBe("1926-01-16");
    expect(
      getOfferingStandingOnDate(vending, state.newIssuesBook, state.currentDate)
    ).toBe("withdrawn");
    // Firm cash refunded $1,500 (minus 2 weeks of $10 salary)
    expect(state.cashCents).toBe(
      firmCashBeforeVend - 2 * WEEKLY_BROKER_SALARY_CENTS
    );
    // Babe Ruff refunded exact $1,500 with zero loss
    expect(
      state.clientBook.keyClients.find((c) => c.id === "babe-ruff")!.cashCents
    ).toBe(ruffCashBeforeVend);

    // 2. Ironclad Steel company-screen standing is null before its announcement morning (zero hindsight)
    expect(
      getCompanyOfferingStandingLine(deskData, state, "ironclad-steel")
    ).toBeNull();

    // Advance to 1927-12-31 (Ironclad Steel offering morning) and take Firm + Clara Bowtie allotments
    while (state.currentDate < "1927-12-31") {
      state = advanceOneWeek(deskData, state).state;
    }
    expect(state.currentDate).toBe("1927-12-31");
    expect(
      getCompanyOfferingStandingLine(deskData, state, "ironclad-steel")
    ).toContain("Open This Morning");

    const takeIronFirm = decideNewIssue(
      deskData,
      state,
      "ipo-ironclad-steel",
      "firm",
      true,
      60
    );
    expect(takeIronFirm.ok).toBe(true);
    state = takeIronFirm.state;

    const takeIronClara = decideNewIssue(
      deskData,
      state,
      "ipo-ironclad-steel",
      "clara-bowtie",
      true
    );
    expect(takeIronClara.ok).toBe(true);
    state = takeIronClara.state;

    // Step 1 week to 1928-01-07 (Ironclad Steel firstTradingDate) -> shares seat into both books!
    state = advanceOneWeek(deskData, state).state;
    expect(state.currentDate).toBe("1928-01-07");
    expect(state.holdings["ironclad-steel"]?.shares).toBe(60);
    expect(
      state.clientBook.keyClients.find((c) => c.id === "clara-bowtie")!
        .holdings["ironclad-steel"]?.shares
    ).toBe(20);
    expect(
      getCompanyOfferingStandingLine(deskData, state, "ironclad-steel")
    ).toContain("Come to Market");
  });

  it("implements The Venture Desk & Venture Ledger (Dec 24 empty opening, pledge-then-call, owing discipline, 1934 drought, and R-3 Era 2 carry)", () => {
    // The desk's population is the settled Era 1 register, read
    // from its data file (Step 9): the figures asserted here are
    // the register's own — the Railroad Equipment Trust's $5,000
    // ticket and $25 fees, the Republic of Peru's $7,500 ticket
    // and $150 fees, carried open at its December 1936 mark.
    // 1934 underwriting drought: zero circulars dated in 1934
    expect(
      data.ventureCatalog.filter((v) => v.offerDate.startsWith("1934-")).length
    ).toBe(0);

    let state = createNewGame(data, {
      firmName: "Venture House",
      tier: "Classroom",
      broker: DEFAULT_BROKER_APPEARANCE,
      assistantId: "elias",
    });

    // Dec 24 Venture Opening Fix: book opens completely empty at founding
    expect(state.ventureBook.holdings.length).toBe(0);
    expect(getVentureLedgerTotals(state.ventureBook).totalCommittedCents).toBe(
      0
    );

    // Step to the Equipment Trust's offer morning and accept:
    // the pledge moves $0 cash until the closing calls it.
    while (state.currentDate < "1926-03-09") {
      state = advanceOneWeek(data, state).state;
    }
    const cashBeforePledge = state.cashCents;
    const pledge = decideVentureCircular(
      data,
      state,
      "equipment-trust-1926",
      true
    );
    expect(pledge.ok).toBe(true);
    state = pledge.state;
    expect(state.cashCents).toBe(cashBeforePledge);
    // Family 6 (Gregory's ruling, Dec 29, 2026): the pledge
    // travels by post in 1926 — no teletypewriter stands — so it
    // stands in the book's pending pledges for the week, and the
    // holding seats unclosed on the confirmation Saturday, with
    // the pledge-then-call discipline entire from there.
    expect(state.ventureBook.holdings.length).toBe(0);
    expect(state.ventureBook.pendingPledges[0]?.ventureID).toBe(
      "equipment-trust-1926"
    );
    expect(state.ventureBook.pendingPledges[0]?.confirmationDate).toBe(
      "1926-03-20"
    );
    state = advanceOneWeek(data, state).state;
    expect(state.ventureBook.holdings[0]?.closed).toBe(false);
    expect(state.ventureBook.holdings[0]?.committedCents).toBe(500000);

    // Step past the closing on 1926-04-06 -> calls the $5,000
    // commitment AND pays the $25 fees at closing.
    while (state.currentDate < "1926-04-06") {
      state = advanceOneWeek(data, state).state;
    }
    const etHolding = state.ventureBook.holdings.find(
      (h) => h.ventureID === "equipment-trust-1926"
    )!;
    expect(etHolding.closed).toBe(true);
    expect(etHolding.paidCents).toBe(500000);
    expect(etHolding.owingCents).toBe(0);
    expect(etHolding.feesCollectedCents).toBe(2500);

    // Step to the Republic of Peru's offer morning and accept
    // (Ruling R-3 carries it open into Era 2 at its Dec 1936 mark)
    while (state.currentDate < "1927-09-12") {
      state = advanceOneWeek(data, state).state;
    }
    state = decideVentureCircular(data, state, "republic-of-peru", true).state;

    // Step to Era 1 close (1936-12-26)
    while (!state.eraComplete) {
      state = advanceOneWeek(data, state).state;
    }
    expect(state.currentDate).toBe("1936-12-26");
    const etFinal = state.ventureBook.holdings.find(
      (h) => h.ventureID === "equipment-trust-1926"
    )!;
    const peruFinal = state.ventureBook.holdings.find(
      (h) => h.ventureID === "republic-of-peru"
    )!;
    expect(etFinal.settled).toBe(true);
    expect(etFinal.settledOutcomeCents).toBe(500000);
    expect(peruFinal.settled).toBe(false);
    expect(peruFinal.standingValueCents).toBe(34000);
    // The carried-forward flag stands, by the reconcile's own
    // rule, when a carried record's stages have run out while
    // the holding stands open. The settled register's Peru
    // record runs thirteen stages to 2020, so at Era 1's close
    // its stages have not run out and the flag stands unset:
    // the R-3 carry is that the stages keep landing in the eras
    // ahead inside the one book, proven on the chained century
    // in the Step 9 suite.
    expect(peruFinal.carriedForward).toBe(false);

    // Venture Ledger returns rows ordered by closingDate and derives Settled in Cash accurately
    const ledgerRows = getVentureLedgerRowsInClosingOrder(
      data.ventureCatalog,
      state.ventureBook
    );
    expect(ledgerRows.length).toBe(2);
    expect(ledgerRows[0]?.record.id).toBe("equipment-trust-1926");
    expect(ledgerRows[1]?.record.id).toBe("republic-of-peru");
    const totals = getVentureLedgerTotals(state.ventureBook);
    // Settled in Cash = Equipment Trust ($25 fees + $5,000 outcome) + Peru ($150 fees only; marks pay $0)
    expect(totals.totalSettledInCashCents).toBe(2500 + 500000 + 15000);
  });
});

describe("Stocks Dynasty Bankruptcy Road (Decisions 8, 98–106, 253–255)", () => {
  const data = loadRealEra1Data();

  function foundFirm(tier: GameState["tier"]): GameState {
    return createNewGame(data, {
      firmName: "Road Test & Co.",
      tier,
      broker: DEFAULT_BROKER_APPEARANCE,
      assistantId: "mabel",
    });
  }

  /** The clients' money, and nothing else: cash and holdings per key client, and the pooled book's funds. Standing is not money and is read separately. */
  function purseSnapshot(book: GameState["clientBook"]) {
    return {
      clients: book.keyClients.map((kc) => ({
        id: kc.id,
        cashCents: kc.cashCents,
        holdings: kc.holdings,
        closedDate: kc.closedDate,
      })),
      pooledFundsCents: book.pooled.combinedFundsCents,
    };
  }

  it("runs the grace before the judgment at every tier: the first unpayable settlement opens the watch, the second judges, and an empty firm is closed (Decisions 102, 105, 255)", () => {
    for (const tier of ["Classroom", "Standard", "Hardcore"] as const) {
      let s: GameState = { ...foundFirm(tier), cashCents: 500 };
      const pursesBefore = purseSnapshot(s.clientBook);

      // First unpayable settlement: $5.00 of the $10.00 salary is paid,
      // $5.00 stands owing beyond everything the firm can raise — the
      // watch opens, and no judgment falls.
      s = advanceOneWeek(data, s).state;
      expect(s.bankruptcy.payrollOwedCents).toBe(500);
      expect(s.bankruptcy.owingWatchSince).not.toBeNull();
      expect(s.bankruptcy.pendingJudgment).toBeNull();
      expect(s.bankruptcy.closed).toBe(false);

      // Second unpayable settlement: the judgment lands, at every tier
      // alike — Hardcore no longer closes on the first failure.
      s = advanceOneWeek(data, s).state;
      const judgment = s.bankruptcy.pendingJudgment;
      expect(judgment).not.toBeNull();
      expect(judgment?.salaryOwedCents).toBe(1500);
      expect(judgment?.cashCents).toBe(0);
      expect(judgment?.holdingsValueCents).toBe(0);
      // The terminus (Decision 255): nothing left to settle with.
      expect(judgment?.closesFirm).toBe(true);
      expect(s.bankruptcy.closed).toBe(true);
      expect(s.bankruptcy.judgmentsTaken).toBe(1);

      // The wall (Decision 98): no client's money moved at any step.
      expect(purseSnapshot(s.clientBook)).toEqual(pursesBefore);

      // No step is taken while the judgment stands.
      const frozen = advanceOneWeek(data, s);
      expect(frozen.weeksStepped).toBe(0);
      expect(frozen.state.currentDate).toBe(s.currentDate);

      // Carry On is refused on a closing judgment (Decision 255).
      const refused = applyCarryOn(data, s);
      expect(refused.ok).toBe(false);
      expect(refused.state).toBe(s);

      // Begin Again (Decision 8, road (b)): a new book opens at the
      // era's checkpoint, under the name that carries over.
      const fresh = applyBeginAgain(data, s);
      expect(fresh).not.toBeNull();
      expect(fresh?.currentDate).toBe("1926-01-02");
      expect(fresh?.cashCents).toBe(fresh?.startingCashCents);
      expect(fresh?.firmName).toBe("Road Test & Co.");
      expect(fresh?.tier).toBe(tier);
      expect(fresh?.bankruptcy.judgmentsTaken).toBe(0);
      expect(fresh?.bankruptcy.pendingJudgment).toBeNull();
    }
  });

  it("states the venture book in the judgment's raisable figure, the same figure Carry On settles by (bug sweep, Dec 28, 2026)", () => {
    // A firm with no cash and no share holdings, whose only asset is
    // a closed, unsettled venture holding marked at $1,000. The
    // closing test counts the mark (the firm does not close), Carry
    // On realizes it in full — and the judgment's own text must
    // state it, or the choice of roads is made on a figure of $0.00.
    const base = foundFirm("Standard");
    let s: GameState = {
      ...base,
      cashCents: 0,
      ventureBook: {
        ...base.ventureBook,
        holdings: [
          {
            ventureID: "probe-venture",
            pledgedDate: "1926-01-02",
            closed: true,
            committedCents: 100000,
            paidCents: 100000,
            owingCents: 0,
            landedStageIds: [],
            feesCollectedCents: 0,
            settledOutcomeCents: 0,
            standingValueCents: 100000,
            settled: false,
            carriedForward: false,
          },
        ],
      },
    };
    expect(getVentureRaisableCents(s)).toBe(100000);

    // First unpayable settlement opens the watch; the second judges.
    s = advanceOneWeek(data, s).state;
    expect(s.bankruptcy.pendingJudgment).toBeNull();
    s = advanceOneWeek(data, s).state;
    const judgment = s.bankruptcy.pendingJudgment;
    expect(judgment).not.toBeNull();
    expect(judgment?.closesFirm).toBe(false);

    const notice = s.weekNotices.find((n) =>
      n.text.includes("everything the firm can raise")
    );
    expect(notice).toBeDefined();
    expect(notice?.text).toContain(
      "everything the firm can raise comes to $1,000.00"
    );

    // Carry On settles by the stated figure: the $1,000 mark is
    // raised entire, the wage priority is paid first from it, and
    // what stands in the reduced firm's hand is the stated figure
    // less exactly that priority — the two readings agree to the
    // cent, as they did not when the text read $0.00.
    const carried = applyCarryOn(data, s);
    expect(carried.ok).toBe(true);
    const priorityPaidCents =
      100000 - carried.state.cashCents;
    expect(priorityPaidCents).toBe(
      (judgment?.salaryOwedCents ?? 0) + (judgment?.shareOwedCents ?? 0)
    );
    expect(carried.state.cashCents).toBeGreaterThan(0);
  });

  it("counts the backlog in the judgment's stated figure and lands it at Carry On (Bug Sweep 2, Ruling 1)", () => {
    // A firm seated in the crash Saturdays of 1929 — strained
    // weeks, no capacity held, so a backlog standing over
    // stands over still at the judgment — owing five weeks of
    // its head broker's salary it cannot pay. Two arms on the
    // one state: with the backlog, and without it. The
    // judgment's stated figure in the backlog arm must carry
    // the standing settlements entire, the judgment must not
    // close a firm the road can settle, and Carry On must
    // land the backlog in the reduced firm's hand.
    const seat = (withBacklog: boolean): GameState => {
      const founded = foundFirm("Standard");
      const dated = ensureFullGameBooks(data, {
        ...founded,
        currentDate: "1929-10-19",
        cashCents: 0,
        staffing: {
          ...founded.staffing,
          brokers: founded.staffing.brokers.map((b) =>
            b.isHeadBroker ? { ...b, salaryOwedCents: 5000 } : b
          ),
        },
        backOffice: {
          ...createEmptyBackOfficeState(),
          pendingSettlementCents: withBacklog ? 100000 : 0,
          pendingSettlementSince: withBacklog ? "1929-10-19" : null,
          backlogWeeks: withBacklog ? 1 : 0,
        },
      });
      let s = advanceOneWeek(data, dated).state;
      s = advanceOneWeek(data, s).state;
      return s;
    };

    const armed = seat(true);
    const judgment = armed.bankruptcy.pendingJudgment;
    expect(judgment).not.toBeNull();
    // The backlog stands through the strained weeks entire:
    // the settlements the judgment's figure must count are
    // still standing over when it lands.
    expect(getBacklogRaisableCents(armed)).toBe(100000);
    const notice = armed.weekNotices.find((n) =>
      n.text.includes("everything the firm can raise")
    );
    expect(notice).toBeDefined();
    expect(notice?.text).toContain(
      `everything the firm can raise comes to ${formatMoney(
        (judgment?.cashCents ?? 0) +
          (judgment?.holdingsValueCents ?? 0) +
          100000
      )}`
    );

    // The twin without the backlog states exactly the
    // backlog less.
    const twin = seat(false);
    const twinJudgment = twin.bankruptcy.pendingJudgment;
    expect(twinJudgment).not.toBeNull();
    const twinNotice = twin.weekNotices.find((n) =>
      n.text.includes("everything the firm can raise")
    );
    expect(twinNotice?.text).toContain(
      `everything the firm can raise comes to ${formatMoney(
        (twinJudgment?.cashCents ?? 0) +
          (twinJudgment?.holdingsValueCents ?? 0)
      )}`
    );

    // Carry On settles by the stated figure: the backlog
    // lands entire, the wage priority is paid first from
    // what the road raised, and the reduced firm opens
    // holding the stated figure less exactly that priority.
    const carried = applyCarryOn(data, armed);
    expect(carried.ok).toBe(true);
    const priorityPaidCents =
      (judgment?.cashCents ?? 0) + 100000 - carried.state.cashCents;
    expect(priorityPaidCents).toBe(
      (judgment?.salaryOwedCents ?? 0) + (judgment?.shareOwedCents ?? 0)
    );
    expect(carried.state.backOffice?.pendingSettlementCents).toBe(0);
    expect(carried.state.backOffice?.pendingSettlementSince).toBeNull();
    expect(carried.state.history[0]?.summary).toContain(
      "back office backlog"
    );
    expect(carried.state.history[0]?.summary).toContain("$1,000.00");
  });

  it("reads a firm with a standing backlog as not empty, and one without as empty (Bug Sweep 2, Ruling 1)", () => {
    // The closing test (Decision 255) reads what the Carry
    // On settlement could raise: a firm whose only asset is
    // its struck settlements standing over in the backlog
    // holds something the road lands, and no closing
    // judgment stands against it.
    const base = foundFirm("Standard");
    const empty: GameState = { ...base, cashCents: 0 };
    expect(
      bankruptcyFirmStandsEmpty(data, empty, empty.currentDate)
    ).toBe(true);
    const armed: GameState = {
      ...empty,
      backOffice: {
        ...createEmptyBackOfficeState(),
        pendingSettlementCents: 1,
      },
    };
    expect(
      bankruptcyFirmStandsEmpty(data, armed, armed.currentDate)
    ).toBe(false);
  });

  it("lands the backlog's counters at Carry On and opens the book with nothing standing over (Bug Sweep 2, Ruling 1)", () => {
    const base = foundFirm("Standard");
    const s: GameState = {
      ...base,
      cashCents: 10000,
      backOffice: {
        ...createEmptyBackOfficeState(),
        pendingSettlementCents: 50000,
        pendingDividendsCents: 3000,
        pendingRealizedCents: 2000,
        pendingSettlementSince: "1926-01-02",
        backlogWeeks: 2,
      },
      bankruptcy: {
        ...createEmptyBankruptcyState(),
        pendingJudgment: {
          judgedOn: base.currentDate,
          cashCents: 10000,
          holdingsValueCents: 0,
          salaryOwedCents: 0,
          leaseOwedCents: 0,
          shareOwedCents: 0,
          capitalTest: false,
          closesFirm: false,
        },
        judgmentsTaken: 1,
      },
    };
    const res = applyCarryOn(data, s);
    expect(res.ok).toBe(true);
    expect(res.state.cashCents).toBe(60000);
    expect(res.state.backOffice?.pendingSettlementCents).toBe(0);
    expect(res.state.backOffice?.pendingDividendsCents).toBe(0);
    expect(res.state.backOffice?.pendingRealizedCents).toBe(0);
    expect(res.state.backOffice?.pendingSettlementSince).toBeNull();
    expect(res.state.backOffice?.backlogWeeks).toBe(2);
    expect(res.state.cumulativeDividendsCents).toBe(
      base.cumulativeDividendsCents + 3000
    );
    expect(res.state.cumulativeRealizedGainsCents).toBe(
      (base.cumulativeRealizedGainsCents ?? 0) + 2000
    );
    expect(res.state.history[0]?.cashDeltaCents).toBe(50000);
    expect(res.state.history[0]?.summary).toContain("$500.00");
    // The twin with an empty backlog opens $500.00 poorer and
    // its record names no landing.
    const twin: GameState = {
      ...s,
      backOffice: createEmptyBackOfficeState(),
    };
    const twinRes = applyCarryOn(data, twin);
    expect(twinRes.state.cashCents).toBe(10000);
    expect(twinRes.state.history[0]?.summary).not.toContain(
      "back office backlog"
    );
  });

  it("strikes the standing instructions at Carry On, and they do not wake when the machine is taken again (Bug Sweep 2, Ruling 2)", () => {
    const base = foundFirm("Standard");
    const s: GameState = {
      ...base,
      cashCents: 100000,
      standingInstructions: [
        {
          id: "standing-apex-lakes-railway",
          companyID: "apex-lakes-railway",
          kind: "accumulate",
          targetShares: 500,
          setDate: base.currentDate,
        },
      ],
      bankruptcy: {
        ...createEmptyBankruptcyState(),
        pendingJudgment: {
          judgedOn: base.currentDate,
          cashCents: 100000,
          holdingsValueCents: 0,
          salaryOwedCents: 0,
          leaseOwedCents: 0,
          shareOwedCents: 0,
          capitalTest: false,
          closesFirm: false,
        },
        judgmentsTaken: 1,
      },
    };
    const res = applyCarryOn(data, s);
    expect(res.ok).toBe(true);
    expect(res.state.standingInstructions).toEqual([]);
    expect(res.state.history[0]?.summary).toContain(
      "standing instruction was struck"
    );

    // The reduced firm takes the machine again: the old
    // book's charge does not wake — no work, no notice, no
    // cent moved.
    const retook: GameState = {
      ...res.state,
      techTree: {
        holdings: [
          {
            nodeId: ALGO_NODE_ID,
            takenDate: res.state.currentDate,
            seats: 1,
          },
        ],
      },
    };
    const doors = {
      labelOf: (id: string) => id,
      executeFirmTrade: (
        doorState: GameState,
        id: string,
        side: "buy" | "sell",
        shares: number
      ) => executeFirmTrade(data, doorState, id, side, shares),
    };
    const quiet = reconcileStandingInstructions(
      retook,
      "1926-01-09",
      doors
    );
    expect(quiet.notices).toEqual([]);
    expect(quiet.instructions).toEqual([]);
    expect(quiet.cashCents).toBe(retook.cashCents);
    expect(quiet.holdings).toEqual(retook.holdings);

    // A fresh instruction of the new firm's own stands and
    // works normally.
    const fresh = setStandingInstruction(
      retook,
      "apex-lakes-railway",
      "accumulate",
      100
    );
    expect(fresh.ok).toBe(true);
    const worked = reconcileStandingInstructions(
      fresh.state,
      "1926-01-16",
      doors
    );
    expect(worked.notices.length).toBeGreaterThan(0);
    expect(
      worked.holdings["apex-lakes-railway"]?.shares ?? 0
    ).toBeGreaterThan(0);
  });

  it("carries a player act's notice into the next Morning Paper, and clears the carry as it lands (Bug Sweep 2, Ruling 7)", () => {
    const base = foundFirm("Standard");
    const took = takeTechNode(base, "dow-jones-broad-tape", 10_000_000);
    expect(took.ok).toBe(true);
    const actNotice = took.state.weekNotices[0];
    expect(actNotice).toBeDefined();
    expect(took.state.carriedActNotices).toEqual([actNotice]);

    // The advance replaces the week's store entire — and
    // the carried notice stands at the head of the new
    // week's store, dated with its act's morning, where the
    // Morning Paper prints it. The carry clears as it lands.
    const stepped = advanceOneWeek(data, took.state).state;
    expect(stepped.carriedActNotices).toEqual([]);
    expect(stepped.weekNotices[0]).toEqual(actNotice);
    expect(stepped.weekNotices[0]?.date).toBe(base.currentDate);

    // A second advance with no act between carries nothing
    // forward: the line printed once, in the one paper.
    const again = advanceOneWeek(data, stepped).state;
    expect(
      again.weekNotices.some((n) => n.text === actNotice?.text)
    ).toBe(false);
  });

  it("stands two acts' notices in the paper in the order the acts left them — the latest first (Bug Sweep 2, Ruling 7)", () => {
    const base = foundFirm("Standard");
    const first = takeTechNode(base, "dow-jones-broad-tape", 10_000_000);
    expect(first.ok).toBe(true);
    const second = takeTechNode(first.state, "board-enlargement", 10_000_000);
    expect(second.ok).toBe(true);
    const firstNotice = first.state.weekNotices[0];
    const secondNotice = second.state.weekNotices[0];
    expect(second.state.carriedActNotices).toEqual([
      secondNotice,
      firstNotice,
    ]);
    const stepped = advanceOneWeek(data, second.state).state;
    expect(stepped.weekNotices[0]).toEqual(secondNotice);
    expect(stepped.weekNotices[1]).toEqual(firstNotice);
  });

  it("carries the act notice through a save and a restore, and seats an empty carry at the door of a pre-ruling save (Bug Sweep 2, Ruling 7)", () => {
    const base = foundFirm("Standard");
    const took = takeTechNode(base, "dow-jones-broad-tape", 10_000_000);
    expect(took.ok).toBe(true);
    const actNotice = took.state.weekNotices[0];

    // The round trip: the carry stands in the restored
    // state entire, and the advance on it prints the line.
    const restored = ensureFullGameBooks(
      data,
      JSON.parse(JSON.stringify(took.state)) as GameState
    );
    expect(restored.carriedActNotices).toEqual([actNotice]);
    const stepped = advanceOneWeek(data, restored).state;
    expect(stepped.weekNotices[0]).toEqual(actNotice);

    // A save written before the carry stood: the door
    // seats the empty carry, and no line is invented for
    // the act behind the save — its notice dies with the
    // store the advance replaces, as it did before the
    // ruling, and nothing else is claimed for it.
    const preRuling = JSON.parse(
      JSON.stringify(took.state)
    ) as GameState;
    delete preRuling.carriedActNotices;
    const seated = ensureFullGameBooks(data, preRuling);
    expect(seated.carriedActNotices).toEqual([]);
    const steppedPre = advanceOneWeek(data, seated).state;
    expect(
      steppedPre.weekNotices.some((n) => n.text === actNotice?.text)
    ).toBe(false);
  });

  it("settles no corporate action into a closed key-client account (bug sweep, Dec 28, 2026)", () => {
    // One account, two arms: open, it collects the Apex Lakes
    // dividend of March 13, 1926; closed on the founding morning,
    // its record stands frozen and the same dividend never lands.
    // Before the fix the actions step alone of the book's steps
    // settled closed accounts, so a closed client's cash grew for
    // the rest of the century.
    const arm = (closedDate: string | null) => {
      const founded = foundFirm("Standard");
      const first = founded.clientBook.keyClients[0]!;
      let s: GameState = {
        ...founded,
        clientBook: {
          ...founded.clientBook,
          keyClients: founded.clientBook.keyClients.map((c) =>
            c.id === first.id
              ? {
                  ...c,
                  cashCents: 0,
                  closedDate,
                  holdings: {
                    "apex-lakes-railway": {
                      shares: 100,
                      totalCostBasisCents: 0,
                    },
                  },
                }
              : c
          ),
        },
      };
      while (s.currentDate < "1926-03-20") {
        s = advanceOneWeek(data, s).state;
      }
      return s.clientBook.keyClients.find((c) => c.id === first.id)!;
    };

    const open = arm(null);
    const openDividend = open.history.find(
      (e) => e.category === "dividend" && e.cashDeltaCents === 3725
    );
    expect(openDividend).toBeDefined();
    expect(open.cashCents).toBeGreaterThanOrEqual(3725);

    const closed = arm("1926-01-02");
    expect(closed.cashCents).toBe(0);
    expect(
      closed.history.filter((e) => e.category === "dividend")
    ).toEqual([]);
    expect(closed.holdings["apex-lakes-railway"]?.shares).toBe(100);
  });

  it("clears the watch when the firm can raise the owing again, and the next settlement pays the owing down entire", () => {
    const bought = executeFirmTrade(
      data,
      foundFirm("Standard"),
      "apex-lakes-railway",
      "buy",
      100
    );
    expect(bought.ok).toBe(true);
    // A firm under the watch, its owing standing beyond a drained cash
    // drawer, holding a book the sale of which can raise the owing.
    // (Step 7 — Staffing and Broker Pay: the standing owing stands on
    // the head broker's own payroll line, where the roster carries
    // it; the record's aggregate reads the same figure, as the
    // settlement maintains it. The fixture seats it there, where
    // the single-line fixture of Step 1 wrote the record alone.)
    let s: GameState = {
      ...bought.state,
      cashCents: 0,
      staffing: {
        brokers: bought.state.staffing.brokers.map((broker) => ({
          ...broker,
          salaryOwedCents: WEEKLY_BROKER_SALARY_CENTS,
        })),
      },
      bankruptcy: {
        ...createEmptyBankruptcyState(),
        payrollOwedCents: WEEKLY_BROKER_SALARY_CENTS,
        owingWatchSince: "1926-01-02",
        owingWatchSettledThrough: "1926-01-02",
      },
    };
    s = advanceOneWeek(data, s).state;
    // The holdings at sacrifice prices cover the owing: pressed, not fallen.
    expect(s.bankruptcy.owingWatchSince).toBeNull();
    expect(s.bankruptcy.pendingJudgment).toBeNull();
    expect(s.bankruptcy.payrollOwedCents).toBe(
      2 * WEEKLY_BROKER_SALARY_CENTS
    );

    // The sale lands, and the next settlement pays the owing in full
    // before the new week's dues are read as owing.
    const sold = executeFirmTrade(
      data,
      s,
      "apex-lakes-railway",
      "sell",
      100
    );
    expect(sold.ok).toBe(true);
    const settled = advanceOneWeek(data, sold.state).state;
    expect(settled.bankruptcy.payrollOwedCents).toBe(0);
    expect(settled.bankruptcy.pendingJudgment).toBeNull();
  });

  it("judges a firm holding a small book, and Carry On sells at sacrifice prices, pays the wage priority first, cuts standing to the ceiling, and never touches client money (Decisions 98, 101, 104, 105)", () => {
    // One share of Harborlight Brewing, standing under twenty dollars:
    // the owing outruns what its sacrifice sale can raise inside three
    // weekly settlements.
    const bought = executeFirmTrade(
      data,
      foundFirm("Standard"),
      "harborlight-brewing",
      "buy",
      1
    );
    expect(bought.ok).toBe(true);
    let s: GameState = { ...bought.state, cashCents: 0 };

    // Week one: the owing stands at one week's salary, and the share's
    // sacrifice value still covers it — no watch.
    s = advanceOneWeek(data, s).state;
    expect(s.bankruptcy.payrollOwedCents).toBe(WEEKLY_BROKER_SALARY_CENTS);
    expect(s.bankruptcy.owingWatchSince).toBeNull();
    expect(s.bankruptcy.pendingJudgment).toBeNull();
    // Week two: the owing stands beyond raising — the watch opens.
    s = advanceOneWeek(data, s).state;
    expect(s.bankruptcy.owingWatchSince).not.toBeNull();
    expect(s.bankruptcy.pendingJudgment).toBeNull();
    // Week three: a further settlement has run, and the judgment lands.
    s = advanceOneWeek(data, s).state;
    const judgment = s.bankruptcy.pendingJudgment;
    expect(judgment).not.toBeNull();
    expect(judgment?.closesFirm).toBe(false);
    expect(judgment?.salaryOwedCents).toBe(3 * WEEKLY_BROKER_SALARY_CENTS);

    // The judgment reads the holdings at the sale's own figure: the two
    // agree to the cent (Decision 104).
    const expectedProceeds = getHoldingsSacrificeValueCents(
      data,
      s.holdings,
      judgment?.judgedOn ?? s.currentDate
    );
    expect(expectedProceeds).toBeGreaterThan(0);
    expect(judgment?.holdingsValueCents).toBe(expectedProceeds);

    const pursesBefore = purseSnapshot(s.clientBook);
    const standingsBefore = new Map(
      s.clientBook.keyClients.map((kc) => [kc.id, kc.standing] as const)
    );
    const pooledStandingBefore = s.clientBook.pooled.standing;

    const res = applyCarryOn(data, s);
    expect(res.ok).toBe(true);
    const after = res.state;

    // The whole book was sold at sacrifice prices, and the wage
    // priority was paid first from what the sale raised: the claim is
    // the whole owing (inside the three-month window and the cap), and
    // the sale raised less than the claim, so every cent raised went
    // to the brokers and the reduced firm opens holding nothing.
    const priorityPaid = Math.min(
      judgment?.salaryOwedCents ?? 0,
      expectedProceeds
    );
    expect(after.holdings).toEqual({});
    expect(after.cashCents).toBe(expectedProceeds - priorityPaid);
    expect(after.cumulativeSalariesPaidCents).toBe(
      s.cumulativeSalariesPaidCents + priorityPaid
    );
    expect(after.bankruptcy.payrollOwedCents).toBe(0);
    expect(after.bankruptcy.pendingJudgment).toBeNull();
    expect(after.bankruptcy.events.length).toBe(1);
    expect(after.bankruptcy.events[0]?.road).toBe("carryOn");
    expect(after.transLuxOwned).toBe(false);

    // Standing falls to the ceiling of 20 where it stood higher, for
    // every open client and for the pooled book (Decisions 101, 105).
    for (const kc of after.clientBook.keyClients) {
      if (kc.closedDate === null) {
        expect(kc.standing).toBe(
          Math.min(standingsBefore.get(kc.id) ?? 0, 20)
        );
      }
    }
    expect(after.clientBook.pooled.standing).toBe(
      Math.min(pooledStandingBefore, 20)
    );

    // The wall (Decision 98): the settlement moved no client money.
    expect(purseSnapshot(after.clientBook)).toEqual(pursesBefore);
  });

  it("caps the wage priority at the era statute figure where the owing runs past it (Decision 105)", () => {
    const bought = executeFirmTrade(
      data,
      foundFirm("Standard"),
      "apex-lakes-railway",
      "buy",
      100
    );
    expect(bought.ok).toBe(true);
    const proceeds = getHoldingsSacrificeValueCents(
      data,
      bought.state.holdings,
      bought.state.currentDate
    );
    expect(proceeds).toBeGreaterThan(BANKRUPTCY_WAGE_PRIORITY_CAP_CENTS);
    // A judgment whose payroll owing stands far past both the window
    // and the cap: salary past the three-month window, and a share part
    // past the cap itself. The settlement computation reads both parts
    // through the one choice point, as the reference build reads them.
    const s: GameState = {
      ...bought.state,
      cashCents: 0,
      bankruptcy: {
        ...createEmptyBankruptcyState(),
        pendingJudgment: {
          judgedOn: bought.state.currentDate,
          cashCents: 0,
          holdingsValueCents: proceeds,
          salaryOwedCents: 500000,
          leaseOwedCents: 0,
          shareOwedCents: 100000,
          capitalTest: false,
          closesFirm: false,
        },
        judgmentsTaken: 1,
      },
    };
    const res = applyCarryOn(data, s);
    expect(res.ok).toBe(true);
    // Paid first, and no more than the cap: $600.00 exactly.
    expect(res.state.cumulativeSalariesPaidCents).toBe(
      BANKRUPTCY_WAGE_PRIORITY_CAP_CENTS
    );
    expect(res.state.cashCents).toBe(
      proceeds - BANKRUPTCY_WAGE_PRIORITY_CAP_CENTS
    );
    expect(res.state.bankruptcy.payrollOwedCents).toBe(0);
  });

  it("refuses orders while a judgment stands, and monthly stepping halts at the judgment", () => {
    let s: GameState = { ...foundFirm("Hardcore"), cashCents: 500 };
    const res = advanceByStepMode(data, s, "monthly");
    expect(res.weeksStepped).toBe(2);
    s = res.state;
    expect(s.bankruptcy.pendingJudgment).not.toBeNull();

    const bought = executeFirmTrade(
      data,
      s,
      "apex-lakes-railway",
      "buy",
      1
    );
    expect(bought.ok).toBe(false);
    expect(bought.message).toContain("judgment stands");
  });

  it("never meets the road on a passive full-era traversal: the salary is covered every week and no owing ever stands", () => {
    let s = foundFirm("Standard");
    let guard = 0;
    while (!s.eraComplete && guard < 200) {
      s = advanceByStepMode(data, s, "monthly").state;
      guard += 1;
    }
    expect(s.eraComplete).toBe(true);
    expect(s.bankruptcy.payrollOwedCents).toBe(0);
    expect(s.bankruptcy.judgmentsTaken).toBe(0);
    expect(s.bankruptcy.pendingJudgment).toBeNull();
    expect(s.cumulativeSalariesPaidCents).toBe(
      573 * WEEKLY_BROKER_SALARY_CENTS
    );
  });
});

describe("Stocks Dynasty Step 2 — Legacy Deduplication (register row R18)", () => {
  const data = loadRealEra1Data();

  function foundFirm(): GameState {
    return createNewGame(data, {
      firmName: "Dedup House",
      tier: "Standard",
      broker: DEFAULT_BROKER_APPEARANCE,
      assistantId: "clara",
    });
  }

  /**
   * A save as the retired build wrote it: the full-game state of today,
   * plus the demo's legacy client account and syndicate ticket standing
   * beside the real books. The historical names inside this fixture are
   * the save format's own record — a legacy save carries them, and the
   * migration proof must meet them as they stand.
   */
  function legacySave(variant: {
    ventureStatus: "offered" | "taken" | "resolved";
    date?: string;
  }): GameState {
    const base = foundFirm();
    const legacy = {
      ...base,
      currentDate: variant.date ?? base.currentDate,
      client: {
        name: "Arthur Pendelton",
        title: "Retired Textile Merchant",
        cashCents: 800000,
        holdings: {
          "dunmore-telephone": { shares: 25, totalCostBasisCents: 90000 },
        },
        patience: 82,
        ordersExecuted: 1,
        commissionEarnedForFirmCents: 1500,
        activeOrder: {
          id: "order-1926-01-16",
          date: "1926-01-16",
          companyID: "dunmore-telephone",
          side: "buy" as const,
          shares: 25,
          note: "Please purchase twenty-five shares for my personal account.",
          status: "pending" as const,
          weeksOpen: 1,
        },
        lastOrderIssuedDate: "1926-01-16",
        history: [],
      },
      venture: {
        id: "hudson-bridge-1926",
        title: "Hudson River Bridge Syndicate",
        tradeLine: "6% First-Mortgage Toll Bridge Participation",
        circularDate: "1926-04-03",
        resolutionDate: "1927-10-01",
        ticketCents: 250000,
        payoutCents: 292500,
        summary: "A private syndicate circular from the retired demo build.",
        status: variant.ventureStatus,
      },
    };
    return legacy as unknown as GameState;
  }

  it("founds a firm with no legacy client and no legacy syndicate: the Client Book and the Venture Desk are the only systems standing", () => {
    const state = foundFirm();
    expect("client" in state).toBe(false);
    expect("venture" in state).toBe(false);
    const serialized = JSON.stringify(state).toLowerCase();
    expect(serialized).not.toContain("pendelton");
    expect(serialized).not.toContain("hudson");

    // The settled register carries no copy of the retired
    // syndicate, and its Era 1 circulars stand as data (Step 9).
    expect(
      data.ventureCatalog.find((v) => v.id === "hudson-bridge-1926")
    ).toBeUndefined();
    expect(data.ventureCatalog.length).toBe(27);
    expect(
      data.ventureCatalog.find((v) => v.id === "young-loan")
    ).toBeDefined();

    // The real books stand seeded in their place.
    expect(state.clientBook.keyClients.length).toBe(3);
    expect(state.ventureBook.holdings.length).toBe(0);
  });

  it("retires a legacy save whose syndicate ticket stands taken: the ticket returns to house cash entire, and the client's segregated money leaves with his account, touching no purse (Decisions 98, 238)", () => {
    const save = legacySave({ ventureStatus: "taken" });
    const pursesBefore = JSON.stringify(save.clientBook);
    const migrated = ensureFullGameBooks(data, save);

    expect("client" in migrated).toBe(false);
    expect("venture" in migrated).toBe(false);

    // The ticket was firm money out the door: returned entire, on the record.
    expect(migrated.cashCents).toBe(save.cashCents + 250000);
    const entry = migrated.history.find((h) => h.id.startsWith("venture-retired-"));
    expect(entry).toBeDefined();
    expect(entry?.cashDeltaCents).toBe(250000);
    expect(entry?.category).toBe("venture");

    // The wall: the client's $8,000.00 and his Dunmore shares entered no
    // purse — not firm cash (the delta above is the ticket alone), not
    // any key client's account, not the pooled book.
    expect(JSON.stringify(migrated.clientBook)).toBe(pursesBefore);

    // The migrated save steps forward cleanly on the real books alone.
    const stepped = advanceOneWeek(data, migrated);
    expect(stepped.weeksStepped).toBe(1);
    expect("client" in stepped.state).toBe(false);
    expect("venture" in stepped.state).toBe(false);
  });

  it("retires a legacy save whose ticket was never taken, and one already resolved, without moving a cent", () => {
    for (const ventureStatus of ["offered", "resolved"] as const) {
      const save = legacySave({ ventureStatus });
      const migrated = ensureFullGameBooks(data, save);
      expect("client" in migrated).toBe(false);
      expect("venture" in migrated).toBe(false);
      expect(migrated.cashCents).toBe(save.cashCents);
      expect(
        migrated.history.find((h) => h.id.startsWith("venture-retired-"))
      ).toBeUndefined();
      expect(JSON.stringify(migrated.clientBook)).toBe(
        JSON.stringify(save.clientBook)
      );
    }
  });

  it("leaves a current save untouched: the migration is a no-op on a state carrying no legacy fields", () => {
    const state = foundFirm();
    const migrated = ensureFullGameBooks(data, state);
    expect(migrated).toBe(state);
  });

  it("seats an off-chain save's index at the last chain morning on or before its own (bug sweep, Dec 28, 2026)", () => {
    // The probe of the sweep's first suspicion, made standing:
    // a save whose morning is no Saturday of the chain at all —
    // June 8, 1930 was a Sunday — carrying a stale index from
    // another seat. No save this build writes can carry such a
    // date; met at the door, the index formerly stood stale
    // and the next step settled from it.
    const base = foundFirm();
    const offChain: GameState = {
      ...base,
      currentDate: "1930-06-08",
      previousDate: "1930-06-08",
      dateIndex: 3,
    };
    const migrated = ensureFullGameBooks(data, offChain);
    expect(data.dates[migrated.dateIndex]).toBe("1930-06-07");
    const stepped = advanceOneWeek(data, migrated);
    expect(stepped.state.currentDate).toBe("1930-06-14");
  });
});

describe("Stocks Dynasty Step 3 — Fixture Economics (register rows R6/R7, Decisions 95, 107, 192–194)", () => {
  const data = loadRealEra1Data();

  function foundFirm(tier: GameState["tier"] = "Standard"): GameState {
    return createNewGame(data, {
      firmName: "Fixture House",
      tier,
      broker: DEFAULT_BROKER_APPEARANCE,
      assistantId: "mabel",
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

  it("settles the ticker lease monthly at the settled figures across a year: $25.00 a month, whole months only, the anchor advancing by the months settled", () => {
    let s = foundFirm("Classroom");
    const foundingCash = s.cashCents;

    // No whole month has turned inside January: no rent falls due.
    s = stepTo(s, "1926-01-30");
    expect(s.fixtures.cumulativeLeasePaidCents).toBe(0);
    expect(s.fixtures.leaseSettledThrough).toBe("1926-01-02");
    expect(s.cashCents).toBe(
      foundingCash - 4 * WEEKLY_BROKER_SALARY_CENTS
    );

    // The first Saturday of February carries the first month.
    s = stepTo(s, "1926-02-06");
    expect(s.fixtures.cumulativeLeasePaidCents).toBe(
      TICKER_LEASE_GLASS_DOME_CENTS
    );
    expect(s.fixtures.leaseSettledThrough).toBe("1926-02-02");
    const februaryEntry = s.history.find(
      (h) => h.id === "fixture-leases-1926-02-06"
    );
    expect(februaryEntry?.cashDeltaCents).toBe(
      -TICKER_LEASE_GLASS_DOME_CENTS
    );
    expect(februaryEntry?.summary).toContain(
      "The ticker service, one month at $25.00 a month: $25.00."
    );

    // A full year of the lease: twelve months at $25.00, no month
    // charged twice or skipped.
    s = stepTo(s, "1927-01-02");
    expect(s.fixtures.cumulativeLeasePaidCents).toBe(
      12 * TICKER_LEASE_GLASS_DOME_CENTS
    );
    expect(s.fixtures.leaseSettledThrough).toBe("1927-01-02");
    expect(s.fixtures.leaseOwedCents).toBe(0);
    expect(s.cashCents).toBe(
      foundingCash -
        53 * WEEKLY_BROKER_SALARY_CENTS -
        12 * TICKER_LEASE_GLASS_DOME_CENTS
    );
  });

  it("converts the Trans-Lux from a purchase to a lease: nothing charged on the taking, $50.00 a month from the first whole month, and the $1,200 purchase gone entire", () => {
    let s = foundFirm("Classroom");
    // The lease cannot be taken before its 1927 availability.
    expect(leaseTransLux(s).ok).toBe(false);

    s = stepTo(s, "1927-01-08");
    const cashBefore = s.cashCents;
    const taken = leaseTransLux(s);
    expect(taken.ok).toBe(true);
    s = taken.state;
    // Nothing charged on the day the lease is taken, and no
    // purchase price stands anywhere in the taking.
    expect(s.cashCents).toBe(cashBefore);
    expect(s.transLuxOwned).toBe(true);
    expect(s.transLuxLeasedSince).toBe("1927-01-08");
    expect(
      s.history.find((h) => h.id === "tech-translux-lease-1927-01-08")
        ?.cashDeltaCents
    ).toBe(0);
    // A second taking is refused: the service already stands leased.
    expect(leaseTransLux(s).ok).toBe(false);

    // The February settlement charges the ticker alone: the
    // lease was taken on January 8, and its first whole month
    // completes only in the March settlement, which charges it
    // at $50.00 beside the ticker month at $25.00.
    const paidBefore = s.fixtures.cumulativeLeasePaidCents;
    s = stepTo(s, "1927-03-12");
    expect(s.fixtures.leaseSettledThrough).toBe("1927-03-02");
    expect(s.fixtures.cumulativeLeasePaidCents - paidBefore).toBe(
      TICKER_LEASE_GLASS_DOME_CENTS +
        (TICKER_LEASE_GLASS_DOME_CENTS + TRANS_LUX_LEASE_CENTS)
    );
    const entry = s.history.find(
      (h) => h.id === "fixture-leases-1927-03-05"
    );
    expect(entry?.summary).toContain(
      // Step 6: the settlement line carries the node's name as
      // the register carries it — every lease's line reads its
      // register name the same way.
      "The Trans-Lux Projection Service, one month at $50.00 a month: $50.00."
    );
  });

  it("reprices the ticker lease to $30.00 at the black-box conversion on its date, the straddling month split at the conversion morning", () => {
    expect(tickerLeaseRateCentsOn("1929-12-28")).toBe(
      TICKER_LEASE_GLASS_DOME_CENTS
    );
    expect(tickerLeaseRateCentsOn(TICKER_BLACK_BOX_CONVERSION_DATE)).toBe(
      TICKER_LEASE_BLACK_BOX_CENTS
    );

    // A settlement period straddling January 1, 1930 splits at the
    // conversion: the whole month before it at $25.00, the month
    // from it at $30.00 (the reference settlement's segment form).
    const standing = foundFirm("Classroom");
    const straddling: GameState = {
      ...standing,
      currentDate: "1929-11-30",
      fixtures: {
        ...createEmptyFixtureState("1929-11-30"),
        leaseSettledThrough: "1929-11-30",
      },
    };
    const settled = settleFixtureLeases(straddling, "1930-02-08", 1000000);
    expect(settled.fixtures.leaseSettledThrough).toBe("1930-01-30");
    expect(settled.cashCents).toBe(
      1000000 -
        TICKER_LEASE_GLASS_DOME_CENTS -
        TICKER_LEASE_BLACK_BOX_CENTS
    );
    expect(settled.entries[0]?.summary).toContain(
      "one month at $25.00 a month and one month at $30.00 a month: $55.00."
    );

    // In play: the month closing at the January 1930 settlement
    // began on December 2, 1929, and no whole month of it stands
    // before the conversion morning, so it settles entire at the
    // black-box rate — and every month after it at $30.00.
    let s = stepTo(foundFirm("Classroom"), "1929-12-28");
    const paidBefore = s.fixtures.cumulativeLeasePaidCents;
    s = stepTo(s, "1930-02-08");
    expect(s.fixtures.leaseSettledThrough).toBe("1930-02-02");
    expect(s.fixtures.cumulativeLeasePaidCents - paidBefore).toBe(
      2 * TICKER_LEASE_BLACK_BOX_CENTS
    );
    // The conversion notice stands in the crossing week's notices.
    const crossed = stepTo(foundFirm("Classroom"), "1930-01-04");
    expect(
      crossed.weekNotices.some((n) =>
        n.text.includes("the lease steps up to $30.00 a month")
      )
    ).toBe(true);
  });

  it("accrues an unpaid month as owing on the fixture book's own track: the road's trigger reads the payroll owing alone, and a judgment the payroll lands carries the rent part on its record (Decisions 194, 253; Gregory's ruling, Dec 27, 2026)", () => {
    // A firm with cash for the January payrolls and part of the
    // first rent: the rent shortfall stands owing, and the road
    // does not read it.
    let s = foundFirm("Standard");
    s = stepTo(s, "1927-01-08");
    s = leaseTransLux(s).state;
    s = { ...s, cashCents: 6000 };
    s = stepTo(s, "1927-02-12");
    // The February 5 settlement, after the payroll of that week
    // took $10.00 of the $20.00 standing in hand: the ticker rent
    // of $25.00 (the Trans-Lux lease, taken January 8, completes
    // no whole month in February) took the remaining $20.00 and
    // stands owing at $5.00. The February 12 payroll then went
    // unpaid entire.
    expect(s.fixtures.leaseOwedCents).toBe(500);
    expect(s.fixtures.leaseUnpaidRun).toBe(1);
    expect(s.bankruptcy.payrollOwedCents).toBe(1000);
    // The rent owing opened no watch: at the February 5
    // settlement the payroll owing stood at nothing, and the road
    // stood quiet with $5.00 of rent owing in the book. The watch
    // opened on the payroll alone at February 12 — the first
    // unpayable payroll settlement — and no judgment stands yet.
    expect(s.bankruptcy.pendingJudgment).toBeNull();
    expect(s.bankruptcy.owingWatchSince).toBe("1927-02-12");
    // The February 19 payroll goes unpaid too — the second
    // unpayable payroll settlement — and the judgment lands on
    // the payroll owing alone, its record carrying the rent part
    // by name beside the payroll part.
    s = stepTo(s, "1927-02-19");
    const judgment = s.bankruptcy.pendingJudgment;
    expect(judgment).not.toBeNull();
    expect(judgment?.judgedOn).toBe("1927-02-19");
    expect(judgment?.leaseOwedCents).toBe(500);
    expect(judgment?.salaryOwedCents).toBe(2000);
  });

  it("runs the cut-off on its own track: three consecutive settlements closing with rent owing end the Trans-Lux lease, the ticker service stands, and the owing is never forgiven (Decision 194)", () => {
    let s = foundFirm("Classroom");
    s = stepTo(s, "1927-01-08");
    s = leaseTransLux(s).state;
    // Cash enough for every payroll and never for the whole rent:
    // each monthly settlement pays the payroll, pays part of the
    // rent, and closes with rent owing — while holdings keep the
    // firm far from the bankruptcy road, so the run is the lease
    // book's own story.
    const bought = executeFirmTrade(data, s, "dunmore-telephone", "buy", 100);
    expect(bought.ok).toBe(true);
    s = bought.state;
    let cutOffSeen = false;
    let guard = 0;
    while (guard < 30) {
      s = { ...s, cashCents: 4000 };
      s = advanceOneWeek(data, s).state;
      guard += 1;
      if (!s.transLuxOwned) {
        cutOffSeen = true;
        break;
      }
    }
    expect(cutOffSeen).toBe(true);
    expect(s.transLuxLeasedSince).toBeNull();
    // The owing stands entire after the cut, the run read back to
    // nothing, and the ticker service — a standing service, never
    // a lease the firm took — keeps charging in the months after.
    expect(s.fixtures.leaseOwedCents).toBeGreaterThan(0);
    expect(s.fixtures.leaseUnpaidRun).toBe(0);
    const owedAtCut = s.fixtures.leaseOwedCents;
    const paidAtCut = s.fixtures.cumulativeLeasePaidCents;
    s = { ...s, cashCents: 1000000 };
    s = stepTo(s, "1927-08-06");
    // The standing owing was paid first at the next settlements,
    // and the ticker months after the cut stand in the paid total.
    expect(s.fixtures.leaseOwedCents).toBe(0);
    expect(s.fixtures.cumulativeLeasePaidCents).toBeGreaterThan(
      paidAtCut + owedAtCut
    );
    expect(FIXTURE_LEASE_CUT_OFF_RUN).toBe(3);
  });

  it("returns the Trans-Lux lease under Decision 193: the rent stops from the next month and no month paid stands repaid; the radio purchase stands permanent beside it", () => {
    let s = foundFirm("Classroom");
    s = stepTo(s, "1927-01-08");
    s = leaseTransLux(s).state;
    s = stepTo(s, "1927-03-05");
    const paidThroughReturn = s.fixtures.cumulativeLeasePaidCents;
    expect(paidThroughReturn).toBeGreaterThan(0);

    const returned = returnTransLuxLease(s);
    expect(returned.ok).toBe(true);
    s = returned.state;
    expect(s.transLuxOwned).toBe(false);
    expect(returnTransLuxLease(s).ok).toBe(false);

    // Two more months settle the ticker alone: the Trans-Lux rent
    // never falls due again, and nothing paid stands repaid.
    s = stepTo(s, "1927-05-07");
    expect(s.fixtures.cumulativeLeasePaidCents).toBe(
      paidThroughReturn + 2 * TICKER_LEASE_GLASS_DOME_CENTS
    );

    // The radio: unavailable before 1931, a single $150.00 payment
    // in its year, and permanent — no rent, no return.
    expect(purchaseRadio(s).ok).toBe(false);
    s = stepTo(s, "1931-01-03");
    const cashBeforeRadio = s.cashCents;
    const radio = purchaseRadio(s);
    expect(radio.ok).toBe(true);
    s = radio.state;
    expect(s.cashCents).toBe(cashBeforeRadio - RADIO_PRICE_CENTS);
    expect(s.radioOwned).toBe(true);
    expect(purchaseRadio(s).ok).toBe(false);
    const paidBeforeRadioMonths = s.fixtures.cumulativeLeasePaidCents;
    s = stepTo(s, "1931-03-07");
    expect(s.fixtures.cumulativeLeasePaidCents).toBe(
      paidBeforeRadioMonths + 2 * TICKER_LEASE_BLACK_BOX_CENTS
    );
  });

  it("carries the lease through Carry On: the lease ends, its owing is discharged with the old book, and the ticker anchor stands where it stood (Step 1 judgment call 9, completed)", () => {
    let s = foundFirm("Standard");
    s = stepTo(s, "1927-01-08");
    s = leaseTransLux(s).state;
    const bought = executeFirmTrade(data, s, "harborlight-brewing", "buy", 3);
    expect(bought.ok).toBe(true);
    s = bought.state;
    // Drive the firm onto the road with the rent owing standing:
    // no cash, so the payroll and the rent both accrue. The three
    // shares raise enough at sacrifice prices to keep the firm
    // off the terminus, and little enough that the combined
    // owing outruns them inside two months.
    s = { ...s, cashCents: 0 };
    let guard = 0;
    while (!s.bankruptcy.pendingJudgment && guard < 12) {
      s = advanceOneWeek(data, s).state;
      guard += 1;
    }
    const judgment = s.bankruptcy.pendingJudgment;
    expect(judgment).not.toBeNull();
    expect(judgment?.closesFirm).toBe(false);
    expect(judgment?.leaseOwedCents).toBeGreaterThan(0);
    const anchorBefore = s.fixtures.leaseSettledThrough;
    const pursesBefore = JSON.stringify(
      s.clientBook.keyClients.map((kc) => [kc.id, kc.cashCents, kc.holdings])
    );

    const res = applyCarryOn(data, s);
    expect(res.ok).toBe(true);
    const after = res.state;
    expect(after.transLuxOwned).toBe(false);
    expect(after.transLuxLeasedSince).toBeNull();
    expect(after.fixtures.leaseOwedCents).toBe(0);
    expect(after.fixtures.leaseUnpaidRun).toBe(0);
    expect(after.fixtures.leaseSettledThrough).toBe(anchorBefore);
    expect(after.bankruptcy.payrollOwedCents).toBe(0);
    expect(
      after.history[0]?.summary.includes("The rent owing of")
    ).toBe(true);
    // The wall stands: no client purse moved in the settlement.
    expect(
      JSON.stringify(
        after.clientBook.keyClients.map((kc) => [
          kc.id,
          kc.cashCents,
          kc.holdings,
        ])
      )
    ).toBe(pursesBefore);
    // The reduced firm steps forward and the ticker rent falls due
    // in the new rooms on the standing anchor.
    const stepped = advanceOneWeek(data, after);
    expect(stepped.weeksStepped).toBe(1);
  });

  it("migrates a save holding the Trans-Lux under the old $1,200 purchase: the service stands leased from its installation, no cent moves, no rent is charged backward, and no refund is made", () => {
    let s = foundFirm("Classroom");
    s = stepTo(s, "1927-03-05");
    // The pre-Step-3 shape: the purchase fields standing, the
    // fixture book absent entire.
    const raw = JSON.parse(JSON.stringify(s)) as Record<string, unknown>;
    delete raw.fixtures;
    delete raw.transLuxLeasedSince;
    delete raw.radioOwned;
    delete raw.radioPurchasedDate;
    raw.transLuxOwned = true;
    raw.transLuxPurchasedDate = "1927-01-08";
    const legacySave = raw as unknown as GameState;

    const migrated = ensureFullGameBooks(data, legacySave);
    expect(migrated.transLuxOwned).toBe(true);
    expect(migrated.transLuxLeasedSince).toBe("1927-01-08");
    expect("transLuxPurchasedDate" in migrated).toBe(false);
    // No cent moves at the conversion: the cash stands exactly
    // where the save carried it — no back-charge, no refund.
    expect(migrated.cashCents).toBe(legacySave.cashCents);
    // The fixture book opens anchored at the save's own morning:
    // the rent runs forward from the next monthly settlement, and
    // the first settlement charges the ticker and the Trans-Lux
    // for one month each — never for the months the purchase
    // form covered.
    expect(migrated.fixtures.leaseSettledThrough).toBe(s.currentDate);
    expect(migrated.fixtures.leaseOwedCents).toBe(0);
    const paidBefore = migrated.fixtures.cumulativeLeasePaidCents;
    const stepped = stepTo(migrated, "1927-04-09");
    expect(stepped.fixtures.cumulativeLeasePaidCents - paidBefore).toBe(
      TICKER_LEASE_GLASS_DOME_CENTS + TRANS_LUX_LEASE_CENTS
    );
    expect(stepped.transLuxOwned).toBe(true);

    // A save that never took the Trans-Lux migrates with the
    // service unleased and the same no-movement standing.
    const rawPlain = JSON.parse(JSON.stringify(s)) as Record<
      string,
      unknown
    >;
    delete rawPlain.fixtures;
    delete rawPlain.transLuxLeasedSince;
    delete rawPlain.radioOwned;
    delete rawPlain.radioPurchasedDate;
    rawPlain.transLuxOwned = false;
    rawPlain.transLuxPurchasedDate = null;
    const plainSave = rawPlain as unknown as GameState;
    const migratedPlain = ensureFullGameBooks(data, plainSave);
    expect(migratedPlain.transLuxOwned).toBe(false);
    expect(migratedPlain.transLuxLeasedSince).toBeNull();
    expect(migratedPlain.cashCents).toBe(plainSave.cashCents);
  });
});
