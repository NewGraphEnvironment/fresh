# Plan review for #325, backlog move 8: gradient breaks

Blockers raised: 1
Owner forks: 1

A Plan agent reviewed `task_plan.md` and `findings.md` against #325, #85, #257 and the code at the branch point (e7efe4a9) on 2026-12-22, before the baseline. It read code and issues and ran nothing. Each finding below was probed in the code by the planning session before it was folded or declined. The owner fork counted is finding 10's missing "do not split" option, now option (d) of open decision 2.

## Findings and verdicts

1. **Blocker. "Cutting a segment does not change whether its parts are accessible" is false.** A blocking break within 1 m above a segment's start is not cut (`frs_break_apply()` skips it), and access blocks only on a break at or below a segment's start, so that segment reads accessible today; an exit cut above it makes a blocked piece. Probed: the rounding in `frs_network_segment()`, the 1 m rule in `frs_break_apply()`, the `<=` in the access query of `frs_habitat_classify()`. **Folded:** a decided line states the effect; test 1c(ii) now asserts identical blocking rows, no ground gaining access, and every changed segment above an uncut blocking break; 1e counts the changed segments; open decision 1(b) says it.
2. **Gap. Three readers of a breaks table treat every row as a barrier:** `frs_classify(breaks = )`, `frs_break_validate()`, `frs_barriers_minimal()`. Probed: all three read by position with no label test. **Folded:** listed in findings; `frs_break()` no longer gets `exits` (it runs the validate step); the `exits` documentation names the three and the filter.
3. **Gap. Keeping exits out of `to_barriers` had no named edit site, and a delete in `frs_habitat()`'s body is pinned at zero by a test.** Probed: `test-frs_habitat.R` counts `DELETE FROM` in the body. **Folded:** the filter lives in `.frs_persist_barriers()`; `R/utils.R` and `test-persist_barriers_294.R` are named in 1c.
4. **Gap. Two of 1c's edits cannot fail a behavioural test** (an unrestricted label update, an unthreaded mirai body). Probed: the working tables are always dropped, and the lowest bundled access gradient is 0.15. **Folded:** a lexical test over the function body, the defect table extended to 1c, and the parallel run asserted equal to the sequential one.
5. **Gap. "An island dropped by `min_length` gives no exit" is undefined in class mode**, where one steep run can hold several islands. **Folded:** the exit's unit is the maximal run of non-zero vertices, and a run keeps its exit when any of its islands is kept; the oracle and test 1b(v) use the same rule.
6. **Gap. The oracle is independent of the island and exit logic only, and ties at a rounded measure have no fixed order.** Probed: both finders round the measure to 2 decimals and order by it. **Folded:** the plan says the vertex walk is shared by design; the test's lines are chosen by property with a recorded query and must hold no tied measures.
7. **Gap. The fixture test is sound and has a precedent the plan did not name; four details were loose.** Probed: `helper-sql_baseline_323.R` and its script, test and fixture exist and record no `frs_break_find()` call. **Folded:** the baseline follows that precedent, enumerates six calls, names the frozen commit, compares the whole statement list, and is described as a guard that passes on the unedited tree.
8. **Gap. 1e counted breaks and segments only.** **Folded:** habitat length per species with exits off and on, the base segment count, short new segments, exits not cut by the 1 m rule, and elapsed time.
9. **Gap. The Freshwater Atlas guide store reads as absent from a worktree.** Probed: `data/rag/` is gitignored and exists in the main checkout only. **Folded:** 1e reads it from the main checkout.
10. **Gap. Open decisions written in code terms, missing consequences and undo, with no "do not split" option, and a fallback that acted without an answer.** **Folded:** both decisions reworded for the owner; 1(b) gains the access effect and the run-time cost and says the figures are not yet measured; decision 2 gains option (d); its fallback now leaves #257 untouched and does nothing anywhere.
11. **Gap. Three forks decided in the plan that may be the owner's:** exits never written to `to_barriers`; the values `gradient_exit` and `gradient_class = 0`; the older paths getting no exits. **Declined as owner forks, with reasons stated in the plan:** nothing fresh persists changes or carries the new values (they appear only in a breaks table a call asked exits for), storing exits later is additive, and the older paths are not being extended. Each is a decided line and is named to the owner in the park report.
12. **Gap. The three drafts dropped content of #257 that would then live only in a closed issue, and added content it does not hold.** **Folded:** the Consumers paragraph, the Related line, the two STAC collections and the hydro-conditioning clause are restored (references in words, to be copied from #257 when filing); additions are marked as the planner's or the track's; Draft 2's unsupported sentence is replaced.
13. **Assumption. "Every row the legacy path writes is a barrier" is wrong for two of its three calls,** which cut habitat breaks at `spawn_gradient_max`. Probed: read both calls. **Folded:** the claim is corrected in the plan and findings, with the true reason they are left as they are.
14. **Assumption. The split rule is read at batch level without saying so.** **Folded:** a decided line states it.
15. **Assumption. "fresh's backlog no longer carries them" under 2(a) was not shown.** Probed: the backlog file's tracks line and the sweep's template for it. **Folded:** option (a) now says the next sweep lists them under the track, and findings record what that rests on.
16. **Assumption. "Waits on Draft 1" in Drafts 2 and 3 was asserted.** **Folded:** removed; Draft 2 says why it does not wait, Draft 3 leaves the order to the track.
17. **Ordering. Decision 1 is asked before the build measures what it turns on.** **Folded:** option (a) says the measurement lets the default be revisited.
18. **Ordering. Freeze the fixture as the first commit, before any edit under `R/`.** **Folded.**
19. **Ordering. The defect table rode with a code commit.** **Folded:** its own commit, after 1c.
20. **Scope. One pull request is reasonable; `breaks_gradient_exits` is what makes the fix reachable.** No change.
21. **Scope. Docs that describe a different algorithm** ("sampled at 100m intervals", `fwa_slopealonginterval()`). Probed: three sites read. **Folded** into 1b's documentation edit.
22. **Acceptance. link's suite cannot show link's outputs are unchanged:** its prepare tests mock `frs_break_find()`. Probed: four mock sites in link's tests. **Folded:** 1d now runs link's call from a `main` install and a branch install and compares the tables both ways, adds the reachable-function diff, and says what the suite does show.
23. **Acceptance. "Tests pass" can mean "skipped".** **Folded:** the Validation box requires a logged summary showing the new live tests ran.

Found by the planning session while probing: two vignette bundles are `frs_habitat()` output, not three; corrected in open decision 1.

Not checked by the review, and what was done: the member re-check script (run by the planning session, both members `FREE`); the sweep's handling of track labels (read, finding 15); the lint standing count (left to the build's per-file comparison); the track umbrella's text (read by the planning session).

## Files the plan names

R/frs_break.R
R/frs_habitat.R
R/frs_habitat_classify.R
R/frs_network_segment.R
R/frs_classify.R
R/frs_barriers_minimal.R
R/utils.R
man/frs_break_find.Rd
man/frs_break_apply.Rd
man/frs_habitat.Rd
man/frs_habitat_access.Rd
tests/testthat/test-frs_break.R
tests/testthat/test-frs_habitat.R
tests/testthat/test-persist_barriers_294.R
tests/testthat/helper-db.R
tests/testthat/helper-sql_baseline_323.R
tests/testthat/test-test_table_names.R
tests/testthat/helper-sql_baseline_85.R
tests/testthat/test-sql_baseline_85.R
tests/testthat/fixtures/sql_baseline_85.rds
data-raw/sql_baseline_323.R
data-raw/sql_baseline_85.R
data-raw/break_exits_85.R
inst/extdata/parameters_fresh.csv
research/README.md
research/gradient_breaks.md
planning/backlog.md
planning/archive/2026-11-issue-318-watershed-group-keying/README.md
CLAUDE.md
