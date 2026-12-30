import { readFileSync } from "node:fs";
import { join, resolve } from "node:path";
import { describe, expect, it } from "vitest";
import {
  DEFAULT_BROKER_APPEARANCE,
  broadTapeHeld,
  createNewGame,
  executeFirmTrade,
  getPaperDispatches,
  getPreviousPriceBeforeDate,
  getPreviousTapePriceBeforeDate,
  getPriceOnDate,
  getPublishedNews,
  getTapePriceOnDate,
  getTapePriceQuoteOnDate,
  indexEraData,
  isTapeLateOn,
  placeKeyClientTrade,
  previewFirmTrade,
  settleWholeTransactionCents,
} from "./marketEngine";
import { houseCommissionOn } from "./commissions";
import { formatQuotationOnDate } from "./formatting";
import type {
  CompanyDescriptionsFile,
  EraClientRosterFile,
  GameState,
  LoadedEraData,
  MarketPack,
  NewsDeck,
} from "./types";

/**
 * Tech Remedy Family 2 — the Ticker Chain (Gregory's rulings,
 * Dec 29, 2026): the Dow Jones Broad Tape carries the Morning
 * Paper's depth, and the tape's lag stands mechanically in the
 * late weeks of 1929 until the black box retires it.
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

const data = loadRealEra1Data();

function foundedState(): GameState {
  return createNewGame(data, {
    firmName: "Ticker Chain House",
    tier: "Standard",
    broker: DEFAULT_BROKER_APPEARANCE,
    assistantId: "mabel",
  });
}

/** A company whose floor standing actually moved across the first late Saturday. */
function crashMover(): string {
  for (const company of data.pack.companies) {
    const before = getPriceOnDate(data, company.id, "1929-10-26");
    const floor = getPriceOnDate(data, company.id, "1929-11-02");
    if (before !== null && floor !== null && before !== floor) {
      return company.id;
    }
  }
  throw new Error("no company moved across the crash's first fortnight");
}

describe("Tech Remedy Family 2 — the tape's lag (black-box conversion)", () => {
  it("stands late only in the crowded weeks of October–November 1929", () => {
    expect(isTapeLateOn("1929-10-25")).toBe(false);
    expect(isTapeLateOn("1929-10-26")).toBe(true);
    expect(isTapeLateOn("1929-11-30")).toBe(true);
    expect(isTapeLateOn("1929-12-01")).toBe(false);
    expect(isTapeLateOn("1929-12-07")).toBe(false);
    // The conversion morning itself, and every crowded day after it.
    expect(isTapeLateOn("1930-01-01")).toBe(false);
    expect(isTapeLateOn("1987-10-24")).toBe(false);
    expect(isTapeLateOn("1926-01-02")).toBe(false);
  });

  it("prints the last printed standing, not the floor's, in a late week", () => {
    const id = crashMover();
    // At the second late Saturday, the tape has printed only the
    // first late Saturday's standing; the print before that is
    // the Saturday before the break.
    expect(getTapePriceOnDate(data, id, "1929-11-02")).toBe(
      getPriceOnDate(data, id, "1929-10-26")
    );
    expect(getTapePriceOnDate(data, id, "1929-11-02")).not.toBe(
      getPriceOnDate(data, id, "1929-11-02")
    );
    expect(getPreviousTapePriceBeforeDate(data, id, "1929-11-02")).toBe(
      getPriceOnDate(data, id, "1929-10-19")
    );
    // At the first late Saturday, the printed standing is the
    // Saturday before the break.
    expect(getTapePriceOnDate(data, id, "1929-10-26")).toBe(
      getPriceOnDate(data, id, "1929-10-19")
    );
  });

  it("reads the floor's own standing entire outside the late weeks", () => {
    const id = crashMover();
    for (const date of ["1929-10-19", "1929-12-07", "1930-01-04"]) {
      expect(getTapePriceOnDate(data, id, date)).toBe(
        getPriceOnDate(data, id, date)
      );
      expect(getPreviousTapePriceBeforeDate(data, id, date)).toBe(
        getPreviousPriceBeforeDate(data, id, date)
      );
    }
  });

  it("works the firm's orders at the printed figure in a late week", () => {
    const id = crashMover();
    const base = foundedState();
    const late: GameState = { ...base, currentDate: "1929-11-02" };
    const preview = previewFirmTrade(data, late, id, "buy", 10);
    expect(preview.valid).toBe(true);
    expect(preview.priceCount).toBe(getPriceOnDate(data, id, "1929-10-26"));
    expect(preview.priceCount).not.toBe(getPriceOnDate(data, id, "1929-11-02"));

    const result = executeFirmTrade(data, late, id, "buy", 10);
    expect(result.ok).toBe(true);
    expect(result.state.holdings[id]?.shares).toBe(10);
    expect(result.state.cashCents).toBe(
      late.cashCents + preview.netCashDeltaCents
    );

    // A week before the break, the same door reads the floor.
    const current: GameState = { ...base, currentDate: "1929-10-19" };
    const previewCurrent = previewFirmTrade(data, current, id, "buy", 10);
    expect(previewCurrent.priceCount).toBe(
      getPriceOnDate(data, id, "1929-10-19")
    );
  });

  it("charges the printed principal entire in a late week — the charged figure, not the ticket alone (Bug Sweep 2, A-1)", () => {
    // The sweep's own probe: 1929-11-02, 10 shares of Apex
    // Lakes Railway — printed count 1049, printed principal
    // 131,125¢. The floor-based figure the doors charged
    // before the fix was 122,528¢.
    const base = foundedState();
    const late: GameState = { ...base, currentDate: "1929-11-02" };
    const printed = getTapePriceQuoteOnDate(
      data,
      "apex-lakes-railway",
      "1929-11-02"
    )!;
    expect(printed.count).toBe(1049);
    const printedPrincipal = settleWholeTransactionCents(
      printed.count,
      10,
      printed.unit
    );
    expect(printedPrincipal).toBe(131125);
    const { cents: printedCommission } = houseCommissionOn(
      printed.count,
      10,
      printed.unit,
      "1929-11-02",
      100
    );

    // On the firm's own wire the crush's slip is cured, so the
    // charged principal is the printed principal to the cent,
    // and the commission reads the same printed figure.
    const wired: GameState = {
      ...late,
      techTree: {
        holdings: [
          { nodeId: "private-wire", takenDate: "1926-01-02", seats: 1 },
        ],
      },
    };
    const preview = previewFirmTrade(data, wired, "apex-lakes-railway", "buy", 10);
    expect(preview.valid).toBe(true);
    expect(preview.principalCents).toBe(printedPrincipal);
    expect(preview.commissionCents).toBe(printedCommission);
    const result = executeFirmTrade(data, wired, "apex-lakes-railway", "buy", 10);
    expect(result.ok).toBe(true);
    expect(result.state.cashCents).toBe(
      wired.cashCents - printedPrincipal - printedCommission
    );
    // The ledger entry names the printed figure it settles at.
    expect(result.state.history[0]?.summary).toContain(
      `at ${formatQuotationOnDate(printed.count, printed.unit, "1929-11-02", false)}`
    );
    expect(result.state.history[0]?.cashDeltaCents).toBe(
      -(printedPrincipal + printedCommission)
    );

    // Without the wire, Family 8's slip reads on the PRINTED
    // principal — the charged figure is the printed principal
    // worsened by the slip's two cents in the dollar, never
    // the floor's principal worsened.
    const slipped = previewFirmTrade(data, late, "apex-lakes-railway", "buy", 10);
    const slipTaken = Math.round((printedPrincipal * 2) / 100);
    expect(slipped.principalCents).toBe(printedPrincipal + slipTaken);
    expect(slipped.principalCents).not.toBe(122528);
    expect(slipped.commissionCents).toBe(printedCommission);

    // The client door charges the same printed figure: the
    // account's cash falls by the printed principal and the
    // commission on that same figure, on the wire's terms.
    const account = wired.clientBook.keyClients.find(
      (c) => c.closedDate === null
    )!;
    const clientState: GameState = {
      ...wired,
      clientBook: {
        ...wired.clientBook,
        keyClients: wired.clientBook.keyClients.map((c) =>
          c.id === account.id ? { ...c, cashCents: 1_000_000 } : c
        ),
      },
    };
    const clientResult = placeKeyClientTrade(
      data,
      clientState,
      account.id,
      "apex-lakes-railway",
      "buy",
      10
    );
    expect(clientResult.ok).toBe(true);
    const after = clientResult.state.clientBook.keyClients.find(
      (c) => c.id === account.id
    )!;
    expect(after.holdings["apex-lakes-railway"]?.shares).toBe(10);
    expect(after.cashCents).toBe(
      1_000_000 - printedPrincipal - printedCommission
    );
  });
});

describe("Tech Remedy Family 2 — the Broad Tape carries the paper's depth", () => {
  it("prints headlines alone without the tape, the full wire with it", () => {
    const base = foundedState();
    const state: GameState = { ...base, currentDate: "1926-12-25" };
    const published = getPublishedNews(data, state.currentDate);
    expect(published.length).toBeGreaterThan(0);
    expect(published.some((item) => item.body.length > 0)).toBe(true);

    expect(broadTapeHeld(state)).toBe(false);
    const headlinesOnly = getPaperDispatches(data, state);
    expect(headlinesOnly.map((i) => i.headline)).toEqual(
      published.map((i) => i.headline)
    );
    expect(headlinesOnly.every((i) => i.body === "")).toBe(true);

    const wired: GameState = {
      ...state,
      techTree: {
        holdings: [
          {
            nodeId: "dow-jones-broad-tape",
            takenDate: "1926-01-02",
            seats: 1,
          },
        ],
      },
    };
    expect(broadTapeHeld(wired)).toBe(true);
    const fullWire = getPaperDispatches(data, wired);
    expect(fullWire.map((i) => i.body)).toEqual(
      published.map((i) => i.body)
    );
  });
});

describe("Tech Remedy Family 2 — the faces carry the rulings", () => {
  const root = process.cwd();
  const read = (path: string) => readFileSync(join(root, path), "utf8");

  it("the Morning Paper reads its dispatches through the tape's door", () => {
    const paper = read("src/components/modals/MorningPaperModal.tsx");
    expect(paper).toContain("getPaperDispatches(data, state)");
    expect(paper).toContain("broadTapeHeld(state)");
    expect(paper).toContain("Dow Jones Broad Tape");
    expect(paper).not.toContain("getPublishedNews(data");
  });

  it("the ticker folio reads the printed standings and names the staleness", () => {
    const folio = read("src/components/modals/StockTickerModal.tsx");
    expect(folio).toContain("getTapePriceOnDate");
    expect(folio).toContain("getPreviousTapePriceBeforeDate");
    expect(folio).toContain("isTapeLateOn(state.currentDate)");
    expect(folio).toContain("Paper Tape As Last Printed");
    expect(folio).toContain("fill at the printed figures");
  });

  it("the trade tickets read the same printed standings the doors charge", () => {
    const trade = read("src/components/modals/TradeModal.tsx");
    expect(trade).toContain("getTapePriceOnDate");
    const client = read("src/components/modals/ClientBookModal.tsx");
    expect(client).toContain(
      "getTapePriceOnDate(data, effectiveTradeCompanyId, state.currentDate)"
    );
    expect(client).toContain(
      "getTapePriceOnDate(data, ord.companyID, state.currentDate)"
    );
  });
});
