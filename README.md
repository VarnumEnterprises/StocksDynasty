# Stocks Dynasty — Era 1 (1926–1936) Playable Demo

A playable vertical slice of **Stocks Dynasty** covering **Era 1 (January 2, 1926 through December 26, 1936)**, built with **strict TypeScript, PixiJS 8, React 19, and Vite**, with a macOS/PC desktop wrapper configuration in `src-tauri/`.

The demo loads the unmodified real Era 1 comparison packet JSON files (`pack-trial-era1.json`, `news-deck-trial-era1.json`, and `company-descriptions-trial.json`) and enforces strict era truth: zero future prices, zero future company listings, zero future headlines, and exact integer eighths-of-a-cent settlement math.

---

## How To Run On Mac (And Other Desktops)

### Option 1: Play Immediately In Your Mac Browser (Zero Setup)

Open the hosted Manus Webdev link in Safari, Chrome, or Firefox on macOS. No build tools or installation are required.

### Option 2: Run Locally On Mac From Source

Requires Node.js 20+ and `pnpm` (or `npm`):

```bash
pnpm install
pnpm run test      # Runs the 574-week deterministic Vitest engine suite
pnpm run dev       # Starts local server at http://localhost:3000
```

To create a standalone static production bundle in `site/`:

```bash
pnpm run build
pnpm run preview
```

### Option 3: Package As A Native macOS Desktop App (Tauri 2)

A ready-to-use Tauri 2 desktop manifest lives in `src-tauri/` (`src-tauri/tauri.conf.json`, `src-tauri/Cargo.toml`, `src-tauri/src/main.rs`). On a Mac with Rust (`rustup`) and Xcode Command Line Tools installed:

```bash
pnpm add -D @tauri-apps/cli
pnpm exec tauri build
```

This bundles `site/` directly into a native macOS `.app` and `.dmg` installer (and on Windows builds `.msi`/`.exe` installers) with zero engine royalties.

---

## What Is Built

### Core Era 1 Playable Loop
- **Official Brand Identity:** Transparent Negative Line Crown emblem (`public/art/logo-crown.png`), bundled SIL OFL 1.1 **Source Serif 4** variable font (`public/fonts/SourceSerif4-Variable.ttf`) with verified Unicode coverage for all seven eighth fractions (`⅛ ¼ ⅜ ½ ⅝ ¾ ⅞`), Stocks Dynasty Navy (`#121758`) and Brass (`#D2A636`) palette, Title Case headers, and full forms with zero contractions in public copy.
- **Title And Firm Founding Flow:** Found a new brokerage house with custom firm name, **Classroom ($25,000)**, **Standard ($14,000)**, or **Hardcore ($14,000)** starting tier, choice of **First Office Assistant** (**Mabel Finch**, **Elias Reed**, or **Clara Bell**), and a **Modular Head Broker Character Creator** (complexion, hair style, hair color, suit tailoring, eyewear, and period detail) whose live portrait travels directly into the 1926 office and reacts to market turning points.
- **Single-Screen Living PixiJS 8 Office:** Cleaned 1920s painted brokerage office (`public/art/office-era1.png`) enhanced by a PixiJS 8 WebGL/Canvas atmosphere layer featuring warm banker's lamp glow, drifting sunlit dust motes, ticker energy pulses, subtle brass hover highlights, and no scrolling columns below the scene.
- **Diegetic Wall Chalkboard (`QUOTATIONS`):** Perspective-aligned cleanly inside the painted navy slate, showing **prices only** in exact period eighths (`42⅜`, `86`, `112⅝`) with non-color directional symbols (`▲`, `▼`, `—`). Clicking any chalk row opens the Trade Slip pre-selected to that company.
- **Physical Right-Wall Calendar Clock:** Clicking the wall calendar (or pressing `Space` / `N`) is the primary way to advance time. A **Weekly / Monthly** toggle in the slim top ledger bar switches between one-Saturday turns and fast month-end stepping (`02-DATA-FORMAT.md`), which still executes every intermediate Saturday internally and pauses immediately on major pack events.
- **Strict Era Truth & Complete 574-Week Engine (`src/engine/marketEngine.ts`):**
  - 8 companies listed on Saturday, January 2, 1926; 7 additional companies appear strictly on their verified `listingDate` (1928–1934).
  - Exact integer eighths-of-a-cent accounting with single round-half-up per transaction and per cash dividend payment (`02-DATA-FORMAT.md` Specification v12).
  - All 456 cash dividends, the 1932 **Empire Grain Milling** bankruptcy delisting (`$0.00/share`), and the December 12, 1936 **Dunmore Telephone** `21:20` stock dividend (with fractional cash-in-lieu and proportional cost-basis adjustment) execute accurately.
  - Weekly `$10.00` office salary, realized and unrealized gain/loss tracking, and full cash journal.

### Extra Credit & Polish Built
- **Segregated Key Client Account (`Arthur Pendelton`):** Opens with `$8,000.00` strictly segregated from house funds. Signed dated order slips arrive on the **Wooden Desk Tray** across 1926–1934; executing them moves only client cash and holdings while paying fixed Exchange brokerage commission into the firm's ledger and raising client patience.
- **Private Underwriting Circular (`Hudson River Bridge Syndicate`):** Arrives on the Desk Tray on April 3, 1926 with a clean Subscribe (`$2,500.00`) or Pass choice, maturing on October 1, 1927 (`$2,925.00`).
- **1927 Technology Beat (`Trans-Lux Daylight Ticker Projector`):** Unlocks in the Brass Ticker Supply Catalog on January 8, 1927 (`$1,200.00`). Purchasing it visibly installs a glowing amber backlit Trans-Lux projection screen and light beam inside the live PixiJS office with real-time scrolling quotations.
- **October–November 1929 Crash Beat:** Automatically pauses the calendar on October 26, 1929 (*Panic Seizes the Exchange*), triggers an urgent Exchange bell and distant rain ambience, shifts the PixiJS office into storm lighting with slanted rain streaks and crimson rim tension, raises the *Tape Running 48 Minutes Late* warning, opens a red-masthead Special Edition Morning Paper, and shifts both the Assistant briefing and the Head Broker portrait mood.
- **Toggleable Synthesized Period Web Audio (`src/audio/periodAudio.ts`):** Pure Web Audio API brass ticker clatter, calendar sheet tear, broadsheet paper fold, wooden ink-stamp settlement thud, 1929 panic bell, and soft storm ambience — zero external sound files, toggleable at any time.
- **Save And Continue:** Automatic persistence to browser `localStorage` with firm summary and erase option on the Title Screen.
- **WCAG 2.2 AA Foundations:** Full keyboard navigation (`Tab`, `Esc`, `Space`/`N` calendar, `P` paper, `L` ledger, `T` trade, `C` tray), ARIA dialog roles and labels, non-color trend markers (`▲`/`▼`/`—`), and both OS `prefers-reduced-motion` support and an explicit **Reduced Motion** top-bar toggle.

---

## Commission Schedule And Accounting Assumptions

Because the packet leaves the exact Era 1 brokerage fee schedule to the builder (requiring transparent documentation), this demo implements the historically grounded **1924–1937 New York Stock Exchange Fixed Minimum Commission Schedule** (Constitution amendment of October 30, 1924), computed in exact integer eighths of a cent with a single round-half-up per trade and a **$1.00 minimum per order**:

| Quoted Share Price | Commission Per Share |
| --- | --- |
| Under `$10` | `$0.075` (`7½¢`) |
| `$10` to `$24⅞` | `$0.125` (`12½¢`) |
| `$25` to `$49⅞` | `$0.150` (`15¢`) |
| `$50` to `$74⅞` | `$0.175` (`17½¢`) |
| `$75` to `$99⅞` | `$0.200` (`20¢`) |
| `$100` to `$199⅞` | `$0.250` (`25¢`) |
| `$200` and above | `$0.300` (`30¢`) + `$0.05` per additional `$50` bracket |

Additional documented demo rules:
- **Weekly Office Salary:** `$10.00` settled every Saturday (both in Weekly and Monthly step modes).
- **Cost Basis On Sales:** Average proportional cost basis removed with round-half-up integer cents.
- **Insolvency:** Under **Hardcore**, net worth reaching `$0.00` or below closes the firm immediately. Under **Standard** and **Classroom**, the firm remains open while liquid securities or active syndicate capital can still cover deficits, closing only if cash turns negative with zero remaining securities or syndicate holdings.

---

## What Remains Simplified Or Deferred To Full Production

- **Modular Character Animation:** The Head Broker is rendered as a crisp modular SVG portrait reacting to market mood rather than a full multi-pose **Rive** rigged character animated inside the chair across nine eras.
- **Layered Parallax Room Art:** The painted Era 1 office uses one cleaned 1920×1080 illustration with live PixiJS lighting, particles, rain, and Trans-Lux projection layers rather than individually cut foreground/midground depth sprites.
- **Client Roster And Venture Deck:** Era 1 features one full key client (`Arthur Pendelton`, 7 dated orders) and one private syndicate circular (`Hudson River Bridge Syndicate`) to demonstrate segregated accounting cleanly without fabricating unverified multi-decade tables.
- **Local Persistence:** Saves use browser `localStorage` (`stocks_dynasty_era1_save_v1`); production desktop/Steam builds would add JSON export/import and Steam Cloud synchronization via Tauri's Rust layer.

---

## Automated Verification

Run `pnpm run test` to execute `src/engine/marketEngine.test.ts`:
1. Verifies unmodified Era 1 pack loading (15 companies, 574 unique Saturdays from `1926-01-02` to `1936-12-26`).
2. Verifies exact `02-DATA-FORMAT.md` integer eighths-of-a-cent half-up rounding for trades and cash dividends.
3. Proves strict era truth on January 2, 1926 (only 8 listed companies, zero future prices, descriptions, or news).
4. Verifies 1924–1937 fixed NYSE commission calculation and proportional cost-basis updates.
5. Traverses **all 574 Saturdays (1926–1936)** end to end, confirming dividends, strictly segregated client funds, the 1926 syndicate maturation, 1927 Trans-Lux installation, October 26, 1929 Panic pause, August 1, 1932 Empire Grain bankruptcy delisting, and December 12, 1936 Dunmore Telephone `21:20` stock dividend.
6. Proves exact accounting equivalence between Weekly stepping and Monthly fast stepping, including event-triggered clock pausing.

---

## Honest Time Accounting

No wall-clock stopwatch was kept across the session, so this README reports concrete phases rather than invented hour totals:

1. **Packet Study And Asset Preparation:** Read all four specification documents, extracted and visually cleaned the Era 1 painted office artwork (removing baked dummy text from the chalkboard and wall calendar), prepared the transparent Negative Line Crown logo, and verified SIL OFL 1.1 `Source Serif 4` eighth-fraction glyphs.
2. **Mid-Build Architecture Pivot:** Following explicit user review, retired an initial Godot scaffold and pivoted cleanly to strict **TypeScript + PixiJS 8 + React 19 + Vite + Tauri 2**.
3. **Engine, Tests, Living Office, And Verification:** Built the zero-DOM Era 1 financial engine, wrote and passed the 574-week Vitest suite, built the PixiJS living office with Trans-Lux and 1929 Crash effects, built all five period modals and Web Audio cues, and performed live rendered screenshot QA.

---

## What I Would Build With Another Week

1. **Rive Character And Prop State Machines:** Replace the modular SVG Head Broker medallion and static assistant figure with Rive-animated characters seated behind the desk and moving beside the chalkboard, responding to bullish weeks, client visits, and the 1929 Panic.
2. **Era Layout Manifests For Multi-Era Scaling:** Move chalkboard, calendar, desk hotspot, and projector coordinates into a typed `EraVisualManifest` JSON contract so Eras 2 through 9 (1937–2025) swap offices, quotation units (`eighths` -> `sixteenths` -> `cents`), and period media without changing React or PixiJS component logic.
3. **Expanded Classroom Debrief And Save Portability:** Add an exportable end-of-decade Performance Report (comparing firm return, dividends, and commissions against a passive benchmark) plus JSON save-file import/export and a signed macOS Tauri `.dmg` test release.
