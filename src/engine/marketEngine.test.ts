import { readFileSync } from "node:fs";
import { resolve } from "node:path";
import { describe, expect, it } from "vitest";
import { formatMoney, formatQuotation } from "./formatting";
import {
  BANKRUPTCY_WAGE_PRIORITY_CAP_CENTS,
  DEFAULT_BROKER_APPEARANCE,
  TRANS_LUX_PRICE_CENTS,
  WEEKLY_BROKER_SALARY_CENTS,
  advanceByStepMode,
  advanceOneWeek,
  applyBeginAgain,
  applyCarryOn,
  createEmptyBankruptcyState,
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
  GameState,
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

    let sawTransLuxBought = false;
    let sawCrashEvent = false;
    let sawEmpireDelisted = false;
    let sawDunmoreStockDiv = false;

    for (let step = 0; step < 573; step++) {
      const result = advanceOneWeek(data, state);
      expect(result.weeksStepped).toBe(1);
      state = result.state;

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
    let s: GameState = {
      ...bought.state,
      cashCents: 0,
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

    // The staged catalog carries no second copy of the retired syndicate,
    // and its remaining Era 1 circulars stand untouched.
    expect(
      ERA1_VENTURE_CATALOG.find((v) => v.id === "hudson-bridge-1926")
    ).toBeUndefined();
    expect(ERA1_VENTURE_CATALOG.length).toBeGreaterThan(0);
    expect(
      ERA1_VENTURE_CATALOG.find((v) => v.id === "caribbean-sugar-1926")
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
});
