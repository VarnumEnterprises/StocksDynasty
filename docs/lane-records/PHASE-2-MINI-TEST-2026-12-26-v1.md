# Phase 2 Pin — Mini Suite Run — 2026-12-26 — v1

**Purpose:** verification run of the combined test suite at the Manus package's Phase 2 toolchain-pin commit, on the Mini — the lane's standing seat for heavy suite runs (Gregory, Dec 26, 2026).

## Verdict

**CLEAN PASS. Test Files 6 passed (6) · Tests 117 passed (117) · 0 failed · 0 timed out.** Vitest-reported duration **68.84 s** (run started 19:21:36 EST, Dec 26, 2026; exit code 0).

Per file, from the run's own log:

- `src/engine/staffing.test.ts` — 17 passed
- `src/engine/socialBooks.test.ts` — 35 passed
- `src/engine/marketEngine.test.ts` — 27 passed
- `src/engine/techTree.test.ts` — 24 passed
- `src/engine/eraProgression.test.ts` — 9 passed
- `src/engine/eraClose.test.ts` — 5 passed

Full log: [PHASE-2-MINI-RUN-2026-12-26-v1.log](sandbox://workspace/stock-century-game/ts/PHASE-2-MINI-RUN-2026-12-26-v1.log) (copied off the Mini before cleanup).

## What Was Run

- **Tree:** commit `8e495bad6a0e5b12b893bb2ef16d90df79eeb862` ("chore: pin development toolchain versions", branch `chore/pin-toolchain-phase-2`), exported with `git archive` from the local clone at `~/workspace/stock-century-game/scratch-manus-exec/repo` — committed content only; no working tree was taken. Archive 6,848,813 bytes, sha256 `dedfda38d09b94764c7e3f3567ce37fbe81faafa97c31bdb0e8fd804638749cf`, hash re-verified on the Mini after the ferry.
- **Pin confirmed present in the exported tree:** `.nvmrc` reads `24.22.1`; `package.json` carries `"packageManager": "pnpm@10.34.10"`. The suite passes entire at the pin commit — the pin changes no behavior, as expected for a toolchain-only change.
- **Staging on the Mini:** archive carried over the standing tailnet SSH route to `greg@100.85.192.5` (Calebs-M4-Mac-mini), extracted to `~/sd-phase2-run-2026-12-26/tree`.
- **Tooling:** the Mini's standing install — Node v24.22.1 and pnpm 10.34.10 at `~/node-24.22.1` (bin placed on PATH for the session; versions confirmed in the run's own output; nothing installed or changed).
- **Install:** `pnpm install --frozen-lockfile` — clean, from the committed lockfile (837 ms).
- **The run:** `pnpm test` (the package's own script, `vitest run`) — exactly as configured, no raised timeouts, no skipped files, no retries. The run wrote to a log on the Mini under nohup, so the verdict never depended on the SSH session surviving.

## Cleanup

The scratch tree on the Mini (`~/sd-phase2-run-2026-12-26/`) and the staged archive (`/tmp/stocks-ts-8e495ba.tar.gz` on both machines) were removed after the log was copied off — removal verified on the Mini. The Mini was never slept and nothing else on it was disturbed. No code changes, no pushes — a verification run only.
