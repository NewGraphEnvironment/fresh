# #322 — id_segment identity at assignment (backlog move 5), first pull request

**Outcome:** the three tables fresh writes carry a unique key, `(linear_feature_id, id_segment)` plus each table's extra columns (or `(id_segment, watershed_group_code)` plus them without `linear_feature_id`), built on the first write to a table with no unique index of its own; a table holding duplicates is refused before any delete; `frs_habitat()` checks an existing `to_streams` before it classifies; species are deduplicated. Closes #218. Per the owner's gate answer (decision 2 (b)), #300 and #322 stay open for the move's second pull request: habitat and `near_river` rows carry both route measures and match on extent. Neither assignment site changed (decision 4 (a)). Filed #353 (NULL parents from a whole-group write).

## Measurement

- 432 tables on three databases: 0 duplicate key groups under fresh's key and under #218's pair, 0 NULL key columns, 0 leftover rows in 236 name-paired tables. All 180 link-persisted `streams` tables numbered 1..n per group in `(blue_line_key, downstream_route_measure)` order: the research note's "earlier pipeline" was link's current one.
- #300 reproduced: of 864 leftover bull trout rows, 673 name no current segment, 67 a segment with the same start and another end, 124 match both measures. Changed the plan for the second PR: a start measure alone cannot identify a row.
- 14 guard sites, each shown to fire by `dev/mutation_sweep.R`.
- link `main` suite against fresh `main` and the branch: 1,723 tests each, identical. fresh suite: 0 failed, 3,219 passed, 8 skipped.
- Not run: the cost script (`data-raw/habitat_key_cost_322.R`), and a full link pipeline per group.
- Code-check: 3 rounds (6 findings, all fixed or narrowed to #353); the last doc fix was not re-reviewed, so no verdict file was written.

## Evidence

`data-raw/logs/habitat_key_322/*` — audit summaries, `repro_300.csv`, sweep results. Research: `research/id_segment_identity.md`.
