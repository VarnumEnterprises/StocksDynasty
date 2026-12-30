# Step 0 — Tree Hygiene

**Date:** December 26, 2026 · **Sequence:** step 0 of the 15-step sequence Gregory approved in full on December 26, 2026 (register: `GAP-ANALYSIS-2026-12-26-v1.md`).
**Tree:** `~/workspace/stock-century-game/ts/repo/` · **Scope:** git init and first commit, the Manus strip, and proof. Local only — no remote was added and nothing was pushed; the repository's home is a separate question for Gregory.

## Commits

| # | Hash | Subject |
| --- | --- | --- |
| 1 | `f4968a3ca847d1764f101c1425be4768b25c462a` | Adopt the TypeScript build as the development line |
| 2 | `0927357856a2a1ba68bd177645a428cf31cc7bfe` | Strip the Manus hosting artifacts (Step 0 — Tree Hygiene) |

Commit 1 records the provenance in its body: the Manus handoff of December 26, 2026 — their HEAD `bfd60de` plus the uncommitted Client Book / New Issues / Venture Desk work — adopted as the game's development line per Decision 261 (design brief v130). It carries 59 files: the source tree, configuration, lockfile, and the `public/` assets exactly as received, under the new `.gitignore` below. The working tree stands clean after commit 2.

## The .gitignore Choices

The received `.gitignore` was replaced with a grouped, commented one:

- **Tracked:** all source (`src/`, `src-tauri/` source and manifests), configuration, `pnpm-lock.yaml`, documentation, and the `public/` assets (art, data packs, fonts) — the game's actual content.
- **Not tracked — dependencies:** `node_modules/`.
- **Not tracked — build outputs:** `site/`, `dist/`, `.vite/`, `coverage/`, `*.tgz`, `*.tsbuildinfo`, and `src-tauri/target/`. The prebuilt `site/` directory is Vite's configured production output (`build.outDir` in `vite.config.ts`): it is reproducible from the tracked source with `pnpm run build` — the intake had already proven the build reproduces the handoff's bundle exactly — so it is treated as output, not source. The received `.gitignore`'s `!site/**` exception was dropped on that reasoning. The physical `site/` directory remains on disk, freshly built by the proof run below; it is simply untracked.
- **Not tracked — local files:** `*.log`, `logs/`, `.env` / `.env.*` (with `!.env.example` preserved), and operating-system/editor files (`.DS_Store`, `._*`, `Thumbs.db`, `.idea/`, `.vscode/`).

## The Manus Strip

Everything named was removed; nothing had to be left behind, and nothing the game itself uses went with it:

- **`index.html`** — the three Manus preview meta tags and the entire inline postMessage bridge (the `manus-game-preview-status` / `manus-game-asset` listener and `window.__manusSetGamePreviewStatus`). Inert outside the Manus preview iframe, but it shipped in every production page.
- **`src/App.tsx`** — the bridge's `Window` declaration and its two status calls (`"ready"` / `"failed"`), dead code once the bridge is gone. The data-loading flow around them is untouched.
- **`vite.config.ts`** — the `manus-game-preview-bridge` plugin entire: the `/__manus__/game-status` endpoint, the `/__manus__/game-asset` endpoint, and the versioned preview-path rewrite, together with the Manus constants and the Node `fs`/`path` imports only the plugin used. The plugin was dev-server middleware only; the production build never passed through it. The remaining configuration (React plugin, `base`, server, build) is byte-for-byte the received values.
- **`public/manus-routes.json`** — deleted (inert routes list).
- **`public/__manus__/game-status`** — deleted (static status file, and its directory with it).
- **`.gitignore`** — the Manus-specific `.manus-logs/` ignore replaced with a generic `logs/`.

After the strip, a search of the tracked tree finds no `manus` or `__manus__` reference anywhere.

## Proof (after the strip, this VM)

| Check | Result |
| --- | --- |
| `pnpm run test` | **9 / 9 passed** (one file, `src/engine/marketEngine.test.ts`, including the 574-Saturday traversal) |
| `pnpm run typecheck` | **0 errors** (`tsc --noEmit`, exit 0) |
| `pnpm run build` | **Clean** (exit 0); the regenerated `site/` contains no Manus files or references |
| Dev server spot check | `pnpm run dev` serves the app (HTTP 200); `/__manus__/game-status` no longer answers with the status payload — the endpoint is gone |

No removal had to be reverted and no repair outside the strip's scope was needed. Step 1 (the Bankruptcy Road Build) is not begun.

---

*Step 0 performed December 26, 2026. The handoff original under `handoff-2026-12-26/` and the Flutter tree were not modified.*
