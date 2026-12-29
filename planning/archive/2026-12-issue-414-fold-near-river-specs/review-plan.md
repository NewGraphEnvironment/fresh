# Plan review for #414

Blockers raised: 0
Owner forks: 0

Reviewer: a Plan-type agent, read the plan against the issue, comments, code and the other repos' origin/main (2026-12-28).

- Behaviour at the one internal call: no change. `pred_models` is always a non-empty subset of cw/mad; the export's check always passes there. Verdict: confirmed, recorded in the plan.
- Gap: the removed comparison loop covered more than NULL, unknown and none species (multi-species order, `models = character(0)`). Folded: Phase 2 pins each as a literal; the test is split and retitled.
- Gap: NAMESPACE and `man/` should show zero diff, not "not beyond the export's page". Folded.
- Ordering/Gap: Phase 2 has nothing red, and its third bullet was wrong. Folded: rewritten as green before and after.
- Gap: NEWS has no development heading (line 1 is the released 0.67.0). Probed: true. Folded.
- Ordering: the local link and knowledge checkouts are behind (link 0.114.1 takes the internal; knowledge 0.20.1). Folded: grep `origin/main`, and run link's suite with link at v0.115.1 or later.
- Scope: batch 27 is carried by move 21, not move 18. Probed: true. Folded.
- Phase 5 wording on the database path. Folded.
- Assumption: CLAUDE.md claims about `.frs_run_connectivity()` (one script in knowledge) and `.frs_near_river_walk_sql()` (`data-raw/walk_bank_check.R`) read at knowledge origin/main; confirm again at the build.
- Owner-fork candidates (keeping `models = character(0)` accepted; CLAUDE.md naming `.frs_near_river_walk_sql()`): decided as mechanism in the plan, since a fold changes no behaviour and the backlog text specifies the second.
- Historical logs under `data-raw/logs/docker_rebuild_324/` name the old test titles; left as history.

## Files the plan names

R/frs_habitat_predicates.R
R/frs_habitat_classify.R
R/utils.R
tests/testthat/test-link_exports.R
tests/testthat/test-near_river_rules.R
tests/testthat/test-near_river_inherit.R
CLAUDE.md
NEWS.md
NAMESPACE
_pkgdown.yml
