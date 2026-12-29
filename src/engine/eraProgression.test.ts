import { readFileSync } from "node:fs";
import { resolve } from "node:path";
import { describe, expect, it } from "vitest";
import {
  DEFAULT_BROKER_APPEARANCE,
  advanceOneWeek,
  applyBeginAgain,
  applyCarryOn,
  confirmCharacterChangeover,
  createNewGame,
  decideVentureCircular,
  ensureFullGameBooks,
  executeFirmTrade,
  getCompanyDescriptionOnDate,
  getCompanyNameOnDate,
  getPriceOnDate,
  getPriceQuoteOnDate,
  getPublishedNews,
  indexCenturyData,
  previewFirmTrade,
} from "./marketEngine";
import { houseCommissionOn, scheduledCommissionCents, wireChargeCentsOn } from "./commissions";
import {
  formatQuotationOnDate,
  unitInForceOn,
} from "./formatting";
import { settleWholeTransactionCents } from "./marketEngine";
import type {
  CompanyDescriptionsFile,
  EraClientRosterFile,
  GameState,
  LoadedEraData,
  MarketPack,
  NewsDeck,
} from "./types";

/**
 * Step 4 — Era Progression (register row R11; Decisions 253, 257,
 * 181, 182, 92, 133, 146, 156, 168). The nine Invented Century
 * packs chain into one century: the loader, the changeovers, the
 * quotation-unit and commission transitions, and the founding
 * selection standing. Every figure asserted here was read from
 * the packs themselves or derived by hand from the researched
 * commission schedule the Flutter build carries (orders.dart,
 * Jones (2002) Appendix A as transcribed December 8, 2026).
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

/** A save-shaped jump: move a state to a morning and let the save migration repair its date index, exactly as a resumed save would. */
function jumpTo(state: GameState, isoDate: string): GameState {
  const clone = JSON.parse(JSON.stringify(state)) as GameState;
  clone.currentDate = isoDate;
  clone.dateIndex = 0;
  return ensureFullGameBooks(centuryData, clone);
}

const centuryData = loadCenturyData();

describe("Stocks Dynasty Step 4 — Era Progression (register row R11)", () => {
  const data = centuryData;

  it("chains all nine packs into one century of 5,270 Saturdays with contiguous era segments", () => {
    expect(data.eraSegments.length).toBe(9);
    expect(data.eraSegments.map((s) => s.era)).toEqual([1, 2, 3, 4, 5, 6, 7, 8, 9]);
    expect(data.eraSegments.map((s) => s.priceUnit)).toEqual([
      "eighths",
      "eighths",
      "eighths",
      "eighths",
      "eighths",
      "eighths",
      "sixteenths",
      "cents",
      "cents",
    ]);
    expect(data.dates.length).toBe(5270);
    expect(data.dates[0]).toBe("1926-01-02");
    expect(data.dates[data.dates.length - 1]).toBe("2026-12-26");
    // The segments tile the date chain with no gap and no overlap:
    // each era opens on the Saturday after the last one closed, so
    // no pack's opening morning is ever skipped (the M-1 lesson).
    for (let i = 0; i < data.eraSegments.length; i++) {
      const seg = data.eraSegments[i]!;
      const firstIdx = data.dates.indexOf(seg.firstDate);
      const lastIdx = data.dates.indexOf(seg.lastDate);
      expect(firstIdx).toBeGreaterThanOrEqual(0);
      expect(lastIdx).toBeGreaterThan(firstIdx);
      if (i > 0) {
        expect(firstIdx).toBe(data.dates.indexOf(data.eraSegments[i - 1]!.lastDate) + 1);
      }
    }
  });

  it("keeps era truth at the seams: no price, headline, or description from after the current morning is readable", () => {
    // A company that first lists inside Era 2 has no price on
    // Era 1's closing morning, and its own pack's price on its
    // listing morning.
    expect(getPriceOnDate(data, "consolidated-carbon-chemical", "1936-12-26")).toBeNull();
    expect(getPriceOnDate(data, "consolidated-carbon-chemical", "1937-01-02")).toBeNull();
    const era2 = readRawPack(2);
    const cccSeries = era2.series.find((s) => s.companyID === "consolidated-carbon-chemical");
    const firstPoint = cccSeries?.points.find(
      (p) => `${p.date.year}-${String(p.date.month).padStart(2, "0")}-${String(p.date.day).padStart(2, "0")}` === "1937-04-03"
    );
    expect(firstPoint).toBeDefined();
    expect(getPriceOnDate(data, "consolidated-carbon-chemical", "1937-04-03")).toBe(
      firstPoint!.closeEighths
    );

    // No Era 2 headline stands in the paper at Era 1's close; the
    // incoming deck's earliest later item appears on its own date.
    const root = resolve(process.cwd(), "public/data");
    const era2Deck = JSON.parse(
      readFileSync(resolve(root, "news-deck-trial-era2.json"), "utf-8")
    ) as NewsDeck;
    const laterItems = era2Deck.items
      .map((item) => ({
        item,
        iso: `${item.date.year}-${String(item.date.month).padStart(2, "0")}-${String(item.date.day).padStart(2, "0")}`,
      }))
      .filter((x) => x.iso > "1936-12-26")
      .sort((a, b) => a.iso.localeCompare(b.iso));
    const earliest = laterItems[0]!;
    const atEra1Close = getPublishedNews(data, "1936-12-26");
    expect(atEra1Close.every((n) => n.isoDate <= "1936-12-26")).toBe(true);
    expect(atEra1Close.some((n) => n.headline === earliest.item.headline)).toBe(false);
    expect(
      getPublishedNews(data, earliest.iso).some(
        (n) => n.headline === earliest.item.headline
      )
    ).toBe(true);

    // A company description is not readable before the listing it
    // belongs to: MCK Records lists June 19, 2010.
    expect(getCompanyDescriptionOnDate(data, "mck-records", "2010-06-12")).toBeNull();
    expect(getCompanyDescriptionOnDate(data, "mck-records", "2010-06-19")).not.toBeNull();
    expect(getPriceOnDate(data, "mck-records", "2010-06-12")).toBeNull();
    expect(getPriceOnDate(data, "mck-records", "2010-06-19")).toBe(2600);

    // A name change reads through its dated action at the seam it
    // stands on: Ironclad Steel becomes Ironclad Industries at
    // the Era 4 / Era 5 boundary (action dated January 2, 1975).
    expect(getCompanyNameOnDate(data, "ironclad-steel", "1974-12-28")).toBe(
      "Ironclad Steel Corporation"
    );
    expect(getCompanyNameOnDate(data, "ironclad-steel", "1975-01-04")).toBe(
      "Ironclad Industries, Inc."
    );
  });

  it("crosses every changeover on the incoming pack's own opening morning, carrying the books entire", () => {
    let base = createNewGame(data, {
      firmName: "Seam House",
      tier: "Classroom",
      broker: DEFAULT_BROKER_APPEARANCE,
      assistantId: "mabel",
    });
    const buy = executeFirmTrade(data, base, "dunmore-telephone", "buy", 10);
    expect(buy.ok).toBe(true);
    base = buy.state;
    const baseClientIds = base.clientBook.keyClients.map((c) => c.id).sort();

    for (let era = 1; era <= 8; era++) {
      const closing = data.eraSegments[era - 1]!;
      const opening = data.eraSegments[era]!;
      const atClose = jumpTo(base, closing.lastDate);
      const holdingBefore = atClose.holdings["dunmore-telephone"];
      expect(holdingBefore?.shares).toBeGreaterThan(0);
      const result = advanceOneWeek(data, atClose);
      expect(result.enteredEra).toBe(era + 1);
      expect(result.state.currentDate).toBe(opening.firstDate);
      // The holding crosses untouched in cost basis: the seam
      // itself neither trades nor revalues the house book.
      const holdingAfter = result.state.holdings["dunmore-telephone"];
      expect(holdingAfter?.totalCostBasisCents).toBe(
        holdingBefore?.totalCostBasisCents
      );
      // No client account vanishes at the seam (Decision 90's
      // preservation): every account standing at the close still
      // stands on the new era's opening morning.
      const idsAfter = result.state.clientBook.keyClients
        .map((c) => c.id)
        .sort();
      for (const id of baseClientIds) {
        expect(idsAfter).toContain(id);
      }
      // The incoming pack's first morning prices from its own
      // series: a carried company's quote on the opening morning
      // is the incoming pack's own first point for that company.
      const rawNext = readRawPack(era + 1);
      const series = rawNext.series.find((s) => s.companyID === "dunmore-telephone");
      const firstPoint = series?.points.find(
        (p) =>
          `${p.date.year}-${String(p.date.month).padStart(2, "0")}-${String(p.date.day).padStart(2, "0")}` ===
          opening.firstDate
      );
      expect(firstPoint).toBeDefined();
      expect(getPriceOnDate(data, "dunmore-telephone", opening.firstDate)).toBe(
        firstPoint!.closeEighths
      );
    }
  });

  it("lands the quotation-unit transitions on their dates in display and settlement", () => {
    expect(unitInForceOn("1997-06-23")).toBe("eighths");
    expect(unitInForceOn("1997-06-24")).toBe("sixteenths");
    expect(unitInForceOn("2001-01-28")).toBe("sixteenths");
    expect(unitInForceOn("2001-01-29")).toBe("cents");

    // An Era 6 count in eighths displays in sixteenths after the
    // 1997 line: 339 eighths is 42 3/8 in either dress.
    expect(formatQuotationOnDate(339, "eighths", "1997-06-28", true)).toBe("$42⅜");
    // An odd sixteenth after decimalization renders its exact
    // decimal value, never a rounded cent figure.
    expect(formatQuotationOnDate(3813, "sixteenths", "2001-02-03", true)).toBe(
      "$238.3125"
    );
    // Before the line, the same count reads in its own unit.
    expect(formatQuotationOnDate(3813, "sixteenths", "2001-01-27", false)).toBe(
      "238 5/16"
    );

    // Settlement follows the segment the morning stands in: an
    // Era 7 trade settles its principal in sixteenths.
    let state = createNewGame(data, {
      firmName: "Unit House",
      tier: "Classroom",
      broker: DEFAULT_BROKER_APPEARANCE,
      assistantId: "elias",
    });
    state = jumpTo(state, "2000-06-03");
    const quote = getPriceQuoteOnDate(data, "dunmore-telephone", "2000-06-03");
    expect(quote?.unit).toBe("sixteenths");
    const preview = previewFirmTrade(data, state, "dunmore-telephone", "buy", 10);
    expect(preview.valid).toBe(true);
    expect(preview.principalCents).toBe(
      settleWholeTransactionCents(quote!.count, 10, "sixteenths")
    );
  });

  it("lands the commission evolution on its dates: the researched fixed schedule, the 1972 money basis, and negotiated rates from May 1, 1975", () => {
    // The 1924 revision, in force at the founding: $86.00 stock,
    // 100 shares — 12.5 cents fixed plus one tenth of one percent
    // of the amount, rounded down to the schedule's quarter:
    // $20.00 the round lot (derived by hand from the schedule).
    expect(scheduledCommissionCents(688, 100, "eighths", "1926-01-02")).toBe(2000);
    // The 1938 revision: $50.00 stock, 100 shares — $13.00 fixed
    // plus one tenth of one percent: $18.00.
    expect(scheduledCommissionCents(400, 100, "eighths", "1938-06-04")).toBe(1800);
    // The 1972 money basis: a $30,000 multiple round-lot order
    // (1,000 shares at $30.00) is charged on its amount in the
    // $30,000 money band plus the per-lot fees: $322.00.
    expect(scheduledCommissionCents(240, 1000, "eighths", "1972-06-03")).toBe(32200);
    // Before May 1, 1975 the house charges the schedule itself,
    // whatever standing it names: the negotiated flag stands down.
    const before = houseCommissionOn(240, 100, "eighths", "1975-04-26", 50);
    expect(before.negotiated).toBe(false);
    expect(before.cents).toBe(
      scheduledCommissionCents(240, 100, "eighths", "1975-04-26")
    );
    // From May 1, 1975 the rate card is the 1974 form read
    // negotiated: at 100 the card itself ($53.90 on $30.00 stock,
    // 100 shares, with the 1973 uplift), at 50 half of it,
    // settled round-half-up.
    const card = houseCommissionOn(240, 100, "eighths", "1975-06-07", 100);
    expect(card.negotiated).toBe(true);
    expect(card.cents).toBe(5390);
    const half = houseCommissionOn(240, 100, "eighths", "1975-06-07", 50);
    expect(half.cents).toBe(2695);
    // The standing clamps inside its documented range (Decision
    // 133, both ends TUNING): a named 10 reads as the 40 floor.
    const floored = houseCommissionOn(240, 100, "eighths", "1975-06-07", 10);
    expect(floored.cents).toBe(
      houseCommissionOn(240, 100, "eighths", "1975-06-07", 40).cents
    );
  });

  it("keys the wire charge on its settled dates ahead of the wire form (Decisions 146, 156, 168)", () => {
    expect(wireChargeCentsOn("1996-01-31")).toBeNull();
    expect(wireChargeCentsOn("1996-02-01")).toBe(1495);
    expect(wireChargeCentsOn("2003-12-31")).toBe(1495);
    expect(wireChargeCentsOn("2004-01-01")).toBe(999);
    expect(wireChargeCentsOn("2017-03-02")).toBe(999);
    expect(wireChargeCentsOn("2017-03-03")).toBe(495);
    expect(wireChargeCentsOn("2019-10-06")).toBe(495);
    expect(wireChargeCentsOn("2019-10-07")).toBe(0);
    expect(wireChargeCentsOn("2026-12-26")).toBe(0);
  });

  it("carries the two loan records on their settled standings: the German municipal loan open at $3,750 (Decision 182), the Young Loan closed at its carried mark with no cash booked (Decision 181)", () => {
    let state = createNewGame(data, {
      firmName: "Loan House",
      tier: "Classroom",
      broker: DEFAULT_BROKER_APPEARANCE,
      assistantId: "clara",
    });
    while (state.currentDate < "1927-08-08") {
      state = advanceOneWeek(data, state).state;
    }
    const gml = decideVentureCircular(data, state, "german-municipal-loan", true);
    expect(gml.ok).toBe(true);
    state = gml.state;
    while (state.currentDate < "1930-06-12") {
      state = advanceOneWeek(data, state).state;
    }
    const yl = decideVentureCircular(data, state, "young-loan", true);
    expect(yl.ok).toBe(true);
    state = yl.state;

    // After the municipal loan's last dated stage (March 31,
    // 1963) it stands carried into the next era at $3,750,
    // open, not closed — Decision 182's final standing.
    state = jumpTo(state, "1963-04-06");
    state = advanceOneWeek(data, state).state;
    const gmlHolding = state.ventureBook.holdings.find(
      (h) => h.ventureID === "german-municipal-loan"
    )!;
    expect(gmlHolding.settled).toBe(false);
    expect(gmlHolding.standingValueCents).toBe(375000);
    expect(gmlHolding.carriedForward).toBe(true);
    expect(gmlHolding.feesCollectedCents).toBe(7500);

    // At Era 9's opening the Young Loan's record closes at its
    // carried mark of $4,250: settled, with no outcome cash and
    // no fee taken at the closing — Decision 181.
    state = jumpTo(state, "2019-12-28");
    state = advanceOneWeek(data, state).state;
    expect(state.currentDate).toBe("2020-01-04");
    const ylHolding = state.ventureBook.holdings.find(
      (h) => h.ventureID === "young-loan"
    )!;
    expect(ylHolding.settled).toBe(true);
    expect(ylHolding.standingValueCents).toBe(425000);
    expect(ylHolding.settledOutcomeCents).toBe(0);
    expect(ylHolding.feesCollectedCents).toBe(6000);
    // The municipal loan still stands open beside it.
    const gmlAtEra9 = state.ventureBook.holdings.find(
      (h) => h.ventureID === "german-municipal-loan"
    )!;
    expect(gmlAtEra9.settled).toBe(false);
    expect(gmlAtEra9.standingValueCents).toBe(375000);
  });

  it("funds a checkpoint book from its own era alone: no 1926 wire lands in a 1937 book (bug sweep, Dec 28, 2026)", () => {
    // A book opened at Era 2's checkpoint seats the standing
    // faces of that morning. Henry Fjord stands among them — and
    // his only scheduled wire is dated 1926-03-06, eleven years
    // before the book opened. Before the fix the seating gathered
    // every wire dated on or before the joining, so his account
    // opened with $10,000 of 1926 money and a funding entry
    // predating the book itself.
    const fresh = createNewGame(data, {
      firmName: "Checkpoint Wire House",
      tier: "Standard",
      broker: DEFAULT_BROKER_APPEARANCE,
      assistantId: "mabel",
      openingDate: "1937-01-02",
    });
    const fjord = fresh.clientBook.keyClients.find(
      (c) => c.id === "henry-fjord"
    );
    expect(fjord).toBeDefined();
    expect(fjord!.cashCents).toBe(0);
    expect(
      fjord!.history.every((e) => e.date >= "1937-01-02")
    ).toBe(true);

    // The founding morning's own wires still land at a founding:
    // Babe Ruff's opening wire is dated the founding morning
    // itself, and her account opens funded by it.
    const founded = createNewGame(data, {
      firmName: "Founding Wire House",
      tier: "Standard",
      broker: DEFAULT_BROKER_APPEARANCE,
      assistantId: "mabel",
    });
    const ruff = founded.clientBook.keyClients.find(
      (c) => c.id === "babe-ruff"
    );
    expect(ruff).toBeDefined();
    expect(ruff!.cashCents).toBe(600000);
  });

  it("opens a Begin Again book at the current era's checkpoint and carries the founding selection standing", () => {
    let state = createNewGame(data, {
      firmName: "Checkpoint House",
      tier: "Standard",
      broker: DEFAULT_BROKER_APPEARANCE,
      assistantId: "mabel",
      dataSetId: "invented-century",
    });
    expect(state.dataSetId).toBe("invented-century");
    expect(state.commissionRatePercent).toBe(100);
    state = jumpTo(state, "1975-01-04");
    const closed = JSON.parse(JSON.stringify(state)) as GameState;
    closed.bankruptcy = { ...closed.bankruptcy, closed: true };
    const fresh = applyBeginAgain(data, closed);
    expect(fresh).not.toBeNull();
    expect(fresh!.currentDate).toBe("1975-01-04");
    expect(fresh!.clientBook.era).toBe(5);
    expect(fresh!.dataSetId).toBe("invented-century");
    expect(fresh!.firmName).toBe("Checkpoint House");

    // A pre-Step-4 save, carrying neither the selection nor the
    // negotiated standing, takes both defaults and has its date
    // index repaired onto its own morning.
    const legacy = JSON.parse(JSON.stringify(state)) as GameState;
    delete (legacy as Partial<GameState>).dataSetId;
    delete (legacy as Partial<GameState>).commissionRatePercent;
    legacy.dateIndex = 0;
    const repaired = ensureFullGameBooks(data, legacy);
    expect(repaired.dataSetId).toBe("invented-century");
    expect(repaired.commissionRatePercent).toBe(100);
    expect(data.dates[repaired.dateIndex]).toBe(repaired.currentDate);
  });

  it(
    "traverses the full century on the trial packs: 5,269 weekly steps across all eight changeovers, the passive firm never meeting the Bankruptcy Road",
    async () => {
      let state = createNewGame(data, {
        firmName: "Century House",
        tier: "Classroom",
        broker: DEFAULT_BROKER_APPEARANCE,
        assistantId: "mabel",
      });
      // The proof's fixture, stated plainly: at the founding the
      // firm buys 25 shares of each of the eight companies listed
      // on the founding board and holds them untouched for the
      // century; it takes the two carried loan participations on
      // their offering dates. It trades at no other time. The
      // passive firm passes through cash-poor stretches — the
      // Depression trough and the 1940s — where a salary or a
      // month of rent stands owing for a time; the Bankruptcy
      // Road is never met, because a settlement is unpayable
      // only when the firm holds nothing left to settle with
      // (Decision 255), and the basket at sacrifice prices covers
      // what is owed at every settlement of the century. Every
      // salary is in the end paid: the cumulative line below is
      // the whole century's payroll, to the cent.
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

      const enteredEras: Array<{ era: number; on: string }> = [];
      let steps = 0;
      let gmlTaken = false;
      let ylTaken = false;
      while (!state.eraComplete && steps < 6000) {
        const result = advanceOneWeek(data, state);
        state = result.state;
        steps++;
        // The century run is long; yield to the event loop as it
        // goes so the test worker stays responsive throughout.
        if (steps % 50 === 0) {
          await new Promise((r) => setTimeout(r, 0));
        }
        if (result.enteredEra !== null) {
          enteredEras.push({ era: result.enteredEra, on: state.currentDate });
        }
        expect(state.bankruptcy.pendingJudgment).toBeNull();
        if (!gmlTaken && state.currentDate >= "1927-08-08") {
          const res = decideVentureCircular(data, state, "german-municipal-loan", true);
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
      // The century's salary bill on the keyed wage line
      // (Gregory's ruling, Dec 28, 2026): $10.00 a week in
      // Era 1, stepping between the research's anchors at the
      // era openings, $50.00 from 1952, and the cap-line
      // keyings past it — the sum below is that line read over
      // the run's own 5,269 stepped mornings, computed from
      // the table itself, not from the flat $10 the line
      // replaced (5,269 × $10.00 stood here before the ruling).
      expect(state.cumulativeSalariesPaidCents).toBe(164816760);
      expect(state.bankruptcy.payrollOwedCents).toBe(0);
      expect(enteredEras.map((e) => e.era)).toEqual([2, 3, 4, 5, 6, 7, 8, 9]);
      expect(enteredEras.map((e) => e.on)).toEqual(
        data.eraSegments.slice(1).map((s) => s.firstDate)
      );

      // The carried loans at the century's close (Decisions 181
      // and 182, proven end to end).
      const gml = state.ventureBook.holdings.find(
        (h) => h.ventureID === "german-municipal-loan"
      )!;
      expect(gml.settled).toBe(false);
      expect(gml.standingValueCents).toBe(375000);
      expect(gml.carriedForward).toBe(true);
      const yl = state.ventureBook.holdings.find(
        (h) => h.ventureID === "young-loan"
      )!;
      expect(yl.settled).toBe(true);
      expect(yl.standingValueCents).toBe(425000);
      expect(yl.settledOutcomeCents).toBe(0);
    },
    600000
  );

  it(
    "walks the widened roads on weekly steps: succession fires at the first era turn, and a mid-century save restores whole (bug sweep, Dec 28, 2026)",
    async () => {
      let state = createNewGame(data, {
        firmName: "Widened Road House",
        tier: "Classroom",
        broker: DEFAULT_BROKER_APPEARANCE,
        assistantId: "mabel",
      });
      const basket = executeFirmTrade(
        data,
        state,
        "dunmore-telephone",
        "buy",
        25
      );
      expect(basket.ok).toBe(true);
      state = basket.state;
      // The road's firm is funded to walk it (the fixture's
      // own seating, stated): on the keyed wage line
      // (Gregory's ruling, Dec 28, 2026) the Classroom purse
      // alone no longer carries a one-name firm to 1950 —
      // the payroll of the Era 2 years at $26.92 a week runs
      // past it in the autumn of 1949, and the firm is judged
      // on the road the walk means to survey. The walk's
      // subjects are the succession and the save, not the
      // purse, so the purse is seated deep enough to reach
      // them.
      state = { ...state, cashCents: 5_000_000 };

      // Weekly steps to Era 3's opening morning. At the first
      // era turn the house's succession fires: the changeover
      // stands in the character book, the departed assistant is
      // recorded, and her successor stands seated — confirmed
      // here as the player confirms it, so the road can walk on.
      let successionFired = false;
      let steps = 0;
      while (state.currentDate < "1950-01-07" && steps < 2000) {
        const result = advanceOneWeek(data, state);
        state = result.state;
        steps++;
        if (steps % 50 === 0) {
          await new Promise((r) => setTimeout(r, 0));
        }
        const pending = state.characters?.pendingChangeover ?? null;
        if (pending && !successionFired) {
          successionFired = true;
          expect(result.enteredEra).toBe(2);
          expect(pending.openedEra).toBe(2);
          const life = state.characters!;
          expect(life.departedAssistants).toHaveLength(1);
          expect(life.assistant.customization.displayName).toBe(
            life.departedAssistants[0]!.successorName
          );
          const confirmed = confirmCharacterChangeover(life, {
            assistant: life.assistant.customization,
            continuingBrokerLook: {
              hairStyle: life.headBroker.customization.hairStyle,
              outfit: life.headBroker.customization.outfit,
            },
          });
          state = { ...state, characters: confirmed };
          expect(state.characters?.pendingChangeover).toBeNull();
        }
      }
      expect(successionFired).toBe(true);
      expect(state.currentDate).toBe("1950-01-07");

      // The mid-century save and restore, on the road the run
      // is walking: the state as the save file carries it —
      // serialized whole and read back through the save door —
      // stands identical on every standing measure, and the
      // restored firm steps forward on its own morning.
      const savedText = JSON.stringify(state);
      const restored = ensureFullGameBooks(
        data,
        JSON.parse(savedText) as GameState
      );
      expect(JSON.stringify(restored)).toBe(savedText);
      expect(restored.currentDate).toBe("1950-01-07");
      expect(data.dates[restored.dateIndex]).toBe("1950-01-07");
      const stepped = advanceOneWeek(data, restored);
      expect(stepped.weeksStepped).toBe(1);
      expect(stepped.state.currentDate).toBe("1950-01-14");
    },
    600000
  );

  it(
    "meets the Bankruptcy Road on weekly steps and carries on (bug sweep, Dec 28, 2026)",
    async () => {
      let state = createNewGame(data, {
        firmName: "Carry On House",
        tier: "Standard",
        broker: DEFAULT_BROKER_APPEARANCE,
        assistantId: "mabel",
      });
      const basket = executeFirmTrade(
        data,
        state,
        "dunmore-telephone",
        "buy",
        1
      );
      expect(basket.ok).toBe(true);
      // The traversal's stated fixture: the firm's cash stands
      // at nothing against the coming settlements, and its one
      // share stands in the book. Payroll settles from cash
      // alone, so the salary stands owing from the first week;
      // while the owing stands within what the share would
      // raise at sacrifice the settlement reads payable, and
      // the watch opens only when the owing outgrows it — the
      // road's own terms, walked here week by week.
      state = { ...basket.state, cashCents: 0 };

      let watchOpened = false;
      let guard = 0;
      while (!state.bankruptcy.pendingJudgment && guard < 12) {
        state = advanceOneWeek(data, state).state;
        guard++;
        if (state.bankruptcy.owingWatchSince !== null) {
          watchOpened = true;
          expect(state.bankruptcy.pendingJudgment).toBeNull();
        }
      }
      // The first unpayable settlement opened the watch; the
      // second landed the judgment — and the firm does not
      // close, its share standing to be raised.
      expect(watchOpened).toBe(true);
      const judgment = state.bankruptcy.pendingJudgment;
      expect(judgment).not.toBeNull();
      expect(judgment?.salaryOwedCents).toBeGreaterThan(0);
      expect(judgment?.holdingsValueCents).toBeGreaterThan(0);
      expect(judgment?.closesFirm).toBe(false);
      expect(state.bankruptcy.closed).toBe(false);

      // Carry On: the share is realized at sacrifice, the wage
      // priority is paid first from what the sale raised, the
      // rest of the owing is discharged, and the firm walks
      // on — the next weekly step moves the calendar again.
      const judgedDate = state.currentDate;
      const carried = applyCarryOn(data, state);
      expect(carried.ok).toBe(true);
      expect(carried.state.bankruptcy.pendingJudgment).toBeNull();
      expect(carried.state.bankruptcy.payrollOwedCents).toBe(0);
      expect(
        carried.state.holdings["dunmore-telephone"]?.shares ?? 0
      ).toBe(0);
      const stepped = advanceOneWeek(data, carried.state);
      expect(stepped.weeksStepped).toBe(1);
      expect(stepped.state.currentDate > judgedDate).toBe(true);
      await new Promise((r) => setTimeout(r, 0));
    },
    600000
  );
});
