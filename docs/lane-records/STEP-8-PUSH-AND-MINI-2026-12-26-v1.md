# Step 8 — Push and Mini Suite — 2026-12-26 — v1

Two standing duties for the adopted TypeScript line, executed in order under Gregory's Dec 26, 2026 rulings: each step's commit pushes to main and develop; heavy suite runs go to the Mini.

## 1. Push — Step 8 (5563d94) to Main and Develop

- **Pushed:** the live tree's standing head `5563d949c23321d07bc522873e36d4aacb05ad16` (Step 8) from `~/workspace/stock-century-game/ts/repo` to the `github` remote (VarnumEnterprises/StocksDynasty), plain fast-forward pushes, no force — both branches advanced `7767849..5563d94`. Pushes authenticated through gh signed in as varnent.
- **Read back** (`git ls-remote github`, after the pushes — the evidence, not the push output alone):
  - main == `5563d949c23321d07bc522873e36d4aacb05ad16`
  - develop == `5563d949c23321d07bc522873e36d4aacb05ad16`
  - flutter-reference == `246918066a1d3fd76783357b978a9d99c4e8770b` (2469180, the Flutter line's final head, undisturbed)

## 2. Combined Suite on the Mini — Clean Pass

**Verdict: CLEAN PASS. Test Files 6 passed (6) · Tests 117 passed (117) · 0 failed · 0 timed out.** Vitest-reported duration **69.69 s** (run started 18:57:22 EST, Dec 26, 2026; exit code 0).

Per file, from the run's own log:

- `src/engine/staffing.test.ts` — 17 passed
- `src/engine/socialBooks.test.ts` — 35 passed
- `src/engine/marketEngine.test.ts` — 27 passed
- `src/engine/techTree.test.ts` — 24 passed
- `src/engine/eraProgression.test.ts` — 9 passed
- `src/engine/eraClose.test.ts` — 5 passed

Full log banked beside this report: STEP-8-MINI-RUN-2026-12-26-v1.log (copied off the Mini before cleanup).

## What Was Run

- **Tree:** the committed head `5563d94` only, exported with `git archive` (6,848,764 bytes) — committed content only; the working tree was never taken.
- **Staging on the Mini:** archive carried over the standing tailnet SSH route to `greg@100.85.192.5` (Calebs-M4-Mac-mini), extracted to `~/sd-step8-run-2026-12-26/tree`.
- **Tooling:** the Mini's standing install — Node v24.22.1 and pnpm 10.34.10 at `~/node-24.22.1` (bin placed on PATH for the session; nothing installed or changed).
- **Install:** `pnpm install --frozen-lockfile` — clean, from the committed lockfile.
- **The run:** `pnpm test` (the package's own script, `vitest run`) — exactly as configured, no raised timeouts, no skipped files, no retries. The run wrote to a log on the Mini under nohup, so the verdict never depended on the SSH session surviving.

## Cleanup

The scratch tree on the Mini (`~/sd-step8-run-2026-12-26/`) and the staged archive (`/tmp/stocks-ts-5563d94.tar.gz` on both machines) were removed after the log was copied off — removal verified on the Mini. The Mini was never slept and nothing else on it was disturbed. No code changes — the push and a verification run only.
