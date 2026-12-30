# Intake — The "Milo Phases" ZIPs (Dec 26, 2026)

**Material:** two ZIPs uploaded to the Development chat with no accompanying text —
`StocksDynasty_Milo_Phases1-2.zip` (3,177 bytes) and `StocksDynasty_Milo_Phases3-4.zip`
(4,562 bytes). Extracted untouched to `intake-milo-phases/` for this reading; the extracts
were removed once this report stood, and both ZIPs remain as delivered under
`~/workspace/user/files/`.

## 1. Inventory — Six Files, Documents and Scripts Only

| File | Size class | Kind |
|---|---|---|
| `MILO_PHASES_1_2.md` | document | Handoff instructions for Phases 1–2 |
| `milo_phase1_preflight.sh` | script | Phase 1 preflight and local verification |
| `MILO_PHASES_3_4.md` | document | Handoff instructions for Phases 3–4 |
| `ci.yml` | config | GitHub Actions workflow template (Phase 3) |
| `phase3_verify_ci.sh` | script | Read-only CI inspection via `gh` |
| `phase4_set_default_branch.sh` | script | Guarded default-branch change (Phase 4) |

No game code, no data, no assets, no tests. Nothing in either ZIP is runnable game
material, and nothing in it makes any claim about the game's data — there was therefore
nothing to check against the trial packs; the only factual claims are about the
repository's state, verified in §4 below.

## 2. What the Four Phases Are

The package is **not game development work**. It is a branch-workflow and
repository-hygiene migration plan for the GitHub repo
`VarnumEnterprises/StocksDynasty`, written as instructions addressed to an executing
agent ("Milo Handoff"), in four phases:

- **Phase 1 — Preflight and snapshot.** Fetch, confirm the working tree is clean,
  record `origin/main` and `origin/develop` SHAs (stopping if they differ), then run
  `pnpm install --frozen-lockfile`, `typecheck`, `test`, `build` and report the results.
- **Phase 2 — Reproducible toolchain setup.** On a feature branch off `develop`, pin the
  `packageManager` field in `package.json` and document the Node version (`.nvmrc` if
  that is the project convention), re-verify, commit, push, and open a pull request
  targeting `develop`. No dependency upgrades, no application changes.
- **Phase 3 — GitHub Actions CI.** Add the supplied `.github/workflows/ci.yml` (three
  jobs — typecheck, unit-tests, build — on pushes and pull requests to `develop` and
  `main`, checks only, no secrets, no deployment), via a pull request into `develop`,
  then confirm the checks run green and record their exact names.
- **Phase 4 — Default branch.** After CI stands green on `develop` and the repository
  owner approves, set `develop` as the repository's default branch using the supplied
  script, which dry-runs by default and, with `--apply`, PATCHes the setting and then
  verifies neither branch's SHA moved.

Phases 5–6 (branch protections, required checks and reviewers) are referenced as
deferred and are **not included** in the ZIPs.

**Branch policy the package assumes:** `develop` = development and integration,
`main` = production, all work landing through feature branches and pull requests into
`develop`, nothing merging to `main` in these phases.

**Attribution:** none inside the files. No author is named; "Milo" is the addressee, not
the author. The plan calls itself "the approved branch migration plan," but no approval,
date, or approver stands anywhere in the material. Who produced it cannot be established
from the files themselves.

**Craft:** the package is carefully built. Every phase carries explicit stop
conditions; the scripts refuse to proceed on a dirty tree, on diverging branch SHAs, or
on a missing lockfile; the Phase 4 script defaults to dry-run and proves SHA-invariance
after applying. This is cautious, competent operations work.

## 3. State of the Work

Documents and helper scripts only — a plan awaiting an executor. Nothing in it has been
run: there is no CI in the repo, no toolchain pin, and no default-branch change (all
verified in §4). This intake ran none of the scripts; the Phase 4 script in particular
was read, never executed, in either mode.

## 4. Verified Against the Repository (Read-Only, Dec 26, 2026)

- **The package's central factual premise is true.** At preparation time it expects
  `main` and `develop` to point to the same commit. Read back from the remote today:
  `main` == `develop` == `7767849` (Step 7), and `flutter-reference` == `2469180`,
  exactly as the repo move left them. The default branch still reads as `main`.
- **Phase 2's work is genuinely undone.** The standing `package.json` carries no
  `packageManager` field and no `engines`; there is no `.nvmrc`. The versions the line
  has validated (Node 24.22.1, pnpm 10.34.10, lockfileVersion 9.0) are the ones a pin
  would record — the handoff correctly refuses to guess them and demands validation
  first.
- **Phase 3's work is genuinely undone.** No `.github/workflows` exists in the tree.
- **The commands the plan runs all exist.** `typecheck`, `test`, and `build` scripts
  stand in `package.json` exactly as the handoff assumes.
- **One premise is already stale in the standing tree.** Phase 1 demands a clean
  working tree and stops otherwise. The standing tree at `ts/repo` is dirty at this
  moment — Step 8's uncommitted work (App.tsx, FoundingScreen, OfficeScreen,
  eraClose.ts, marketEngine.ts). The handoff's own wording ("from a clean clone")
  sidesteps this, but anyone running its preflight in the standing tree today hits its
  stop condition immediately.

## 5. Map Against the Adopted Line and the Settled Record

**Against the 15-step sequence:** no overlap. Steps 0–14 are game builds; this package
is repository administration and touches none of them. Its nearest neighbour is
Step 14 (hardening), and even there the overlap is only thematic. Nothing in the
remaining steps (8–14) needs anything in this package, and nothing in the package
advances any step.

**Against the design record (Decisions 1–261):** no contact. The package proposes
nothing about gameplay, data, presentation, or content, and contradicts no design
decision.

**Against Gregory's rulings on this repo — two real disagreements:**

1. **The branch policy contradicts the landing practice Gregory set today.** His
   rulings of Dec 26 placed each step's commit on **both main and develop**, pushed
   directly on landing, with no pull-request flow — and that is how Steps 0–7 now
   stand on the remote. The package's model (feature branches, pull requests into
   `develop`, `main` held as production and never merged to in these phases) is a
   different workflow. Adopting it would change how Steps 8–14 land, mid-sequence.
2. **Phase 4 asks for a ruling Gregory has not given.** He ruled on branch
   *placement* (main and develop; not maintain; Flutter preserved) and on nothing
   else. The default branch was never raised. The package itself concedes the point —
   its Phase 4 preconditions include "the repository owner has approved changing the
   default branch" — and that approval does not stand in the record.

**Agreements worth noting:** the package's caution matches the lane's standing habits
(stop lines, read-backs, no force-push, no history rewriting); its Phase 1 verification
is the same four-command gate every step already runs; its refusal to guess the Node
version matches the line's validated-toolchain facts.

**One technical defect in the supplied CI template:** in all three jobs, `ci.yml`
runs `actions/setup-node` with `cache: pnpm` **before** `pnpm/action-setup` installs
pnpm. setup-node's pnpm caching needs the pnpm executable already in place, so the
jobs as ordered risk failing at the setup step. The standard fix is to run
`pnpm/action-setup` first. Minor and easily corrected, but the workflow should not be
adopted verbatim on the assumption it was tested — nothing in the package shows that
it was.

## 6. Assessment — What Gregory May Want to Do With These

**Bottom line: set the package aside as a proposal awaiting his ruling; adopt nothing
from it into the running sequence, and execute none of it on this intake.** Reasons:

- It is not game work and unblocks nothing. The sequence's remaining steps neither
  need CI, a toolchain pin, nor a default-branch change, and each step already proves
  itself with the same four commands the package's Phase 1 would run.
- Its two consequential proposals — the pull-request landing model and the
  default-branch change — are workflow decisions that belong to Gregory, and the
  first of them runs against the placement practice he set today. Neither should be
  adopted by an executor's initiative, which the package's own stop conditions and
  approval precondition appear to recognise.
- If Gregory does want the repo formalised, the salvageable order is: **Phase 2**
  (the toolchain pin) is cheap, safe, and useful at any time from a clean clone;
  **Phase 3** (CI) has real value as an independent check on every future push, once
  the setup-node/pnpm ordering is fixed and once it is decided whether CI watches the
  current direct-push practice or the package's pull-request model; **Phase 4** waits
  for his explicit word on the default branch, and **Phases 5–6** are not in hand to
  judge at all.
- Timing argues for waiting regardless: the standing tree is mid-Step-8, and the
  sequence is pushing to `develop` on every landing. Introducing a branch-workflow
  migration between steps would interleave two changes for no gain; if it is wanted,
  the natural seam is after Step 14 closes the sequence.
