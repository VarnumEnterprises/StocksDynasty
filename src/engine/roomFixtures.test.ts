import { readFileSync } from "node:fs";
import { resolve } from "node:path";
import { describe, expect, it } from "vitest";
import { formatMoney, formatPercent } from "./formatting";
import {
  DEFAULT_BROKER_APPEARANCE,
  advanceOneWeek,
  createNewGame,
  ensureFullGameBooks,
  getPriceQuoteOnDate,
  indexCenturyData,
  indexEraData,
  placeKeyClientTrade,
} from "./marketEngine";
import {
  createEmptyVentureBook,
  reconcileVentureBookStep,
} from "./offeringsAndVentures";
import {
  broadcastMediumFor,
  broadcastMomentsBetween,
  broadcastMomentsForWeek,
  faxMachineHeld,
  televisedMarketWrap,
  wireArrivalNotices,
} from "./roomFixtures";
import type {
  CompanyDescriptionsFile,
  EraClientRosterFile,
  GameState,
  LoadedEraData,
  MarketPack,
  NewsDeck,
} from "./types";

/**
 * Tech Remedy Family 3 — the Room Fixtures (Gregory's rulings,
 * Dec 29, 2026). The broadcast moments the sets carry into the
 * room, from the packs' own story record and no other source;
 * the televised market wrap, figured from the week's own
 * standings; the Selectric's pace on the office's typed
 * confirmations, at the one door every client trade settles
 * through; and the fax machine's arrival rule, standing where
 * the documents' own timing stands. Every figure asserted
 * here was read from the packs themselves.
 */

function loadEra1Data(): LoadedEraData {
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

const era1Data = loadEra1Data();
const centuryData = loadCenturyData();

function foundFirm(data: LoadedEraData, firmName = "Fixture House"): GameState {
  return createNewGame(data, {
    firmName,
    tier: "Standard",
    broker: DEFAULT_BROKER_APPEARANCE,
    assistantId: "mabel",
  });
}

/** A save-shaped jump: move a state to a morning and let the save door repair its date index, exactly as a resumed save would. */
function jumpTo(data: LoadedEraData, state: GameState, isoDate: string): GameState {
  const clone = JSON.parse(JSON.stringify(state)) as GameState;
  clone.currentDate = isoDate;
  clone.dateIndex = 0;
  return ensureFullGameBooks(data, clone);
}

/**
 * A holding seated by hand, in the shape the taking itself
 * writes: the mechanic under test reads the tree book's
 * standing, and the register's availability mornings are the
 * catalog's own business (techTree.test.ts proves them).
 */
function withHolding(
  state: GameState,
  nodeId: string,
  takenDate: string
): GameState {
  return {
    ...state,
    techTree: {
      holdings: [
        ...state.techTree.holdings.filter((h) => h.nodeId !== nodeId),
        { nodeId, takenDate, seats: 1 },
      ],
    },
  };
}

describe("Family 3 — the broadcast moments (the radio and television rulings)", () => {
  it("reads the medium from the set standing and the morning's own era", () => {
    const bare = foundFirm(centuryData);
    expect(broadcastMediumFor(bare, "1941-12-13")).toBeNull();
    expect(broadcastMediumFor(bare, "2001-09-22")).toBeNull();

    const wireless = withHolding(bare, "radio-console", "1931-06-06");
    // The panic of 1929 stands before the wireless's own
    // morning: no set a house could hold carries it.
    expect(broadcastMediumFor(wireless, "1929-10-26")).toBeNull();
    expect(broadcastMediumFor(wireless, "1932-07-09")).toBe("radio");
    expect(broadcastMediumFor(wireless, "1945-08-18")).toBe("radio");
    // The wireless keeps carrying the moments after 1950 in a
    // house the television never reached.
    expect(broadcastMediumFor(wireless, "2001-09-22")).toBe("radio");

    const television = withHolding(bare, "television-console", "1950-06-03");
    // The television's years open in 1950: the war's end, five
    // years before, is not its to carry.
    expect(broadcastMediumFor(television, "1945-08-18")).toBeNull();
    expect(broadcastMediumFor(television, "1950-07-01")).toBe("television");

    const both = withHolding(wireless, "television-console", "1950-06-03");
    expect(broadcastMediumFor(both, "1945-08-18")).toBe("radio");
    expect(broadcastMediumFor(both, "1950-07-01")).toBe("television");
  });

  it("maps the record's moments entire: four on the wireless, twenty on the television, none invented", () => {
    const bare = foundFirm(centuryData);
    const both = withHolding(
      withHolding(bare, "radio-console", "1931-06-06"),
      "television-console",
      "1950-06-03"
    );
    const moments = broadcastMomentsBetween(
      centuryData,
      both,
      "1926-01-01",
      "2026-12-31"
    );
    // The packs' story record carries twenty-four events; the
    // 1929 panic stands before any set, and the twenty-three
    // remaining divide at the television's morning.
    expect(moments.length).toBe(23);
    expect(moments.filter((m) => m.medium === "radio").map((m) => m.isoDate)).toEqual([
      "1932-07-09",
      "1933-03-04",
      "1941-12-13",
      "1945-08-18",
    ]);
    expect(moments.filter((m) => m.medium === "television").length).toBe(19);
    expect(moments.some((m) => m.isoDate === "1929-10-26")).toBe(false);
    expect(moments[0]?.title).toBe("The Market Touches Its Low");

    // One set alone carries what it can: the wireless hears
    // the whole century, the television only its own years,
    // and no set at all hears nothing.
    const wirelessOnly = withHolding(bare, "radio-console", "1931-06-06");
    const byWireless = broadcastMomentsBetween(
      centuryData,
      wirelessOnly,
      "1926-01-01",
      "2026-12-31"
    );
    expect(byWireless.length).toBe(23);
    expect(byWireless.every((m) => m.medium === "radio")).toBe(true);

    const televisionOnly = withHolding(bare, "television-console", "1950-06-03");
    const byTelevision = broadcastMomentsBetween(
      centuryData,
      televisionOnly,
      "1926-01-01",
      "2026-12-31"
    );
    expect(byTelevision.length).toBe(19);
    expect(byTelevision.every((m) => m.medium === "television")).toBe(true);

    expect(
      broadcastMomentsBetween(centuryData, bare, "1926-01-01", "2026-12-31")
    ).toEqual([]);
  });

  it("stands honestly quiet where the record carries no moment", () => {
    const wireless = withHolding(
      foundFirm(centuryData),
      "radio-console",
      "1931-06-06"
    );
    expect(
      broadcastMomentsBetween(centuryData, wireless, "1940-01-01", "1940-12-31")
    ).toEqual([]);
    expect(
      broadcastMomentsBetween(centuryData, wireless, "1934-01-01", "1940-12-31")
    ).toEqual([]);
  });

  it("carries the hearing into a played week: the notice stands beside the printed word only where a set stands", () => {
    const withSet = jumpTo(
      centuryData,
      withHolding(foundFirm(centuryData), "radio-console", "1931-06-06"),
      "1941-12-06"
    );
    const stepped = advanceOneWeek(centuryData, withSet);
    expect(stepped.state.currentDate).toBe("1941-12-13");
    expect(stepped.pausedByEvent?.title).toBe(
      "War Comes and the Market Holds Its Breath"
    );
    expect(
      stepped.state.weekNotices.some((n) =>
        n.text.startsWith("SPECIAL EDITION — War Comes")
      )
    ).toBe(true);
    expect(
      stepped.state.weekNotices.some(
        (n) =>
          n.text ===
          "Heard in the room as it happened, on the wireless: War Comes and the Market Holds Its Breath."
      )
    ).toBe(true);
    const weekMoments = broadcastMomentsForWeek(centuryData, stepped.state);
    expect(weekMoments).toEqual([
      expect.objectContaining({ isoDate: "1941-12-13", medium: "radio" }),
    ]);

    const bare = jumpTo(centuryData, foundFirm(centuryData), "1941-12-06");
    const steppedBare = advanceOneWeek(centuryData, bare);
    expect(
      steppedBare.state.weekNotices.some((n) =>
        n.text.startsWith("SPECIAL EDITION — War Comes")
      )
    ).toBe(true);
    expect(
      steppedBare.state.weekNotices.some((n) =>
        n.text.startsWith("Heard in the room")
      )
    ).toBe(false);
    expect(broadcastMomentsForWeek(centuryData, steppedBare.state)).toEqual([]);
  });
});

describe("Family 3 — the televised market wrap (the Market Programming ruling)", () => {
  it("stands only where the node stands and its morning has come", () => {
    const bare = jumpTo(centuryData, foundFirm(centuryData), "1966-11-12");
    const quote = (id: string, d: string) =>
      getPriceQuoteOnDate(centuryData, id, d);
    expect(televisedMarketWrap(centuryData, bare, quote)).toBeNull();

    const held = withHolding(bare, "television-market-programming", "1966-11-14");
    // The morning before the register's own: no wrap yet.
    expect(televisedMarketWrap(centuryData, held, quote)).toBeNull();

    const stepped = advanceOneWeek(centuryData, held);
    expect(stepped.state.currentDate).toBe("1966-11-19");
    const wrap = televisedMarketWrap(centuryData, stepped.state, quote);
    expect(wrap).not.toBeNull();
    expect(wrap!.date).toBe("1966-11-19");
    // Eighteen names stand listed with a price at both of the
    // week's mornings, read from the Era 4 pack itself.
    expect(wrap!.companiesRead).toBe(18);
    expect(
      wrap!.advanced + wrap!.declined + wrap!.unchanged
    ).toBe(wrap!.companiesRead);
  });

  it("figures the wrap from the packs' own prices, verifiable name by name", () => {
    const held = withHolding(
      jumpTo(centuryData, foundFirm(centuryData), "1966-11-12"),
      "television-market-programming",
      "1966-11-14"
    );
    const stepped = advanceOneWeek(centuryData, held).state;
    const quote = (id: string, d: string) =>
      getPriceQuoteOnDate(centuryData, id, d);
    const wrap = televisedMarketWrap(centuryData, stepped, quote)!;
    expect(wrap).not.toBeNull();

    // The named extremes read back against the merged series
    // itself: the counts at the week's two mornings, figured
    // by hand from the pack's own points.
    const check = (extremum: { name: string; change: string } | null, sign: 1 | -1) => {
      if (!extremum) return;
      const company = Object.values(centuryData.companiesById).find(
        (c) => c.name === extremum.name
      )!;
      const points = centuryData.seriesById[company.id]!;
      const at = (iso: string) =>
        points.find((p) => {
          const d = `${p.date.year}-${String(p.date.month).padStart(2, "0")}-${String(p.date.day).padStart(2, "0")}`;
          return d === iso;
        })!.closeEighths;
      const opening = at("1966-11-12");
      const closing = at("1966-11-19");
      expect(Math.sign(closing - opening)).toBe(sign);
      expect(extremum.change).toBe(formatPercent(closing - opening, opening));
    };
    check(wrap.largestAdvance, 1);
    check(wrap.largestDecline, -1);
    if (wrap.advanced > 0) expect(wrap.largestAdvance).not.toBeNull();
    if (wrap.declined > 0) expect(wrap.largestDecline).not.toBeNull();

    // The wrap is a reading, not a dealing: it stands the
    // same read twice.
    expect(televisedMarketWrap(centuryData, stepped, quote)).toEqual(wrap);
  });
});

describe("Family 3 — the Selectric's pace (the typewriter ruling)", () => {
  function accountOf(state: GameState, clientId: string) {
    return state.clientBook.keyClients.find((c) => c.id === clientId)!;
  }

  it("sends the confirmation at the week's turn without the machine: struck on the desk, landed the next week", () => {
    const founded = foundFirm(era1Data);
    const traded = placeKeyClientTrade(
      era1Data,
      founded,
      "babe-ruff",
      "dunmore-telephone",
      "buy",
      10
    );
    expect(traded.ok).toBe(true);
    const acct = accountOf(traded.state, "babe-ruff");
    // The trade stands in the history entire; no confirmation
    // stands beside it yet.
    expect(acct.history[0]?.summary).toContain("Bought 10");
    expect(
      acct.history.some((h) => h.id.startsWith("cb-conf-"))
    ).toBe(false);
    const pending = traded.state.clientBook.pendingConfirmations ?? [];
    expect(pending.length).toBe(1);
    expect(pending[0]?.struckDate).toBe("1926-01-02");
    expect(pending[0]?.summary).toContain(
      "Confirmation of the purchase of 10"
    );

    const stepped = advanceOneWeek(era1Data, traded.state);
    expect(stepped.state.currentDate).toBe("1926-01-09");
    const landed = accountOf(stepped.state, "babe-ruff");
    const confirmation = landed.history.find((h) =>
      h.id.startsWith("cb-conf-")
    );
    expect(confirmation).toBeDefined();
    expect(confirmation?.date).toBe("1926-01-09");
    expect(confirmation?.cashDeltaCents).toBe(0);
    expect(
      stepped.state.clientBook.pendingConfirmations ?? []
    ).toEqual([]);
  });

  it("strikes and sends the confirmation the week the trade is worked, with the machine standing", () => {
    const founded = withHolding(
      foundFirm(era1Data),
      "ibm-selectric",
      "1961-07-31"
    );
    const traded = placeKeyClientTrade(
      era1Data,
      founded,
      "babe-ruff",
      "dunmore-telephone",
      "buy",
      10
    );
    expect(traded.ok).toBe(true);
    const acct = accountOf(traded.state, "babe-ruff");
    const confirmation = acct.history.find((h) => h.id.startsWith("cb-conf-"));
    expect(confirmation).toBeDefined();
    expect(confirmation?.date).toBe("1926-01-02");
    // The confirmation stands ahead of the trade it confirms:
    // history reads newest first, and the paper followed the
    // work in the same week.
    const tradeIndex = acct.history.findIndex((h) =>
      h.summary.startsWith("Bought 10")
    );
    expect(acct.history.indexOf(confirmation!)).toBeLessThan(tradeIndex);
    expect(
      traded.state.clientBook.pendingConfirmations ?? []
    ).toEqual([]);
  });

  it("seats the empty desk at the save door on a pre-ruling save — and moves nothing else", () => {
    const founded = foundFirm(era1Data);
    const stripped = JSON.parse(JSON.stringify(founded)) as GameState;
    delete stripped.clientBook.pendingConfirmations;
    const seated = ensureFullGameBooks(era1Data, stripped);
    expect(seated.clientBook.pendingConfirmations).toEqual([]);
    const { pendingConfirmations: _seatedQueue, ...seatedBook } =
      seated.clientBook;
    const { pendingConfirmations: _strippedQueue, ...strippedBook } =
      stripped.clientBook;
    expect(seatedBook).toEqual(strippedBook);
    const { clientBook: _seatedBookField, ...seatedRest } = seated;
    const { clientBook: _strippedBookField, ...strippedRest } = stripped;
    expect(seatedRest).toEqual(strippedRest);

    // A save already carrying its queue passes untouched.
    const carried = ensureFullGameBooks(era1Data, founded);
    expect(carried.clientBook).toEqual(founded.clientBook);
  });
});

describe("Family 3 — the fax machine's arrival rule (the fax ruling)", () => {
  it("carries an offering circular's arrival by wire on its announcement morning, and only where the machine stands", () => {
    const bare = foundFirm(centuryData);
    expect(faxMachineHeld(bare)).toBe(false);
    expect(
      wireArrivalNotices(centuryData, bare, "1996-05-11", "1996-05-18")
    ).toEqual([]);

    const wired = withHolding(bare, "fax-machine", "1980-01-01");
    expect(faxMachineHeld(wired)).toBe(true);
    const notices = wireArrivalNotices(
      centuryData,
      wired,
      "1996-05-11",
      "1996-05-18"
    );
    expect(notices.length).toBe(1);
    expect(notices[0]?.date).toBe("1996-05-18");
    expect(notices[0]?.kind).toBe("offering");
    expect(notices[0]?.text).toContain("By wire");
    expect(notices[0]?.text).toContain("Varnum Enterprises");
    // The announcement stands ahead of the offering morning:
    // the wire carries the arrival, never a new date.
    expect(notices[0]?.text).toContain("June 7, 1996");
    // A span the announcement does not fall in carries none.
    expect(
      wireArrivalNotices(centuryData, wired, "1996-05-18", "1996-05-25")
    ).toEqual([]);
  });

  it("gives the venture desk's arrival line the wire's form where the machine stands, at the reconcile's own seat", () => {
    const book = createEmptyVentureBook("1926-01-02");
    const record = era1Data.ventureCatalog.find(
      (v) => v.id === "standing-radio-parts"
    )!;
    const standing = reconcileVentureBookStep(
      era1Data,
      book,
      0,
      "1926-09-25",
      "1926-10-02"
    );
    const standingNotice = standing.notices.find(
      (n) => n.date === record.offerDate
    );
    expect(standingNotice?.text).toBe(
      `New Venture Circular on The Venture Desk: ${record.title} (${formatMoney(record.allottedCents)} allotted).`
    );

    const wired = reconcileVentureBookStep(
      era1Data,
      book,
      0,
      "1926-09-25",
      "1926-10-02",
      true
    );
    const wiredNotice = wired.notices.find((n) => n.date === record.offerDate);
    expect(wiredNotice?.text).toBe(
      `New Venture Circular on The Venture Desk, by wire the morning it was sent: ${record.title} (${formatMoney(record.allottedCents)} allotted).`
    );
    // The wire changes the arrival's form, never its morning
    // or the desk's book.
    expect(wiredNotice?.date).toBe(standingNotice?.date);
    expect(wired.book).toEqual(standing.book);
    expect(wired.firmCashCents).toBe(standing.firmCashCents);
  });

  it("rides a played week entire: the week's notices carry the wire's form with the machine, the post's form without", () => {
    const record = era1Data.ventureCatalog.find(
      (v) => v.id === "standing-radio-parts"
    )!;
    const atDesk = jumpTo(era1Data, foundFirm(era1Data), "1926-09-25");
    const stepped = advanceOneWeek(era1Data, atDesk);
    expect(
      stepped.state.weekNotices.some(
        (n) =>
          n.text ===
          `New Venture Circular on The Venture Desk: ${record.title} (${formatMoney(record.allottedCents)} allotted).`
      )
    ).toBe(true);

    const wired = jumpTo(
      era1Data,
      withHolding(foundFirm(era1Data), "fax-machine", "1980-01-01"),
      "1926-09-25"
    );
    const steppedWired = advanceOneWeek(era1Data, wired);
    expect(
      steppedWired.state.weekNotices.some(
        (n) =>
          n.text ===
          `New Venture Circular on The Venture Desk, by wire the morning it was sent: ${record.title} (${formatMoney(record.allottedCents)} allotted).`
      )
    ).toBe(true);
    expect(
      steppedWired.state.weekNotices.some((n) =>
        n.text.startsWith(
          "New Venture Circular on The Venture Desk: "
        )
      )
    ).toBe(false);
  });
});
