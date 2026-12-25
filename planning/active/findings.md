# Findings — Backlog move 10: connectivity step, parameter reads and the whole-group persist key (#355)

## Issue context

**If we do it:** the connectivity step and the habitat readers take from their inputs what the docs say they take. **If we never do:** a blank cluster direction stops a run, a second connectivity rule is silently ignored, the wide and long outputs disagree on reservoirs and on the lake rearing rule, the overlay's docs promise rows that do not count, and a whole-group classify from a table without linear_feature_id writes rows with no parent segment.

This is move 10 of `planning/backlog.md` (#338). Run `/planning-init <this issue>`: its batches are the scope, one phase per batch, one PR.

When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move 10, and places it nowhere in `planning/backlog.md`: the next `/backlog-sweep` reads it as unplaced, and folds it into a move other than this one.

## Batch 11: Connectivity step and parameter reads

**Why here:** #352, #349 and #351 were found in #323's review and reach code link calls, so one before/after of link's suite and #323's committed SQL baseline (`tests/testthat/fixtures/sql_baseline_323.rds`) cover #349 and #351 together. #352's per-rule option changes the waterbody arm SK and KO take (`.frs_connected_waterbody()`), which neither reaches: the baseline's connectivity record runs CO and BT only, so that option needs a test on the arm. #330, from #319's review, shares `R/frs_habitat.R`; no test calls `frs_habitat_species()` today, so its reservoirs option needs a new one in `tests/testthat/test-frs_habitat.R`. #362, found while move 11 was built, is the same call's rule: the wide path's `<sp>_lake_rearing` tests channel width on lake segments with no area floor, while `frs_habitat()`'s lake rearing is membership in a lake or reservoir of at least the L rule's `lake_ha_min` where it sets one, filtered by connection to spawning where the rule carries `requires_connected` (since PR #348, CO's L rule sets no floor and carries it) (when move 11 moved the `habitat-pipeline` walkthrough to the rules, its coho lake rearing on the Byman-Ailport subbasin went from 13.3 km to 37.4 km, a gap #330's reservoirs and #362's rule make together). One change to that call closes #330 and #362, and one new test covers both. #384, found in the review of PR #383, is in the waterbody arm #352 may change: its upstream spawning test runs once per spawning segment, about 1 ms each in the seven plans captured for #382, finding the stream segments below it through the streams table's indexes.

**Touches:** `R/frs_habitat.R`, `R/frs_params.R`, `R/frs_habitat_predicates.R`, `R/frs_habitat_overlay.R`, `R/frs_habitat_classify.R`, `R/frs_cluster.R`, `R/utils.R`, `man/frs_habitat_overlay.Rd`, `man/frs_habitat_species.Rd`, `man/frs_habitat_connect.Rd`, `man/frs_cluster.Rd`, `man/frs_habitat_partition.Rd`, `man/frs_habitat.Rd`, `NEWS.md`, `CLAUDE.md`, `tests/testthat/test-frs_habitat_connect.R`, `tests/testthat/test-frs_params.R`, `tests/testthat/test-frs_habitat_overlay.R`, `tests/testthat/test-frs_habitat.R`, `tests/testthat/fixtures/sql_baseline_323.rds`, `tests/testthat/helper-sql_baseline_323.R`, a new `data-raw/connected_waterbody_384.R`, a new `data-raw/logs/connected_waterbody_384/`

**To decide at the gate:**

- #352: one `requires_connected` target per species, with the loader refusing a second target or distance (SK and KO each carry two connected spawn rules with the same target and distance in the bundled `inst/extdata/parameters_habitat_rules.yaml`, which link also ships, so refusing a second rule outright would stop link runs); or a check per rule over the segments that rule classified.
- #351: correct the two sentences; or widen the test, which changes which rows count.
- #330 and #362 together: the wide path reads its tables through `.frs_waterbody_tables("L")` and its floor through `.frs_rule_ha_min()` and drops the channel-width test, reusing the area join `build_wb_pred()` builds inside `frs_habitat_predicates()` (`R/frs_habitat_predicates.R`) or writing it inline, which also makes `CLAUDE.md`'s sentence on #330 false; or its roxygen says it is frozen at the old rule. No link code calls `frs_habitat_species()`, so neither option changes a link run.
- #349: treat `""` as missing at the two direction reads; or read the CSV with `na.strings` at every read site in `R/`, roxygen examples included (`R/frs_cluster.R` and `R/frs_habitat.R` read it in examples). The habitat vignette and its data script read the file for `access_gradient_max` alone, so neither read needs changing.
- Not a gate, settled in the build: #384. `rearing_segs AS MATERIALIZED`, the fix the issue offers, reads the rearing set without those indexes, and which is faster has not been timed. Time both texts on the same inputs, with `lake_adjacent` on and off (the two settings share the text), the sockeye or kokanee group with the most rearing segments among them, and check that the segments they keep are identical. The present text stays unless the new one is faster on the largest input and no slower on the rest beyond noise; leaving it alone is a valid outcome. Do it after #352's choice, from a `main` that holds PR #383.

**Timing seen on a whole group (2026-12-22, while #325 was measured).** `frs_habitat()` over Bulkley, 127,396 segments and one species per run with four runs side by side, was seen spending 75 to 85 s in one statement of this step: the insert into `pg_temp.frs_bkt_keys_<species>_wetland_rearing` that lists the waterbodies the bucket's segments touch (`R/frs_habitat.R`, `keys_tbl`). It was not investigated, and it is not one of the members below: check it when #384's statement is timed.

Waits on move 5 (#322), whose second pull request rewrites the key and insert batch 15 re-measures and the habitat joins #384 times, and on move 9, whose workflow is the link check. A shared file is no wait, so moves 8 (#325), 12 (#357) and 14 (#370) do not wait on this one.

| issue | title |
|---|---|
| #352 | Connectivity step: the first requires_connected spawn rule governs all of a species' spawning |
| #349 | A blank cluster_direction in parameters_fresh.csv reads as "", so the connectivity step's default never applies |
| #330 | frs_habitat_species() lake_rearing reads lakes only, while the long-format bucket reads reservoirs too |
| #362 | frs_habitat_species() lake_rearing tests channel width with no area floor, unlike the habitat rules |
| #351 | frs_habitat_overlay(): docs say indicators are whitespace insensitive; the test trims spaces only |
| #384 | The lake-adjacent spawning statement still inlines rearing_segs into a correlated EXISTS |

## Batch 15: Whole-group persist key

**Why here:** #353, found while move 5 was built and named there, so it joins a move other than move 5. A whole-group classify from a streams table with no `linear_feature_id` into a habitat target that has the column writes NULL parents, because `.frs_persist_delete_key()` returns `watershed_group_code` before it compares the two tables. The chooser also serves the `to_streams` writer, which has the same hole; the `near_river` writer already refuses. Move 5's second PR rewrites the same insert and key first, so the plan re-measures #353 on `main` after it merges. link calls classify with no `wsg_code`, so neither option changes a link run.

**Touches:** `R/utils.R`, `R/frs_habitat_classify.R`, `man/frs_habitat_classify.Rd`, `tests/testthat/test-utils.R`, `tests/testthat/test-habitat_key_322.R`, `NEWS.md`, `research/id_segment_identity.md`

**To decide at the gate:**

- Refuse a whole-group job whose two tables disagree on `linear_feature_id`, in the chooser (every writer) or in classify alone; or take the insert's columns from the target and refuse only a column the source cannot supply.

| issue | title |
|---|---|
| #353 | A whole-group classify from a table without linear_feature_id writes NULL parents into a target that has the column |







## Exploration, 2026-12-24 (`main` at e9e7af1b, v0.64.0)

Read from the code, or run with no database. Nothing here was measured on a database: the local one was not running.

- **Every rules file in use has one connected spawn target and distance per species.** Loaded with `yaml::read_yaml()`: fresh's bundled file, its three `predicates_0410` fixtures, and the seven rules files under link's `inst/` on `main` (e1ba81b6). Only SK and KO have connected spawn rules, two each, all `rearing` with 3000. link's rules builder puts one target and one distance per species on every spawn rule it writes.
- **One existing test loads the shape #352 will refuse:** "spawn requires_connected rules are unchanged by the rear checks" in `test-frs_params.R` has a rule with no distance beside one with 3000.
- **link passes its own `parameters_fresh` frame to `frs_habitat_connect()`.** Its shipped CSVs leave direction blank for species that do not cluster, so today's runs are safe for the reason fresh's are.
- **`frs_classify()` refuses a call with only `where`** ("At least one of ranges, breaks, or overrides is required"), and a `NULL` range stops with "is.numeric(r) is not TRUE". So the lake rearing call cannot simply drop its range.
- **Bundled species and the wide path:** BT, CH, CO, GR, KO, RB, SK, ST and WCT have rear ranges and an L rule; CM and PK have neither. With `rules_yaml = NULL` a species has rear ranges and no L rule.
- **`frs_habitat_predicates()`'s waterbody text uses the alias `s.`,** which `frs_classify()`'s `UPDATE` does not declare. The wide path's own `UPDATE` can.
- **The chooser today, called directly:** a whole-group job returns `watershed_group_code` whichever table lacks `linear_feature_id`.
- **Who calls the chooser:** `.frs_habitat_target()`, `.frs_persist_streams()`, `.frs_persist_delete_sql()` and the near_river check. The first two add the column to the target when the source has it, before they ask. The near_river writer refuses either mismatch in its own shape check. So a one-way refusal reaches every writer that has the hole.
- **`sql_baseline_323.rds`** records CO and BT with rearing directions `both` and `upstream` and `NA` spawning directions, so neither #349 nor #352 should move it, and it does not reach the waterbody arm.
- **#384's earlier timings** are in link's `data-raw/logs/kokanee_connect_636/`: the part holding `rearing_segs` took 0.8 to 3.0 s with 617 to 1,296 rearing rows and 713 to 1,327 spawning rows. The captured inputs were tables in a database, so the script here builds its own.
