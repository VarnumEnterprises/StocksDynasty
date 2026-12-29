import { readFileSync } from "node:fs";
import { resolve } from "node:path";
import { describe, expect, it } from "vitest";
import { ERA1_STAFF_CANDIDATES } from "../data/staffing";
import { techNodeById } from "../data/techTree";
import {
  executeKeyClientTrade,
  getRosterRecordById,
} from "./clientBook";
import { recordBands } from "./eraClose";
import {
  BANKRUPTCY_WAGE_PRIORITY_CAP_CENTS,
  DEFAULT_BROKER_APPEARANCE,
  advanceOneWeek,
  applyCarryOn,
  computeEraClose,
  createEmptyBankruptcyState,
  createNewGame,
  ensureFullGameBooks,
  executeFirmTrade,
  getHoldingsSacrificeValueCents,
  getListedCompanies,
  indexEraData,
  wagePriorityCapCentsOn,
  wagePriorityWindowWeeksOn,
} from "./marketEngine";
import {
  HEAD_BROKER_ID,
  brokerActivityOf,
  brokerIdOfAccount,
  brokerIdOfPooled,
  brokerPayRuleOn,
  brokerShareOfCents,
  hireBroker,
  rosterOf,
  seatKeyClient,
  seatPooledBook,
  settleWeeklyPayroll,
  staffBrokerFor,
  staffPoolStandsOn,
  staffingBoard,
  wageClaimsFromRoster,
  wagePriorityClaimCents,
} from "./staffing";
import {
  returnTechNode,
  takeTechNode,
  techHoldingFor,
  techLeaseChargeCents,
  techSeatCap,
} from "./techTree";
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
 * Step 7 — Staffing and Broker Pay (register row R8; Decisions
 * 34, 37, 93, 101, 105). The roster and the hiring, the pay
 * law per broker — the standing wage and the share of the
 * broker's own book, salary before share, owing in its parts —
 * the Carry On wage priority read per broker against the era
 * cap keyings, the per-seat technology cap reading the roster,
 * the House band reading the frozen count, and the migration
 * of a single-line payroll save onto the roster with no cent
 * moved. Every figure asserted stands in the decisions or the
 * reference build's staffing and house-economics records.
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

function foundFirm(firmName = "Staffing House"): GameState {
  return createNewGame(data, {
    firmName,
    tier: "Standard",
    broker: DEFAULT_BROKER_APPEARANCE,
    assistantId: "mabel",
  });
}

/** Two open, directly tradeable accounts of the founded book: the first two whose roster records are not mandate accounts. */
function twoTradeableAccounts(state: GameState) {
  const open = state.clientBook.keyClients.filter(
    (account) =>
      account.closedDate === null &&
      getRosterRecordById(data.clientRoster, account.id)?.controlStyle !==
        "mandate"
  );
  return { first: open[0]!, second: open[1]! };
}

describe("Stocks Dynasty Step 7 — the pay rule (Decision 93)", () => {
  it("stands at the Era 1 figures: $10.00 a week and one third of the book's commissions", () => {
    const rule = brokerPayRuleOn("1926-01-02");
    expect(rule.weeklySalaryCents).toBe(1000);
    expect(rule.shareNumerator).toBe(1);
    expect(rule.shareDenominator).toBe(3);
    // The 1952 instance in the record is Era 3's anchor: the
    // rule in force in Era 1 does not borrow it early.
    expect(brokerPayRuleOn("1936-12-26").weeklySalaryCents).toBe(1000);
  });

  it("rounds the share half-up to the cent, once", () => {
    const rule = brokerPayRuleOn("1926-01-02");
    expect(brokerShareOfCents(rule, 250)).toBe(83);
    expect(brokerShareOfCents(rule, 100)).toBe(33);
    expect(brokerShareOfCents(rule, 101)).toBe(34);
    expect(brokerShareOfCents(rule, 50)).toBe(17);
    expect(brokerShareOfCents(rule, 0)).toBe(0);
  });
});

describe("Stocks Dynasty — the base wage keyed by era (Gregory's ruling, Dec 28, 2026)", () => {
  it("stands on the research's two anchors, steps between them at the era openings, and follows the cap line past 1952", () => {
    // The first anchor: $10.00 from the line's first morning,
    // standing through Era 1 entire.
    expect(brokerPayRuleOn("1926-01-02").weeklySalaryCents).toBe(1000);
    expect(brokerPayRuleOn("1936-12-26").weeklySalaryCents).toBe(1000);
    // TUNING: the straight line's steps at the era openings —
    // $26.92 at Era 2's (eleven twenty-sixths along), $46.92
    // at Era 3's (twenty-four twenty-sixths).
    expect(brokerPayRuleOn("1937-01-02").weeklySalaryCents).toBe(2692);
    expect(brokerPayRuleOn("1950-01-07").weeklySalaryCents).toBe(4692);
    expect(brokerPayRuleOn("1951-12-29").weeklySalaryCents).toBe(4692);
    // The second anchor: $50.00 from the first morning of
    // 1952, the court finding's own span.
    expect(brokerPayRuleOn("1952-01-05").weeklySalaryCents).toBe(5000);
    expect(brokerPayRuleOn("1979-09-29").weeklySalaryCents).toBe(5000);
    // Past the anchor the wage follows the wage priority's
    // cap line: $50 scaled by the cap's movement from $600.
    expect(brokerPayRuleOn("1979-10-06").weeklySalaryCents).toBe(16667);
    expect(brokerPayRuleOn("1994-10-22").weeklySalaryCents).toBe(33333);
    expect(brokerPayRuleOn("2005-04-23").weeklySalaryCents).toBe(83333);
    expect(brokerPayRuleOn("2025-04-05").weeklySalaryCents).toBe(142917);
    expect(brokerPayRuleOn("2026-12-26").weeklySalaryCents).toBe(142917);
  });

  it("keeps the one-third share in every form of the line", () => {
    for (const date of [
      "1926-01-02",
      "1937-01-02",
      "1952-01-05",
      "1980-01-05",
      "2026-12-26",
    ]) {
      const rule = brokerPayRuleOn(date);
      expect(rule.shareNumerator).toBe(1);
      expect(rule.shareDenominator).toBe(3);
      expect(brokerShareOfCents(rule, 250)).toBe(83);
      expect(brokerShareOfCents(rule, 101)).toBe(34);
    }
  });

  it("settles a 1952 payroll at the anchored wage", () => {
    const state: GameState = { ...foundFirm(), cashCents: 100000 };
    const settled = settleWeeklyPayroll(state, "1952-01-05");
    // One broker, no commissions standing: the week's pay is
    // the salary alone, at the second anchor's $50.00.
    expect(settled.paidCents).toBe(5000);
    expect(settled.salaryOwedCents).toBe(0);
    expect(settled.entry.summary).toContain("$50.00");
  });

  it("reads the wage priority at one seam with pay and cap keyed together", () => {
    // A judgment morning in the Code's first year: the cap
    // stands at its 1979 keying of $2,000 and the wage at
    // its own — $166.67, the 1952 anchor scaled by the same
    // movement. Ten weeks owing reads under the cap at the
    // keyed wage; a century's owing is cut to the keyed cap.
    const judgedOn = "1980-01-05";
    const cap = wagePriorityCapCentsOn(judgedOn);
    const wage = brokerPayRuleOn(judgedOn).weeklySalaryCents;
    expect(cap).toBe(200000);
    expect(wage).toBe(16667);
    const window = wagePriorityWindowWeeksOn(judgedOn);
    expect(
      wagePriorityClaimCents(
        { brokerId: "b", brokerName: "B", salaryOwedCents: 10 * wage, shareOwedCents: 0 },
        cap,
        window,
        wage
      )
    ).toBe(10 * wage);
    expect(
      wagePriorityClaimCents(
        { brokerId: "b", brokerName: "B", salaryOwedCents: 520 * wage, shareOwedCents: 0 },
        cap,
        window,
        wage
      )
    ).toBe(cap);
  });
});

describe("Stocks Dynasty Step 7 — the board and the hiring (Decisions 34, 37)", () => {
  it("deals three candidates from the pool, the same board all month, never a broker already held", () => {
    const state = foundFirm("Board House");
    const board = staffingBoard(state, "1926-01-02");
    expect(board.length).toBe(3);
    const poolIds = new Set(ERA1_STAFF_CANDIDATES.map((c) => c.id));
    for (const candidate of board) {
      expect(poolIds.has(candidate.id)).toBe(true);
    }
    expect(new Set(board.map((c) => c.id)).size).toBe(3);
    // The same firm in the same month is offered the same board.
    expect(staffingBoard(state, "1926-01-30").map((c) => c.id)).toEqual(
      board.map((c) => c.id)
    );
    // A different firm is dealt its own board by its own seed.
    const other = staffingBoard(foundFirm("Another House"), "1926-01-02");
    expect(other.length).toBe(3);
  });

  it("stands the board for the pool's own era alone, and refuses a hiring outside it (bug sweep, Dec 28, 2026)", () => {
    const state = foundFirm("Era Gate House");
    const candidate = staffingBoard(state, "1926-01-02")[0]!;
    // Era 1's mornings deal the pool; a morning in a later era
    // deals nobody — the same twelve people do not stand looking
    // for a place in 2015.
    expect(staffPoolStandsOn("1936-12-26")).toBe(true);
    expect(staffPoolStandsOn("1937-01-02")).toBe(false);
    expect(staffingBoard(state, "2015-06-06")).toEqual([]);
    const late: GameState = { ...state, currentDate: "2015-06-06" };
    const refused = hireBroker(late, candidate.id);
    expect(refused.ok).toBe(false);
    expect(rosterOf(refused.state).brokers.length).toBe(1);
    // And inside the era the road stands as it stood.
    expect(hireBroker(state, candidate.id).ok).toBe(true);
  });

  it("hires at the player's act: an empty book, a clean line, nothing charged — and a person is hired once", () => {
    const state = foundFirm("Hiring House");
    const candidate = staffingBoard(state, state.currentDate)[0]!;
    const hired = hireBroker(state, candidate.id);
    expect(hired.ok).toBe(true);
    const roster = rosterOf(hired.state);
    expect(roster.brokers.length).toBe(2);
    const broker = staffBrokerFor(roster, candidate.id)!;
    expect(broker.name).toBe(candidate.name);
    expect(broker.isHeadBroker).toBe(false);
    expect(broker.periodCommissionCents).toBe(0);
    expect(broker.salaryOwedCents).toBe(0);
    expect(broker.shareOwedCents).toBe(0);
    expect(hired.state.cashCents).toBe(state.cashCents);
    // The board stops offering the broker the firm already holds.
    expect(
      staffingBoard(hired.state, hired.state.currentDate).map((c) => c.id)
    ).not.toContain(candidate.id);
    // A second hiring of the same person is refused.
    const again = hireBroker(hired.state, candidate.id);
    expect(again.ok).toBe(false);
    expect(rosterOf(again.state).brokers.length).toBe(2);
    // And a name outside the pool hires nobody.
    expect(hireBroker(state, "no-such-person").ok).toBe(false);
  });

  it("seats the books at the player's hand, and seating with the head broker writes the standing null", () => {
    let state = foundFirm("Seating House");
    const candidate = staffingBoard(state, state.currentDate)[0]!;
    state = hireBroker(state, candidate.id).state;
    const { first } = twoTradeableAccounts(state);
    expect(brokerIdOfAccount(first)).toBe(HEAD_BROKER_ID);

    const seated = seatKeyClient(state, first.id, candidate.id);
    expect(seated.ok).toBe(true);
    const moved = seated.state.clientBook.keyClients.find(
      (c) => c.id === first.id
    )!;
    expect(moved.brokerId).toBe(candidate.id);
    expect(brokerIdOfAccount(moved)).toBe(candidate.id);

    const home = seatKeyClient(seated.state, first.id, HEAD_BROKER_ID);
    expect(home.ok).toBe(true);
    const back = home.state.clientBook.keyClients.find(
      (c) => c.id === first.id
    )!;
    expect(back.brokerId).toBeNull();
    expect(brokerIdOfAccount(back)).toBe(HEAD_BROKER_ID);

    // The pooled book seats under the same discipline.
    expect(brokerIdOfPooled(state.clientBook.pooled)).toBe(HEAD_BROKER_ID);
    const pooledSeated = seatPooledBook(state, candidate.id);
    expect(pooledSeated.ok).toBe(true);
    expect(brokerIdOfPooled(pooledSeated.state.clientBook.pooled)).toBe(
      candidate.id
    );

    // A broker the roster does not hold seats nothing.
    expect(seatKeyClient(state, first.id, "no-such-broker").ok).toBe(false);
    expect(seatPooledBook(state, "no-such-broker").ok).toBe(false);
  });
});

describe("Stocks Dynasty Step 7 — the payroll settlement (Decision 93)", () => {
  it("attributes each commission to the serving broker's book at the one door every client trade settles through", () => {
    let state: GameState = { ...foundFirm("Attribution House"), cashCents: 1000000 };
    const candidate = staffingBoard(state, state.currentDate)[0]!;
    state = hireBroker(state, candidate.id).state;
    const { first, second } = twoTradeableAccounts(state);
    state = {
      ...state,
      clientBook: {
        ...state.clientBook,
        keyClients: state.clientBook.keyClients.map((c) =>
          c.id === first.id || c.id === second.id
            ? { ...c, cashCents: 100000 }
            : c
        ),
      },
    };
    state = seatKeyClient(state, second.id, candidate.id).state;

    const company = getListedCompanies(data, state.currentDate)[0]!;

    const tradeA = executeKeyClientTrade(
      data,
      state,
      first.id,
      company.id,
      "buy",
      1,
      100,
      1000,
      250
    );
    expect(tradeA.ok).toBe(true);
    state = tradeA.state;
    const tradeB = executeKeyClientTrade(
      data,
      state,
      second.id,
      company.id,
      "buy",
      1,
      100,
      1000,
      250
    );
    expect(tradeB.ok).toBe(true);
    state = tradeB.state;

    const roster = rosterOf(state);
    expect(
      staffBrokerFor(roster, HEAD_BROKER_ID)!.periodCommissionCents
    ).toBe(250);
    expect(staffBrokerFor(roster, candidate.id)!.periodCommissionCents).toBe(
      250
    );
    expect(state.cashCents).toBe(1000500);
  });

  it("pays a multi-broker payroll at the settled figures: salary and a third of each book, per broker", () => {
    let state: GameState = { ...foundFirm("Payroll House"), cashCents: 1000000 };
    const candidate = staffingBoard(state, state.currentDate)[0]!;
    state = hireBroker(state, candidate.id).state;
    const { first, second } = twoTradeableAccounts(state);
    state = {
      ...state,
      clientBook: {
        ...state.clientBook,
        keyClients: state.clientBook.keyClients.map((c) =>
          c.id === first.id || c.id === second.id
            ? { ...c, cashCents: 100000 }
            : c
        ),
      },
    };
    state = seatKeyClient(state, second.id, candidate.id).state;
    const company = getListedCompanies(data, state.currentDate)[0]!;
    state = executeKeyClientTrade(
      data,
      state,
      first.id,
      company.id,
      "buy",
      1,
      100,
      1000,
      250
    ).state;
    state = executeKeyClientTrade(
      data,
      state,
      second.id,
      company.id,
      "buy",
      1,
      100,
      1000,
      250
    ).state;
    expect(state.cashCents).toBe(1000500);

    const settled = advanceOneWeek(data, state).state;
    // Two brokers, each paid $10.00 salary and 83 cents of share
    // on a 250-cent book: $21.66 off the cash the trades left.
    // On top of the payroll, the week's step now carries the
    // hire's own work (Decision 262, Dec 29, 2026 — the figure
    // moved for this cause, recomputed independently, not
    // re-pinned in silence): the hire's book holds Henry
    // Fjord's account, funded at $1,000 by hand above, and in
    // the stepped week she bought 2 shares of Apex & Lakes
    // Railway for it at 87⅝. The account's own trade entry
    // states the commission — $0.40, the door's figure for
    // that trade at that morning's quote — and it lands in
    // the firm's cash inside the same week, after the
    // settlement. The cash therefore stands 40 cents above
    // the payroll's own line, and the hire's tally carries
    // the 40 into the next settlement, as any commission's
    // tally does.
    expect(settled.cashCents).toBe(1000500 - 2166 + 40);
    expect(settled.cumulativeSalariesPaidCents).toBe(2166);
    const roster = rosterOf(settled);
    for (const broker of roster.brokers) {
      expect(broker.salaryOwedCents).toBe(0);
      expect(broker.shareOwedCents).toBe(0);
    }
    expect(
      staffBrokerFor(roster, HEAD_BROKER_ID)!.periodCommissionCents
    ).toBe(0);
    const hireAfter = staffBrokerFor(roster, candidate.id)!;
    expect(hireAfter.periodCommissionCents).toBe(40);
    expect(brokerActivityOf(hireAfter).commissionEarnedCents).toBe(40);
    expect(brokerActivityOf(hireAfter).clientOrdersWorked).toBe(1);
    expect(settled.bankruptcy.payrollOwedCents).toBe(0);
    expect(settled.bankruptcy.shareOwedCents).toBe(0);
    const entry = settled.history.find(
      (e) => e.id === `salary-${settled.currentDate}`
    )!;
    expect(entry.summary).toContain("Weekly payroll settled: $21.66 paid");
    expect(entry.summary).toContain(candidate.name);
  });

  it("keeps the founding line's standing entry form for a one-broker firm", () => {
    const state = foundFirm("Single Handed House");
    const settled = advanceOneWeek(data, state).state;
    const entry = settled.history.find(
      (e) => e.id === `salary-${settled.currentDate}`
    )!;
    expect(entry.summary).toBe("Weekly office salary settled: $10.00.");
    expect(settled.cumulativeSalariesPaidCents).toBe(1000);
  });

  it("names a share that fell due and was paid in full as share, not salary (bug sweep, Dec 28, 2026)", () => {
    // One broker, $300.00 of period commissions — a $100.00 share
    // falls due and the cash clears it entire. The after-settlement
    // owing is zero, but the week's payment was $10.00 of salary
    // and $100.00 of share, and the entry must say so.
    const base = foundFirm("Share Naming House");
    const withTally: GameState = {
      ...base,
      staffing: {
        brokers: rosterOf(base).brokers.map((broker) => ({
          ...broker,
          periodCommissionCents: 30000,
        })),
      },
    };
    const settled = settleWeeklyPayroll(withTally, "1926-01-09");
    expect(settled.paidCents).toBe(11000);
    expect(settled.shareOwedCents).toBe(0);
    expect(settled.entry.summary).toContain("$10.00 salary");
    expect(settled.entry.summary).toContain("$100.00 share");
    expect(settled.entry.summary).not.toContain("Weekly office salary");
  });

  it("carries a short payroll owing per broker in its parts — salary before share — and clears it first at the next settlement", () => {
    const base = foundFirm("Short Payroll House");
    const candidate = staffingBoard(base, base.currentDate)[0]!;
    const hired = hireBroker(base, candidate.id).state;
    const withTallies: GameState = {
      ...hired,
      cashCents: 1500,
      staffing: {
        brokers: rosterOf(hired).brokers.map((broker) => ({
          ...broker,
          periodCommissionCents: 250,
        })),
      },
    };
    const first = settleWeeklyPayroll(withTallies, "1926-01-09");
    // The head broker's line settles whole: $10.00 salary and 83
    // cents share. The hire's salary takes what remains before
    // his share sees a cent: $4.17 of salary, and both parts of
    // the rest stand owing on his own line.
    expect(first.paidCents).toBe(1500);
    expect(first.cashCents).toBe(0);
    const head = staffBrokerFor(first.staffing, HEAD_BROKER_ID)!;
    const hire = staffBrokerFor(first.staffing, candidate.id)!;
    expect(head.salaryOwedCents).toBe(0);
    expect(head.shareOwedCents).toBe(0);
    expect(hire.salaryOwedCents).toBe(583);
    expect(hire.shareOwedCents).toBe(83);
    expect(hire.periodCommissionCents).toBe(0);
    expect(first.salaryOwedCents).toBe(583);
    expect(first.shareOwedCents).toBe(83);

    const second = settleWeeklyPayroll(
      { ...withTallies, cashCents: 3000, staffing: first.staffing },
      "1926-01-16"
    );
    // The standing owing is paid down inside each broker's own
    // turn: the hire's arrears clear beside the new week's dues.
    expect(second.paidCents).toBe(1000 + 1583 + 83);
    expect(second.salaryOwedCents).toBe(0);
    expect(second.shareOwedCents).toBe(0);
    expect(second.cashCents).toBe(3000 - 2666);
  });
});

describe("Stocks Dynasty Step 7 — the wage priority per broker (Decision 105)", () => {
  it("keys the cap and the window at their era mornings", () => {
    expect(wagePriorityCapCentsOn("1926-01-02")).toBe(
      BANKRUPTCY_WAGE_PRIORITY_CAP_CENTS
    );
    expect(wagePriorityCapCentsOn("1979-09-30")).toBe(60000);
    expect(wagePriorityCapCentsOn("1979-10-01")).toBe(200000);
    expect(wagePriorityCapCentsOn("1994-10-21")).toBe(200000);
    expect(wagePriorityCapCentsOn("1994-10-22")).toBe(400000);
    expect(wagePriorityCapCentsOn("2025-04-01")).toBe(1715000);
    expect(wagePriorityWindowWeeksOn("2005-04-19")).toBe(13);
    expect(wagePriorityWindowWeeksOn("2005-04-20")).toBe(26);
  });

  it("reads one broker's claim through the window and the cap", () => {
    const claim = {
      brokerId: "b",
      brokerName: "B",
      salaryOwedCents: 500000,
      shareOwedCents: 100000,
    };
    // Era 1: the window holds $130.00 of the salary; the share
    // stands beside it; the $600.00 cap binds the whole.
    expect(wagePriorityClaimCents(claim, 60000, 13, 1000)).toBe(60000);
    // The 2005 window holds twenty-six paydays, and the cap
    // stands at $10,000: the window binds first.
    expect(wagePriorityClaimCents(claim, 1000000, 26, 1000)).toBe(
      26000 + 100000
    );
    // A share owing past the cap binds at the cap entire.
    expect(
      wagePriorityClaimCents(
        { ...claim, salaryOwedCents: 26000, shareOwedCents: 2000000 },
        1000000,
        26,
        1000
      )
    ).toBe(1000000);
  });

  it("pays the priority broker by broker on a real roster, each claim capped at the era figure", () => {
    const bought = executeFirmTrade(
      data,
      foundFirm("Priority House"),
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
    expect(proceeds).toBeGreaterThan(2 * BANKRUPTCY_WAGE_PRIORITY_CAP_CENTS);

    let state = bought.state;
    const board = staffingBoard(state, state.currentDate);
    state = hireBroker(state, board[0]!.id).state;
    state = hireBroker(state, board[1]!.id).state;
    // Two brokers stand owing far past the window and the cap;
    // the third stands clean.
    state = {
      ...state,
      cashCents: 0,
      staffing: {
        brokers: rosterOf(state).brokers.map((broker, idx) =>
          idx < 2
            ? { ...broker, salaryOwedCents: 500000, shareOwedCents: 100000 }
            : broker
        ),
      },
    };
    const claims = wageClaimsFromRoster(state);
    const s: GameState = {
      ...state,
      bankruptcy: {
        ...createEmptyBankruptcyState(),
        payrollOwedCents: 1000000,
        shareOwedCents: 200000,
        pendingJudgment: {
          judgedOn: state.currentDate,
          cashCents: 0,
          holdingsValueCents: proceeds,
          salaryOwedCents: 1000000,
          leaseOwedCents: 0,
          shareOwedCents: 200000,
          wageClaims: claims,
          capitalTest: false,
          closesFirm: false,
        },
        judgmentsTaken: 1,
      },
    };
    const res = applyCarryOn(data, s);
    expect(res.ok).toBe(true);
    // Two capped claims, no more: $600.00 a broker, twice.
    expect(res.state.cumulativeSalariesPaidCents).toBe(
      2 * BANKRUPTCY_WAGE_PRIORITY_CAP_CENTS
    );
    expect(res.state.cashCents).toBe(
      proceeds - 2 * BANKRUPTCY_WAGE_PRIORITY_CAP_CENTS
    );
    // The roster's owing reads zero on every line, and the
    // record's aggregates with it.
    for (const broker of rosterOf(res.state).brokers) {
      expect(broker.salaryOwedCents).toBe(0);
      expect(broker.shareOwedCents).toBe(0);
      expect(broker.periodCommissionCents).toBe(0);
    }
    expect(res.state.bankruptcy.payrollOwedCents).toBe(0);
    expect(res.state.bankruptcy.shareOwedCents).toBe(0);
  });
});

describe("Stocks Dynasty Step 7 — the per-seat services read the roster (Decisions 190, 222)", () => {
  it("widens the seat cap as the roster seats desks, charges per seat standing, and returns one seat at a time", () => {
    const base = foundFirm("Seated House");
    const state: GameState = {
      ...base,
      currentDate: "2023-11-04",
      cashCents: 1000000,
    };
    expect(techSeatCap(state)).toBe(1);
    const first = takeTechNode(state, "reading-machine", 0);
    expect(first.ok).toBe(true);
    expect(
      techHoldingFor(first.state.techTree, "reading-machine")?.seats
    ).toBe(1);
    // The head broker's desk alone seats no second chair.
    expect(takeTechNode(first.state, "reading-machine", 0).ok).toBe(false);

    // A second broker on the roster widens the cap. The roster is
    // seated by hand here: this state's morning stands in 2023,
    // and the board — Era 1's pool, gated to its era by the
    // Dec 28, 2026 bug sweep — deals nobody there. The cap reads
    // the roster, which is this test's whole subject.
    const head = rosterOf(first.state).brokers[0]!;
    const hired: { state: GameState } = {
      state: {
        ...first.state,
        staffing: {
          brokers: [
            ...rosterOf(first.state).brokers,
            {
              ...head,
              id: "second-broker",
              name: "Second Broker",
              isHeadBroker: false,
              hiredOn: first.state.currentDate,
            },
          ],
        },
      },
    };
    expect(techSeatCap(hired.state)).toBe(2);
    const second = takeTechNode(hired.state, "reading-machine", 0);
    expect(second.ok).toBe(true);
    const holding = techHoldingFor(second.state.techTree, "reading-machine")!;
    expect(holding.seats).toBe(2);

    // The charge follows the seats standing: two seats, three
    // months, the node's standing rate.
    const node = techNodeById("reading-machine")!;
    const charge = techLeaseChargeCents(
      node,
      holding,
      "2023-11-01",
      "2024-02-01",
      3
    );
    expect(charge.chargeCents).toBe(2 * 3 * node.monthlyLeaseCents);

    const letOne = returnTechNode(second.state, "reading-machine");
    expect(letOne.ok).toBe(true);
    expect(
      techHoldingFor(letOne.state.techTree, "reading-machine")?.seats
    ).toBe(1);
  });
});

describe("Stocks Dynasty Step 7 — the House band reads the roster (Decision 101)", () => {
  function recordWith(brokerCountAtClose?: number): EraCloseRecord {
    return {
      era: 1,
      spanFirstDate: "1926-01-02",
      spanLastDate: "1936-12-26",
      openingDate: "1926-01-02",
      closingDate: "1936-12-26",
      closedByJudgment: false,
      judgmentDate: null,
      openingCashCents: 1400000,
      closingCashCents: 1400000,
      openingHoldingsValueCents: 0,
      closingHoldingsValueCents: 0,
      openingNetWorthCents: 1400000,
      closingNetWorthCents: 1400000,
      realizedGainsCents: 0,
      unrealizedGainAtCloseCents: 0,
      dividendsReceivedCents: 0,
      clientCommissionsEarnedCents: 0,
      ventureFeesCollectedCents: 0,
      ventureOutcomesSettledCents: 0,
      ventureStandingValueCents: 0,
      pooledAtOpen: { clientCount: 20, fundsCents: 600000, standing: 60 },
      pooledAtClose: { clientCount: 20, fundsCents: 600000, standing: 60 },
      keyClientsOpenedNames: [],
      keyClientsClosedNames: [],
      judgmentsInEra: 0,
      carryOnsInEra: 0,
      brokerCountAtClose,
      benchmark: null,
    };
  }

  it("reads three or more at the top word, two in the middle, the head broker alone at the bottom", () => {
    expect(recordBands(recordWith(3)).house).toBe("Full Strength");
    expect(recordBands(recordWith(5)).house).toBe("Full Strength");
    expect(recordBands(recordWith(2)).house).toBe("Short Handed");
    expect(recordBands(recordWith(1)).house).toBe("Single Handed");
    // A record frozen before the roster stood reads one.
    expect(recordBands(recordWith(undefined)).house).toBe("Single Handed");
  });

  it("freezes the roster's count into the era's closing record", () => {
    let state = foundFirm("Closing House");
    const board = staffingBoard(state, state.currentDate);
    state = hireBroker(state, board[0]!.id).state;
    state = hireBroker(state, board[1]!.id).state;
    const record = computeEraClose(data, state, {
      era: 1,
      closingDate: state.currentDate,
      closedByJudgment: false,
      judgmentDate: null,
    });
    expect(record.brokerCountAtClose).toBe(3);
    expect(recordBands(record).house).toBe("Full Strength");
  });
});

describe("Stocks Dynasty Step 7 — the single-line save migrates onto the roster", () => {
  it("seats the head broker carrying the standing aggregate as his own salary owing — no cent moved — and the next settlement pays it on his line", () => {
    const base = foundFirm("Migration House");
    const legacy = { ...base } as unknown as Record<string, unknown>;
    delete legacy.staffing;
    const legacyBankruptcy = {
      ...createEmptyBankruptcyState(),
      payrollOwedCents: 5000,
    } as unknown as Record<string, unknown>;
    delete legacyBankruptcy.shareOwedCents;
    legacy.bankruptcy = legacyBankruptcy;
    const legacyState = legacy as unknown as GameState;

    const migrated = ensureFullGameBooks(data, legacyState);
    expect(migrated.cashCents).toBe(base.cashCents);
    const roster = rosterOf(migrated);
    expect(roster.brokers.length).toBe(1);
    expect(roster.brokers[0]!.isHeadBroker).toBe(true);
    expect(roster.brokers[0]!.salaryOwedCents).toBe(5000);
    expect(roster.brokers[0]!.shareOwedCents).toBe(0);
    expect(migrated.bankruptcy.payrollOwedCents).toBe(5000);
    expect(migrated.bankruptcy.shareOwedCents).toBe(0);

    const settled = advanceOneWeek(data, migrated).state;
    expect(settled.bankruptcy.payrollOwedCents).toBe(0);
    expect(settled.cumulativeSalariesPaidCents).toBe(6000);
    const entry = settled.history.find(
      (e) => e.id === `salary-${settled.currentDate}`
    )!;
    expect(entry.summary).toBe(
      "Weekly office salary settled: $60.00, clearing the payroll owing in full."
    );
  });

  it("passes a save already carrying the roster through the door untouched", () => {
    const state = foundFirm("Standing Roster House");
    const passed = ensureFullGameBooks(data, state);
    expect(rosterOf(passed).brokers).toEqual(rosterOf(state).brokers);
    expect(passed.bankruptcy.shareOwedCents).toBe(0);
  });
});
