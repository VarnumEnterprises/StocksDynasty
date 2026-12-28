// Stocks Dynasty — character life: the creator, the aging, the
// succession, and the assistant's tutorial voice (Step 13 —
// Character Life; register rows R22, R23, R24).
//
// The port of the Flutter reference line's character machinery
// (packages/stocks_dynasty_engine/lib/src/characters.dart;
// app-wiring/lib/founding.dart's curated lists and descendant
// offer; app-wiring/lib/era_state.dart's aging and succession
// law; app-wiring/lib/tutorial.dart's walk) into this build's
// engine form. The settled law it carries:
//
//   * Both figures are created in full (Decisions 15, 35, 36):
//     presets, hairstyles, ages, outfits, and diverse options
//     throughout, for the head broker AND the assistant — the
//     assistant is no longer a choice among three fixed
//     portraits. No option is era-locked and none is
//     gender-locked. The summary panel's heading is the role
//     alone.
//   * The head broker ages with the calendar (Decision 38):
//     the stored age is the age carried into the tenure, the
//     standing age is read off the year, and the portrait grays
//     on the reference painter's one age factor. Retirement
//     falls at 65, judged only at an era's close, never mid-era.
//   * A new assistant takes the desk at every era turn
//     (Decision 39), the outgoing one leaving for the settled
//     happy reason of the era, under its settled heading; the
//     role title keys by date entire (Decisions 111–171).
//   * A retiring head broker's first successor offer is the
//     family descendant (Decision 48); a continuing broker may
//     change hair and outfit only at a turn (Decision 38(b)).
//   * Character facts move no money and bend no mechanic
//     (Decision 40): every function here is cosmetic and
//     narrative, and the tests prove the books stand untouched.
//   * The assistant is the tutorial (Decisions 12, 97): the
//     first-trade walkthrough stands whole at every guidance
//     level once accepted, remembers its progress per firm,
//     and offers a quiet resume on a return; she prepares and
//     explains, and executes nothing.

import { formatMoney } from "./formatting";
import { variationHash } from "./staffing";
import type {
  AssistantDepartureRecord,
  AssistantId,
  BrokerAppearance,
  CharacterChangeover,
  CharacterCustomization,
  CharacterGender,
  CharacterLifeState,
  GameState,
  OfficeCharacter,
  StartingTier,
  TourState,
  TourStepId,
} from "./types";

/* ==================== THE CURATED LISTS (the reference founding page's own) ==================== */

export const CHARACTER_GENDERS: readonly {
  value: CharacterGender;
  label: string;
}[] = [
  { value: "woman", label: "Woman" },
  { value: "man", label: "Man" },
  { value: "nonBinary", label: "Nonbinary" },
];

export const CHARACTER_BACKGROUNDS: readonly string[] = [
  "African American",
  "European American",
  "Latino American",
  "East Asian American",
];

export const CHARACTER_HAIR_STYLES: readonly string[] = [
  "Slicked Back",
  "Bob / Cloche",
  "Curly",
  "Side Part",
];

export const CHARACTER_HAIR_COLORS: readonly string[] = [
  "Black",
  "Brown",
  "Blond",
  "Red",
  "Gray",
];

/** The age choices of the design page: the drawn label and the years it sets. */
export const CHARACTER_AGE_OPTIONS: readonly {
  label: string;
  years: number;
}[] = [
  { label: "Young 22", years: 22 },
  { label: "Adult 34", years: 34 },
  { label: "Middle 50", years: 50 },
  { label: "Senior 62", years: 62 },
];

/** The outfits of the design page, open to every character (Decision 35). */
export const CHARACTER_OUTFITS: readonly string[] = [
  "Pinstripe Suit",
  "Three-Piece Vest",
  "Flapper Dress",
  "Fedora and Coat",
];

/** Name pools for Randomize Name: era-plausible American names, one pool for every character. */
export const CHARACTER_FIRST_NAMES: readonly string[] = [
  "Arthur", "Elias", "Henry", "Walter", "George", "Charles", "James",
  "Thomas", "Samuel", "David", "Marco", "Kenji", "Anna", "Clara",
  "Margaret", "Josephine", "Rosa", "Helen", "Dorothy", "Ruth",
  "Lillian", "Frances", "Alice", "Grace", "Florence", "Beatrice",
  "Sadie", "Mei", "Yuki", "Priya",
];

export const CHARACTER_LAST_NAMES: readonly string[] = [
  "Whitman", "Chen", "Novak", "Harlow", "Delacroix", "Okafor",
  "Rossi", "Goldstein", "Murphy", "Kowalski", "Nakamura", "Garcia",
  "Johnson", "Williams", "Kim", "Patel", "Alvarez", "Doyle",
  "Fischer", "Osei",
];

/**
 * One portrait preset of the design page's Portraits row: a
 * whole starting look. It carries the identity facts the engine
 * stores (background and gender), the drawing facts this build's
 * portrait painter reads (its standing BrokerAppearance bundle),
 * and default hair and outfit choices. Choosing one applies the
 * bundle; every part of it can then be changed on its own, and
 * no part is locked to any gender.
 */
export interface CharacterPreset {
  description: string;
  ethnicBackground: string;
  gender: CharacterGender;
  defaultHairColor: string;
  defaultHairStyle: string;
  defaultOutfit: string;
  appearance: BrokerAppearance;
}

export const CHARACTER_PRESETS: readonly CharacterPreset[] = [
  {
    description: "Portrait: African American woman with curly hair",
    ethnicBackground: "African American",
    gender: "woman",
    defaultHairColor: "Black",
    defaultHairStyle: "Curly",
    defaultOutfit: "Flapper Dress",
    appearance: {
      skinTone: "bronze", hairStyle: "waves", hairColor: "raven",
      suitColor: "forest", eyewear: "none", accent: "pearl",
    },
  },
  {
    description: "Portrait: European American woman with a bob",
    ethnicBackground: "European American",
    gender: "woman",
    defaultHairColor: "Brown",
    defaultHairStyle: "Bob / Cloche",
    defaultOutfit: "Flapper Dress",
    appearance: {
      skinTone: "ivory", hairStyle: "bob", hairColor: "chestnut",
      suitColor: "navy", eyewear: "none", accent: "pearl",
    },
  },
  {
    description: "Portrait: European American man with glasses",
    ethnicBackground: "European American",
    gender: "man",
    defaultHairColor: "Brown",
    defaultHairStyle: "Slicked Back",
    defaultOutfit: "Pinstripe Suit",
    appearance: {
      skinTone: "ivory", hairStyle: "slick", hairColor: "chestnut",
      suitColor: "navy", eyewear: "round", accent: "mustache",
    },
  },
  {
    description: "Portrait: Latino American man with a side part",
    ethnicBackground: "Latino American",
    gender: "man",
    defaultHairColor: "Black",
    defaultHairStyle: "Side Part",
    defaultOutfit: "Three-Piece Vest",
    appearance: {
      skinTone: "warm", hairStyle: "parted", hairColor: "raven",
      suitColor: "charcoal", eyewear: "none", accent: "cravat",
    },
  },
  {
    description: "Portrait: African American man with glasses",
    ethnicBackground: "African American",
    gender: "man",
    defaultHairColor: "Black",
    defaultHairStyle: "Slicked Back",
    defaultOutfit: "Three-Piece Vest",
    appearance: {
      skinTone: "deep", hairStyle: "slick", hairColor: "raven",
      suitColor: "charcoal", eyewear: "round", accent: "mustache",
    },
  },
  {
    description: "Portrait: East Asian American man with a side part",
    ethnicBackground: "East Asian American",
    gender: "man",
    defaultHairColor: "Black",
    defaultHairStyle: "Side Part",
    defaultOutfit: "Pinstripe Suit",
    appearance: {
      skinTone: "warm", hairStyle: "parted", hairColor: "raven",
      suitColor: "navy", eyewear: "none", accent: "bowtie",
    },
  },
];

/** The preset a look stands on: the pair of background and gender names exactly one preset; a look naming none takes the first preset of its background, and the row's first beyond that — the drawing always stands on a bundle of the row. */
export function presetForCharacter(
  customization: CharacterCustomization
): CharacterPreset {
  for (const preset of CHARACTER_PRESETS) {
    if (
      preset.ethnicBackground === customization.ethnicBackground &&
      preset.gender === customization.gender
    ) {
      return preset;
    }
  }
  for (const preset of CHARACTER_PRESETS) {
    if (preset.ethnicBackground === customization.ethnicBackground) {
      return preset;
    }
  }
  return CHARACTER_PRESETS[0]!;
}

/** A fresh customization standing on one preset, under a name and at an age: the design page's starting point for either role. */
export function customizationFromPreset(
  presetIndex: number,
  displayName: string,
  ageYears: number
): CharacterCustomization {
  const preset =
    CHARACTER_PRESETS[
      Math.max(0, Math.min(CHARACTER_PRESETS.length - 1, presetIndex))
    ]!;
  return {
    displayName,
    gender: preset.gender,
    ethnicBackground: preset.ethnicBackground,
    hairStyle: preset.defaultHairStyle,
    hairColor: preset.defaultHairColor,
    ageYears,
    outfit: preset.defaultOutfit,
  };
}

/* ==================== SEEDED VARIATION (Decision 89) ==================== */

/** One deterministic pick from a list, by the run's own variation hash of the seed key — the same pick on every device and every run. */
export function seededPick<T>(seedKey: string, list: readonly T[]): T {
  const hash = variationHash(seedKey);
  const index = Number(((hash % BigInt(list.length)) + BigInt(list.length)) % BigInt(list.length));
  return list[index]!;
}

export function seededCharacterName(seedKey: string): string {
  const first = seededPick(`${seedKey}|first`, CHARACTER_FIRST_NAMES);
  const last = seededPick(`${seedKey}|last`, CHARACTER_LAST_NAMES);
  return `${first} ${last}`;
}

/**
 * Randomize Look (Decision 35(a)): a new preset bundle, hair,
 * and outfit, dealt by the seed — the name and the age are the
 * player's own and stay where they stand, as the reference
 * page's button leaves them.
 */
export function randomizeCharacterLook(
  seedKey: string,
  current: CharacterCustomization
): CharacterCustomization {
  const presetIndex = Number(
    ((variationHash(`${seedKey}|preset`) % 6n) + 6n) % 6n
  );
  const dealt = customizationFromPreset(
    presetIndex,
    current.displayName,
    current.ageYears
  );
  return {
    ...dealt,
    hairStyle: seededPick(`${seedKey}|hair-style`, CHARACTER_HAIR_STYLES),
    hairColor: seededPick(`${seedKey}|hair-color`, CHARACTER_HAIR_COLORS),
    outfit: seededPick(`${seedKey}|outfit`, CHARACTER_OUTFITS),
  };
}

/** Randomize Name (Decision 35(b)): a whole new name from the one pool, dealt by the seed. */
export function randomizeCharacterName(
  seedKey: string,
  current: CharacterCustomization
): CharacterCustomization {
  return { ...current, displayName: seededCharacterName(seedKey) };
}

/* ==================== AGING (Decision 38) ==================== */

/** The retirement age of Decision 38: eligibility at 65, judged only at an era's close. */
export const RETIREMENT_AGE_YEARS = 65;

/** A character's age in a calendar year: the age carried into the tenure plus the years the tenure has run. The stored customization never changes. */
export function characterAgeInYear(
  character: OfficeCharacter,
  year: number
): number {
  return (
    character.customization.ageYears + (year - character.tenureStartYear)
  );
}

/** Whether the head broker retires at the changeover closing an era whose last year is given: at or past 65 in that year, never mid-era. */
export function brokerRetiresAtEraClose(
  broker: OfficeCharacter,
  closedEraLastYear: number
): boolean {
  return characterAgeInYear(broker, closedEraLastYear) >= RETIREMENT_AGE_YEARS;
}

/**
 * How far age has written itself on a face: 0 at twenty-eight
 * and under, rising evenly to 1 at sixty-eight and beyond —
 * the reference painter's one factor, from which every mark of
 * age derives. Nothing but the portrait reads it (Decision 40).
 */
export function portraitAgeFactor(ageYears: number): number {
  if (ageYears <= 28) return 0;
  if (ageYears >= 68) return 1;
  return (ageYears - 28) / 40;
}

const HAIR_COLOR_TO_PAINTER: Record<string, BrokerAppearance["hairColor"]> = {
  Black: "raven",
  Brown: "chestnut",
  Blond: "blond",
  Red: "red",
  Gray: "silver",
};

const HAIR_STYLE_TO_PAINTER: Record<string, BrokerAppearance["hairStyle"]> = {
  "Slicked Back": "slick",
  "Bob / Cloche": "bob",
  Curly: "waves",
  "Side Part": "parted",
};

/**
 * The portrait bundle a character stands in at a year: the
 * preset's drawing facts, the character's own hair laid over
 * them, and the hair grayed on the age factor as the years pass
 * — the same person, older (Decision 38(c)). A face founded
 * young grays into its older self rather than changing heads.
 */
export function appearanceForCharacter(
  character: OfficeCharacter,
  year: number
): BrokerAppearance {
  const preset = presetForCharacter(character.customization);
  const age = characterAgeInYear(character, year);
  const factor = portraitAgeFactor(age);
  let hairColor =
    HAIR_COLOR_TO_PAINTER[character.customization.hairColor] ??
    preset.appearance.hairColor;
  if (factor >= 0.5 && hairColor !== "silver") {
    // The painter's graying, read at this build's palette
    // resolution: past the factor's midpoint the hair stands
    // silver, the visible mark of the years on the portrait.
    hairColor = "silver";
  }
  return {
    ...preset.appearance,
    hairStyle:
      HAIR_STYLE_TO_PAINTER[character.customization.hairStyle] ??
      preset.appearance.hairStyle,
    hairColor,
  };
}

/* ==================== THE ASSISTANT'S TITLE, KEYED BY DATE (Decisions 12, 111–171) ==================== */

/**
 * The job title the assistant holds in a given year, keyed
 * entire from the settled record: Era 2's keying by Decision
 * 111, Era 3's by 114, Era 4's by 123, Era 5's by 130, Era 6's
 * by 139, Era 7's by 148, Era 8's by 158, and Era 9's by 171 —
 * the last title the game's assistants will carry; the keying
 * ends at December 2026.
 */
export function assistantRoleTitleForYear(year: number): string {
  if (year < 1942) return "Office Clerk";
  if (year < 1946) return "Office Secretary";
  if (year < 1955) return "Secretary and Analyst";
  if (year < 1960) return "Executive Secretary and Analyst";
  if (year < 1967) return "Secretary and Research Analyst";
  if (year < 1971) return "Administrative Assistant and Research Analyst";
  if (year < 1980) return "Research Analyst";
  if (year < 1984) return "Senior Research Analyst";
  if (year < 1993) return "Senior Research Analyst and Computer Coordinator";
  if (year < 1996) return "Senior Research Analyst and Network Coordinator";
  if (year < 2003) return "Senior Research Analyst and Online Coordinator";
  if (year < 2007) {
    return "Senior Research Analyst and Internet Research Coordinator";
  }
  if (year < 2013) return "Senior Research Analyst and Digital Coordinator";
  if (year < 2017) return "Senior Research Analyst and Mobile Coordinator";
  if (year < 2023) {
    return "Senior Research Analyst and Applications Coordinator";
  }
  if (year < 2025) {
    return "Senior Research Analyst and Machine Research Coordinator";
  }
  return "Senior Research Analyst and Machine Coordinator";
}

/* ==================== SUCCESSION (Decisions 39, 47, 48, 111–172) ==================== */

/**
 * One era turn's settled succession facts, keyed by the era
 * being OPENED: the outgoing assistant's departure heading and
 * happy reason, and the incoming assistant's arrival heading.
 * Era 6's turn (opening Era 7) stands on the short built form
 * by ruling (Decision 148): its heading stands null and its
 * reason is the short form itself. No turn stands at the
 * century's close (Decision 172, Form A).
 */
export const ASSISTANT_SUCCESSIONS: Record<
  number,
  {
    departureHeading: string | null;
    departureReason: string;
    arrivalHeading: string;
  }
> = {
  2: {
    departureHeading: "A Voice on the Air",
    departureReason: "won a radio contest and is going on tour as a singer",
    arrivalHeading: "The New Hand at the Desk",
  },
  3: {
    departureHeading: "The New Lights Across Town",
    departureReason: "has been hired by a television studio",
    arrivalHeading: "The New Hand at the Desk",
  },
  4: {
    departureHeading: "The New Machine Down the Hall",
    departureReason:
      "is leaving to feed true numbers to the electronic computer across the street",
    arrivalHeading: "The New Hand at the Desk",
  },
  5: {
    departureHeading: "The Band Needs a Keyboard Player",
    departureReason: "is leaving to start a rock band",
    arrivalHeading: "The New Hand at the Desk",
  },
  6: {
    departureHeading: "A Letter from Houston",
    departureReason: "has been accepted as an astronaut trainee",
    arrivalHeading: "The New Hand at the Screen",
  },
  7: {
    departureHeading: null,
    departureReason: "is leaving to found a computer company in a garage",
    arrivalHeading: "The New Hand at the Always-On Desk",
  },
  8: {
    departureHeading: "The Reference Hand Takes Her Leave",
    departureReason:
      "retired early on one very lucky tip the firm once passed along, to keep a public library's reference room across the river",
    arrivalHeading: "The New Hand at the Pocket Desk",
  },
  9: {
    departureHeading: "The Application Hand Takes Her Leave to Write",
    departureReason: "is leaving to write the great novel of the recovery",
    arrivalHeading: "The New Hand at the Reading Desk",
  },
};

/**
 * The family descendant offered first to a retiring head
 * broker's player (Decision 48): the retiring broker's family —
 * the same background, the same hairstyle, the family hair
 * color where it is not the gray of age — the family surname
 * as the name's second half, at the Young age. An offer, never
 * an obligation: the design page's full machinery stands
 * behind it, and Randomize stands beside it.
 */
export function descendantOfferFor(
  retiring: OfficeCharacter,
  seedKey: string
): CharacterCustomization {
  const old = retiring.customization;
  const preset = presetForCharacter(old);
  const surname =
    old.displayName.trim().split(/\s+/).slice(-1)[0] ?? "";
  const first = seededPick(`${seedKey}|descendant-first`, CHARACTER_FIRST_NAMES);
  return {
    displayName: `${first} ${surname || seededPick(`${seedKey}|descendant-last`, CHARACTER_LAST_NAMES)}`,
    gender: preset.gender,
    ethnicBackground: old.ethnicBackground,
    hairStyle: old.hairStyle,
    hairColor:
      old.hairColor === "Gray" ? preset.defaultHairColor : old.hairColor,
    ageYears: 22,
    outfit: seededPick(`${seedKey}|descendant-outfit`, CHARACTER_OUTFITS),
  };
}

/** The successor assistant dealt at an era turn, before the design page's hand: a dealt preset and name under the firm's seed, at the Adult age — the page's full machinery stands behind the deal, exactly as the descendant stands behind the broker's. */
export function dealtSuccessorAssistant(
  firmName: string,
  openedEra: number,
  tenureStartYear: number
): OfficeCharacter {
  const seedKey = `${firmName}|assistant-successor|era-${openedEra}`;
  const presetIndex = Number(
    ((variationHash(`${seedKey}|preset`) % 6n) + 6n) % 6n
  );
  return {
    role: "assistant",
    customization: customizationFromPreset(
      presetIndex,
      seededCharacterName(seedKey),
      34
    ),
    tenureStartYear,
  };
}

/**
 * The era turn's character movement, entire: the assistant
 * succession seated, the departure recorded in the dynasty's
 * line, the head broker's retirement judged at the closed
 * era's last year, and the changeover left standing for the
 * design page. Purely cosmetic (Decision 40): no figure of
 * any book is read or moved here.
 */
export function applyCharacterChangeover(
  life: CharacterLifeState,
  options: {
    closedEra: number;
    openedEra: number;
    date: string;
    closedEraLastYear: number;
    firmName: string;
  }
): CharacterLifeState {
  const succession = ASSISTANT_SUCCESSIONS[options.openedEra];
  const openedYear = Number(options.date.slice(0, 4));
  const departed = life.assistant;
  const successor = dealtSuccessorAssistant(
    options.firmName,
    options.openedEra,
    openedYear
  );
  const retired = brokerRetiresAtEraClose(
    life.headBroker,
    options.closedEraLastYear
  );
  const changeover: CharacterChangeover = {
    closedEra: options.closedEra,
    openedEra: options.openedEra,
    date: options.date,
    brokerRetired: retired,
    departedAssistantName: departed.customization.displayName,
    departureHeading: succession?.departureHeading ?? null,
    departureReason: succession?.departureReason ?? "",
    arrivalHeading: succession?.arrivalHeading ?? "The New Hand at the Desk",
    descendantOffered: retired,
  };
  return {
    ...life,
    headBroker: retired
      ? {
          role: "headBroker",
          customization: descendantOfferFor(
            life.headBroker,
            `${options.firmName}|descendant|era-${options.openedEra}`
          ),
          tenureStartYear: openedYear,
        }
      : life.headBroker,
    assistant: successor,
    retiredBrokers: retired
      ? [...life.retiredBrokers, life.headBroker]
      : life.retiredBrokers,
    departedAssistants: [
      ...life.departedAssistants,
      {
        closedEra: options.closedEra,
        departedName: departed.customization.displayName,
        heading: succession?.departureHeading ?? null,
        reason: succession?.departureReason ?? "",
        successorName: successor.customization.displayName,
      } satisfies AssistantDepartureRecord,
    ],
    pendingChangeover: changeover,
  };
}

/**
 * The design page's confirming hand at a changeover
 * (Decisions 38(b), 47): the new assistant is taken in full;
 * a retired broker's successor is taken in full; a continuing
 * broker takes hair and outfit only — the function's own
 * shape enforces the fixed list, whatever the page sends.
 * The standing clears. Cosmetic entire: no book is touched.
 */
export function confirmCharacterChangeover(
  life: CharacterLifeState,
  choices: {
    assistant: CharacterCustomization;
    headBroker?: CharacterCustomization;
    continuingBrokerLook?: { hairStyle: string; outfit: string };
  }
): CharacterLifeState {
  const pending = life.pendingChangeover;
  if (!pending) return life;
  let headBroker = life.headBroker;
  if (pending.brokerRetired && choices.headBroker) {
    headBroker = {
      ...headBroker,
      customization: { ...choices.headBroker },
    };
  } else if (!pending.brokerRetired && choices.continuingBrokerLook) {
    headBroker = {
      ...headBroker,
      customization: {
        ...headBroker.customization,
        hairStyle: choices.continuingBrokerLook.hairStyle,
        outfit: choices.continuingBrokerLook.outfit,
      },
    };
  }
  return {
    ...life,
    headBroker,
    assistant: {
      ...life.assistant,
      customization: { ...choices.assistant },
    },
    pendingChangeover: null,
  };
}

/* ==================== SEATING (founding and the save door) ==================== */

/** The founding assistants of the standing build, as full characters: the three names the build has always carried, standing on the presets their portraits stand on. A founding that creates its assistant in the creator takes the creator's character instead. */
export const LEGACY_ASSISTANT_CHARACTERS: Record<AssistantId, CharacterCustomization> = {
  mabel: {
    displayName: "Mabel Finch",
    gender: "woman",
    ethnicBackground: "European American",
    hairStyle: "Bob / Cloche",
    hairColor: "Brown",
    ageYears: 34,
    outfit: "Flapper Dress",
  },
  elias: {
    displayName: "Elias Reed",
    gender: "man",
    ethnicBackground: "European American",
    hairStyle: "Slicked Back",
    hairColor: "Brown",
    ageYears: 34,
    outfit: "Pinstripe Suit",
  },
  clara: {
    displayName: "Clara Bell",
    gender: "woman",
    ethnicBackground: "African American",
    hairStyle: "Curly",
    hairColor: "Black",
    ageYears: 34,
    outfit: "Flapper Dress",
  },
};

/** The head broker a save's standing portrait stands for, where the save carries no character: the portrait's own bundle read back into a character at the Adult age of the record's worked example, under the name the roster has always carried. */
export function legacyHeadBrokerCharacter(
  appearance: BrokerAppearance,
  tenureStartYear: number
): OfficeCharacter {
  const preset =
    CHARACTER_PRESETS.find(
      (p) =>
        p.appearance.skinTone === appearance.skinTone &&
        p.appearance.hairStyle === appearance.hairStyle &&
        p.appearance.suitColor === appearance.suitColor
    ) ?? CHARACTER_PRESETS[2]!;
  return {
    role: "headBroker",
    customization: {
      displayName: "The Head Broker",
      gender: preset.gender,
      ethnicBackground: preset.ethnicBackground,
      hairStyle: preset.defaultHairStyle,
      hairColor: preset.defaultHairColor,
      ageYears: 34,
      outfit: preset.defaultOutfit,
    },
    tenureStartYear,
  };
}

export function createTourState(): TourState {
  return {
    status: "offered",
    step: "enterFloor",
    chosenCompanyName: null,
    filledCompanyName: null,
    filledShares: 0,
    filledCommissionCents: 0,
    resumed: false,
  };
}

/** The character book seated at a founding: the created people where the founding created them, the standing views' people where it did not. */
export function createCharacterLife(options: {
  openingYear: number;
  brokerAppearance: BrokerAppearance;
  assistantId: AssistantId;
  headBroker?: CharacterCustomization;
  assistant?: CharacterCustomization;
}): CharacterLifeState {
  return {
    headBroker: options.headBroker
      ? {
          role: "headBroker",
          customization: { ...options.headBroker },
          tenureStartYear: options.openingYear,
        }
      : legacyHeadBrokerCharacter(
          options.brokerAppearance,
          options.openingYear
        ),
    assistant: {
      role: "assistant",
      customization: {
        ...(options.assistant ??
          LEGACY_ASSISTANT_CHARACTERS[options.assistantId]),
      },
      tenureStartYear: options.openingYear,
    },
    retiredBrokers: [],
    departedAssistants: [],
    pendingChangeover: null,
    tour: createTourState(),
  };
}

/** The character book a state carries, seated defensively: a state that reaches a reader without its book reads on its standing views, as the roster's own guard reads. The save door is the one road that seats a real book onto an old save. */
export function characterLifeOf(state: GameState): CharacterLifeState {
  if (state.characters) return state.characters;
  const year = Number(state.currentDate.slice(0, 4)) || 1926;
  return createCharacterLife({
    openingYear: year,
    brokerAppearance: state.broker,
    assistantId: state.assistantId,
  });
}

/** The standing assistant as the surfaces name her: her own name, and her title keyed at the given year (the current year where none is given). */
export function assistantProfileFor(
  state: GameState,
  year?: number
): { fullName: string; shortName: string; roleTitle: string } {
  const life = characterLifeOf(state);
  const fullName = life.assistant.customization.displayName;
  return {
    fullName,
    shortName: fullName.split(/\s+/)[0] ?? fullName,
    roleTitle: assistantRoleTitleForYear(
      year ?? Number(state.currentDate.slice(0, 4)) ?? 1926
    ),
  };
}

/** The head broker's portrait bundle at the state's standing morning, aged by the calendar where the character book stands. */
export function headBrokerAppearanceFor(state: GameState): BrokerAppearance {
  if (!state.characters) return state.broker;
  return appearanceForCharacter(
    state.characters.headBroker,
    Number(state.currentDate.slice(0, 4)) || 1926
  );
}

/* ==================== THE TOUR (Decisions 12, 97; the tutorial build; the Small-Calls Clearance) ==================== */

export type AssistantGuidanceLevel = "full" | "standard" | "minimal";

/** How proactive the assistant is as a tutor, by difficulty: Classroom the most, Hardcore the least (Decision 12). Guidance governs how the walk is offered, never what it contains (Small-Calls Clearance 5). */
export function guidanceLevelForTier(tier: StartingTier): AssistantGuidanceLevel {
  if (tier === "Classroom") return "full";
  if (tier === "Hardcore") return "minimal";
  return "standard";
}

export type TourPlacement = "office" | "floor" | "portfolio";

/** The facts the tour's closing line speaks, read from the living state by the caller. */
export interface TourLineContext {
  dateLabel: string;
  cashCents: number;
  holdingsValueCents: number;
}

function withTour(state: GameState, tour: TourState): GameState {
  const life = characterLifeOf(state);
  if (
    life.tour.status === tour.status &&
    life.tour.step === tour.step &&
    life.tour.chosenCompanyName === tour.chosenCompanyName &&
    life.tour.filledCompanyName === tour.filledCompanyName &&
    life.tour.filledShares === tour.filledShares &&
    life.tour.filledCommissionCents === tour.filledCommissionCents &&
    life.tour.resumed === tour.resumed
  ) {
    return state;
  }
  return { ...state, characters: { ...life, tour } };
}

function settleTour(state: GameState): GameState {
  const life = characterLifeOf(state);
  return withTour(state, { ...life.tour, status: "settled" });
}

/** Begin the Walkthrough: the walk opens at its first step. */
export function acceptTourOffer(state: GameState): GameState {
  const life = characterLifeOf(state);
  if (life.tour.status !== "offered") return state;
  return withTour(state, {
    ...life.tour,
    status: "walking",
    step: "enterFloor",
  });
}

/** No Thank You at the first offer: the tour settles for this firm, unbegun. */
export function declineTourOffer(state: GameState): GameState {
  const life = characterLifeOf(state);
  if (life.tour.status !== "offered") return state;
  return settleTour(state);
}

/** Resume the Walkthrough on a return visit: the walk takes up at the step it had reached, carrying the facts its lines speak. */
export function acceptTourResume(state: GameState): GameState {
  const life = characterLifeOf(state);
  if (life.tour.status !== "walking") return state;
  return withTour(state, { ...life.tour, resumed: true });
}

/** No Thank You at the resume offer: the tour settles for this firm, for good. */
export function declineTourResume(state: GameState): GameState {
  const life = characterLifeOf(state);
  if (life.tour.status !== "walking") return state;
  return settleTour(state);
}

/** End the Tour, at any step: the walk closes without penalty and settles for this firm. */
export function endTour(state: GameState): GameState {
  const life = characterLifeOf(state);
  if (life.tour.status !== "walking") return state;
  return settleTour(state);
}

/** The closing line's Thank You: the walk stands complete, and settles for this firm. */
export function finishTour(state: GameState): GameState {
  const life = characterLifeOf(state);
  if (life.tour.status !== "walking" || life.tour.step !== "closing") {
    return state;
  }
  return settleTour(state);
}

function advanceTour(
  state: GameState,
  from: TourStepId[],
  to: TourStepId,
  patch?: Partial<TourState>
): GameState {
  const life = characterLifeOf(state);
  if (life.tour.status !== "walking" || !from.includes(life.tour.step)) {
    return state;
  }
  return withTour(state, { ...life.tour, ...patch, step: to });
}

/** The Trading Floor opened: the walk steps onto the board. */
export function noteTourFloorOpened(state: GameState): GameState {
  return advanceTour(state, ["enterFloor"], "board");
}

/** A priced company was chosen on the board; at the ticket step, a different choice renames the walk's company and the step itself does not move. */
export function noteTourCompanyChosen(
  state: GameState,
  companyName: string
): GameState {
  const life = characterLifeOf(state);
  if (life.tour.status !== "walking") return state;
  if (life.tour.step === "board") {
    return withTour(state, {
      ...life.tour,
      chosenCompanyName: companyName,
      step: "setQuantity",
    });
  }
  if (
    life.tour.step === "setQuantity" &&
    life.tour.chosenCompanyName !== companyName
  ) {
    return withTour(state, { ...life.tour, chosenCompanyName: companyName });
  }
  return state;
}

/** The ticket's quantity was set, by typing or by stepping. */
export function noteTourQuantitySet(state: GameState): GameState {
  return advanceTour(state, ["setQuantity"], "buy");
}

/** An order filled: a player who trades ahead of the plaque carries the walk forward with the trade, and the fill the line speaks of is this one. */
export function noteTourBuyFilled(
  state: GameState,
  fill: { companyName: string; shares: number; commissionCents: number }
): GameState {
  const life = characterLifeOf(state);
  return advanceTour(state, ["board", "setQuantity", "buy"], "afterFill", {
    chosenCompanyName: life.tour.chosenCompanyName ?? fill.companyName,
    filledCompanyName: fill.companyName,
    filledShares: fill.shares,
    filledCommissionCents: fill.commissionCents,
  });
}

/** Your Portfolio opened, with the first holding standing in it. */
export function noteTourPortfolioOpened(state: GameState): GameState {
  return advanceTour(state, ["afterFill"], "portfolio");
}

/** The player stepped back from the portfolio to the office. */
export function noteTourPortfolioReturned(state: GameState): GameState {
  return advanceTour(state, ["portfolio"], "advanceWeek");
}

/** The calendar advanced: the walk comes home to its closing line. */
export function noteTourWeekAdvanced(state: GameState): GameState {
  return advanceTour(state, ["advanceWeek"], "closing");
}

/** The offer's invitation, in the form this firm's guidance level gives it. */
export function tourOfferLine(state: GameState): string {
  const profile = assistantProfileFor(state);
  switch (guidanceLevelForTier(state.tier)) {
    case "full":
      return `Welcome aboard. I am ${profile.fullName}, your ${profile.roleTitle}, and I keep the books and the board for this firm. Let me walk you through your first trade on the real board, at real prices, one step at a time. Every step of the walk is a step you will take on your own from here on, and the whole walk takes only a few minutes. Press Begin the Walkthrough, and we will begin.`;
    case "standard":
      return `Welcome aboard. I am ${profile.fullName}, your ${profile.roleTitle}. If you like, I will walk you through your first trade, step by step, on the real board. Press Begin the Walkthrough, and we will start at the Trading Floor.`;
    case "minimal":
      return `${profile.fullName}, your ${profile.roleTitle}. A guided first trade stands ready — press Begin the Walkthrough if you want it.`;
  }
}

/** Where the walk stopped, in plain terms, for the resume offer's line. */
function tourStoppedPhrase(step: TourStepId): string {
  switch (step) {
    case "enterFloor":
      return "its first step, here in the office";
    case "board":
      return "the board on the Trading Floor";
    case "setQuantity":
      return "the order ticket on the Trading Floor, with the quantity still to set";
    case "buy":
      return "the order ticket on the Trading Floor, with the trade still to make";
    case "afterFill":
      return "the moment just after your first trade";
    case "portfolio":
      return "the book of the firm, in Your Portfolio";
    case "advanceWeek":
      return "the turning of the week";
    case "closing":
      return "the summing up, here in the office";
  }
}

/** The resume offer's line, in the form this firm's guidance level gives it. */
export function tourResumeOfferLine(state: GameState): string {
  const life = characterLifeOf(state);
  const profile = assistantProfileFor(state);
  const stopped = tourStoppedPhrase(life.tour.step);
  switch (guidanceLevelForTier(state.tier)) {
    case "full":
      return `Welcome back. I am ${profile.fullName}, your ${profile.roleTitle}, and I keep the books and the board for this firm. Our walk through your first trade stands unfinished: when you stepped away, we had reached ${stopped}. The rest of the walk takes only a few minutes, and every step of it is a step you will take on your own from here on. Press Resume the Walkthrough, and we will take it up from that step.`;
    case "standard":
      return `Welcome back. I am ${profile.fullName}, your ${profile.roleTitle}. Our walk through your first trade stands unfinished: when you stepped away, we had reached ${stopped}. Press Resume the Walkthrough, and we will take it up from that step.`;
    case "minimal":
      return `${profile.fullName}, your ${profile.roleTitle}. Our walk through your first trade stands unfinished, at ${stopped} — press Resume the Walkthrough to finish it.`;
  }
}

/**
 * The current step's line for a page, or null where this step
 * does not speak on that page. Every line carries its next
 * action — the exact door, field, or button, named as the game
 * labels it (the tutorial clarity pass).
 */
export function tourLineFor(
  state: GameState,
  placement: TourPlacement,
  context: TourLineContext
): string | null {
  const life = characterLifeOf(state);
  const tour = life.tour;
  if (tour.status !== "walking") return null;
  // A resumed walk speaks a pointer in the office for the steps
  // that live on another page.
  if (tour.resumed && placement === "office") {
    if (tour.step === "board" || tour.step === "setQuantity" || tour.step === "buy") {
      return "Our walk waits on the Trading Floor. Step through the Trading Floor door, and we will take it up there.";
    }
    if (tour.step === "portfolio") {
      return "Our walk waits in Your Portfolio. Open Your Portfolio, and we will take it up there.";
    }
  }
  switch (tour.step) {
    case "enterFloor":
      return placement === "office"
        ? "We begin where every trade begins: on the Trading Floor, at the board. Step through the Trading Floor door, and I will be at your elbow."
        : null;
    case "board":
      return placement === "floor"
        ? "This is the board. Every price on it stands in the unit the morning's market writes it in, and the ticket shows the whole figure before you commit. Press any name on the board to open its ticket; United States Steel serves well for a first trade."
        : null;
    case "setQuantity":
      return placement === "floor"
        ? `The ticket carries ${tour.chosenCompanyName ?? "your company"} now. Set the quantity: type the number of shares in the Quantity field, or step to it with the minus and plus buttons beside the field. Ten shares is a steady size for a first trade.`
        : null;
    case "buy":
      return placement === "floor"
        ? "The ticket shows the whole cost before you commit — the shares, the commission, and the total, all together. When the figures suit you, press Buy on the ticket, and the trade is made."
        : null;
    case "afterFill":
      if (placement === "floor") {
        return `Done, and well done. ${tour.filledShares} shares of ${tour.filledCompanyName ?? "the company"} stand in the name of the firm. The commission on the trade came to ${formatMoney(tour.filledCommissionCents)} — the house takes that small share of every trade, and the ticket always shows it before you buy. Step back to the office, and we will look at the holding where it stands in the book.`;
      }
      return placement === "office"
        ? "Your first holding stands in the book of the firm. Open Your Portfolio, and we will look at it standing there."
        : null;
    case "portfolio":
      return placement === "portfolio"
        ? "This page is the book of the firm. Your holding stands here with the shares you hold, the price you paid, and the value the market gives it today. Every position you take from here on will stand on this page. When you have had your look, press Back to Office, and we will take the last step of the walk."
        : null;
    case "advanceWeek":
      if (placement === "office") {
        return "One step remains, and it waits on the Trading Floor. Step through the Trading Floor door; the Advance control there moves the calendar forward one week, and every price on the board takes its new standing.";
      }
      return placement === "floor"
        ? "Press Advance One Week, up at the right. The calendar moves forward one week, every price on the board takes its new standing, and your holding is valued at the new price."
        : null;
    case "closing":
      if (placement === "floor") {
        return "The week has turned. Step back to the office, and we will sum up where the firm stands.";
      }
      return placement === "office"
        ? `That is the whole of it — the board, the ticket, the book, and the turning week. The firm stands on ${context.dateLabel} with ${formatMoney(context.cashCents)} in cash and holdings worth ${formatMoney(context.holdingsValueCents)}. The floor is yours from here, and I am at this desk whenever a step wants explaining. Press Thank You, and go about the business of the firm.`
        : null;
  }
}
