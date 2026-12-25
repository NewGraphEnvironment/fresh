# Plan review: #398, backlog move 17

Blockers raised: 0
Owner forks: 0

One Plan reviewer, 2026-12-24, read-only, no database. Ten findings, all folded into `task_plan.md`; none raised a new question for the owner (findings 4 and 5 reworded the two already there).

1. **Gap: open decision 2 (b) skipped the knit but still changed the vignette.** True: the page would show a query its bundle did not come from. Folded: under (b) Phase 3 changes nothing and becomes its own issue; the connection is now checked first.
2. **Acceptance: under (b) the pull request still closed #398 while #390 stayed open and already placed.** True. Folded: the split issue carries the rebuild and #390 closes with a pointer.
3. **Acceptance: the vignette will not say what changed on the map.** #398's line can be read that way; #390 asks only that it be said. Decision kept, with the reading named in the plan and in the pull request.
4. **Gap: decision 1 (b) claimed too much.** True: a compose file cannot compute a name from its path (#398), so a plain `docker compose` still makes the mistake, and an existing container is not adopted by a new project. The second half is how Compose is documented to work, not run here. Reworded.
5. **Gap: decision 2 did not say where the connection steps are, or that (b) can be undone.** Reworded.
6. **Assumption: an observations-only refresh was not mentioned.** Folded as a decided line with its reason: the script stops at the road layers first, and could not reproduce such a bundle.
7. **Acceptance: no search for the old view after Phase 3.** Folded as that phase's last box.
8. **Acceptance: the missing override file cannot be shown with `docker compose config`, since neither checkout has one.** Confirmed. Reworded, and read from `docker/.gitignore` instead.
9. **Gap: the clone paths are relative too.** Confirmed with a copy of the compose file in another directory. Folded, and the count dropped.
10. **Gap: `NEWS.md` did not mention the preset's removal.** Folded. The one use outside fresh was read and already fails for another reason.

Checked and found true by the reviewer: no caller in fresh or link gives both `threshold` and `classes`, and no test or frozen statement does; the help text belongs on `classes` only; the preset's removal breaks one assertion, which the plan changes; the vignette's counts are computed and its caption does not go stale; the Compose table in `findings.md`.

## Files the plan names

R/frs_break.R
R/frs_feature_find.R
R/frs_feature_index.R
R/frs_network.R
man/frs_break_find.Rd
man/frs_break.Rd
man/frs_break_validate.Rd
man/frs_feature_find.Rd
man/frs_feature_index.Rd
tests/testthat/test-frs_break.R
tests/testthat/test-frs_network.R
tests/testthat/test-sql_baseline_85.R
data-raw/vignette_subbasin_query.R
data-raw/vignette_shared.R
vignettes/subbasin-query.Rmd
inst/extdata/subbasin_data.rds
inst/issues/design-habitat-models.md
docker/README.md
docker/docker-compose.yml
docker/.gitignore
CLAUDE.md
NEWS.md
planning/backlog.md
