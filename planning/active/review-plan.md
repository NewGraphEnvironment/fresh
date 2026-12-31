# Plan review for #423 (2026-12-30)

Blockers raised: 1
Owner forks: 0

A `Plan` agent read the plan against the issue, the code and the installed function bodies. Each
finding was probed against a local fwapg before it was folded.

## Findings and verdicts

1. **Blocker: the one-label condition Phase 3 gave was wrong.** The 4-argument tributary branch
   also needs the second segment's local code above the first segment's local code, here the
   cluster's watershed code. Probed: with first codes `''` / `100`, `900.100000` / `900.100000` is
   TRUE, `900.100000` / `050` is FALSE, and no local code is NULL. **Folded** into Phase 3 and the
   `confluence` rows of Phase 1.
2. **Gap: "another blue line" hides different answers.** For a second segment with no local code,
   a tributary is TRUE and another line on the same watershed code is FALSE; a first segment with
   no local code is FALSE even on its own line; `FWA_Downstream()` gives TRUE on the same line and
   NULL on another. No blue line mixes placeholder and real codes (0 found). Reproduced.
   **Folded** into Phase 1.
3. **Gap: the truth list missed rows the rewrite would assert.** Same line below in measure with a
   larger local code (TRUE); equal codes, other line, different local code (TRUE); one pair of
   unequal codes TRUE in 4 arguments and FALSE in 8; `tolerance = 0` makes a segment upstream of
   itself. All reproduced. **Folded** into Phase 1.
4. **Gap: Phase 2's criterion was complete only for `.bkt_seg()` fixtures.** **Folded**, with the
   reviewer's recommended method: evaluate both forms on every cross-line pair of the fixtures
   that reach a caller of the measure form.
5. **Gap: the counts had no definition.** The proposed predicates reproduce the backlog's numbers
   (3,754 in 35 groups; 3,456 connectors; 3,751 off the main line; the same 7 groups). 2,327 of the
   3,754 have no local code, and 14 groups have only a placeholder code sorting above. **Folded**.
6. **Acceptance: the downstream half had no read step and no home.** **Folded**: the script saves
   both functions' bodies, and the research file gets a short section on missing and placeholder
   codes.
7. **Gap: the test run did not say how it stays local.** **Folded** into Validation.
8. **Scope: `frs_barriers_minimal(tolerance = 0)` deletes both of two barriers at one position.**
   Reproduced with the function's predicate on a temp table (`DELETE 2`). **Not folded**: filed as
   #432. The default is 1.

## Files the plan names

```
research/fwa_upstream_predicate.md
research/README.md
research/fwa_downstream_walk.md
data-raw/fwa_upstream_checks_423.R
data-raw/logs/fwa_upstream_423
data-raw/fwa_downstream_counts_399.R
CLAUDE.md
R/utils.R
R/frs_cluster.R
R/frs_barriers_minimal.R
R/frs_habitat.R
tests/testthat
planning/backlog.md
```
