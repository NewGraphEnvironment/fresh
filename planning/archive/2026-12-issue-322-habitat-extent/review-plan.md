# Plan review: #322, second pull request (habitat and near_river rows matched on extent)

Blockers raised: 1
Owner forks: 1

Run 2026-12-23 by a Plan agent, read-only, against `origin/main` at 46ab47b3 and link
`main` at 750690a8, before the baseline. It fetched #322 and #300 again: both read as the
plan read them, and #322 has no `### Answered at the plan gate` subsection dated
2026-12-23 or later. Each finding below was probed against the code it cites before it
was folded or declined. 26 findings: 1 blocker, 11 gaps, 2 scope, 3 assumptions, 6
acceptance, 3 ordering.

## Blocker

- **B1. `.frs_unique_key_ensure()` cannot build a second key as written, and silently.**
  It returns when any unique index exists; names its index from the table alone; and its
  lost-race handler accepts any unique index found after a failed `CREATE`.
  **Confirmed** (`R/utils.R`, the early return, the index name, the handler). **Folded:**
  finding 7, and Phase 3's keys checkbox works key by key; Phase 2 tests both indexes by
  columns on new and already-keyed tables.

## Gaps

- **G1. A default on `.frs_key_match()`'s `extent` makes an omitted argument the id arm.**
  **Confirmed** (`.frs_cluster_extra()` would need a literal). **Folded:** no default; the
  enumeration test names the sites allowed a literal `FALSE`.
- **G2. "Carry the streams row's id onward" is the wrong rule for the write-back sites.**
  The three cluster write-backs match a habitat row to an intermediate carrying
  `h.id_segment` and the start measure only; `.frs_cluster_extra(connect_extra, "h", ...)`
  has no streams alias. **Confirmed.** **Folded:** finding 1's three kinds, a fourth
  verdict in Phase 1's site table, and the fixture's "different id also held by another
  current segment".
- **G3. Nothing guards a NULL measure or a duplicate extent on the streams table.**
  **Confirmed by reading:** written and never read, or a bare index violation.
  **Folded as a mechanism choice,** following the owner's answer for a row with no
  watershed group in move 1 (refuse, do not read); Phase 1 counts both and stops if a
  table link numbered has either, which is when it becomes the owner's.
- **G4. A source without the measures writing into a target that has them.**
  **Confirmed** as #353's shape for the new columns. **Folded:** refused, as the
  one-sided parent mismatch is; tested on both delete paths.
- **G5. The SQL baseline pins the id arm, and the plan did not say every statement change
  must sit behind the flag.** **Confirmed** (`tests/testthat/helper-sql_baseline_323.R`).
  **Folded:** finding 8, Phase 3's readers checkbox, Phase 2's baseline check.
- **G6. One link consumer reads whole rows:** its variants build script takes a digest of
  every column of `streams_habitat`. **Confirmed.** **Folded:** finding 3 and "Owed at
  the end".
- **G7. `near_river_extent`: "validated as `near_river_lfid` is" would stop link's
  validator, and classify cannot ask `.frs_near_river_table()`.** **Confirmed** (link's
  call passes no such argument; `frs_near_river()` returns the connection). **Folded:**
  type-checked, never required; classify resolves it after the walk.
- **G8. Older `near_river` tables were decided under decision 5's name.** **Confirmed.**
  **Folded:** moved to "Mechanism choices": migrated, not refused.
- **G9. Decision 5 understated (a), gave no undo, left out the migration the issue
  names, and named no channel for the count.** **Folded:** (a) says what a small run into
  a shared older table does to every other row; each option says whether it can be
  undone; the question line says why a fill by id is not offered; the count goes through
  `message()` when above zero.
- **G10. The index decision was written for a builder and looks already answered.**
  **Confirmed:** the option the owner chose on 2026-12-03 said "every table gets a second
  index then". **Folded:** moved from "Open decisions" to "Decided at the gate", reopened
  only by Phase 4's timings.
- **G11. #300's body also carries the creek's wrong name.** **Confirmed.** **Folded:**
  Phase 5.

## Scope

- **S1. Leaving direct-mode overlay's `by` alone is an exception to "every read", and
  the parallel question for the parent segment was the owner's.** **Confirmed**
  (`R/frs_habitat_overlay.R` refuses a `by` on `id_segment` without the parent).
  **Written under `## Open decisions` as decision 6**, recommended: refuse, as then.
- **S2. Species discovery still finds an orphan species and acts on its extent-matching
  rows; progress counts include unread rows.** Consistent with the decision.
  **Folded:** Phase 5's research note says both.

## Assumptions

- **A1. "No column name is read through an option" is false.** **Confirmed**
  (`.frs_opt()` has `measure_ds_col` and `measure_us_col`). **Folded:** the mechanism
  choice is reworded; the habitat path's literal names are followed, and the reason is
  given.
- **A2. One run's tables: the extent match and the id match select the same rows.**
  Checked by the review and found to hold, on the premises G3 now guards. **Folded:**
  finding 3 cites the trace; `frs_break_apply()`'s roxygen gains a sentence.
- **A3. Counts stated wrong:** six inline joins in four functions, 11 calls in
  `R/frs_cluster.R`, link's `near_river` primary key. **Confirmed. Folded.**

## Acceptance

- **C1. The duplicate-extent refusal test could pass on today's code.** **Confirmed**
  (the first pull request's fixture copies a whole row). **Folded:** different ids, and
  the message names the extent.
- **C2. The live test is red only if today's readers change some of the 67 rows.**
  **Folded:** tied to Phase 1's `repro_300_readers.csv`.
- **C3. The timings could not be compared as written.** **Folded:** both trees
  interleaved in one session in Phase 4, on a second group that reaches the
  lake-adjacent statement.
- **C4. The same-input comparison had no stated input.** **Folded:** the input is named,
  with its fallback; `near_river` rows compare on their own key; `known` is named.
- **C5. The predicate text must be frozen before Phase 3.** **Folded:** Phase 2's first
  checkbox.
- **C6. "Gains no column and no index" is vacuous for readers.** **Folded:** reworded to
  the flags they give.

## Ordering

- **O1. The final test run came before merging `origin/main`.** **Confirmed** (an open
  pull request changes `tests/testthat/helper-db.R`). **Folded:** Phase 6 merges first.
- **O2. The two-worker test was filed under green.** **Folded:** moved to red.
- **O3. Issue bodies said "shipped" before the pull request existed.** **Folded:** Phase
  5 words them for the pull request and keeps #322's answered subsections.

## Checked by the review and found right

link's calls, arguments and drops; no reader of the long habitat table outside the named
files and no view; `.frs_index_working()` needs no change; DDL placement before the
transactions; findings 5 and 6; move 10's ordering; the clash check; every file and
helper the plan names exists, except the new ones.

## Files the plan names

```
R/utils.R
R/frs_habitat_classify.R
R/frs_near_river.R
R/frs_habitat_predicates.R
R/frs_cluster.R
R/frs_habitat.R
R/frs_habitat_overlay.R
R/frs_order_child.R
R/frs_break.R
R/frs_col_generate.R
man
tests/testthat/test-habitat_extent_322.R
tests/testthat/test-habitat_key_322.R
tests/testthat/test-habitat_key_322_pipeline.R
tests/testthat/test-habitat_partition_293.R
tests/testthat/test-sql_baseline_323.R
tests/testthat/helper-sql_baseline_323.R
tests/testthat/test-link_exports.R
tests/testthat/test-link_contract.R
tests/testthat/link_internals.R
tests/testthat/test-frs_habitat_schema.R
tests/testthat/helper-synthetic.R
tests/testthat/helper-db.R
data-raw/habitat_leftover_repro_322.R
data-raw/habitat_key_cost_322.R
data-raw/habitat_key_audit_322.R
data-raw/break_exits_85.R
data-raw/logs/habitat_key_322
dev/mutation_sweep.R
dev/mutation_sweep_sites_habitat_extent_322.csv
research/id_segment_identity.md
research/README.md
CLAUDE.md
NEWS.md
planning/backlog.md
```
