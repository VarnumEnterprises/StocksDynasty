/**
 * The Game Encyclopedia — the machinery of roadmap line 0.16.x
 * (Step 11 — Encyclopedia and Descriptions; Decisions 241–252,
 * with Decisions 55, 56, 63, and 64 standing behind them).
 *
 * The entries live in a content pack of their own (Decision
 * 242): one book for both data sets, era-keyed within it, loaded
 * from public/data/encyclopedia-book.json — the seed book the
 * Flutter reference line audited and carried, ported entire. The
 * same entry record kind also rides a market pack's optional
 * `encyclopediaEntries` field, so an era pack can carry entries
 * of its own when the Data lane's writing program lands them; a
 * pack's entries stand over the book's by term. The full entry
 * set for the century is the Data lane's collecting program
 * (Decision 252, register row R28): this module is machinery,
 * and it invents no entry, no description, and no source.
 *
 * The record states what the research settled and nothing more.
 * An entry whose source list does not yet stand in the record
 * says so on its face (sourcesStandingEmpty), in the honest-gap
 * discipline of Decision 250: the list is never invented to
 * fill the field, and the loader refuses any other pairing.
 */

export type EncyclopediaStanding = "fullArticle" | "summaryComplete";

export type EncyclopediaForesightMode = "timed" | "allAtOnce";

export type EncyclopediaForm = "book" | "wiki";

/** One run of an entry's article text: plain text, or the name of an encyclopedia term the run links to (the cross-links of Decisions 64(b) and 244, carried as data). */
export interface EncyclopediaTextSpan {
  text?: string;
  term?: string;
}

/** The inset illustration of the article form: a heading and a short scene that teaches by example. */
export interface EncyclopediaIllustration {
  heading: string;
  spans: EncyclopediaTextSpan[];
}

/**
 * One dated growth section of an entry (Decision 249): the
 * section an entry gains as its subject develops, keyed to the
 * morning it appears (an ISO date here; the pack carries the
 * date as a calendar object, and the parser converts it).
 * Nothing already written is contradicted by a growth section,
 * only added to. A section flagged advantage-bearing rides the
 * player's standing of Decision 247, like an entry so flagged.
 */
export interface EncyclopediaGrowthSection {
  date: string; // ISO YYYY-MM-DD
  heading: string;
  paragraphs: EncyclopediaTextSpan[][];
  advantageBearing: boolean;
}

/** One encyclopedia entry, as the pack carries it. */
export interface EncyclopediaEntryRecord {
  /** The term the entry stands under: the book's one alphabet is keyed by it, and the dotted links name it. */
  term: string;
  /** The entry's summary: the text of the hover and focus card, and the whole of the entry where the standing is summary-complete. */
  summary: string;
  /** The entry's ruled standing (Decision 243): a full article, or summary-complete — complete at summary length, the summary its finished form. No third standing stands in the book the player opens. */
  standing: EncyclopediaStanding;
  /** The full article's text, in paragraphs of runs. Present where the standing is fullArticle; null where the standing is summaryComplete. */
  articleParagraphs: EncyclopediaTextSpan[][] | null;
  /** The inset illustration, where the article carries one. */
  illustration: EncyclopediaIllustration | null;
  /** The entries the article names at its foot, by term. */
  seeAlso: string[];
  /** The entry's source list, in the standing format of Decisions 55, 56, and 63 (Decision 250). */
  sources: string[];
  /**
   * Whether the entry's source list stands empty in the record:
   * the honest-gap marker of Decision 250's standard carried as
   * data. True stands only with an empty list; the parser
   * refuses any other pairing, so a list is never silently
   * absent and never invented.
   */
  sourcesStandingEmpty: boolean;
  /** The era the entry's population was settled in, 1 to 9: the browse-by-era key of Decision 245. Availability is NOT keyed by it (Decision 247). */
  era: number;
  /** The subject the entry stands under on the contents surface: the browse-by-subject key of Decision 245. */
  subject: string;
  /** Whether the entry carries knowledge that would give a player an unfair advantage read early (Decision 247): the one gated kind in the book, and gated only by the player's own standing. */
  advantageBearing: boolean;
  /** The entry's dated growth sections (Decision 249), in ascending date order — the parser keeps them so. */
  growthSections: EncyclopediaGrowthSection[];
}

/** The encyclopedia content pack (Decision 242): the book as its own pack, era-keyed within it, one book for both data sets. */
export interface EncyclopediaBookPack {
  packID: string;
  packVersion: number;
  entries: EncyclopediaEntryRecord[];
}

/** The first morning of each era, by era number: the morning an advantage-bearing entry of that era appears under the Timed standing, and the browse key's own dates. */
export const ENCYCLOPEDIA_ERA_OPENINGS: Record<number, string> = {
  1: "1926-01-01",
  2: "1937-01-01",
  3: "1950-01-01",
  4: "1963-01-01",
  5: "1975-01-01",
  6: "1988-01-01",
  7: "2000-01-01",
  8: "2009-01-01",
  9: "2020-01-01",
};

/** The era's span, as the contents surface states it. */
export const ENCYCLOPEDIA_ERA_SPANS: Record<number, string> = {
  1: "1926 to 1936",
  2: "1937 to 1949",
  3: "1950 to 1962",
  4: "1963 to 1974",
  5: "1975 to 1987",
  6: "1988 to 1999",
  7: "2000 to 2008",
  8: "2009 to 2019",
  9: "2020 to 2026",
};

const MONTH_NAMES = [
  "January",
  "February",
  "March",
  "April",
  "May",
  "June",
  "July",
  "August",
  "September",
  "October",
  "November",
  "December",
];

/** "October 12, 2005" for an ISO date: the full date the wiki masthead and the history face carry. */
export function formatFullDate(isoDate: string): string {
  const [year, month, day] = isoDate.split("-").map(Number);
  return `${MONTH_NAMES[(month ?? 1) - 1]} ${day}, ${year}`;
}

// ---------------------------------------------------------------------------
// Parsing and structural validation (the data package's loader
// discipline, on the Flutter reference's encyclopedia loader):
// a population that does not cohere is a load fault, stated
// plainly — never a book quietly stood on broken records.
// ---------------------------------------------------------------------------

function fail(message: string): never {
  throw new Error(`Encyclopedia book: ${message}`);
}

function asRecord(value: unknown, what: string): Record<string, unknown> {
  if (typeof value !== "object" || value === null || Array.isArray(value)) {
    fail(`${what} is not an object.`);
  }
  return value as Record<string, unknown>;
}

function asString(value: unknown, what: string): string {
  if (typeof value !== "string" || value.length === 0) {
    fail(`${what} is missing or not text.`);
  }
  return value as string;
}

function asStringList(value: unknown, what: string): string[] {
  if (value === undefined || value === null) return [];
  if (!Array.isArray(value)) fail(`${what} is not a list.`);
  return value.map((item, idx) => {
    if (typeof item !== "string") fail(`${what} entry ${idx + 1} is not text.`);
    return item;
  });
}

function asBoolean(value: unknown, what: string): boolean {
  if (value === undefined || value === null) return false;
  if (typeof value !== "boolean") fail(`${what} must be true or false.`);
  return value;
}

/** The pack carries a growth date as a calendar object ({year, month, day}); an ISO string is also accepted. Returns the ISO form. */
function asIsoDate(value: unknown, what: string): string {
  if (typeof value === "string") {
    if (!/^\d{4}-\d{2}-\d{2}$/.test(value)) {
      fail(`${what} is not a calendar date.`);
    }
    const parsed = new Date(`${value}T00:00:00Z`);
    if (Number.isNaN(parsed.getTime()) || parsed.toISOString().slice(0, 10) !== value) {
      fail(`${what} is not a calendar date.`);
    }
    return value;
  }
  const map = asRecord(value, what);
  const year = map.year;
  const month = map.month;
  const day = map.day;
  if (
    typeof year !== "number" ||
    typeof month !== "number" ||
    typeof day !== "number" ||
    month < 1 ||
    month > 12 ||
    day < 1 ||
    day > 31
  ) {
    fail(`${what} is not a calendar date.`);
  }
  const iso = `${String(year).padStart(4, "0")}-${String(month).padStart(2, "0")}-${String(day).padStart(2, "0")}`;
  const parsed = new Date(`${iso}T00:00:00Z`);
  if (Number.isNaN(parsed.getTime()) || parsed.toISOString().slice(0, 10) !== iso) {
    fail(`${what} is not a calendar date.`);
  }
  return iso;
}

function parseSpans(value: unknown, what: string): EncyclopediaTextSpan[] {
  if (!Array.isArray(value)) fail(`${what} is not a list of runs.`);
  return value.map((raw, idx) => {
    const map = asRecord(raw, `${what} run ${idx + 1}`);
    if (typeof map.term === "string") return { term: map.term };
    return { text: asString(map.text, `${what} run ${idx + 1}`) };
  });
}

function parseParagraphs(value: unknown, what: string): EncyclopediaTextSpan[][] {
  if (!Array.isArray(value)) fail(`${what} is not a list of paragraphs.`);
  return value.map((paragraph, idx) => parseSpans(paragraph, `${what} paragraph ${idx + 1}`));
}

function parseGrowthSection(raw: unknown, term: string, idx: number): EncyclopediaGrowthSection {
  const what = `the growth section ${idx + 1} of "${term}"`;
  const map = asRecord(raw, what);
  return {
    date: asIsoDate(map.date, `${what}'s date`),
    heading: asString(map.heading, `${what}'s heading`),
    paragraphs: parseParagraphs(map.paragraphs, what),
    advantageBearing: asBoolean(map.advantageBearing, `${what}'s advantage-bearing flag`),
  };
}

function parseEntry(raw: unknown, idx: number): EncyclopediaEntryRecord {
  const map = asRecord(raw, `entry ${idx + 1}`);
  const term = asString(map.term, `entry ${idx + 1}'s term`);
  const standing = map.standing;
  if (standing !== "fullArticle" && standing !== "summaryComplete") {
    fail(`"${term}" carries an unknown standing.`);
  }
  const articleParagraphs =
    map.articleParagraphs === undefined || map.articleParagraphs === null
      ? null
      : parseParagraphs(map.articleParagraphs, `"${term}"'s article`);
  // Decision 243: the standing and the text carried must agree —
  // a full article carries its article, and a summary-complete
  // entry carries none, its summary being its finished form.
  if (standing === "fullArticle" && articleParagraphs === null) {
    fail(`"${term}" stands as a full article but carries no article.`);
  }
  if (standing === "summaryComplete" && articleParagraphs !== null) {
    fail(`"${term}" stands summary-complete but carries an article.`);
  }
  const sources = asStringList(map.sources, `"${term}"'s sources`);
  const sourcesStandingEmpty = asBoolean(
    map.sourcesStandingEmpty,
    `"${term}"'s sources-standing-empty marker`
  );
  // Decision 250: a source list stands empty only under its
  // marker, and the marker stands only over an empty list.
  if (sources.length === 0 && !sourcesStandingEmpty) {
    fail(`"${term}" carries an empty source list with no standing-empty marker.`);
  }
  if (sources.length > 0 && sourcesStandingEmpty) {
    fail(`"${term}" carries sources and the standing-empty marker together.`);
  }
  const era = map.era;
  if (typeof era !== "number" || !Number.isInteger(era) || era < 1 || era > 9) {
    fail(`"${term}" carries an era outside 1 to 9.`);
  }
  const growthSections = (
    map.growthSections === undefined || map.growthSections === null
      ? []
      : (map.growthSections as unknown[])
  ).map((section, sIdx) => parseGrowthSection(section, term, sIdx));
  // Decision 249: growth arrives in the order the century
  // produced it — strictly ascending by date, none empty.
  for (let i = 0; i < growthSections.length; i++) {
    const section = growthSections[i]!;
    if (section.paragraphs.length === 0) {
      fail(`"${term}" carries an empty growth section.`);
    }
    if (i > 0 && section.date <= growthSections[i - 1]!.date) {
      fail(`"${term}" carries growth sections out of date order.`);
    }
  }
  const illustration =
    map.illustration === undefined || map.illustration === null
      ? null
      : (() => {
          const ill = asRecord(map.illustration, `"${term}"'s illustration`);
          return {
            heading: asString(ill.heading, `"${term}"'s illustration heading`),
            spans: parseSpans(ill.spans, `"${term}"'s illustration`),
          };
        })();
  return {
    term,
    summary: asString(map.summary, `"${term}"'s summary`),
    standing,
    articleParagraphs,
    illustration,
    seeAlso: asStringList(map.seeAlso, `"${term}"'s see also`),
    sources,
    sourcesStandingEmpty,
    era,
    subject: asString(map.subject, `"${term}"'s subject`),
    advantageBearing: asBoolean(map.advantageBearing, `"${term}"'s advantage-bearing flag`),
    growthSections,
  };
}

/**
 * The population checks that run over a whole set (the loader's
 * structural validation): terms unique; every See Also name and
 * every linked span resolves inside the set being validated.
 */
export function validateEncyclopediaPopulation(entries: EncyclopediaEntryRecord[]): void {
  const terms = new Set<string>();
  for (const entry of entries) {
    if (terms.has(entry.term)) {
      fail(`the term "${entry.term}" stands twice in the book.`);
    }
    terms.add(entry.term);
  }
  const checkSpans = (spans: EncyclopediaTextSpan[], owner: string) => {
    for (const span of spans) {
      if (span.term !== undefined && !terms.has(span.term)) {
        fail(`"${owner}" links to "${span.term}", which the book does not carry.`);
      }
    }
  };
  for (const entry of entries) {
    for (const name of entry.seeAlso) {
      if (!terms.has(name)) {
        fail(`"${entry.term}" names "${name}" in its See Also, which the book does not carry.`);
      }
    }
    for (const paragraph of entry.articleParagraphs ?? []) {
      checkSpans(paragraph, entry.term);
    }
    if (entry.illustration) checkSpans(entry.illustration.spans, entry.term);
    for (const section of entry.growthSections) {
      for (const paragraph of section.paragraphs) {
        checkSpans(paragraph, entry.term);
      }
    }
  }
}

/** Parses one population of entry records (a book pack's entries, or a market pack's own), structurally and as a set. */
export function parseEncyclopediaEntries(raw: unknown): EncyclopediaEntryRecord[] {
  if (!Array.isArray(raw)) fail("the entries are not a list.");
  const entries = raw.map((entry, idx) => parseEntry(entry, idx));
  validateEncyclopediaPopulation(entries);
  return entries;
}

/** Loads the book pack whole, in its own shape (Decision 242). A pack that does not cohere is refused, never partially stood. */
export function parseEncyclopediaBook(raw: unknown): EncyclopediaBookPack {
  const map = asRecord(raw, "the book pack");
  const packID = asString(map.packID, "the book pack's packID");
  const packVersion = map.packVersion;
  if (typeof packVersion !== "number" || !Number.isInteger(packVersion)) {
    fail("the book pack's packVersion is not a whole number.");
  }
  const entries =
    map.entries === undefined || map.entries === null
      ? []
      : parseEncyclopediaEntries(map.entries);
  return { packID, packVersion, entries };
}

/**
 * Stands a market pack's own entries over the book's, by term
 * (Decision 242's second carrier): a pack entry replaces the
 * book entry of its term entire, and a term the book does not
 * carry joins it. The merged book is validated as one set.
 */
export function mergeEncyclopediaBook(
  bookEntries: EncyclopediaEntryRecord[],
  packEntries: EncyclopediaEntryRecord[]
): EncyclopediaEntryRecord[] {
  if (packEntries.length === 0) return [...bookEntries];
  const byTerm = new Map<string, EncyclopediaEntryRecord>();
  for (const entry of bookEntries) byTerm.set(entry.term, entry);
  for (const entry of packEntries) byTerm.set(entry.term, entry);
  const merged = [...byTerm.values()];
  validateEncyclopediaPopulation(merged);
  return merged;
}

// ---------------------------------------------------------------------------
// The standing law: availability, growth, and form.
// ---------------------------------------------------------------------------

/**
 * The form the encyclopedia takes on a morning, under Decisions
 * 64 and 244: the era reference book through 2001, the GameWiki
 * after — the form turns on the in-game date, mid-era as it
 * falls, keyed to January 1, 2002, the first morning after 2001.
 * This function is the one place the choice is made.
 */
export function encyclopediaFormForDate(isoDate: string): EncyclopediaForm {
  return isoDate >= "2002-01-01" ? "wiki" : "book";
}

/**
 * Whether an entry stands open on a morning (Decision 247): no
 * knowledge in the book is gated by era, and the one exception —
 * an advantage-bearing entry — stands under the player's own
 * standing: open from the start under All at Once, appearing at
 * its era under Timed.
 */
export function encyclopediaEntryStandsOpen(
  entry: EncyclopediaEntryRecord,
  isoDate: string,
  mode: EncyclopediaForesightMode
): boolean {
  if (!entry.advantageBearing) return true;
  if (mode === "allAtOnce") return true;
  const opening = ENCYCLOPEDIA_ERA_OPENINGS[entry.era] ?? ENCYCLOPEDIA_ERA_OPENINGS[1]!;
  return isoDate >= opening;
}

/**
 * Whether one growth section stands on a morning (Decisions
 * 247 and 249): a section appears as its date passes, in both
 * forms; a section flagged advantage-bearing stands open from
 * the start under All at Once, as an advantage-bearing entry
 * does — under Timed it waits for its date like any section.
 */
export function encyclopediaGrowthSectionStands(
  section: EncyclopediaGrowthSection,
  isoDate: string,
  mode: EncyclopediaForesightMode
): boolean {
  if (isoDate >= section.date) return true;
  return section.advantageBearing && mode === "allAtOnce";
}

/** The growth sections of an entry standing on a morning, in date order. */
export function visibleGrowthSections(
  entry: EncyclopediaEntryRecord,
  isoDate: string,
  mode: EncyclopediaForesightMode
): EncyclopediaGrowthSection[] {
  return entry.growthSections.filter((section) =>
    encyclopediaGrowthSectionStands(section, isoDate, mode)
  );
}

/** The book's one alphabet: the entries standing open on a morning, sorted by term. */
export function openEncyclopediaEntries(
  entries: EncyclopediaEntryRecord[],
  isoDate: string,
  mode: EncyclopediaForesightMode
): EncyclopediaEntryRecord[] {
  return entries
    .filter((entry) => encyclopediaEntryStandsOpen(entry, isoDate, mode))
    .sort((a, b) => a.term.localeCompare(b.term));
}

/**
 * The plain text of an entry as it stands on a morning, for
 * search: its term, subject, summary, article, illustration,
 * and the headings and text of the growth sections STANDING on
 * that morning under the foresight standing — the search reads
 * no section the reader cannot yet open (bug sweep, Dec 28,
 * 2026: the search formerly folded every section in, so a word
 * standing only in a 1950 section found its entry in 1930, a
 * foresight leak of the kind Decision 247 exists to prevent).
 */
export function encyclopediaEntryPlainText(
  entry: EncyclopediaEntryRecord,
  isoDate: string,
  mode: EncyclopediaForesightMode
): string {
  const spanText = (spans: EncyclopediaTextSpan[]) =>
    spans.map((span) => span.text ?? span.term ?? "").join("");
  const parts: string[] = [entry.term, entry.subject, entry.summary];
  for (const paragraph of entry.articleParagraphs ?? []) parts.push(spanText(paragraph));
  if (entry.illustration) parts.push(spanText(entry.illustration.spans));
  for (const section of visibleGrowthSections(entry, isoDate, mode)) {
    parts.push(section.heading);
    for (const paragraph of section.paragraphs) parts.push(spanText(paragraph));
  }
  return parts.join(" ");
}

/**
 * Search over the book (Decision 245, as amended: search stands
 * on the contents surface in every era). The search reads the
 * entries standing open on the morning — an entry standing back
 * under the Timed standing is absent from the search as it is
 * absent from the contents, its door waiting for its era or the
 * player's All at Once choice.
 */
export function searchEncyclopediaEntries(
  entries: EncyclopediaEntryRecord[],
  query: string,
  isoDate: string,
  mode: EncyclopediaForesightMode
): EncyclopediaEntryRecord[] {
  const open = openEncyclopediaEntries(entries, isoDate, mode);
  const normalized = query.trim().toLowerCase();
  if (!normalized) return open;
  return open.filter((entry) =>
    encyclopediaEntryPlainText(entry, isoDate, mode)
      .toLowerCase()
      .includes(normalized)
  );
}

/** The subjects standing in the book, in the order the book first carries them. */
export function encyclopediaSubjects(entries: EncyclopediaEntryRecord[]): string[] {
  const seen: string[] = [];
  for (const entry of entries) {
    if (!seen.includes(entry.subject)) seen.push(entry.subject);
  }
  return seen;
}

// ---------------------------------------------------------------------------
// The player's foresight standing (Decision 247): a preference,
// persisted beside the save in the manner of the Flutter line's
// AppPreferences — Timed until the player chooses All at Once.
// ---------------------------------------------------------------------------

const FORESIGHT_STORAGE_KEY = "stocks_dynasty_encyclopedia_foresight_v1";

export function loadEncyclopediaForesightMode(): EncyclopediaForesightMode {
  try {
    const raw = localStorage.getItem(FORESIGHT_STORAGE_KEY);
    return raw === "allAtOnce" ? "allAtOnce" : "timed";
  } catch {
    return "timed";
  }
}

export function saveEncyclopediaForesightMode(mode: EncyclopediaForesightMode): void {
  try {
    localStorage.setItem(FORESIGHT_STORAGE_KEY, mode);
  } catch {
    // Ignore storage errors in restricted contexts; the choice
    // stands for the visit, as the standing save functions do.
  }
}

// ---------------------------------------------------------------------------
// The standing book: the one book every encyclopedia surface
// reads, stood by the app layer when the pack lands — the form
// the Flutter reference line keeps, so the contents surface, the
// article pages, and the dotted links all read the same book,
// the same choice, and the same morning. The founding never
// waits on the book: a pack that cannot be read leaves the book
// empty — never invented entries in its place — and the load
// failure stands on the record for the surface to state.
// ---------------------------------------------------------------------------

let standingBook: EncyclopediaEntryRecord[] = [];
let standingBookLoadFailed = false;
let standingMode: EncyclopediaForesightMode = "timed";
let standingDate = "1926-01-02";

export function standEncyclopediaBook(
  entries: EncyclopediaEntryRecord[],
  loadFailed = false
): void {
  standingBook = entries;
  standingBookLoadFailed = loadFailed;
}

export function standingEncyclopediaBook(): EncyclopediaEntryRecord[] {
  return standingBook;
}

export function encyclopediaBookLoadFailed(): boolean {
  return standingBookLoadFailed;
}

/** The entry for a term, or null where the term takes no link. */
export function standingEncyclopediaEntryFor(term: string): EncyclopediaEntryRecord | null {
  return standingBook.find((entry) => entry.term === term) ?? null;
}

export function standingEncyclopediaForesightMode(): EncyclopediaForesightMode {
  return standingMode;
}

export function setStandingEncyclopediaForesightMode(mode: EncyclopediaForesightMode): void {
  standingMode = mode;
  saveEncyclopediaForesightMode(mode);
}

export function standingEncyclopediaDate(): string {
  return standingDate;
}

export function setStandingEncyclopediaDate(isoDate: string): void {
  standingDate = isoDate;
}

/**
 * Whether a term's link stands as a door on the standing
 * morning: the entry stands in the book and stands open. A term
 * the book does not carry takes no link, and a link whose entry
 * stands back under the Timed standing renders as plain text —
 * the word stands, the door waits.
 */
export function standingEncyclopediaLinkOpens(term: string): boolean {
  const entry = standingEncyclopediaEntryFor(term);
  if (!entry) return false;
  return encyclopediaEntryStandsOpen(entry, standingDate, standingMode);
}
