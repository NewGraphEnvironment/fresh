# Plan review: Backlog sweep 2026-12-25 (#411)

Blockers raised: 0
Owner forks: 0

A `Plan` agent read the plan, the draft of `planning/backlog.md`, the umbrella body, the member issues and the last pass, before the baseline commit. 11 findings, each probed before it was folded in; none declined.

1. **Ordering: the wrong order opens the database.** With the present compose file a bare port binds every interface, so a checkout holding an address in `FRESH_DB_PORT` must be updated before the value changes. Confirmed by the renders in `findings.md`. Folded into batch 25: the order, and the `.env` change as an owed step.
2. **Gap: changing the login.** The password is written in three places in the compose file, and the image reads its own only on an empty data directory. Confirmed at `docker/docker-compose.yml` lines 83, 99 and 100. Folded into batch 25.
3. **Acceptance: batch 24's "Done when" failed under its own "warn first" answer.** Folded: what the pull request does in that case, and a recommended answer beside each question.
4. **Gap: stale sentences in the Lanes paragraph.** Two on merged moves removed, the docker lane sentence corrected.
5. **Assumption: caller claims.** `frs_habitat_species()` is called by two tests and two help examples, not one. Corrected in all three files.
6. **Gap: batch 21's Touches lacked `NEWS.md`,** and its link floor holds only if one of two internals folds into its export. link v0.115.0 lists all three as required, v0.115.1 none. Folded.
7. **Acceptance: batch 21's "Done when" left out half of #387.** `.github/scripts/link_tests.R` fails a pull request whose list is gone while the comparison stays (lines 140 to 244). Folded.
8. **Gap: two docker details.** `FRESH_DB_BIND` joins the README's `unset` line, and `run --rm loader` can also recreate the container. Folded.
9. **Assumption: link's tests also check that a third internal, `.frs_validate_rear_connected`, exists.** Confirmed at link v0.116.0. Recorded in `findings.md`; nothing in move 18 touches it.
10. **Scope: one plan ties #409 to #407's gate.** The fold is kept, the report says so, and the recommended answers make the gate one short reply.
11. **Ordering: a patch with no context lands by line number.** Folded: Phase 1 tests that the file has not moved before applying it.

Clean: placement of all 16 issues, the fold, the new umbrella and the model, the build phases run on copies, no hidden owner decision, no private name.

## Files the plan names

planning/backlog.md
R/frs_habitat.R
R/frs_habitat_predicates.R
R/frs_habitat_classify.R
R/utils.R
tests/testthat/link_internals.R
tests/testthat/test-link_contract.R
tests/testthat/test-link_exports.R
tests/testthat/test-frs_habitat.R
.github/scripts/link_tests.R
.github/workflows/link-tests.yaml
docker/docker-compose.yml
docker/README.md
