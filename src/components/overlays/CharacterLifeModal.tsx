import { useEffect, useState } from "react";
import {
  appearanceForCharacter,
  assistantRoleTitleForYear,
  characterAgeInYear,
  confirmCharacterChangeover,
} from "../../engine/characters";
import type {
  CharacterCustomization,
  GameState,
} from "../../engine/types";
import { BrokerPortrait } from "../BrokerPortrait";
import { CharacterCreator } from "../CharacterCreator";
import { useDialogFocus } from "../useDialogFocus";

/**
 * The character life folio (Step 13 — Character Life; Decisions
 * 39, 46, 47, 48): the era turn's celebration and design page,
 * and — opened from the office in quieter weeks — the dynasty
 * wall and the assistant line.
 *
 * The celebration carries no creation controls (Decision 47):
 * the departed are honored, and the single forward step opens
 * the design page, where the new assistant is customized in
 * full and the head broker's seat is settled — a successor in
 * full where the broker retired (the family descendant offered
 * first, Decision 48), hair and outfit only where the broker
 * serves on (Decision 38(b)). Confirming seats the page's
 * people and clears the changeover standing.
 */
export function CharacterLifeModal(props: {
  state: GameState;
  onConfirm: (next: GameState) => void;
  onClose: () => void;
}) {
  const dialogRef = useDialogFocus<HTMLDivElement>();
  const { state } = props;
  const life = state.characters;
  const pending = life?.pendingChangeover ?? null;
  const [page, setPage] = useState<"celebration" | "design">(
    pending ? "celebration" : "design"
  );
  const [assistantDraft, setAssistantDraft] =
    useState<CharacterCustomization | null>(null);
  const [brokerDraft, setBrokerDraft] =
    useState<CharacterCustomization | null>(null);
  const [continuingLook, setContinuingLook] = useState<{
    hairStyle: string;
    outfit: string;
  } | null>(null);

  useEffect(() => {
    if (!life) return;
    setAssistantDraft({ ...life.assistant.customization });
    setBrokerDraft({ ...life.headBroker.customization });
    setContinuingLook({
      hairStyle: life.headBroker.customization.hairStyle,
      outfit: life.headBroker.customization.outfit,
    });
  }, [life]);

  if (!life) return null;
  const year = Number(state.currentDate.slice(0, 4)) || 1926;
  const departedBroker = pending?.brokerRetired
    ? life.retiredBrokers[life.retiredBrokers.length - 1]
    : null;

  const confirm = () => {
    if (!assistantDraft) return;
    if (pending) {
      const nextLife = confirmCharacterChangeover(life, {
        assistant: assistantDraft,
        headBroker: pending.brokerRetired
          ? (brokerDraft ?? undefined)
          : undefined,
        continuingBrokerLook: pending.brokerRetired
          ? undefined
          : (continuingLook ?? undefined),
      });
      props.onConfirm({ ...state, characters: nextLife });
    } else {
      // The quiet-weeks opening: the design page stands open on
      // the standing people for a look at the wall and the line;
      // nothing is reseated from here — people change only at a
      // founding and at an era turn.
      props.onClose();
    }
  };

  return (
    <div
      ref={dialogRef}
      tabIndex={-1}
      className="fixed inset-0 z-50 flex items-center justify-center bg-[#121758]/70 p-4"
      role="dialog"
      aria-modal="true"
      aria-label={
        pending ? "The Changeover of the House" : "The People of the House"
      }
    >
      <div className="max-h-[92vh] w-full max-w-3xl overflow-y-auto rounded-2xl border border-[#C9B98A] bg-[#F7EFDA] p-6 shadow-2xl">
        {pending && page === "celebration" ? (
          <div className="flex flex-col gap-5">
            <header>
              <p className="text-[11px] font-semibold uppercase tracking-[0.18em] text-[#6B5B2E]">
                Era {pending.closedEra} Closes · Era {pending.openedEra} Opens
              </p>
              <h2 className="mt-1 font-serif text-2xl font-bold text-[#121758]">
                The Changeover of the House
              </h2>
            </header>

            {pending.departureHeading ? (
              <section aria-label="The assistant's departure">
                <h3 className="font-serif text-lg font-bold text-[#121758]">
                  {pending.departureHeading}
                </h3>
                <p className="mt-1 text-sm leading-relaxed text-[#33324A]">
                  {pending.departedAssistantName}{" "}
                  {pending.departureReason}. The house thanks her for
                  every morning of Era {pending.closedEra}, and wishes
                  her joy in the road she has chosen.
                </p>
              </section>
            ) : (
              <section aria-label="The assistant's departure">
                <p className="text-sm leading-relaxed text-[#33324A]">
                  {pending.departedAssistantName}{" "}
                  {pending.departureReason}. The house thanks her for
                  every morning of Era {pending.closedEra}, and wishes
                  her joy in the road she has chosen.
                </p>
              </section>
            )}

            {departedBroker ? (
              <section aria-label="The head broker's retirement">
                <h3 className="font-serif text-lg font-bold text-[#121758]">
                  A Retirement, With Honors
                </h3>
                <div className="mt-2 flex items-start gap-4">
                  <div className="overflow-hidden rounded-t-[48px] rounded-b-xl border border-[#C9B98A] bg-[#EFE6CE]">
                    <BrokerPortrait
                      appearance={appearanceForCharacter(
                        departedBroker,
                        year - 1
                      )}
                      size={88}
                    />
                  </div>
                  <p className="text-sm leading-relaxed text-[#33324A]">
                    {departedBroker.customization.displayName} retires at
                    the close of Era {pending.closedEra}, at{" "}
                    {characterAgeInYear(departedBroker, year - 1)}, with
                    the thanks of the house entire. The portrait joins
                    the wall of the dynasty, where it stands for as long
                    as the firm stands.
                  </p>
                </div>
              </section>
            ) : null}

            <section aria-label="The new assistant's arrival">
              <h3 className="font-serif text-lg font-bold text-[#121758]">
                {pending.arrivalHeading}
              </h3>
              <p className="mt-1 text-sm leading-relaxed text-[#33324A]">
                A new assistant takes the desk for Era {pending.openedEra}
                : {life.assistant.customization.displayName},{" "}
                {assistantRoleTitleForYear(year)}. On the design page
                you will meet her properly and make her your own.
              </p>
            </section>

            <div className="flex justify-end">
              <button
                type="button"
                onClick={() => setPage("design")}
                className="rounded-lg bg-[#121758] px-5 py-2.5 text-sm font-bold text-[#F7EFDA] transition hover:bg-[#1B226E]"
              >
                To The Character Design Page
              </button>
            </div>
          </div>
        ) : (
          <div className="flex flex-col gap-6">
            <header className="flex items-start justify-between gap-4">
              <div>
                <p className="text-[11px] font-semibold uppercase tracking-[0.18em] text-[#6B5B2E]">
                  {pending
                    ? `Era ${pending.openedEra} Opens`
                    : "The Standing People"}
                </p>
                <h2 className="mt-1 font-serif text-2xl font-bold text-[#121758]">
                  {pending
                    ? "The Character Design Page"
                    : "The People of the House"}
                </h2>
              </div>
              {!pending ? (
                <button
                  type="button"
                  onClick={props.onClose}
                  className="rounded-lg border border-[#121758] px-4 py-2 text-sm font-bold text-[#121758] transition hover:bg-[#121758] hover:text-[#F7EFDA]"
                >
                  Close
                </button>
              ) : null}
            </header>

            <div className="grid gap-6 md:grid-cols-2">
              <section
                aria-label={
                  pending ? "Design the assistant" : "The standing assistant"
                }
                className="rounded-xl border border-[#C9B98A] bg-white/50 p-4"
              >
                {pending && assistantDraft ? (
                  <CharacterCreator
                    roleLabel="Assistant"
                    value={assistantDraft}
                    onChange={setAssistantDraft}
                    seedKey={`${state.firmName}|changeover|era-${pending?.openedEra ?? life.assistant.tenureStartYear}|assistant`}
                    portraitYear={year}
                    tenureStartYear={life.assistant.tenureStartYear}
                  />
                ) : !pending ? (
                  // The quiet-weeks opening stands for a look,
                  // as the head broker's panel beside it states:
                  // the assistant's standing portrait and the
                  // rule, with no creator offered whose work the
                  // page could not keep (bug sweep, Dec 28,
                  // 2026 — the creator formerly stood live here,
                  // and its edits were silently discarded at
                  // the Close).
                  <div className="flex flex-col items-center gap-2">
                    <div className="overflow-hidden rounded-t-[72px] rounded-b-2xl border border-[#C9B98A] bg-[#EFE6CE]">
                      <BrokerPortrait
                        appearance={appearanceForCharacter(
                          life.assistant,
                          year
                        )}
                        size={132}
                      />
                    </div>
                    <p className="font-serif text-base font-bold text-[#121758]">
                      Assistant
                    </p>
                    <p className="text-center text-xs leading-relaxed text-[#5A4A22]">
                      {life.assistant.customization.displayName},{" "}
                      {assistantRoleTitleForYear(year)},{" "}
                      {characterAgeInYear(life.assistant, year)}, in the
                      tenure that began in{" "}
                      {life.assistant.tenureStartYear}. The look changes
                      at a founding and at an era turn, and nowhere else.
                    </p>
                  </div>
                ) : null}
              </section>

              {pending?.brokerRetired && brokerDraft ? (
                <section
                  aria-label="Design the new head broker"
                  className="rounded-xl border border-[#C9B98A] bg-white/50 p-4"
                >
                  <CharacterCreator
                    roleLabel="Head Broker"
                    value={brokerDraft}
                    onChange={setBrokerDraft}
                    seedKey={`${state.firmName}|changeover|era-${pending.openedEra}|head-broker`}
                    portraitYear={year}
                    tenureStartYear={life.headBroker.tenureStartYear}
                    descendantOffer={pending.descendantOffered}
                  />
                </section>
              ) : pending && continuingLook ? (
                <section
                  aria-label="The head broker serves on"
                  className="rounded-xl border border-[#C9B98A] bg-white/50 p-4"
                >
                  <CharacterCreator
                    roleLabel="Head Broker"
                    value={{
                      ...life.headBroker.customization,
                      hairStyle: continuingLook.hairStyle,
                      outfit: continuingLook.outfit,
                    }}
                    onChange={(next) =>
                      setContinuingLook({
                        hairStyle: next.hairStyle,
                        outfit: next.outfit,
                      })
                    }
                    seedKey={`${state.firmName}|changeover|era-${pending.openedEra}|head-broker`}
                    portraitYear={year}
                    tenureStartYear={life.headBroker.tenureStartYear}
                    continuing
                  />
                </section>
              ) : (
                <section
                  aria-label="The standing head broker"
                  className="rounded-xl border border-[#C9B98A] bg-white/50 p-4"
                >
                  <div className="flex flex-col items-center gap-2">
                    <div className="overflow-hidden rounded-t-[72px] rounded-b-2xl border border-[#C9B98A] bg-[#EFE6CE]">
                      <BrokerPortrait
                        appearance={appearanceForCharacter(
                          life.headBroker,
                          year
                        )}
                        size={132}
                      />
                    </div>
                    <p className="font-serif text-base font-bold text-[#121758]">
                      Head Broker
                    </p>
                    <p className="text-center text-xs leading-relaxed text-[#5A4A22]">
                      {life.headBroker.customization.displayName},{" "}
                      {characterAgeInYear(life.headBroker, year)}, in the
                      tenure that began in{" "}
                      {life.headBroker.tenureStartYear}. The look changes
                      at a founding and at an era turn, and nowhere else.
                    </p>
                  </div>
                </section>
              )}
            </div>

            {/* The dynasty wall (Decision 46): the player's actual head brokers, generation by generation. */}
            <section aria-label="The dynasty wall">
              <h3 className="font-serif text-lg font-bold text-[#121758]">
                The Wall of the House
              </h3>
              {life.retiredBrokers.length === 0 ? (
                <p className="mt-1 text-sm leading-relaxed text-[#33324A]">
                  No head broker has retired yet. The first portrait joins
                  this wall at the first retirement, and the wall keeps
                  every generation of the house from there on.
                </p>
              ) : (
                <div className="mt-2 flex flex-wrap gap-4">
                  {life.retiredBrokers.map((broker, index) => (
                    <figure
                      key={`${broker.customization.displayName}-${index}`}
                      className="flex w-[104px] flex-col items-center gap-1"
                    >
                      <div className="overflow-hidden rounded-t-[40px] rounded-b-lg border border-[#C9B98A] bg-[#EFE6CE]">
                        <BrokerPortrait
                          appearance={appearanceForCharacter(
                            broker,
                            // The year the tenure closed: the next
                            // generation's opening year, the standing
                            // head broker's for the latest of the line.
                            life.retiredBrokers[index + 1]
                              ?.tenureStartYear ??
                              life.headBroker.tenureStartYear
                          )}
                          size={80}
                        />
                      </div>
                      <figcaption className="text-center text-[11px] font-semibold leading-tight text-[#33324A]">
                        {broker.customization.displayName}
                        <br />
                        <span className="font-normal text-[#6B5B2E]">
                          From {broker.tenureStartYear}
                        </span>
                      </figcaption>
                    </figure>
                  ))}
                  <figure className="flex w-[104px] flex-col items-center gap-1">
                    <div className="overflow-hidden rounded-t-[40px] rounded-b-lg border-2 border-[#121758] bg-[#EFE6CE]">
                      <BrokerPortrait
                        appearance={appearanceForCharacter(
                          life.headBroker,
                          year
                        )}
                        size={80}
                      />
                    </div>
                    <figcaption className="text-center text-[11px] font-semibold leading-tight text-[#33324A]">
                      {life.headBroker.customization.displayName}
                      <br />
                      <span className="font-normal text-[#6B5B2E]">
                        Standing
                      </span>
                    </figcaption>
                  </figure>
                </div>
              )}
            </section>

            {/* The assistant line: nine desks across the century, eight farewells and the ninth standing. */}
            <section aria-label="The assistant line">
              <h3 className="font-serif text-lg font-bold text-[#121758]">
                The Assistant Line
              </h3>
              {life.departedAssistants.length === 0 ? (
                <p className="mt-1 text-sm leading-relaxed text-[#33324A]">
                  {life.assistant.customization.displayName} keeps the
                  desk, the first of the line. A new assistant takes the
                  desk at every era turn, and each farewell stands
                  recorded here.
                </p>
              ) : (
                <ul className="mt-1 flex flex-col gap-1.5 text-sm leading-relaxed text-[#33324A]">
                  {life.departedAssistants.map((record) => (
                    <li key={`${record.closedEra}-${record.departedName}`}>
                      <strong>{record.departedName}</strong> —{" "}
                      {record.reason} (close of Era {record.closedEra});
                      succeeded by {record.successorName}.
                    </li>
                  ))}
                  <li>
                    <strong>
                      {life.assistant.customization.displayName}
                    </strong>{" "}
                    keeps the desk now,{" "}
                    {assistantRoleTitleForYear(year)}.
                  </li>
                </ul>
              )}
            </section>

            {pending ? (
              <div className="flex justify-end">
                <button
                  type="button"
                  onClick={confirm}
                  className="rounded-lg bg-[#121758] px-5 py-2.5 text-sm font-bold text-[#F7EFDA] transition hover:bg-[#1B226E]"
                >
                  Seat The New People
                </button>
              </div>
            ) : null}
          </div>
        )}
      </div>
    </div>
  );
}
