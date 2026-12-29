import { readFileSync } from "node:fs";
import { resolve } from "node:path";
import { describe, expect, it } from "vitest";
import { recordBands } from "./eraClose";
import {
  advanceOneWeek,
  applyCarryOn,
  createNewGame,
  ensureFullGameBooks,
  getNetWorthCents,
  getPriceQuoteOnDate,
  indexCenturyData,
  meetCircleInvestor,
  declineCircleInvestor,
  askCircleCounsel,
  workCircleCounsel,
  placeCircleMemberTrade,
  seatCircleMemberBroker,
  computeEraClose,
} from "./marketEngine";
import {
  circleMemberOf,
  circleRegardMovement,
  circleRegardWord,
  circleWarmthCarried,
  circleWarmthHandedOn,
  CIRCLE_STANDING_THRESHOLDS,
  introductionStanding,
  rivalStandingWord,
  seatRivals,
  settleCircleUrgedSale,
  standingCounselOf,
  normalizeCircleRoster,
  normalizeRivalRoster,
} from "./socialBooks";
import { rosterOf } from "./staffing";
import { ERA1_COUNSEL_BANKS } from "../data/counselBanks";
import type {
  BankruptcyJudgment,
  BrokerAppearance,
  CircleMemberState,
  CompanyDescriptionsFile,
  CounselAsk,
  EraClientRosterFile,
  GameState,
  KeyClientBookAccount,
  LoadedEraData,
  MarketPack,
  NewsDeck,
} from "./types";

/**
 * Step 8 — Social Books: the Inner Circle and the rival houses,
 * proven against the bundled registers and constructed states.
 * The fixture pattern is the standing one: the real files from
 * public/data, chained by the century loader with their circle
 * and rivals registers beside the client rosters.
 */

function loadCenturyData(): LoadedEraData {
  const root = resolve(process.cwd(), "public/data");
  const read = (name: string) =>
    JSON.parse(readFileSync(resolve(root, name), "utf-8"));
  const eras = [1, 2, 3, 4, 5, 6, 7, 8, 9].map((era) => ({
    pack: read(`pack-trial-era${era}.json`) as MarketPack,
    news: read(`news-deck-trial-era${era}.json`) as NewsDeck,
    clientRoster: read(`era${era}-clients.json`) as EraClientRosterFile,
    circleRoster: read(`era${era}-circle.json`),
    rivalsRoster: read(`era${era}-rivals.json`),
    ventureCatalog: read(`era${era}-ventures.json`),
  }));
  const descriptions = read(
    "company-descriptions-trial.json"
  ) as CompanyDescriptionsFile;
  return indexCenturyData(eras, descriptions);
}

const data = loadCenturyData();

const BROKER: BrokerAppearance = {
  skinTone: "ivory",
  hairStyle: "parted",
  hairColor: "espresso",
  suitColor: "navy",
  eyewear: "none",
  accent: "mustache",
};

function foundFirm(rivalCount = 0): GameState {
  return createNewGame(data, {
    firmName: "Varnum & Company",
    tier: "Standard",
    broker: BROKER,
    assistantId: "mabel",
    rivalCount,
  });
}

/** A constructed open key-client account standing in the book, for bridge roads the founding has not seated yet. */
function constructedClientAccount(
  id: string,
  standing: number
): KeyClientBookAccount {
  return {
    id,
    joinedDate: "1926-01-02",
    closedDate: null,
    brokerId: null,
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

function withClientAccount(
  state: GameState,
  account: KeyClientBookAccount
): GameState {
  return {
    ...state,
    clientBook: {
      ...state.clientBook,
      keyClients: [...state.clientBook.keyClients, account],
    },
  };
}

/** Meets Bernard Barook through a constructed Rogerson bridge (standing 72, the roster's own figure). */
function stateWithBarookMet(rivalCount = 0): GameState {
  const founded = withClientAccount(
    foundFirm(rivalCount),
    constructedClientAccount("will-rogerson", 72)
  );
  const met = meetCircleInvestor(data, founded, "bernard-barook");
  if (!met.ok) throw new Error(`Barook meeting failed: ${met.message}`);
  return met.state;
}

function judgmentLiteral(judgedOn: string): BankruptcyJudgment {
  return {
    judgedOn,
    cashCents: 0,
    holdingsValueCents: 0,
    salaryOwedCents: 0,
    leaseOwedCents: 0,
    shareOwedCents: 0,
    capitalTest: false,
    closesFirm: false,
  };
}

describe("the registers in hand", () => {
  it("loads all nine circle and rivals registers through the century loader", () => {
    for (let era = 1; era <= 9; era++) {
      expect(data.circleRosters[era]!.investors.length).toBeGreaterThan(0);
      expect(data.rivalRosters[era]!.houses.length).toBeGreaterThan(0);
    }
    expect(data.circleRosters[1]!.investors.map((i) => i.id)).toEqual([
      "jesse-livermoor",
      "bernard-barook",
      "mickey-meenan",
      "billy-durand",
      "joe-kenneday",
      "art-cotton",
    ]);
    expect(data.rivalRosters[1]!.houses).toHaveLength(14);
    expect(data.rivalRosters[2]!.houses).toHaveLength(4);
    const sterling = data.rivalRosters[1]!.houses.find(
      (h) => h.id === "sterling-holt"
    );
    expect(sterling?.standing).toBe(81);
  });

  it("normalizes a register defensively without inventing figures", () => {
    const circle = normalizeCircleRoster({ investors: [{ id: "x" }] }, 4);
    expect(circle.investors).toHaveLength(1);
    expect(circle.investors[0]!.temperament).toBe("measured");
    const rivals = normalizeRivalRoster({ houses: [{ id: "y" }] }, 4);
    expect(rivals.houses[0]!.standing).toBe(0);
  });
});

describe("regard law (Decision 86)", () => {
  it("tempers every driver by temperament, with the one-point floor", () => {
    // attention (base 4): a quarter, a half, three quarters
    expect(circleRegardMovement("attention", "slow")).toBe(1);
    expect(circleRegardMovement("attention", "measured")).toBe(2);
    expect(circleRegardMovement("attention", "quick")).toBe(3);
    // execution (base 6)
    expect(circleRegardMovement("execution", "slow")).toBe(1);
    expect(circleRegardMovement("execution", "measured")).toBe(3);
    expect(circleRegardMovement("execution", "quick")).toBe(4);
    // urgedGain (base 5)
    expect(circleRegardMovement("urgedGain", "slow")).toBe(1);
    expect(circleRegardMovement("urgedGain", "measured")).toBe(2);
    expect(circleRegardMovement("urgedGain", "quick")).toBe(3);
    // urgedLoss (base -9)
    expect(circleRegardMovement("urgedLoss", "slow")).toBe(-2);
    expect(circleRegardMovement("urgedLoss", "measured")).toBe(-4);
    expect(circleRegardMovement("urgedLoss", "quick")).toBe(-6);
    // neglect (base -3): the slow man's movement truncates to
    // nothing and lands as one point in its own direction
    expect(circleRegardMovement("neglect", "slow")).toBe(-1);
    expect(circleRegardMovement("neglect", "measured")).toBe(-1);
    expect(circleRegardMovement("neglect", "quick")).toBe(-2);
  });

  it("reads the circle's words at the settled cuts", () => {
    expect(circleRegardWord(100)).toBe("A Confidant");
    expect(circleRegardWord(70)).toBe("A Confidant");
    expect(circleRegardWord(69)).toBe("A Trusted House");
    expect(circleRegardWord(35)).toBe("A Trusted House");
    expect(circleRegardWord(34)).toBe("A New Account");
    expect(circleRegardWord(0)).toBe("A New Account");
  });
});

describe("the street (Decisions 23, 88)", () => {
  it("deals the founding street deterministically from the era's own register", () => {
    const founded = foundFirm(3);
    expect(founded.rivals.chosenCount).toBe(3);
    expect(founded.rivals.seatedFromStandingConfig).toBe(false);
    expect(founded.rivals.houses.map((h) => h.id)).toEqual([
      "murdock-brothers",
      "tillinghast-roe",
      "sterling-holt",
    ]);
    const again = foundFirm(3);
    expect(again.rivals.houses.map((h) => h.id)).toEqual(
      founded.rivals.houses.map((h) => h.id)
    );
    for (const house of founded.rivals.houses) {
      expect(
        data.rivalRosters[1]!.houses.some((h) => h.id === house.id)
      ).toBe(true);
    }
  });

  it("seats none where none were called for, and clamps the count to the register", () => {
    const founded = foundFirm();
    expect(founded.rivals.houses).toEqual([]);
    expect(founded.rivals.chosenCount).toBe(0);
    const era2 = seatRivals(data.rivalRosters[2]!, "seed", 10, "1937-01-02", false);
    expect(era2.houses).toHaveLength(4);
    expect(era2.chosenCount).toBe(10);
  });

  it("reads a rival's standing by the client book's standing words", () => {
    expect(rivalStandingWord(81)).toBe("High");
    expect(rivalStandingWord(57)).toBe("Steady");
    expect(rivalStandingWord(29)).toBe("Shaky");
  });
});

describe("introductions (Decision 88)", () => {
  it("finds no road ready for Livermoor at the founding", () => {
    const founded = foundFirm();
    const livermoor = data.circleRosters[1]!.investors[0]!;
    const standing = introductionStanding(
      data,
      founded,
      livermoor,
      getNetWorthCents(data, founded)
    );
    expect(standing.spanOpen).toBe(true);
    expect(standing.bridgeClientName).toBeNull();
    expect(standing.bridgeMemberName).toBeNull();
    expect(standing.standingReady).toBe(false);
    expect(standing.marketReady).toBe(false);
    expect(standing.meetable).toBe(false);
  });

  it("readies the standing-alone road at his threshold and seasons, and bars it under a stain", () => {
    const founded = foundFirm();
    const livermoor = data.circleRosters[1]!.investors[0]!;
    const rich: GameState = {
      ...founded,
      cashCents: 5_000_000,
      currentDate: "1928-06-04",
    };
    const standing = introductionStanding(
      data,
      rich,
      livermoor,
      getNetWorthCents(data, rich)
    );
    expect(standing.standingThreshold).toEqual({
      netWorthCents: 4_000_000,
      seasons: 2,
    });
    expect(standing.standingReady).toBe(true);
    expect(standing.meetable).toBe(true);

    const stained: GameState = {
      ...rich,
      bankruptcy: {
        ...rich.bankruptcy,
        events: [
          {
            judgment: judgmentLiteral("1927-05-01"),
            resolvedOn: "1927-05-01",
            road: "carryOn",
          },
        ],
      },
    };
    expect(
      introductionStanding(data, stained, livermoor, getNetWorthCents(data, stained))
        .standingReady
    ).toBe(false);
  });

  it("carries a standing-alone threshold for every circle investor in every era, Era 1's six standing exact (Gregory's ruling, Dec 28, 2026)", () => {
    // Era 1's six, byte for byte as the reference figures stand.
    expect(CIRCLE_STANDING_THRESHOLDS["jesse-livermoor"]).toEqual({
      netWorthCents: 4_000_000,
      seasons: 2,
    });
    expect(CIRCLE_STANDING_THRESHOLDS["bernard-barook"]).toEqual({
      netWorthCents: 5_000_000,
      seasons: 3,
    });
    expect(CIRCLE_STANDING_THRESHOLDS["mickey-meenan"]).toEqual({
      netWorthCents: 1_500_000,
      seasons: 1,
    });
    expect(CIRCLE_STANDING_THRESHOLDS["billy-durand"]).toEqual({
      netWorthCents: 2_000_000,
      seasons: 1,
    });
    expect(CIRCLE_STANDING_THRESHOLDS["joe-kenneday"]).toEqual({
      netWorthCents: 1_500_000,
      seasons: 0,
    });
    expect(CIRCLE_STANDING_THRESHOLDS["art-cotton"]).toEqual({
      netWorthCents: 3_000_000,
      seasons: 2,
    });
    // The census: every investor in every era's register carries
    // a threshold, so the standing-alone road stands in all nine
    // eras — 58 names in all.
    let census = 0;
    for (const era of [1, 2, 3, 4, 5, 6, 7, 8, 9]) {
      for (const investor of data.circleRosters[era]!.investors) {
        census += 1;
        expect(
          CIRCLE_STANDING_THRESHOLDS[investor.id],
          `${investor.id} (Era ${era})`
        ).toBeDefined();
      }
    }
    expect(census).toBe(58);
    expect(Object.keys(CIRCLE_STANDING_THRESHOLDS)).toHaveLength(58);
  });

  it("readies a later era's standing-alone road at its derived figures, and bars it under a stain", () => {
    const founded = foundFirm();
    const barook2 = data.circleRosters[2]!.investors.find(
      (i) => i.id === "bernard-barook-2"
    )!;
    // Era 2's top rung, derived at ×1.4: $70,000 and 3 seasons.
    const below: GameState = {
      ...founded,
      cashCents: 6_000_000,
      currentDate: "1940-06-03",
    };
    const belowStanding = introductionStanding(
      data,
      below,
      barook2,
      getNetWorthCents(data, below)
    );
    expect(belowStanding.standingThreshold).toEqual({
      netWorthCents: 7_000_000,
      seasons: 3,
    });
    expect(belowStanding.standingReady).toBe(false);

    const at: GameState = { ...below, cashCents: 8_000_000 };
    expect(
      introductionStanding(data, at, barook2, getNetWorthCents(data, at))
        .standingReady
    ).toBe(true);

    const stained: GameState = {
      ...at,
      bankruptcy: {
        ...at.bankruptcy,
        events: [
          {
            judgment: judgmentLiteral("1939-05-01"),
            resolvedOn: "1939-05-01",
            road: "carryOn",
          },
        ],
      },
    };
    expect(
      introductionStanding(
        data,
        stained,
        barook2,
        getNetWorthCents(data, stained)
      ).standingReady
    ).toBe(false);
  });

  it("reads the market road by the label's own words against the loaded companies", () => {
    const founded = foundFirm();
    const cotton = data.circleRosters[1]!.investors.find(
      (i) => i.id === "art-cotton"
    )!;
    const names = introductionStanding(
      data,
      founded,
      cotton,
      getNetWorthCents(data, founded)
    ).marketCompanyNames;
    // The grain and railroad trades, read on the Invented Century:
    // the grain company's name and the railroad company's industry.
    expect(names).toContain("Empire Grain and Milling Company");
    expect(names).toContain("Apex and Lakes Railway Company");

    const meenan = data.circleRosters[1]!.investors.find(
      (i) => i.id === "mickey-meenan"
    )!;
    const holding: GameState = {
      ...founded,
      currentDate: "1928-03-05",
      holdings: {
        "liberty-radio": { shares: 10, totalCostBasisCents: 100_00 },
      },
    };
    const inSpan = introductionStanding(
      data,
      holding,
      meenan,
      getNetWorthCents(data, holding)
    );
    expect(inSpan.spanOpen).toBe(true);
    expect(inSpan.marketReady).toBe(true);
    expect(inSpan.marketCompanyNames).toContain("Liberty Radio Corporation");
    expect(inSpan.meetable).toBe(true);

    const beforeSpan: GameState = { ...holding, currentDate: "1928-02-06" };
    const shut = introductionStanding(
      data,
      beforeSpan,
      meenan,
      getNetWorthCents(data, beforeSpan)
    );
    expect(shut.spanOpen).toBe(false);
    expect(shut.meetable).toBe(false);
  });

  it("readies a bridge through a seated open circle member", () => {
    // Kenneday's register names Meenan as his circle bridge:
    // meet Meenan first (Clara Bowtie's word carries him at his
    // span's opening), and Kenneday's road stands ready on the
    // acquaintance.
    let s = foundFirm();
    s = { ...s, currentDate: "1928-03-03" };
    const met = meetCircleInvestor(data, s, "mickey-meenan");
    expect(met.ok).toBe(true);
    const kenneday = data.circleRosters[1]!.investors.find(
      (i) => i.id === "joe-kenneday"
    )!;
    const standing = introductionStanding(
      data,
      met.state,
      kenneday,
      getNetWorthCents(data, met.state)
    );
    expect(standing.bridgeMemberName).toBe("Mickey Meenan");
    expect(standing.meetable).toBe(true);
  });
});

describe("the meeting (Decisions 86, 88)", () => {
  it("seats the member with his band's purse and the meeting's warmed regard, no firm cent moved", () => {
    const founded = withClientAccount(
      foundFirm(),
      constructedClientAccount("will-rogerson", 72)
    );
    const firmCashBefore = founded.cashCents;
    const met = meetCircleInvestor(data, founded, "bernard-barook");
    expect(met.ok).toBe(true);
    const member = circleMemberOf(met.state.circle, "bernard-barook");
    expect(member).not.toBeNull();
    // Era-defining purse, and regard seated at 45 warmed by the
    // attention of being met — a slow man's +1.
    expect(member!.account.cashCents).toBe(2_500_000);
    expect(member!.account.standing).toBe(46);
    expect(member!.account.closedDate).toBeNull();
    // The purse is the member's own money: the firm's cash and
    // commission counters stand exactly where they stood.
    expect(met.state.cashCents).toBe(firmCashBefore);
    expect(met.state.cumulativeClientCommissionsCents).toBe(
      founded.cumulativeClientCommissionsCents
    );
  });

  it("refuses a meeting no road readies", () => {
    const founded = foundFirm();
    const met = meetCircleInvestor(data, founded, "jesse-livermoor");
    expect(met.ok).toBe(false);
    expect(circleMemberOf(met.state.circle, "jesse-livermoor")).toBeNull();
  });

  it("names a declined meeting to a seated house in all three records, and to no one on an empty street", () => {
    const withStreet = declineCircleInvestor(data, foundFirm(3), "joe-kenneday");
    expect(withStreet.ok).toBe(true);
    expect(withStreet.state.circle.withdrawnUntil["joe-kenneday"]).toBe(
      "1926-04-02"
    );
    const named = withStreet.state.circle.withdrawnTo["joe-kenneday"];
    expect(named).toBeTruthy();
    expect(
      withStreet.state.rivals.houses.some((h) => h.name === named)
    ).toBe(true);
    expect(withStreet.state.rivals.inheritances).toHaveLength(1);
    expect(withStreet.state.rivals.inheritances[0]!.kind).toBe(
      "circleDeclined"
    );
    expect(withStreet.state.rivals.inheritances[0]!.subjectName).toBe(
      "Joe Kenneday"
    );

    const emptyStreet = declineCircleInvestor(data, foundFirm(0), "joe-kenneday");
    expect(emptyStreet.ok).toBe(true);
    expect(emptyStreet.state.circle.withdrawnUntil["joe-kenneday"]).toBe(
      "1926-04-02"
    );
    expect(emptyStreet.state.circle.withdrawnTo["joe-kenneday"]).toBeUndefined();
    expect(emptyStreet.state.rivals.inheritances).toHaveLength(0);
  });
});

describe("the monthly judgment (Decision 86)", () => {
  function stepWeeks(state: GameState, weeks: number): GameState {
    let s = state;
    for (let i = 0; i < weeks; i++) {
      s = advanceOneWeek(data, s).state;
    }
    return s;
  }

  it("warms a kept member and cools a strained one, once a month", () => {
    // Kept: his account seated in a book of its own — one circle
    // account and nothing else stands in it, within the measure.
    const seated = seatCircleMemberBroker(
      stateWithBarookMet(),
      "bernard-barook",
      "broker-x"
    );
    expect(seated.ok).toBe(true);
    const kept = stepWeeks(seated.state, 5);
    expect(kept.currentDate.startsWith("1926-02")).toBe(true);
    expect(
      circleMemberOf(kept.circle, "bernard-barook")!.account.standing
    ).toBe(47);

    // Strained: the head broker's book holds the founding's three
    // key accounts, the constructed bridge account, the February
    // arrival, and the member — past five — and the judgment
    // cools him instead.
    const strained = stepWeeks(stateWithBarookMet(), 5);
    expect(
      circleMemberOf(strained.circle, "bernard-barook")!.account.standing
    ).toBe(45);
  });

  it("closes an emptied account at the judgment and names the custom away", () => {
    let s = stateWithBarookMet(3);
    s = {
      ...s,
      circle: {
        ...s.circle,
        members: s.circle.members.map((m) =>
          m.investorId === "bernard-barook"
            ? { ...m, account: { ...m.account, standing: 0 } }
            : m
        ),
      },
    };
    const stepped = stepWeeks(s, 5);
    const closed = circleMemberOf(stepped.circle, "bernard-barook")!;
    expect(closed.account.closedDate).not.toBeNull();
    expect(stepped.circle.withdrawnUntil["bernard-barook"]).toBeTruthy();
    expect(
      stepped.rivals.inheritances.some((e) => e.kind === "circleEmptied")
    ).toBe(true);
    expect(
      stepped.weekNotices.some((n) =>
        n.text.includes("An Account Closed in the Circle")
      )
    ).toBe(true);
  });

  it("runs deterministically: the same constructed month judges the same twice", () => {
    const a = stepWeeks(stateWithBarookMet(2), 9);
    const b = stepWeeks(stateWithBarookMet(2), 9);
    expect(JSON.stringify(a.circle)).toBe(JSON.stringify(b.circle));
    expect(JSON.stringify(a.rivals)).toBe(JSON.stringify(b.rivals));
  });
});

describe("counsel (Decision 87)", () => {
  function confidantState(): GameState {
    const met = stateWithBarookMet();
    return {
      ...met,
      circle: {
        ...met.circle,
        members: met.circle.members.map((m) =>
          m.investorId === "bernard-barook"
            ? { ...m, account: { ...m.account, standing: 80 } }
            : m
        ),
      },
    };
  }

  it("opens only at A Confidant", () => {
    const met = stateWithBarookMet();
    const asked = askCircleCounsel(data, met, "bernard-barook", "market");
    expect(asked.ok).toBe(false);
  });

  it("deals a priced name and a round lot from his field, standing a fortnight, deterministically", () => {
    const s = confidantState();
    const dealt = askCircleCounsel(data, s, "bernard-barook", "market");
    expect(dealt.ok).toBe(true);
    const member = circleMemberOf(dealt.state.circle, "bernard-barook")!;
    const offer = standingCounselOf(member)!;
    expect(offer).not.toBeNull();
    expect([10, 20, 25, 50]).toContain(offer.shares);
    expect(offer.dealtOn).toBe("1926-01-02");
    expect(offer.expiresOn).toBe("1926-01-16");
    expect(
      getPriceQuoteOnDate(data, offer.companyID, "1926-01-02")
    ).not.toBeNull();
    const dealtAgain = askCircleCounsel(data, s, "bernard-barook", "market");
    const offerAgain = standingCounselOf(
      circleMemberOf(dealtAgain.state.circle, "bernard-barook")!
    )!;
    expect(offerAgain.companyID).toBe(offer.companyID);
    expect(offerAgain.shares).toBe(offer.shares);
    expect(offerAgain.text).toBe(offer.text);
  });

  it("works the counsel into his account as an urged lot, the commission crossing alone", () => {
    const s = confidantState();
    const dealt = askCircleCounsel(data, s, "bernard-barook", "market");
    const offer = standingCounselOf(
      circleMemberOf(dealt.state.circle, "bernard-barook")!
    )!;
    const firmCashBefore = dealt.state.cashCents;
    const worked = workCircleCounsel(data, dealt.state, "bernard-barook");
    expect(worked.ok).toBe(true);
    const member = circleMemberOf(worked.state.circle, "bernard-barook")!;
    const holding = member.account.holdings[offer.companyID]!;
    expect(holding.shares).toBe(offer.shares);
    expect(holding.urgedShares).toBe(offer.shares);
    expect(holding.urgedCostCents).toBeGreaterThan(0);
    // The commission, and only the commission, crossed to the firm.
    const commission = worked.state.cashCents - firmCashBefore;
    expect(commission).toBeGreaterThan(0);
    expect(commission).toBe(member.account.commissionEarnedForFirmCents);
    // ...and it stands on the serving broker's tally (Decision 93).
    expect(rosterOf(worked.state).brokers[0]!.periodCommissionCents).toBe(
      commission
    );
    // The execution landed: a slow man's +1 on 80.
    expect(member.account.standing).toBe(81);
    expect(standingCounselOf(member)).toBeNull();
  });

  it("lets a counsel lapse at its expiry morning, the neglect landing there", () => {
    const s = confidantState();
    const dealt = askCircleCounsel(data, s, "bernard-barook", "market");
    let stepped = dealt.state;
    for (let i = 0; i < 2; i++) {
      stepped = advanceOneWeek(data, stepped).state;
    }
    expect(stepped.currentDate).toBe("1926-01-16");
    const member = circleMemberOf(stepped.circle, "bernard-barook")!;
    expect(member.counsels[0]!.ignoredOn).toBe("1926-01-16");
    expect(member.account.standing).toBe(79);
  });

  it("heeds Meenan's warning instead of trading on it: no money moves, the attention lands", () => {
    let s = foundFirm();
    // The morning Liberty Radio lists: the first morning his
    // market stands priced on the Invented Century.
    s = { ...s, currentDate: "1928-06-02" };
    const met = meetCircleInvestor(data, s, "mickey-meenan");
    expect(met.ok).toBe(true);
    const raised: GameState = {
      ...met.state,
      circle: {
        ...met.state.circle,
        members: met.state.circle.members.map((m) =>
          m.investorId === "mickey-meenan"
            ? { ...m, account: { ...m.account, standing: 90 } }
            : m
        ),
      },
    };
    const dealt = askCircleCounsel(data, raised, "mickey-meenan", "market");
    expect(dealt.ok).toBe(true);
    const offer = standingCounselOf(
      circleMemberOf(dealt.state.circle, "mickey-meenan")!
    )!;
    expect(offer.inverted).toBe(true);
    expect(offer.companyID).toBe("liberty-radio");
    const firmCashBefore = dealt.state.cashCents;
    const memberCashBefore = circleMemberOf(
      dealt.state.circle,
      "mickey-meenan"
    )!.account.cashCents;
    const heeded = workCircleCounsel(data, dealt.state, "mickey-meenan");
    expect(heeded.ok).toBe(true);
    const member = circleMemberOf(heeded.state.circle, "mickey-meenan")!;
    expect(heeded.state.cashCents).toBe(firmCashBefore);
    expect(member.account.cashCents).toBe(memberCashBefore);
    expect(Object.keys(member.account.holdings)).toHaveLength(0);
    // A quick man's attention: +3 on 90.
    expect(member.account.standing).toBe(93);
  });
});

describe("Era 1 counsel line banks (the port, Decisions 84 to 90)", () => {
  // The morning Liberty Radio lists: every Era 1 field but one
  // stands priced on the Invented Century by this morning.
  // Durand's motor name lists in the spring of 1929, so his
  // morning stands later — each man is dealt on a morning his
  // own field stands priced.
  const ASK_DATE = "1928-06-02";
  const ASK_DATES: Record<string, string> = {
    "billy-durand": "1929-06-01",
  };

  function confidantState(
    investorId: string,
    era: number,
    date: string
  ): GameState {
    const founded = foundFirm();
    const member: CircleMemberState = {
      investorId,
      era,
      metOn: "1926-01-02",
      counsels: [],
      account: {
        id: investorId,
        joinedDate: "1926-01-02",
        closedDate: null,
        brokerId: null,
        standing: 90,
        cashCents: 0,
        holdings: {},
        ordersExecuted: 0,
        commissionEarnedForFirmCents: 0,
        history: [],
      },
    };
    return {
      ...founded,
      currentDate: date,
      circle: { ...founded.circle, era, members: [member] },
    };
  }

  function filledLines(
    investorId: string,
    ask: CounselAsk,
    companyName: string,
    shares: number
  ): string[] {
    return ERA1_COUNSEL_BANKS[investorId]![ask].map((line) =>
      line
        .replaceAll("{company}", companyName)
        .replaceAll("{shares}", String(shares))
    );
  }

  function deal(investorId: string, ask: CounselAsk, withHolding = false) {
    let s = confidantState(investorId, 1, ASK_DATES[investorId] ?? ASK_DATE);
    if (withHolding) {
      // Learn a priced name from his market dealing, then hold
      // it, so the book ask has a position to read.
      const probe = askCircleCounsel(data, s, investorId, "market");
      expect(probe.ok).toBe(true);
      const probeOffer = standingCounselOf(
        circleMemberOf(probe.state.circle, investorId)!
      )!;
      s = {
        ...s,
        holdings: {
          [probeOffer.companyID]: {
            shares: 100,
            totalCostBasisCents: 100_000,
          },
        },
      };
    }
    const dealt = askCircleCounsel(data, s, investorId, ask);
    expect(dealt.ok).toBe(true);
    return standingCounselOf(
      circleMemberOf(dealt.state.circle, investorId)!
    )!;
  }

  it("seats exactly Era 1's six, three asks of three lines each, slots only for the company and the lot", () => {
    expect(Object.keys(ERA1_COUNSEL_BANKS).sort()).toEqual(
      data.circleRosters[1]!.investors.map((i) => i.id).sort()
    );
    let total = 0;
    for (const bank of Object.values(ERA1_COUNSEL_BANKS)) {
      for (const ask of ["market", "company", "book"] as CounselAsk[]) {
        expect(bank[ask]).toHaveLength(3);
        for (const line of bank[ask]) {
          total += 1;
          expect(line.length).toBeGreaterThan(0);
          for (const slot of line.match(/\{[a-z]+\}/g) ?? []) {
            expect(["{company}", "{shares}"]).toContain(slot);
          }
        }
      }
    }
    expect(total).toBe(54);
  });

  it("deals each of Era 1's six from his own bank, member by member and ask by ask", () => {
    for (const investor of data.circleRosters[1]!.investors) {
      for (const ask of ["market", "company"] as CounselAsk[]) {
        const offer = deal(investor.id, ask);
        expect(
          filledLines(investor.id, ask, offer.companyName, offer.shares)
        ).toContain(offer.text);
        expect(offer.text).not.toContain("{company}");
        expect(offer.text).not.toContain("{shares}");
        // The composed form no longer speaks for a banked member.
        expect(offer.text).not.toContain("stand behind the word");
      }
      const bookOffer = deal(investor.id, "book", true);
      expect(
        filledLines(
          investor.id,
          "book",
          bookOffer.companyName,
          bookOffer.shares
        )
      ).toContain(bookOffer.text);
    }
  });

  it("deals Meenan's counsel from his warning banks, the inversion standing in the following", () => {
    const offer = deal("mickey-meenan", "market");
    expect(offer.inverted).toBe(true);
    expect(
      filledLines(
        "mickey-meenan",
        "market",
        offer.companyName,
        offer.shares
      )
    ).toContain(offer.text);
  });

  it("leaves a later era's confidant speaking the composed form — no bank stands for him", () => {
    expect(ERA1_COUNSEL_BANKS["bernard-barook-2"]).toBeUndefined();
    const s = confidantState("bernard-barook-2", 2, "1937-01-02");
    const dealt = askCircleCounsel(data, s, "bernard-barook-2", "market");
    expect(dealt.ok).toBe(true);
    const offer = standingCounselOf(
      circleMemberOf(dealt.state.circle, "bernard-barook-2")!
    )!;
    const investor = data.circleRosters[2]!.investors.find(
      (i) => i.id === "bernard-barook-2"
    )!;
    expect(offer.text.startsWith(investor.counselCharacter)).toBe(true);
    expect(offer.text).toContain("stand behind the word");
  });
});

describe("the urged settlement (Decision 87)", () => {
  const barook = data.circleRosters[1]!.investors.find(
    (i) => i.id === "bernard-barook"
  )!;

  function memberWithUrgedLot() {
    return {
      investorId: "bernard-barook",
      era: 1,
      metOn: "1926-01-02",
      counsels: [],
      account: {
        id: "bernard-barook",
        joinedDate: "1926-01-02",
        closedDate: null,
        brokerId: null,
        standing: 50,
        cashCents: 0,
        holdings: {
          "liberty-radio": {
            shares: 100,
            totalCostBasisCents: 50_000,
            urgedShares: 40,
            urgedCostCents: 20_000,
          },
        },
        ordersExecuted: 0,
        commissionEarnedForFirmCents: 0,
        history: [],
      },
    };
  }

  it("judges a gain on the urged slice alone, pro-rata", () => {
    const member = memberWithUrgedLot();
    // Sell 50 of 100 at $300.00 of proceeds: the urged 40 ride
    // first — $240.00 of proceeds against $200.00 of urged cost.
    const settled = settleCircleUrgedSale(
      member,
      barook,
      "liberty-radio",
      "Liberty Radio",
      member.account.holdings["liberty-radio"],
      50,
      30_000,
      "1926-02-01"
    );
    expect(settled.urgedSold).toBe(40);
    expect(settled.urgedProceedsCents).toBe(24_000);
    expect(settled.member.account.standing).toBe(51); // urgedGain, slow: +1
    const holding = settled.member.account.holdings["liberty-radio"]!;
    expect(holding.urgedShares).toBe(0);
    expect(holding.urgedCostCents).toBe(0);
  });

  it("judges a loss on the urged slice alone, pro-rata", () => {
    const member = memberWithUrgedLot();
    const settled = settleCircleUrgedSale(
      member,
      barook,
      "liberty-radio",
      "Liberty Radio",
      member.account.holdings["liberty-radio"],
      50,
      10_000,
      "1926-02-01"
    );
    expect(settled.urgedProceedsCents).toBe(8_000);
    expect(settled.member.account.standing).toBe(48); // urgedLoss, slow: -2
  });

  it("settles a partial sale's urged slice in proportion", () => {
    const member = memberWithUrgedLot();
    const settled = settleCircleUrgedSale(
      member,
      barook,
      "liberty-radio",
      "Liberty Radio",
      member.account.holdings["liberty-radio"],
      20,
      15_000,
      "1926-02-01"
    );
    expect(settled.urgedSold).toBe(20);
    expect(settled.urgedProceedsCents).toBe(15_000);
    const holding = settled.member.account.holdings["liberty-radio"]!;
    expect(holding.urgedShares).toBe(20);
    expect(holding.urgedCostCents).toBe(10_000);
  });
});

describe("member trades (Decisions 86, 98)", () => {
  it("settles inside the segregated account and lands the execution", () => {
    const s = stateWithBarookMet();
    const firmCashBefore = s.cashCents;
    const traded = placeCircleMemberTrade(
      data,
      s,
      "bernard-barook",
      "dunmore-telephone",
      "buy",
      10
    );
    expect(traded.ok).toBe(true);
    const member = circleMemberOf(traded.state.circle, "bernard-barook")!;
    expect(member.account.holdings["dunmore-telephone"]!.shares).toBe(10);
    expect(member.account.holdings["dunmore-telephone"]!.urgedShares).toBe(0);
    expect(member.account.standing).toBe(47); // execution, slow: +1 on 46
    expect(traded.state.cashCents).toBeGreaterThan(firmCashBefore);
    expect(
      traded.state.cashCents - firmCashBefore
    ).toBe(member.account.commissionEarnedForFirmCents);
  });

  it("refuses a purchase his segregated cash cannot cover, the firm's cash untouched", () => {
    const s = stateWithBarookMet();
    const traded = placeCircleMemberTrade(
      data,
      s,
      "bernard-barook",
      "dunmore-telephone",
      "buy",
      10_000_000
    );
    expect(traded.ok).toBe(false);
    expect(traded.state.cashCents).toBe(s.cashCents);
  });
});

describe("exits and warmth (Decisions 90, 101)", () => {
  it("closes Livermoor on his record's morning and keeps his final regard as the circle's warmth", () => {
    let s = foundFirm();
    s = {
      ...s,
      cashCents: 5_000_000,
      currentDate: "1934-03-03",
      dateIndex: data.dates.indexOf("1934-03-03"),
    };
    const met = meetCircleInvestor(data, s, "jesse-livermoor");
    expect(met.ok).toBe(true);
    const stepped = advanceOneWeek(data, met.state).state;
    expect(stepped.currentDate).toBe("1934-03-10");
    const member = circleMemberOf(stepped.circle, "jesse-livermoor")!;
    expect(member.account.closedDate).not.toBeNull();
    expect(circleWarmthCarried(stepped.circle)).toBe(member.account.standing);
    expect(
      member.account.history.some((h) =>
        h.summary.includes("final standing with the house")
      )
    ).toBe(true);
    expect(
      stepped.weekNotices.some((n) =>
        n.text.includes("A Fall in the Circle")
      )
    ).toBe(true);
  });

  it("hands on the best regard standing, never less than the warmth that came in", () => {
    const empty = foundFirm().circle;
    expect(circleWarmthHandedOn(empty)).toBeNull();
    const warmedIn = { ...empty, warmthCarriedIn: 62 };
    expect(circleWarmthHandedOn(warmedIn)).toBe(62);
    const met = stateWithBarookMet();
    expect(circleWarmthHandedOn(met.circle)).toBe(46);
    const both = {
      ...met.circle,
      warmthCarriedIn: 62,
    };
    expect(circleWarmthHandedOn(both)).toBe(62);
  });
});

describe("the Era Card's Circle line", () => {
  it("cuts the frozen warmth at the settled thresholds into the era's words", () => {
    const base = computeEraClose(data, foundFirm(), {
      era: 1,
      closingDate: "1936-12-26",
      closedByJudgment: false,
      judgmentDate: null,
    });
    expect(recordBands({ ...base, circleWarmthAtClose: 72 }).innerCircle).toBe(
      "Close"
    );
    expect(recordBands({ ...base, circleWarmthAtClose: 50 }).innerCircle).toBe(
      "Cordial"
    );
    expect(recordBands({ ...base, circleWarmthAtClose: 20 }).innerCircle).toBe(
      "Distant"
    );
    expect(
      recordBands({ ...base, circleWarmthAtClose: null }).innerCircle
    ).toBe("Distant");
    // A record frozen before the circle stood carries no warmth
    // field at all and keeps the Step 5 standing.
    const legacy = { ...base } as Record<string, unknown>;
    delete legacy.circleWarmthAtClose;
    expect(
      recordBands(legacy as never).innerCircle
    ).toBe("Distant");
  });

  it("freezes the living circle into the record at the close", () => {
    const s = stateWithBarookMet();
    const record = computeEraClose(data, s, {
      era: 1,
      closingDate: "1936-12-26",
      closedByJudgment: false,
      judgmentDate: null,
    });
    expect(record.circleWarmthAtClose).toBe(46);
    expect(record.circleMembersAtClose).toEqual([
      { name: "Bernard Barook", regard: 46, departed: false },
    ]);
    expect(recordBands(record).innerCircle).toBe("Cordial");

    const neverMet = computeEraClose(data, foundFirm(), {
      era: 1,
      closingDate: "1936-12-26",
      closedByJudgment: false,
      judgmentDate: null,
    });
    expect(neverMet.circleWarmthAtClose).toBeNull();
    expect(neverMet.circleMembersAtClose).toEqual([]);
    expect(recordBands(neverMet).innerCircle).toBe("Distant");
  });

  it("carries the circle across the Era 1 changeover: the era turns, the warmth comes in, the card reads it", () => {
    // The state is constructed at the era's last month with the
    // member standing warmed — the monthly warming that brought
    // him there is proven in the judgment tests above; this proof
    // is the turn itself: the freeze, the departure, the warmth
    // handed on.
    let s = stateWithBarookMet();
    s = {
      ...s,
      currentDate: "1936-12-05",
      dateIndex: data.dates.indexOf("1936-12-05"),
      circle: {
        ...s.circle,
        members: s.circle.members.map((m) =>
          m.investorId === "bernard-barook"
            ? { ...m, account: { ...m.account, standing: 88 } }
            : m
        ),
      },
    };
    let entered: number | null = null;
    let guard = 0;
    while (entered === null && guard < 12) {
      const step = advanceOneWeek(data, s);
      s = step.state;
      entered = step.enteredEra;
      guard += 1;
    }
    expect(entered).toBe(2);
    const record = s.eraCloseRecords.find((r) => r.era === 1)!;
    expect(record).toBeTruthy();
    // His era_transition record closed him in the crossing week,
    // departed at the close, and the warmth the era hands on is
    // his final regard entire.
    expect(record.circleWarmthAtClose).toBe(88);
    expect(record.circleMembersAtClose).toHaveLength(1);
    expect(record.circleMembersAtClose![0]!.name).toBe("Bernard Barook");
    expect(record.circleMembersAtClose![0]!.departed).toBe(true);
    expect(record.circleMembersAtClose![0]!.regard).toBe(88);
    expect(recordBands(record).innerCircle).toBe("Close");
    // The new era's circle opens on the warmth the old one handed on.
    expect(s.circle.era).toBe(2);
    expect(s.circle.warmthCarriedIn).toBe(88);
  });
});

describe("the judgment's ceiling on the circle (Decision 86)", () => {
  it("caps every standing member's regard at a Carry On, member money untouched", () => {
    let s = stateWithBarookMet();
    s = {
      ...s,
      circle: {
        ...s.circle,
        members: s.circle.members.map((m) =>
          m.investorId === "bernard-barook"
            ? { ...m, account: { ...m.account, standing: 80 } }
            : m
        ),
      },
      bankruptcy: {
        ...s.bankruptcy,
        pendingJudgment: judgmentLiteral(s.currentDate),
      },
    };
    const carried = applyCarryOn(data, s);
    expect(carried.ok).toBe(true);
    const member = circleMemberOf(carried.state.circle, "bernard-barook")!;
    expect(member.account.standing).toBe(20);
    expect(member.account.cashCents).toBe(2_500_000);
    expect(carried.message).toContain("carries on");
    expect(
      carried.state.history[0]!.summary.includes("The circle felt the fall")
    ).toBe(true);
  });
});

describe("the save migration (Step 8)", () => {
  it("seats the social books onto a pre-Step-8 save from the state it carries, no cent moved", () => {
    let s = foundFirm(4);
    for (let i = 0; i < 6; i++) {
      s = advanceOneWeek(data, s).state;
    }
    const legacy = JSON.parse(JSON.stringify(s)) as Record<string, unknown>;
    delete legacy.circle;
    delete legacy.rivals;
    const migrated = ensureFullGameBooks(
      data,
      legacy as unknown as GameState
    );
    expect(migrated.circle.era).toBe(1);
    expect(migrated.circle.openedOn).toBe(migrated.currentDate);
    expect(migrated.circle.members).toEqual([]);
    expect(migrated.circle.warmthCarriedIn).toBeNull();
    expect(migrated.rivals.seatedFromStandingConfig).toBe(true);
    expect(migrated.rivals.chosenCount).toBe(0);
    expect(migrated.rivals.houses).toEqual([]);
    // No cent moved anywhere the save carries money.
    expect(migrated.cashCents).toBe(s.cashCents);
    expect(JSON.stringify(migrated.holdings)).toBe(
      JSON.stringify(s.holdings)
    );
    expect(JSON.stringify(migrated.clientBook)).toBe(
      JSON.stringify(s.clientBook)
    );
  });

  it("passes a save already carrying the books through untouched", () => {
    const s = stateWithBarookMet(3);
    const passed = ensureFullGameBooks(data, s);
    expect(passed.circle).toBe(s.circle);
    expect(passed.rivals).toBe(s.rivals);
  });
});
