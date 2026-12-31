# Plan review for #430

Blockers raised: 0
Owner forks: 0

A fresh reader took the plan against the issue, link's `DESCRIPTION` and the workflow, on
2026-12-30, before the baseline commit. Each finding was checked before it was folded.

1. **Gap, folded.** "No release" did not fit: `DESCRIPTION` is not in `.Rbuildignore`, so the
   pull request ships a file, and the merge would stop to ask. The reviewer thought the owner
   should choose. It is a mechanism, and 0.68.0's "No code change" bullet is the precedent, so
   the plan now takes a patch release with one bullet.
2. **Gap, declined.** `progress.md` points at a resume block that was not there yet. The park
   appends it before the baseline commit.
3. **Ordering, folded.** The plan now states the cost of link moving first: the check fails on
   every fresh pull request until fresh's tag follows.
4. **Assumption, folded.** The step that installs the base's dependencies is safe because it
   takes hard dependencies only, not because `gq` is already there. Confirmed: 26 packages, no
   `gq`.
5. **Assumption, folded.** PR #429 needs a new run, and bringing main into its branch is one way
   to start it, not the only one.
6. **Acceptance, folded.** The compare step can pass with no base results, so Phase 3 names the
   two lines to look for. The last run that passed has both, at 1894 tests each.
7. **Scope.** Nothing extra found. All three boxes in the issue are covered.

## Files the plan names

DESCRIPTION
NEWS.md
CLAUDE.md
.github/workflows/link-tests.yaml
.github/scripts/link_tests.R
vignettes/fwa-network-query.Rmd
vignettes/subbasin-query.Rmd
