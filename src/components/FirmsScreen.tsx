import React, { useRef, useState } from "react";
import { ensureFullGameBooks, getNetWorthCents } from "../engine/marketEngine";
import { formatMoney } from "../engine/formatting";
import {
  exportFirmSave,
  type FirmBook,
  type SavedFirmRecord,
} from "../engine/saves";
import type { GameState, LoadedEraData } from "../engine/types";
import { useDialogFocus } from "./useDialogFocus";

/**
 * Your Firms (Step 12 — Saves and Settings; register row R39):
 * the book of saved firms, in the form of Mockup 17 (v4) as
 * the Flutter reference line built it (SAVE-BUILD-2026-12-07):
 * the five-column table — Firm | Head Broker | Date Reached |
 * Net Worth | Actions — with net worth computed the honest way
 * from the save and the data, never a stored figure trusted:
 * the save passed through the save door and valued at the
 * prices visible on its own morning. Remove asks first, in
 * the reference's words. A save that could not be read is
 * named under the table, its record left untouched.
 *
 * Portability stands on the same surface: each row's Export
 * writes the firm's portable document, and the Import plaque
 * reads a document back into the book — the register's proof
 * for this step, on the surface where the book is kept.
 */

interface FirmsScreenProps {
  data: LoadedEraData;
  book: FirmBook;
  onBack: () => void;
  onContinueFirm: (record: SavedFirmRecord) => void;
  onRemoveFirm: (id: string) => void;
  onFoundNew: () => void;
  onImportText: (text: string) => void;
}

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

/** The save's in-game date in month-year form — the table's Date Reached. */
function monthYearOf(isoDate: string): string {
  const year = Number(isoDate.slice(0, 4));
  const month = Number(isoDate.slice(5, 7));
  const name = MONTH_NAMES[month - 1] ?? "";
  return name ? `${name} ${year}` : isoDate;
}

function headBrokerName(state: GameState): string {
  const brokers = state.staffing?.brokers ?? [];
  return (
    brokers.find((broker) => broker.isHeadBroker)?.name ??
    brokers[0]?.name ??
    "—"
  );
}

function downloadExport(record: SavedFirmRecord): void {
  const text = exportFirmSave(record);
  const blob = new Blob([text], { type: "application/json" });
  const url = URL.createObjectURL(blob);
  const anchor = document.createElement("a");
  anchor.href = url;
  anchor.download =
    record.state.firmName.replace(/[^\w\- ]+/g, "").trim().replace(/\s+/g, "-") +
    "-save.json";
  document.body.appendChild(anchor);
  anchor.click();
  anchor.remove();
  URL.revokeObjectURL(url);
}

export const FirmsScreen: React.FC<FirmsScreenProps> = ({
  data,
  book,
  onBack,
  onContinueFirm,
  onRemoveFirm,
  onFoundNew,
  onImportText,
}) => {
  const [confirmingId, setConfirmingId] = useState<string | null>(null);
  const fileInputRef = useRef<HTMLInputElement | null>(null);

  const confirming =
    book.firms.find((record) => record.id === confirmingId) ?? null;

  const handleImportFile = (file: File | null) => {
    if (!file) return;
    void file.text().then((text) => onImportText(text));
  };

  return (
    <main className="title-screen">
      <div
        className="title-backdrop"
        aria-hidden="true"
        style={{ backgroundImage: 'url("./art/office-era1.png")' }}
      />
      <section
        className="title-card firms-card"
        aria-labelledby="firms-heading"
      >
        <h1 id="firms-heading" className="title-heading">
          Your Firms
        </h1>
        <p className="title-tagline">
          Every firm in the book, most recently saved first.
        </p>

        {book.firms.length === 0 ? (
          <p className="firms-empty" role="status">
            No firms stand in the book yet. Found a firm, and it will stand
            here.
          </p>
        ) : (
          <table className="ledger-table firms-table">
            <thead>
              <tr>
                <th scope="col">Firm</th>
                <th scope="col">Head Broker</th>
                <th scope="col">Date Reached</th>
                <th scope="col">Net Worth</th>
                <th scope="col">Actions</th>
              </tr>
            </thead>
            <tbody>
              {book.firms.map((record) => {
                const seated = ensureFullGameBooks(data, record.state);
                return (
                  <tr key={record.id}>
                    <td>{record.state.firmName}</td>
                    <td>{headBrokerName(record.state)}</td>
                    <td>{monthYearOf(record.state.currentDate)}</td>
                    <td className="num">
                      {formatMoney(getNetWorthCents(data, seated))}
                    </td>
                    <td>
                      <div className="firms-actions">
                        <button
                          type="button"
                          className="btn-brass firms-continue"
                          onClick={() => onContinueFirm(record)}
                        >
                          Continue
                        </button>
                        <button
                          type="button"
                          className="bar-icon-btn"
                          onClick={() => downloadExport(record)}
                        >
                          Export
                        </button>
                        <button
                          type="button"
                          className="btn-danger firms-remove"
                          onClick={() => setConfirmingId(record.id)}
                        >
                          Remove
                        </button>
                      </div>
                    </td>
                  </tr>
                );
              })}
            </tbody>
          </table>
        )}

        {book.unreadable.length > 0 && (
          <p className="firms-unreadable" role="status">
            {book.unreadable.length === 1
              ? "One saved firm could not be read. Its record has been left untouched."
              : `${book.unreadable.length} saved firms could not be read. Their records have been left untouched.`}
          </p>
        )}

        <div className="title-actions">
          <button type="button" className="btn-brass" onClick={onFoundNew}>
            Found a New Firm
          </button>
          <button
            type="button"
            className="btn-outline"
            onClick={() => fileInputRef.current?.click()}
          >
            Import a Saved Firm
          </button>
          <input
            ref={fileInputRef}
            type="file"
            accept="application/json,.json"
            className="sr-only"
            aria-label="Import a saved firm"
            onChange={(event) => {
              handleImportFile(event.target.files?.[0] ?? null);
              event.target.value = "";
            }}
          />
          <button type="button" className="btn-outline" onClick={onBack}>
            Back to Title
          </button>
        </div>

        <p className="title-footer-note">
          Each firm keeps its own book, its own brokers, and its own century.
        </p>
      </section>

      {confirming && (
        <RemoveFirmDialog
          firmName={confirming.state.firmName}
          onKeep={() => setConfirmingId(null)}
          onRemove={() => {
            onRemoveFirm(confirming.id);
            setConfirmingId(null);
          }}
        />
      )}
    </main>
  );
};

/**
 * The removal confirmation: a modal in its own component, so
 * it mounts with its opening and the modal focus discipline
 * seats at that moment (bug sweep, Dec 28, 2026).
 */
const RemoveFirmDialog: React.FC<{
  firmName: string;
  onKeep: () => void;
  onRemove: () => void;
}> = ({ firmName, onKeep, onRemove }) => {
  const dialogRef = useDialogFocus<HTMLDivElement>();
  return (
    <div
      ref={dialogRef}
      tabIndex={-1}
      className="modal-backdrop"
      role="alertdialog"
      aria-modal="true"
      aria-labelledby="remove-firm-title"
      aria-describedby="remove-firm-copy"
    >
      <div className="modal-sheet narrow">
        <div className="modal-header">
          <h2 id="remove-firm-title">Remove This Firm</h2>
        </div>
        <div className="modal-body">
          <p id="remove-firm-copy">
            Remove {firmName} from the book? The saved record will be
            deleted, and the firm cannot be opened again.
          </p>
          <div className="title-actions">
            <button type="button" className="btn-outline" onClick={onKeep}>
              Keep the Firm
            </button>
            <button type="button" className="btn-danger" onClick={onRemove}>
              Remove
            </button>
          </div>
        </div>
      </div>
    </div>
  );
};
