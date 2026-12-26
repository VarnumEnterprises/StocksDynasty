import React from "react";
import { ENCYCLOPEDIA_BY_ID } from "../../data/encyclopediaEra1";

interface ConceptLinkProps {
  conceptId: string;
  onOpenConcept: (conceptId: string) => void;
  children?: React.ReactNode;
}

export const ConceptLink: React.FC<ConceptLinkProps> = ({
  conceptId,
  onOpenConcept,
  children,
}) => {
  const entry = ENCYCLOPEDIA_BY_ID[conceptId];
  const label = children ?? entry?.term ?? conceptId;

  return (
    <button
      type="button"
      className="concept-link"
      onClick={(e) => {
        e.stopPropagation();
        onOpenConcept(conceptId);
      }}
      title={
        entry
          ? `${entry.term}: ${entry.summary} (Opens Encyclopedia)`
          : "Open Encyclopedia definition"
      }
      aria-label={`Look up ${entry?.term ?? conceptId} in the Encyclopedia`}
    >
      {label}
    </button>
  );
};
