import { useState } from "react";
import {
  CHARACTER_AGE_OPTIONS,
  CHARACTER_BACKGROUNDS,
  CHARACTER_GENDERS,
  CHARACTER_HAIR_COLORS,
  CHARACTER_HAIR_STYLES,
  CHARACTER_OUTFITS,
  CHARACTER_PRESETS,
  appearanceForCharacter,
  presetForCharacter,
  randomizeCharacterLook,
  randomizeCharacterName,
} from "../engine/characters";
import type {
  CharacterCustomization,
  OfficeCharacter,
} from "../engine/types";
import { BrokerPortrait } from "./BrokerPortrait";

/**
 * The character design page's one creator (Step 13 — Character
 * Life; Decisions 15, 35, 36, 38(b), 48), shared by the founding
 * page (both figures) and the changeover's design page. Every
 * option stands open to every character: nothing is era-locked
 * and nothing is gender-locked. The summary panel under the
 * portrait carries the role's heading and nothing else — no
 * name, gender, background, or age printed as a label (Decision
 * 36); those stand as the player's choices in the options
 * themselves.
 *
 * In its continuing form (a head broker mid-tenure at an era
 * turn) the page offers hair and outfit only, with the fixed
 * list named on the page itself (Decision 38(b)).
 */
export function CharacterCreator(props: {
  roleLabel: "Head Broker" | "Assistant";
  value: CharacterCustomization;
  onChange: (next: CharacterCustomization) => void;
  /** The seed the Randomize buttons deal under: the same seed deals the same people on every run. */
  seedKey: string;
  /** The year the portrait's age is read at (the tenure's opening year at a creation; the standing year at a changeover). */
  portraitYear: number;
  tenureStartYear: number;
  /** True where this page is the family descendant offer of Decision 48, named on the page. */
  descendantOffer?: boolean;
  /** The continuing-broker form: hair and outfit only. */
  continuing?: boolean;
}) {
  const { value, onChange } = props;
  const [randomizeCount, setRandomizeCount] = useState(0);
  const character: OfficeCharacter = {
    role: props.roleLabel === "Head Broker" ? "headBroker" : "assistant",
    customization: value,
    tenureStartYear: props.tenureStartYear,
  };
  const appearance = appearanceForCharacter(character, props.portraitYear);
  const standingPreset = presetForCharacter(value);

  const pillRow = (
    label: string,
    options: readonly string[],
    current: string,
    apply: (option: string) => void
  ) => (
    <div>
      <p className="text-[11px] font-semibold uppercase tracking-[0.14em] text-[#6B5B2E]">
        {label}
      </p>
      <div
        className="mt-1.5 flex flex-wrap gap-1.5"
        role="group"
        aria-label={label}
      >
        {options.map((option) => (
          <button
            key={option}
            type="button"
            aria-pressed={current === option}
            onClick={() => apply(option)}
            className={`rounded-full border px-3 py-1 text-xs font-semibold transition ${
              current === option
                ? "border-[#121758] bg-[#121758] text-[#F7EFDA]"
                : "border-[#C9B98A] bg-white/70 text-[#121758] hover:border-[#121758]"
            }`}
          >
            {option}
          </button>
        ))}
      </div>
    </div>
  );

  return (
    <div className="flex flex-col gap-4">
      <div className="flex flex-col items-center gap-2">
        <div className="overflow-hidden rounded-t-[72px] rounded-b-2xl border border-[#C9B98A] bg-[#EFE6CE] shadow-inner">
          <BrokerPortrait appearance={appearance} size={132} />
        </div>
        {/* The summary panel (Decision 36): the role's heading and nothing else. */}
        <p className="font-serif text-base font-bold text-[#121758]">
          {props.roleLabel}
        </p>
        {props.descendantOffer ? (
          <p className="max-w-[260px] text-center text-xs leading-relaxed text-[#5A4A22]">
            The first offer is family: a younger member of the retiring
            head broker&apos;s own family, carrying the family name.
            Take the offer as it stands, change any part of it, or
            deal a new look — the choice is yours entire.
          </p>
        ) : null}
      </div>

      {props.continuing ? (
        <>
          <p className="text-xs leading-relaxed text-[#5A4A22]">
            A head broker mid-tenure may change hair and outfit at an
            era turn. The rest of the person — name, age, and the
            look itself — stands as founded for the whole tenure
            (Decision 38).
          </p>
          {pillRow("Hair Style", CHARACTER_HAIR_STYLES, value.hairStyle, (option) =>
            onChange({ ...value, hairStyle: option })
          )}
          {pillRow("Outfit", CHARACTER_OUTFITS, value.outfit, (option) =>
            onChange({ ...value, outfit: option })
          )}
        </>
      ) : (
        <>
          <div>
            <label
              className="text-[11px] font-semibold uppercase tracking-[0.14em] text-[#6B5B2E]"
              htmlFor={`character-name-${props.roleLabel}`}
            >
              Name
            </label>
            <div className="mt-1.5 flex gap-2">
              <input
                id={`character-name-${props.roleLabel}`}
                type="text"
                value={value.displayName}
                onChange={(event) =>
                  onChange({ ...value, displayName: event.target.value })
                }
                className="min-w-0 flex-1 rounded-lg border border-[#C9B98A] bg-white/80 px-3 py-1.5 text-sm font-semibold text-[#121758]"
              />
              <button
                type="button"
                onClick={() => {
                  const next = randomizeCount + 1;
                  setRandomizeCount(next);
                  onChange(
                    randomizeCharacterName(
                      `${props.seedKey}|name|${next}`,
                      value
                    )
                  );
                }}
                className="shrink-0 rounded-lg border border-[#121758] px-3 py-1.5 text-xs font-bold text-[#121758] transition hover:bg-[#121758] hover:text-[#F7EFDA]"
              >
                Randomize Name
              </button>
            </div>
          </div>

          <div>
            <p className="text-[11px] font-semibold uppercase tracking-[0.14em] text-[#6B5B2E]">
              Portraits
            </p>
            <div
              className="mt-1.5 flex flex-wrap gap-1.5"
              role="group"
              aria-label="Portraits"
            >
              {CHARACTER_PRESETS.map((preset) => {
                const standing = preset === standingPreset;
                return (
                  <button
                    key={preset.description}
                    type="button"
                    aria-pressed={standing}
                    aria-label={preset.description}
                    title={preset.description}
                    onClick={() =>
                      onChange({
                        ...value,
                        gender: preset.gender,
                        ethnicBackground: preset.ethnicBackground,
                        hairStyle: preset.defaultHairStyle,
                        hairColor: preset.defaultHairColor,
                        outfit: preset.defaultOutfit,
                      })
                    }
                    className={`overflow-hidden rounded-t-[36px] rounded-b-lg border-2 ${
                      standing
                        ? "border-[#121758]"
                        : "border-[#C9B98A] hover:border-[#121758]"
                    } bg-[#EFE6CE]`}
                  >
                    <BrokerPortrait appearance={preset.appearance} size={52} />
                  </button>
                );
              })}
            </div>
          </div>

          {pillRow(
            "Gender",
            CHARACTER_GENDERS.map((g) => g.label),
            CHARACTER_GENDERS.find((g) => g.value === value.gender)?.label ??
              "",
            (option) => {
              const picked = CHARACTER_GENDERS.find((g) => g.label === option);
              if (picked) onChange({ ...value, gender: picked.value });
            }
          )}
          {pillRow(
            "Background",
            CHARACTER_BACKGROUNDS,
            value.ethnicBackground,
            (option) => onChange({ ...value, ethnicBackground: option })
          )}
          {pillRow("Hair Style", CHARACTER_HAIR_STYLES, value.hairStyle, (option) =>
            onChange({ ...value, hairStyle: option })
          )}
          {pillRow("Hair Color", CHARACTER_HAIR_COLORS, value.hairColor, (option) =>
            onChange({ ...value, hairColor: option })
          )}
          {pillRow(
            "Age",
            CHARACTER_AGE_OPTIONS.map((a) => a.label),
            CHARACTER_AGE_OPTIONS.find((a) => a.years === value.ageYears)
              ?.label ?? "",
            (option) => {
              const picked = CHARACTER_AGE_OPTIONS.find(
                (a) => a.label === option
              );
              if (picked) onChange({ ...value, ageYears: picked.years });
            }
          )}
          {pillRow("Outfit", CHARACTER_OUTFITS, value.outfit, (option) =>
            onChange({ ...value, outfit: option })
          )}

          <button
            type="button"
            onClick={() => {
              const next = randomizeCount + 1;
              setRandomizeCount(next);
              onChange(
                randomizeCharacterLook(`${props.seedKey}|look|${next}`, value)
              );
            }}
            className="rounded-lg border border-[#121758] px-3 py-2 text-xs font-bold text-[#121758] transition hover:bg-[#121758] hover:text-[#F7EFDA]"
          >
            Randomize Look
          </button>
        </>
      )}
    </div>
  );
}
