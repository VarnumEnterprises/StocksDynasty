# Mac Playable Build — December 29, 2026 (v2)

The play build of broker autonomy (Decision 262, PR #25), cut the
same afternoon v1 landed so Gregory can play the new feature. The
v1 recipe was followed exactly; the Tauri form landed again.

## Head built from

`develop` at **c2c7d77e8f50fb3b651a47274ab4bb3fad35c329** — PR
#25's merge of feat/broker-autonomy into develop. **This build was
made from develop; Gregory has not promoted this work to main.**
Main still stands at a094add (the v1 build's head). An archive of
the exact commit (SHA-256
a9da545a97266e2f527ebbeab38696a3f21ef6c0cc8b3635463d8922c9e7cceb)
was carried to the build seat and hash-checked there before
extraction.

## Seat and build

The Mac Mini (Calebs-M4-Mac-mini, greg@100.85.192.5 — the
tavern_machines_ed25519 key, as v1 recorded; Gregory's Mac answers
on id_ed25519). Step 14's standing recipe with the standing
tooling (Node v24.22.1, pnpm 10.34.10, cargo/rustc 1.101.0):
`pnpm install --frozen-lockfile`, then
`pnpm dlx @tauri-apps/cli@^2 build --bundles app`. Build log:
mac-build-2026-12-29-v2/MINI-BUILD-2026-12-29-v2.log. Mini staging
was removed after delivery, per the cleanup rule; the zip stands
on Gregory's Mac and a copy on this VM (below).

## Verification

- **Bundle:** `Stocks Dynasty — Era 1.app`, 17.07 MiB complete —
  Contents/MacOS/stocks-dynasty-era1 present at 17,765,600 bytes,
  Mach-O 64-bit arm64; Info.plist reads identifier
  com.varnumenterprises.stocksdynasty.era1.
- **Currency:** the web build inside this run carries Decision
  262 — the built bundle's assets contain the autonomy week's
  notice text ("was at work this week", "under the house
  assignment"), which exists only at c2c7d77 and later.
- **Launch proof:** as in Step 14 and v1, the bundled binary was
  executed directly on the Mini: the process stood through a
  quarter minute of checks with no error and no crash (one benign
  NSXPC shared-listener line, the same line Step 14 and v1
  recorded), then was quit by hand, cleanly. No screenshot is
  available from the SSH seat; the evidence is the standing
  process and its log, stated as exactly that.

## Delivery

Packaged on the Mini with ditto (resource-fork safe, parent kept)
as **StocksDynasty-Mac-2026-12-29-v2.zip** (9.6 MB), carried to
Gregory's Mac (wmf3721, greg@100.81.17.107, the id_ed25519 key)
into **~/Downloads/**, beside v1, which stands untouched.
SHA-256 at every seat, identical:
**ed990d06a6de988db1770e07107f778294d0c69bd1ef27f6c273598f91213838**
(Mini, this VM, and Gregory's Mac read the same hash; the landed
zip's listing shows the .app and its binary inside). A copy also
stands at ~/workspace/stock-century-game/ts/mac-build-2026-12-29-v2/
on this VM.

## First open

The app is unsigned and not notarized (a personal build, as v1
was). On Gregory's Mac: unzip, and the first time, **right-click
the app → Open** and confirm — after that first open it launches
normally. If macOS still refuses, the standing remedy is System
Settings → Privacy & Security → Open Anyway.
