import { readFileSync } from "node:fs";
import { resolve } from "node:path";
import { describe, expect, it } from "vitest";
import { dateObjectToIso } from "./formatting";
import {
  DEFAULT_BROKER_APPEARANCE,
  advanceOneWeek,
  createNewGame,
  decideNewIssue,
  decideVentureCircular,
  ensureFullGameBooks,
  executeFirmTrade,
  indexCenturyData,
  indexEraData,
} from "./marketEngine";
import {
  createEmptyNewIssuesBook,
  getCompanyOfferingStandingLine,
  getOfferingStandingOnDate,
  getOpenVentureCirculars,
  getVentureLedgerRowsInClosingOrder,
  nextStandingSaturday,
  reconcileNewIssuesStep,
} from "./offeringsAndVentures";
import type {
  CompanyDescriptionsFile,
  EraClientRosterFile,
  GameState,
  KeyClientBookAccount,
  LoadedEraData,
  MarketPack,
  NewsDeck,
  NewIssuesBookState,
  OfferingDecisionRecord,
} from "./types";

/**
 * Step 9 — Population Provenance (register rows R30/R31;
 * Decisions 232, 238, 240). The engine keeps the law and loses
 * the authorship: offerings are the packs' own records and
 * nothing else, the venture catalog is the settled per-era
 * registers read as data, and a taken standing carries its
 * terms in the save. Every figure asserted here was read from
 * the register files and the packs themselves.
 */

const root = resolve(process.cwd(), "public/data");
const read = (name: string) =>
  JSON.parse(readFileSync(resolve(root, name), "utf-8"));

function loadEra1Parts() {
  return {
    pack: read("pack-trial-era1.json") as MarketPack,
    news: read("news-deck-trial-era1.json") as NewsDeck,
    descriptions: read(
      "company-descriptions-trial.json"
    ) as CompanyDescriptionsFile,
    clientRoster: read("era1-clients.json") as EraClientRosterFile,
    ventures: read("era1-ventures.json") as unknown,
  };
}

function loadEra1Data(): LoadedEraData {
  const p = loadEra1Parts();
  return indexEraData(
    p.pack,
    p.news,
    p.descriptions,
    p.clientRoster,
    undefined,
    undefined,
    p.ventures
  );
}

function loadCenturyData(): LoadedEraData {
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

const era1Data = loadEra1Data();
const centuryData = loadCenturyData();

function foundFirm(data: LoadedEraData): GameState {
  return createNewGame(data, {
    firmName: "Provenance House",
    tier: "Classroom",
    broker: DEFAULT_BROKER_APPEARANCE,
    assistantId: "mabel",
  });
}

describe("Stocks Dynasty Step 9 — Population Provenance (R30/R31)", () => {
  it("reads the Venture Desk's population from the Era 1 register file, entire", () => {
    const catalog = era1Data.ventureCatalog;
    expect(catalog.length).toBe(27);
    expect(catalog.reduce((n, r) => n + r.stages.length, 0)).toBe(105);

    // The Young Loan: the century's longest-carried record,
    // closing at its carried mark with no cash booked (D181).
    const young = catalog.find((v) => v.id === "young-loan")!;
    expect(young.allottedCents).toBe(500000);
    expect(young.stages.length).toBe(21);
    const youngLast = young.stages[young.stages.length - 1]!;
    expect(youngLast.date).toBe("2020-01-01");
    expect(youngLast.kind).toBe("closing");
    expect(youngLast.amountCents).toBe(425000);
    expect(young.carriesIntoNextEra).toBe(true);

    // The German municipal loan stands open at $3,750 from
    // March 31, 1963, not closed (Decision 182).
    const municipal = catalog.find(
      (v) => v.id === "german-municipal-loan"
    )!;
    const municipalLast = municipal.stages[municipal.stages.length - 1]!;
    expect(municipalLast.date).toBe("1963-03-31");
    expect(municipalLast.kind).toBe("mark");
    expect(municipalLast.amountCents).toBe(375000);
    expect(municipal.carriesIntoNextEra).toBe(true);

    // Peru carries forward, and its election (Decision 113)
    // stands in the data entire: the taken branch at $4,500
    // against the stage's holdout mark of $340.
    const peru = catalog.find((v) => v.id === "republic-of-peru")!;
    expect(peru.carriesIntoNextEra).toBe(true);
    const electionStage = peru.stages.find((s) => s.date === "1953-01-19")!;
    expect(electionStage.amountCents).toBe(34000);
    expect(electionStage.election?.takenValueCents).toBe(450000);

    // No other Era 1 record takes the R-3 flag.
    expect(
      catalog.find((v) => v.id === "equipment-trust-1926")
        ?.carriesIntoNextEra
    ).toBeUndefined();
  });

  it("a changed register changes the desk, and no register means no population", () => {
    const p = loadEra1Parts();

    const emptied = indexEraData(
      p.pack,
      p.news,
      p.descriptions,
      p.clientRoster,
      undefined,
      undefined,
      { records: [] }
    );
    expect(emptied.ventureCatalog).toEqual([]);

    const absent = indexEraData(p.pack, p.news, p.descriptions, p.clientRoster);
    expect(absent.ventureCatalog).toEqual([]);
    expect(absent.offerings).toEqual([]);

    const alteredRaw = JSON.parse(JSON.stringify(p.ventures)) as {
      records: Array<Record<string, unknown>>;
    };
    const target = alteredRaw.records.find((r) => r.id === "young-loan")!;
    target.allottedCents = 123456;
    const altered = indexEraData(
      p.pack,
      p.news,
      p.descriptions,
      p.clientRoster,
      undefined,
      undefined,
      alteredRaw
    );
    expect(
      altered.ventureCatalog.find((v) => v.id === "young-loan")?.allottedCents
    ).toBe(123456);
  });

  it("the century catalog carries every era's register, with the zero-ticket record undealt", () => {
    const catalog = centuryData.ventureCatalog;
    // 240 records stand in the nine register files; the one
    // zero-ticket record (Era 2's private-placement-unseen) is
    // not an offer the desk makes and is not dealt.
    expect(catalog.length).toBe(239);
    expect(
      catalog.find((v) => v.id === "private-placement-unseen")
    ).toBeUndefined();
    expect(catalog.filter((v) => v.era === 1).length).toBe(27);
    expect(catalog.filter((v) => v.era === 9).length).toBe(30);

    // The desk deals what its standing window reaches: the
    // Equipment Trust stands open on the Saturday inside its
    // window. The later eras' same-morning records (priced and
    // closed on one weekday morning — Google, 2004-08-19, a
    // Thursday) stand in the catalog as data entire; the dating
    // gap Step 9 named against them stands closed by Gregory's
    // ruling of Dec 27, 2026: the clock meets such a record at
    // the next standing Saturday, and on that morning alone.
    const book = {
      holdings: [],
      pendingPledges: [],
      passedIds: [],
      lastReconciledDate: "1926-01-02",
      cumulativeFeesCollectedCents: 0,
      cumulativeOutcomesSettledCents: 0,
    };
    const openEra1 = getOpenVentureCirculars(catalog, book, "1926-03-14");
    expect(openEra1.map((v) => v.id)).toContain("equipment-trust-1926");
    const google = catalog.find((v) => v.id === "google-offering-2004")!;
    expect(google.offerDate).toBe("2004-08-19");
    expect(google.closingDate).toBe("2004-08-19");
    expect(nextStandingSaturday(google.offerDate)).toBe("2004-08-21");
    const openAfter = getOpenVentureCirculars(catalog, book, "2004-08-21");
    expect(openAfter.map((v) => v.id)).toContain("google-offering-2004");
    expect(
      getOpenVentureCirculars(catalog, book, "2004-08-14").map((v) => v.id)
    ).not.toContain("google-offering-2004");
    expect(
      getOpenVentureCirculars(catalog, book, "2004-08-28").map((v) => v.id)
    ).not.toContain("google-offering-2004");
  });

  it("accepts a same-morning venture circular at its meeting Saturday, and on no other morning (Gregory's ruling, Dec 27, 2026)", () => {
    const base = foundFirm(centuryData);
    const accepted = decideVentureCircular(
      centuryData,
      { ...base, currentDate: "2004-08-21" },
      "google-offering-2004",
      true
    );
    expect(accepted.ok).toBe(true);
    // The acceptance stands at the meeting Saturday as ruled;
    // the seating moved a week by Family 6 (Gregory's ruling,
    // Dec 29, 2026): this state holds no teletypewriter, so the
    // pledge travels by post and stands in the book's pending
    // pledges, to seat on its confirmation Saturday.
    expect(
      accepted.state.ventureBook.pendingPledges.map((p) => p.ventureID)
    ).toContain("google-offering-2004");
    expect(
      accepted.state.ventureBook.pendingPledges[0]!.confirmationDate
    ).toBe("2004-08-28");
    const late = decideVentureCircular(
      centuryData,
      { ...base, currentDate: "2004-08-28" },
      "google-offering-2004",
      true
    );
    expect(late.ok).toBe(false);
  });

  it("carries the German municipal loan open into the later eras on the chained century (Ruling R-3)", async () => {
    // The eraProgression fixture's shape: a Classroom firm
    // holding the founding basket, which carries the century's
    // payroll and rent on its dividends and appreciation.
    let state = foundFirm(centuryData);
    for (const companyId of [
      "apex-lakes-railway",
      "broadmoor-textile-mills",
      "cascade-copper-mining",
      "dunmore-telephone",
      "empire-grain-milling",
      "harborlight-brewing",
      "lakeshore-chemical",
      "meridian-rubber-tire",
    ]) {
      const placed = executeFirmTrade(
        centuryData,
        state,
        companyId,
        "buy",
        25
      );
      expect(placed.ok).toBe(true);
      state = placed.state;
    }
    let steps = 0;
    const stepTo = async (target: string) => {
      while (state.currentDate < target) {
        state = advanceOneWeek(centuryData, state).state;
        steps++;
        if (steps % 50 === 0) {
          await new Promise((r) => setTimeout(r, 0));
        }
      }
    };
    await stepTo("1927-08-08");
    state = decideVentureCircular(
      centuryData,
      state,
      "german-municipal-loan",
      true
    ).state;
    // Era 1's close passes with the holding open at its
    // December 1936 mark of $2,000, four stages landed.
    await stepTo("1936-12-26");
    const atEra1Close = state.ventureBook.holdings.find(
      (h) => h.ventureID === "german-municipal-loan"
    )!;
    expect(atEra1Close.settled).toBe(false);
    expect(atEra1Close.standingValueCents).toBe(200000);
    expect(atEra1Close.landedStageIds.length).toBe(4);
    // The record's own stages keep landing in the eras ahead
    // inside the one book: the March 1953 mark restores the
    // standing to $3,750, where the record leaves it, open.
    await stepTo("1953-04-01");
    const inEra3 = state.ventureBook.holdings.find(
      (h) => h.ventureID === "german-municipal-loan"
    )!;
    expect(inEra3.settled).toBe(false);
    expect(inEra3.landedStageIds).toContain("german-municipal-loan-s6");
    expect(inEra3.standingValueCents).toBe(375000);
  }, 600000);

  it("the New Issues Desk's population is the packs' own records, and an era without population stands empty", () => {
    // The trial chain carries exactly two offering records,
    // standing with their settled terms entire.
    expect(centuryData.offerings.length).toBe(2);
    const varnum = centuryData.offerings[0]!;
    expect(varnum.id).toBe("offering-varnum-enterprises");
    expect(varnum.offeringDate).toBe("1996-06-07");
    expect(varnum.offeringPriceCents).toBe(1300);
    expect(varnum.firstTradingDate).toBe("1996-06-08");
    expect(varnum.allotment).toEqual({ kind: "fixed", shares: 1000 });
    const mck = centuryData.offerings[1]!;
    expect(mck.id).toBe("offering-mck-records");
    expect(mck.offeringDate).toBe("2010-06-18");
    expect(mck.offeringPriceCents).toBe(2400);
    expect(mck.firstTradingDate).toBe("2010-06-19");
    expect(mck.allotment).toEqual({ kind: "fixed", shares: 1000 });

    // Era 1's pack carries none: the desk stands empty, the
    // retired synthesized offerings are not on it, and no
    // company screen speaks of an offering.
    expect(era1Data.offerings).toEqual([]);
    const state = foundFirm(era1Data);
    expect(
      decideNewIssue(era1Data, state, "off-klamath-timber-1926", "firm", true)
        .ok
    ).toBe(false);
    expect(
      getCompanyOfferingStandingLine(era1Data, state, "dunmore-telephone")
    ).toBeNull();
  });

  it("meets the packs' Friday offerings at the next standing Saturday: open there, takeable there, and settled on first trading (Gregory's ruling, Dec 27, 2026)", () => {
    // A Saturday returns itself: Saturday-dated records behave
    // exactly as they always have (the Saturday fixture offering
    // of the refund proof below is the standing regression).
    expect(nextStandingSaturday("1926-01-02")).toBe("1926-01-02");

    const cases = [
      {
        id: "offering-varnum-enterprises",
        saturdayBefore: "1996-06-01",
        meeting: "1996-06-08",
        costCents: 1000 * 1300,
      },
      {
        id: "offering-mck-records",
        saturdayBefore: "2010-06-12",
        meeting: "2010-06-19",
        costCents: 1000 * 2400,
      },
    ];
    for (const c of cases) {
      const offering = centuryData.offerings.find((o) => o.id === c.id)!;
      // The meeting Saturday is the morning the record's own
      // firstTradingDate names; the record's stated date stands.
      expect(offering.offeringDate < c.meeting).toBe(true);
      expect(nextStandingSaturday(offering.offeringDate)).toBe(c.meeting);
      expect(offering.firstTradingDate).toBe(c.meeting);

      const emptyBook = createEmptyNewIssuesBook("1926-01-02");
      expect(
        getOfferingStandingOnDate(offering, emptyBook, c.saturdayBefore)
      ).toBe("standingAhead");
      expect(getOfferingStandingOnDate(offering, emptyBook, c.meeting)).toBe(
        "open"
      );

      // A firm take on the meeting morning succeeds at the
      // record's fixed allotment and price.
      const seated = {
        ...foundFirm(centuryData),
        currentDate: c.meeting,
        cashCents: 10000000,
      };
      const take = decideNewIssue(centuryData, seated, c.id, "firm", true);
      expect(take.ok).toBe(true);
      expect(take.state.cashCents).toBe(10000000 - c.costCents);
      const decision = take.state.newIssuesBook.decisions.find(
        (d) => d.offeringID === c.id && d.bookKey === "firm"
      )!;
      expect(decision.action).toBe("taken");
      expect(decision.settled).toBe(false);

      // The step crossing first trading seats the shares in the
      // firm's holdings (Decision 233), on the record's terms.
      const settled = reconcileNewIssuesStep(
        centuryData,
        take.state.newIssuesBook,
        take.state.cashCents,
        take.state.holdings,
        take.state.clientBook.keyClients,
        offering.offeringDate,
        c.meeting
      );
      const settledDecision = settled.book.decisions.find(
        (d) => d.offeringID === c.id && d.bookKey === "firm"
      )!;
      expect(settledDecision.settled).toBe(true);
      expect(settled.firmHoldings[offering.companyID!]?.shares).toBe(1000);
      expect(
        settled.firmHoldings[offering.companyID!]?.totalCostBasisCents
      ).toBe(c.costCents);
    }
  });

  it("settles no allotment — shares or refund — into a closed client account, and dates the opening notice to the meeting Saturday (bug sweep, Dec 28, 2026)", () => {
    const offering = centuryData.offerings.find(
      (o) => o.id === "offering-varnum-enterprises"
    )!;
    const account = (
      closedDate: string | null
    ): KeyClientBookAccount => ({
      id: "probe-client",
      joinedDate: "1996-06-01",
      closedDate,
      standing: 50,
      cashCents: 0,
      holdings: {},
      ordersExecuted: 0,
      commissionEarnedForFirmCents: 0,
      activeOrder: null,
      lastOrderIssuedDate: null,
      history: [],
    });
    const takenBook = (): NewIssuesBookState => ({
      decisions: [
        {
          offeringID: offering.id,
          bookKey: "probe-client",
          action: "taken",
          decisionDate: "1996-06-08",
          shares: 1000,
          costCents: 1300000,
          settled: false,
          refunded: false,
          landedStageIds: [],
          feesCollectedCents: 0,
          standingValueCents: 1300000,
        } as OfferingDecisionRecord,
      ],
      lastReconciledDate: "1996-06-01",
    });

    // The closed arm: the account closed the week before first
    // trading. Neither the shares nor anything else lands in it,
    // and the decision stands unsettled on its own record.
    const closedRun = reconcileNewIssuesStep(
      centuryData,
      takenBook(),
      0,
      {},
      [account("1996-06-06")],
      "1996-06-01",
      "1996-06-08"
    );
    expect(closedRun.book.decisions[0]!.settled).toBe(false);
    expect(closedRun.keyClients[0]!.holdings).toEqual({});
    expect(closedRun.keyClients[0]!.cashCents).toBe(0);
    expect(closedRun.keyClients[0]!.history).toEqual([]);

    // The open arm settles as it always has.
    const openRun = reconcileNewIssuesStep(
      centuryData,
      takenBook(),
      0,
      {},
      [account(null)],
      "1996-06-01",
      "1996-06-08"
    );
    expect(openRun.book.decisions[0]!.settled).toBe(true);
    expect(
      openRun.keyClients[0]!.holdings[offering.companyID!]?.shares
    ).toBe(1000);

    // The opening notice stands in the meeting Saturday's paper,
    // dated that morning — the record's date is a Friday.
    const notice = openRun.notices.find((n) =>
      n.text.includes("Open This Morning")
    );
    expect(notice).toBeDefined();
    expect(offering.offeringDate).toBe("1996-06-07");
    expect(notice!.date).toBe("1996-06-08");

    // The refund arm: a withdrawn offering's money likewise never
    // lands in a closed account.
    const fixture: LoadedEraData = {
      ...era1Data,
      offerings: [
        {
          id: "off-fixture-vending",
          name: "Fixture Vending Machine Company",
          tradeLine: "Coin Vending Machines",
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
          withdrawalNote: "Withdrawn before allotment.",
          dateStanding: "exact",
          dateStandingNote: null,
          sourceNote: "Test fixture population, carried as data.",
        },
      ],
    };
    const refundBook: NewIssuesBookState = {
      decisions: [
        {
          offeringID: "off-fixture-vending",
          bookKey: "probe-client",
          action: "taken",
          decisionDate: "1926-01-02",
          shares: 100,
          costCents: 150000,
          settled: false,
          refunded: false,
          landedStageIds: [],
          feesCollectedCents: 0,
          standingValueCents: 150000,
        } as OfferingDecisionRecord,
      ],
      lastReconciledDate: "1926-01-09",
    };
    const closedRefund = reconcileNewIssuesStep(
      fixture,
      refundBook,
      0,
      {},
      [{ ...account("1926-01-10"), id: "probe-client" }],
      "1926-01-09",
      "1926-01-16"
    );
    expect(closedRefund.book.decisions[0]!.refunded).toBe(false);
    expect(closedRefund.book.decisions[0]!.settled).toBe(false);
    expect(closedRefund.keyClients[0]!.cashCents).toBe(0);
  });

  it("refuses a subscription on a roster offering whose first trading morning is not named (bug sweep, Dec 28, 2026)", () => {
    // The probe of the sweep's fourth suspicion, made standing:
    // the conversion admits firstTradingDate: null; the standing
    // reads "open" on the meeting Saturday; the seating reads
    // the date and can never fire. Before the fix the take
    // landed and the decision read "lapsed" for the century
    // with the subscription money out.
    const fixtureOffering = {
      id: "off-fixture-unnamed",
      name: "Fixture Unnamed Trading Company",
      tradeLine: "Unnamed Trading",
      companyID: null,
      populationKind: "roster" as const,
      completes: true,
      offeringPriceCents: 1500,
      allotment: { kind: "fixed", shares: 100 } as const,
      roleLabel: "Syndicate Participant",
      announcementLeadDays: 0,
      offeringDate: "1926-01-02",
      firstTradingDate: null,
      withdrawalDate: null,
      withdrawalNote: null,
      dateStanding: "exact" as const,
      dateStandingNote: null,
      sourceNote: "Test fixture population, carried as data.",
    };
    const fixture: LoadedEraData = {
      ...era1Data,
      offerings: [
        fixtureOffering,
        { ...fixtureOffering, id: "off-fixture-named", firstTradingDate: "1926-01-09" },
      ],
    };
    const state = foundFirm(fixture);
    expect(
      getOfferingStandingOnDate(
        fixture.offerings[0]!,
        state.newIssuesBook,
        state.currentDate
      )
    ).toBe("open");
    const refused = decideNewIssue(
      fixture,
      state,
      "off-fixture-unnamed",
      "firm",
      true
    );
    expect(refused.ok).toBe(false);
    expect(refused.message).toContain("first trading morning is not yet named");
    expect(refused.state.cashCents).toBe(state.cashCents);
    expect(refused.state.newIssuesBook.decisions).toHaveLength(0);
    // A pass on the same offering stands as it always has, and
    // the named offering beside it takes in the ordinary way.
    const passed = decideNewIssue(
      fixture,
      state,
      "off-fixture-unnamed",
      "firm",
      false
    );
    expect(passed.ok).toBe(true);
    const taken = decideNewIssue(
      fixture,
      state,
      "off-fixture-named",
      "firm",
      true
    );
    expect(taken.ok).toBe(true);
  });

  it("the pack channel converts a pack-carried record into the desk's population", () => {
    const p = loadEra1Parts();
    const packWithOffering = {
      ...p.pack,
      offerings: [
        {
          id: "offering-dunmore-telephone",
          companyID: "dunmore-telephone",
          name: "Dunmore Telephone",
          tradeLine: "Telephones",
          kind: "rosterArrival",
          offeringDate: { year: 1926, month: 3, day: 6 },
          firstTradingDate: { year: 1926, month: 3, day: 7 },
          offeringPriceCents: 1800,
          sizingForm: "fixedTicket",
          allottedShares: 250,
          role: "Participant",
          announcementLeadDays: 14,
          dateStanding: "exact",
          completes: true,
          sourceNote: "Test-carried pack record.",
        },
      ],
    } as unknown as MarketPack;
    const data = indexEraData(
      packWithOffering,
      p.news,
      p.descriptions,
      p.clientRoster,
      undefined,
      undefined,
      p.ventures
    );
    expect(data.offerings.length).toBe(1);
    expect(data.offerings[0]?.offeringDate).toBe("1926-03-06");
    expect(data.offerings[0]?.firstTradingDate).toBe("1926-03-07");
    expect(data.offerings[0]?.allotment).toEqual({
      kind: "fixed",
      shares: 250,
    });
  });

  it("a taken venture carries its terms in the save and settles on them after the population is gone", () => {
    let state = foundFirm(era1Data);
    while (state.currentDate < "1926-03-09") {
      state = advanceOneWeek(era1Data, state).state;
    }
    state = decideVentureCircular(era1Data, state, "equipment-trust-1926", true)
      .state;
    // Family 6 (Gregory's ruling, Dec 29, 2026): the take travels
    // by post in 1926, so the terms Step 9 seats in the save ride
    // the pledge from the take morning, and seat into the holding
    // when the confirmation reaches the desk a week later.
    const pledge = state.ventureBook.pendingPledges[0]!;
    expect(pledge.record.id).toBe("equipment-trust-1926");
    expect(pledge.record.stages.length).toBe(3);

    // The register emptied: the standing still closes, calls,
    // and collects its fees on the terms it carries — the
    // confirmation seats the holding from the pledge's own
    // carried record, so the emptied register cannot strand it.
    const emptied: LoadedEraData = { ...era1Data, ventureCatalog: [] };
    while (state.currentDate < "1926-04-06") {
      state = advanceOneWeek(emptied, state).state;
    }
    const seatedHolding = state.ventureBook.holdings[0]!;
    expect(seatedHolding.record?.id).toBe("equipment-trust-1926");
    expect(seatedHolding.record?.stages.length).toBe(3);
    const settled = state.ventureBook.holdings[0]!;
    expect(settled.closed).toBe(true);
    expect(settled.paidCents).toBe(500000);
    expect(settled.feesCollectedCents).toBe(2500);
    const rows = getVentureLedgerRowsInClosingOrder([], state.ventureBook);
    expect(rows.length).toBe(1);
    expect(rows[0]?.record.id).toBe("equipment-trust-1926");
  });

  it("a taken offering carries its terms in the save and is refunded on them after the population is gone", () => {
    // A fixture offering standing on a Saturday the clock can
    // stand on, withdrawn the Saturday after next — the
    // Decision 238 road, proven against the carried terms.
    const fixture: LoadedEraData = {
      ...era1Data,
      offerings: [
        {
          id: "off-fixture-vending",
          name: "Fixture Vending Machine Company",
          tradeLine: "Coin Vending Machines",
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
          withdrawalNote: "Withdrawn before allotment.",
          dateStanding: "exact",
          dateStandingNote: null,
          sourceNote: "Test fixture population, carried as data.",
        },
      ],
    };
    let state = foundFirm(fixture);
    const cashBefore = state.cashCents;
    state = decideNewIssue(fixture, state, "off-fixture-vending", "firm", true)
      .state;
    expect(state.cashCents).toBe(cashBefore - 150000);
    const decision = state.newIssuesBook.decisions[0]!;
    expect(decision.offering?.id).toBe("off-fixture-vending");

    const emptied: LoadedEraData = { ...fixture, offerings: [] };
    state = advanceOneWeek(emptied, state).state;
    state = advanceOneWeek(emptied, state).state;
    expect(state.currentDate).toBe("1926-01-16");
    const refunded = state.newIssuesBook.decisions[0]!;
    expect(refunded.refunded).toBe(true);
    expect(refunded.settled).toBe(true);
    const refundEntry = state.history.find((h) =>
      h.id.startsWith("ipo-refund-firm-off-fixture-vending")
    );
    expect(refundEntry?.cashDeltaCents).toBe(150000);
  });

  it("the load door seats a legacy save's standings from the terms of record, entire and unrepriced", () => {
    const base = foundFirm(era1Data);
    const legacySave: GameState = {
      ...base,
      currentDate: "1928-01-07",
      dateIndex: era1Data.dates.indexOf("1928-01-07"),
      ventureBook: {
        holdings: [
          {
            ventureID: "caribbean-sugar-1926",
            pledgedDate: "1926-01-02",
            closed: true,
            committedCents: 350000,
            paidCents: 350000,
            owingCents: 0,
            landedStageIds: ["cs-fees"],
            feesCollectedCents: 5500,
            settledOutcomeCents: 0,
            standingValueCents: 350000,
            settled: false,
            carriedForward: false,
          },
        ],
        passedIds: [],
        pendingPledges: [],
        lastReconciledDate: "1928-01-07",
        cumulativeFeesCollectedCents: 5500,
        cumulativeOutcomesSettledCents: 0,
      },
      newIssuesBook: {
        decisions: [
          {
            offeringID: "off-klamath-timber-1926",
            bookKey: "firm",
            action: "taken",
            decisionDate: "1926-01-02",
            shares: 100,
            costCents: 200000,
            settled: false,
            refunded: false,
            landedStageIds: ["klamath-fees"],
            feesCollectedCents: 8000,
            standingValueCents: 200000,
          },
          {
            offeringID: "ipo-ironclad-steel",
            bookKey: "firm",
            action: "taken",
            decisionDate: "1927-12-31",
            shares: 60,
            costCents: 150000,
            settled: false,
            refunded: false,
            landedStageIds: [],
            feesCollectedCents: 0,
            standingValueCents: 150000,
          },
        ],
        lastReconciledDate: "1928-01-07",
      },
    };

    const migrated = ensureFullGameBooks(era1Data, legacySave);

    // No cent moved at the door and no figure was repriced.
    expect(migrated.cashCents).toBe(legacySave.cashCents);
    const holding = migrated.ventureBook.holdings[0]!;
    expect(holding.standingValueCents).toBe(350000);
    expect(holding.record?.id).toBe("caribbean-sugar-1926");
    // The annex record's own stage ids, so the landed fees stage
    // stands landed and never lands twice.
    expect(holding.record?.stages.map((s) => s.id)).toEqual([
      "cs-fees",
      "cs-mark",
      "cs-outcome",
    ]);
    const klamath = migrated.newIssuesBook.decisions.find(
      (d) => d.offeringID === "off-klamath-timber-1926"
    )!;
    expect(klamath.offering?.stages?.map((s) => s.id)).toEqual([
      "klamath-fees",
      "klamath-mark",
      "klamath-outcome",
    ]);
    // The generated roster offering's terms are reconstructed
    // from the decision's own figures and the company's record.
    const ironclad = migrated.newIssuesBook.decisions.find(
      (d) => d.offeringID === "ipo-ironclad-steel"
    )!;
    expect(ironclad.offering?.companyID).toBe("ironclad-steel");
    expect(ironclad.offering?.offeringPriceCents).toBe(2500);
    expect(ironclad.offering?.firstTradingDate).toBe(
      dateObjectToIso(era1Data.companiesById["ironclad-steel"]!.listingDate)
    );

    // The door is idempotent: a save whose standings carry their
    // terms passes untouched.
    expect(ensureFullGameBooks(era1Data, migrated)).toBe(migrated);

    // And the seated standings settle on their carried terms
    // against the standing data, in which neither record stands:
    // the reconcile reads the carried stages in order — the
    // sugar mark and outcome land, and the Klamath outcome pays
    // entire.
    let state = migrated;
    while (state.currentDate < "1928-11-10") {
      state = advanceOneWeek(era1Data, state).state;
    }
    const sugarAfter = state.ventureBook.holdings[0]!;
    expect(sugarAfter.landedStageIds).toContain("cs-mark");
    expect(sugarAfter.settled).toBe(true);
    expect(sugarAfter.settledOutcomeCents).toBe(382000);
    const klamathAfter = state.newIssuesBook.decisions.find(
      (d) => d.offeringID === "off-klamath-timber-1926"
    )!;
    expect(klamathAfter.settled).toBe(true);
    expect(klamathAfter.standingValueCents).toBe(232000);
    expect(klamathAfter.feesCollectedCents).toBe(8000);
  });
});
