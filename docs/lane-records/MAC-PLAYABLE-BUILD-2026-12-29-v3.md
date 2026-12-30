# Mac Playable Build — December 29, 2026 (v3)

The closing build of December 29, 2026, carrying the whole tech
remedy — all eleven remedy families, both capstones, broker
autonomy, the standing-alone strikes, Peru's announcement, and
Decision 79's links. The first Mac build made on Gregory's own
Mac; the Mini stands retired from build work and was not touched.

## Head built from

`develop` at **bcc17924c2435e0227c28bf621bb45f35f0e869c** — PR
#45's merge of feat/staff-competition into develop. **This build
was made from develop; Gregory has not promoted this work to
main.** Main still stands at a094add (the v1 build's head).

## Seat and build

Gregory's Mac (wmf3721, greg@100.81.17.107 — the id_ed25519 key).
The seat's clone stands at ~/build-placement-work/stocks-dynasty;
its GitHub fetch stands refused in a non-interactive seat (its
dedicated key does not answer without its agent), so the develop
head was carried from this VM by a git push over the same SSH
route into a side branch and checked out on the Mac as develop —
the clone now stands at bcc1792, its tree clean. Tooling: Xcode
27.3 stood on the Mac; three pieces the Mini had were missing and
were installed user-level on the Mac for this build — **Node
v24.22.1** (official tarball, ~/tooling/node-v24.22.1), **pnpm
10.34.10** (corepack, per the repo's packageManager pin), and
**cargo/rustc 1.101.0** (rustup, user-level). Step 14's recipe ran
as proven: `pnpm install --frozen-lockfile`, then
`pnpm dlx @tauri-apps/cli@^2 build --bundles app` — build exit 0.
Build log: mac-build-2026-12-29-v3/MAC-BUILD-2026-12-29-v3.log.

## Verification

- **Bundle:** `Stocks Dynasty — Era 1.app`, 17.08 MiB complete —
  Contents/MacOS/stocks-dynasty-era1 present at 17,782,112 bytes,
  Mach-O 64-bit arm64; Info.plist reads identifier
  com.varnumenterprises.stocksdynasty.era1.
- **Currency:** the web build inside this run carries the whole
  remedy. Named marks found in the built assets: "The Morning
  Report" (the Assistant's Report, Capstone 1); "fourteen
  enlarged" (Family 1's enlarged board, fourteen names);
  "was at work this week" (broker autonomy, Decision 262);
  "Decide On The Desks" (Peru's election announcement).
- **Launch proof:** as in Step 14, v1, and v2, the bundled binary
  was executed directly on the seat: the process stood through
  twenty seconds of checks with an empty log — no error and no
  crash — then was quit by hand, cleanly. No screenshot is
  available from the SSH seat; the evidence is the standing
  process and its log, stated as exactly that.

## Delivery

Packaged on the Mac with ditto (resource-fork safe, parent kept)
as **StocksDynasty-Mac-2026-12-29-v3.zip** (9.6 MB), standing in
**~/Downloads on Gregory's Mac** beside v1 and v2, which stand
untouched. SHA-256 at both seats, identical:
**511bb6435376a691d74305c3fa036647d1291fe65a9cdb259b20bc09d610a049**
(Gregory's Mac and this VM read the same hash; the zip's listing
shows the .app and its binary inside). A copy also stands at
~/workspace/stock-century-game/ts/mac-build-2026-12-29-v3/
on this VM.

## First open

The app is unsigned and not notarized (a personal build, as v1
and v2 were). On Gregory's Mac: unzip, and the first time,
**right-click the app → Open** and confirm — after that first
open it launches normally. If macOS still refuses, the standing
remedy is System Settings → Privacy & Security → Open Anyway.
