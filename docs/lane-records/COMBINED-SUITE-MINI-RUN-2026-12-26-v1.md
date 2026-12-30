# Combined Suite — Mini Run — 2026-12-26 — v1

**Ordered by:** Gregory, in the Stocks Dynasty — Development chat, Dec 26, 2026: "Run it on the Mini and keep doing other things here."
**Purpose:** the combined Vitest run has not completed cleanly on the Muse VM since Step 5 — repeated attempts fail on per-test timeouts alone under VM load, zero assertion failures, every file green standalone. This run is the formal attempt to close that caveat on a faster seat.

## Verdict

**CLEAN PASS. Test Files 4 passed (4) · Tests 65 passed (65) · 0 failed · 0 timed out.**
Vitest-reported duration **70.42 s** (run started 17:59:52 EST, Dec 26, 2026). The Step 5 caveat is closed: the combined suite, run whole and exactly as configured, passes entire on the Mini.

Per file, from the run's own log:

- `src/engine/marketEngine.test.ts` — 27 passed (1,166 ms)
- `src/engine/techTree.test.ts` — 24 passed (64,550 ms; the century traversal alone 64,544 ms)
- `src/engine/eraProgression.test.ts` — 9 passed (66,160 ms; the full-century traversal 64,872 ms; the loan-records test that timed out at its 5,000 ms limit on the VM passed here in 1,131 ms)
- `src/engine/eraClose.test.ts` — 5 passed (70,046 ms; the Legacy Report traversal 66,681 ms)

Full log: [COMBINED-SUITE-MINI-RUN-2026-12-26-v1.log](sandbox://workspace/stock-century-game/ts/COMBINED-SUITE-MINI-RUN-2026-12-26-v1.log) (copied off the Mini before cleanup; 1,740 bytes).

## What Was Run

- **Tree:** the committed head `ddda4cf` (Step 6) of `~/workspace/stock-century-game/ts/repo`, exported with `git archive` — committed content only. Step 7's uncommitted working-tree changes were not taken and not touched (15 modified files stood in the working tree before and after).
- **Staging on the Mini:** archive (6,704,773 bytes) carried over the standing tailnet SSH route to `greg@100.85.192.5` (Calebs-M4-Mac-mini), extracted to `~/sd-combined-run-2026-12-26/tree`.
- **Tooling:** the Mini carried no Node 24 (Homebrew Node 25.9.0 and Node 22 installs stand there). Installed into a tooling directory in the working account, following the Mini's standing pattern: **Node v24.22.1** at `~/node-24.22.1` with **pnpm 10.34.10** installed globally into it — the VM's standing versions. This tooling is left in place and named here; nothing else on the machine was disturbed, and the Mini was never slept.
- **Install:** `pnpm install --frozen-lockfile` — clean, from the committed lockfile.
- **The run:** `pnpm test` (the package's own script, `vitest run`) — no raised timeouts, no skipped files, no retries.

## Conditions

- The Mini was not idle: load averages at the run's start read 9.97 / 3.87 / 2.66 (a concurrent Step 7 combined run was in progress on the same seat), settling to 2.00 / 2.36 / 2.32 by the post-run check. The suite passed entire under that load — the long traversals that starve on the VM's 1.5 shared CPUs ran to completion here.
- The SSH session carrying the run dropped after the suite finished (the wrapper's own timing echo never returned); the run's log on the Mini was complete with its final summary, and the verdict above is read from that log, not from the dropped session. No re-run was needed or made.

## Cleanup

The scratch tree on the Mini (`~/sd-combined-run-2026-12-26/`) and the staged archive (`/tmp/stocks-ts-ddda4cf.tar.gz`) were removed after the log was copied off. The Mini is left as found apart from the Node 24.22.1 / pnpm 10.34.10 tooling at `~/node-24.22.1`, named above. No code changes, no commits — a verification run only.
