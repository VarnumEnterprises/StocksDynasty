import React from "react";
import {
  broadTapeHeld,
  getActivePackEvents,
  getPaperDispatches,
  getPriceQuoteOnDate,
  isCrashPeriod,
} from "../../engine/marketEngine";
import {
  broadcastMomentsForWeek,
  televisedMarketWrap,
} from "../../engine/roomFixtures";
import { formatDateLong, formatDateMedium } from "../../engine/formatting";
import { rivalStandingWord } from "../../engine/socialBooks";
import type { GameState, LoadedEraData } from "../../engine/types";
import { useDialogFocus } from "../useDialogFocus";

interface MorningPaperModalProps {
  data: LoadedEraData;
  state: GameState;
  drawerOpen: boolean;
  onOpenEncyclopedia: (term?: string) => void;
  onClose: () => void;
}

export const MorningPaperModal: React.FC<MorningPaperModalProps> = ({
  data,
  state,
  drawerOpen,
  onOpenEncyclopedia,
  onClose,
}) => {
  const newsItems = getPaperDispatches(data, state);
  const wireHeld = broadTapeHeld(state);
  const packEvents = getActivePackEvents(data, state.currentDate);
  // The room's own hearing of the week (Tech Remedy Family 3 —
  // the broadcast rulings): the moments a set standing in the
  // room carried as they happened, beside the printed word.
  const roomMoments = broadcastMomentsForWeek(data, state);
  // The televised market wrap (the Market Programming ruling):
  // the week's list as the program read it, standing only
  // where the node stands and its morning has come.
  const marketWrap = televisedMarketWrap(data, state, (companyID, isoDate) =>
    getPriceQuoteOnDate(data, companyID, isoDate)
  );
  const crashSpecial = isCrashPeriod(state.currentDate);
  const currentEvent = packEvents.find(
    (ev) => ev.isoDate === state.currentDate
  );
  const dialogRef = useDialogFocus<HTMLDivElement>();

  return (
    <div
      ref={dialogRef}
      tabIndex={-1}
      className={`modal-backdrop ${drawerOpen ? "with-side-drawer" : ""}`}
      role="dialog"
      aria-modal="true"
      aria-labelledby="paper-modal-title"
      onClick={(e) => {
        if (e.target === e.currentTarget) onClose();
      }}
    >
      <div className="modal-sheet">
        <header
          className={`modal-header ${crashSpecial || currentEvent ? "special-edition" : ""}`}
        >
          <div>
            <h2 id="paper-modal-title">
              {crashSpecial || currentEvent
                ? "Special Edition · The Morning Financial Chronicle"
                : "The Morning Financial Chronicle"}
            </h2>
            <div className="modal-subtitle">
              {formatDateLong(state.currentDate)} · Verified Dispatches Of The Day
            </div>
          </div>
          <div style={{ display: "flex", alignItems: "center", gap: 8 }}>
            <button
              type="button"
              className="modal-close-btn"
              onClick={() => onOpenEncyclopedia()}
            >
              Encyclopedia
            </button>
            <button
              type="button"
              className="modal-close-btn primary"
              onClick={onClose}
            >
              Close Paper (Esc)
            </button>
          </div>
        </header>

        <div className="modal-body">
          <div className="paper-masthead">
            <h3>THE MORNING PAPER</h3>
            <div className="paper-meta-row">
              <span>{state.firmName} Desk Copy</span>
              <span>{formatDateMedium(state.currentDate)}</span>
              <span>Two Cents · Wall Street Edition</span>
            </div>
          </div>

          {state.weekNotices.length > 0 && (
            <div className="notice-box">
              <strong>This Week On The Wire:</strong>
              <ul style={{ margin: "6px 0 0 18px", padding: 0 }}>
                {state.weekNotices.map((n, idx) => (
                  <li key={`${n.date}-${idx}`} style={{ marginBottom: 4 }}>
                    <strong>{formatDateMedium(n.date)}:</strong> {n.text}
                  </li>
                ))}
              </ul>
            </div>
          )}

          {packEvents.length > 0 && (
            <section aria-label="Exchange Bulletins">
              {packEvents.map((ev) => (
                <article key={ev.isoDate} className="event-callout">
                  <div className="event-callout-tag">
                    Exchange Bulletin · {formatDateMedium(ev.isoDate)}
                  </div>
                  <h4>{ev.title}</h4>
                  <p style={{ margin: 0, fontSize: "0.94rem", lineHeight: 1.5 }}>
                    {ev.summary}
                  </p>
                </article>
              ))}
            </section>
          )}

          {roomMoments.length > 0 && (
            <section aria-label="Heard In The Room">
              {roomMoments.map((moment) => (
                <article key={moment.isoDate} className="event-callout">
                  <div className="event-callout-tag">
                    Heard In The Room ·{" "}
                    {moment.medium === "radio"
                      ? "On The Wireless"
                      : "On The Television"}{" "}
                    · {formatDateMedium(moment.isoDate)}
                  </div>
                  <h4>{moment.title}</h4>
                  <p style={{ margin: 0, fontSize: "0.94rem", lineHeight: 1.5 }}>
                    {moment.summary}
                  </p>
                </article>
              ))}
            </section>
          )}

          {marketWrap && (
            <section aria-label="The Televised Market Wrap">
              <div className="notice-box">
                <strong>The Televised Market Wrap:</strong>
                <ul style={{ margin: "6px 0 0 18px", padding: 0 }}>
                  {marketWrap.lines.map((line) => (
                    <li key={line} style={{ marginBottom: 4 }}>
                      {line}
                    </li>
                  ))}
                </ul>
              </div>
            </section>
          )}

          {state.rivals && state.rivals.houses.length > 0 && (
            <section aria-label="Standings On The Street">
              <div className="notice-box">
                <strong>Standings On The Street:</strong>
                <ul style={{ margin: "6px 0 0 18px", padding: 0 }}>
                  {state.rivals.houses.map((house) => (
                    <li key={house.id} style={{ marginBottom: 4 }}>
                      <strong>{house.name}</strong> — repute {house.standing},{" "}
                      {rivalStandingWord(house.standing)}. {house.knownFor}
                    </li>
                  ))}
                </ul>
              </div>
            </section>
          )}

          <section aria-label="Published Dispatches">
            <p className="paper-wire-line">
              {wireHeld
                ? "The Dow Jones Broad Tape stands in this office — the wire's dispatches print in full below."
                : "This desk takes no news wire — headlines only below. The full dispatches ride the Dow Jones Broad Tape."}
            </p>
            {newsItems.length === 0 ? (
              <p>
                No dispatches stand on the desk before{" "}
                {formatDateMedium(state.currentDate)}.
              </p>
            ) : (
              newsItems.map((item, idx) => (
                <article
                  key={`${item.isoDate}-${idx}`}
                  className="paper-article"
                >
                  <div className="paper-article-meta">
                    {formatDateMedium(item.isoDate)} ·{" "}
                    {item.kind === "market" ? "Market Desk" : "Company Wire"}
                  </div>
                  <h4>{item.headline}</h4>
                  {item.body && <p>{item.body}</p>}
                </article>
              ))
            )}
          </section>
        </div>
      </div>
    </div>
  );
};
