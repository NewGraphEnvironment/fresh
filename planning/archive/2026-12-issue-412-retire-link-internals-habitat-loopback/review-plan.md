# Plan review for #412 (2026-12-25)

Blockers raised: 1
Owner forks: 0

A Plan agent read the plan against the issue, its members and the code they name. Each verdict below says how the finding was checked; "read" means the named lines were read, "rendered" a `docker compose config` on a scratch copy.

1. **Blocker, Acceptance: the Phase 2 mutation could not fail**, since the live test mocks `.frs_waterbody_tables()`. Confirmed (read). Folded: mutate `.frs_waterbody_pred()`; keep `.wide_params()` and `.wide_fresh()`, remove `.wide_lake_sql()`.
2. **Gap: an existing container keeps publishing on every interface** until recreated. Accepted: a container's ports are set when it is created. Folded into Phase 3 and the owed step.
3. **Assumption: an override's `ports:` entry is added beside the loopback one.** Confirmed (rendered, with and without `!override`, Compose 2.15.1). Folded.
4. **Assumption: `FRESH_DB_BIND=0.0.0.0` is IPv4 only.** Accepted. Folded as wording.
5. **Gap: no safe place to change the login.** Confirmed `docker/.gitignore` ignores the override file (`git check-ignore`). Folded.
6. **Gap: the knowledge package also takes `.frs_run_connectivity()`.** Confirmed (read). Folded into the `CLAUDE.md` step.
7. **Gap: leftovers in `test-link_exports.R`, `link_tests.R` and the workflow header.** Confirmed (read). Folded.
8. **Acceptance: the reach check had no method.** Confirmed `data-raw/break_exits_85_link_reach.R` (read). Folded with its expected output.
9. **Acceptance: the Phase 4 runs were underspecified** (doctored `compare`, two link checkouts, expected renames). Confirmed against `compare_runs()` (read). Folded.
10. **Scope: no steps if the owner chooses to warn first.** Folded as a written branch in Phase 2.
11. **Open decisions worded for the builder, and `frs_habitat()` not said to differ.** Accepted. Both reworded.
12. **Public text: tool versions and local setup.** Partly taken: "planning pane" and "installed" removed. The Compose version stays, as what the rendering was measured on.

## Files the plan names

.github/scripts/link_tests.R
.github/workflows/link-tests.yaml
CLAUDE.md
DESCRIPTION
NAMESPACE
NEWS.md
README.md
_pkgdown.yml
R/utils.R
R/frs_habitat.R
R/frs_habitat_classify.R
R/frs_habitat_predicates.R
man
tests/testthat/link_internals.R
tests/testthat/test-link_contract.R
tests/testthat/test-link_exports.R
tests/testthat/test-utils.R
tests/testthat/test-frs_habitat.R
tests/testthat/test-frs_habitat_connect.R
tests/testthat/test-frs_habitat_predicates.R
tests/testthat/helper-test_names.R
data-raw/rear_wetland_floor_check.R
data-raw/break_exits_85_link_reach.R
vignettes/habitat-pipeline.Rmd
docker/docker-compose.yml
docker/README.md
docker/.gitignore
