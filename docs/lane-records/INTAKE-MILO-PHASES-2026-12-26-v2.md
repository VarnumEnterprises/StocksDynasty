# Intake — The "Milo Phases" ZIPs (Dec 26, 2026) — v2

*v2 supersedes v1: §2's attribution is corrected on Gregory's word, and §6 is rebuilt
in the helpful / less-useful sort Gregory directed for Manus material. All other
sections stand as verified in v1.*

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

**Attribution:** none inside the files — no author is named, and "Milo" in the titles
is the addressee, not the author. Provenance stands on Gregory's word in the
Development chat: the package is from **Manus**, his QA counterpart and brainstorming
partner, whose material arrives in this lane from time to time under his standing
instruction — analyze it, use what is helpful, and present the rest to him. The plan
calls itself "the approved branch migration plan," but no approval, date, or approver
stands anywhere in the material itself; see §6(b) on that claim.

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

## 6. Assessment — Sorted as Gregory Directed for Manus Material

**Bottom line: nothing here needs executing now, and nothing enters the running
sequence. The helpful items are small, real, and bankable for later; the doubtful
items are the package's two big proposals, which contradict rulings Gregory gave
today. The second set is the one to put in front of him.**

### (a) Helpful — What the Adopted Line Can Use

- **The toolchain pin (Phase 2).** Verified genuinely missing: no `packageManager`
  field, no `engines`, no `.nvmrc` in the standing tree. Pinning the already-validated
  Node 24.22.1 / pnpm 10.34.10 is cheap, safe, and makes every future clone and CI run
  reproducible. *Where it lands:* repo hygiene at any quiet moment from a clean clone,
  or folded into Step 14 (Hardening) at no extra cost.
- **CI on every push (Phase 3, concept and check names).** An independent
  typecheck / unit-tests / build check on GitHub's runners would catch what this
  machine's loaded test runs cannot, and the package's discipline of recording exact
  check names is sound. *Where it lands:* after the sequence closes, or alongside
  Step 14 — and only with the §5 ordering fix (pnpm set up before setup-node's pnpm
  cache), and once Gregory settles which branch model CI watches.
- **The preflight script as a standing gate (Phase 1).** Its four-command gate is the
  same one every step already runs, so it adds no new check — but as a single guarded
  script (clean-tree stop, SHA-divergence stop, lockfile stop) it is a tidy reusable
  runner for clean-clone verification, in the same spirit as the lane's Mini runs.
  *Where it lands:* the lane's verification habits, no step required.
- **The guarded-change craft.** The Phase 4 script's dry-run default and its
  post-change SHA-invariance proof are good patterns, consistent with this lane's
  read-back discipline. Worth keeping as a model whatever Gregory decides about the
  change itself.
- **The question the package raises.** Whether `main` should become a production
  branch fed by pull requests is a legitimate question for a repo that will one day
  ship — Manus has usefully forced it onto the table. It is a question, though, not
  an answer; see (b).

### (b) Less Useful or Doubtful — For Gregory's Eyes

- **The "approved" claim fails verification.** The package calls itself "the approved
  branch migration plan," but no approval stands in the record available to this
  lane. The rulings Gregory actually gave today (Dec 26) set a different practice:
  each step's commit placed on **both main and develop**, pushed directly on landing.
  If approval was given somewhere outside this lane's record, it does not show in the
  material, and the plan as written does not match the practice his recorded rulings
  produced.
- **The branch policy contradicts those rulings.** `develop` as the integration
  branch, `main` as production, all work landing by feature branch and pull request,
  nothing merging to `main` — adopting this mid-sequence would change how Steps 8–14
  land, against the placement Gregory set hours earlier, on no ruling in this lane.
- **Phase 4 (default branch → `develop`) is unruled.** Gregory has never been asked
  the default-branch question in this lane; his rulings covered placement only. The
  package's own precondition — repository-owner approval — is unmet, so by its own
  terms Phase 4 cannot begin.
- **The CI template as supplied is untested and carries a defect.** Every job runs
  `actions/setup-node` with pnpm caching before pnpm is installed; as ordered, the
  jobs risk failing at setup. Nothing in the package shows the workflow was ever run.
  A QA deliverable that has not itself passed its own gate earns a flag, not adoption.
- **Phase 1's premise is already stale.** Its preflight stops on a dirty tree, and
  the standing tree is dirty right now with Step 8's uncommitted work. Run where a
  hurried executor would run it — in `ts/repo` — it stops immediately; its "clean
  clone" wording is the only thing between it and that stop.
- **The plan is incomplete as delivered.** Phases 5–6 (branch protections, required
  checks and reviewers) are the phases that would make the pull-request model binding,
  and they are referenced but absent. What arrived is the scaffolding of a workflow
  change without its enforcement half.
- **As QA, it duplicates.** Phase 1's verification is the same four commands every
  step already runs locally, and the combined suite already stands proven on the Mini
  (82 of 82). Manus's strongest lane is findings the adopted line has not already
  covered; this package covers none.

**Recommended handling:** bank (a) — the pin and the CI concept — for Step 14 or the
post-sequence seam, present (b) to Gregory as it stands, and execute nothing. If he
wants the branch-model question decided, it is one ruling: keep today's direct-push
practice, or adopt the pull-request model with its protections — and that ruling,
not this package, is what would authorise Phases 3–6.
