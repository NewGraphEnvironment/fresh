# Plan review: #357, local database build checks

Blockers raised: 2
Owner forks: 0

Reviewed 2026-12-21 by a separate read-only reviewer, before the baseline commit. The main claims were reproduced before folding.

1. **Blocker, folded.** A bare `docker compose` command in this worktree acts on the live database. Reproduced with `docker compose config` and `ps`. Phase 1 now writes `instance.sh`, the only caller of compose, and the plan forbids a bare call.
2. **Blocker, folded.** The draft said the watershed error ended with `drop_exbc` and not with the tie-break migration. The rework ends it too: its `fwa_upstreambordercrossings()` clamps the fraction, and the 2026-10 sweep shows it. The key, the test comments, the correction to #336 and Phase 4's states now say either. `research/fwa_point_snap.md` is added to Phase 3.
3. **Gap, folded.** The rerun rule accepted a half-applied schema. It now keys on `uq_species_code`, which the last schema file adds; that constraint is on the live database.
4. **Gap, folded.** A rerun replaces stored observations. The README and usage text say so.
5. **Acceptance, folded.** The trial test could skip when a trial applied nothing. It now fails unless the database already has both behaviours, and Phase 4 states its expected result.
6. **Assumption, folded.** fwapg's `newgraph` can move. Its commit is pinned, with a check for a newer one.
7. **Gap, folded.** The smoke test now gives the command that loads the schema alone.
8. **Gap, folded into the split issue.** The vignette, the script's header and `frs_default_cols()` also name the unfilled view.
9. **Acceptance, folded.** The comparison now has a rule: every shared key placed differently is listed and classed.
10. **Assumption, folded in part.** The table `bc2pg` makes is compared with the live one before the long load. Declined: that bcdata falls back to no primary key when its key list cannot be fetched. Its code raises there.
11. **Ordering, folded.** The list of what not to edit during the load covers `run.sh` and merges.
12. **Gap, folded.** The command that sets `T` is written out.
13. **Scope, folded.** No fork for the owner was found. What `FRESH_FWAPG_CURRENT=true` certifies after the change is stated under the decisions.

## Files the plan names

docker/load.sh
docker/README.md
docker/docker-compose.yml
tests/testthat/helper-db.R
tests/testthat/helper-test_names.R
tests/testthat/test-frs_fwapg_gate.R
tests/testthat/test-frs_migration_trial.R
tests/testthat/test-test_table_names.R
CLAUDE.md
NEWS.md
research/fwa_point_snap.md
data-raw/logs/docker_rebuild_324/run.sh
data-raw/logs/docker_rebuild_324/second.yml
data-raw/vignette_subbasin_query.R
vignettes/subbasin-query.Rmd
