import { readFileSync } from "node:fs";
import { resolve } from "node:path";
import { describe, expect, it } from "vitest";
import {
  TECH_TREE_FAMILIES,
  TECH_TREE_NODES,
  techNodeById,
  type TechNode,
} from "../data/techTree";
import {
  returnTechNode,
  seatTechTreeFromLegacyFields,
  takeTechNode,
  techHoldingFor,
  techLeaseChargeCents,
  techNodeRateCentsOn,
  techNodeStanding,
} from "./techTree";
import {
  DEFAULT_BROKER_APPEARANCE,
  advanceOneWeek,
  createNewGame,
  ensureFullGameBooks,
  executeFirmTrade,
  indexCenturyData,
  indexEraData,
  settleFixtureLeases,
} from "./marketEngine";
import type {
  CompanyDescriptionsFile,
  EraClientRosterFile,
  GameState,
  LoadedEraData,
  MarketPack,
  NewsDeck,
  TechHolding,
} from "./types";

/**
 * Step 6 — Technology Tree (register rows R6/R7; Decisions
 * 188–230, the 0.14.x line). The register as ported, the
 * qualification law entire — date, prerequisite, cash, the era
 * event, and the size measure, each proven — the lease charges
 * through Step 3's fixture machinery, the desk-form election,
 * the Bloomberg term, the chains' unwinding, the per-seat
 * services, the generalized cut-off, the Step 3 migration, and
 * a full-century traversal with a buying firm. Every figure
 * asserted here stands in the settled register (the Flutter
 * build's house_state.dart catalog) or in the decisions
 * themselves.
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

const era1Data = loadRealEra1Data();

/** A founded firm's state, moved to a morning with a cash figure and a tree book of the test's own seating: the qualification roads read the state alone. */
function stateAt(
  currentDate: string,
  cashCents: number,
  holdings: TechHolding[] = []
): GameState {
  const base = createNewGame(era1Data, {
    firmName: "Qualification House",
    tier: "Standard",
    broker: DEFAULT_BROKER_APPEARANCE,
    assistantId: "mabel",
  });
  return {
    ...base,
    currentDate,
    cashCents,
    techTree: { holdings },
  };
}

function node(id: string): TechNode {
  const found = techNodeById(id);
  if (!found) throw new Error(`register node missing: ${id}`);
  return found;
}

describe("Stocks Dynasty Step 6 — the register as ported", () => {
  it("carries 55 nodes in 13 families, every node in exactly one family, every family reference resolving", () => {
    expect(TECH_TREE_NODES.length).toBe(55);
    expect(TECH_TREE_FAMILIES.length).toBe(13);
    const seated: string[] = [];
    for (const family of TECH_TREE_FAMILIES) {
      for (const id of family.nodeIds) {
        expect(techNodeById(id)).not.toBeNull();
        seated.push(id);
      }
    }
    expect(seated.length).toBe(55);
    expect(new Set(seated).size).toBe(55);
    expect(new Set(seated)).toEqual(
      new Set(TECH_TREE_NODES.map((n) => n.id))
    );
    expect(TECH_TREE_FAMILIES.map((f) => f.name)).toEqual([
      "The Ticker Chain",
      "The Board Family",
      "The Room Fixtures",
      "The Bookkeeping Machines",
      "The Telephone Family",
      "The Message Family",
      "The Desk Screens",
      "The Reading Machine",
      "The Routing Line",
      "The Connections",
      "The Wire and the Website",
      "The Back Office",
      "The Standing Guard",
    ]);
  });

  it("resolves every prerequisite, and steps the two chains in their order", () => {
    for (const n of TECH_TREE_NODES) {
      if (n.requiresId) expect(techNodeById(n.requiresId)).not.toBeNull();
      if (n.alsoRequiresId) {
        expect(techNodeById(n.alsoRequiresId)).not.toBeNull();
      }
    }
    expect(node("desk-workstation-second").requiresId).toBe(
      "desk-workstation"
    );
    expect(node("desk-workstation-fourth").requiresId).toBe(
      "desk-workstation-third"
    );
    expect(node("bloomberg-terminal-second").requiresId).toBe(
      "bloomberg-terminal"
    );
    expect(node("bloomberg-terminal-fourth").requiresId).toBe(
      "bloomberg-terminal-third"
    );
    expect(node("order-management-system").requiresId).toBe(
      "fix-connectivity"
    );
    expect(node("client-portal").requiresId).toBe("firm-website");
    expect(node("electronic-mail").requiresId).toBe("worm-email-archive");
    expect(node("social-media-presence").requiresId).toBe(
      "worm-email-archive"
    );
    expect(node("cybersecurity").requiresId).toBe("internet-connection");
    expect(node("television-color-face").requiresId).toBe(
      "television-console"
    );
  });

  it("carries the ruled figures entire, read from the register", () => {
    const transLux = node("trans-lux");
    expect(transLux.form).toBe("lease");
    expect(transLux.monthlyLeaseCents).toBe(5000);
    expect(transLux.availableFrom).toBe("1927-01-01");

    const coLocation = node("co-location");
    expect(coLocation.monthlyLeaseCents).toBe(120000);
    expect(coLocation.availableFrom).toBe("2010-09-21");
    // Decision 225's size measure, as built: $500,000 of net worth.
    expect(coLocation.netWorthGateCents).toBe(50000000);

    // Decision 228: the T1 line, $750 a month from April 1989,
    // closing to new purchase on June 30, 2021, no gate.
    const t1 = node("t1-line");
    expect(t1.monthlyLeaseCents).toBe(75000);
    expect(t1.availableFrom).toBe("1989-04-01");
    expect(t1.availableUntil).toBe("2021-06-30");
    expect(t1.netWorthGateCents).toBe(0);

    // Decision 203, as built: the firm's website at $7,500 once,
    // keyed January 1, 1996.
    const website = node("firm-website");
    expect(website.form).toBe("purchase");
    expect(website.priceCents).toBe(750000);
    expect(website.availableFrom).toBe("1996-01-01");

    // Decision 190: the reading machine at $30 a seat a month
    // from November 1, 2023.
    const reading = node("reading-machine");
    expect(reading.perSeat).toBe(true);
    expect(reading.monthlyLeaseCents).toBe(3000);
    expect(reading.availableFrom).toBe("2023-11-01");

    // Decision 192: the second line's $5 activation at the taking.
    const secondLine = node("second-telephone-line");
    expect(secondLine.monthlyLeaseCents).toBe(600);
    expect(secondLine.activationCents).toBe(500);

    // Decision 195: the Bloomberg road, $1,600 at its 1999
    // standing keying to $2,665 from January 1, 2025.
    const bloomberg = node("bloomberg-terminal");
    expect(bloomberg.monthlyLeaseCents).toBe(160000);
    expect(bloomberg.leaseRateSeries?.[0]).toEqual({
      from: "1999-01-01",
      monthlyLeaseCents: 160000,
    });
    expect(bloomberg.leaseRateSeries?.at(-1)).toEqual({
      from: "2025-01-01",
      monthlyLeaseCents: 266500,
    });

    // Decision 227: FIX at its register figure, a single payment
    // pricing the implementation.
    const fix = node("fix-connectivity");
    expect(fix.form).toBe("purchase");
    expect(fix.priceCents).toBe(250000);
    expect(fix.registerNode).toBe(true);

    // The Selectric's taking closes January 1, 1988.
    expect(node("ibm-selectric").availableUntil).toBe("1988-01-01");
    expect(node("ibm-selectric").priceCents).toBe(39500);
  });

  it("sets no era-event gate anywhere in the register, and seats the size measure on co-location alone", () => {
    // The groundwork set no node an event gate, and the tree
    // invents none (the reference build's own record); the law's
    // machinery stands proven below on a test node of its own.
    for (const n of TECH_TREE_NODES) {
      expect(n.eventGateDate).toBeNull();
    }
    const gated = TECH_TREE_NODES.filter((n) => n.netWorthGateCents > 0);
    expect(gated.map((n) => n.id)).toEqual(["co-location"]);
    const perSeat = TECH_TREE_NODES.filter((n) => n.perSeat).map(
      (n) => n.id
    );
    expect(new Set(perSeat)).toEqual(
      new Set([
        "trading-turrets",
        "reading-machine",
        "client-relationship-system",
        "blackberry",
      ])
    );
  });
});

describe("Stocks Dynasty Step 6 — the qualification law (Decision 188)", () => {
  it("refuses a node before its date, stating the morning it opens, and nothing moves", () => {
    const state = stateAt("1926-12-25", 1000000);
    const standing = techNodeStanding(state, node("trans-lux"), 0);
    expect(standing.kind).toBe("notYetOfDate");
    expect(standing.words).toBe("Opens Saturday, January 1, 1927");
    const res = takeTechNode(state, "trans-lux", 0);
    expect(res.ok).toBe(false);
    expect(res.state).toBe(state);
  });

  it("refuses a node behind its prerequisite, naming the node that must stand first, and takes it once the prerequisite stands", () => {
    const state = stateAt("1975-06-07", 1000000);
    const standing = techNodeStanding(state, node("radio-desktop-face"), 0);
    expect(standing.kind).toBe("behindPrerequisite");
    expect(standing.unmetPrerequisite?.id).toBe("radio-console");
    // The register names the prerequisite entire, as it names
    // every node: "Radio Receiver, Console".
    expect(standing.words).toContain("Radio Receiver, Console");
    expect(takeTechNode(state, "radio-desktop-face", 0).ok).toBe(false);

    const withRadio = stateAt("1975-06-07", 1000000, [
      { nodeId: "radio-console", takenDate: "1931-02-07", seats: 1 },
    ]);
    const res = takeTechNode(withRadio, "radio-desktop-face", 0);
    expect(res.ok).toBe(true);
    expect(res.state.cashCents).toBe(1000000 - 7500);
    expect(
      techHoldingFor(res.state.techTree, "radio-desktop-face")?.takenDate
    ).toBe("1975-06-07");
  });

  it("refuses a purchase short of its price, and takes it at the price entire", () => {
    const short = stateAt("1996-01-06", 749999);
    expect(
      techNodeStanding(short, node("firm-website"), 0).kind
    ).toBe("shortOfCash");
    expect(takeTechNode(short, "firm-website", 0).ok).toBe(false);

    const exact = stateAt("1996-01-06", 750000);
    const res = takeTechNode(exact, "firm-website", 0);
    expect(res.ok).toBe(true);
    expect(res.state.cashCents).toBe(0);
  });

  it("reads a lease's cash gate on its activation charge alone (Decisions 151, 192)", () => {
    const short = stateAt("1938-07-02", 499);
    expect(
      techNodeStanding(short, node("second-telephone-line"), 0).kind
    ).toBe("shortOfCash");
    expect(takeTechNode(short, "second-telephone-line", 0).ok).toBe(false);

    const exact = stateAt("1938-07-02", 500);
    const res = takeTechNode(exact, "second-telephone-line", 0);
    expect(res.ok).toBe(true);
    // The $5 activation leaves at the taking; the $6 rent does not.
    expect(res.state.cashCents).toBe(0);
    expect(
      techHoldingFor(res.state.techTree, "second-telephone-line")
    ).not.toBeNull();
  });

  it("honors the era-event gate where a node is set one", () => {
    // No node in the register carries one; the law's condition
    // stands proven on a test node of this suite's own seating.
    const gatedNode: TechNode = {
      ...node("internet-connection"),
      id: "test-event-node",
      eventGateDate: "2000-01-01",
    };
    const before = stateAt("1999-06-05", 1000000);
    expect(techNodeStanding(before, gatedNode, 0).kind).toBe("behindEvent");
    const onTheMorning = stateAt("2000-01-01", 1000000);
    expect(techNodeStanding(onTheMorning, gatedNode, 0).kind).toBe(
      "takable"
    );
  });

  it("holds co-location behind the size measure until the firm's net worth stands past $500,000 (Decision 225)", () => {
    const state = stateAt("2010-09-25", 0);
    const below = techNodeStanding(state, node("co-location"), 49999999);
    expect(below.kind).toBe("behindSizeMeasure");
    expect(below.words).toContain("$500,000.00");
    expect(below.words).toContain("$499,999.99");
    expect(takeTechNode(state, "co-location", 49999999).ok).toBe(false);

    const past = techNodeStanding(state, node("co-location"), 50000000);
    expect(past.kind).toBe("takable");
    const res = takeTechNode(state, "co-location", 50000000);
    expect(res.ok).toBe(true);
    expect(res.state.cashCents).toBe(0);
  });

  it("closes a node's taking on its closing morning while a standing holding stands regardless", () => {
    const state = stateAt("2021-07-03", 1000000);
    expect(techNodeStanding(state, node("t1-line"), 0).kind).toBe(
      "closedToNewPurchase"
    );
    expect(takeTechNode(state, "t1-line", 0).ok).toBe(false);

    const held = stateAt("2021-07-03", 1000000, [
      { nodeId: "t1-line", takenDate: "1989-04-01", seats: 1 },
    ]);
    expect(techNodeStanding(held, node("t1-line"), 0).kind).toBe("held");
  });
});

describe("Stocks Dynasty Step 6 — the desk form, the term, and the chains (Decisions 193, 195)", () => {
  it("refuses a Bloomberg taking while a workstation screen stands, and frees the choice when the form's leases go", () => {
    const state = stateAt("1999-01-02", 10000000, [
      { nodeId: "desk-workstation", takenDate: "1988-01-02", seats: 1 },
    ]);
    const standing = techNodeStanding(state, node("bloomberg-terminal"), 0);
    expect(standing.kind).toBe("behindDeskForm");
    expect(standing.words).toBe("The Desk Stands In The Workstation Form");
    expect(takeTechNode(state, "bloomberg-terminal", 0).ok).toBe(false);

    const freed = returnTechNode(state, "desk-workstation");
    expect(freed.ok).toBe(true);
    expect(
      techNodeStanding(freed.state, node("bloomberg-terminal"), 0).kind
    ).toBe("takable");
  });

  it("refuses a workstation taking while a Bloomberg terminal stands", () => {
    const state = stateAt("1999-01-02", 10000000, [
      { nodeId: "bloomberg-terminal", takenDate: "1999-01-02", seats: 1 },
    ]);
    const standing = techNodeStanding(state, node("desk-workstation"), 0);
    expect(standing.kind).toBe("behindDeskForm");
    expect(standing.words).toBe("The Desk Stands In The Bloomberg Form");
  });

  it("holds a Bloomberg taking inside its two-year minimum term and frees it on the term's morning", () => {
    const state = stateAt("2000-06-03", 10000000, [
      { nodeId: "bloomberg-terminal", takenDate: "1999-01-02", seats: 1 },
    ]);
    const refused = returnTechNode(state, "bloomberg-terminal");
    expect(refused.ok).toBe(false);
    expect(refused.outcome).toBe("termStanding");
    expect(refused.message).toContain("January 2, 2001");

    const onTheMorning = stateAt("2001-01-02", 10000000, [
      { nodeId: "bloomberg-terminal", takenDate: "1999-01-02", seats: 1 },
    ]);
    const freed = returnTechNode(onTheMorning, "bloomberg-terminal");
    expect(freed.ok).toBe(true);
    expect(
      techHoldingFor(freed.state.techTree, "bloomberg-terminal")
    ).toBeNull();
  });

  it("unwinds a stepped chain from its end, and refuses a purchase's return entire", () => {
    const state = stateAt("1990-01-06", 10000000, [
      { nodeId: "desk-workstation", takenDate: "1988-01-02", seats: 1 },
      { nodeId: "desk-workstation-second", takenDate: "1988-06-04", seats: 1 },
      { nodeId: "desk-workstation-third", takenDate: "1989-01-07", seats: 1 },
      { nodeId: "radio-console", takenDate: "1931-02-07", seats: 1 },
    ]);
    expect(returnTechNode(state, "desk-workstation").outcome).toBe(
      "chainBlocked"
    );
    expect(returnTechNode(state, "desk-workstation-second").outcome).toBe(
      "chainBlocked"
    );
    const third = returnTechNode(state, "desk-workstation-third");
    expect(third.ok).toBe(true);
    const second = returnTechNode(third.state, "desk-workstation-second");
    expect(second.ok).toBe(true);
    const first = returnTechNode(second.state, "desk-workstation");
    expect(first.ok).toBe(true);

    const purchase = returnTechNode(state, "radio-console");
    expect(purchase.ok).toBe(false);
    expect(purchase.outcome).toBe("notALease");
  });
});

describe("Stocks Dynasty Step 6 — the per-seat services (Decisions 190, 200, 222)", () => {
  it("takes one seat at the cap of the room's desks, and reads the cap on the standing", () => {
    // This build's room holds the head broker's desk alone; the
    // roster that seats further desks is Step 7's machinery, and
    // the cap widens at the one choice point that reads it.
    const state = stateAt("2023-11-04", 1000000);
    const first = takeTechNode(state, "reading-machine", 0);
    expect(first.ok).toBe(true);
    expect(first.outcome).toBe("taken");
    expect(
      techHoldingFor(first.state.techTree, "reading-machine")?.seats
    ).toBe(1);
    expect(
      techNodeStanding(first.state, node("reading-machine"), 0).kind
    ).toBe("seatCapReached");
    expect(takeTechNode(first.state, "reading-machine", 0).ok).toBe(false);
  });

  it("charges a per-seat service once for each seat standing, and lets one seat go at a time", () => {
    const twoSeats: TechHolding = {
      nodeId: "reading-machine",
      takenDate: "2023-11-01",
      seats: 2,
    };
    const charge = techLeaseChargeCents(
      node("reading-machine"),
      twoSeats,
      "2023-11-01",
      "2024-02-01",
      3
    );
    expect(charge.chargeCents).toBe(2 * 3 * 3000);

    const state = stateAt("2024-02-03", 1000000, [twoSeats]);
    const letOne = returnTechNode(state, "reading-machine");
    expect(letOne.ok).toBe(true);
    expect(letOne.outcome).toBe("seatReturned");
    expect(
      techHoldingFor(letOne.state.techTree, "reading-machine")?.seats
    ).toBe(1);
    const letLast = returnTechNode(letOne.state, "reading-machine");
    expect(letLast.ok).toBe(true);
    expect(
      techHoldingFor(letLast.state.techTree, "reading-machine")
    ).toBeNull();
  });
});

describe("Stocks Dynasty Step 6 — the keyed roads (Decisions 151, 195)", () => {
  it("reads the dial-up connection's rate on either side of its June 2001 repricing, and splits a straddling settlement at it", () => {
    const dialUp = node("internet-connection");
    expect(techNodeRateCentsOn(dialUp, "2001-05-26")).toBe(1995);
    expect(techNodeRateCentsOn(dialUp, "2001-06-01")).toBe(2195);
    const charge = techLeaseChargeCents(
      dialUp,
      { nodeId: "internet-connection", takenDate: "2001-04-07", seats: 1 },
      "2001-04-07",
      "2001-08-04",
      3
    );
    expect(charge.segments).toEqual([
      { months: 1, rateCents: 1995 },
      { months: 2, rateCents: 2195 },
    ]);
    expect(charge.chargeCents).toBe(1995 + 2 * 2195);
  });

  it("splits a Bloomberg settlement at the January 2004 keying of its road", () => {
    const bloomberg = node("bloomberg-terminal");
    expect(techNodeRateCentsOn(bloomberg, "2003-12-27")).toBe(160000);
    expect(techNodeRateCentsOn(bloomberg, "2004-01-01")).toBe(170000);
    const charge = techLeaseChargeCents(
      bloomberg,
      { nodeId: "bloomberg-terminal", takenDate: "2003-11-01", seats: 1 },
      "2003-11-01",
      "2004-03-01",
      4
    );
    expect(charge.segments).toEqual([
      { months: 2, rateCents: 160000 },
      { months: 2, rateCents: 170000 },
    ]);
    expect(charge.chargeCents).toBe(2 * 160000 + 2 * 170000);
  });
});

describe("Stocks Dynasty Step 6 — the leases charge through the fixture machinery (Step 3)", () => {
  it("settles a taken lease beside the ticker at the register's figure", () => {
    const base = stateAt("1938-07-02", 100000, [
      { nodeId: "second-telephone-line", takenDate: "1938-07-01", seats: 1 },
    ]);
    const state: GameState = {
      ...base,
      fixtures: {
        leaseSettledThrough: "1938-06-04",
        leaseOwedCents: 0,
        leaseUnpaidRun: 0,
        cumulativeLeasePaidCents: 0,
      },
    };
    const settled = settleFixtureLeases(state, "1938-08-06", 100000);
    // Two ticker months at the black-box rate of $30.00 (the
    // conversion stands eight years past) and one month of the
    // second line at $6.00: the line was taken July 1, inside
    // the period, and its first whole month completes in August.
    expect(settled.fixtures.cumulativeLeasePaidCents).toBe(
      2 * 3000 + 600
    );
    expect(settled.cashCents).toBe(100000 - (2 * 3000 + 600));
    expect(settled.entries[0]?.summary).toContain(
      "one month at $6.00 a month: $6.00."
    );
    expect(
      techHoldingFor(settled.techTree, "second-telephone-line")
    ).not.toBeNull();
  });

  it("ends every taken lease at the cut-off's close while a purchase stands (Decision 194)", () => {
    const base = stateAt("1931-03-07", 0, [
      { nodeId: "trans-lux", takenDate: "1927-01-08", seats: 1 },
      { nodeId: "radio-console", takenDate: "1931-02-07", seats: 1 },
    ]);
    const state: GameState = {
      ...base,
      fixtures: {
        leaseSettledThrough: "1931-02-07",
        leaseOwedCents: 0,
        leaseUnpaidRun: 2,
        cumulativeLeasePaidCents: 0,
      },
    };
    const settled = settleFixtureLeases(state, "1931-03-07", 0);
    expect(settled.fixtures.leaseUnpaidRun).toBe(0);
    expect(settled.fixtures.leaseOwedCents).toBe(3000 + 5000);
    expect(techHoldingFor(settled.techTree, "trans-lux")).toBeNull();
    expect(settled.transLuxOwned).toBe(false);
    // The purchase stands: purchases are permanent, and the
    // cut-off ends leases alone.
    expect(
      techHoldingFor(settled.techTree, "radio-console")
    ).not.toBeNull();
    expect(settled.entries[0]?.summary).toContain(
      "stand cut off — the Trans-Lux Projection Service —"
    );
  });
});

describe("Stocks Dynasty Step 6 — the Step 3 migration", () => {
  it("seats a pre-tree save's standings as holdings at their own mornings, with no cent moved", () => {
    const seated = seatTechTreeFromLegacyFields({
      ...stateAt("1931-02-07", 12345),
      transLuxOwned: true,
      transLuxLeasedSince: "1927-01-08",
      radioOwned: true,
      radioPurchasedDate: "1931-01-03",
    });
    expect(seated.holdings).toEqual([
      { nodeId: "trans-lux", takenDate: "1927-01-08", seats: 1 },
      { nodeId: "radio-console", takenDate: "1931-01-03", seats: 1 },
    ]);
    const empty = seatTechTreeFromLegacyFields(stateAt("1931-02-07", 0));
    expect(empty.holdings).toEqual([]);
  });

  it("runs a migrated save's Trans-Lux through the holding's road exactly once — never double-charged", () => {
    const legacy = stateAt("1931-02-07", 100000, []);
    const saveShape = {
      ...legacy,
      transLuxOwned: true,
      transLuxLeasedSince: "1927-01-08",
      radioOwned: false,
      radioPurchasedDate: null,
      fixtures: {
        leaseSettledThrough: "1931-02-07",
        leaseOwedCents: 0,
        leaseUnpaidRun: 0,
        cumulativeLeasePaidCents: 0,
      },
    } as GameState;
    delete (saveShape as Partial<GameState>).techTree;
    const migrated = ensureFullGameBooks(era1Data, saveShape);
    expect(migrated.techTree.holdings).toEqual([
      { nodeId: "trans-lux", takenDate: "1927-01-08", seats: 1 },
    ]);
    expect(migrated.cashCents).toBe(100000);

    const settled = settleFixtureLeases(migrated, "1931-03-07", 100000);
    // One ticker month at the black-box rate and one Trans-Lux
    // month at $50.00 — charged once, on the holding's road.
    expect(settled.fixtures.cumulativeLeasePaidCents).toBe(3000 + 5000);
    const summary = settled.entries[0]?.summary ?? "";
    expect(
      summary.split("Trans-Lux Projection Service, one month").length - 1
    ).toBe(1);
  });
});

describe("Stocks Dynasty Step 6 — the century traversal", () => {
  it(
    "carries a buying firm across all nine eras with the tree standing",
    async () => {
      const data = loadCenturyData();
      let state = createNewGame(data, {
        firmName: "Tree House",
        tier: "Classroom",
        broker: DEFAULT_BROKER_APPEARANCE,
        assistantId: "mabel",
      });
      // The Step 4 traversal's proven fixture: the founding
      // basket, held untouched, funds the century's payroll and
      // the takings below.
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

      // The buying plan: each taking is attempted on the first
      // morning its date has come AND the firm's cash stands
      // past the plan's floor for it, and retried weekly while
      // it does not stand — a buying firm buys when it can, as
      // a player would, and takes a cut lease again when the
      // cash recovers (the century's cash-poor stretches do end
      // leases at the cut-off's run, the Trans-Lux among them;
      // the plan takes it again, and it stands at the close).
      // The floors keep a young lease from being taken straight
      // into a starving stretch: the Trans-Lux waits for $2,000
      // of standing cash, the purchases for four times their
      // price, the later leases for $1,000. None of the plan's
      // nodes carries the size measure (co-location alone does,
      // and this firm never attempts it), so the net-worth
      // reading never decides them and stands at zero here.
      // The T1 line rides on its own flags below: taken once in
      // 1989, returned in 1990, and never taken again.
      const plan: Array<{
        nodeId: string;
        from: string;
        cashFloorCents: number;
      }> = [
        { nodeId: "trans-lux", from: "1927-01-01", cashFloorCents: 200000 },
        { nodeId: "radio-console", from: "1931-01-01", cashFloorCents: 60000 },
        {
          nodeId: "second-telephone-line",
          from: "1938-07-01",
          cashFloorCents: 100000,
        },
        { nodeId: "ibm-selectric", from: "1961-07-31", cashFloorCents: 200000 },
        { nodeId: "fax-machine", from: "1980-01-01", cashFloorCents: 200000 },
        {
          nodeId: "internet-connection",
          from: "1995-10-01",
          cashFloorCents: 100000,
        },
      ];

      let steps = 0;
      let t1Taken = false;
      let t1Returned = false;
      while (!state.eraComplete && steps < 6000) {
        const result = advanceOneWeek(data, state);
        state = result.state;
        steps++;
        if (steps % 50 === 0) {
          await new Promise((r) => setTimeout(r, 0));
        }
        expect(state.bankruptcy.pendingJudgment).toBeNull();
        const date = state.currentDate;
        for (const item of plan) {
          if (techHoldingFor(state.techTree, item.nodeId)) continue;
          if (date < item.from) continue;
          if (state.cashCents < item.cashFloorCents) continue;
          const res = takeTechNode(state, item.nodeId, 0);
          expect(res.ok).toBe(true);
          state = res.state;
        }
        if (!t1Taken && date >= "1989-04-01") {
          const res = takeTechNode(state, "t1-line", 0);
          expect(res.ok).toBe(true);
          state = res.state;
          t1Taken = true;
        }
        if (t1Taken && !t1Returned && date >= "1990-04-01") {
          const res = returnTechNode(state, "t1-line");
          expect(res.ok).toBe(true);
          state = res.state;
          t1Returned = true;
        }
      }
      expect(t1Taken).toBe(true);

      expect(state.eraComplete).toBe(true);
      expect(state.currentDate).toBe("2026-12-26");
      expect(t1Returned).toBe(true);
      const heldIds = state.techTree.holdings.map((h) => h.nodeId);
      expect(heldIds).toContain("trans-lux");
      expect(heldIds).toContain("radio-console");
      expect(heldIds).toContain("second-telephone-line");
      expect(heldIds).toContain("ibm-selectric");
      expect(heldIds).toContain("fax-machine");
      expect(heldIds).toContain("internet-connection");
      expect(heldIds).not.toContain("t1-line");
      // The legacy view reads the same standings the tree holds.
      expect(state.transLuxOwned).toBe(true);
      expect(state.radioOwned).toBe(true);
      // The leases never met the cut-off: the owing stands clear
      // at the century's close.
      expect(state.fixtures.leaseOwedCents).toBe(0);
    },
    600000
  );
});
