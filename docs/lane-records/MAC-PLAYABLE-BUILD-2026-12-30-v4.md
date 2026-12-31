# Mac Playable Build — December 30, 2026 (v4)

The build carrying everything landed since v3: the encyclopedia
seating, Bug Sweep 2 entire (the fix build, the seven rulings,
and the rulings build), and the Decisions Sweep's title-screen
save-failure line. Made on Gregory's own Mac, as v3 was; the
Mini stands retired from build work and was not touched.

## Two attempts

**First attempt — December 30, 2026, BLOCKED.** Commissioned
21:47 EST. The Mac (wmf3721) did not answer: three SSH attempts
over several minutes over the proven route each failed at the
same step — "proxy closed during CONNECT," before any SSH
handshake — a reachability failure, not credentials or seat.
Nothing was pushed, built, or written. The source head then
standing (548f4b7) was verified from this VM, and the attempt
stopped there, per the standing settlement that Apple work
waits for Gregory's Mac.

**Retry — December 31, 2026.** Gregory confirmed the Mac back
(02:18 EST) and the commission resumed entire. The route
answered at once.

## Head built from

`develop` at **1bbb7be8c96ac732b7338c20d0b767775f79823a** —
PR #54's merge (the title-screen save-failure line), verified
by git ls-remote against the repository before building. Main
stands at dd08310; of the two merges since, PR #53 is the CI
workflow and records only, so the one application change this
build carries beyond main is PR #54's title-screen line.
**This build was made from develop; no promotion was made or
implied by it.**

## Tree change since v3

bcc1792 → 1bbb7be: 14 files added, 46 modified, **zero
deletions and zero renames**. No ghost-file warning applies:
nothing the v3 tree carried was deleted or renamed, so
extracting v4 over the standing folder leaves no orphans.

## Seat and build

Gregory's Mac (wmf3721, greg@100.81.17.107 — the id_ed25519
key, the authenticated tailnet CONNECT helper). The develop
head was carried from this VM by a git push over the SSH
route into a side branch (side-v4-build) and checked out on
the Mac as develop — the seat now stands at 1bbb7be.
Toolchain as installed for v3 (Node v24.22.1, pnpm 10.34.10,
cargo/rustc 1.101.0, Xcode 27.3). Step 14's recipe ran as
proven: `pnpm install --frozen-lockfile`, then
`pnpm dlx @tauri-apps/cli@^2 build --bundles app` — build
exit 0. Build log: mac-build-2026-12-30-v4/
MAC-BUILD-2026-12-30-v4.log.

## Verification

- **Bundle:** `Stocks Dynasty — Era 1.app`, 17.10 MiB
  complete — Contents/MacOS/stocks-dynasty-era1 present at
  17,798,624 bytes (v3: 17,782,112), Mach-O 64-bit arm64;
  Info.plist reads identifier
  com.varnumenterprises.stocksdynasty.era1.
- **Currency:** the web build inside this run carries the
  newest work. Named marks found in the built assets:
  "could not be saved just now" (the standing save-failure
  notice, on the title screen as of PR #54) and "The Morning
  Report" (the Assistant's Report, Capstone 1).
- **Launch proof:** as in v3, the bundled binary was executed
  directly on the seat: the process stood through twenty
  seconds of checks with an empty log — no error and no
  crash — then was quit by hand, cleanly. No screenshot is
  available from the SSH seat; the evidence is the standing
  process and its log, stated as exactly that.

## Delivery

Packaged on the Mac with ditto (resource-fork safe, parent
kept) as **StocksDynasty-Mac-2026-12-30-v4.zip** (9,599,301
bytes), standing in **~/Downloads on Gregory's Mac** beside
v1, v2, and v3, which stand untouched. SHA-256 at both seats,
identical:
**4f3ede036aa4db48d7a67d613b68789fa903ceb58aa3aa6c77365b5299de4bb9**
(Gregory's Mac and this VM read the same hash; the zip's
listing shows the .app and its binary inside). A copy also
stands at ~/workspace/stock-century-game/ts/
mac-build-2026-12-30-v4/ on this VM.

## First open

The app is unsigned and not notarized (a personal build, as
v1–v3 were). On Gregory's Mac: unzip, and the first time,
**right-click the app → Open** and confirm — after that first
open it launches normally. If macOS still refuses, the
standing remedy is System Settings → Privacy & Security →
Open Anyway. The distribution HOLD stands untouched; this is
Gregory's own play copy, not a release.
