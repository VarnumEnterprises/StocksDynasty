import React from "react";
import { formatDateMedium } from "../../engine/formatting";
import type { DeskLine } from "../../engine/deskScreens";

interface DeskLineBlockProps {
  line: DeskLine;
  /** The folio's own quote element (the last sale at the floor's standing), where the face carries one. */
  quote?: React.ReactNode;
  /** The folio's standing of the desk's clients in the selected name, where the face carries one. */
  nameStanding?: React.ReactNode;
}

/**
 * The fuller desk line of one screened desk (Tech Remedy
 * Family 1, Gregory's rulings, Dec 29, 2026): the book of the
 * day and the client's standing of the desk's own book, and —
 * where a Bloomberg terminal serves the desk — the wire: the
 * week's news as it lands and the Street's messages. One
 * block, two faces: the trade folio at the head desk (with
 * its quote and its standing in the selected name) and the
 * Ledger's Staffing tab at a hire's desk. Every line it
 * prints is read off the standing records by
 * engine/deskScreens; the block composes and invents nothing.
 */
export const DeskLineBlock: React.FC<DeskLineBlockProps> = ({
  line,
  quote,
  nameStanding,
}) => {
  const standingLines = [
    ...line.clientStanding,
    ...(line.pooledStanding ? [line.pooledStanding] : []),
  ];
  return (
    <div
      className="notice-box"
      style={{ marginBottom: 10, fontSize: "0.82rem" }}
      role="region"
      aria-label={`Desk line for the desk served by the ${line.screenName}`}
    >
      <strong>
        The Desk Line — {line.screenName}
        {line.wire ? " · The Wire Stands At This Desk" : ""}
      </strong>
      {quote}
      {nameStanding}
      <div style={{ marginTop: 4 }}>
        <em>The book of the day:</em>{" "}
        {line.bookOfDay.length > 0 ? (
          line.bookOfDay.map((entry, idx) => (
            <span key={idx} style={{ display: "block" }}>
              {entry}
            </span>
          ))
        ) : (
          <span>
            No business stands settled on this desk's book this week yet.
          </span>
        )}
      </div>
      <div style={{ marginTop: 4 }}>
        <em>The client's standing:</em>{" "}
        {standingLines.length > 0 ? (
          standingLines.map((client, idx) => (
            <span key={idx} style={{ display: "block" }}>
              {client.name} — standing {client.standingWord} ({client.standing}
              ).
            </span>
          ))
        ) : (
          <span>No client book stands seated at this desk.</span>
        )}
      </div>
      {line.wire && (
        <>
          <div style={{ marginTop: 4 }}>
            <em>The wire — this week's news as it lands:</em>{" "}
            {line.wireNews.length > 0 ? (
              line.wireNews.map((item, idx) => (
                <span key={idx} style={{ display: "block" }}>
                  {formatDateMedium(item.date)} — {item.headline}
                </span>
              ))
            ) : (
              <span>No news has landed on the wire this week.</span>
            )}
          </div>
          <div style={{ marginTop: 4 }}>
            <em>The wire — the Street's messages:</em>{" "}
            {line.wireMessages.length > 0 ? (
              line.wireMessages.map((message, idx) => (
                <span key={idx} style={{ display: "block" }}>
                  {message}
                </span>
              ))
            ) : (
              <span>The Street sends no message standing this week.</span>
            )}
          </div>
        </>
      )}
    </div>
  );
};
