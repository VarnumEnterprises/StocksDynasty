# Stocks Dynasty — Stack Recommendation Report

## Executive Recommendation

Build **Stocks Dynasty** on **strict TypeScript + PixiJS + React**, bundled with **Vite**, packaged for macOS and Windows desktop (including **Steam**) with **Tauri 2**, deployed directly as a static web build for schools and Chromebooks, and paired with **Rive** for full nine-era character and prop animation.

Keep the financial simulation, date progression, era-truth gating, and corporate-action settlement in a **pure, zero-DOM TypeScript domain kernel** (`src/engine/`). Neither React nor PixiJS should calculate a price, round a dividend, or decide whether a company is listed. That boundary keeps all nine eras auditable, testable in milliseconds with Vitest, and portable if the team ever ships an additional frontend or companion classroom tool.

---

## Why This Stack Fits Stocks Dynasty's Actual Nine-Era Profile

Most engine comparisons go wrong by treating every 2D game as if it were an action platformer. **Stocks Dynasty** has a very specific architectural profile across its 1926–2025 span:

1. **Roughly 80% of Player Interaction Is Print, Ledger, And Typography Work.** Players read period newspapers, inspect dense multi-column holding tables, enter share quantities, verify fixed commissions, read era-dated company profiles, and study price histories. React with semantic HTML and CSS delivers crisp Retina text at every DPI, native keyboard focus, screen-reader semantics for **WCAG 2.2 AA** compliance, and rock-solid Unicode rendering for historical eighth and sixteenth fractions (`⅛ ¼ ⅜ ½ ⅝ ¾ ⅞`). Game-engine UI trees require substantial custom engineering just to approach basic browser typography and accessibility.
2. **Roughly 20% Is A Living Illustrated 2D Office Across Nine Eras.** The room needs warm lamp glow, drifting dust, ticker tape motion, a 1927 Trans-Lux wall projection beam, 1929 storm lighting, and eventually animated modular brokers, assistants, and era-specific props from 1926 chalkboards through 1980s CRT terminals to 2025 glass offices. **PixiJS 8** (WebGL/WebGPU with automatic Canvas fallback) handles layered 2D painting, dynamic lighting, shaders, and particle atmosphere effortlessly inside a lightweight browser canvas without importing a 3D physics and scene runtime. For full production across all nine eras, **Rive** state machines drop directly into the same TypeScript canvas pipeline so artists can author vector-sharp modular character reactions and animated desk props with tiny runtime footprints.
3. **Strict Era Truth And Deterministic Integer Accounting Demand Fast Automated Proofs.** Our Era 1 vertical slice already runs a **574-week deterministic Vitest test suite** in ~300 milliseconds, traversing every single Saturday from January 2, 1926 through December 26, 1936 and proving zero look-ahead leaks, exact integer eighths-of-a-cent half-up rounding, 456 cash dividends, the 1932 Empire Grain bankruptcy delisting, the 1936 Dunmore 21:20 stock dividend with fractional cash in lieu, and identical weekly-versus-monthly accounting.
4. **One Codebase Reaches Both Mac/PC Desktop Gamers And School Chromebooks.** Classroom adoption fails if IT administrators must whitelist executables or fight 40 MB WebAssembly bundles with `SharedArrayBuffer` header restrictions. A static Vite bundle opens instantaneously on any Mac, Windows laptop, or school Chromebook in Safari, Chrome, or Firefox, while **Tauri 2** wraps the exact same `site/` output into a lean native macOS `.app`/`.dmg` (~10–15 MB) and Windows installer.

---

## Commercial Distribution On Steam (Mac, Windows, And Steam Deck)

**Yes — this stack can be sold commercially on Steam with zero engine royalties.**

- **Permissive Commercial Licenses:** TypeScript (Apache 2.0), PixiJS (MIT), React (MIT), Vite (MIT), and Tauri (MIT / Apache 2.0) all allow unrestricted commercial distribution and sale on Steam, the Mac App Store, itch.io, and direct web licensing.
- **Steamworks SDK Integration:** Tauri 2 runs a native Rust backend alongside the WebView. Connecting Steam Achievements, Steam Cloud Saves, Steam Overlay, and Rich Presence uses the mature Rust `steamworks-rs` crate, exposed to TypeScript through clean Tauri commands.
- **Proven Commercial Precedent:** Commercial Steam hits shipped on HTML5/WebGL/TypeScript stacks include *CrossCode*, *OMORI*, *Melvor Idle*, and the original release of *Vampire Survivors*.
- **Steam Deck And Cross-OS Rendering Note:** Tauri uses each operating system's native WebView (WKWebView on macOS, WebView2/Edge on Windows, WebKitGTK on Linux/SteamOS). If the team later prioritizes pixel-identical Chromium rendering across Windows, macOS, and Steam Deck over small installer size, swapping the desktop wrapper from Tauri to **Electron** (`steamworks.js`) requires zero rewrite of the TypeScript + PixiJS + React game code.

---

## Comparison Against Named Alternatives

### 1. Godot 4 (GDScript Or C#)

Godot 4 is an admirable open-source 2D/3D engine (MIT license) and the strongest pure game-engine runner-up. Its scene tree, animation timeline, and desktop export are well suited to action, RPG, and tile-based 2D games.

**Why it places second for Stocks Dynasty:**
- **Typography, Tables, And Accessibility:** Building complex financial ledgers, scrollable broadsheet newspapers, responsive fractional-price tables, and WCAG 2.2 AA screen-reader/keyboard compliance in Godot `Control` nodes takes significantly more custom work than in React + semantic HTML, and screen-reader support across platforms remains far behind native browsers.
- **School And Web Friction:** Godot 4 Web exports ship large `.wasm` runtimes (~25–40 MB uncompressed) and frequently require special Cross-Origin Isolation headers (`COOP`/`COEP`) or single-threaded trade-offs that break smoothly on locked-down school Chromebooks and third-party LMS embeds.
- **Financial Test Velocity:** Running headless 574-week accounting suites and multi-era regression matrices is slower and more brittle inside an engine runtime than in pure TypeScript + Vitest.

### 2. Flutter / Dart + Flame

Flutter offers polished cross-platform layouts, solid typography, and a 2D game layer through the Flame package.

**Why it places third:**
- **Web Classroom Overhead:** Flutter's CanvasKit/Wasm web renderer downloads a heavy custom rendering engine into the browser, undermining native DOM accessibility, browser text fidelity, and instant startup on low-RAM Chromebooks.
- **2D Atmosphere And Steam Tooling:** Flame's shader, lighting, and character-animation ecosystem is much smaller than PixiJS + Rive, and Dart has thinner community support for Steamworks desktop distribution and indie game hiring than TypeScript or C#.

### 3. Unity (C#)

Unity remains an industry standard for 3D games, console ports, and studios already staffed with Unity C# engineers and commercial asset pipelines.

**Why it is heavier than needed here:**
- **Overbuilt Runtime For A 2D Illustrated Brokerage Office:** Unity carries substantial editor complexity, long compile/import cycles, and a 3D-first runtime for a game whose heart is painted 2D offices and period print interfaces.
- **Web And Accessibility Limits:** Unity WebGL builds are heavy for classrooms and render into an opaque canvas that does not participate in native browser screen readers or WCAG keyboard semantics.
- **Commercial Licensing Surface:** Although Unity cancelled its controversial Runtime Fee in September 2024, Unity Pro remains a paid per-seat subscription above revenue thresholds, and past policy reversals represent an unnecessary vendor risk when an MIT-licensed stack fits the game better.

---

## Honest Game-Specific Weaknesses Of The Recommended Stack

No stack is free of trade-offs. Committing to **TypeScript + PixiJS + React + Rive + Tauri** brings four real risks that the team should manage intentionally:

1. **Cross-OS WebView Differences In Tauri.** Because Tauri relies on macOS WKWebView and Windows WebView2 rather than shipping a bundled browser, subtle CSS font-metrics, WebGL driver, or audio-autoplay quirks must be tested on real macOS and Windows hardware before Steam release. (Mitigation: keep automated visual checks on both OS targets, or adopt Electron strictly for the Steam wrapper if SteamOS/Linux WebKitGTK proves fussy.)
2. **No Monolithic Visual Scene Editor.** Unlike Godot or Unity, PixiJS + React does not ship a unified drag-and-drop scene inspector. Placing diegetic hotspots, chalkboards, calendars, and Rive anchors across nine evolving offices requires a disciplined coordinate manifest (e.g., normalized 16:9 layout JSON per era) rather than ad-hoc CSS percentages.
3. **JavaScript Number Discipline.** JavaScript's default `number` type is IEEE-754 floating point, which silently corrupts brokerage math if developers ever write `price * shares` in dollars. (Mitigation: already enforced in our Era 1 kernel — all prices, dividends, commissions, and cash balances stay strictly in integer eighths-of-a-cent or integer cents, verified by automated Vitest proofs.)
4. **Readable Client Assets And Save Files.** Web/Tauri bundles are easy for curious players to inspect. For a single-player historical management and educational game built on open verified market packs, this is rarely a problem (and can encourage classroom modding), but anti-tamper protection for leaderboards would require a lightweight server later.

---

## Cost Separation: Monetary Cost Versus Effort Cost

### Monetary Cost (Direct Cash Outlay)

| Cost Item | TypeScript + PixiJS + React + Rive + Tauri | Godot 4 | Flutter + Flame | Unity |
| --- | --- | --- | --- | --- |
| **Core Engine / Framework License** | **$0** (MIT / Apache 2.0) | **$0** (MIT) | **$0** (BSD-3 / MIT) | **$0** below Personal revenue threshold; paid **Unity Pro** per-seat subscription above threshold (verify current official quote before signing) |
| **Character / Prop Animation Tooling** | **$0** on Rive Free tier during prototyping; paid Rive Creator/Team subscription only if collaborative cloud authoring is needed (open-source runtime is MIT) | **$0** built-in AnimationPlayer; optional Spine license if skeletal mesh rigging is added | **$0** built-in; optional Rive/Spine subscription | **$0** built-in; optional Spine / Asset Store plugins |
| **Desktop Signing & Store Fees (Same For All)** | Apple Developer Program ($99/year for macOS notarization), Windows EV/OV code signing certificate, Steam Direct ($100 per app, recoupable) | Identical | Identical | Identical |
| **Web Hosting For Schools / Demos** | Near **$0** (static CDN / Cloudflare Pages / Vercel / Manus Webdev) | Low static hosting, though larger Wasm bandwidth | Low-to-moderate static hosting | Moderate static hosting |

### Effort Cost (Engineering, Art, And QA Labor)

| Workstream | TypeScript + PixiJS + React + Rive + Tauri | Godot 4 | Flutter + Flame | Unity |
| --- | --- | --- | --- | --- |
| **Pure Financial Engine & 9-Era Automated Tests** | **Lowest** — strict TypeScript + Vitest runs 574-week proofs in <0.5s | Moderate — GDScript testing or C# bridge setup | Moderate — Dart unit tests are solid | Moderate — C# NUnit works well, slower editor iteration |
| **Ledgers, Papers, Charts & WCAG 2.2 AA** | **Lowest** — native semantic HTML, CSS, bundled variable serif fonts | **High** — custom Control tables, manual screen-reader bridging | Moderate — strong layout, weaker web DOM accessibility | **High** — UI Toolkit / uGUI accessibility takes heavy custom work |
| **2D Living Office, Lighting & 9-Era Props** | **Low-to-Moderate** — PixiJS 8 shaders/particles + Rive state machines; requires disciplined era layout JSON | **Lowest** — visual 2D scene editor & built-in CanvasModulate | Moderate-to-High — smaller 2D lighting/tooling ecosystem | Low-to-Moderate — mature 2D URP, heavier project overhead |
| **Mac/PC + Steam + School Chromebook Delivery** | **Lowest Overall** — single build serves web schools instantly and Tauri/Electron wraps Steam desktop cleanly | Moderate — easy desktop export, harder Chromebook web polish | Moderate-to-High — Steamworks and web weight add friction | Moderate — strong Steam pipeline, weak Chromebook web UX |

---

## Summary Verdict

For a nine-era historical brokerage simulation whose soul lives equally in **period print accuracy, verified integer accounting, classroom accessibility, and warm illustrated 2D atmosphere**, **strict TypeScript + PixiJS + React + Rive + Tauri** delivers the cleanest engineering architecture, the fastest deterministic testing, zero engine royalties on Steam, and effortless reach to both Mac/PC desktop players and school Chromebooks.
