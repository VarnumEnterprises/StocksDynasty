import React, { useState } from "react";
import { computeEraClose } from "../../engine/marketEngine";
import { assistantProfileFor } from "../../engine/characters";
import {
  ASSISTANT_CLOSING_WORD,
  computeLegacyReport,
  eraSpanYears,
  recordBands,
  type LegacyReportData,
} from "../../engine/eraClose";
import { getStandingWord } from "../../engine/clientBook";
import { monthLabelOf } from "../../engine/bookkeeping";
import { circleRegardWord } from "../../engine/socialBooks";
import {
  formatDateMedium,
  formatMoney,
  formatPercent,
  formatSignedMoney,
} from "../../engine/formatting";
import type {
  EraCloseRecord,
  GameState,
  LoadedEraData,
  StepMode,
} from "../../engine/types";
import { DeskFolioShell } from "../overlays/DeskFolioShell";

interface EraReviewModalProps {
  data: LoadedEraData;
  state: GameState;
  drawerOpen: boolean;
  onAdvanceCalendar: () => void;
  onChangeStepMode: (mode: StepMode) => void;
  onOpenEncyclopedia: (term?: string) => void;
  onClose: () => void;
}

function formatIndexLevel(hundredths: number): string {
  const whole = Math.floor(hundredths / 100);
  const rem = Math.abs(hundredths % 100);
  const grouped = whole
    .toString()
    .replace(/\B(?=(\d{3})+(?!\d))/g, ",");
  return `${grouped}.${String(rem).padStart(2, "0")}`;
}

const SectionHead: React.FC<{ title: string; band?: string }> = ({
  title,
  band,
}) => (
  <div className="era-section-head">
    <h3>{title}</h3>
    {band && <span className="era-band">{band}</span>}
  </div>
);

const FigureRow: React.FC<{
  label: string;
  value: string;
  tone?: "up" | "down" | null;
}> = ({ label, value, tone }) => (
  <tr>
    <td>{label}</td>
    <td className={`num ${tone === "up" ? "val-up" : tone === "down" ? "val-down" : ""}`}>
      {value}
    </td>
  </tr>
);

function dynastyLine(record: EraCloseRecord): string {
  if (record.judgmentsInEra === 0) {
    return "No judgment of bankruptcy fell in this era. The house met every settlement the era put in front of it.";
  }
  if (record.closedByJudgment) {
    return `A judgment of bankruptcy fell on ${formatDateMedium(record.judgmentDate ?? record.closingDate)}, and the firm began again under a new book. The old book closes here; the dynasty's account carries the record forward entire.`;
  }
  if (record.judgmentsInEra === 1) {
    return "One judgment of bankruptcy fell in this era, and the firm carried on under it, reduced, and stands.";
  }
  return `${record.judgmentsInEra} judgments of bankruptcy fell in this era, and the firm carried on from ${record.carryOnsInEra} of them.`;
}

const EraCardView: React.FC<{
  data: LoadedEraData;
  state: GameState;
  record: EraCloseRecord;
  live: boolean;
}> = ({ data, state, record, live }) => {
  const bands = recordBands(record);
  // The assistant of the card is the one who kept the era's desk,
  // frozen into the record at its close (Step 13 — Character
  // Life); a record frozen before the succession stood reads the
  // standing assistant under her title at the closing year.
  const assistant = record.departedAssistantName
    ? {
        fullName: record.departedAssistantName,
        roleTitle: record.departedAssistantRoleTitle ?? "",
      }
    : assistantProfileFor(state, Number(record.closingDate.slice(0, 4)));
  const movement = record.closingNetWorthCents - record.openingNetWorthCents;
  const segment = data.eraSegments.find((s) => s.era === record.era);

  return (
    <div>
      <p className="era-card-intro">
        Era {record.era} — {eraSpanYears(record)} · Opened{" "}
        {formatDateMedium(record.openingDate)} ·{" "}
        {live ? "Standing" : "Closed"}{" "}
        {formatDateMedium(record.closingDate)}
        {record.closedByJudgment &&
          ` · The era closed at the judgment of ${formatDateMedium(record.judgmentDate ?? record.closingDate)}, on the Begin Again road.`}
      </p>

      <section className="era-card-section">
        <SectionHead title="The Firm" band={bands.firm} />
        <table className="ledger-table">
          <tbody>
            <FigureRow
              label="Cash at the Opening"
              value={formatMoney(record.openingCashCents)}
            />
            <FigureRow
              label="Cash at the Close"
              value={formatMoney(record.closingCashCents)}
            />
            <FigureRow
              label="Securities at the Opening"
              value={formatMoney(record.openingHoldingsValueCents)}
            />
            <FigureRow
              label="Securities at the Close"
              value={formatMoney(record.closingHoldingsValueCents)}
            />
            <FigureRow
              label="Net Worth at the Opening"
              value={formatMoney(record.openingNetWorthCents)}
            />
            <FigureRow
              label="Net Worth at the Close"
              value={formatMoney(record.closingNetWorthCents)}
            />
            <FigureRow
              label="The Era's Movement in Net Worth"
              value={`${formatSignedMoney(movement)} (${formatPercent(movement, record.openingNetWorthCents)})`}
              tone={movement > 0 ? "up" : movement < 0 ? "down" : null}
            />
            <FigureRow
              label="Realized Gains in the Era"
              value={formatSignedMoney(record.realizedGainsCents)}
              tone={
                record.realizedGainsCents > 0
                  ? "up"
                  : record.realizedGainsCents < 0
                    ? "down"
                    : null
              }
            />
            <FigureRow
              label="Unrealized Gain Standing at the Close"
              value={formatSignedMoney(record.unrealizedGainAtCloseCents)}
              tone={
                record.unrealizedGainAtCloseCents > 0
                  ? "up"
                  : record.unrealizedGainAtCloseCents < 0
                    ? "down"
                    : null
              }
            />
            <FigureRow
              label="Dividends Received in the Era"
              value={formatMoney(record.dividendsReceivedCents)}
              tone={record.dividendsReceivedCents > 0 ? "up" : null}
            />
          </tbody>
        </table>
      </section>

      {record.figuredStatement && (
        <section className="era-card-section">
          <SectionHead title="The Books" />
          {record.figuredStatement.standing === "stands" && (
            <table className="ledger-table">
              <tbody>
                <FigureRow
                  label="Figured Annual Statement"
                  value="Standing"
                />
                <FigureRow
                  label="Struck By"
                  value={record.figuredStatement.machineName}
                />
              </tbody>
            </table>
          )}
          {record.figuredStatement.standing === "hand-figured" && (
            <p className="era-note">
              No figured annual statement stands for this era: the
              era&apos;s statement is struck by the{" "}
              {record.figuredStatement.machineName}, and that machine
              did not stand in the office at the close.
              {record.figuredStatement.withheldEntrySummary ? (
                <>
                  {" "}
                  An entry of the{" "}
                  {record.figuredStatement.withheldMonthKey
                    ? monthLabelOf(record.figuredStatement.withheldMonthKey)
                    : "the era"}{" "}
                  closing also stands posted in error, uncorrected —{" "}
                  {record.figuredStatement.withheldEntrySummary}
                </>
              ) : null}
            </p>
          )}
          {record.figuredStatement.standing === "withheld" && (
            <p className="era-note">
              The figured annual statement stands withheld: an entry
              of the{" "}
              {record.figuredStatement.withheldMonthKey
                ? monthLabelOf(record.figuredStatement.withheldMonthKey)
                : "the era"}{" "}
              closing stands posted in error, uncorrected —{" "}
              {record.figuredStatement.withheldEntrySummary}
            </p>
          )}
          {/* The era's tallies stand on the card in every
              standing — the frozen record carries them in all
              three, and the card drops none of them. */}
          {(record.figuredStatement.monthsFigured !== null ||
            record.figuredStatement.slipsCorrected !== null) && (
            <table className="ledger-table">
              <tbody>
                {record.figuredStatement.monthsFigured !== null && (
                  <FigureRow
                    label="Monthly Closings Figured in the Era"
                    value={String(record.figuredStatement.monthsFigured)}
                  />
                )}
                {record.figuredStatement.slipsCorrected !== null && (
                  <FigureRow
                    label="Posting Errors Corrected in the Era"
                    value={String(record.figuredStatement.slipsCorrected)}
                  />
                )}
              </tbody>
            </table>
          )}
        </section>
      )}

      <section className="era-card-section">
        <SectionHead title="The Client Book" band={bands.clientBook} />
        <table className="ledger-table">
          <tbody>
            <FigureRow
              label="Client Commissions Earned in the Era"
              value={formatMoney(record.clientCommissionsEarnedCents)}
              tone={record.clientCommissionsEarnedCents > 0 ? "up" : null}
            />
            <FigureRow
              label="Pooled Accounts at the Opening"
              value={`${record.pooledAtOpen.clientCount} accounts · ${formatMoney(record.pooledAtOpen.fundsCents)}`}
            />
            <FigureRow
              label="Pooled Accounts at the Close"
              value={`${record.pooledAtClose.clientCount} accounts · ${formatMoney(record.pooledAtClose.fundsCents)}`}
            />
            <FigureRow
              label="Pooled Standing at the Close"
              value={`${record.pooledAtClose.standing} of 100 · ${getStandingWord(record.pooledAtClose.standing)}`}
            />
            <FigureRow
              label="Key Accounts Opened in the Era"
              value={
                record.keyClientsOpenedNames.length > 0
                  ? record.keyClientsOpenedNames.join(", ")
                  : "None"
              }
            />
            <FigureRow
              label="Key Accounts Closed in the Era"
              value={
                record.keyClientsClosedNames.length > 0
                  ? record.keyClientsClosedNames.join(", ")
                  : "None"
              }
            />
          </tbody>
        </table>
      </section>

      <section className="era-card-section">
        <SectionHead title="The Inner Circle" band={bands.innerCircle} />
        {record.circleWarmthAtClose === undefined ? (
          <p className="era-note">
            No circle of the firm's friends stood on the books in this era,
            and the section carries the era's weakest word until the
            circle's own book stands in the house.
          </p>
        ) : (
          <>
            <table className="ledger-table">
              <tbody>
                <FigureRow
                  label="Warmth The Era Hands On"
                  value={
                    record.circleWarmthAtClose === null
                      ? "No member was ever met, and no warmth came in"
                      : `${record.circleWarmthAtClose} of 100 · ${circleRegardWord(record.circleWarmthAtClose)}`
                  }
                />
                {(record.circleMembersAtClose ?? []).map((member) => (
                  <FigureRow
                    key={member.name}
                    label={member.name}
                    value={`${member.regard} of 100 · ${circleRegardWord(member.regard)}${member.departed ? " · Departed in the era" : " · Standing at the close"}`}
                  />
                ))}
              </tbody>
            </table>
            {(record.circleMembersAtClose ?? []).length === 0 && (
              <p className="era-note">
                The circle's book stood in this era, and no member was met
                in it. The introductions of the era stand in the circle's
                own folio.
              </p>
            )}
          </>
        )}
      </section>

      <section className="era-card-section">
        <SectionHead title="The House" band={bands.house} />
        <p className="era-note">
          {(record.brokerCountAtClose ?? 1) > 1 ? (
            <>
              The house stood {record.brokerCountAtClose} brokers strong
              at the era's close: the head broker and the brokers the
              firm had hired at their desks, with {assistant.fullName},{" "}
              {assistant.roleTitle}, at the desk beside.
            </>
          ) : (
            <>
              The head broker kept the desk through the era, with{" "}
              {assistant.fullName}, {assistant.roleTitle}, at the desk
              beside. The house stood single handed at the close.
            </>
          )}
        </p>
        {record.successorAssistantName ? (
          <p className="era-note">
            At the turn, {record.departedAssistantName} took her leave
            of the house, and {record.successorAssistantName} took the
            desk for the era that opens.
          </p>
        ) : null}
      </section>

      <section className="era-card-section">
        <SectionHead title="The Dynasty" band={bands.dynasty} />
        <p className="era-note">{dynastyLine(record)}</p>
      </section>

      <section className="era-card-section">
        <SectionHead title="The Venture Ledger" />
        <table className="ledger-table">
          <tbody>
            <FigureRow
              label="Venture Fees Collected in the Era"
              value={formatMoney(record.ventureFeesCollectedCents)}
              tone={record.ventureFeesCollectedCents > 0 ? "up" : null}
            />
            <FigureRow
              label="Venture Outcomes Settled in the Era"
              value={formatMoney(record.ventureOutcomesSettledCents)}
              tone={record.ventureOutcomesSettledCents > 0 ? "up" : null}
            />
            <FigureRow
              label="The Open Venture Book at the Close"
              value={formatMoney(record.ventureStandingValueCents)}
            />
          </tbody>
        </table>
      </section>

      <section className="era-card-section">
        <SectionHead title="The Market Benchmark" />
        {record.benchmark ? (
          <table className="ledger-table">
            <tbody>
              <FigureRow
                label={`The ${record.benchmark.name} at the Opening`}
                value={formatIndexLevel(record.benchmark.openingLevelHundredths)}
              />
              <FigureRow
                label={`The ${record.benchmark.name} at the Close`}
                value={formatIndexLevel(record.benchmark.closingLevelHundredths)}
              />
              <FigureRow
                label="The Benchmark's Movement in the Era"
                value={formatPercent(
                  record.benchmark.closingLevelHundredths -
                    record.benchmark.openingLevelHundredths,
                  record.benchmark.openingLevelHundredths
                )}
                tone={
                  record.benchmark.closingLevelHundredths >
                  record.benchmark.openingLevelHundredths
                    ? "up"
                    : record.benchmark.closingLevelHundredths <
                        record.benchmark.openingLevelHundredths
                      ? "down"
                      : null
                }
              />
              <FigureRow
                label="The Firm's Movement in the Era"
                value={formatPercent(movement, record.openingNetWorthCents)}
                tone={movement > 0 ? "up" : movement < 0 ? "down" : null}
              />
            </tbody>
          </table>
        ) : (
          <p className="era-note">
            The era's pack carries no index series, and no passive
            benchmark stands against the firm on this card. The firm's
            own growth, opening to close, stands as the measure of the
            era.
          </p>
        )}
      </section>

      <p className="era-sources">
        Sources: every figure on this card stands from the firm's own
        books — the cash journal, the Client Book, and the Venture
        Ledger. Prices stand from{" "}
        {segment ? segment.packID : data.pack.packID}, the era's pack of
        the Invented Century.
      </p>
    </div>
  );
};

const LegacyView: React.FC<{
  data: LoadedEraData;
  state: GameState;
  legacy: LegacyReportData;
}> = ({ data, state, legacy }) => {
  const movement = legacy.closingNetWorthCents - legacy.openingNetWorthCents;
  const assistant = {
    fullName: legacy.assistantName,
    roleTitle: legacy.assistantRoleTitle,
  };

  return (
    <div>
      <div className="notice-box">
        <strong>The Century Is Complete (1926–2026):</strong>{" "}
        {state.firmName} stands at the close of nine eras, its account
        reckoned entire below. No new book opens on this account, and
        no successor takes the desk: the dynasty's record is the
        closing surface of the game.
      </div>

      <section className="era-card-section">
        <SectionHead title="The Firm" band={legacy.bands.firm} />
        <table className="ledger-table">
          <tbody>
            <FigureRow
              label="Net Worth at the Founding, 1926"
              value={formatMoney(legacy.openingNetWorthCents)}
            />
            <FigureRow
              label="Net Worth at the Century's Close, 2026"
              value={formatMoney(legacy.closingNetWorthCents)}
            />
            <FigureRow
              label="The Century's Movement in Net Worth"
              value={`${formatSignedMoney(movement)} (${formatPercent(movement, legacy.openingNetWorthCents)})`}
              tone={movement > 0 ? "up" : movement < 0 ? "down" : null}
            />
            <FigureRow
              label="Realized Gains Across the Century"
              value={formatSignedMoney(legacy.realizedGainsCents)}
              tone={
                legacy.realizedGainsCents > 0
                  ? "up"
                  : legacy.realizedGainsCents < 0
                    ? "down"
                    : null
              }
            />
            <FigureRow
              label="Dividends Received Across the Century"
              value={formatMoney(legacy.dividendsReceivedCents)}
              tone={legacy.dividendsReceivedCents > 0 ? "up" : null}
            />
          </tbody>
        </table>
      </section>

      <section className="era-card-section">
        <SectionHead title="The Client Book" band={legacy.bands.clientBook} />
        <table className="ledger-table">
          <tbody>
            <FigureRow
              label="Client Commissions Earned Across the Century"
              value={formatMoney(legacy.clientCommissionsEarnedCents)}
              tone={legacy.clientCommissionsEarnedCents > 0 ? "up" : null}
            />
            <FigureRow
              label="Pooled Accounts at the Close"
              value={`${legacy.pooledAtClose.clientCount} accounts · ${formatMoney(legacy.pooledAtClose.fundsCents)}`}
            />
            <FigureRow
              label="Pooled Standing at the Close"
              value={`${legacy.pooledAtClose.standing} of 100 · ${getStandingWord(legacy.pooledAtClose.standing)}`}
            />
          </tbody>
        </table>
      </section>

      <section className="era-card-section">
        <SectionHead title="The Inner Circle" band={legacy.bands.innerCircle} />
        {(() => {
          const finalRecord = legacy.eraRecords[legacy.eraRecords.length - 1];
          if (!finalRecord || finalRecord.circleWarmthAtClose === undefined) {
            return (
              <p className="era-note">
                No circle of the firm's friends stood on the books in the
                century this account reckons, and the section carries the
                weakest word until the circle's own book stands in the house.
              </p>
            );
          }
          const warmth = finalRecord.circleWarmthAtClose;
          const members = finalRecord.circleMembersAtClose ?? [];
          return (
            <>
              <table className="ledger-table">
                <tbody>
                  <FigureRow
                    label="Warmth The Century Closes On"
                    value={
                      warmth === null
                        ? "No member was ever met in the final era, and no warmth came in"
                        : `${warmth} of 100 · ${circleRegardWord(warmth)}`
                    }
                  />
                  {members.map((member) => (
                    <FigureRow
                      key={member.name}
                      label={member.name}
                      value={`${member.regard} of 100 · ${circleRegardWord(member.regard)}${member.departed ? " · Departed in the era" : " · Standing at the close"}`}
                    />
                  ))}
                </tbody>
              </table>
              {members.length === 0 && (
                <p className="era-note">
                  The circle's book stood through the century, and the
                  final era met no member of its own register. The warmth
                  the dynasty closes on is the warmth its earlier circles
                  handed down.
                </p>
              )}
            </>
          );
        })()}
      </section>

      <section className="era-card-section">
        <SectionHead title="The House" band={legacy.bands.house} />
        <p className="era-note">
          The head brokers of the dynasty kept the desk in their
          generations, and {assistant.fullName}, {assistant.roleTitle},
          stands at the desk at the close. The assistant's line runs
          nine names long: eight assistants departed at their turns
          across the century, each for a road of her own choosing, and
          the ninth stands at her desk.
        </p>
      </section>

      <section className="era-card-section">
        <SectionHead title="The Dynasty" band={legacy.bands.dynasty} />
        <table className="ledger-table">
          <tbody>
            <FigureRow
              label="Eras Closed in the Dynasty's Account"
              value={String(legacy.erasClosedCount)}
            />
            <FigureRow
              label="Judgments of Bankruptcy Across the Century"
              value={String(legacy.judgmentsTotal)}
            />
            <FigureRow
              label="Falls the Firm Carried On From"
              value={String(legacy.fallsSurvived)}
            />
            <FigureRow
              label="Books a Judgment Closed, Begun Again"
              value={String(legacy.booksClosedByJudgment)}
            />
          </tbody>
        </table>
      </section>

      <section className="era-card-section">
        <SectionHead title="The Eras, Card by Card" />
        <table className="ledger-table">
          <thead>
            <tr>
              <th>Era</th>
              <th className="num">Opening Net Worth</th>
              <th className="num">Closing Net Worth</th>
              <th className="num">Realized Gains</th>
              <th className="num">Dividends</th>
              <th className="num">Client Commissions</th>
              <th className="num">Judgments</th>
            </tr>
          </thead>
          <tbody>
            {legacy.eraRecords.map((record, index) => (
              <tr key={`${record.era}-${record.closingDate}-${index}`}>
                <td>
                  Era {record.era} · {eraSpanYears(record)}
                </td>
                <td className="num">
                  {formatMoney(record.openingNetWorthCents)}
                </td>
                <td className="num">
                  {formatMoney(record.closingNetWorthCents)}
                </td>
                <td className="num">
                  {formatSignedMoney(record.realizedGainsCents)}
                </td>
                <td className="num">
                  {formatMoney(record.dividendsReceivedCents)}
                </td>
                <td className="num">
                  {formatMoney(record.clientCommissionsEarnedCents)}
                </td>
                <td className="num">{record.judgmentsInEra}</td>
              </tr>
            ))}
            <tr>
              <td>
                <strong>The Century</strong>
              </td>
              <td className="num">
                <strong>{formatMoney(legacy.openingNetWorthCents)}</strong>
              </td>
              <td className="num">
                <strong>{formatMoney(legacy.closingNetWorthCents)}</strong>
              </td>
              <td className="num">
                <strong>{formatSignedMoney(legacy.realizedGainsCents)}</strong>
              </td>
              <td className="num">
                <strong>{formatMoney(legacy.dividendsReceivedCents)}</strong>
              </td>
              <td className="num">
                <strong>
                  {formatMoney(legacy.clientCommissionsEarnedCents)}
                </strong>
              </td>
              <td className="num">
                <strong>{legacy.judgmentsTotal}</strong>
              </td>
            </tr>
          </tbody>
        </table>
      </section>

      <section className="era-card-section">
        <SectionHead title="The Venture Book at the Close" />
        <table className="ledger-table">
          <tbody>
            <FigureRow
              label="Venture Fees Collected Across the Century"
              value={formatMoney(legacy.ventureFeesCollectedCents)}
              tone={legacy.ventureFeesCollectedCents > 0 ? "up" : null}
            />
            <FigureRow
              label="Venture Outcomes Settled Across the Century"
              value={formatMoney(legacy.ventureOutcomesSettledCents)}
              tone={legacy.ventureOutcomesSettledCents > 0 ? "up" : null}
            />
          </tbody>
        </table>
        {legacy.ventureStandings.length === 0 ? (
          <p className="era-note">
            The venture book stands empty at the close.
          </p>
        ) : (
          <table className="ledger-table">
            <tbody>
              {legacy.ventureStandings.map((standing) => (
                <tr key={standing.ventureID}>
                  <td>{standing.title}</td>
                  <td>{standing.standingLine}</td>
                </tr>
              ))}
            </tbody>
          </table>
        )}
      </section>

      <section className="era-card-section">
        <SectionHead title="The Assistant, at the Close" />
        {ASSISTANT_CLOSING_WORD.map((paragraph, index) => (
          <p className="era-note" key={index}>
            {paragraph}
          </p>
        ))}
      </section>

      <p className="era-sources">
        Sources: the century's figures stand from the nine era cards,
        frozen as each era closed, and from the firm's own books — the
        cash journal, the Client Book, and the Venture Ledger. Prices
        stand from the nine packs of the Invented Century,{" "}
        {data.pack.packID} standing for the chained set.
      </p>
    </div>
  );
};

export const EraReviewModal: React.FC<EraReviewModalProps> = ({
  data,
  state,
  drawerOpen,
  onAdvanceCalendar,
  onChangeStepMode,
  onOpenEncyclopedia,
  onClose,
}) => {
  const records = state.eraCloseRecords ?? [];
  const legacy = computeLegacyReport(data, state);
  const standingRecord = computeEraClose(data, state, {
    era: state.eraBaseline.era,
    closingDate: state.currentDate,
    closedByJudgment: false,
    judgmentDate: null,
  });

  type View = { id: string; label: string };
  const views: View[] = [];
  if (legacy) views.push({ id: "legacy", label: "The Legacy Report" });
  records.forEach((record, index) => {
    const sameEraCount = records
      .slice(0, index + 1)
      .filter((r) => r.era === record.era).length;
    const duplicated =
      records.filter((r) => r.era === record.era).length > 1;
    views.push({
      id: `era-${index}`,
      label: `Era ${record.era} · ${eraSpanYears(record)}${duplicated ? ` · Book ${sameEraCount}` : ""}`,
    });
  });
  views.push({
    id: "standing",
    label: `Era ${standingRecord.era} So Far`,
  });

  const defaultViewId = legacy
    ? "legacy"
    : records.length > 0
      ? `era-${records.length - 1}`
      : "standing";
  const [selected, setSelected] = useState<string>(defaultViewId);
  const activeView = views.some((v) => v.id === selected)
    ? selected
    : defaultViewId;

  return (
    <DeskFolioShell
      title="The Era Report Cards"
      subtitle={`${state.firmName} · The Eras as They Closed, and the Century at Its Close`}
      titleId="era-review-title"
      state={state}
      drawerOpen={drawerOpen}
      onAdvanceCalendar={onAdvanceCalendar}
      onChangeStepMode={onChangeStepMode}
      onOpenEncyclopedia={onOpenEncyclopedia}
      onClose={onClose}
    >
      <div className="tab-strip" role="tablist">
        {views.map((view) => (
          <button
            key={view.id}
            type="button"
            role="tab"
            aria-selected={activeView === view.id}
            className={`tab-btn ${activeView === view.id ? "active" : ""}`}
            onClick={() => setSelected(view.id)}
          >
            {view.label}
          </button>
        ))}
      </div>

      {activeView === "legacy" && legacy ? (
        <LegacyView data={data} state={state} legacy={legacy} />
      ) : activeView === "standing" ? (
        <EraCardView
          data={data}
          state={state}
          record={standingRecord}
          live
        />
      ) : (
        (() => {
          const index = Number(activeView.replace("era-", ""));
          const record = records[index] ?? standingRecord;
          return (
            <EraCardView
              data={data}
              state={state}
              record={record}
              live={false}
            />
          );
        })()
      )}
    </DeskFolioShell>
  );
};
