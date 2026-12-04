# Code-check round 1: branch review (#322)

Branch head af25ceaa, base origin/main 70ac0230.

## Checklist read

- `code-check-infra.md`: in full.
- `code-check-r.md`: 6 headings read: "A database driver's value is not a base R type — and it fails twice"; "A `data-raw/` script must load the source tree, not the installed package"; "`on.exit()` at a script's top level never fires" (including its `test_that()` paragraph on a bare `on.exit()`); "A `pkg::` call in a test passes `devtools::test()` and fails `R CMD check` if `pkg` is undeclared"; "`expect_gt()` and friends take no `info` argument"; "`ifelse()` with an all-NA test returns a logical vector, whatever `yes` and `no` are". 130 headings not read.
- `code-check-shell.md`: 0 headings read; the diff adds no shell. 77 not read.
- `code-check-spatial.md`: 0 headings read; the diff calls no sf, terra, bcdata or GDAL. 101 not read.
- `code-check.md`: the prose of all 14 H3s under `## Mechanisms` (table rows skipped). 25 headings outside Mechanisms not read.

Index, diff and changed files read from file.

## What was checked and found sound (no finding)

- Write order. `.frs_habitat_target()` creates the table and adds `linear_feature_id` before it calls `.frs_unique_key_ensure()`, so the key is never the pair on a target whose source has the parent. In classify, near_river is written before habitat and both ensure calls run before any delete. `.frs_persist_streams()` aligns columns before its ensure. The `frs_habitat()` precheck uses the working table's columns, so a legacy `to_streams` without `linear_feature_id` returns at step 3 and is not keyed on the pair.
- Key against delete scope. The habitat delete is scoped by `species_code` and the near_river delete by `(measure, threshold, distance_max)`. In both, the scope equals the key's extra columns, so the key holds for both. One near_river walk writes one row per `(origin, threshold)`, and the INSERT joins the streams table on `id_segment`, which is unique within it.
- Locks and races. Step 2 is a catalog read, so a keyed table gets no DDL and takes no lock wait. Two first-time creators race on `pg_class`, and the losing CREATE waits for the winner's commit. The error handler's re-read then sees the winner's index. A CREATE that fails inside a caller's transaction re-raises, because the re-read errors and returns `list()`.
- Duplicate count against the index. The count excludes rows with a NULL key column, which matches how a unique index treats NULLs, so the count and the CREATE cannot disagree.
- link. Read on link `origin/main` 3a0eadca. link drops `<schema>.streams_habitat` and its `_near_river` table before classify and calls classify with `overwrite = TRUE`. Its working ids are 1..n within the table, so `(linear_feature_id, id_segment)` is unique. After classify, link only issues UPDATEs on the habitat table. Its persist tables carry primary keys and are left alone. No link code renames tables, and none appends to a habitat table fresh creates.
- Tests. Every bare `on.exit()` in the new blocks is registered before any `local_mocked_bindings()` or `local_frs_test_schema()` call, so it does not replace their cleanup. Live tests use `pg_temp`, `frs_test_tbl()` or `local_frs_test_schema()`. Mutation-sweep occurrence 3 of the `DBIConnection` line in `R/utils.R` resolves to the one inside `.frs_unique_key_ensure()` (line 1583).

## Findings

- **[severity: fragile]** data-raw/habitat_key_audit_322.R:195 and :247 — The summaries silently zero `integer64` counts in two places. **The committed numbers are not affected**, because every underlying count happens to be 0.
  - **Line 195.** `ifelse(is.na(d$n_null_lfid), 0, d$n_null_lfid)` strips the `integer64` class. RPostgres returns `count(*)::bigint` as `integer64`, and the result keeps its storage bits as plain doubles: 5 becomes about 2.5e-323. Added to the `integer64` columns beside it, that value converts to 0. So `n_rows_null_key_col` drops every NULL `linear_feature_id`.
  - **Line 247.** A near_river pair writes `n_parent_species_diff = NA_real_` and a habitat pair writes an `integer64`. When the first pair in `rbind()` order is near_river, base `[<-` copies the later habitat pairs' `integer64` bits into a double column. A count of 7 becomes about 3.5e-323 and sums to ~0 in `_pairs_summary.csv`.
  - **Reproduced** (bit64, R here): `ifelse(is.na(x), 0, x)` with `x = as.integer64(c(5, NA))` gives `2.47e-323 0`. `rbind(data.frame(n = NA_real_), data.frame(n = as.integer64(7)))$n` gives `NA 3.46e-323`.
  - **Committed numbers.** In every per-table file on disk, every `n_null_lfid` is 0 or NA and every `n_parent_species_diff` is 0 or NA. So "none held a NULL in a key column" (research/id_segment_identity.md) and the 0s in the pairs summaries stand. A re-run on a database where either count is non-zero would still report 0.
  - **Fix.** Cast both columns in SQL (`::int`, or `as.numeric()` at fetch) before any `ifelse()` or `rbind()`. The script already does this for `pairs$n_rows` and `n_match`.
  - **Rule:** code-check-r.md "A database driver's value is not a base R type — and it fails twice"

- **[severity: fragile]** data-raw/habitat_key_cost_322.R:73-84 — The A B B A arms are not comparable, because the second A arm also times the one-time index build.
  - **How.** Each B arm calls `drop_unique()` and mocks `.frs_unique_key_ensure()`, so the target leaves the second B with all its rows and no unique index. The second A arm's `classify()` then runs the real ensure: a GROUP BY duplicate count over the whole target (group rows × 5 species) and a `CREATE UNIQUE INDEX`, both inside the timed call. The first A arm finds the index already in place from the warm-up and pays neither.
  - **Effect.** "A with the key" is biased upward by the build, and the A-to-B difference overstates the per-run cost of the key. The script also measures that build separately (`build`), so it is double-counted.
  - **No numbers yet.** `cost.csv` is not yet in `data-raw/logs/habitat_key_322/`, so no published figure is wrong.
  - **Fix.** Before each A arm after a B, rebuild the index outside the timer: call `.frs_unique_key_ensure(conn, hab, "species_code")` untimed.
  - **Rule:** code-check-infra.md "Benchmark Postgres with a SELECT on an idle server, settings interleaved"

- **[severity: fragile]** R/utils.R:1491 (roxygen of `.frs_unique_key_cols()`), CLAUDE.md:276, research/id_segment_identity.md:219 — The invariant the key "rests on" is stated more widely than the code makes it true.
  - **The claim.** All three places say "within one parent segment, every row of a table comes from one job".
  - **Habitat.** A custom-AOI habitat delete is scoped to the species the job classifies (`extra_subset = species_code IN (...)`). So within one parent, one job's rows for one species can sit beside another job's rows for another species. The research file measures exactly that two sections earlier: bull trout rows from run 1 sit beside coho rows from run 2 on the same parents.
  - **Near_river.** The delete is scoped to the call's `(measure, threshold, distance_max)` pairs, so the same holds per pair.
  - **Why the key is still sound.** Each table's extra key columns are exactly the columns its delete is scoped by, so the true invariant is "within one parent and one value of the extra columns, every row comes from one job".
  - **Why it matters.** As written, the sentence would let a maintainer conclude that `species_code` is redundant in the habitat key, or that a delete scope may change independently of the key. CLAUDE.md already warns against reasoning from an earlier mis-stated invariant of this kind.
  - **Fix.** Restate it as "within one parent and one value of the table's extra key columns", and note that each extra key column must equal a column the delete is scoped by.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"
