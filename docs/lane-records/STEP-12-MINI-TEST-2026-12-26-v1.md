# Step 12 Pin — Mini Suite Run — 2026-12-26 — v1

**Purpose:** verification run of the combined test suite at the Step 12 — Saves and Settings commit, on the Mini — the lane's standing seat for heavy suite runs (Gregory, Dec 26, 2026).

## Verdict

**CLEAN PASS. Test Files 10 passed (10) · Tests 183 passed (183) · 0 failed · 0 timed out.** Vitest-reported duration **68.72 s** (run started 20:57:51 EST, Dec 26, 2026).

Per file, from the run's own log:

- `src/engine/staffing.test.ts` — 17 passed
- `src/engine/instruments.test.ts` — 28 passed
- `src/engine/saves.test.ts` — 14 passed
- `src/engine/encyclopedia.test.ts` — 15 passed
- `src/engine/socialBooks.test.ts` — 35 passed
- `src/engine/marketEngine.test.ts` — 27 passed
- `src/engine/populationProvenance.test.ts` — 9 passed
- `src/engine/techTree.test.ts` — 24 passed
- `src/engine/eraProgression.test.ts` — 9 passed
- `src/engine/eraClose.test.ts` — 5 passed

Full log: [STEP-12-MINI-RUN-2026-12-26-v1.log](sandbox://workspace/stock-century-game/ts/STEP-12-MINI-RUN-2026-12-26-v1.log) (copied off the Mini before cleanup).

## What Was Run

- **Tree:** commit `6d4d6dfbd0ff93c4d667854a5ca5bb3668f1ef4d` ("Build saves and settings entire (Step 12)", branch `step-12-saves-settings`), exported with `git archive` from the local live tree at `~/workspace/stock-century-game/ts/repo` — committed content only; no working tree was taken. Archive 7,049,678 bytes, sha256 `c027afaad4c300703cf8300fe6bf6de0fbff092edaef966e5cf6cf4d73293d09`, hash re-verified on the Mini after the ferry.
- **Pin confirmed present in the exported tree:** `.nvmrc` reads `24.22.1`; `package.json` carries `"packageManager": "pnpm@10.34.10"`.
- **Staging on the Mini:** archive carried over the standing tailnet SSH route to `greg@100.85.192.5` (Calebs-M4-Mac-mini), extracted to `~/sd-step12-run-2026-12-26/tree`.
- **Tooling:** the Mini's standing install — Node v24.22.1 and pnpm 10.34.10 at `~/node-24.22.1` (bin placed on PATH for the session; versions confirmed during the run window — the pnpm version also appears in the install output; nothing installed or changed).
- **Install:** `pnpm install --frozen-lockfile` — clean, from the committed lockfile (852 ms).
- **The run:** `pnpm test` (the package's own script, `vitest run`) — exactly as configured, no raised timeouts, no skipped files, no retries. The run wrote to a log on the Mini under nohup, so the verdict never depended on the SSH session surviving. One cosmetic note: the wrapper script's own version/exit echo lines rendered blank in the log (its variables were expanded when the script was written, not when it ran); the install and test commands themselves ran exactly as configured, and the suite's own summary above is the verdict of record.

## Cleanup

The scratch tree on the Mini (`~/sd-step12-run-2026-12-26/`) and the staged archive (`/tmp/stocks-ts-6d4d6df.tar.gz` on both machines) were removed after the log was copied off — removal verified on both machines. The Mini was never slept and nothing else on it was disturbed. No code changes, no pushes — a verification run only.
