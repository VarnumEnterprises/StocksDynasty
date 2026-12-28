import React, { useState } from "react";
import { TIER_CONFIG } from "../engine/marketEngine";
import {
  CHARACTER_PRESETS,
  appearanceForCharacter,
  customizationFromPreset,
  presetForCharacter,
  seededCharacterName,
} from "../engine/characters";
import { formatMoney } from "../engine/formatting";
import type {
  AssistantId,
  BrokerAppearance,
  CharacterCustomization,
  DataSetId,
  StartingTier,
} from "../engine/types";
import { CharacterCreator } from "./CharacterCreator";

interface FoundingScreenProps {
  onBack: () => void;
  onFoundFirm: (config: {
    firmName: string;
    tier: StartingTier;
    broker: BrokerAppearance;
    assistantId: AssistantId;
    dataSetId: DataSetId;
    rivalCount: number;
    /** The created people (Step 13 — Character Life; Decisions 15, 35): the head broker and the assistant as this page created them. */
    headBroker: CharacterCustomization;
    assistant: CharacterCustomization;
  }) => void;
}

const ASSISTANT_SEATS: AssistantId[] = ["mabel", "elias", "clara"];

export const FoundingScreen: React.FC<FoundingScreenProps> = ({
  onBack,
  onFoundFirm,
}) => {
  const [firmName, setFirmName] = useState("Varnum & Company");
  const [tier, setTier] = useState<StartingTier>("Standard");
  // Both figures are created in full on this page (Step 13 —
  // Character Life; Decisions 15, 35): the head broker in the
  // creator's full form, and the assistant in the same form —
  // the assistant is no longer a choice among three fixed
  // portraits. The head broker is created before the firm is
  // named, and the name suggestions follow the broker's surname
  // (Decision 45).
  const [headBroker, setHeadBroker] = useState<CharacterCustomization>(() =>
    customizationFromPreset(
      2,
      seededCharacterName("founding|head-broker"),
      34
    )
  );
  const [assistant, setAssistant] = useState<CharacterCustomization>(() =>
    customizationFromPreset(1, seededCharacterName("founding|assistant"), 34)
  );
  // Decision 257 (Dec 24, 2026): two data sets stand at founding —
  // the Invented Century is selectable; Real World Data is named
  // and visible, not selectable, and carries "Coming soon." until
  // line 0.20.x lands the verified packs on the same chains.
  const [dataSetId] = useState<DataSetId>("invented-century");
  // Decision 23 (Step 8 — Social Books): the founding chooses the
  // street — none, or one through ten rival houses dealt from the
  // era's own register. None stands until the founder says
  // otherwise, the reference build's own default.
  const [rivalCount, setRivalCount] = useState(0);

  const brokerSurname =
    headBroker.displayName.trim().split(/\s+/).slice(-1)[0] || "";
  const firmNameSuggestions = brokerSurname
    ? [
        `${brokerSurname} & Company`,
        `${brokerSurname} Brothers`,
        `The ${brokerSurname} Exchange House`,
      ]
    : [];

  const handleSubmit = (event: React.FormEvent) => {
    event.preventDefault();
    const presetIndex = CHARACTER_PRESETS.indexOf(
      presetForCharacter(assistant)
    );
    onFoundFirm({
      firmName: firmName.trim() || "Varnum & Company",
      tier,
      broker: appearanceForCharacter(
        { role: "headBroker", customization: headBroker, tenureStartYear: 1926 },
        1926
      ),
      assistantId: ASSISTANT_SEATS[Math.max(0, presetIndex) % 3]!,
      dataSetId,
      rivalCount,
      headBroker,
      assistant,
    });
  };

  return (
    <main className="founding-screen">
      <header className="founding-header">
        <div className="founding-header-left">
          <img src="./art/logo-crown.png" alt="Stocks Dynasty Crown" />
          <h1>Firm Founding Charter · January 2, 1926</h1>
        </div>
        <button type="button" className="btn-outline" onClick={onBack}>
          Return To Title
        </button>
      </header>

      <form
        onSubmit={handleSubmit}
        style={{
          display: "flex",
          flexDirection: "column",
          flex: 1,
          minHeight: 0,
        }}
      >
        <div className="founding-grid">
          {/* Column 1: Firm Name & Starting Tier */}
          <section className="founding-panel" aria-labelledby="panel-firm">
            <h2 id="panel-firm">Firm Name And Capital Tier</h2>
            <div>
              <label htmlFor="firm-name-input" className="field-label">
                Brokerage House Name
              </label>
              <input
                id="firm-name-input"
                type="text"
                className="text-input"
                maxLength={42}
                value={firmName}
                onChange={(e) => setFirmName(e.target.value)}
                placeholder="Enter firm name"
                required
              />
              {firmNameSuggestions.length > 0 && (
                <div
                  style={{
                    display: "flex",
                    flexWrap: "wrap",
                    gap: 6,
                    marginTop: 8,
                  }}
                >
                  {firmNameSuggestions.map((suggestion) => (
                    <button
                      key={suggestion}
                      type="button"
                      className="pill-btn"
                      onClick={() => setFirmName(suggestion)}
                    >
                      {suggestion}
                    </button>
                  ))}
                </div>
              )}
            </div>

            <div>
              <span className="field-label">Starting Tier</span>
              <div className="choice-stack" role="radiogroup" aria-label="Starting Tier">
                {(["Classroom", "Standard", "Hardcore"] as StartingTier[]).map(
                  (tierKey) => {
                    const cfg = TIER_CONFIG[tierKey];
                    const selected = tier === tierKey;
                    return (
                      <button
                        key={tierKey}
                        type="button"
                        role="radio"
                        aria-checked={selected}
                        className={`choice-card ${selected ? "selected" : ""}`}
                        onClick={() => setTier(tierKey)}
                      >
                        <div className="choice-card-top">
                          <span>{cfg.label}</span>
                          <span>{formatMoney(cfg.startingCashCents)}</span>
                        </div>
                        <div className="choice-card-sub">{cfg.subtitle}</div>
                      </button>
                    );
                  }
                )}
              </div>
            </div>

            <div>
              <span className="field-label">Choose Your Century</span>
              <div className="choice-stack" role="radiogroup" aria-label="Century Data Set">
                <button
                  type="button"
                  role="radio"
                  aria-checked={dataSetId === "invented-century"}
                  className={`choice-card ${dataSetId === "invented-century" ? "selected" : ""}`}
                >
                  <div className="choice-card-top">
                    <span>Invented Century</span>
                    <span>1926–2026</span>
                  </div>
                  <div className="choice-card-sub">
                    A century of invented companies, quotations, and headlines,
                    built in the shape of the real record.
                  </div>
                </button>
                <button
                  type="button"
                  role="radio"
                  aria-checked={false}
                  aria-disabled="true"
                  disabled
                  className="choice-card"
                >
                  <div className="choice-card-top">
                    <span>Real World Data</span>
                    <span>Coming soon.</span>
                  </div>
                  <div className="choice-card-sub">
                    The verified historical record, company by company. It
                    opens when the verified packs stand complete.
                  </div>
                </button>
              </div>
            </div>

            <div>
              <span className="field-label">The Other Houses</span>
              <div
                className="choice-stack"
                role="radiogroup"
                aria-label="Rival Houses On The Street"
              >
                <button
                  type="button"
                  role="radio"
                  aria-checked={rivalCount === 0}
                  className={`choice-card ${rivalCount === 0 ? "selected" : ""}`}
                  onClick={() => setRivalCount(0)}
                >
                  <div className="choice-card-top">
                    <span>None</span>
                    <span>An Empty Street</span>
                  </div>
                  <div className="choice-card-sub">
                    No rival houses stand on the street. Business the firm
                    turns away goes to another house, unnamed.
                  </div>
                </button>
                <div
                  style={{ display: "flex", flexWrap: "wrap", gap: 6 }}
                  role="presentation"
                >
                  {[1, 2, 3, 4, 5, 6, 7, 8, 9, 10].map((count) => (
                    <button
                      key={count}
                      type="button"
                      role="radio"
                      aria-checked={rivalCount === count}
                      className={`pill-btn ${rivalCount === count ? "active" : ""}`}
                      onClick={() => setRivalCount(count)}
                    >
                      {count}
                    </button>
                  ))}
                </div>
                {rivalCount > 0 && (
                  <div className="choice-card-sub">
                    {rivalCount === 1
                      ? "One rival house is dealt from the era register and stands on the street for the run."
                      : `${rivalCount} rival houses are dealt from the era register and stand on the street for the run.`}{" "}
                    Business the firm turns away is named to them, and the
                    street keeps the ledger of it.
                  </div>
                )}
              </div>
            </div>

            <div className="notice-box" style={{ marginBottom: 0 }}>
              <strong>Period Accounting Rules:</strong> Quotations trade in
              exact eighths (such as 42⅜) until the market moves to
              sixteenths on June 24, 1997 and to cents on January 29, 2001,
              office salary settles at $10.00 each Saturday, and Exchange
              commissions follow the schedule in force on the trade date —
              fixed until May 1, 1975, negotiated from that morning.
            </div>
          </section>

          {/* Column 2: The Head Broker, created in full (Step 13) */}
          <section className="founding-panel" aria-labelledby="panel-broker">
            <h2 id="panel-broker">Design Your Head Broker</h2>
            {/* The panel's first layer (Decision 251's audit,
                Dec 28, 2026): the assistant's panel beside it
                carried its sentence from the founding build,
                and this panel stood without one. */}
            <p style={{ margin: 0, fontSize: "0.86rem", color: "#4b4a56" }}>
              Create the head broker who will stand at the board in
              the firm&apos;s name — a full character, designed as
              fully as the assistant, and the first of the line whose
              portraits the dynasty wall will keep.
            </p>
            <CharacterCreator
              roleLabel="Head Broker"
              value={headBroker}
              onChange={setHeadBroker}
              seedKey={`${firmName}|founding|head-broker`}
              portraitYear={1926}
              tenureStartYear={1926}
            />
          </section>

          {/* Column 3: The Assistant, created in full (Step 13) */}
          <section className="founding-panel" aria-labelledby="panel-assistant">
            <h2 id="panel-assistant">Design Your Assistant</h2>
            <p style={{ margin: 0, fontSize: "0.86rem", color: "#4b4a56" }}>
              Create the assistant who will keep the books and the board,
              walk you through your first trade, and brief you through the
              founding era — a full character, designed as fully as the
              head broker.
            </p>
            <CharacterCreator
              roleLabel="Assistant"
              value={assistant}
              onChange={setAssistant}
              seedKey={`${firmName}|founding|assistant`}
              portraitYear={1926}
              tenureStartYear={1926}
            />

            <div className="notice-box" style={{ marginTop: "auto", marginBottom: 0 }}>
              <strong>The Client Book Opens With The Firm:</strong> key
              clients and a pooled book stand on the roster from day one,
              the funds of every client held in a strictly segregated
              account. Pick up the desk telephone to read the book, and
              watch the wooden desk tray for their signed buy and sell
              slips.
            </div>
          </section>
        </div>

        <footer className="founding-footer">
          <span className="founding-rule-note">
            Opening Saturday: January 2, 1926 · 8 Listed Companies On The Board
          </span>
          <button type="submit" className="btn-brass">
            Open The Office Doors
          </button>
        </footer>
      </form>
    </main>
  );
};
