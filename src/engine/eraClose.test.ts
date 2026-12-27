import { readFileSync } from "node:fs";
import { resolve } from "node:path";
import { describe, expect, it } from "vitest";
import {
  DEFAULT_BROKER_APPEARANCE,
  advanceOneWeek,
  applyBeginAgain,
  applyCarryOn,
  createNewGame,
  decideVentureCircular,
  ensureFullGameBooks,
  executeFirmTrade,
  getNetWorthCents,
  getPriceQuoteOnDate,
  indexCenturyData,
  placeKeyClientTrade,
  previewFirmTrade,
  settleWholeTransactionCents,
} from "./marketEngine";
import { houseCommissionOn } from "./commissions";
import { computeLegacyReport, recordBands } from "./eraClose";
import type {
  CompanyDescriptionsFile,
  EraClientRosterFile,
  EraCloseRecord,
  GameState,
  LoadedEraData,
  MarketPack,
  NewsDeck,
} from "./types";

/**
 * Step 5 — Era Close (register rows R12, R13, R16; Decisions 13,
 * 99, 101, 172). The Era Report Card freezes at each era's close
 * from the engine's own books; the Legacy Report reckons the
 * century at its close. Every figure asserted here is read a
 * second way — from the lifetime counters, from the ledger
 * entries themselves, from the raw pack files, or from a hand
 * recomputation — and the two readings must agree to the cent.
 */

function loadCenturyData(): LoadedEraData {
  const root = resolve(process.cwd(), "public/data");
  const read = (name: string) =>
    JSON.parse(readFileSync(resolve(root, name), "utf-8"));
  const eras = [1, 2, 3, 4, 5, 6, 7, 8, 9].map((era) => ({
    pack: read(`pack-trial-era${era}.json`) as MarketPack,
    news: read(`news-deck-trial-era${era}.json`) as NewsDeck,
    clientRoster: read(`era${era}-clients.json`) as EraClientRosterFile,
    ventureCatalog: read(`era${era}-ventures.json`),
  }));
  const descriptions = read(
    "company-descriptions-trial.json"
  ) as CompanyDescriptionsFile;
  return indexCenturyData(eras, descriptions);
}

function readRawPack(era: number): MarketPack {
  const root = resolve(process.cwd(), "public/data");
  return JSON.parse(
    readFileSync(resolve(root, `pack-trial-era${era}.json`), "utf-8")
  ) as MarketPack;
}

function readRawPackText(era: number): string {
  const root = resolve(process.cwd(), "public/data");
  return readFileSync(resolve(root, `pack-trial-era${era}.json`), "utf-8");
}

/** A save-shaped jump: move a state to a morning and let the save migration repair its date index, exactly as a resumed save would. */
function jumpTo(
  data: LoadedEraData,
  state: GameState,
  isoDate: string
): GameState {
  const clone = JSON.parse(JSON.stringify(state)) as GameState;
  clone.currentDate = isoDate;
  clone.dateIndex = 0;
  return ensureFullGameBooks(data, clone);
}

const centuryData = loadCenturyData();

function foundFirm(
  data: LoadedEraData,
  tier: "Classroom" | "Standard" | "Hardcore"
): GameState {
  return createNewGame(data, {
    firmName: "Close Test & Co.",
    tier,
    broker: DEFAULT_BROKER_APPEARANCE,
    assistantId: "mabel",
  });
}

describe("Stocks Dynasty Step 5 — Era Close (register rows R12, R13, R16)", () => {
  const data = centuryData;

  it(
    "freezes the Era 1 card at the changeover, every figure matching the engine's own ledger to the cent",
    () => {
      let s = foundFirm(data, "Standard");

      // One client trade at the founding, for a discretionary
      // client seated at the opening: the commission the card
      // must carry is recomputed here from the schedule itself.
      const foundingQuote = getPriceQuoteOnDate(
        data,
        "dunmore-telephone",
        s.currentDate
      )!;
      const expectedClientCommission = houseCommissionOn(
        foundingQuote.count,
        10,
        foundingQuote.unit,
        s.currentDate,
        100
      ).cents;
      expect(expectedClientCommission).toBeGreaterThan(0);
      const clientTrade = placeKeyClientTrade(
        data,
        s,
        "babe-ruff",
        "dunmore-telephone",
        "buy",
        10
      );
      expect(clientTrade.ok).toBe(true);
      s = clientTrade.state;

      const buy = executeFirmTrade(data, s, "dunmore-telephone", "buy", 100);
      expect(buy.ok).toBe(true);
      s = buy.state;

      // The run: hold to the boundary, sell forty shares in
      // January 1928 (the realized gain recomputed by hand from
      // the trade's own preview and the proportional basis rule),
      // and take the German municipal loan on its offering date.
      let expectedRealized = 0;
      let sold = false;
      let loanTaken = false;
      let record: EraCloseRecord | null = null;
      let guard = 0;
      while (record === null && guard < 700) {
        guard++;
        if (!sold && s.currentDate >= "1928-01-07") {
          const pos = s.holdings["dunmore-telephone"]!;
          const preview = previewFirmTrade(
            data,
            s,
            "dunmore-telephone",
            "sell",
            40
          );
          expect(preview.valid).toBe(true);
          const basisRemoved = Math.floor(
            (pos.totalCostBasisCents * 40 * 2 + pos.shares) /
              (pos.shares * 2)
          );
          expectedRealized +=
            preview.principalCents - preview.commissionCents - basisRemoved;
          const res = executeFirmTrade(
            data,
            s,
            "dunmore-telephone",
            "sell",
            40
          );
          expect(res.ok).toBe(true);
          s = res.state;
          sold = true;
        }
        if (!loanTaken && s.currentDate >= "1927-08-08") {
          const res = decideVentureCircular(
            data,
            s,
            "german-municipal-loan",
            true
          );
          expect(res.ok).toBe(true);
          s = res.state;
          loanTaken = true;
        }
        const step = advanceOneWeek(data, s);
        s = step.state;
        if (step.closedEraRecord) record = step.closedEraRecord;
      }

      expect(record).not.toBeNull();
      const card = record!;
      expect(card.era).toBe(1);
      expect(card.closedByJudgment).toBe(false);
      expect(card.judgmentDate).toBeNull();
      expect(card.openingDate).toBe("1926-01-02");
      expect(card.spanFirstDate).toBe("1926-01-02");
      expect(card.spanLastDate).toBe("1936-12-26");
      expect(card.closingDate).toBe("1937-01-02");
      expect(s.currentDate).toBe("1937-01-02");

      // The opening stands as founded.
      expect(card.openingCashCents).toBe(1400000);
      expect(card.openingHoldingsValueCents).toBe(0);
      expect(card.openingNetWorthCents).toBe(1400000);

      // The close reads the living state on the boundary morning,
      // and an independent reading from the raw Era 2 pack agrees:
      // cash, plus each holding at its raw first Era 2 price, plus
      // the open venture book at its standing mark.
      expect(card.closingCashCents).toBe(s.cashCents);
      expect(card.closingNetWorthCents).toBe(getNetWorthCents(data, s));
      const era2 = readRawPack(2);
      let rawSecurities = 0;
      for (const [companyID, pos] of Object.entries(s.holdings)) {
        if (pos.shares <= 0) continue;
        const series = era2.series.find((x) => x.companyID === companyID)!;
        const point = series.points.find(
          (p) =>
            p.date.year === 1937 && p.date.month === 1 && p.date.day === 2
        )!;
        rawSecurities += settleWholeTransactionCents(
          point.closeEighths,
          pos.shares,
          "eighths"
        );
      }
      expect(card.closingHoldingsValueCents).toBe(rawSecurities);
      expect(card.closingNetWorthCents).toBe(
        s.cashCents + rawSecurities + card.ventureStandingValueCents
      );

      // Dividends: the counter's delta, and the ledger's own
      // dividend entries summed, are the same figure.
      expect(card.dividendsReceivedCents).toBe(s.cumulativeDividendsCents);
      expect(card.dividendsReceivedCents).toBeGreaterThan(0);
      const ledgerDividends = s.history
        .filter((e) => e.category === "dividend")
        .reduce((sum, e) => sum + e.cashDeltaCents, 0);
      expect(card.dividendsReceivedCents).toBe(ledgerDividends);

      // Realized gains: the hand recomputation, and the counter.
      expect(card.realizedGainsCents).toBe(expectedRealized);
      expect(card.realizedGainsCents).toBe(s.cumulativeRealizedGainsCents);

      // Unrealized at the close: value over the book's own basis.
      const basisAtClose = Object.values(s.holdings).reduce(
        (sum, pos) => sum + pos.totalCostBasisCents,
        0
      );
      expect(card.unrealizedGainAtCloseCents).toBe(
        card.closingHoldingsValueCents - basisAtClose
      );

      // Client commissions: the schedule's figure for the one
      // trade, the firm counter, and the accounts' own sum agree.
      expect(card.clientCommissionsEarnedCents).toBe(
        expectedClientCommission
      );
      expect(card.clientCommissionsEarnedCents).toBe(
        s.cumulativeClientCommissionsCents
      );
      expect(card.clientCommissionsEarnedCents).toBe(
        s.clientBook.keyClients.reduce(
          (sum, kc) => sum + kc.commissionEarnedForFirmCents,
          0
        )
      );

      // The venture ledger's Era 1 account: the loan's closing
      // fees of $75.00, no outcome settled, and the book standing
      // open at its December 1936 mark of $2,000.00.
      expect(card.ventureFeesCollectedCents).toBe(7500);
      expect(card.ventureFeesCollectedCents).toBe(
        s.ventureBook.cumulativeFeesCollectedCents
      );
      expect(card.ventureOutcomesSettledCents).toBe(0);
      expect(card.ventureStandingValueCents).toBe(200000);

      // No judgment fell; the pooled book stands as the state reads it.
      expect(card.judgmentsInEra).toBe(0);
      expect(card.carryOnsInEra).toBe(0);
      expect(card.pooledAtOpen).toEqual({
        clientCount: 20,
        fundsCents: 600000,
        standing: 60,
      });
      expect(card.pooledAtClose.standing).toBe(s.clientBook.pooled.standing);

      // The trial packs carry no benchmark series: the card's
      // benchmark stands null, as the data supports.
      expect(card.benchmark).toBeNull();

      // The eras tile: Era 2's baseline seats from the same state
      // the card froze from, and the frozen record stands first in
      // the dynasty's account.
      expect(s.eraBaseline.era).toBe(2);
      expect(s.eraBaseline.openingDate).toBe("1937-01-02");
      expect(s.eraBaseline.netWorthCents).toBe(card.closingNetWorthCents);
      expect(s.eraCloseRecords.length).toBe(1);
      expect(s.eraCloseRecords[0]).toEqual(card);

      // The bands stand in Era 1's voice over Decision 101's
      // thresholds, restated here from the record's own figures.
      const bands = recordBands(card);
      const grownByQuarter =
        card.closingNetWorthCents * 4 >= card.openingNetWorthCents * 5;
      expect(bands.firm).toBe(
        grownByQuarter
          ? "Sound"
          : card.closingNetWorthCents >= card.openingNetWorthCents
            ? "Strained"
            : "Failing"
      );
      expect(bands.clientBook).toBe(
        card.pooledAtClose.standing >= 70
          ? "Strong"
          : card.pooledAtClose.standing >= 35
            ? "Fair"
            : "Weak"
      );
      expect(bands.innerCircle).toBe("Distant");
      expect(bands.house).toBe("Single Handed");
      expect(bands.dynasty).toBe("Unbroken");
    },
    60000
  );

  it("carries no benchmark on any trial pack, and reads a pack-carried series exactly where one stands", () => {
    // The independent scan: no trial pack file carries a
    // benchmark series in any form.
    for (let era = 1; era <= 9; era++) {
      expect(readRawPackText(era).includes("benchmarkSeries")).toBe(false);
      const pack = readRawPack(era);
      expect(pack.benchmarkSeries ?? null).toBeNull();
    }
    expect(data.benchmarkSeries ?? null).toBeNull();

    // Where a pack does carry a series, the card reads it: the
    // last level on or before each boundary morning, recomputed
    // here from the fixture's own points.
    const fixturePoints = [
      { date: "1926-01-02", levelHundredths: 10000 },
      { date: "1930-06-28", levelHundredths: 8000 },
      { date: "1937-01-02", levelHundredths: 15000 },
    ];
    const fixtureData: LoadedEraData = {
      ...data,
      benchmarkSeries: { name: "Fixture Index", points: fixturePoints },
    };
    let s = foundFirm(fixtureData, "Standard");
    s = jumpTo(fixtureData, s, "1936-12-26");
    const step = advanceOneWeek(fixtureData, s);
    const benchmark = step.closedEraRecord?.benchmark;
    expect(benchmark).not.toBeNull();
    const lastOnOrBefore = (iso: string) =>
      fixturePoints
        .filter((p) => p.date <= iso)
        .sort((a, b) => a.date.localeCompare(b.date))
        .pop()!.levelHundredths;
    expect(benchmark!.openingLevelHundredths).toBe(
      lastOnOrBefore(step.closedEraRecord!.openingDate)
    );
    expect(benchmark!.closingLevelHundredths).toBe(
      lastOnOrBefore(step.closedEraRecord!.closingDate)
    );
    expect(benchmark).toEqual({
      name: "Fixture Index",
      openingLevelHundredths: 10000,
      closingLevelHundredths: 15000,
    });
  });

  it(
    "produces the Legacy Report at the century's close, the era figures summing to the century figures",
    async () => {
      let state = foundFirm(data, "Classroom");
      const basket = [
        "apex-lakes-railway",
        "broadmoor-textile-mills",
        "cascade-copper-mining",
        "dunmore-telephone",
        "empire-grain-milling",
        "harborlight-brewing",
        "lakeshore-chemical",
        "meridian-rubber-tire",
      ];
      for (const id of basket) {
        const res = executeFirmTrade(data, state, id, "buy", 25);
        expect(res.ok).toBe(true);
        state = res.state;
      }

      let steps = 0;
      let gmlTaken = false;
      let ylTaken = false;
      while (!state.eraComplete && steps < 6000) {
        const result = advanceOneWeek(data, state);
        state = result.state;
        steps++;
        if (steps % 50 === 0) {
          await new Promise((r) => setTimeout(r, 0));
        }
        expect(state.bankruptcy.pendingJudgment).toBeNull();
        if (!gmlTaken && state.currentDate >= "1927-08-08") {
          const res = decideVentureCircular(
            data,
            state,
            "german-municipal-loan",
            true
          );
          expect(res.ok).toBe(true);
          state = res.state;
          gmlTaken = true;
        }
        if (!ylTaken && state.currentDate >= "1930-06-12") {
          const res = decideVentureCircular(data, state, "young-loan", true);
          expect(res.ok).toBe(true);
          state = res.state;
          ylTaken = true;
        }
      }
      expect(steps).toBe(5269);
      expect(state.currentDate).toBe("2026-12-26");
      expect(state.eraComplete).toBe(true);

      // Nine cards stand frozen, one per era, tiling exactly.
      const records = state.eraCloseRecords;
      expect(records.length).toBe(9);
      expect(records.map((r) => r.era)).toEqual([1, 2, 3, 4, 5, 6, 7, 8, 9]);
      expect(records[0]!.openingNetWorthCents).toBe(2500000);
      for (let i = 1; i < records.length; i++) {
        expect(records[i]!.openingNetWorthCents).toBe(
          records[i - 1]!.closingNetWorthCents
        );
      }
      expect(records[8]!.closingNetWorthCents).toBe(
        getNetWorthCents(data, state)
      );
      for (const r of records) {
        expect(r.benchmark).toBeNull();
        expect(r.judgmentsInEra).toBe(0);
      }

      // The era sums are the engine's lifetime counters.
      const sum = (pick: (r: EraCloseRecord) => number) =>
        records.reduce((total, r) => total + pick(r), 0);
      expect(sum((r) => r.dividendsReceivedCents)).toBe(
        state.cumulativeDividendsCents
      );
      expect(sum((r) => r.realizedGainsCents)).toBe(
        state.cumulativeRealizedGainsCents
      );
      expect(sum((r) => r.clientCommissionsEarnedCents)).toBe(
        state.cumulativeClientCommissionsCents
      );
      expect(sum((r) => r.ventureFeesCollectedCents)).toBe(
        state.ventureBook.cumulativeFeesCollectedCents
      );
      expect(sum((r) => r.ventureOutcomesSettledCents)).toBe(
        state.ventureBook.cumulativeOutcomesSettledCents
      );

      // The Legacy Report reckons the same figures.
      const legacy = computeLegacyReport(data, state);
      expect(legacy).not.toBeNull();
      expect(legacy!.erasClosedCount).toBe(9);
      expect(legacy!.openingNetWorthCents).toBe(2500000);
      expect(legacy!.closingNetWorthCents).toBe(
        getNetWorthCents(data, state)
      );
      expect(legacy!.dividendsReceivedCents).toBe(
        state.cumulativeDividendsCents
      );
      expect(legacy!.realizedGainsCents).toBe(
        state.cumulativeRealizedGainsCents
      );
      expect(legacy!.clientCommissionsEarnedCents).toBe(
        state.cumulativeClientCommissionsCents
      );
      expect(legacy!.ventureFeesCollectedCents).toBe(
        state.ventureBook.cumulativeFeesCollectedCents
      );
      expect(legacy!.ventureOutcomesSettledCents).toBe(
        state.ventureBook.cumulativeOutcomesSettledCents
      );
      expect(legacy!.judgmentsTotal).toBe(0);
      expect(legacy!.fallsSurvived).toBe(0);
      expect(legacy!.booksClosedByJudgment).toBe(0);

      // Era 9's vocabulary over the century's figures: the
      // Dynasty and House words stand certain on this record; the
      // Firm's word is restated from the figures themselves.
      expect(legacy!.bands.dynasty).toBe("Standing at the Century's Close");
      expect(legacy!.bands.house).toBe("One Desk at the Kitchen Table");
      expect(legacy!.bands.innerCircle).toBe("No Answer");
      const grownByQuarter =
        legacy!.closingNetWorthCents * 4 >= legacy!.openingNetWorthCents * 5;
      expect(legacy!.bands.firm).toBe(
        grownByQuarter
          ? "Out the Other Side, and Larger"
          : legacy!.closingNetWorthCents >= legacy!.openingNetWorthCents
            ? "Holding From Home"
            : "Caught in the Fall"
      );

      // The venture book's final standings carry both German
      // records in their settled forms (Decisions 181 and 182).
      const gml = legacy!.ventureStandings.find(
        (v) => v.ventureID === "german-municipal-loan"
      )!;
      expect(gml.standingLine).toBe("Standing open at $3,750.00.");
      const yl = legacy!.ventureStandings.find(
        (v) => v.ventureID === "young-loan"
      )!;
      expect(yl.standingLine).toBe(
        "Closed at its carried mark of $4,250.00. No fee was taken and no cash was booked at the closing."
      );

      // The assistant's line (Step 13 — Character Life;
      // Decision 172): the founding assistant departed at Era
      // 1's close, and the ninth of the line stands at the desk
      // at the close, under the title the 2026 keying gives her.
      expect(legacy!.assistantName).toBe(
        state.characters.assistant.customization.displayName
      );
      expect(legacy!.assistantName).not.toBe("Mabel Finch");
      expect(legacy!.assistantRoleTitle).toBe(
        "Senior Research Analyst and Machine Coordinator"
      );
    },
    600000
  );

  it("gives the Bankruptcy Road's two mid-era treatments: Carry On keeps the era running and counts the fall; Begin Again closes the era at the judgment and carries the record into the new book", () => {
    // Carry On: a small book, a drained drawer, three settlements
    // to the judgment (the Step 1 pattern), then the road taken.
    const bought = executeFirmTrade(
      data,
      foundFirm(data, "Standard"),
      "harborlight-brewing",
      "buy",
      1
    );
    expect(bought.ok).toBe(true);
    let s: GameState = { ...bought.state, cashCents: 0 };
    s = advanceOneWeek(data, s).state;
    s = advanceOneWeek(data, s).state;
    s = advanceOneWeek(data, s).state;
    expect(s.bankruptcy.pendingJudgment).not.toBeNull();
    expect(s.bankruptcy.pendingJudgment?.closesFirm).toBe(false);

    const carried = applyCarryOn(data, s);
    expect(carried.ok).toBe(true);
    s = jumpTo(data, carried.state, "1936-12-26");
    const step = advanceOneWeek(data, s);
    const card = step.closedEraRecord;
    expect(card).not.toBeNull();
    expect(card!.era).toBe(1);
    expect(card!.closedByJudgment).toBe(false);
    expect(card!.judgmentsInEra).toBe(1);
    expect(card!.carryOnsInEra).toBe(1);
    expect(recordBands(card!).dynasty).toBe("Once Fallen");
    expect(card!.closingNetWorthCents).toBe(
      getNetWorthCents(data, step.state)
    );

    // Begin Again on a closing judgment: an empty firm, judged at
    // the second unpayable settlement (Decision 255's terminus).
    let e: GameState = { ...foundFirm(data, "Standard"), cashCents: 500 };
    e = advanceOneWeek(data, e).state;
    e = advanceOneWeek(data, e).state;
    const judgment = e.bankruptcy.pendingJudgment;
    expect(judgment).not.toBeNull();
    expect(judgment?.closesFirm).toBe(true);

    const fresh = applyBeginAgain(data, e);
    expect(fresh).not.toBeNull();
    expect(fresh!.currentDate).toBe("1926-01-02");
    expect(fresh!.eraCloseRecords.length).toBe(1);
    const closed = fresh!.eraCloseRecords[0]!;
    expect(closed.era).toBe(1);
    expect(closed.closedByJudgment).toBe(true);
    expect(closed.judgmentDate).toBe(judgment!.judgedOn);
    expect(closed.closingDate).toBe(judgment!.judgedOn);
    expect(closed.judgmentsInEra).toBe(1);
    expect(closed.openingNetWorthCents).toBe(1400000);
    expect(closed.closingNetWorthCents).toBe(0);
    expect(recordBands(closed).dynasty).toBe("Once Fallen");
    expect(recordBands(closed).firm).toBe("Failing");
    // The new book's baseline seats at the checkpoint entire, and
    // the dynasty's account — the frozen record — stands in it.
    expect(fresh!.eraBaseline.era).toBe(1);
    expect(fresh!.eraBaseline.openingDate).toBe("1926-01-02");
    expect(fresh!.eraBaseline.netWorthCents).toBe(1400000);
  });

  it("seats a pre-Step-5 save fresh at its standing morning, with the venture totals read from the standing holdings", () => {
    let s = foundFirm(data, "Standard");
    // Take the loan and step past its closing, so the venture
    // book carries a landed fee the totals must seat from.
    let guard = 0;
    while (s.currentDate < "1927-10-02" && guard < 120) {
      guard++;
      if (s.currentDate >= "1927-08-08") {
        const holding = s.ventureBook.holdings.find(
          (h) => h.ventureID === "german-municipal-loan"
        );
        if (!holding) {
          const res = decideVentureCircular(
            data,
            s,
            "german-municipal-loan",
            true
          );
          expect(res.ok).toBe(true);
          s = res.state;
        }
      }
      s = advanceOneWeek(data, s).state;
    }
    expect(s.ventureBook.cumulativeFeesCollectedCents).toBe(7500);

    // The pre-Step-5 shape: the new fields struck from the save.
    const raw = JSON.parse(JSON.stringify(s)) as Record<string, unknown>;
    delete raw.cumulativeRealizedGainsCents;
    delete raw.eraBaseline;
    delete raw.eraCloseRecords;
    const rawBook = raw.ventureBook as Record<string, unknown>;
    delete rawBook.cumulativeFeesCollectedCents;
    delete rawBook.cumulativeOutcomesSettledCents;

    const migrated = ensureFullGameBooks(data, raw as unknown as GameState);
    expect(migrated.cumulativeRealizedGainsCents).toBe(0);
    expect(migrated.eraCloseRecords).toEqual([]);
    expect(migrated.ventureBook.cumulativeFeesCollectedCents).toBe(7500);
    expect(migrated.ventureBook.cumulativeOutcomesSettledCents).toBe(0);
    // The baseline seats at the save's own morning from the
    // living state — nothing invented behind it.
    expect(migrated.eraBaseline.era).toBe(1);
    expect(migrated.eraBaseline.openingDate).toBe(s.currentDate);
    expect(migrated.eraBaseline.netWorthCents).toBe(
      getNetWorthCents(data, migrated)
    );
    expect(migrated.eraBaseline.cashCents).toBe(migrated.cashCents);
    expect(migrated.eraBaseline.ventureFeesCollectedCents).toBe(7500);
  });
});
