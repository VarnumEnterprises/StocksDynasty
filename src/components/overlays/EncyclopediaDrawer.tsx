import React, { useEffect, useMemo, useState } from "react";
import {
  ENCYCLOPEDIA_ERA_SPANS,
  encyclopediaBookLoadFailed,
  encyclopediaEntryStandsOpen,
  encyclopediaFormForDate,
  encyclopediaGrowthSectionStands,
  encyclopediaSubjects,
  formatFullDate,
  openEncyclopediaEntries,
  searchEncyclopediaEntries,
  standingEncyclopediaBook,
  standingEncyclopediaDate,
  visibleGrowthSections,
  type EncyclopediaEntryRecord,
  type EncyclopediaForesightMode,
  type EncyclopediaTextSpan,
} from "../../engine/encyclopedia";
import { ConceptLink } from "./ConceptLink";
import { SideDrawerShell } from "./SideDrawerShell";

interface EncyclopediaDrawerProps {
  selectedTerm: string | null;
  foresightMode: EncyclopediaForesightMode;
  onChangeForesightMode: (mode: EncyclopediaForesightMode) => void;
  hasOpenFolio: boolean;
  onSelectTerm: (term: string | null) => void;
  onClose: () => void;
}

const STANDING_WORDS: Record<EncyclopediaEntryRecord["standing"], string> = {
  fullArticle: "Full Article",
  summaryComplete: "Summary Complete",
};

/** The plain statement an article page carries where its entry's source list stands empty in the record (Decision 250, in the reference build's words). */
const SOURCES_STANDING_EMPTY_LINE =
  "The source list for this entry stands empty in the book's record. It is stated as it stands, and no source is named that the record does not carry.";

/** The standing fact the foresight choice carries, in the reference Settings page's words (Decision 247). */
const FORESIGHT_NOTE =
  "No knowledge in the encyclopedia is gated by era: every entry stands open in every era. The one exception is an entry carrying knowledge that would give a player an unfair advantage read early. Timed is the standard the game ships with: those entries appear at their era. Under All at Once, they stand open from the start.";

/**
 * The encyclopedia surface (Step 11 — Encyclopedia and
 * Descriptions; Decisions 242–252): the contents surface with
 * search in every era and browse by subject and by era
 * (Decision 245), the article in the book form through 2001
 * and in the GameWiki form after (Decisions 64 and 244 — the
 * wiki's own furniture: sidebar, contents box, cross-links, and
 * the history face), every entry carrying its source list on
 * its face (Decision 250), growth sections appearing as their
 * dates pass (Decision 249), and the player's Timed / All at
 * Once standing over the one gated kind (Decision 247), seated
 * on this surface until the Settings surface of the next step
 * stands to carry it. The design is an homage to the wiki form
 * in look and feel only: no Wikipedia or Wikimedia name or
 * mark stands anywhere in it.
 */
export const EncyclopediaDrawer: React.FC<EncyclopediaDrawerProps> = ({
  selectedTerm,
  foresightMode,
  onChangeForesightMode,
  hasOpenFolio,
  onSelectTerm,
  onClose,
}) => {
  const [viewTerm, setViewTerm] = useState<string | null>(selectedTerm);
  const [searchQuery, setSearchQuery] = useState("");
  const [subjectFilter, setSubjectFilter] = useState<string | null>(null);
  const [eraFilter, setEraFilter] = useState<number | null>(null);
  const [wikiTab, setWikiTab] = useState<"article" | "history">("article");

  const date = standingEncyclopediaDate();
  const form = encyclopediaFormForDate(date);
  const wiki = form === "wiki";
  const book = standingEncyclopediaBook();
  const loadFailed = encyclopediaBookLoadFailed();

  useEffect(() => {
    setViewTerm(selectedTerm);
    setWikiTab("article");
  }, [selectedTerm]);

  const openEntries = useMemo(
    () => openEncyclopediaEntries(book, date, foresightMode),
    [book, date, foresightMode]
  );
  const subjects = useMemo(
    () => encyclopediaSubjects(openEntries),
    [openEntries ]
  );
  const erasStanding = useMemo(
    () => [...new Set(openEntries.map((entry) => entry.era))].sort((a, b) => a - b),
    [openEntries]
  );
  const filteredEntries = useMemo(() => {
    const searched = searchEncyclopediaEntries(book, searchQuery, date, foresightMode);
    return searched.filter(
      (entry) =>
        (subjectFilter === null || entry.subject === subjectFilter) &&
        (eraFilter === null || entry.era === eraFilter)
    );
  }, [book, searchQuery, date, foresightMode, subjectFilter, eraFilter]);

  const activeEntry = useMemo(() => {
    if (!viewTerm) return null;
    const entry = book.find((candidate) => candidate.term === viewTerm) ?? null;
    if (!entry) return null;
    return encyclopediaEntryStandsOpen(entry, date, foresightMode) ? entry : null;
  }, [book, viewTerm, date, foresightMode]);

  const standingBackCount = useMemo(
    () =>
      book.filter(
        (entry) => !encyclopediaEntryStandsOpen(entry, date, foresightMode)
      ).length,
    [book, date, foresightMode]
  );

  const openArticle = (term: string) => {
    setViewTerm(term);
    setWikiTab("article");
    onSelectTerm(term);
  };

  const backToContents = () => {
    setViewTerm(null);
    onSelectTerm(null);
  };

  const renderSpans = (spans: EncyclopediaTextSpan[], keyPrefix: string) => (
    <>
      {spans.map((span, idx) =>
        span.term !== undefined ? (
          <ConceptLink
            key={`${keyPrefix}-${idx}`}
            term={span.term}
            onOpenConcept={openArticle}
          />
        ) : (
          <React.Fragment key={`${keyPrefix}-${idx}`}>{span.text}</React.Fragment>
        )
      )}
    </>
  );

  const sourcesBlock = (entry: EncyclopediaEntryRecord) => (
    <div className="sources-block">
      <span className="wiki-see-also-label">Sources:</span>
      {entry.sources.length > 0 ? (
        <ul className="sources-list">
          {entry.sources.map((source) => (
            <li key={source}>{source}</li>
          ))}
        </ul>
      ) : (
        <p className="sources-standing-empty">{SOURCES_STANDING_EMPTY_LINE}</p>
      )}
    </div>
  );

  const seeAlsoBlock = (entry: EncyclopediaEntryRecord) =>
    entry.seeAlso.length > 0 ? (
      <div className="wiki-see-also">
        <span className="wiki-see-also-label">See Also:</span>
        <div className="pill-group">
          {entry.seeAlso.map((term) => {
            const target = book.find((candidate) => candidate.term === term);
            if (
              !target ||
              !encyclopediaEntryStandsOpen(target, date, foresightMode)
            ) {
              return (
                <span key={term} className="pill-plain">
                  {term}
                </span>
              );
            }
            return (
              <button
                key={term}
                type="button"
                className="pill-btn"
                onClick={() => openArticle(term)}
              >
                {term}
              </button>
            );
          })}
        </div>
      </div>
    ) : null;

  const growthSections = (entry: EncyclopediaEntryRecord) =>
    visibleGrowthSections(entry, date, foresightMode).map((section) => (
      <section key={section.heading} className="growth-section">
        <h4 className="growth-section-heading">
          {section.heading} (Added {section.date.slice(0, 4)})
        </h4>
        {section.paragraphs.map((paragraph, idx) => (
          <p key={idx} className="wiki-article-body">
            {renderSpans(paragraph, `${entry.term}-growth-${section.heading}-${idx}`)}
          </p>
        ))}
      </section>
    ));

  const articleBody = (entry: EncyclopediaEntryRecord) => (
    <>
      <p className="wiki-article-lead">{entry.summary}</p>
      {entry.illustration && (
        <div className="illustration-inset">
          <div className="illustration-heading">{entry.illustration.heading}</div>
          <p className="wiki-article-body">
            {renderSpans(entry.illustration.spans, `${entry.term}-illustration`)}
          </p>
        </div>
      )}
      {(entry.articleParagraphs ?? []).map((paragraph, idx) => (
        <p key={idx} className="wiki-article-body">
          {renderSpans(paragraph, `${entry.term}-article-${idx}`)}
        </p>
      ))}
      {growthSections(entry)}
      {seeAlsoBlock(entry)}
      {sourcesBlock(entry)}
    </>
  );

  const articleContentsBox = (entry: EncyclopediaEntryRecord) => {
    const sections: string[] = ["Summary"];
    if (entry.illustration) sections.push(entry.illustration.heading);
    for (const section of visibleGrowthSections(entry, date, foresightMode)) {
      sections.push(`${section.heading} (Added ${section.date.slice(0, 4)})`);
    }
    sections.push("See Also", "Sources");
    return (
      <div className="wiki-contents-box">
        <div className="wiki-contents-box-title">Contents</div>
        <ol>
          {sections.map((section) => (
            <li key={section}>{section}</li>
          ))}
        </ol>
      </div>
    );
  };

  const historyFace = (entry: EncyclopediaEntryRecord) => (
    <div className="wiki-history">
      {entry.growthSections.length === 0 ? (
        <p className="wiki-article-body">
          This entry stands as it was written. No dated additions stand in
          its history.
        </p>
      ) : (
        <ul className="wiki-history-list">
          {entry.growthSections.map((section) => {
            const stands = encyclopediaGrowthSectionStands(
              section,
              date,
              foresightMode
            );
            return (
              <li key={section.heading}>
                <strong>{section.heading}</strong> — added{" "}
                {formatFullDate(section.date)}.{" "}
                {stands
                  ? "Standing on this morning."
                  : "Not yet standing on this morning."}
              </li>
            );
          })}
        </ul>
      )}
      <p className="wiki-article-body">
        The entry itself stands from Era {entry.era} (
        {ENCYCLOPEDIA_ERA_SPANS[entry.era]}), open in every era under
        Decision 247
        {entry.advantageBearing
          ? ", and carries advantage-bearing knowledge under the player's Timed / All at Once standing."
          : "."}
      </p>
    </div>
  );

  const standingLine = loadFailed ? (
    <div className="notice-box">
      The book could not be read just now, so no entries stand here. Nothing
      is being held back — the book itself did not load.
    </div>
  ) : standingBackCount > 0 ? (
    <p className="book-standing-line">
      {standingBackCount === 1
        ? "One entry carries advantage and stands back until its era under the Timed standing."
        : `${standingBackCount} entries carry advantage and stand back until their eras under the Timed standing.`}{" "}
      The choice between Timed and All at Once stands below.
    </p>
  ) : (
    <p className="book-standing-line">
      Every entry stands open in every era. The book holds nothing back.
    </p>
  );

  const foresightChoice = (
    <div className="foresight-choice">
      <div className="foresight-choice-label">Advantage-Bearing Entries</div>
      <div className="pill-group" role="group" aria-label="Encyclopedia foresight standing">
        <button
          type="button"
          className={`foresight-plaque ${foresightMode === "timed" ? "selected" : ""}`}
          aria-pressed={foresightMode === "timed"}
          onClick={() => onChangeForesightMode("timed")}
        >
          Timed
        </button>
        <button
          type="button"
          className={`foresight-plaque ${foresightMode === "allAtOnce" ? "selected" : ""}`}
          aria-pressed={foresightMode === "allAtOnce"}
          onClick={() => onChangeForesightMode("allAtOnce")}
        >
          All at Once
        </button>
      </div>
      <p className="foresight-note">{FORESIGHT_NOTE}</p>
    </div>
  );

  const searchBox = (
    <div className="wiki-search-box">
      <label htmlFor="wiki-search-input" className="sr-only">
        Search every entry, in every era
      </label>
      <input
        id="wiki-search-input"
        type="search"
        className="text-input"
        placeholder="Search every entry, in every era."
        value={searchQuery}
        onChange={(e) => setSearchQuery(e.target.value)}
      />
    </div>
  );

  const browseRows = (
    <>
      <div className="browse-row" role="group" aria-label="Browse by subject">
        <span className="browse-row-label">By Subject</span>
        <button
          type="button"
          className={`browse-chip ${subjectFilter === null ? "active" : ""}`}
          onClick={() => setSubjectFilter(null)}
        >
          All
        </button>
        {subjects.map((subject) => (
          <button
            key={subject}
            type="button"
            className={`browse-chip ${subjectFilter === subject ? "active" : ""}`}
            onClick={() => setSubjectFilter(subject)}
          >
            {subject}
          </button>
        ))}
      </div>
      <div className="browse-row" role="group" aria-label="Browse by era">
        <span className="browse-row-label">By Era</span>
        <button
          type="button"
          className={`browse-chip ${eraFilter === null ? "active" : ""}`}
          onClick={() => setEraFilter(null)}
        >
          All
        </button>
        {erasStanding.map((era) => (
          <button
            key={era}
            type="button"
            className={`browse-chip ${eraFilter === era ? "active" : ""}`}
            onClick={() => setEraFilter(era)}
          >
            Era {era} ({ENCYCLOPEDIA_ERA_SPANS[era]})
          </button>
        ))}
      </div>
    </>
  );

  const entryList = (
    <>
      <div className="wiki-index-heading">
        {searchQuery.trim() || subjectFilter || eraFilter
          ? `Matching Entries (${filteredEntries.length})`
          : `Contents A–Z (${filteredEntries.length})`}
      </div>
      {filteredEntries.length === 0 ? (
        <div className="notice-box">
          No entries matched. Clear the search box or the browse filters to
          see the whole book.
        </div>
      ) : (
        <ul className="wiki-entry-list">
          {filteredEntries.map((entry) => (
            <li key={entry.term}>
              <button
                type="button"
                className={`wiki-entry-btn ${activeEntry?.term === entry.term ? "selected" : ""}`}
                onClick={() => openArticle(entry.term)}
                aria-current={activeEntry?.term === entry.term ? "true" : undefined}
              >
                <strong>{entry.term}</strong>
                <span>
                  {entry.subject} · Era {entry.era} ·{" "}
                  {STANDING_WORDS[entry.standing]}
                </span>
              </button>
            </li>
          ))}
        </ul>
      )}
    </>
  );

  const contentsView = (
    <>
      {searchBox}
      {standingLine}
      {browseRows}
      {entryList}
      {foresightChoice}
      <p className="book-footer-line">
        Reading never advances the clock. Take all the time you need.
      </p>
    </>
  );

  const articleView = (entry: EncyclopediaEntryRecord) => (
    <article className="wiki-article-card" aria-live="polite">
      <div className="wiki-article-actions">
        <button type="button" className="pill-btn" onClick={backToContents}>
          Contents
        </button>
      </div>
      <div className="wiki-article-kicker">
        {entry.subject} · Era {entry.era} ({ENCYCLOPEDIA_ERA_SPANS[entry.era]})
        · {STANDING_WORDS[entry.standing]}
      </div>
      <h3 className="wiki-article-title">{entry.term}</h3>
      {wiki ? (
        <>
          <div className="wiki-mode-strip" role="tablist" aria-label="Article Faces">
            <button
              type="button"
              role="tab"
              aria-selected={wikiTab === "article"}
              className={`tab-btn ${wikiTab === "article" ? "active" : ""}`}
              onClick={() => setWikiTab("article")}
            >
              Article
            </button>
            <button
              type="button"
              role="tab"
              aria-selected={wikiTab === "history"}
              className={`tab-btn ${wikiTab === "history" ? "active" : ""}`}
              onClick={() => setWikiTab("history")}
            >
              History
            </button>
          </div>
          {wikiTab === "history" ? (
            historyFace(entry)
          ) : (
            <>
              {articleContentsBox(entry)}
              {articleBody(entry)}
            </>
          )}
        </>
      ) : (
        articleBody(entry)
      )}
    </article>
  );

  const wikiLayout = (
    <div className="wiki-layout">
      <nav className="wiki-sidebar" aria-label="The GameWiki">
        {searchBox}
        <div className="wiki-sidebar-heading">Contents</div>
        <ul className="wiki-sidebar-list">
          {subjects.map((subject) => (
            <li key={subject}>
              <button
                type="button"
                className={`wiki-sidebar-link ${subjectFilter === subject && !activeEntry ? "active" : ""}`}
                onClick={() => {
                  setSubjectFilter(subject);
                  backToContents();
                }}
              >
                {subject}
              </button>
            </li>
          ))}
        </ul>
        <div className="wiki-sidebar-heading">The Book</div>
        <ul className="wiki-sidebar-list">
          <li>
            <button
              type="button"
              className="wiki-sidebar-link"
              onClick={() => {
                setSubjectFilter(null);
                setEraFilter(null);
                setSearchQuery("");
                backToContents();
              }}
            >
              Contents A to Z
            </button>
          </li>
        </ul>
      </nav>
      <div className="wiki-main">
        {activeEntry ? (
          articleView(activeEntry)
        ) : (
          <>
            {standingLine}
            {browseRows}
            {entryList}
            {foresightChoice}
            <p className="book-footer-line">
              Reading never advances the clock. Take all the time you need.
            </p>
          </>
        )}
      </div>
    </div>
  );

  return (
    <SideDrawerShell
      title={wiki ? "The GameWiki" : "The Game Encyclopedia"}
      subtitle={
        wiki
          ? `The Morning of ${formatFullDate(date)} · Reading Never Advances The Clock`
          : "The Reference Book of the Firm · Reading Never Advances The Clock"
      }
      titleId="encyclopedia-drawer-title"
      accent="green"
      hasOpenFolio={hasOpenFolio}
      onClose={onClose}
    >
      {wiki ? wikiLayout : activeEntry ? articleView(activeEntry) : contentsView}
    </SideDrawerShell>
  );
};
