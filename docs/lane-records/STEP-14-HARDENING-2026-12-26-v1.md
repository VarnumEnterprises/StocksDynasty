# Step 14 — The Hardening Pair (2026-12-26, v1)

The fifteenth and final step of the 15-step sequence Gregory approved in full on Dec 26, 2026. Two halves: **Part A, the accessibility settlements** (Decision 106 entire, register row R41, plus the remainders earlier steps named for this step), and **Part B, the Tauri proof build** (register row R42). Base: `develop` at `c07596ce611c5c83c672b2df78a5ae19b95d1d13` (Step 13 merged, PR #8), fetched and verified before branching — the live tree stood on the Step 13 branch and the work branched from the fetched develop head, as ruled. Branch: `step-14-hardening`. Landing form: the branch pushed, a pull request opened into `develop`, **not merged**; nothing pushed to `main` or `develop`.

**Commits** (three, on `step-14-hardening`):
- `f78acf9` — Part A: the accessibility settlements and the gate.
- `28fbba1` — Part B: the scaffold completed to a buildable form.
- `5006097` — Part B: the proof's own artifacts banked in the tree (the resolved Cargo.lock; the generated icon set). Final head `50060975a45500d941c1a75d84b0cdecc01ede80`.

**Pull request:** https://github.com/VarnumEnterprises/StocksDynasty/pull/9 — opened into `develop`, standing unmerged at this report.

**Remote heads, re-read after the push:** `main` == `5563d949c23321d07bc522873e36d4aacb05ad16` (untouched) · `develop` == `c07596ce611c5c83c672b2df78a5ae19b95d1d13` (untouched) · `flutter-reference` == `246918066a1d3fd76783357b978a9d99c4e8770b` (untouched) · `step-14-hardening` == `50060975a45500d941c1a75d84b0cdecc01ede80`.

---

## Part A — The Accessibility Settlements (Decision 106 entire)

The audit walked every surface Decision 106 names against the standing build, with the Flutter reference's accessibility build (ACCESSIBILITY-BUILD-2026-12-11-v1.md) as the verification oracle. Findings and closures, item by item:

### A1. Deep rust carries the words — audited; one gap, closed

Decision 106: where a color carries a word or a figure, it passes the contrast floor in that work; the Era 1 rust #C4502F yields to the deep rust #9E3B25 at every named place.

- **The Sell plaque's fill** — already deep: `.side-btn.active-sell` reads `background: var(--red)`, and `--red` is #9E3B25 itself. Its white word measures 7.9:1. No change.
- **The board's and the history's fall figures, the portfolio's loss figures** — already passing: `.val-down` is #7C2923, deeper than the ruled rust (8.9:1 on the paper); `.val-up` #165C43 beside it. No change.
- **The "Account Closed" lines** — already deep: the `.desk-pill.rust` carries #9E3B25. No change.
- **"The Shortfall" value** — no counterpart surface stands in this build: the bankruptcy judgment panel (LedgerModal) carries its figures in plain ink prose within the notice, and no rust-carried value stands there to convert. Named, no gap.
- **The office calendar's month band — GAP, closed.** The band was cream text (#FFF6EA) over the painted room, with no ground in code at all — its contrast rested on artwork. The word-carrying element now takes the ruled ground in code: `.cal-month-band` stands in `background: var(--red)` (deep rust) under its cream word, 7.4:1, with a small padding and radius so the band reads as the calendar's band. Judgment call 2.
- **The bright rust #C4502F stands nowhere in the source** — verified by search across `src/` before the work and proven mechanically by the gate after it. The bankruptcy road headings, which the ruling leaves at the bright rust as large text, carry no bright rust in this build either; they stand in ink and navy. Nothing to convert, nothing invented.

### A2. The selected board row — already standing entire

`.ledger-table tr.selected-row` already carries the settlement in the oracle's own form: the faint green wash (`rgba(24, 63, 56, 0.12)`) beneath a 3px left rule in the full era green (`box-shadow: inset 3px 0 0 var(--green)`) — the wash kept as atmosphere, exactly the reference build's named judgment. No change; the gate proves the token.

### A3. The trust meter's fill — GAP, closed

The meter's filled segments stood band-colored (green #23613C, gold #B8871C, rust #9E3B25 by standing). Decision 106 settles the fill: **the deep brass #A87F22, in every band**. The three band overrides are removed; `.trust-seg.filled` takes #A87F22, and filled and unfilled segments keep the one border they already share — the oracle's meter form (its segments share one border; the fill alone is the brass). The band is carried by the word beside the meter, whose three shades the gate measures at the floor (steadiest, #8C6411, at 4.87:1 on the paper). Judgment call 3 carries the one honest figure: the filled segment against the unfilled segment beside it (#DFD5C2) measures 2.52:1; the gate measures the fill against the paper the meter stands on — 3.35:1, over the 3:1 figure floor — as the reference's transparent-segment meter measures against its card. The distinction is also carried by the segment count and the word.

### A4. The muted ink rises to the passing shade — audited; two spots, closed

The ruling names the dimmed board rows, the unchanged figures, the first history point's dash, the news dateline, and the founding form hints, all to rise to alpha 0.75. This build's secondary ink mostly stands in a different form: a solid `--ink-muted` #4B4A56, which measures 7.37:1 on the cream page — above the 0.75-alpha equivalent the audit measured (5.21:1) — at the board rows, the choice-card sub-lines, the preview lines, and the rest of the named family. Two alpha-carried spots stood:

- **The unchanged figure on the board — GAP, closed.** `.chalk-flat` (the board's unchanged change figure, in the office's DOM mirror) stood at cream alpha 0.60 over the board; it rises to **0.75**, the ruled shade (5.74:1 over the board's era green, computed in the gate).
- **The founding form hints — GAP, closed.** The founding field's hint in this build is the firm-name field's placeholder; it carried the browser's default shade. `.text-input::placeholder` now stands expressly at the ink's 0.75. The same class is the ticket's quantity field, so the hint shade is one across the forms.
- The ticker floor's unchanged figure renders in full ink (no class), the news dateline in the Morning Paper stands in ink with its date in bold, and the history's no-earlier-price reading stands in the ticket's figures in full ink — none of them muted below the floor. No change.

**Observation, outside the ruling's letter, left untouched:** `.door-glass-sub` (the office doors' sub-labels) stands at dark alpha 0.72, and assorted secondary lines elsewhere stand at their own shades. They are not among the ruling's named spots; the reference build left its own unnamed 0.6 lines standing on the same ground and named them for a later audit. They are named here the same way.

### A5. One house focus style — GAP, closed

The house style stood wrong in this build: a 3px outline in bright brass (#ECD079) on every focused control — the audit's F9 shape. Decision 106 settles one style: **a focused control trades its resting frame for the era green at 2.5px**, the founding fields' treatment generalized. Landed in `theme.css`:

- The global `:focus-visible` rule now reads `outline: 2.5px solid var(--green)` (offset unchanged).
- The framed family trades its frame itself: a grouped rule sets `border-color: var(--green)` on focus for the brass and ink buttons, the pill buttons, the side buttons, the Advance pill's step and mode buttons, the foot rail's buttons, the choice cards, the Settings plaques, the foresight plaques, the wiki entry buttons, and `.text-input` — the quantity field and the founding fields in one class, as they stand.
- **The office doors keep their ruled equivalence**: their brass frame at near-full strength and the label plate focus raises, as on hover — and the house outline expressly does not ride on them (a dedicated `.hotspot-btn:focus-visible { outline: none; }`, so the doors stand exactly as the ruling left them).

### A6. Live regions — one gap of form, closed

A trade's result and a step's report both already landed in the office toast, which carried `role="status"` and `aria-live="polite"` — but the region **mounted with its message**, and a live region that arrives with its text is not reliably announced. The region is now standing: a persistent `<div role="status" aria-live="polite">` wraps the toast, mounted whether or not a message stands in it, and the visible pill comes and goes inside it exactly as before. Both named announcements land there (proven in the gate from the sources: `handleExecuteTrade` speaks `showToast(res.message)`; `handleAdvanceCalendar` speaks its report through the same door). The desk apron's help placard keeps its own standing live region, untouched.

### A7. Reduce Motion — the reconciliation Step 12 named, landed

Step 12's judgment call 6 left the one open seam: Settings' Reading and Motion section states Decision 106's facts (the settings are the device's; the section promises no control) while the office rail carried a visit-level motion toggle the reference never had. The reconciliation, on Decision 106's letter and the reference build's own judgment (a duplicate in-game switch would be a second source of truth):

- **The rail toggle is removed entire** — the button, the `onToggleReducedMotion` prop, and App's toggle setter are gone.
- **The device's setting governs, followed live**: App already read `prefers-reduced-motion` at first standing; it now also listens for the device switch's changes (`matchMedia` change listener) for the whole visit, so the honoring is live, not a first-read snapshot. The standing value still drives the office shell's `reduced-motion` class (whose CSS makes page changes instant, as the media query beside it does) and the Pixi scene's `reducedMotion` prop, untouched.
- **Settings takes no control and promises none**: the Reading and Motion section stands exactly as Step 12 wrote it — the facts in the reference's words — and is now true entire, the rail no longer holding the control the section disclaims. Judgment call 1.

### A8. The mechanical gate — built

Decision 106's last settlement: the release gate gains the mechanical check. New file **`src/accessibility.test.ts`** (5 tests, all passing), in the suite's standing source-and-data idiom (no DOM runner stands in this suite; judgment call 4):

1. **Text contrast** — every word- or figure-carrying pair the ruling names, computed with the WCAG arithmetic at its floor (4.5:1 text; 3:1 for the meter's figure fill): deep rust on cream and on paper, white on deep rust (Sell), white on era green (Buy), the month band's cream on deep rust, the fall and rise figures on paper, the muted ink on cream, the founding hint at 0.75 over the field's ground, the unchanged figure at 0.75 over the board's green, the brass buttons' ink on the gradient's darkest stop, the trust word's steadiest shade, the deep brass fill on its paper.
2. **The settlements' tokens** standing in the stylesheet: the palette's `--red` is the deep rust; the Sell fill and the month band read from it; the trust fill is #A87F22 with no band rule recoloring a filled segment; the selected row's 3px green rule; `.chalk-flat` and the placeholder at 0.75; the house focus style (2.5px era green outline; the framed family's border trade; the doors' exemption); both Reduce Motion CSS forms.
3. **The bright rust nowhere** in `src/` (the gate file itself, which names the color to ban it, is the one named exception).
4. **Labeled tap targets over the core trading flow** — the ticket's side buttons, quantity field, brass and pill buttons, the Advance control in both its standing and compact forms, the foot rail's buttons, and the board rows' cells all clear WCAG 2.5.8's 24px floor (the audit's own measure), heights computed from the standing declarations at a named 1.3 line-height factor; the ticker floor's Trade button proven at its inline size; the two controls carrying no visible word of their own — the wall calendar and the office doors — proven labeled.
5. **The live regions and the device setting** — the standing region's shape, both announcement paths, the device read and the live listener, and the toggle's absence.

Two small target lifts ride with the gate (judgment call 5): the compact Advance pair's vertical padding 4px → 6px, and the ticker floor's Trade button 4px → 6px, so the core flow clears the floor under the gate's conservative arithmetic and not merely at real line heights.

---

## Part B — The Tauri Proof Build

### B1. The scaffold as it stood, and its completion

The handoff's configuration stood in `src-tauri/` — `tauri.conf.json`, `Cargo.toml`, `src/main.rs` — but it had never been built, and as it stood it was not buildable: **no `build.rs`** (tauri-build is declared as a build dependency and nothing invoked it) and **no capability** (Tauri 2 grants a window nothing without one). Completed in `28fbba1`, additively, the web build untouched:

- `src-tauri/build.rs` — the standard three lines invoking `tauri_build::build()`.
- `src-tauri/capabilities/default.json` — identifier `default`, the one window (`main`), `core:default` and nothing further: the game asks the shell for nothing beyond standing in it — no custom commands, no file or network reach — so nothing further is granted.
- The handoff's `tauri.conf.json` stands exactly as delivered (product name, identifier, window, CSP, bundle icon at the standing brand mark). `src-tauri/target/` was already gitignored.

### B2. The proof — what was built, where it ran, what was seen

**Machine:** the Mini (Calebs-M4-Mac-mini, `greg@100.85.192.5`), the lane's standing verification seat. **Tooling:** Xcode 27.3 standing; Node v24.22.1 and pnpm 10.34.10 standing; **no Rust toolchain stood on either machine in hand** — a user-level rustup install of the stable toolchain (cargo 1.101.0, rustc 1.101.0) was placed on the Mini for this proof and left standing there; this VM was not touched (judgment call 6). The Tauri CLI was fetched by `pnpm dlx @tauri-apps/cli@^2` for the proof and is not a tree dependency (judgment call 6).

**The run** (in an export of `28fbba1`, staging at `~/sd-step14-tauri/tree` on the Mini, since removed):

1. `pnpm install --frozen-lockfile` — clean.
2. `tauri icon` from the standing brand mark (`public/art/logo-crown.png`, 512×512) — the icon set generated into `src-tauri/icons/`.
3. `tauri build --bundles app` — the shell's `beforeBuildCommand` ran the web build exactly as it stands (its chunk-size warning stands unchanged; it is not this step's to fix), the Cargo release build **finished in 41.88s**, and the bundling produced:
   - **`Stocks Dynasty — Era 1.app`** at `src-tauri/target/release/bundle/macos/`, its binary `stocks-dynasty-era1` at **17,749,088 bytes**.
4. **Launch.** LaunchServices refuses an SSH seat (`open` fails: RBSRequestErrorDomain 5, the SSH session standing outside the GUI launchd domain), so the app was launched by direct execution of the bundled binary — the same binary the `.app` carries. **The process stood** (PID 60175) from launch through a quarter minute of standing checks until closed by hand; its log carried one benign line (an NSXPC shared-listener endpoint notice, of the kind apps print when started outside LaunchServices) and no error, no crash. Screenshot capture is not available from the SSH seat (`could not create image from display`), so the launch evidence is the standing process and its log, stated as exactly that (judgment call 7).

**Banked into the tree** (`5006097`): the `Cargo.lock` the proof build resolved (95,867 bytes, committed untouched, so the shell's dependency set stands pinned) and the generated `src-tauri/icons/` set (19 files), so the bundle builds from the tree exactly as it stands.

**No signing, no notarization, no publishing, no distribution of any kind** — a proof only, under Gregory's Dec 11, 2026 distribution HOLD. The `.app` stood only in Mini staging and was removed with it.

### B3. The web build stands exactly as before

The Tauri files are additive entire: no web source, configuration, or dependency changed for Part B. Typecheck, the suite, and the production build all run as they ran (see Verification), and the shell's own `beforeBuildCommand` exercised the standing web build inside the proof itself.

---

## Decisions honored

- **Decision 106 entire** — every settlement landed or audited standing, item by item in Part A, with the mechanical gate standing in the suite from now on.
- **Decision 261** — the adopted stack's desktop form is Tauri 2; Part B proves it on the adopted base.
- **Step 12 judgment call 6** — reconciled as Part A7 records.
- **The distribution HOLD (Gregory, Dec 11, 2026)** — the proof build was made and launched on a machine in hand and removed with its staging; nothing was signed, published, or sent anywhere.

## Judgment calls, numbered

1. **The motion reconciliation removes the toggle rather than seating it in Settings.** Decision 106's letter settles Reduce Motion as the device's setting, and the reference build's accessibility pass ruled the same shape in its own words: a duplicate in-game switch would be a second source of truth. The working control therefore leaves the game rather than taking a Settings seat; the Settings section holds no control and — the rail toggle gone — promises none falsely. The device switch is followed live, so no honoring was lost in the removal: the toggle's only power was to override the device for a visit, which is precisely what the settlement forecloses.
2. **The month band takes its ground in the DOM.** In the reference the band was code-drawn; here the calendar's painting is artwork and the word-carrying element is the DOM span. The settlement binds the carrier of the word, so the span takes the deep rust ground in code. The band gains a small padding and radius in the taking; its size, place, and word are unchanged.
3. **The trust word keeps the band; the adjacency figure is stated, not hidden.** Only the fill changed, per the ruling's letter. The filled segment measures 2.52:1 against the unfilled segment beside it; the gate measures the fill against the paper the meter stands on (3.35:1, over the figure floor), the same ground the reference's transparent segments measure against. The word and the segment count carry the distinction beside the fill.
4. **The gate's form is source-and-stylesheet proof.** This build's suite has no DOM runner and no component tests; every prior step's proofs read sources, data, and state in the same idiom. The gate computes real contrast arithmetic over the real palette values and measures real declarations, and it names its own arithmetic (the 1.3 line-height factor, the 24px floor, the board-green ground for the chalk figure) inside itself, so its limits are checkable rather than hidden.
5. **Two target lifts beyond the measurement's strict need.** The compact Advance pair and the ticker Trade button stood at 4px vertical padding — arguably over the floor at true serif line heights, under it at the gate's conservative factor. Both rose to 6px: the core flow should clear its own gate without an argument.
6. **Part B tooling seats.** Rust was installed user-level on the Mini only (the VM left untouched), and the Tauri CLI was dlx-fetched for the proof rather than added to the tree's dependencies — pinning the CLI into `package.json` is a release-tooling choice that belongs with a release conversation, not with a proof.
7. **The launch route and its evidence.** Direct execution of the bundled binary stood in for LaunchServices, which an SSH seat cannot use. The proof claims a launched, standing process with a clean log — no more. No screenshot exists, and none is implied.
8. **Three commits, not one.** Part A, the scaffold's completion, and the proof's banked artifacts separate cleanly: the artifacts (Cargo.lock, icons) exist only because the proof ran, and they say so in their own commit.

## Gaps named

- **The local suite leg on this machine is partial at this report** — see Verification: two files complete and clean, one file's single failure a proven timeout, and the remaining files still running under this machine's load when this report was written. The Mini's combined pass and the PR's CI pass, both at the final commit, are the suite's clean seats; the local leg is reported exactly as it stands, not rounded up.
- **`.door-glass-sub` at alpha 0.72** and the other unnamed secondary shades — outside Decision 106's named spots, left for a future audit, as Part A4 records.
- **Era palettes beyond Era 1 in the DOM**: this build's DOM theme carries the one standing palette through the century (the eras redress in the painted scene). Decision 106 was settled on Era 1's palette; the settlements are applied to the standing DOM palette entire, and a future per-era DOM redress would carry them era by era.
- **The Windows Tauri build is unproven** — no Windows machine stands in this lane's hand. The scaffold is the standard cross-platform form and the macOS proof stands; the Windows bundle wants its own proof on its own machine, at release time.
- **Signing and notarization stand untouched**, behind the distribution HOLD, as does the Tauri CLI's place in the tree's own tooling (judgment call 6).

## Verification

- **Typecheck:** 0 errors (`pnpm run typecheck`), run at each commit.
- **The Mini, combined suite at the final commit `5006097`** (standing method: `git archive` export, ferry by the standing tailnet route, frozen-lockfile install, `pnpm test` as configured): **12 test files, 205 of 205 tests passed, exit 0** — the Step 13 suite's 200 plus this step's gate's 5. Log banked beside this report: `STEP-14-MINI-RUN-2026-12-26-v1.log`. Mini scratch removed after; the Mini was never slept.
- **The PR's CI** (`.github/workflows/ci.yml`, run 52051501298): **typecheck PASS (19s) · build PASS (23s) · unit-tests PASS (4m26s)** — all three checks green on PR #9.
- **This machine, file by file:** `src/accessibility.test.ts` **5/5** (the gate itself) · `src/engine/encyclopedia.test.ts` **15/15** · `src/engine/characterLife.test.ts` **16/17 — the one failure a timeout, zero assertion failures**: the century-traversal test hit its 600,000 ms ceiling at 615,996 ms under this machine's load; the same test passed on the Mini in 65.4s and inside CI's unit-tests job. The remaining files (eraClose, eraProgression, instruments, marketEngine, populationProvenance, saves, socialBooks, staffing, techTree) were still running file-by-file under the same load at this report's writing; no assertion failure had appeared in any completed local file. The web build also ran clean inside the Tauri proof's `beforeBuildCommand` on the Mini.
- **Part B's own evidence** stands in Part B2: the finished release build, the produced `.app` and its binary's size, the standing launched process and its log.

## Cleanup

The Mini's staging trees (`~/sd-step14-tauri/`, `~/sd-step14-run-2026-12-26/`) and the staged archives on both machines were removed after their logs and artifacts were banked. The proof `.app` was removed with its staging — nothing of the proof remains standing anywhere but this record and the tree's scaffold. The rustup install on the Mini stands, as the lane's tooling for any future Tauri work. This machine's local file-by-file leg was still running at this report's writing (see the first named gap); its scratch logs stand with it and are removed when it completes.

---

## Supplement — The Local Leg's Recovery (Dec 26, 2026, after a runtime restart)

A runtime restart interrupted this machine's local file-by-file leg after the report above was written, and the batch's own log (held in /tmp) was lost with it. What stands recovered, stated exactly:

- The leg's completed results recorded in the report above stand as verified before the interruption: the gate 5/5, encyclopedia 15/15, characterLife 16/17 with its one failure a proven timeout. The second batch had completed **encyclopedia 15/15** (already counted) and stood mid-`eraClose` when last observed; no result for eraClose or the eight files behind it was ever recorded, and none is claimed.
- The unobserved remainder (eraClose, eraProgression, instruments, marketEngine, populationProvenance, saves, socialBooks, staffing, techTree) was re-run file-by-file on the restarted machine, logging to a persistent file beside this report: `STEP-14-LOCAL-RERUN-2026-12-26.log`. **The re-run completed clean, every file**: eraClose 5/5 · eraProgression 9/9 · instruments 28/28 · marketEngine 27/27 · populationProvenance 9/9 · saves 14/14 · socialBooks 35/35 · staffing 17/17 · techTree 24/24 — all exit 0, no timeouts, no assertion failures.
- Nothing in the interruption touched the work itself: the tree stands clean at `5006097`, the branch and PR #9 stand as reported, and the two authoritative seats — the Mini's 205/205 and the PR's all-green CI, both at the final commit — are unaffected. The local leg remains the third seat only, and its bar (zero assertion failures) held in every file that completed on either run.
- **The local leg now stands complete, and the first named gap above is closed by this supplement.** Every file in the suite has a recorded local result: the gate 5/5, encyclopedia 15/15, and the nine re-run files above, all clean; characterLife 16/17, its one failure the proven 600-second timeout on the loaded pre-restart machine — the same test passing on the Mini in 65.4 seconds and inside CI's unit-tests job. Local tally: **204 of 205 tests passing, the one miss a timeout and nothing else.**
