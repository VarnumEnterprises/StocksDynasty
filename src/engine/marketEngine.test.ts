import { readFileSync } from "node:fs";
import { resolve } from "node:path";
import { describe, expect, it } from "vitest";
import { formatMoney, formatQuotation } from "./formatting";
import {
  DEFAULT_BROKER_APPEARANCE,
  TRANS_LUX_PRICE_CENTS,
  WEEKLY_BROKER_SALARY_CENTS,
  advanceByStepMode,
  advanceOneWeek,
  computeFixedNyseCommission,
  createNewGame,
  decideNewIssue,
  decideVenture,
  decideVentureCircular,
  executeClientOrder,
  executeFirmTrade,
  executeKeyClientPendingOrder,
  getCompanyDescriptionOnDate,
  getListedCompanies,
  getMarketMood,
  getPriceOnDate,
  getPublishedNews,
  getVisiblePriceHistory,
  indexEraData,
  placeKeyClientTrade,
  purchaseTransLux,
  settleCashDividendCents,
  settleWholeTransactionCents,
} from "./marketEngine";
import {
  applyConduct,
  getStandingWord,
  getTotalClientFundsCents,
  getVisibleClientBio,
} from "./clientBook";
import {
  ERA1_VENTURE_CATALOG,
  getCompanyOfferingStandingLine,
  getOfferingStandingOnDate,
  getVentureLedgerRowsInClosingOrder,
  getVentureLedgerTotals,
} from "./offeringsAndVentures";
import type {
  CompanyDescriptionsFile,
  EraClientRosterFile,
  LoadedEraData,
  MarketPack,
  NewsDeck,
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
  return indexEraData(pack, news, descriptions, clientRoster);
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

  it("traverses ALL 574 Saturdays (1926–1936), verifying dividends, client wall, 1926 venture, 1927 Trans-Lux, 1929 Panic, 1932 Empire Grain bankruptcy delisting, and 1936 Dunmore 21:20 stock dividend", () => {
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

    let sawClientOrder = false;
    let sawVentureTaken = false;
    let sawTransLuxBought = false;
    let sawCrashEvent = false;
    let sawEmpireDelisted = false;
    let sawDunmoreStockDiv = false;

    for (let step = 0; step < 573; step++) {
      const result = advanceOneWeek(data, state);
      expect(result.weeksStepped).toBe(1);
      state = result.state;

      // Verify client order execution keeps client cash strictly separate from firm cash
      if (state.client.activeOrder?.status === "pending" && !sawClientOrder) {
        const firmCashBefore = state.cashCents;
        const clientCashBefore = state.client.cashCents;
        const exec = executeClientOrder(data, state);
        expect(exec.ok).toBe(true);
        state = exec.state;
        // Firm gained ONLY commission; client spent principal + commission
        expect(state.cashCents).toBeGreaterThan(firmCashBefore);
        expect(state.cashCents - firmCashBefore).toBeLessThan(1000);
        expect(state.client.cashCents).toBeLessThan(clientCashBefore);
        sawClientOrder = true;
      }

      // Take the 1926 venture circular when offered
      if (state.venture.status === "offered" && !sawVentureTaken) {
        const vRes = decideVenture(state, true);
        expect(vRes.ok).toBe(true);
        state = vRes.state;
        sawVentureTaken = true;
      }

      // Buy 1927 Trans-Lux as soon as unlocked
      if (state.currentDate === "1927-01-08" && !sawTransLuxBought) {
        const cashBefore = state.cashCents;
        const tRes = purchaseTransLux(state);
        expect(tRes.ok).toBe(true);
        state = tRes.state;
        expect(state.cashCents).toBe(cashBefore - TRANS_LUX_PRICE_CENTS);
        expect(state.transLuxOwned).toBe(true);
        sawTransLuxBought = true;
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
    expect(state.venture.status).toBe("resolved");
    expect(sawClientOrder).toBe(true);
    expect(sawVentureTaken).toBe(true);
    expect(sawTransLuxBought).toBe(true);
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
    let state = createNewGame(data, {
      firmName: "Syndicate House",
      tier: "Classroom",
      broker: DEFAULT_BROKER_APPEARANCE,
      assistantId: "clara",
    });

    // 1. Opening morning: Klamath (off-roster) & Interstate Vending (withdrawn) are open
    const klamath = data.offerings.find(
      (o) => o.id === "off-klamath-timber-1926"
    )!;
    const vending = data.offerings.find(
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
      decideNewIssue(data, state, klamath.id, "babe-ruff", true).ok
    ).toBe(false);
    const takeKlamath = decideNewIssue(data, state, klamath.id, "firm", true);
    expect(takeKlamath.ok).toBe(true);
    state = takeKlamath.state;

    // Both Firm Book and Babe Ruff take Interstate Vending ($1,500 each) -> will refund 100% on 1926-01-16
    const firmCashBeforeVend = state.cashCents;
    const ruffCashBeforeVend = state.clientBook.keyClients.find(
      (c) => c.id === "babe-ruff"
    )!.cashCents;
    state = decideNewIssue(data, state, vending.id, "firm", true).state;
    state = decideNewIssue(data, state, vending.id, "babe-ruff", true).state;
    expect(state.cashCents).toBe(firmCashBeforeVend - 150000);
    expect(
      state.clientBook.keyClients.find((c) => c.id === "babe-ruff")!.cashCents
    ).toBe(ruffCashBeforeVend - 150000);

    // Advance 2 Saturdays to 1926-01-16 -> Interstate Vending withdraws & refunds ENTIRE to both purses!
    state = advanceOneWeek(data, state).state;
    state = advanceOneWeek(data, state).state;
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
      getCompanyOfferingStandingLine(data, state, "ironclad-steel")
    ).toBeNull();

    // Advance to 1927-12-31 (Ironclad Steel offering morning) and take Firm + Clara Bowtie allotments
    while (state.currentDate < "1927-12-31") {
      state = advanceOneWeek(data, state).state;
    }
    expect(state.currentDate).toBe("1927-12-31");
    expect(
      getCompanyOfferingStandingLine(data, state, "ironclad-steel")
    ).toContain("Open This Morning");

    const takeIronFirm = decideNewIssue(
      data,
      state,
      "ipo-ironclad-steel",
      "firm",
      true,
      60
    );
    expect(takeIronFirm.ok).toBe(true);
    state = takeIronFirm.state;

    const takeIronClara = decideNewIssue(
      data,
      state,
      "ipo-ironclad-steel",
      "clara-bowtie",
      true
    );
    expect(takeIronClara.ok).toBe(true);
    state = takeIronClara.state;

    // Step 1 week to 1928-01-07 (Ironclad Steel firstTradingDate) -> shares seat into both books!
    state = advanceOneWeek(data, state).state;
    expect(state.currentDate).toBe("1928-01-07");
    expect(state.holdings["ironclad-steel"]?.shares).toBe(60);
    expect(
      state.clientBook.keyClients.find((c) => c.id === "clara-bowtie")!
        .holdings["ironclad-steel"]?.shares
    ).toBe(20);
    expect(
      getCompanyOfferingStandingLine(data, state, "ironclad-steel")
    ).toContain("Come to Market");
  });

  it("implements The Venture Desk & Venture Ledger (Dec 24 empty opening, pledge-then-call, owing discipline, 1934 drought, and R-3 Era 2 carry)", () => {
    // 1934 underwriting drought: zero circulars dated in 1934
    expect(
      ERA1_VENTURE_CATALOG.filter((v) => v.offerDate.startsWith("1934-")).length
    ).toBe(0);

    let state = createNewGame(data, {
      firmName: "Venture House",
      tier: "Standard",
      broker: DEFAULT_BROKER_APPEARANCE,
      assistantId: "elias",
    });

    // Dec 24 Venture Opening Fix: book opens completely empty at founding
    expect(state.ventureBook.holdings.length).toBe(0);
    expect(getVentureLedgerTotals(state.ventureBook).totalCommittedCents).toBe(
      0
    );

    // Accept Caribbean Sugar Bonds on 1926-01-02 -> pledge moves $0 cash until closing on 1926-02-06
    const cashBeforePledge = state.cashCents;
    const pledge = decideVentureCircular(
      data,
      state,
      "caribbean-sugar-1926",
      true
    );
    expect(pledge.ok).toBe(true);
    state = pledge.state;
    expect(state.cashCents).toBe(cashBeforePledge);
    expect(state.ventureBook.holdings[0]?.closed).toBe(false);

    // Step to closing on 1926-02-06 -> calls $3,500 commitment AND pays $55 fees at closing!
    while (state.currentDate < "1926-02-06") {
      state = advanceOneWeek(data, state).state;
    }
    const csHolding = state.ventureBook.holdings.find(
      (h) => h.ventureID === "caribbean-sugar-1926"
    )!;
    expect(csHolding.closed).toBe(true);
    expect(csHolding.paidCents).toBe(350000);
    expect(csHolding.owingCents).toBe(0);
    expect(csHolding.feesCollectedCents).toBe(5500);

    // Step through 1928-03-03 -> accept Republic of Peru (Ruling R-3 carries open into Era 2 at Dec 1936 mark)
    while (state.currentDate < "1928-03-03") {
      state = advanceOneWeek(data, state).state;
    }
    state = decideVentureCircular(data, state, "peru-external-1928", true).state;

    // Step to Era 1 close (1936-12-26)
    while (!state.eraComplete) {
      state = advanceOneWeek(data, state).state;
    }
    expect(state.currentDate).toBe("1936-12-26");
    const csFinal = state.ventureBook.holdings.find(
      (h) => h.ventureID === "caribbean-sugar-1926"
    )!;
    const peruFinal = state.ventureBook.holdings.find(
      (h) => h.ventureID === "peru-external-1928"
    )!;
    expect(csFinal.settled).toBe(true);
    expect(csFinal.settledOutcomeCents).toBe(382000);
    expect(peruFinal.settled).toBe(false);
    expect(peruFinal.carriedForward).toBe(true);
    expect(peruFinal.standingValueCents).toBe(77000);

    // Venture Ledger returns rows ordered by closingDate and derives Settled in Cash accurately
    const ledgerRows = getVentureLedgerRowsInClosingOrder(
      data.ventureCatalog,
      state.ventureBook
    );
    expect(ledgerRows.length).toBe(2);
    expect(ledgerRows[0]?.record.id).toBe("caribbean-sugar-1926");
    expect(ledgerRows[1]?.record.id).toBe("peru-external-1928");
    const totals = getVentureLedgerTotals(state.ventureBook);
    // Settled in Cash = Caribbean ($55 fees + $3,820 outcome) + Peru ($65 fees only; mark pays $0)
    expect(totals.totalSettledInCashCents).toBe(5500 + 382000 + 6500);
  });
});
