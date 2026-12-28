# Operating Procedure

Adopted Dec 27, 2026 (Manus migration packet, Phase 7, applied with the
branch-protection correction Gregory approved the same day).

## Feature work

```bash
git switch develop
git pull --ff-only origin develop
git switch -c feature/<short-name>
# implement and test
pnpm run typecheck
pnpm run test
pnpm run build
git push -u origin feature/<short-name>
```

Open a pull request targeting `develop`. The PR must include:

- Summary and rationale.
- Systems affected.
- Tests and build results.
- Gameplay, UX, or balance implications.
- Known limitations.
- Screenshots or recordings for visible changes.
- Acceptance criteria.

No implementation work is pushed directly to `main`.

## Production promotion

A production promotion is a separate pull request from `develop` to `main`,
prepared only after the Phase 8 preflight runs clean, and merged only on
Gregory's explicit production approval. CI success is not production
approval, and approval is never inferred from a passing check.

## Branch protection (Phases 5–6, as corrected)

Both `develop` and `main` require a pull request, the three CI checks
(`typecheck`, `unit-tests`, `build`) passing on the branch head, and
conversations resolved; force-pushes and branch deletion are disabled.
The packet's required approving review and admin enforcement were removed
on Gregory's ruling: on a one-person repository they can lock the owner
out of his own merges. The pull-request discipline stands as practice
and as settings; the approval is Gregory's word, given in chat.
