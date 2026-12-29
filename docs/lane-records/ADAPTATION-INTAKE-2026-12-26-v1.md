# Adaptation Intake — The Adopted TypeScript Build

**Date:** December 26, 2026 · **Authority:** Gregory's ruling of December 26, 2026 — "here is a better route/start build for the game for us to work from moving forward — adapt this build and resume development work on it" (recorded as Decision 261, design brief v130).
**Source:** `~/workspace/stock-century-game/handoff-2026-12-26/StocksDynasty-Muse-Handoff-2026-12-26/` (left untouched as the intake record).
**Standing tree:** `~/workspace/stock-century-game/ts/repo/` — a copy of the handoff `repo/`, excluding node_modules.
**The Flutter tree** (head 2469180) stands preserved as reference and verification oracle; nothing in it was modified.

---

## 1. Git State Found

The handoff contains **no `.git` directory**. The history exists only as the text export `GIT-HISTORY-AND-STATUS.txt`: five commits on their `origin/main` (`aad5cd4` scaffold → `510810a` Era 1 demo → `3cc9191` Manus preview endpoint → `53572e2` office shell phases 1–2 → `8b00e83` straight-on office → `bfd60de` responsive `cqw` fix), plus the uncommitted Client Book / New Issues / Venture Desk work exactly as the status export and the master document describe (modified `src/App.tsx`, `src/engine/marketEngine.ts`, `src/engine/types.ts`, `src/engine/marketEngine.test.ts`, and others; new `src/engine/clientBook.ts`, `src/engine/offeringsAndVentures.ts`, `src/components/modals/ClientBookModal.tsx`, `src/components/modals/NewIssuesVentureModal.tsx`, `public/data/era1-clients.json`; rebuilt `site/` bundle). The standing tree therefore has **no repository yet** — an early step, on Gregory's word, is a fresh `git init` and a first commit of the verified state, so the adopted line gains the commit discipline the Flutter line had.

## 2. Independent Verification (this VM, December 26, 2026)

Toolchain: Node v24.22.1 (system) and pnpm 10.34.10, installed into the workspace tooling area (`~/workspace/tooling/pnpm-tool/`), no system paths touched. The handoff's `pnpm-lock.yaml` was **not changed** by the install.

| Check | Handoff claim | Actual result |
| --- | --- | --- |
| `pnpm install` | — | Clean, 19.9 s |
| `pnpm run test` | 9 / 9 passed | **9 / 9 passed** (one file, `src/engine/marketEngine.test.ts`; the 574-Saturday traversal test itself runs in ~0.9 s) |
| `pnpm run typecheck` | 0 errors | **0 errors** (`tsc --noEmit`, exit 0) |
| `pnpm run build` | Clean build | **Clean build** (exit 0), and the production output reproduced the handoff's uncommitted `site/` bundle hashes exactly (`index-BcU-2-Aq.js`, `index-DXa16Xdb.css`) — the standing tree is the handoff's true state, neither ahead nor behind it |

**Version note:** the master document names TypeScript 5.8.3, PixiJS 8.9.2, and React 19.1.0. Those are the `package.json` specifiers; the handoff's own lockfile resolves **TypeScript 5.9.3, PixiJS 8.24.0, React 19.3.1, Vite 6.4.6, Vitest 3.2.7**. A documentation drift in their paperwork, not a functional problem — every check above ran on the resolved versions.

**Manus-hosting artifacts — how they stand:** they do **not** interfere with a clean local run. `vite.config.ts` carries a `manus-game-preview-bridge` plugin whose hooks are dev-server middleware only (`/__manus__/game-status`, `/__manus__/game-asset`, and a versioned preview-path rewrite, all inside `configureServer`); the production build is untouched by it. `public/__manus__/game-status` is a static file copied into `site/`, and `public/manus-routes.json` is an inert routes list. The one artifact that ships to production is in `index.html`: meta tags and an inline postMessage status bridge (from their commit `3cc9191`) that sit inert outside the Manus preview iframe but are carried in every built `site/index.html`. Nothing was stripped in this intake; removing the bridge and the plugin is a small, safe cleanup named as a rider on the first build (§6).

## 3. Law-Conformance Pass

Read against design brief v129 (Decisions 1–260) and DATA-FORMAT Specification v12. One correction comes first, because it changes a finding already reported to Gregory.

### 3.0 Correction — the Empire Grain Milling delisting is in the pack

The first submission's README claimed a "1932 Empire Grain bankruptcy delisting ($0.00/share)," and the lane's first check — which read the pack's `corporateActions` only (456 cash dividends and 1 stock dividend, no delisting among them) — reported that claim to Gregory as an embellishment. **That report was wrong.** In this pack format, delisting terms stand on the company record, not among the corporate actions. The canonical Era 1 trial pack's `empire-grain-milling` record carries, verbatim: date **1932-08-01**, cause **"bankruptcy"**, **valuePerShareCents 0**, with the note "TRIAL DATA: invented delisting of the Invented Century set" — an invented-set term, as every term in the Invented Century is, and a term of the record itself. The adopted build's copy of the pack is **identical in content** to the canonical pack, and its engine reads the terms from the record (`marketEngine.ts:374–380`, settlement at `:1272–1319`), exactly the game's standing delisting law: tradable until the real delisting date, the record carries date, cause, and value. No delisting term is hardcoded anywhere in the engine; the date appears only in test expectations and a market-phase label. The README's claim was accurate, and the correction is owed to Gregory plainly.

### 3.1 Conformance table

| # | Item (record) | Verdict | Evidence |
| --- | --- | --- | --- |
| a | Era truth — no look-ahead (Decisions 10, 136–137; DATA-FORMAT v12) | **CONFORMS** | Prices: binary search returns the latest point on or before the date (`marketEngine.ts:397–438`); visible history truncates at the current date (`:462–481`); listings gate on `listingDate` and delistings on the record (`:374–390`). News: `getPublishedNews` filters to items dated on or before the current date (`:516–528`). Client biographies: date-gated segments (`clientBook.ts:359–367`). Offerings: invisible before their announcement morning (`offeringsAndVentures.ts:642–643`), and the Decision 239 line returns nothing before announcement (`:698–714`) |
| b | Empire Grain Milling ending (delisting law; §3.0) | **CONFORMS** | Terms read from the pack's company record; no invention in code or data; their pack copy is content-identical to the canonical trial pack |
| c | Insolvency and bankruptcy (Decisions 8, 98–106, 253–255) | **DEVIATES** — the settled apparatus is **ABSENT** | The build computes a flag at each week step (`marketEngine.ts:1617–1620`): Hardcore closes at net worth ≤ $0; Standard and Classroom close only on negative cash with no securities and no taken venture. There is no settlement that can fail, no judgment, no one-further-settlement grace watch (judgment at the **second** unpayable settlement — Decision 103 stands reversed and the grace stands), no sacrifice liquidation at 90% of the judgment morning's standing prices (Decision 104), no payroll-owing paid first capped per era statute (Decision 105), no Carry On / Begin Again choice (Decisions 8, 253), and no empty-firm terminus (Decision 255). The $10 weekly salary is deducted unconditionally, with no owing state behind it |
| d | Commissions (Decision 92) | **CONFORMS for Era 1**; later-era evolution **ABSENT** | `computeFixedNyseCommission` (`marketEngine.ts:332–372`) matches the documented 1924–1937 NYSE schedule bracket for bracket — 7½¢ under $10; 12½¢ to $24⅞; 15¢ to $49⅞; 17½¢ to $74⅞; 20¢ to $99⅞; 25¢ to $199⅞; 30¢ at $200 and above plus 5¢ per additional $50 bracket — with the $1.00 minimum (`:59`) and a single round-half-up per trade. The schedule is one hard-coded table: the schedule's own changes across the fixed-rate decades and the May 1, 1975 move to negotiated rates are not yet in the build (Phase B work, §5) |
| e1 | The client wall (Decision 98) | **CONFORMS** | Client trades debit and credit only the client's segregated purse; the firm's cash is credited exactly the commission and nothing more (`clientBook.ts:843–950`). Mandate accounts reject any trade not executed from a signed order (`clientBook.ts:815–824`). Closed accounts reject trades (`:806–813`) |
| e2 | Venture opening (December 24, 2026 ruling) | **CONFORMS** | Both books open empty at founding (`marketEngine.ts:654–655`); the founding holds no ventures. The demo syndicate stands as a decidable circular dated 1926-04-03, status "upcoming," never pre-owned (`:191–204`) |
| e3 | Decision 239 — the second seat's standing line | **CONFORMS** | The helper returns null while an offering is unannounced and words the standing once announced (`offeringsAndVentures.ts:698–730`); the line stands inside the order ticket (`TradeModal.tsx`, per the handoff's map, verified in the working tree's diff) |
| e4 | Decision 238 — offerings that never came, money returned entire | **CONFORMS** | Withdrawal is settled before every other standing, and each taking purse — firm or segregated client — is refunded 100% of its cost with zero loss (`offeringsAndVentures.ts:1002–1039`) |
| f | Starting capitals (Capital Retune, December 24, 2026) | **CONFORMS** | Classroom $25,000 · Standard $14,000 · Hardcore $14,000 (`marketEngine.ts:69–81`: 2500000 / 1400000 / 1400000 cents) |
| g | Conduct law (Decisions 94, 100) | **CONFORMS** | One law tempered per client — slow 0.5×, measured 1.0×, quick 1.5×, a tempered movement still landing as at least one point in its direction, clamped 0–100, standing words at 70 / 35 (`clientBook.ts:285–317`). The tier is used only for opening client counts and pooled seeds, never to scale patience — posture-blind, as Decision 100 rules |
| h | Fixture economics (Decision 95; the Technology Pass settlements) | **DEVIATES / ABSENT** | The Trans-Lux stands at a $1,200 one-time price (`marketEngine.ts:58`). The settled figure is a **$50 per month lease**; the founding ticker likewise stands settled at $25 per month ($30 from the January 1, 1930 black-box conversion). The build has no monthly lease machinery at all — no fixture rent of any kind is ever charged — so the deviation is a missing mechanism, not a wrong constant |
| i | Population provenance (Decisions 240, 252; the data contract) | **DEVIATES** | The Era 1 trial pack carries no offerings or ventures population, and the build invents both in engine code: the fallback offering population inside `resolvePackOfferings` (`offeringsAndVentures.ts:48` onward) and the whole `ERA1_VENTURE_CATALOG` (`:227` onward). Under the project's contract — and the handoff's own Directive 2 — population is compiled by the Data lane into packs and fills era by era; game code consumes it and fabricates none. The mechanics around the invented population conform (rows e2–e4); the population's home does not |
| j | Legacy duplication (structure) | **DEVIATES** | Two client systems run in parallel: the demo's Arthur Pendelton — hardcoded with $8,000 at `marketEngine.ts:206–227`, settled every week, and surfaced in the Desk Tray (`DeskTrayModal.tsx:42`) — beside the twelve-client Client Book he is not part of. The Hudson River Bridge Syndicate likewise exists twice: as the demo venture state (`marketEngine.ts:191–204`) and as a venture-catalog entry (`offeringsAndVentures.ts:301`) |

**Counts: 8 rows conform outright (a, b, e1, e2, e3, e4, f, g) · 1 row conforms within its era with a named absence (d) · 4 rows deviate (c, h, i, j).**

## 4. Fixes Applied

**None.** Every candidate was tested against the rule for this pass — the correct behavior fully determined by the written record, and the change small and local — and none qualified:

- The one wrong-looking constant, the Trans-Lux at $1,200, is not a constant error: the settled figure is a $50 **monthly lease**, and the engine has no lease machinery to charge it with. Changing the number alone would falsify the record in the other direction.
- The bankruptcy deviation is a missing system, not a wrong line.
- The invented populations and the duplicated legacy systems are structural; removing or moving them on intake authority would rebuild systems Gregory has not ruled on.

The test suite therefore stands as delivered: **9 / 9 passing**, typecheck clean, build clean, tree otherwise exactly as copied.

## 5. Roadmap Map — Their Phases B–D on Roadmap v25

| Their phase | Roadmap v25 lines it serves | State on the adopted base |
| --- | --- | --- |
| Phase B — 9-era manifest loader, unit transitions (eighths → sixteenths 1997 → cents 2001), commission evolution to May Day 1975 | The era lines 0.6.x–0.13.x in substance (closed on the fictional basis in the Flutter line; on the new base they are build work again), 0.20.x Real World Data (the verified packs land through the same loader), and 1.0.x (the complete century) | Absent — Era 1 only, one pack loaded, one commission table. The loader is the spine every later line hangs from |
| Phase B — Era close and decade transition, R-3 carry-forward | 1.0.x; the era lines' close conditions | The venture carry-forward flag exists in the catalog data; no era-close surface or transition exists |
| Phase B — Per-era office visual manifests | 0.19.x Refinement and Hardening; Decision 260's layer rule as carried by Decision 261 | Era 1 manifest only (`roomLayouts.ts`), architected for the array |
| Phase C — Your Circle | 1.4.x Dynasty and Legacy Depth (and the inner-circle machinery of Decisions 84–88) | Absent — no circle data or surface in the build |
| Phase C — Rivals and Street Standings | 1.3.x Rival Firms Deepened | Absent |
| Phase C — Full tech tree / Supply Catalog | 0.14.x Tech Tree (closed in the Flutter line; on the new base only the Trans-Lux exists, at a deviating price — row h) | One fixture of 55 settled nodes |
| Phase C — Expanded instruments (margin, bonds, funds, options, ETFs, era-gated) | The era lines' instrument unlocks (Decisions 9, 129–135, 144–146, 155, 157, 184–187); 1.2.x Expanded Dataset in part | Absent beyond common stock |
| Phase C — Classroom debrief | 2.0.x Classroom Release | Absent |
| Phase D — Rive animation, parallax art | 0.19.x Refinement and Hardening | Absent; the synthesized period audio already in the build is the seed of 0.18.x Music and Sound Effects, which stays held until 0.17.x closes |
| Phase D — Save portability, signed installers | 1.0.x release readiness; 1.6.x Web and Chromebook Maturity (the static web build already serves it in embryo) | localStorage only; Tauri configuration present but never built |
| (Already built in Phase A) — New Issues machinery | **0.15.x IPOs** — machinery whole (Decisions 231–240), as the line's design intends | What remains is the line's standing work: the verified offering population filling the packs era by era (row i) |
| (Already built in Phase A) — Encyclopedia drawer, ConceptLink | **0.16.x The Game Encyclopedia** — machinery whole (Decisions 241–252) | Fourteen Era 1 entries stand; the full entry set fills era by era from the Data lane's collecting (Decision 252) |
| This intake's findings | **0.17.x Bug Squashing — the open line** | The conformance gaps of §3.1 are the line's first business on the new base, the bankruptcy road first among them |

## 6. Recommended First Build

**The Bankruptcy Road Build** — bring the adopted engine's failure law into conformance with Decisions 8, 98–106, and 253–255, replacing the tier-flag insolvency test: a settlement that cannot be paid in full is the trigger; the one-further-settlement grace watch stands, judgment falling at the second unpayable settlement; judgment liquidates at sacrifice prices (90% of the judgment morning's standing prices); payroll owing is paid first from the proceeds, capped per the era statute (Era 1: three months back, $600 per broker); the player then chooses Carry On under the judgment's terms or Begin Again, and a judgment that finds the firm with nothing left to settle with closes the firm in the game's closing form. The deterministic traversal suite extends to prove each term.

Reasons, in order: (1) it is the one place the adopted build **contradicts settled law inside the core loop** — every other deviation is absent content or wrong provenance, which later lines fill in their turn, but this one mis-states the game's law every time a firm fails, and Era 1's own eleven years run through the Depression, where failure is not an edge case; (2) it is engine-only work with a ready-made proof instrument, the 574-Saturday suite, so it can be verified to the standard the Flutter oracle set; (3) it must land before Phase B's era progression carries the wrong law into nine eras and makes the correction nine times as expensive. The Manus bridge strip (§2) is named as a small rider that can travel with this build without scope risk. The population-provenance move (row i) waits on Data-lane packs by design, and the legacy deduplication (row j) is the natural second build.

---

*Intake performed December 26, 2026. Verification ran on the standing tree as copied; the handoff original and the Flutter tree were not modified. Design brief v130, carrying Decision 261, stands prefix-verified against v129.*
