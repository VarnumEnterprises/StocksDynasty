# Mac Playable Build — December 29, 2026 (v1)

Gregory's word, Dec 29, 2026: "build a version of game I can play on
this mac." The Tauri form landed; the web fallback was not needed.

## Head built from

`main` at **a094add0f30b94185aacf03a5b79be26577551ba** — PR #24's
merge of develop into main, verified to contain develop's c1baf88
entire. An archive of that exact commit (SHA-256
4f21f2c739356d106e5342727b2ac112c4d3b118027d2dfd4edb059bec446c1c)
was carried to the build seat and hash-checked there before
extraction.

## Seat and build

The Mac Mini (Calebs-M4-Mac-mini, greg@100.85.192.5 — reached with
the tavern_machines_ed25519 key; the id_ed25519 key named in the
commission does not answer on the Mini, it answers on Gregory's
Mac). Standing tooling as Step 14 left it: Node v24.22.1, pnpm
10.34.10, cargo/rustc 1.101.0, Xcode on macOS 27.3. The build ran
Step 14's own recipe: `pnpm install --frozen-lockfile`, then
`pnpm dlx @tauri-apps/cli@^2 build --bundles app` — the web build
ran inside the shell's beforeBuildCommand, the Cargo release build
finished in 29.20 s, and the bundler produced the .app. Build log:
mac-build-2026-12-29/MINI-BUILD-2026-12-29.log. Mini staging was
removed after delivery, per the cleanup rule; the zip stands on
Gregory's Mac and a copy on this VM (below).

## Verification

- **Bundle:** `Stocks Dynasty — Era 1.app`, 17 MiB complete —
  Contents/MacOS/stocks-dynasty-era1 present at 17,749,088 bytes,
  Mach-O 64-bit arm64; Contents/Resources with the app icon;
  Info.plist reads identifier com.varnumenterprises.stocksdynasty.era1,
  version 1.0.0.
- **Currency:** the web build inside this run carries the December 28
  work — its bundle contains Peru's election desk text ("Take the
  Adjustment"), which did not exist at Step 14's proof.
- **Launch proof:** as in Step 14, LaunchServices cannot run from an
  SSH seat, so the bundled binary was executed directly on the Mini:
  the process stood for a quarter minute of checks with no error and
  no crash (one benign NSXPC shared-listener line, the same line
  Step 14 recorded), then was quit by hand, cleanly. No screenshot
  is available from the SSH seat; the evidence is the standing
  process and its log, stated as exactly that.

## Delivery

Packaged on the Mini with ditto (resource-fork safe, parent kept) as
**StocksDynasty-Mac-2026-12-29-v1.zip** (9.1 MB), carried to
Gregory's Mac (wmf3721, greg@100.81.17.107, the id_ed25519 key) into
**~/Downloads/**. SHA-256 at every seat, identical:
**591bc057a542f107bccc8341b523c651226981b434e49a8cccfc199b192bc84c**
(Mini, this VM, and Gregory's Mac read the same hash; the landed
zip's listing shows the .app and its binary inside). A copy also
stands at ~/workspace/stock-century-game/ts/mac-build-2026-12-29/
on this VM.

## First open

The app is unsigned and not notarized (a personal build, as Step 14's
proof was). On Gregory's Mac: unzip, drag the app wherever he keeps
such things (Applications is fine), and the first time, **right-click
the app → Open** and confirm — after that first open it launches
normally. If macOS still refuses, the standing remedy is System
Settings → Privacy & Security → Open Anyway.
