import { readFileSync } from "node:fs";
import { resolve } from "node:path";
import { describe, expect, it } from "vitest";
import {
  DEFAULT_BROKER_APPEARANCE,
  advanceOneWeek,
  createNewGame,
  ensureFullGameBooks,
  executeFirmTrade,
  getListedCompanies,
  indexCenturyData,
  previewFirmTrade,
} from "./marketEngine";
import {
  ASSISTANT_SUCCESSIONS,
  CHARACTER_AGE_OPTIONS,
  CHARACTER_BACKGROUNDS,
  CHARACTER_HAIR_COLORS,
  CHARACTER_HAIR_STYLES,
  CHARACTER_OUTFITS,
  CHARACTER_PRESETS,
  LEGACY_ASSISTANT_CHARACTERS,
  acceptTourOffer,
  acceptTourResume,
  applyCharacterChangeover,
  appearanceForCharacter,
  assistantProfileFor,
  assistantRoleTitleForYear,
  brokerRetiresAtEraClose,
  characterAgeInYear,
  confirmCharacterChangeover,
  customizationFromPreset,
  declineTourOffer,
  descendantOfferFor,
  endTour,
  finishTour,
  guidanceLevelForTier,
  noteTourBuyFilled,
  noteTourCompanyChosen,
  noteTourFloorOpened,
  noteTourPortfolioOpened,
  noteTourPortfolioReturned,
  noteTourQuantitySet,
  noteTourWeekAdvanced,
  portraitAgeFactor,
  randomizeCharacterLook,
  randomizeCharacterName,
  tourLineFor,
  tourOfferLine,
} from "./characters";
import type {
  CompanyDescriptionsFile,
  EraClientRosterFile,
  GameState,
  LoadedEraData,
  MarketPack,
  NewsDeck,
} from "./types";

/**
 * Step 13 — Character Life (register rows R22, R23, R24;
 * Decisions 12, 15, 35–40, 45–48, 89, 97, 111–172). The
 * creator entire for both figures, the aging law, the
 * succession at every era turn, and the assistant's tutorial
 * voice — proven against the trial century packs and the
 * settled record the Flutter reference carries.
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

const centuryData = loadCenturyData();

function foundCreated(data: LoadedEraData): GameState {
  return createNewGame(data, {
    firmName: "Character House",
    tier: "Standard",
    broker: DEFAULT_BROKER_APPEARANCE,
    assistantId: "mabel",
    headBroker: {
      displayName: "Josephine Alvarez",
      gender: "woman",
      ethnicBackground: "Latino American",
      hairStyle: "Curly",
      hairColor: "Black",
      ageYears: 34,
      outfit: "Flapper Dress",
    },
    assistant: {
      displayName: "Sadie Osei",
      gender: "woman",
      ethnicBackground: "African American",
      hairStyle: "Curly",
      hairColor: "Black",
      ageYears: 22,
      outfit: "Flapper Dress",
    },
  });
}

describe("Stocks Dynasty Step 13 — Character Life (register rows R22, R23, R24)", () => {
  const data = centuryData;

  it("carries the creator's settled lists entire: six presets, four backgrounds, four hairstyles, five hair colors, four ages, four outfits", () => {
    expect(CHARACTER_PRESETS).toHaveLength(6);
    expect(CHARACTER_BACKGROUNDS).toEqual([
      "African American",
      "European American",
      "Latino American",
      "East Asian American",
    ]);
    expect(CHARACTER_HAIR_STYLES).toEqual([
      "Slicked Back",
      "Bob / Cloche",
      "Curly",
      "Side Part",
    ]);
    expect(CHARACTER_HAIR_COLORS).toEqual([
      "Black",
      "Brown",
      "Blond",
      "Red",
      "Gray",
    ]);
    expect(CHARACTER_AGE_OPTIONS.map((a) => a.years)).toEqual([
      22, 34, 50, 62,
    ]);
    expect(CHARACTER_OUTFITS).toEqual([
      "Pinstripe Suit",
      "Three-Piece Vest",
      "Flapper Dress",
      "Fedora and Coat",
    ]);
  });

  it("locks no option to a gender (Decision 35(c)): Randomize deals from the whole row for any character, and Randomize Name draws the one pool", () => {
    const base = customizationFromPreset(0, "Test Person", 34);
    const looks = new Set<string>();
    for (let i = 0; i < 24; i++) {
      const dealt = randomizeCharacterLook(`proof|${i}`, base);
      looks.add(dealt.outfit);
      expect(CHARACTER_OUTFITS).toContain(dealt.outfit);
      expect(CHARACTER_HAIR_STYLES).toContain(dealt.hairStyle);
      // The name and the age are the player's own and stay.
      expect(dealt.displayName).toBe("Test Person");
      expect(dealt.ageYears).toBe(34);
    }
    expect(looks.size).toBeGreaterThan(1);
    const renamed = randomizeCharacterName("proof|name", base);
    expect(renamed.displayName).toMatch(/^\S+ \S+$/);
    expect(renamed.displayName).not.toBe("Test Person");
  });

  it("seats a founding's created people entire: both figures stand in the book as created, and the assistant's sprite seat follows her preset", () => {
    const state = foundCreated(data);
    expect(state.characters.headBroker.customization.displayName).toBe(
      "Josephine Alvarez"
    );
    expect(state.characters.headBroker.tenureStartYear).toBe(1926);
    expect(state.characters.assistant.customization.displayName).toBe(
      "Sadie Osei"
    );
    // The created assistant stands on preset 0 (African American
    // woman); her seat is the row's first seat.
    expect(state.assistantId).toBe("mabel");
    expect(assistantProfileFor(state).fullName).toBe("Sadie Osei");
    expect(assistantProfileFor(state).roleTitle).toBe("Office Clerk");
  });

  it("seats a founding without created people on the standing views: the three founding assistants as full characters", () => {
    for (const id of ["mabel", "elias", "clara"] as const) {
      const state = createNewGame(data, {
        firmName: "Standing House",
        tier: "Standard",
        broker: DEFAULT_BROKER_APPEARANCE,
        assistantId: id,
      });
      expect(state.characters.assistant.customization).toEqual(
        LEGACY_ASSISTANT_CHARACTERS[id]
      );
      expect(state.characters.tour.status).toBe("offered");
    }
  });

  it("keys the assistant's title by date entire (Decisions 111–171)", () => {
    const keyings: Array<[number, string]> = [
      [1926, "Office Clerk"],
      [1941, "Office Clerk"],
      [1942, "Office Secretary"],
      [1946, "Secretary and Analyst"],
      [1954, "Secretary and Analyst"],
      [1955, "Executive Secretary and Analyst"],
      [1960, "Secretary and Research Analyst"],
      [1967, "Administrative Assistant and Research Analyst"],
      [1971, "Research Analyst"],
      [1980, "Senior Research Analyst"],
      [1984, "Senior Research Analyst and Computer Coordinator"],
      [1993, "Senior Research Analyst and Network Coordinator"],
      [1996, "Senior Research Analyst and Online Coordinator"],
      [2003, "Senior Research Analyst and Internet Research Coordinator"],
      [2007, "Senior Research Analyst and Digital Coordinator"],
      [2013, "Senior Research Analyst and Mobile Coordinator"],
      [2017, "Senior Research Analyst and Applications Coordinator"],
      [2023, "Senior Research Analyst and Machine Research Coordinator"],
      [2025, "Senior Research Analyst and Machine Coordinator"],
      [2026, "Senior Research Analyst and Machine Coordinator"],
    ];
    for (const [year, title] of keyings) {
      expect(assistantRoleTitleForYear(year)).toBe(title);
    }
  });

  it("ages the head broker with the calendar and grays the portrait on the one factor (Decision 38(c))", () => {
    const state = foundCreated(data);
    const broker = state.characters.headBroker;
    expect(characterAgeInYear(broker, 1926)).toBe(34);
    expect(characterAgeInYear(broker, 1937)).toBe(45);
    expect(characterAgeInYear(broker, 1950)).toBe(58);
    expect(portraitAgeFactor(28)).toBe(0);
    expect(portraitAgeFactor(48)).toBe(0.5);
    expect(portraitAgeFactor(68)).toBe(1);
    const young = appearanceForCharacter(broker, 1926);
    const old = appearanceForCharacter(broker, 1962);
    expect(young.hairColor).toBe("raven");
    expect(old.hairColor).toBe("silver");
    // The stored customization never changes under the reading.
    expect(broker.customization.hairColor).toBe("Black");
    expect(broker.customization.ageYears).toBe(34);
  });

  it("judges retirement at 65 at an era's close only, on the record's worked example (Decision 38(a))", () => {
    const state = foundCreated(data);
    const broker = state.characters.headBroker;
    // Founded at 34 in 1926: 57 at Era 2's close (1949), 70 at
    // Era 3's close (1962) — the retirement falls at Era 3's end.
    expect(brokerRetiresAtEraClose(broker, 1949)).toBe(false);
    expect(brokerRetiresAtEraClose(broker, 1962)).toBe(true);
  });

  it("offers the family descendant first to a retiring broker (Decision 48): family surname, family look, the Young age", () => {
    const state = foundCreated(data);
    const offer = descendantOfferFor(
      state.characters.headBroker,
      "Character House|descendant|era-4"
    );
    expect(offer.displayName.endsWith(" Alvarez")).toBe(true);
    expect(offer.ethnicBackground).toBe("Latino American");
    expect(offer.hairStyle).toBe("Curly");
    expect(offer.hairColor).toBe("Black");
    expect(offer.ageYears).toBe(22);
  });

  it("turns the people at the first era changeover: departure recorded, successor seated, changeover standing, no cent moved", () => {
    let state = foundCreated(data);
    const seg1 = data.eraSegments[0]!;
    // Stand on Era 1's last morning and step across.
    const jumped = JSON.parse(JSON.stringify(state)) as GameState;
    jumped.currentDate = seg1.lastDate;
    jumped.dateIndex = 0;
    state = ensureFullGameBooks(data, jumped);
    const cashBefore = state.cashCents;
    const result = advanceOneWeek(data, state);
    expect(result.enteredEra).toBe(2);
    const life = result.state.characters;
    expect(life.pendingChangeover?.openedEra).toBe(2);
    expect(life.pendingChangeover?.brokerRetired).toBe(false);
    expect(life.departedAssistants).toHaveLength(1);
    expect(life.departedAssistants[0]!.departedName).toBe("Sadie Osei");
    expect(life.departedAssistants[0]!.heading).toBe("A Voice on the Air");
    expect(life.departedAssistants[0]!.reason).toBe(
      ASSISTANT_SUCCESSIONS[2]!.departureReason
    );
    expect(life.assistant.customization.displayName).toBe(
      life.departedAssistants[0]!.successorName
    );
    expect(life.assistant.tenureStartYear).toBe(1937);
    // The closed era's card names the departed and the successor.
    expect(result.closedEraRecord?.departedAssistantName).toBe("Sadie Osei");
    expect(result.closedEraRecord?.departedAssistantRoleTitle).toBe(
      "Office Clerk"
    );
    expect(result.closedEraRecord?.successorAssistantName).toBe(
      life.assistant.customization.displayName
    );
    // The week's own settlements are the week's; the succession
    // itself is proven cent-free in the pure-function proof below.
    expect(result.state.cashCents).not.toBe(cashBefore); // payroll settled
  });

  it("moves no figure of any book in the changeover itself (Decision 40)", () => {
    const state = foundCreated(data);
    const before = state.characters;
    const turned = applyCharacterChangeover(before, {
      closedEra: 1,
      openedEra: 2,
      date: "1937-01-02",
      closedEraLastYear: 1936,
      firmName: state.firmName,
    });
    expect(turned).not.toBe(before);
    // The state around the book is untouched by construction:
    // the function takes and returns the book alone.
    expect(state.cashCents).toBe(1400000);
    expect(state.characters).toBe(before);
  });

  it("confirms a changeover under its own law: the assistant in full; a continuing broker's hair and outfit only (Decision 38(b))", () => {
    const state = foundCreated(data);
    const turned = applyCharacterChangeover(state.characters, {
      closedEra: 1,
      openedEra: 2,
      date: "1937-01-02",
      closedEraLastYear: 1936,
      firmName: state.firmName,
    });
    const confirmed = confirmCharacterChangeover(turned, {
      assistant: {
        displayName: "New Assistant",
        gender: "man",
        ethnicBackground: "East Asian American",
        hairStyle: "Side Part",
        hairColor: "Black",
        ageYears: 22,
        outfit: "Pinstripe Suit",
      },
      continuingBrokerLook: { hairStyle: "Bob / Cloche", outfit: "Fedora and Coat" },
      // A full broker replacement sent for a continuing broker
      // is not taken: the fixed list stands.
      headBroker: {
        displayName: "Should Not Stand",
        gender: "man",
        ethnicBackground: "European American",
        hairStyle: "Slicked Back",
        hairColor: "Brown",
        ageYears: 22,
        outfit: "Pinstripe Suit",
      },
    });
    expect(confirmed.pendingChangeover).toBeNull();
    expect(confirmed.assistant.customization.displayName).toBe(
      "New Assistant"
    );
    expect(confirmed.headBroker.customization.displayName).toBe(
      "Josephine Alvarez"
    );
    expect(confirmed.headBroker.customization.hairStyle).toBe("Bob / Cloche");
    expect(confirmed.headBroker.customization.outfit).toBe("Fedora and Coat");
    expect(confirmed.headBroker.customization.ageYears).toBe(34);
  });

  it("retires the broker at Era 3's close on the worked example and seats the descendant as the first offer", () => {
    const state = foundCreated(data);
    let life = state.characters;
    life = applyCharacterChangeover(life, {
      closedEra: 1,
      openedEra: 2,
      date: "1937-01-02",
      closedEraLastYear: 1936,
      firmName: state.firmName,
    });
    life = confirmCharacterChangeover(life, {
      assistant: life.assistant.customization,
      continuingBrokerLook: {
        hairStyle: life.headBroker.customization.hairStyle,
        outfit: life.headBroker.customization.outfit,
      },
    });
    life = applyCharacterChangeover(life, {
      closedEra: 2,
      openedEra: 3,
      date: "1950-01-07",
      closedEraLastYear: 1949,
      firmName: state.firmName,
    });
    expect(life.pendingChangeover?.brokerRetired).toBe(false);
    life = confirmCharacterChangeover(life, {
      assistant: life.assistant.customization,
      continuingBrokerLook: {
        hairStyle: life.headBroker.customization.hairStyle,
        outfit: life.headBroker.customization.outfit,
      },
    });
    life = applyCharacterChangeover(life, {
      closedEra: 3,
      openedEra: 4,
      date: "1963-01-05",
      closedEraLastYear: 1962,
      firmName: state.firmName,
    });
    expect(life.pendingChangeover?.brokerRetired).toBe(true);
    expect(life.pendingChangeover?.descendantOffered).toBe(true);
    expect(life.retiredBrokers).toHaveLength(1);
    expect(life.retiredBrokers[0]!.customization.displayName).toBe(
      "Josephine Alvarez"
    );
    // The seated successor is the descendant offer.
    expect(
      life.headBroker.customization.displayName.endsWith(" Alvarez")
    ).toBe(true);
    expect(life.headBroker.customization.ageYears).toBe(22);
    expect(life.headBroker.tenureStartYear).toBe(1963);
    expect(life.departedAssistants).toHaveLength(3);
  });

  it("walks the first trade whole: offer, floor, board, ticket, fill, book, week, close — and settles (Decisions 12, 97)", () => {
    let state = foundCreated(data);
    expect(state.characters.tour.status).toBe("offered");
    expect(tourOfferLine(state)).toContain("Sadie Osei");
    expect(guidanceLevelForTier("Classroom")).toBe("full");
    expect(guidanceLevelForTier("Standard")).toBe("standard");
    expect(guidanceLevelForTier("Hardcore")).toBe("minimal");

    state = acceptTourOffer(state);
    expect(state.characters.tour.step).toBe("enterFloor");
    expect(
      tourLineFor(state, "office", {
        dateLabel: "Saturday, January 2, 1926",
        cashCents: state.cashCents,
        holdingsValueCents: 0,
      })
    ).toContain("Trading Floor");

    state = noteTourFloorOpened(state);
    expect(state.characters.tour.step).toBe("board");

    const listed = getListedCompanies(data, state.currentDate);
    const company = listed[0]!;
    state = noteTourCompanyChosen(state, company.name);
    expect(state.characters.tour.step).toBe("setQuantity");
    expect(state.characters.tour.chosenCompanyName).toBe(company.name);

    state = noteTourQuantitySet(state);
    expect(state.characters.tour.step).toBe("buy");

    const preview = previewFirmTrade(data, state, company.id, "buy", 10);
    const traded = executeFirmTrade(data, state, company.id, "buy", 10);
    expect(traded.ok).toBe(true);
    state = noteTourBuyFilled(traded.state, {
      companyName: company.name,
      shares: 10,
      commissionCents: preview.commissionCents,
    });
    expect(state.characters.tour.step).toBe("afterFill");
    expect(state.characters.tour.filledCommissionCents).toBe(
      preview.commissionCents
    );
    const fillLine = tourLineFor(state, "floor", {
      dateLabel: "Saturday, January 2, 1926",
      cashCents: state.cashCents,
      holdingsValueCents: 0,
    });
    expect(fillLine).toContain(company.name);
    expect(fillLine).toContain("10 shares");

    state = noteTourPortfolioOpened(state);
    expect(state.characters.tour.step).toBe("portfolio");
    state = noteTourPortfolioReturned(state);
    expect(state.characters.tour.step).toBe("advanceWeek");
    state = noteTourWeekAdvanced(state);
    expect(state.characters.tour.step).toBe("closing");
    const closing = tourLineFor(state, "office", {
      dateLabel: "Saturday, January 9, 1926",
      cashCents: state.cashCents,
      holdingsValueCents: 12345,
    });
    expect(closing).toContain("That is the whole of it");
    state = finishTour(state);
    expect(state.characters.tour.status).toBe("settled");
    // A settled tour is never offered again.
    expect(acceptTourOffer(state).characters.tour.status).toBe("settled");
  });

  it("settles the tour on a decline and on an early end, and resumes a walking tour on a return (Small-Calls Clearance 5, 6)", () => {
    let state = foundCreated(data);
    const declined = declineTourOffer(state);
    expect(declined.characters.tour.status).toBe("settled");

    state = acceptTourOffer(state);
    state = noteTourFloorOpened(state);
    const ended = endTour(state);
    expect(ended.characters.tour.status).toBe("settled");

    const resumed = acceptTourResume(state);
    expect(resumed.characters.tour.status).toBe("walking");
    expect(resumed.characters.tour.resumed).toBe(true);
    expect(resumed.characters.tour.step).toBe("board");
    // A resumed walk speaks its pointer in the office.
    expect(
      tourLineFor(resumed, "office", {
        dateLabel: "Saturday, January 2, 1926",
        cashCents: resumed.cashCents,
        holdingsValueCents: 0,
      })
    ).toContain("Trading Floor");
  });

  it("carries a trade made ahead of the plaque forward past the steps it completes", () => {
    let state = foundCreated(data);
    state = acceptTourOffer(state);
    state = noteTourFloorOpened(state);
    state = noteTourBuyFilled(state, {
      companyName: "Early Company",
      shares: 5,
      commissionCents: 100,
    });
    expect(state.characters.tour.step).toBe("afterFill");
    expect(state.characters.tour.chosenCompanyName).toBe("Early Company");
  });

  it("seats the character book at the save door onto a pre-Step-13 save, with no cent moved and no standing lost", () => {
    const state = foundCreated(data);
    const legacy = JSON.parse(JSON.stringify(state)) as GameState;
    delete (legacy as unknown as Record<string, unknown>).characters;
    legacy.assistantId = "clara";
    const repaired = ensureFullGameBooks(data, legacy);
    expect(repaired.characters).toBeTruthy();
    expect(repaired.characters.assistant.customization.displayName).toBe(
      "Clara Bell"
    );
    expect(repaired.cashCents).toBe(state.cashCents);
    expect(repaired.characters.tour.status).toBe("offered");
    // A save carrying the book passes untouched.
    const again = ensureFullGameBooks(data, repaired);
    expect(again.characters).toBe(repaired.characters);
  });

  it(
    "traverses the century: eight departures, the ninth assistant standing at the close, no changeover at December 2026 (Decision 172)",
    async () => {
      // The century traversal carries the Step 4 test's own
      // long timeout: 5,269 weekly steps on the trial packs.
      // The loop yields to the event loop every 200 steps: a
      // fully synchronous minute-long block starves the test
      // worker's own reporting channel (the vitest worker RPC
      // timeout artifact), which is machinery, not evidence.
      let state = createNewGame(data, {
        firmName: "Century Character House",
        tier: "Classroom",
        broker: DEFAULT_BROKER_APPEARANCE,
        assistantId: "mabel",
        headBroker: {
          displayName: "Arthur Whitman",
          gender: "man",
          ethnicBackground: "European American",
          hairStyle: "Slicked Back",
          hairColor: "Brown",
          ageYears: 34,
          outfit: "Pinstripe Suit",
        },
        assistant: LEGACY_ASSISTANT_CHARACTERS.mabel,
      });
      // The Step 4 traversal's own fixture, so the passive firm
      // never meets the Bankruptcy Road: 25 shares of each of the
      // eight founding listings, held untouched for the century.
      for (const company of getListedCompanies(data, state.currentDate)) {
        const traded = executeFirmTrade(data, state, company.id, "buy", 25);
        expect(traded.ok).toBe(true);
        state = traded.state;
      }
      let steps = 0;
      while (!state.eraComplete && steps < 6000) {
        const result = advanceOneWeek(data, state);
        state = result.state;
        steps += 1;
        if (steps % 200 === 0) {
          await new Promise((resolveYield) => setTimeout(resolveYield, 0));
        }
        // Each standing changeover is confirmed as the page
        // would: the dealt people stand.
        const pending = state.characters.pendingChangeover;
        if (pending) {
          state = {
            ...state,
            characters: confirmCharacterChangeover(state.characters, {
              assistant: state.characters.assistant.customization,
              headBroker: pending.brokerRetired
                ? state.characters.headBroker.customization
                : undefined,
              continuingBrokerLook: pending.brokerRetired
                ? undefined
                : {
                    hairStyle:
                      state.characters.headBroker.customization.hairStyle,
                    outfit: state.characters.headBroker.customization.outfit,
                  },
            }),
          };
        }
      }
      expect(state.eraComplete).toBe(true);
      const life = state.characters;
      expect(life.departedAssistants).toHaveLength(8);
      expect(life.departedAssistants.map((d) => d.closedEra)).toEqual([
        1, 2, 3, 4, 5, 6, 7, 8,
      ]);
      expect(life.departedAssistants[0]!.departedName).toBe("Mabel Finch");
      expect(life.pendingChangeover).toBeNull();
      // The founding broker (34 in 1926) retired at Era 3's close.
      expect(life.retiredBrokers.length).toBeGreaterThanOrEqual(1);
      expect(life.retiredBrokers[0]!.customization.displayName).toBe(
        "Arthur Whitman"
      );
      // Every era record but the last names its departed assistant.
      const records = state.eraCloseRecords ?? [];
      expect(records).toHaveLength(9);
      for (const record of records.slice(0, 8)) {
        expect(record.departedAssistantName).toBeTruthy();
        expect(record.successorAssistantName).toBeTruthy();
      }
      expect(records[8]!.departedAssistantName).toBeUndefined();
    },
    600000
  );
});
