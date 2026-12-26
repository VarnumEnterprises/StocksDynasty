import React, { useEffect, useMemo, useState } from "react";
import {
  ENCYCLOPEDIA_BY_ID,
  getSortedEncyclopediaEntries,
  searchEncyclopediaEntries,
} from "../../data/encyclopediaEra1";
import { SideDrawerShell } from "./SideDrawerShell";

interface EncyclopediaDrawerProps {
  selectedConceptId: string | null;
  hasOpenFolio: boolean;
  onSelectConcept: (conceptId: string) => void;
  onClose: () => void;
}

export const EncyclopediaDrawer: React.FC<EncyclopediaDrawerProps> = ({
  selectedConceptId,
  hasOpenFolio,
  onSelectConcept,
  onClose,
}) => {
  const [viewMode, setViewMode] = useState<"contents" | "search">("contents");
  const [searchQuery, setSearchQuery] = useState("");

  const allEntries = useMemo(() => getSortedEncyclopediaEntries(), []);
  const filteredEntries = useMemo(
    () =>
      viewMode === "search"
        ? searchEncyclopediaEntries(searchQuery)
        : allEntries,
    [allEntries, searchQuery, viewMode]
  );

  const activeEntry = useMemo(() => {
    if (selectedConceptId && ENCYCLOPEDIA_BY_ID[selectedConceptId]) {
      return ENCYCLOPEDIA_BY_ID[selectedConceptId];
    }
    return filteredEntries[0] ?? allEntries[0] ?? null;
  }, [allEntries, filteredEntries, selectedConceptId]);

  useEffect(() => {
    if (selectedConceptId && ENCYCLOPEDIA_BY_ID[selectedConceptId]) {
      setViewMode("contents");
    }
  }, [selectedConceptId]);

  return (
    <SideDrawerShell
      title="Financial Encyclopedia"
      subtitle="Era 1 Reference Volume · Reading Never Advances The Clock"
      titleId="encyclopedia-drawer-title"
      accent="green"
      hasOpenFolio={hasOpenFolio}
      onClose={onClose}
    >
      <div className="wiki-mode-strip" role="tablist" aria-label="Encyclopedia Navigation">
        <button
          type="button"
          role="tab"
          aria-selected={viewMode === "contents"}
          className={`tab-btn ${viewMode === "contents" ? "active" : ""}`}
          onClick={() => setViewMode("contents")}
        >
          Contents A–Z ({allEntries.length})
        </button>
        <button
          type="button"
          role="tab"
          aria-selected={viewMode === "search"}
          className={`tab-btn ${viewMode === "search" ? "active" : ""}`}
          onClick={() => setViewMode("search")}
        >
          Search
        </button>
      </div>

      {viewMode === "search" && (
        <div className="wiki-search-box">
          <label htmlFor="wiki-search-input" className="sr-only">
            Search Era 1 Encyclopedia terms
          </label>
          <input
            id="wiki-search-input"
            type="search"
            className="text-input"
            placeholder="Search terms such as Dividend, Syndicate, Eighths..."
            value={searchQuery}
            onChange={(e) => setSearchQuery(e.target.value)}
            autoFocus
          />
        </div>
      )}

      {activeEntry && (
        <article className="wiki-article-card" aria-live="polite">
          <div className="wiki-article-kicker">
            {activeEntry.category} · Era {activeEntry.introducedEra}
          </div>
          <h3 className="wiki-article-title">{activeEntry.term}</h3>
          <p className="wiki-article-lead">{activeEntry.summary}</p>
          {activeEntry.body.map((paragraph, idx) => (
            <p key={idx} className="wiki-article-body">
              {paragraph}
            </p>
          ))}
          {activeEntry.seeAlso.length > 0 && (
            <div className="wiki-see-also">
              <span className="wiki-see-also-label">See Also:</span>
              <div className="pill-group">
                {activeEntry.seeAlso.map((id) => {
                  const target = ENCYCLOPEDIA_BY_ID[id];
                  if (!target) return null;
                  return (
                    <button
                      key={id}
                      type="button"
                      className="pill-btn"
                      onClick={() => onSelectConcept(id)}
                    >
                      {target.term}
                    </button>
                  );
                })}
              </div>
            </div>
          )}
        </article>
      )}

      <div className="wiki-index-heading">
        {viewMode === "search"
          ? `Matching Entries (${filteredEntries.length})`
          : "Alphabetical Index"}
      </div>

      {filteredEntries.length === 0 ? (
        <div className="notice-box">
          No Era 1 entries matched “{searchQuery}”. Clear the search box or switch
          back to Contents A–Z.
        </div>
      ) : (
        <ul className="wiki-entry-list">
          {filteredEntries.map((entry) => {
            const selected = activeEntry?.id === entry.id;
            return (
              <li key={entry.id}>
                <button
                  type="button"
                  className={`wiki-entry-btn ${selected ? "selected" : ""}`}
                  onClick={() => onSelectConcept(entry.id)}
                  aria-current={selected ? "true" : undefined}
                >
                  <strong>{entry.term}</strong>
                  <span>{entry.category}</span>
                </button>
              </li>
            );
          })}
        </ul>
      )}
    </SideDrawerShell>
  );
};
