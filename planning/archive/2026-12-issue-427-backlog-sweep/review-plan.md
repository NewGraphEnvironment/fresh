# Plan review: Backlog sweep 2026-12-30 (#427)

Blockers raised: 0
Owner forks: 0

A `Plan` agent read the plan, the edit script, the draft of `planning/backlog.md`, both member issues, the code and the database before the baseline commit. 11 findings, tested against the function, the code or the live issue before folding; none declined.

1. **Gap: batch 29 misstated the same-line rule.** The 11-argument form needs a measure at least 0.001 m above; an equal one is FALSE. Reworded.
2. **Gap: a missing local code was left out.** A tributary with none is TRUE in the longer form and NULL in the 4-argument one, so a note in `CLAUDE.md` and a comment in `R/utils.R` do not hold for every form. Both files joined batch 29's Touches and its "Done when", and move 23 its lane A.
3. **Gap: the cluster issue did not say its step is part of a rule fresh follows for parity with bcfishpass.** Confirmed in five of its habitat queries. The issue now asks whether to guard the step or keep the rule before it proposes the guard.
4. **Gap: one folder for both reruns would lose a stamp,** since both scripts name it `<group>_stamp.txt`. Batch 28 names a subfolder for each.
5. **Gap: "#420: no edit" was wrong.** Step 7's block adds its wait line. Confirmed with `umbrellacheck`; the plan says so.
6. **Gap: batch 28 said link's issue copies the old annual flow aside.** It now keeps the whole old load. Reworded.
7. **Assumption: the 7 groups hold for a table of one group,** since the check has no group filter. Said in both texts.
8. **Assumption: a river sorting above counts only where its rows have a local code.** Said in both texts.
9. **Assumption: "spawning on their own line" was weak evidence** for the 19 Lower Fraser segments. Replaced: the ordinary check already finds at least 233 spawning segments above each.
10. **Scope: a side line whose code has several labels tries the river's parent,** not the line it joins. The issue says it is not covered.
11. **Acceptance: two of batch 29's tasks were in its prose only,** the read of the fixtures and the two optional arguments. Both are in "Done when".

The reviewer named one decision for the owner, whether fresh leaves the shared rule in finding 3. It is not a decision of this plan, which only files the issue; the issue carries it as its first task, for the gate of the move that takes it. Nothing is proposed for bcfishpass here.

Clean: placement, every count (all read again), both waits, moves 13, 22 and 23 running at once, the proposed guard in both directions, and privacy. The reviewer evaluated the predicate and did not run `frs_cluster()`; the planning session ran it, and the tick on a copy and the public scan.

## Files the plan names

planning/backlog.md
research/fwa_upstream_predicate.md
research/fwa_downstream_walk.md
research/README.md
R/frs_cluster.R
R/frs_barriers_minimal.R
R/utils.R
CLAUDE.md
data-raw/near_river_check.R
data-raw/near_river_measure_check.R
data-raw/near_river_load.R
data-raw/fwa_downstream_counts_399.R
tests/testthat/helper-near_river.R
tests/testthat/test-sql_baseline_323.R
