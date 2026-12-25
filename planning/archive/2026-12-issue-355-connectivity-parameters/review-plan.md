# Plan review of #355, backlog move 10 (2026-12-24)

Blockers raised: 1
Owner forks: 1

By a Plan agent, on the draft before the baseline. It read code and ran nothing on a database. The planning session checked B1, G1, G4, G5, G6, G7 and C1 against the code or by running them; the rest were read and accepted.

| finding | verdict |
|---|---|
| **B1 Blocker.** The live wide-path test cannot run on a `pg_temp` target or on the shared 2D fixtures, and reads the real network when `breaks_habitat` is `NULL` | Confirmed by reading `.frs_table_columns()`, `frs_col_generate()`, `R/frs_break.R` and the two fixtures. Folded into 1c: what the test's network needs is listed |
| **G1 Gap.** A copy of the streams table drops the indexes and would favour `MATERIALIZED` | Confirmed: the earlier capture script says the same. Folded into 1e |
| **G2 Gap.** Lake segments are a proxy for rearing segments | Folded: the count shortlists, the rows entering the step decide |
| **G3 Gap.** The statement's target already holds the downstream trace's rows | Folded: an empty target per run |
| **G4 Gap.** Two builds of one group overwrite each other's working tables | Confirmed. Folded: one build per group |
| **G5 Gap.** The slow bucket insert was also seen on lake rearing, and there are three inserts | Confirmed in #325's archive. Folded: all three, both buckets |
| **G6 Gap.** A cell of spaces is still not blank | Confirmed: the near_river columns are read with `trimws()`. Folded |
| **G7 Gap.** The link suite method is not where the plan pointed | Confirmed: #318's README has the result only. Folded: the script is named |
| **G8 Gap.** #353's append case is untested | Folded |
| **O1 Ordering.** `man/` must be regenerated in the commit that changes roxygen | Folded |
| **O2 Ordering.** link's base run was listed twice | Folded: the base in Phase 1, the branch in Phase 3 |
| **A1 Assumption.** Rules built in memory skip the loader | Folded into the decision and the code comment |
| **A2 Assumption.** The baseline's rearing directions are not `NA` | Folded: `findings.md` corrected; the conclusion stands |
| **A3 Assumption.** An L rule with no rear ranges still differs from classify | Folded: one sentence in the docs |
| **Scope, decision 3 (#330, #362).** It changes what a caller of an exported function gets | An owner fork: now open decision 1. The other six decisions were judged not the owner's |
| **S1 Scope.** The alias argument is not needed | Folded: dropped |
| **C1 Acceptance.** A CSV column that is blank throughout reads as `NA`, so the test could pass before the change | Confirmed by running it. Folded: a second row has a direction |
| **C2 Acceptance.** "Faster" had no margin | Folded |
| **C3 Acceptance.** Two mutations missing | Folded |
| **C4 Acceptance.** "Never name `channel_width`" must be about one statement | Folded |

Confirmed by the review: no rules file in fresh or link is refused, link's experiment bundles included; the one-way refusal reaches every writer with the hole; no existing test expects the opposite.

## Files the plan names

R/frs_habitat.R
R/frs_params.R
R/frs_habitat_predicates.R
R/frs_habitat_overlay.R
R/frs_habitat_classify.R
R/frs_near_river.R
R/frs_classify.R
R/frs_break.R
R/frs_col_generate.R
R/utils.R
man/frs_habitat.Rd
man/frs_habitat_species.Rd
man/frs_habitat_connect.Rd
man/frs_habitat_overlay.Rd
man/frs_habitat_classify.Rd
NEWS.md
CLAUDE.md
research/id_segment_identity.md
docker/README.md
inst/extdata/parameters_habitat_rules.yaml
inst/extdata/parameters_fresh.csv
tests/testthat/test-frs_params.R
tests/testthat/test-frs_habitat_connect.R
tests/testthat/test-frs_habitat.R
tests/testthat/test-frs_habitat_predicates.R
tests/testthat/test-frs_habitat_overlay.R
tests/testthat/test-utils.R
tests/testthat/test-habitat_key_322.R
tests/testthat/test-sql_baseline_323.R
tests/testthat/helper-near_river.R
tests/testthat/helper-db.R
tests/testthat/helper-sql_baseline_323.R
tests/testthat/fixtures/sql_baseline_323.rds
tests/testthat/fixtures/predicates_0410
.github/workflows/link-tests.yaml
