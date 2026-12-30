# Intake — The Manus "Complete Migration, Phases 1–9" ZIP (Dec 26, 2026) — v1

**Material:** one ZIP uploaded to the Development chat —
`StocksDynasty_Complete_Migration_Phases1-9.zip` — extracted untouched to
`intake-milo-complete/`, where the extracts stand. This intake read every file,
diffed every carried-over file against both earlier packages, and executed nothing.
It follows the two earlier intakes (`INTAKE-MILO-PHASES-2026-12-26-v2.md`, Phases
1–4; `INTAKE-MILO-FINAL-PHASES-2026-12-26-v1.md`, Phases 5–9). Provenance stands on
Gregory's standing framing: the material is from **Manus**, his QA counterpart and
brainstorming partner, and is sorted below as he directed — helpful first, the less
useful or doubtful set named for his eyes.

## 1. Inventory — Eleven Files

The ten files of the two earlier packages, plus one new cover document:

| File | Size | Origin |
|---|---|---|
| `STOCKSDYNASTY_MIGRATION_PACKET.md` | 2,379 B | **New — cover document** |
| `MILO_PHASES_1_2.md` | 5,506 B | Package 1, unchanged |
| `milo_phase1_preflight.sh` | 1,184 B | Package 1, unchanged |
| `MILO_PHASES_3_4.md` | 5,575 B | Package 1, unchanged |
| `ci.yml` | 1,856 B | Package 1, unchanged |
| `phase3_verify_ci.sh` | 846 B | Package 1, unchanged |
| `phase4_set_default_branch.sh` | 2,295 B | Package 1, unchanged |
| `MILO_FINAL_PHASES.md` | 5,661 B | Package 2, unchanged |
| `phase5_6_protect_branches.sh` | 2,449 B | Package 2, unchanged |
| `phase8_release_preflight.sh` | 1,349 B | Package 2, unchanged |
| `phase9_verify_migration.sh` | 1,668 B | Package 2, unchanged |

## 2. Supersession — Consolidation Only, No Revision

**Verdict: this ZIP is the two earlier packages consolidated under one new cover
document. It revises nothing.**

The evidence is mechanical, not interpretive. The first package's extracts were
removed after its intake stood, so its six files were diffed against fresh extracts
of the original ZIPs as delivered under `~/workspace/user/files/`; the second
package's extracts still stand and were diffed directly. **All ten carried-over
files are byte-identical to their earlier versions** — every diff empty, every file
size matching to the byte. No word, line, flag, or ordering in any document, script,
or template has changed.

The delta list is therefore one item long:

- **Added: `STOCKSDYNASTY_MIGRATION_PACKET.md`** — a cover document carrying a
  phase map (which files belong to which phases, and each phase group's purpose), a
  restatement of the safety rules, an eight-step execution order, and the closing
  note that the scripts "are not executed by creating this archive." It issues no
  new instruction and alters no existing one.

## 3. The Named Defects — Defect by Defect

Because nothing was revised, every defect the earlier intakes named stands exactly
as found. Each verdict below was re-checked against the texts in this ZIP, not
carried on trust:

- **The CI template's pnpm-ordering defect — STANDING.** `ci.yml` is byte-identical.
  In all three jobs, `actions/setup-node` with `cache: pnpm` still runs before
  `pnpm/action-setup` installs pnpm, so the jobs as ordered still risk failing at
  the setup step. The cover document does not mention it.
- **Phase 6's lockout risk and hardcoded approval — STANDING.**
  `phase5_6_protect_branches.sh` is byte-identical. It still submits
  `enforce_admins: true` with `required_approving_review_count` driven by an
  `APPROVALS` variable that its branch conditional sets to **1 on both sides** —
  `main` and `develop` alike — so on a one-person repository where an author cannot
  approve their own pull request, the configuration as written can still leave no
  one able to merge, and the document's softer conditional policy ("one approval
  where the repository's available reviewer model supports it") is still overridden
  by the script that would actually run.
- **Phase 9's verification gaps — STANDING.** `phase9_verify_migration.sh` is
  byte-identical. It still never looks at pull requests (though its document's
  confirmation list includes a feature PR and a promotion PR), still prints each
  branch's protection summary for a human to eyeball without asserting that
  `allow_force_pushes` or `allow_deletions` are actually disabled, and its CI step
  still only lists recent runs — an empty run list still passes.
- **The "approved plan" framing — STANDING in the body, not repeated on the
  cover.** `MILO_PHASES_1_2.md` still opens by directing execution of "the approved
  branch migration plan," verbatim; no approval stands in this lane's record, and
  Gregory's actual Dec 26 rulings set a different landing practice. The new cover
  document, to its credit, does **not** repeat the claim — it calls the contents
  "the complete migration plan" for "the intended development and production
  workflow" and states plainly that no merge to `main` and no tag or release may
  happen without Greg's explicit production approval. The wrapper is accurate; the
  claim it wraps is unchanged.
- **Stale repo-state claims — NOTHING NEW, NOTHING CURED.** The package states no
  commit SHA anywhere (a search of every document and script finds none), so there
  is no new figure to be stale. The second package's precondition picture — Phases
  5–9 written as though `develop` were already default and CI already standing —
  is unchanged because the documents are unchanged; as of the second intake those
  conditions were false, and execution of Phases 1–4 has only just been released
  separately. The cover document itself makes no claim about the repository's
  current state; it describes purpose and order only.

## 4. Assessment — Sorted as Gregory Directed for Manus Material

**Bottom line: a tidy consolidation, honestly labelled on its cover, that corrects
none of the defects the two earlier intakes put in front of Gregory. Everything
those intakes verified still applies word for word. The package's value is
packaging; its problems are inherited entire.**

### (a) Helpful — What This Package Improves or Settles

- **One self-contained archive.** The whole migration arc — preflight to final
  validation — now travels in a single ZIP with a phase map tying every file to its
  phase. An executor no longer needs two packets, or to know which arrived first,
  or that the second completed the first. The first intake's "incomplete as
  delivered" finding is now answered at the packaging level as well as the content
  level.
- **The cover's safety rules are the best one-page statement of the guardrails in
  any of the three packages.** No merge to `main` without Greg's explicit production
  approval; no production tag or release without explicit approval; no force-push,
  deletion, rename, or history rewrite; review dry-run output before `--apply`;
  confirm exact CI check names before making them required; do not guess reviewer
  identities or usernames; stop and report on any unexpected branch SHA, failed
  verification, missing permission, or ambiguous toolchain version. That is this
  lane's own authority discipline, restated cleanly — and, unlike the body it wraps,
  it makes no claim of an approval that does not stand in the record.
- **The cover is honest about its own nature.** "All scripts in this archive are
  handoff tools. They are not executed by creating this archive." No execution is
  implied, none was smuggled.
- **Consolidation without silent revision is itself a virtue.** Because every file
  is byte-identical, the two earlier intakes' verified readings — the agreements,
  the defects, the repo-state checks — all carry over without re-verification
  surprises. Manus changed the packaging and touched nothing else; there is no
  quiet edit to hunt for.

### (b) Less Useful or Doubtful — For Gregory's Eyes

- **Zero defects corrected.** The consolidated package was the natural moment to fix
  the CI ordering, adapt the protection script to a one-person reviewer model, and
  make Phase 9 verify what its document claims. None of that happened: all three
  defects stand verbatim (§3), and the cover document flags none of them. A reader
  who opens only the cover could reasonably take "Complete Migration" to mean
  revised and final; it is neither — it is the same texts under a new title page.
- **The "approved" claim survives inside.** The cover avoids it, but the first
  document an executor reads still calls the plan "the approved branch migration
  plan." The framing the first intake failed to verify is still the framing the
  execution handoffs carry.
- **The branch-model conflict is unchanged.** The cover states the model —
  `develop` as development and integration, `main` as production, work landing by
  feature branch and pull request — as "the intended development and production
  workflow." Intended by Manus; not ruled by Gregory, whose Dec 26 rulings placed
  each step's commit on both `main` and `develop` by direct push. Consolidation did
  not reconcile the package with the practice his recorded rulings produced, and
  Phase 4's own precondition — repository-owner approval of the default-branch
  change — remains unmet in the record.
- **The sequencing gap is unchanged.** Phases 5–9 still presume a repository state
  (default branch switched, CI standing and green, PR model in force) that does not
  exist until Phases 1–4 have run; that execution has only just been released
  separately. The complete package is complete as a plan and still cannot be run
  end to end from the ground as it stands today — its later phases wait on its
  earlier ones, exactly as the second intake found.

**Recommended handling:** treat this ZIP as the canonical copy of the Manus
migration plan — one archive, cover first — and retire the two earlier ZIPs to
history. Nothing in it changes any earlier recommendation: the defects in §3 are
the same items already in front of Gregory, and any execution (including the
Phases 1–4 run released separately) should carry the same corrections and cautions
the earlier intakes named — the CI ordering fix, the reviewer configuration settled
before protections are applied, and Phase 9 read as a summary printer, not a proof.
