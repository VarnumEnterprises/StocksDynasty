import React from "react";
import {
  encyclopediaFormForDate,
  standingEncyclopediaDate,
  standingEncyclopediaEntryFor,
  standingEncyclopediaLinkOpens,
} from "../../engine/encyclopedia";

interface ConceptLinkProps {
  /** The encyclopedia term the word names, as the book carries it (Step 11 — the book is keyed by term, Decisions 242 and 246). */
  term: string;
  onOpenConcept: (term: string) => void;
  children?: React.ReactNode;
}

/**
 * A dotted encyclopedia link (Decisions 64(b) and 246, at their
 * widest): wherever a covered concept word or data-point label
 * appears, it renders as a link to its entry. A term the book
 * does not carry takes no link, and a link whose entry stands
 * back under the Timed standing (Decision 247) renders as plain
 * text — the word stands, the door waits for its era or the
 * player's All at Once choice. After the wiki turn (Decision
 * 244) the link stands in the wiki's dress: navy, solidly
 * underlined; the book years keep the dotted dress.
 *
 * The hover text names the door and nothing more (Decision
 * 251's audit, Dec 28, 2026): it once carried the entry's own
 * summary, which repeated the second layer's text inside the
 * first — the two-layer rule (Decision 107) allows no text
 * duplicated between the layers, so the summary stands in the
 * book alone and the hover invites the reading.
 */
export const ConceptLink: React.FC<ConceptLinkProps> = ({
  term,
  onOpenConcept,
  children,
}) => {
  const entry = standingEncyclopediaEntryFor(term);
  const label = children ?? entry?.term ?? term;

  if (!entry || !standingEncyclopediaLinkOpens(term)) {
    return <>{label}</>;
  }

  const wiki = encyclopediaFormForDate(standingEncyclopediaDate()) === "wiki";

  return (
    <button
      type="button"
      className={`concept-link ${wiki ? "concept-link-wiki" : ""}`}
      onClick={(e) => {
        e.stopPropagation();
        onOpenConcept(term);
      }}
      title={`Look up ${entry.term} in the Encyclopedia`}
      aria-label={`Look up ${entry.term} in the Encyclopedia`}
    >
      {label}
    </button>
  );
};
