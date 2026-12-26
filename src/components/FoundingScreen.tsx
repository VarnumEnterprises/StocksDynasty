import React, { useState } from "react";
import {
  ASSISTANTS,
  DEFAULT_BROKER_APPEARANCE,
  TIER_CONFIG,
} from "../engine/marketEngine";
import { formatMoney } from "../engine/formatting";
import type {
  AssistantId,
  BrokerAppearance,
  DataSetId,
  StartingTier,
} from "../engine/types";
import { BrokerPortrait } from "./BrokerPortrait";

interface FoundingScreenProps {
  onBack: () => void;
  onFoundFirm: (config: {
    firmName: string;
    tier: StartingTier;
    broker: BrokerAppearance;
    assistantId: AssistantId;
    dataSetId: DataSetId;
    rivalCount: number;
  }) => void;
}

const SKIN_OPTIONS: Array<{ value: BrokerAppearance["skinTone"]; label: string }> = [
  { value: "ivory", label: "Ivory" },
  { value: "warm", label: "Warm" },
  { value: "bronze", label: "Bronze" },
  { value: "deep", label: "Deep" },
];

const HAIR_STYLE_OPTIONS: Array<{
  value: BrokerAppearance["hairStyle"];
  label: string;
}> = [
  { value: "parted", label: "Side Part" },
  { value: "slick", label: "Slick Back" },
  { value: "bob", label: "1920s Bob" },
  { value: "waves", label: "Finger Waves" },
];

const HAIR_COLOR_OPTIONS: Array<{
  value: BrokerAppearance["hairColor"];
  label: string;
}> = [
  { value: "espresso", label: "Espresso" },
  { value: "chestnut", label: "Chestnut" },
  { value: "silver", label: "Silver" },
  { value: "raven", label: "Raven" },
];

const SUIT_OPTIONS: Array<{ value: BrokerAppearance["suitColor"]; label: string }> = [
  { value: "navy", label: "Navy" },
  { value: "charcoal", label: "Charcoal" },
  { value: "forest", label: "Forest" },
];

const EYEWEAR_OPTIONS: Array<{ value: BrokerAppearance["eyewear"]; label: string }> = [
  { value: "none", label: "None" },
  { value: "round", label: "Round Brass" },
  { value: "pince", label: "Pince-Nez" },
];

const ACCENT_OPTIONS: Array<{ value: BrokerAppearance["accent"]; label: string }> = [
  { value: "mustache", label: "Mustache" },
  { value: "bowtie", label: "Bow Tie" },
  { value: "cravat", label: "Silk Cravat" },
  { value: "pearl", label: "Pearl Strand" },
];

export const FoundingScreen: React.FC<FoundingScreenProps> = ({
  onBack,
  onFoundFirm,
}) => {
  const [firmName, setFirmName] = useState("Varnum & Company");
  const [tier, setTier] = useState<StartingTier>("Standard");
  const [broker, setBroker] = useState<BrokerAppearance>(
    DEFAULT_BROKER_APPEARANCE
  );
  const [assistantId, setAssistantId] = useState<AssistantId>("mabel");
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

  const handleSubmit = (event: React.FormEvent) => {
    event.preventDefault();
    onFoundFirm({
      firmName: firmName.trim() || "Varnum & Company",
      tier,
      broker,
      assistantId,
      dataSetId,
      rivalCount,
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

          {/* Column 2: Modular Head Broker Appearance */}
          <section className="founding-panel" aria-labelledby="panel-broker">
            <h2 id="panel-broker">Head Broker Portrait</h2>

            <div className="broker-preview-row">
              <div style={{ flexShrink: 0 }}>
                <BrokerPortrait
                  appearance={broker}
                  size={96}
                  label="Live Head Broker Portrait Preview"
                />
              </div>
              <div className="broker-preview-meta">
                <strong>Managing Partner</strong>
                Your portrait choices travel directly into the live 1926 office
                and react to market turning points.
              </div>
            </div>

            <div>
              <span className="field-label">Complexion</span>
              <div className="pill-group">
                {SKIN_OPTIONS.map((opt) => (
                  <button
                    key={opt.value}
                    type="button"
                    className={`pill-btn ${broker.skinTone === opt.value ? "active" : ""}`}
                    onClick={() =>
                      setBroker((prev) => ({ ...prev, skinTone: opt.value }))
                    }
                  >
                    {opt.label}
                  </button>
                ))}
              </div>
            </div>

            <div>
              <span className="field-label">Hair Style</span>
              <div className="pill-group">
                {HAIR_STYLE_OPTIONS.map((opt) => (
                  <button
                    key={opt.value}
                    type="button"
                    className={`pill-btn ${broker.hairStyle === opt.value ? "active" : ""}`}
                    onClick={() =>
                      setBroker((prev) => ({ ...prev, hairStyle: opt.value }))
                    }
                  >
                    {opt.label}
                  </button>
                ))}
              </div>
            </div>

            <div>
              <span className="field-label">Hair Color</span>
              <div className="pill-group">
                {HAIR_COLOR_OPTIONS.map((opt) => (
                  <button
                    key={opt.value}
                    type="button"
                    className={`pill-btn ${broker.hairColor === opt.value ? "active" : ""}`}
                    onClick={() =>
                      setBroker((prev) => ({ ...prev, hairColor: opt.value }))
                    }
                  >
                    {opt.label}
                  </button>
                ))}
              </div>
            </div>

            <div>
              <span className="field-label">Suit Tailoring</span>
              <div className="pill-group">
                {SUIT_OPTIONS.map((opt) => (
                  <button
                    key={opt.value}
                    type="button"
                    className={`pill-btn ${broker.suitColor === opt.value ? "active" : ""}`}
                    onClick={() =>
                      setBroker((prev) => ({ ...prev, suitColor: opt.value }))
                    }
                  >
                    {opt.label}
                  </button>
                ))}
              </div>
            </div>

            <div>
              <span className="field-label">Eyewear</span>
              <div className="pill-group">
                {EYEWEAR_OPTIONS.map((opt) => (
                  <button
                    key={opt.value}
                    type="button"
                    className={`pill-btn ${broker.eyewear === opt.value ? "active" : ""}`}
                    onClick={() =>
                      setBroker((prev) => ({ ...prev, eyewear: opt.value }))
                    }
                  >
                    {opt.label}
                  </button>
                ))}
              </div>
            </div>

            <div>
              <span className="field-label">Period Detail</span>
              <div className="pill-group">
                {ACCENT_OPTIONS.map((opt) => (
                  <button
                    key={opt.value}
                    type="button"
                    className={`pill-btn ${broker.accent === opt.value ? "active" : ""}`}
                    onClick={() =>
                      setBroker((prev) => ({ ...prev, accent: opt.value }))
                    }
                  >
                    {opt.label}
                  </button>
                ))}
              </div>
            </div>
          </section>

          {/* Column 3: Assistant Selection */}
          <section className="founding-panel" aria-labelledby="panel-assistant">
            <h2 id="panel-assistant">First Office Assistant</h2>
            <p style={{ margin: 0, fontSize: "0.86rem", color: "#4b4a56" }}>
              Choose the clerk who will keep the quotation board, announce desk
              correspondence, and brief you through the founding era.
            </p>
            <div
              className="choice-stack"
              role="radiogroup"
              aria-label="First Office Assistant"
            >
              {(["mabel", "elias", "clara"] as AssistantId[]).map((id) => {
                const profile = ASSISTANTS[id];
                const selected = assistantId === id;
                return (
                  <button
                    key={id}
                    type="button"
                    role="radio"
                    aria-checked={selected}
                    className={`choice-card ${selected ? "selected" : ""}`}
                    onClick={() => setAssistantId(id)}
                  >
                    <div className="choice-card-top">
                      <span>{profile.fullName}</span>
                      <span style={{ fontSize: "0.78rem", color: "#6b5420" }}>
                        {profile.roleTitle}
                      </span>
                    </div>
                    <div className="choice-card-sub">{profile.tagline}</div>
                  </button>
                );
              })}
            </div>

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
