# Findings — Backlog move 6: bcfishpass parity in habitat classification (#323)

## Issue context

**If we do it:** fresh's bundled parameters and overlay match bcfishpass, and link's waiting work can start. **If we never do:** link keeps working around fresh, and fresh's defaults disagree with link's.

This is move 6 of `planning/backlog.md` (#315). Run `/planning-init <this issue>`: its batches are the scope, one phase per batch, one PR.

When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move 6, and leaves it out of `planning/backlog.md`: the next `/backlog-sweep` reads an issue the file does not name as unplaced, and folds it into a move other than this one.

### Batch 6: bcfishpass parity

**Why here:** One parity oracle against bcfishpass serves all four. link's open work waits on #189, and link keeps a matching containment check in its own habitat gate.

**Touches:** `inst/extdata/parameters_fresh.csv`, `data-raw/bcfishpass_params.R`, `R/frs_habitat_overlay.R`, `R/frs_habitat_classify.R`, `R/frs_habitat.R`, `vignettes/habitat-pipeline.Rmd`, `data-raw/vignette_habitat_pipeline.R`

**To decide at the gate:**

- #219: what bcfishpass actually uses (read its source).
- #189: known spawning as a trigger only, or rewriting `spawning`; and whether this belongs in fresh or link.
- #178: flip the default to range overlap, or add an opt-in.
- #258: still wanted, now link has fixed the case that prompted it on its own side?

| issue | title |
|---|---|
| #219 | Bundled parameters_fresh.csv disagrees with link on spawn_gradient_min and BT cluster_rearing |
| #189 | frs_habitat_classify path-1 should accept known-spawning as a rearing trigger |
| #178 | frs_habitat_overlay: relax bridge mode from strict containment to range overlap |
| #258 | frs_habitat_classify(): a measure tolerance on the same-line access test and the override match |

The issue's one comment is the claim notice; none of the four members' comments asks for anything (#189's one comment points at link's companion issue).

## bcfishpass source

Read 2026-12-03 at `smnorris/bcfishpass` `main`, commit `7bafb952` (2026-11-26), under `model/02_habitat_linear/sql/`.

- **No spawning gradient minimum, any species.** Every spawning block tests `s.gradient <= t.spawn_gradient_max` and nothing below it: `load_habitat_linear_bt.sql`, `_ch`, `_cm`, `_co`, `_pk`, `_sk`, `_st`, `_wct`. The one `gradient >` in those files is sockeye's 5% grade between lake and spawning, not a floor.
- **Bull trout rearing is clustered like the others.** `load_habitat_linear_bt.sql` has the same three rearing blocks as CH, CO, ST and WCT: rearing on spawning streams, rearing downstream of spawning (`ST_ClusterDBSCAN`, spawning upstream of the cluster or of the stream it joins within 10 m of the confluence), and rearing upstream of spawning (downstream trace capped at 10,000 m, no grade of 5% or more between). CM and PK have no rearing blocks; SK's are lake-based.
- **Known spawning is a rearing trigger, but not in every block for every species** (corrected by the Plan review, then confirmed in source). The test is `(h.spawning IS TRUE or coalesce(hk.spawning_<sp>, 0) = 1)`, read from `bcfishpass.streams_habitat_known`:

  | block | BT | CH | CO | ST | WCT |
  |---|---|---|---|---|---|
  | rearing on spawning streams | known read (`_bt.sql:87`) | known read (`:86`) | known read (`:86`) | known read (`:86`) | known read (`:86`) |
  | rearing downstream of spawning | known read (`:181`) | modelled only (`:191`) | modelled only (`:194`) | modelled only (`:189`) | modelled only (`:191`) |
  | rearing upstream of spawning | known read (`:278`) | known read (`:293`) | known read (`:297`) | known read (`:291`) | known read (`:293`) |

  Nothing writes known spawning into `habitat_linear_<sp>.spawning`. `load_habitat_linear_sk.sql` reads no known habitat. The trigger is the value `1` alone. In `frs_cluster()`'s terms the middle row is the upstream check (spawning upstream of the rearing cluster).

- **Known habitat joins by metre-rounded containment.** `load_habitat_known.sql`:

  ```sql
  ON s.blue_line_key = h.blue_line_key
  -- note that this join works because streams are already segmented at the endpoints
  AND ROUND(s.downstream_route_measure::numeric) >= ROUND(h.downstream_route_measure::numeric)
  AND ROUND(s.upstream_route_measure::numeric) <= ROUND(h.upstream_route_measure::numeric)
  ```

  Not range overlap. #178's premise ("marks any 100 m segment that overlaps a CSV range") does not describe this file at this commit.

### Where the trigger differs from bcfishpass, recorded and not built

- **Overlapping known rows.** `load_habitat_known.sql` collapses the rows covering one segment with `min()`, so a segment under both a `1` row and a `-1` or `-4` row is not a trigger there. fresh's overlay counts any truthy row, and the trigger shares that test. The review counted 11 negative spawning rows overlapping a `1` row for the same line and species in link's known-habitat file (not re-counted here).
- **Access.** bcfishpass's first rearing block has no access test, so a known-spawning reach that is not accessible still gets rearing where it meets the rearing thresholds. In fresh `rearing` is already FALSE on an inaccessible segment before clustering, and the trigger does not restore it.
- **Coho known rearing.** `load_habitat_linear_co.sql:367-386` writes known rearing (`rearing_co = 1`) into `habitat_linear_co`; no other species file does. No member issue asks for it.

## The three range rules, measured

Measured 2026-12-03 on a bcfishpass database (its `bcfishpass.streams` against the distinct ranges of `bcfishpass.user_habitat_classification`, 15,696 rows), one query; the artifact is bcfishpass's network, not a network fresh segmented.

| rule | segments | km |
|---|---:|---:|
| containment, both sides rounded to the metre (bcfishpass's) | 71,589 | 15,242.4 |
| exact containment (fresh's overlay today) | 70,858 | 14,985.8 |
| rounded but not exact | 731 | 256.6 |
| exact but not rounded | 0 | 0 |
| strict overlap, not contained after rounding | 933 | 284.4 |
| touching a range end only (matched by `>=`/`<=` overlap, not by strict) | 7,824 | 2,208.7 |

- The rounded rule's 71,589 segments equal the row estimate of `bcfishpass.streams_habitat_known`, the table that rule builds: the query reproduces bcfishpass's own count.
- Exact containment misses 731 segments (256.6 km) that bcfishpass's rule takes, on a network broken at the range ends. That is the size of the gap `"contain_round"` closes there.
- The overlap #178 writes, with `>=` and `<=`, would add 7,824 segments (2,208.7 km) that only touch a range end: the next segment up or down. Strict inequalities leave them out.
- The overlap rows above are the strict form with no margin. Code review (round 1) found strict is not enough on FWA measures: a segment's `upstream_route_measure` overshoots the next segment's `downstream_route_measure` at about half of all boundaries (ADMS: 3,692 of 7,313, up to 4.1 mm; the reviewer measured up to 9.3 mm in fresh.streams). So `"overlap"` requires more than 1 cm of shared length past each end; the 933 and 7,824 counts were not re-measured with the margin.
- Not measured: the same three counts on a network link segmented. link's `bcfishpass` and `default` bundles list `habitat_endpoints` in their break order (the two read), so link's segments are broken at the rounded range ends too; how many still straddle is unknown.

The query, for a re-run (read-only):

```sql
WITH k AS (
  SELECT DISTINCT blue_line_key, downstream_route_measure AS kd, upstream_route_measure AS ku
  FROM bcfishpass.user_habitat_classification
), j AS (
  SELECT s.segmented_stream_id, s.length_metre,
    bool_or(s.downstream_route_measure >= k.kd AND s.upstream_route_measure <= k.ku) AS contain_exact,
    bool_or(round(s.downstream_route_measure::numeric) >= round(k.kd::numeric)
            AND round(s.upstream_route_measure::numeric) <= round(k.ku::numeric)) AS contain_round,
    bool_or(s.upstream_route_measure > k.kd AND s.downstream_route_measure < k.ku) AS overlap_open
  FROM bcfishpass.streams s JOIN k ON s.blue_line_key = k.blue_line_key
  WHERE s.upstream_route_measure >= k.kd AND s.downstream_route_measure <= k.ku
  GROUP BY 1, 2
)
SELECT count(*) FILTER (WHERE contain_round), count(*) FILTER (WHERE contain_exact),
       count(*) FILTER (WHERE overlap_open AND NOT contain_round),
       count(*) FILTER (WHERE NOT overlap_open AND NOT contain_round)
FROM j;
```

## fresh as it stands (origin/main `17b17718`, v0.58.0)

- `inst/extdata/parameters_fresh.csv`: 14 columns, 12 species. `data-raw/bcfishpass_params.R` writes 4 columns for 11 species, so the committed file is not what the script produces: the cluster columns and the KO row were added by hand.
- Against link's `bcfishpass` and `default` bundles at link's `origin/main` (read 2026-12-03), fresh's file differs in the columns both carry on: `spawn_gradient_min` (0.0025 against 0, every row) and BT `cluster_rearing` (FALSE against TRUE, both, 0.05, 10000, 10). Two more differences #219 does not name: KO, absent from the `bcfishpass` bundle and `cluster_rearing = TRUE` in the `default` bundles, where fresh has FALSE; and GR, a row in the `default` bundles and in fresh's thresholds CSV with no row in fresh's `parameters_fresh.csv`. link ships the file in four bundles (`bcfishpass`, `default`, `default_extrabreaks`, `default_rearbreaks`); the review read all four at `spawn_gradient_min = 0` and BT `TRUE, both, 0.05, 10000, 10`.
- `data-raw/bcfishpass_params.R` also downloads the thresholds and method CSVs from bcfishpass `main`. The committed thresholds file has 24 columns against upstream's 12 (counted 2026-12-03): fresh added columns, so running the script would overwrite a file link reads from fresh. The review counted 187 committed method rows against 188 upstream.
- The vignette's cached data does not read the bundled minimum: `data-raw/vignette_habitat_pipeline.R` classifies with explicit `ranges` through `frs_classify()`, its baseline already at 0, and its `co_spawn_025` scenario is a deliberate comparison. Only prose names the old default (`vignettes/habitat-pipeline.Rmd:65-66`, the script's lines 55-58).
- `frs_habitat_overlay()` builds its bridged range predicate inline at `R/frs_habitat_overlay.R:327-331`. `frs_habitat()` calls no overlay.
- `.frs_cluster_both()` sends its phase 2 and phase 3 through `DBI::dbGetQuery()` (`R/frs_cluster.R:536`, `:609`), not `.frs_db_execute()`. `tests/testthat/test-habitat_partition_293.R:905` pins the number of `.frs_key_match()` calls in the namespace at 19. `NEWS.md` opens at `# fresh 0.58.0` with no development heading.
- `.frs_run_connectivity()` (`R/frs_habitat.R:1271`) calls `frs_cluster(label_cluster = "rearing", label_connect = "spawning")` for a species with `cluster_rearing`; `frs_cluster()` reads `label_connect` as a column of `habitat` and has no other source of connect segments.
- `tests/testthat/test-frs_habitat_classify.R:320-326` reads the CO minimum from the bundled CSV rather than hard-coding it, so it follows the new value.
- No fresh test pins the formals of the internals link takes (#329, open, is that work), so Phase 4 adds its own check on `.frs_run_connectivity()`.

## link as it stands (its `origin/main`, v0.103.0, pinned to fresh v0.57.0)

- Its classify phase calls `frs_habitat_classify()`, then the bridged `frs_habitat_overlay()` when the bundle carries known habitat and does not turn the overlay off, then its connectivity phase. So with the overlay on, known spawning already reaches the rearing cluster, written into `spawning`. The `bcfishpass` bundle turns the overlay off, and there no known spawning reaches the cluster: the gap #189 describes.
- Its connectivity phase takes `.frs_run_connectivity` through `getFromNamespace()` and calls it by name with `conn, table, habitat, species, params, params_fresh, verbose`. Its pre-run check pins those seven formals in order: at run time it accepts a trailing formal with a default, and its own test compares the list exactly. It does not call `frs_cluster()` directly.
- Its habitat gate keeps its own copy of the exact containment test, written to match the overlay's.
- Its break phase rounds known-habitat range ends to the metre and breaks there; its breaks table and its barrier overrides are both rounded to the metre.
- Its known-habitat file (15,696 rows) carries indicator values `1`, `-1`, `-4` and empty; one row has a non-integer upstream measure.
- The issue behind #258's case closed 2026-10-20. No open link issue or PR names a measure tolerance (searched 2026-12-03).

## Phase 2 suite run, 2026-12-03

Whole suite, `devtools::test()`, against the local docker fwapg (no `bcfishpass` schema), from two detached worktrees run concurrently: `origin/main` (17b17718) and the Phase 2 commit (fb51ccbb). main: 0 failed, 0 errors, 7 skipped tests, 3065 expectations passed. Phase 2: 0 failed, 0 errors, 7 skipped, 3084 passed. Compared test by test (file and test name): every test in both runs has identical pass, fail, skip and error counts; the only differences are the three tests the branch adds (19 expectations). No live test asserts a count that moved with the bundled defaults. The 7 skips: two `bcfishpass`-schema tests in `test-frs_params.R`, three fwapg migration-trial tests (`FRESH_FWAPG_TRIAL` unset), one `FRESH_FWAPG_CURRENT` gate, and the installed-package `frs_habitat()` workers test.

## Phase 5: link against the branch, 2026-12-03

What link reaches (its `origin/main` 143ab167, v0.103.0): of its exported calls (`lnk_preflight_fresh()`'s list), this branch touches `frs_habitat_overlay()` only, adding `range_mode` before `verbose`; link calls it by name (`from`, `to`, `bridge`, `species`, `species_col`, `habitat_types`, `verbose`) with no `range_mode`, so its call is unchanged. Of the four internals it takes through `getFromNamespace()`, the branch touches `.frs_run_connectivity()`: same seven formals in the same order, body now `frs_habitat_connect(..., verbose = verbose)` with no `known`, whose SQL the #323 baseline pins identical. It never calls `frs_cluster()`. It reads fresh's thresholds, method, crossings and falls CSVs (unchanged) and only the column names of `parameters_fresh.csv` (unchanged; its bundles carry their own values).

link's suite at 143ab167, run by `devtools::test()` with fresh installed into its own temporary library, once from `origin/main` (17b17718) and once from the branch (4f0b6057), sequentially: 1,723 tests each, every test's pass, fail, skip and error identical but one. main run: 0 failed, 11 skipped tests, 7,639 expectations passed. Branch run: 4 failed, 11 skipped, 7,635 passed. The 4 are one test, `test-lnk_publish.R` "PUBLISH refuses to fill a published tiles key under another contract": its first publish (a shell script against a stubbed S3) exited 1, then the file passed 105 of 105 on three reruns, twice against the branch and once against main. It reads nothing of fresh. Flaky in link, not caused here. Skips, same in both: `test-lnk_fwapg_gate.R`, `test-lnk_pkg_git_state.R`, `test-pretest.R`. Database-reaching files ran: connect 5 tests 0 skipped, classify 17 tests 0 skipped, preflight 79 tests 0 skipped.

Filed link#573 for #178's follow-through (opt the overlay and the habitat gate into a range rule, measure Babine sockeye).

## Errors Encountered

| Error | Resolution |
|-------|------------|
