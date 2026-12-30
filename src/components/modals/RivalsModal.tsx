import React from "react";
import { formatDateMedium } from "../../engine/formatting";
import {
  rivalInheritanceOccasionLine,
  rivalStandingWord,
} from "../../engine/socialBooks";
import type { GameState, LoadedEraData, StepMode } from "../../engine/types";
import { DeskFolioShell } from "../overlays/DeskFolioShell";

interface RivalsModalProps {
  data: LoadedEraData;
  state: GameState;
  drawerOpen: boolean;
  onAdvanceCalendar: () => void;
  onChangeStepMode: (mode: StepMode) => void;
  onOpenEncyclopedia: (term?: string) => void;
  onClose: () => void;
}

const INHERITANCE_KIND_LINES: Record<string, string> = {
  circleDeclined: rivalInheritanceOccasionLine("circleDeclined"),
  circleMissed: rivalInheritanceOccasionLine("circleMissed"),
  circleEmptied: rivalInheritanceOccasionLine("circleEmptied"),
  pooledDrift: rivalInheritanceOccasionLine("pooledDrift"),
  telephoneTurnedAway: rivalInheritanceOccasionLine("telephoneTurnedAway"),
};

/**
 * The Other Houses (Step 8 — Social Books; Decisions 23, 88): the
 * rival houses as the founding dealt them, each with its repute
 * figure and the client book's standing word beside it, and the
 * street's inheritance ledger — every piece of business the run
 * has named away from the firm, dated. A house's repute is its
 * register's authored figure and does not move in play; the
 * deepening of the street is Roadmap 1.3.x, and this page says
 * what stands.
 */
export const RivalsModal: React.FC<RivalsModalProps> = ({
  state,
  drawerOpen,
  onAdvanceCalendar,
  onChangeStepMode,
  onOpenEncyclopedia,
  onClose,
}) => {
  const rivals = state.rivals;

  return (
    <DeskFolioShell
      title="The Other Houses"
      subtitle={
        rivals && rivals.houses.length > 0
          ? `${rivals.houses.length} ${rivals.houses.length === 1 ? "House Stands" : "Houses Stand"} On The Street · Dealt At The Founding`
          : "No Rival Houses Stand On The Street"
      }
      titleId="rivals-folio-title"
      state={state}
      drawerOpen={drawerOpen}
      onAdvanceCalendar={onAdvanceCalendar}
      onChangeStepMode={onChangeStepMode}
      onOpenEncyclopedia={onOpenEncyclopedia}
      onClose={onClose}
    >
      {!rivals || rivals.houses.length === 0 ? (
        <div className="notice-box">
          {rivals?.seatedFromStandingConfig
            ? "This save was written before the founding choice of a street stood in the game, and no street was ever called for in it: no rival houses stand, and business the firm turns away goes to another house, unnamed, exactly as it did when the save was written."
            : "None were called for at the founding, and the street stands empty. Business the firm turns away — a meeting declined, an introduction left untaken, an account emptied — goes to another house, unnamed, and no ledger records it."}
        </div>
      ) : (
        <>
          <div className="summary-grid" style={{ marginBottom: 16 }}>
            <div className="summary-card">
              <span>Houses On The Street</span>
              <strong>{rivals.houses.length} Standing</strong>
            </div>
            <div className="summary-card">
              <span>Called For At The Founding</span>
              <strong>{rivals.chosenCount}</strong>
            </div>
            <div className="summary-card">
              <span>Business Named To Them</span>
              <strong>
                {rivals.inheritances.reduce((sum, e) => sum + e.count, 0)}{" "}
                {rivals.inheritances.length === 1 &&
                rivals.inheritances[0]!.count === 1
                  ? "Account"
                  : "Accounts"}
              </strong>
            </div>
            <div className="summary-card">
              <span>Dealt</span>
              <strong>{formatDateMedium(rivals.seatedOn)}</strong>
            </div>
          </div>

          <h3 className="folio-subhead">The Street's Standings</h3>
          <table className="ledger-table">
            <thead>
              <tr>
                <th>House</th>
                <th>Known For</th>
                <th className="num">Repute</th>
                <th>Standing</th>
                <th className="num">Taken From The Firm</th>
              </tr>
            </thead>
            <tbody>
              {rivals.houses.map((house) => {
                const taken = rivals.inheritances
                  .filter((e) => e.rivalId === house.id)
                  .reduce((sum, e) => sum + e.count, 0);
                return (
                  <tr key={house.id}>
                    <td>
                      <strong>{house.name}</strong>
                    </td>
                    <td>{house.knownFor}</td>
                    <td className="num">{house.standing}</td>
                    <td>{rivalStandingWord(house.standing)}</td>
                    <td className="num">
                      {taken === 0 ? "—" : `${taken} ${taken === 1 ? "account" : "accounts"}`}
                    </td>
                  </tr>
                );
              })}
            </tbody>
          </table>
          <p className="purse-law-line" style={{ marginTop: 10 }}>
            A house's repute is the figure its register carries, and it does
            not move in play. What moves is the custom: business the firm
            turns away is named to a house of the street, and the ledger
            below keeps the naming.
          </p>

          <h3 className="folio-subhead" style={{ marginTop: 18 }}>
            The Street's Inheritance Ledger
          </h3>
          {rivals.inheritances.length === 0 ? (
            <div className="notice-box">
              Nothing has been named away yet. A meeting declined, an
              introduction left ninety days untaken, or a circle account
              emptied at the monthly judgment writes its line here, dated,
              with the house that took the custom.
            </div>
          ) : (
            <table className="ledger-table">
              <thead>
                <tr>
                  <th>Date</th>
                  <th>The Occasion</th>
                  <th>Whose Custom</th>
                  <th>Went To</th>
                </tr>
              </thead>
              <tbody>
                {[...rivals.inheritances]
                  .reverse()
                  .map((entry, idx) => (
                    <tr key={`${entry.date}-${entry.subjectName}-${idx}`}>
                      <td style={{ whiteSpace: "nowrap" }}>
                        {formatDateMedium(entry.date)}
                      </td>
                      <td>
                        {INHERITANCE_KIND_LINES[entry.kind] ?? entry.kind}
                      </td>
                      <td>{entry.subjectName}</td>
                      <td>
                        <strong>
                          {rivals.houses.find((h) => h.id === entry.rivalId)
                            ?.name ?? entry.rivalId}
                        </strong>
                      </td>
                    </tr>
                  ))}
              </tbody>
            </table>
          )}
          <p className="purse-law-line" style={{ marginTop: 10 }}>
            The ledger records namings, not money: no cent of a departed
            account ever stood in the firm's cash, under the same wall that
            guards the client book — the record is of custom lost, and of
            where it went.
          </p>
        </>
      )}
    </DeskFolioShell>
  );
};
