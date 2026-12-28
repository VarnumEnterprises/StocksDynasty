import React from "react";
import { formatDateMedium, formatMoney } from "../../engine/formatting";
import { judgmentStands } from "../../engine/marketEngine";
import type { GameState, StepMode } from "../../engine/types";
import { useDialogFocus } from "../useDialogFocus";

interface DeskFolioShellProps {
  title: string;
  subtitle: string;
  titleId: string;
  state: GameState;
  drawerOpen: boolean;
  onAdvanceCalendar: () => void;
  onChangeStepMode: (mode: StepMode) => void;
  onOpenEncyclopedia: (term?: string) => void;
  onClose: () => void;
  children: React.ReactNode;
}

export const DeskFolioShell: React.FC<DeskFolioShellProps> = ({
  title,
  subtitle,
  titleId,
  state,
  drawerOpen,
  onAdvanceCalendar,
  onChangeStepMode,
  onOpenEncyclopedia,
  onClose,
  children,
}) => {
  const clockLocked = judgmentStands(state) || state.eraComplete;
  const dialogRef = useDialogFocus<HTMLDivElement>();

  return (
    <div
      ref={dialogRef}
      tabIndex={-1}
      className={`tier2-folio-backdrop ${drawerOpen ? "with-side-drawer" : ""}`}
      role="dialog"
      aria-modal="true"
      aria-labelledby={titleId}
      onClick={(e) => {
        if (e.target === e.currentTarget) onClose();
      }}
    >
      <div className="tier2-folio-sheet">
        <header className="tier2-folio-header">
          <div className="tier2-folio-title-block">
            <h2 id={titleId}>{title}</h2>
            <div className="tier2-folio-subtitle">{subtitle}</div>
          </div>

          <div className="tier2-folio-meta">
            <div className="folio-stat-pill">
              <span>Date</span>
              <strong>{formatDateMedium(state.currentDate)}</strong>
            </div>
            <div className="folio-stat-pill">
              <span>House Cash</span>
              <strong>{formatMoney(state.cashCents)}</strong>
            </div>

            <div
              className="advance-clock-pill compact"
              role="group"
              aria-label="Advance Office Clock"
            >
              <button
                type="button"
                className={`clock-mode-btn ${state.stepMode === "weekly" ? "active" : ""}`}
                aria-pressed={state.stepMode === "weekly"}
                onClick={() => onChangeStepMode("weekly")}
              >
                Wk
              </button>
              <button
                type="button"
                className={`clock-mode-btn ${state.stepMode === "monthly" ? "active" : ""}`}
                aria-pressed={state.stepMode === "monthly"}
                onClick={() => onChangeStepMode("monthly")}
              >
                Mo
              </button>
              <button
                type="button"
                className="clock-step-btn"
                disabled={clockLocked}
                onClick={onAdvanceCalendar}
              >
                {state.eraComplete
                  ? "Era End"
                  : state.bankruptcy.closed
                    ? "Firm Closed"
                    : state.bankruptcy.pendingJudgment
                      ? "Judgment Stands"
                      : state.stepMode === "weekly"
                        ? "Advance Week →"
                        : "Advance Month →"}
              </button>
            </div>

            <button
              type="button"
              className="modal-close-btn"
              onClick={() => onOpenEncyclopedia()}
              title="Open the Financial Encyclopedia beside this folio"
            >
              Encyclopedia
            </button>

            <button
              type="button"
              className="modal-close-btn primary"
              onClick={onClose}
            >
              Back To Office (Esc)
            </button>
          </div>
        </header>

        <div className="tier2-folio-body">{children}</div>
      </div>
    </div>
  );
};
