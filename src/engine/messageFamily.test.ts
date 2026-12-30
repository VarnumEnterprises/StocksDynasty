import { readFileSync } from "node:fs";
import { resolve } from "node:path";
import { describe, expect, it } from "vitest";
import {
  DEFAULT_BROKER_APPEARANCE,
  advanceOneWeek,
  createNewGame,
  decideVentureCircular,
  ensureFullGameBooks,
  indexCenturyData,
  meetCircleInvestor,
} from "./marketEngine";
import { circleMemberOf } from "./socialBooks";
import type {
  CompanyDescriptionsFile,
  EraClientRosterFile,
  GameState,
  KeyClientBookAccount,
  LoadedEraData,
  MarketPack,
  NewsDeck,
} from "./types";

/**
 * Family 6 — the Messages (Gregory's rulings, Dec 29, 2026).
 *
 * TWX Teletypewriter Exchange: out-of-town orders and
 * confirmations arrive written and standing the week they are
 * sent, where the post's road governs without it. The road is
 * seated where the delay honestly lives: a venture circular
 * itself stands open on its offering morning in every era — the
 * settled takes of record (Decisions 113, 181, 182) stand at
 * those mornings, and no postal leg is invented for it — but a
 * pledge's confirmation is the syndicate's written word back to
 * the firm, and that word travels. Without the teletypewriter a
 * pledge stands in the post for the week and the participation
 * seats on the next Saturday, when the confirmation reaches the
 * desk; with it, the confirmation stands written the week it is
 * sent and the participation seats the morning the pledge is
 * made, exactly as the desk seated it before this family stood.
 *
 * Electronic Mail and Messaging: correspondence answers inside
 * the week it is sent. The asked counsel is a desk conversation,
 * dealt at the door in every era, and stands unmoved; the road
 * is seated on the counsel that travels — a confidant's
 * volunteered counsel, which without the mail waits for the
 * month's settlement. With the mail held it is dealt in the
 * week's own reconcile, so a reply lands inside the week's play
 * and a second exchange can follow inside the same month.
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

function foundFirm(): GameState {
  return createNewGame(data, {
    firmName: "Message House",
    tier: "Classroom",
    broker: DEFAULT_BROKER_APPEARANCE,
    assistantId: "clara",
  });
}

function stepTo(state: GameState, isoDate: string): GameState {
  let s = state;
  let guard = 0;
  while (s.currentDate < isoDate && guard < 600) {
    guard++;
    s = advanceOneWeek(data, s).state;
  }
  expect(s.currentDate).toBe(isoDate);
  return s;
}

describe("TWX — the pledge's confirmation travels (Family 6)", () => {
  it("without the teletypewriter, a pledge stands in the post for the week and seats on the confirmation Saturday", () => {
    // Standing Radio Parts: circular dated Friday, Oct 1, 1926;
    // its meeting Saturday is Oct 2, and its closing Oct 15.
    let s = stepTo(foundFirm(), "1926-10-02");
    const accept = decideVentureCircular(
      data,
      s,
      "standing-radio-parts",
      true
    );
    expect(accept.ok).toBe(true);
    s = accept.state;
    // Nothing seats yet: the pledge is in the post.
    expect(s.ventureBook.holdings).toHaveLength(0);
    expect(s.ventureBook.pendingPledges).toHaveLength(1);
    const pledge = s.ventureBook.pendingPledges[0]!;
    expect(pledge.ventureID).toBe("standing-radio-parts");
    expect(pledge.pledgedDate).toBe("1926-10-02");
    expect(pledge.confirmationDate).toBe("1926-10-09");
    expect(s.history[0]!.id).toBe(
      "vdesk-pledge-post-standing-radio-parts-1926-10-02"
    );
    // The circular no longer stands open on the desk, and no
    // second decision stands against it while it travels.
    expect(
      decideVentureCircular(data, s, "standing-radio-parts", true).ok
    ).toBe(false);
    expect(
      decideVentureCircular(data, s, "standing-radio-parts", false).ok
    ).toBe(false);

    // The confirmation Saturday: the participation seats, with
    // the desk's word in the week's notices.
    const confirmed = advanceOneWeek(data, s);
    s = confirmed.state;
    expect(s.currentDate).toBe("1926-10-09");
    expect(s.ventureBook.pendingPledges).toHaveLength(0);
    expect(s.ventureBook.holdings).toHaveLength(1);
    const holding = s.ventureBook.holdings[0]!;
    expect(holding.ventureID).toBe("standing-radio-parts");
    expect(holding.pledgedDate).toBe("1926-10-02");
    expect(
      confirmed.state.weekNotices.some((n) =>
        n.text.includes("Written Confirmation Reached the Desk")
      )
    ).toBe(true);
    expect(
      s.history.some((h) => h.id.startsWith("vdesk-confirm-standing-radio-parts"))
    ).toBe(true);

    // The closing (Oct 15) lands in the next reconcile, as it
    // does for a pledge seated at once: the commitment paid and
    // the closing fees in.
    s = advanceOneWeek(data, s).state;
    expect(s.currentDate).toBe("1926-10-16");
    const closed = s.ventureBook.holdings[0]!;
    expect(closed.closed).toBe(true);
    expect(closed.paidCents).toBe(400000);
    expect(closed.feesCollectedCents).toBe(4000);
  });

  it("with the teletypewriter held, the confirmation stands written the week it is sent and the participation seats at once", () => {
    let s = stepTo(foundFirm(), "1926-10-02");
    s = {
      ...s,
      techTree: {
        holdings: [
          { nodeId: "twx", takenDate: "1926-10-02", seats: 1 },
        ],
      },
    };
    const accept = decideVentureCircular(
      data,
      s,
      "standing-radio-parts",
      true
    );
    expect(accept.ok).toBe(true);
    s = accept.state;
    expect(s.ventureBook.pendingPledges).toHaveLength(0);
    expect(s.ventureBook.holdings).toHaveLength(1);
    expect(s.ventureBook.holdings[0]!.pledgedDate).toBe("1926-10-02");
    expect(s.history[0]!.id).toBe(
      "vdesk-pledge-standing-radio-parts-1926-10-02"
    );
  });

  it("seats the pending-pledges field at the save door for a save written before it stood, and nothing else moves", { timeout: 60_000 }, () => {
    let s = stepTo(foundFirm(), "1926-10-02");
    const accept = decideVentureCircular(
      data,
      s,
      "standing-radio-parts",
      true
    );
    s = accept.state;
    const stripped = JSON.parse(JSON.stringify(s)) as GameState;
    delete (stripped.ventureBook as Partial<typeof stripped.ventureBook>)
      .pendingPledges;
    const seated = ensureFullGameBooks(data, stripped);
    expect(seated.ventureBook.pendingPledges).toEqual([]);
    expect({
      ...seated.ventureBook,
      pendingPledges: undefined,
    }).toEqual({ ...stripped.ventureBook, pendingPledges: undefined });
    // And the standing pledge survives the door entire.
    const roundTripped = ensureFullGameBooks(
      data,
      JSON.parse(JSON.stringify(s)) as GameState
    );
    expect(roundTripped.ventureBook.pendingPledges).toHaveLength(1);
    expect(
      roundTripped.ventureBook.pendingPledges[0]!.confirmationDate
    ).toBe("1926-10-09");
  });
});

describe("Electronic Mail — counsel answers inside the week (Family 6)", () => {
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

  /** Bernard Barook met through the Rogerson bridge and standing at A Confidant (the social books harness's own construction). */
  function confidantState(): GameState {
    const base = foundFirm();
    const founded: GameState = {
      ...base,
      clientBook: {
        ...base.clientBook,
        keyClients: [
          ...base.clientBook.keyClients,
          constructedClientAccount("will-rogerson", 72),
        ],
      },
    };
    const met = meetCircleInvestor(data, founded, "bernard-barook");
    if (!met.ok) throw new Error(`Barook meeting failed: ${met.message}`);
    return {
      ...met.state,
      circle: {
        ...met.state.circle,
        members: met.state.circle.members.map((m) =>
          m.investorId === "bernard-barook"
            ? { ...m, account: { ...m.account, standing: 90 } }
            : m
        ),
      },
    };
  }

  function withElectronicMail(state: GameState): GameState {
    return {
      ...state,
      techTree: {
        holdings: [
          { nodeId: "worm-email-archive", takenDate: "1926-01-02", seats: 1 },
          { nodeId: "electronic-mail", takenDate: "1926-01-02", seats: 1 },
        ],
      },
    };
  }

  /** Steps week by week, recording the Saturdays on which a new volunteered counsel was dealt to Barook. Gate weeks are the advances that land in a new month — the monthly judgment's own weeks. */
  function counselDealings(
    start: GameState,
    weeks: number
  ): { dealtOn: string[]; gateWeeks: string[] } {
    let s = start;
    const dealtOn: string[] = [];
    const gateWeeks: string[] = [];
    let seen = circleMemberOf(s.circle, "bernard-barook")!.counsels.length;
    for (let i = 0; i < weeks; i++) {
      const fromMonth = s.currentDate.slice(0, 7);
      s = advanceOneWeek(data, s).state;
      if (s.currentDate.slice(0, 7) !== fromMonth) gateWeeks.push(s.currentDate);
      const member = circleMemberOf(s.circle, "bernard-barook")!;
      if (member.counsels.length > seen) {
        for (const c of member.counsels.slice(seen)) dealtOn.push(c.dealtOn);
        seen = member.counsels.length;
      }
    }
    return { dealtOn, gateWeeks };
  }

  it("without the mail, volunteered counsel reaches the desk only at the month's settlement", () => {
    const { dealtOn, gateWeeks } = counselDealings(confidantState(), 14);
    for (const dealt of dealtOn) {
      expect(gateWeeks).toContain(dealt);
    }
  });

  it("with the mail held, a reply lands inside an ordinary week's play, and the run stays deterministic", () => {
    const first = counselDealings(withElectronicMail(confidantState()), 14);
    const offGate = first.dealtOn.filter(
      (d) => !first.gateWeeks.includes(d)
    );
    expect(offGate.length).toBeGreaterThan(0);
    const second = counselDealings(withElectronicMail(confidantState()), 14);
    expect(second.dealtOn).toEqual(first.dealtOn);
  });
});
