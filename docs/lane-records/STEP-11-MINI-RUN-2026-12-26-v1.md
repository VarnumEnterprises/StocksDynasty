# Step 11 — Mini Suite Run — 2026-12-26 — v1

**Purpose:** verification run of the combined test suite at the Step 11 commit, on the Mini — the lane's standing seat for heavy suite runs (Gregory, Dec 26, 2026). Verification only — no code changes, no pushes.

## Verdict

**CLEAN PASS. Test Files 9 passed (9) · Tests 169 passed (169) · 0 failed · 0 timed out.** Vitest-reported duration **69.03 s** (run started 20:32:54 EST, Dec 26, 2026; exit code 0).

Per file, from the run's own log:

- `src/engine/staffing.test.ts` — 17 passed
- `src/engine/instruments.test.ts` — 28 passed
- `src/engine/encyclopedia.test.ts` — 15 passed
- `src/engine/socialBooks.test.ts` — 35 passed
- `src/engine/marketEngine.test.ts` — 27 passed
- `src/engine/populationProvenance.test.ts` — 9 passed
- `src/engine/techTree.test.ts` — 24 passed
- `src/engine/eraProgression.test.ts` — 9 passed
- `src/engine/eraClose.test.ts` — 5 passed

Full log: [STEP-11-MINI-RUN-2026-12-26-v1.log](sandbox://workspace/stock-century-game/ts/STEP-11-MINI-RUN-2026-12-26-v1.log) (copied off the Mini before cleanup).

## What Was Run

- **Tree:** commit `0231b960936c58d4d2a39bc3009b7e77e96c95a3` ("Build the encyclopedia and descriptions machinery (Step 11)...", branch `step-11-encyclopedia`, head of the local tree), exported with `git archive` from the local clone at `~/workspace/stock-century-game/ts/repo` — committed content only; no working tree was taken. Archive 7,036,385 bytes, sha256 `815be02ad471a2faae08778135fd6bfc1110609602f1a275a536815633d9242d`, hash re-verified on the Mini after the ferry.
- **Pin confirmed present in the exported tree:** `.nvmrc` reads `24.22.1`; `package.json` carries `"packageManager": "pnpm@10.34.10"`.
- **Staging on the Mini:** archive carried over the standing tailnet SSH route (tailnet-connect3130 proxy helper) to `greg@100.85.192.5` (Calebs-M4-Mac-mini), extracted to `~/sd-step11-run-2026-12-26/tree`. Note: the address `100.81.17.107` named in the commissioning brief did not answer through the proxy (proxy closed during CONNECT); the Mini answered at `100.85.192.5`, the address in this lane's prior Mini run reports tonight, and the run went there.
- **Tooling:** the Mini's standing install — Node v24.22.1 and pnpm 10.34.10 at `~/node-24.22.1` (bin placed on PATH for the session; versions confirmed in the run's own output; nothing installed or changed).
- **Install:** `pnpm install --frozen-lockfile` — clean, from the committed lockfile (832 ms).
- **The run:** `pnpm test` (the package's own script, `vitest run`) — exactly as configured, no raised timeouts, no skipped files, no retries. The run wrote to a log on the Mini under nohup, so the verdict never depended on the SSH session surviving.

## Cleanup

The scratch tree on the Mini (`~/sd-step11-run-2026-12-26/`) and the staged archive (`/tmp/stocks-ts-0231b96.tar.gz` on both machines) were removed after the log was copied off — removal verified on the Mini. The Mini was never slept and nothing else on it was disturbed. No code changes, no pushes — a verification run only.
