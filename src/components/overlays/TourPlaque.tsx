import { useState } from "react";
import {
  acceptTourOffer,
  acceptTourResume,
  assistantProfileFor,
  declineTourOffer,
  declineTourResume,
  endTour,
  finishTour,
  tourLineFor,
  tourOfferLine,
  tourResumeOfferLine,
} from "../../engine/characters";
import { getHoldingsMarketValueCents } from "../../engine/marketEngine";
import { formatDateLong } from "../../engine/formatting";
import type { GameState, LoadedEraData } from "../../engine/types";

/**
 * The assistant's tutorial plaque (Step 13 — Character Life;
 * Decisions 12, 97): the first-trade walkthrough's standing
 * surface. The offer stands in the office until it is answered;
 * the resume offer stands once per return visit (the App seats
 * the visit marker; the engine settles the tour on a decline);
 * the walking plaque speaks the current step's line on the page
 * the step lives on, announced through a live region, with End
 * the Tour standing at every step. The assistant prepares and
 * explains — every act the walk names is the player's own hand
 * on the real control (Decision 97).
 */
export function TourPlaque(props: {
  data: LoadedEraData;
  state: GameState;
  placement: "office" | "floor" | "portfolio";
  /** True on the first render of a return visit to a saved firm: the resume offer stands on this visit only. */
  resumeOfferVisit: boolean;
  onState: (next: GameState) => void;
}) {
  const { state } = props;
  const tour = state.characters?.tour;
  const [dismissedThisVisit, setDismissedThisVisit] = useState(false);
  if (!tour) return null;
  const profile = assistantProfileFor(state);

  const plaqueShell = (children: React.ReactNode) => (
    <div
      className="pointer-events-auto w-[340px] max-w-[86vw] rounded-xl border border-[#C9B98A] bg-[#F7EFDA] p-4 shadow-xl"
      role="note"
      aria-label={`A word from ${profile.fullName}, your ${profile.roleTitle}`}
    >
      <p className="text-[10px] font-semibold uppercase tracking-[0.16em] text-[#6B5B2E]">
        {profile.fullName} · {profile.roleTitle}
      </p>
      <div aria-live="polite">{children}</div>
    </div>
  );

  if (tour.status === "offered" && props.placement === "office") {
    return plaqueShell(
      <>
        <p className="mt-1.5 text-[13px] leading-relaxed text-[#26243C]">
          {tourOfferLine(state)}
        </p>
        <div className="mt-3 flex gap-2">
          <button
            type="button"
            onClick={() => props.onState(acceptTourOffer(state))}
            className="rounded-lg bg-[#121758] px-3.5 py-1.5 text-xs font-bold text-[#F7EFDA] transition hover:bg-[#1B226E]"
          >
            Begin the Walkthrough
          </button>
          <button
            type="button"
            onClick={() => props.onState(declineTourOffer(state))}
            className="rounded-lg border border-[#121758] px-3.5 py-1.5 text-xs font-bold text-[#121758] transition hover:bg-[#121758] hover:text-[#F7EFDA]"
          >
            No Thank You
          </button>
        </div>
      </>
    );
  }

  if (
    tour.status === "walking" &&
    !tour.resumed &&
    props.resumeOfferVisit &&
    !dismissedThisVisit &&
    props.placement === "office"
  ) {
    return plaqueShell(
      <>
        <p className="mt-1.5 text-[13px] leading-relaxed text-[#26243C]">
          {tourResumeOfferLine(state)}
        </p>
        <div className="mt-3 flex gap-2">
          <button
            type="button"
            onClick={() => props.onState(acceptTourResume(state))}
            className="rounded-lg bg-[#121758] px-3.5 py-1.5 text-xs font-bold text-[#F7EFDA] transition hover:bg-[#1B226E]"
          >
            Resume the Walkthrough
          </button>
          <button
            type="button"
            onClick={() => props.onState(declineTourResume(state))}
            className="rounded-lg border border-[#121758] px-3.5 py-1.5 text-xs font-bold text-[#121758] transition hover:bg-[#121758] hover:text-[#F7EFDA]"
          >
            No Thank You
          </button>
        </div>
        <button
          type="button"
          onClick={() => setDismissedThisVisit(true)}
          className="mt-2 text-[11px] font-semibold text-[#6B5B2E] underline"
        >
          Not Just Now
        </button>
      </>
    );
  }

  if (tour.status !== "walking") return null;
  const line = tourLineFor(state, props.placement, {
    dateLabel: formatDateLong(state.currentDate),
    cashCents: state.cashCents,
    holdingsValueCents: getHoldingsMarketValueCents(
      props.data,
      state.holdings,
      state.currentDate
    ),
  });
  if (!line) return null;
  return plaqueShell(
    <>
      <p className="mt-1.5 text-[13px] leading-relaxed text-[#26243C]">
        {line}
      </p>
      <div className="mt-3 flex gap-2">
        {tour.step === "closing" && props.placement === "office" ? (
          <button
            type="button"
            onClick={() => props.onState(finishTour(state))}
            className="rounded-lg bg-[#121758] px-3.5 py-1.5 text-xs font-bold text-[#F7EFDA] transition hover:bg-[#1B226E]"
          >
            Thank You
          </button>
        ) : null}
        <button
          type="button"
          onClick={() => props.onState(endTour(state))}
          className="rounded-lg border border-[#121758] px-3.5 py-1.5 text-xs font-bold text-[#121758] transition hover:bg-[#121758] hover:text-[#F7EFDA]"
        >
          End the Tour
        </button>
      </div>
    </>
  );
}
