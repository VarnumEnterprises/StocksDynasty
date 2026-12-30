# Intake — The Manus "Final Phases" ZIP (Dec 26, 2026) — v1

**Material:** one ZIP uploaded to the Development chat —
`StocksDynasty_Milo_Final_Phases.zip` — extracted untouched to
`intake-milo-final-phases/`, where the extracts stand. This intake read every file
entire and executed nothing. It follows the first package's intake
(`INTAKE-MILO-PHASES-2026-12-26-v2.md`), whose Phases 5–6 were referenced but absent;
this ZIP is the packet that was missing. Provenance stands on Gregory's standing
framing: the material is from **Manus**, his QA counterpart and brainstorming partner,
and is sorted below as he directed — helpful first, the less useful or doubtful set
named for his eyes.

## 1. Inventory — Four Files

| File | Size | Kind |
|---|---|---|
| `MILO_FINAL_PHASES.md` | 5,661 B | Handoff document, Phases 5–9 |
| `phase5_6_protect_branches.sh` | 2,449 B | Branch-protection script (dry-run default, `--apply` to change) |
| `phase8_release_preflight.sh` | 1,349 B | Read-only promotion preflight |
| `phase9_verify_migration.sh` | 1,668 B | Read-only migration validation |

No game code, no data, no assets — repository administration again, like the first
package.

## 2. What the Packet Carries

Five phases, three scripts:

- **Phase 5 — Protect `develop`.** Pull request required, one approval, required CI
  checks `typecheck` / `unit-tests` / `build`, conversations resolved, no force-push,
  no deletion — applied by the protection script.
- **Phase 6 — Protect `main`.** The same settings on the production branch, with an
  explicit caution not to guess Gregory's GitHub username for any identity-specific
  reviewer restriction.
- **Phase 7 — Operating procedure.** Document only, no script: feature branches off
  `develop`, a stated pull-request content standard, no direct pushes to `main`.
- **Phase 8 — Production-promotion preparation.** A promotion is a separate
  `develop` → `main` pull request, prepared only after the supplied preflight runs;
  the phase stops and waits for Gregory's explicit production approval. The preflight
  script is read-only — verified by reading: it lists, compares, and reports, and
  performs no merge, tag, release, push, or setting change.
- **Phase 9 — Final validation.** A script that checks the default branch, both
  branches' existence and protection readability, prints each branch's protection
  summary, lists recent CI runs, and counts failures.

**Connection to Phases 1–4:** the packet assumes all of them complete. Its stated
preconditions require that `develop` is already the default branch (Phase 4), that CI
already runs successfully on `develop` with the exact check names known (Phase 3),
and that the pull-request model is already the working practice (Phase 2's road). Its
hard limits are well drawn and match this lane's own authority lines: no merge to
`main` from the packet, no tag or release without Gregory's explicit production
approval, no force-push, no weakening a failed check.

## 3. Verified Against the Repository (Read-Only, Dec 26, 2026)

- **Branch heads are exactly as this lane left them:** `main` == `develop` ==
  `5563d94` (Step 8, pushed this evening), `flutter-reference` == `2469180`. The
  packet does not misstate any SHA.
- **The default branch is still `main`.** Phase 4 has not been executed; execution of
  Phases 1–4 stands held at Phase 1 for Gregory's go-ahead on processing a fresh
  clone, and nothing in that package has run.
- **No branch is protected.** The branch list reports `protected: false` for all
  three branches, and the protection endpoints for both `main` and `develop` answer
  404 "Branch not protected." Phases 5–6 are entirely undone.
- **The named CI checks have never existed.** No `.github/workflows` stands on
  `develop` or `main`; no Actions run has ever been recorded on `develop`. The only
  workflow file anywhere in the repository is `mirror-to-gitlab.yml` on the
  `flutter-reference` branch — the Flutter line's mirror, whose runs are the only runs
  in the repo's history. The contexts the protection script would require —
  `typecheck`, `unit-tests`, `build` — are the job names from the first package's
  Phase 3 template, which was never installed and which the first intake found
  defective as supplied (pnpm caching ordered before pnpm is installed).
- **Phase 2's pin is still absent:** no `packageManager` field in the standing
  `package.json`, no `.nvmrc`.
- **Precondition audit:** every one of the packet's own Phase 5 preconditions is
  false today — `develop` is not the default branch, CI does not run on `develop`,
  and the check names are known only as names in an uninstalled template. By its own
  terms ("If any condition is false, stop and report it"), the packet cannot begin.

## 4. Assessment — Sorted as Gregory Directed for Manus Material

**Bottom line: the packet completes the arc the first intake found incomplete, and
its guardrails around Gregory's authority are genuinely good — but it describes a
repository that does not yet exist, two packets ahead of the ground, and its central
script as supplied would lock a one-person repository out of its own merges. Nothing
in it can start until Phases 1–4 have run, and Phases 5–6 should not be applied as
written even then without the reviewer question settled first.**

### (a) Helpful — Sound, Usable Material

- **The set is now complete.** The first intake's "incomplete as delivered" finding
  is answered: Phases 5–6 exist, and the migration arc now stands whole from
  preflight to validation. Whatever Gregory decides about the model, he is deciding
  on a full plan, not scaffolding.
- **The authority lines are right.** No production merge, tag, or release without
  Gregory's explicit approval; CI success is expressly not production approval;
  approval is never inferred from a passing check. That is exactly this lane's
  standing discipline, independently arrived at — the strongest thing in the packet.
- **The reviewer-identity caution.** Phase 6 refuses to guess Gregory's GitHub
  username and stops to ask for the exact identity before configuring anything
  identity-specific. Correct craft for QA material.
- **The Phase 8 preflight script is genuinely read-only and reusable.** Verified by
  reading: it performs no mutating operation of any kind. As a promotion-readiness
  snapshot (branch SHAs, comparison, open pull requests, working-tree state) it is
  useful under any branch model, whenever a first promotion is ever prepared.
- **The guarded pattern carries over.** The protection script keeps the first
  package's dry-run default and prints current state before proposing any change —
  the same caution the lane already practices.

### (b) Less Useful or Doubtful — For Gregory's Eyes

- **The packet's picture of the repo is a future state stated as its starting
  state.** Its preconditions present Phase 4's default-branch change and Phase 3's
  standing CI as facts to confirm; both are false, and execution of the first package
  has not begun — it stands held at Phase 1 awaiting Gregory's go-ahead on the clone.
  This packet is sequenced correctly and timed two packets early.
- **The required check contexts name checks that do not exist.** `typecheck`,
  `unit-tests`, and `build` have never reported on this repository. Applied as
  written, the protections would make every pull request unmergeable — a required
  check that never runs never goes green — and `strict: true` tightens that further.
  The names descend from a CI template the first intake already found defective and
  untested.
- **As supplied, the protection script can lock the owner out of his own
  repository.** It sets `enforce_admins: true` with one required approving review on
  both branches. GitHub does not let a pull request's author approve their own pull
  request, so on a one-person project the configuration as written can leave no one
  able to merge at all. The document concedes the shape of this in words — "if the
  team cannot supply a second reviewer, document that limitation" — but the script
  applies the lockout anyway rather than adapting the setting. This is the packet's
  most consequential defect.
- **Document and script disagree on `develop` approvals.** The document asks for one
  approval "where the repository's available reviewer model supports it"; the script
  hardcodes one approval for both branches — its branch conditional sets the same
  value on both sides and decides nothing. The softer, correct policy is in the
  prose; the harder one is in the code that would actually run.
- **Phase 9's script verifies less than its document claims.** The document's
  confirmation list includes a feature pull request targeting `develop` and a
  promotion pull request targeting `main`; the script never looks at pull requests at
  all. It prints each branch's protection summary for a human to eyeball but never
  asserts that force pushes or deletions are actually disabled, and its CI step
  passes on an empty run list. Run after a faulty protection pass, it could report
  success over the very settings it exists to catch.
- **Applying Phases 5–6 mid-sequence would break the sequence's own road.** The
  running steps land by direct push to `main` and `develop` — Step 9 is in the tree
  now. Protections requiring a pull request and an approval would reject those
  pushes outright. Whatever the model's merits at release time, adopting its
  enforcement half while the build sequence is still landing is a conflict with the
  work in progress, not a protection of it.
- **Phase 7 is thinner than the table of contents suggests.** It is a procedure
  section with no script and no check — reasonable in itself, but the "final phases"
  packet is three scripts covering five phases, and two of its phases (7, and 8
  beyond its preflight) rest entirely on an executor's compliance.

**Recommended handling:** bank the packet with the first one — the authority lines
and the Phase 8 preflight are worth keeping — and let the whole question wait on the
two decisions already in front of Gregory: his go-ahead on the held Phase 1
execution, and the branch-model ruling the first intake presented. If the
pull-request model is ever adopted, the reviewer configuration for a one-person
repository and the CI installation come first; the protections as scripted come
last, and not verbatim.
