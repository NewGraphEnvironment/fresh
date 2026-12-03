# Task: Backlog move 6: bcfishpass parity in habitat classification (#323)

**If we do it:** fresh's bundled parameters and overlay match bcfishpass, and link's waiting work can start. **If we never do:** link keeps working around fresh, and fresh's defaults disagree with link's.

Move 6 of `planning/backlog.md`, batch 6, four members: #219 (bundled parameters), #189 (known spawning as a rearing trigger), #178 (the overlay's range rule), #258 (a measure tolerance). One PR.

The parity oracle is bcfishpass's own SQL, read at `smnorris/bcfishpass` commit `7bafb952` (2026-11-26). `planning/active/findings.md` holds what was read and measured; every claim below about bcfishpass cites a file there. A Plan review ran before this baseline (`planning/active/review-plan.md`); each phase says what it changed.

## Decided at the gate

Drafted 2026-12-03 with no plan gate in this pane; the owner sees these at the coordinator's plan gate. Each is the planning session's decision unless it says otherwise.

- **#219: bcfishpass uses no spawning gradient minimum, and clusters bull trout rearing.** Read from source, not decided: no `load_habitat_linear_<sp>.sql` tests a gradient floor on spawning, and `load_habitat_linear_bt.sql` runs the same downstream and upstream rearing clusters as CH, CO, ST and WCT (10,000 m cap, 5% grade, 10 m confluence). So the bundled CSV takes `spawn_gradient_min = 0` on every row and BT `cluster_rearing = TRUE, both, 0.05, 10000, 10`: the values every link bundle that ships the file already carries. This changes the output of a standalone `frs_habitat()` or `frs_habitat_classify()` run on the bundled defaults, and says so in NEWS. link passes its own `params_fresh`, so its output does not move.
- **#219: the KO row stays as it is, and no GR row is added.** bcfishpass models neither, so its source says nothing. link's `default` bundles set KO `cluster_rearing = TRUE` where fresh has `FALSE`, and carry a GR row fresh lacks. Both differences are recorded in `findings.md` and left alone: #219 names two values and a bcfishpass source.
- **#219: the fresh table gets its own script.** `data-raw/bcfishpass_params.R` also re-downloads the thresholds and method CSVs, and the committed copies of those are no longer what upstream serves (24 columns against 12; fresh added columns), so running it would overwrite two files link reads. The `parameters_fresh.csv` block moves to a new `data-raw/parameters_fresh.R`; the download half is left as it is and not run (review).
- **#178: opt-in, never a changed default.** The default stays today's exact containment, byte for byte, because link's `default` bundle calls the bridged overlay and a fresh change must not change link's outputs. From the repo's own rule.
- **#178: two new range rules, not one, and the overlap is strict.** The issue's premise is that bcfishpass marks any segment that overlaps a known-habitat range. Its source does not: `load_habitat_known.sql` joins on containment with both sides rounded to the metre, on streams already segmented at the range ends. So `range_mode` gains `"contain_round"` (bcfishpass's rule) and `"overlap"` (what #178 asks, for a network not broken at the range ends). The overlap is written with strict inequalities: the closed form the issue proposes also matches a neighbour that only touches a range end, which on bcfishpass's own network is 7,824 segments and 2,208.7 km (measured, `findings.md`).
- **#189: a trigger only, in fresh.** bcfishpass reads known spawning as a rearing trigger and never writes it into its modelled `spawning`. The rewriting mode already exists: link runs the overlay before its connectivity phase when a bundle turns the overlay on. What is missing is the trigger without the rewrite, and the cluster SQL that needs it lives in fresh. link's side is wiring, tracked in link's open issue that waits on #189.
- **#189: the caller says which species and which check take the trigger.** bcfishpass is not uniform (review, confirmed in source): rearing on spawning streams and rearing upstream of spawning read known spawning for BT, CH, CO, ST and WCT; rearing downstream of spawning reads it for BT alone; sockeye reads none. So `frs_habitat_connect()` takes `known_species` (who takes the trigger at all) and `known_upstream` (whose upstream check takes it too), and `frs_cluster()` takes `connect_extra_upstream`. fresh hard-codes no species list. The defaults are the second open decision below.
- **#189: nothing is added to `frs_habitat()`.** The issue proposes a `known_habitat_when` argument there, on the premise that `frs_habitat()` calls the overlay after clustering. It calls no overlay at all, and link orchestrates its own phases. The trigger lands on the primitives; a `frs_habitat()` argument is a new feature nobody waits on, left for its own issue if wanted.
- **#189: the trigger reaches link through a new export, not a new argument on the internal.** link takes `.frs_run_connectivity()` through `getFromNamespace()` and pins its seven formals in order; its own test compares them exactly. So that function keeps its formals and becomes a thin wrapper over a new exported `frs_habitat_connect()`, which carries the new arguments. link's own source already asks for that export.
- **#189: the rearing cluster only.** The spawning-cluster branch, `.frs_connected_waterbody()` and the lake and wetland bucket filter (#240, fresh's own) do not take the trigger.
- **#189: three differences from bcfishpass are recorded, not built** (review; `findings.md`, "Where the trigger differs"): overlapping known rows with a negative value, a known-spawning reach that is not accessible, and coho's known rearing. None is asked by a member issue.
- **Names, locked before the baseline:** `frs_habitat_overlay(range_mode = c("contain", "contain_round", "overlap"))`; `frs_cluster(connect_extra = NULL, connect_extra_upstream = TRUE)`; `frs_habitat_connect(conn, table, habitat, species, params, params_fresh, known = NULL, known_col = "spawning", known_species = NULL, known_upstream = NULL, range_mode = "contain", verbose = TRUE)`; internals `.frs_range_pred()`, `.frs_truthy_sql()` and `.frs_known_segments()`; script `data-raw/parameters_fresh.R`.
- **Version:** left to the merge. The PR body carries `Bump: minor` (a new export, new arguments, changed bundled defaults).

## Open decisions

- **#258, the measure tolerance on the same-line access test and the override match: build it in this move, or close it?** The case that prompted it is settled on link's side: link's issue for it closed 2026-10-20, with accessibility now settled after classification in link's habitat gate. link still rounds its break positions and its overrides to the metre, so today's exact override match holds there, and no open link issue asks for a tolerance (searched 2026-12-03). Recommended: **close #258 as no longer wanted** and build nothing; the PR then leaves #258 out of its `Fixes` line and the owner closes it. The other answer, **build it**, is Phase 6 below, written out so either answer can run. Phases 1 to 5 do not depend on the answer.
- **The known-spawning trigger's defaults: every species and every check, or bcfishpass's pattern?** bcfishpass applies known spawning to the downstream-of-spawning rearing check for bull trout only, and to no check for sockeye. Phase 4 builds the two arguments that let a caller reproduce that exactly, so the only question is what a call that sets neither does. Recommended: **defaults apply the trigger to every species with `cluster_rearing` and to every check** (`known_species = NULL`, `known_upstream = NULL`), and link's `bcfishpass` bundle sets `known_species = c("BT", "CH", "CO", "ST", "WCT")`, `known_upstream = "BT"` for parity. The other answer: the defaults carry bcfishpass's lists. Phase 4 builds on the recommended defaults; the other answer changes two default values and their roxygen, nothing else.

## Phase 1: Baselines of today's SQL, before any edit

Added by the review: three phases promise "the default sends the same SQL as before", and each proof needs the statements captured from unedited code. Taken once, here, so a later phase cannot make an earlier capture stale.

- [ ] Before building: `bash "$T/skills/_shared/members_check.sh" "$(git remote get-url origin)" 323 323-backlog-move-6-bcfishpass-parity-in-habi --batch 6` (T from `soul_published_tree`). On a non-zero exit or any line but `FREE`, build nothing of this batch: write the line under `## Open decisions` and stop.
- [ ] Write `data-raw/sql_baseline_323.R`, after the pattern of `data-raw/predicates_fixture_0410.R`: it `devtools::load_all()`s, records every statement the functions below send, and writes them to `tests/testthat/fixtures/sql_baseline_323.rds`. Statements are recorded from `.frs_db_execute` **and** `DBI::dbGetQuery` / `DBI::dbExecute`: `.frs_cluster_both()` sends its phase 2 and phase 3 through `DBI::dbGetQuery()` (`R/frs_cluster.R:536`, `:609`), and the existing "both" test mocks the whole function, so mocking `.frs_db_execute` alone records neither. Mock `.frs_group_required()` and the column lookups as `tests/testthat/test-frs_cluster.R:64-78` does.
  - `frs_habitat_overlay()`: one bridged default call (no mocked test in that file is bridged today).
  - `frs_cluster()`: one call per `direction` (`"upstream"`, `"downstream"`, `"both"`).
  - `.frs_run_connectivity()`: one call over species that reach the rearing cluster, the spawning cluster and the bucket filter.
  - `frs_habitat_classify()`: one gated call with `barrier_overrides` (for Phase 6, cheap to take now).
- [ ] Run it at this commit, before any file under `R/` changes, and commit the script and the fixture. The script's header records the commit it was run at.
- [ ] A test, `tests/testthat/test-sql_baseline_323.R`, re-records the same calls with the same mocks and `expect_identical()`s them to the fixture. It passes now; it is what Phases 3, 4 and 6 must keep green with their defaults. Prove it can fail: change one character of one template, watch it go red, restore.

## Phase 2: Bundled parameters match bcfishpass (#219)

- [ ] Before building: the Phase 1 members re-check, run again.
- [ ] Test first, in `tests/testthat/test-frs_params.R`: the bundled `parameters_fresh.csv` has `spawn_gradient_min == 0` on every row, and its BT row has `cluster_rearing` TRUE, `cluster_direction` `"both"`, `cluster_bridge_gradient` 0.05, `cluster_bridge_distance` 10000, `cluster_confluence_m` 10. Run it and see it fail on both.
- [ ] New `data-raw/parameters_fresh.R` holds the full 14-column, 12-row table with the two changes, and writes it with `write.csv(..., row.names = FALSE, quote = FALSE, na = "")` so empty cells stay empty. Its header cites, per column, the bcfishpass file and the commit read (`findings.md`, "bcfishpass source"). Remove the `access` block and its `write.csv()` and `cat()` lines from `data-raw/bcfishpass_params.R` (lines 18-27, 34-35), leaving a one-line pointer to the new script. Do not run `data-raw/bcfishpass_params.R`.
- [ ] Before running the new script, read the committed CSV into R and keep it; after, read the new one and compare **cell by cell** (`which(old != new | is.na(old) != is.na(new), arr.ind = TRUE)` on the two frames as character matrices): the differing cells are `spawn_gradient_min` on all 12 rows and the five BT cluster cells, 17 in all. `all.equal()` reports per column and would hide a second wrong cell. Expected and harmless: `0.20` is written `0.2`, and `spawn_gradient_min` reads back as integer.
- [ ] `git diff --stat inst/extdata/` names `parameters_fresh.csv` alone. Run the script twice: the second run leaves no diff.
- [ ] Follow the old default out of the prose, and nothing else: `vignettes/habitat-pipeline.Rmd` lines 65-66 ("we are experimenting with a default set at 0.25%"; the vignette has no `.Rmd.orig`, so the `.Rmd` is the source) and `data-raw/vignette_habitat_pipeline.R` lines 55-58. `grep -rn "0\.0025\|0\.25%" R/ README.md vignettes/ data-raw/vignette_habitat_pipeline.R data-raw/pipeline_wsg.R` and read each hit: the vignette's `co_spawn_025` scenario is a deliberate comparison with explicit ranges and stays.
- [ ] No cached vignette data is regenerated: `data-raw/vignette_habitat_pipeline.R` classifies with explicit `ranges` through `frs_classify()` and reads only `access_gradient_max` from the bundled row (its line 65). Confirm with `grep -n "co_fresh\|spawn_gradient_min" data-raw/vignette_habitat_pipeline.R` before relying on it.
- [ ] Run the whole suite. A live test that asserts a count from the bundled defaults may move: for each one that does, show the old and new number and why, and never loosen an assertion to make it pass.
- [ ] `NEWS.md` opens at `# fresh 0.58.0` with no development heading: add `# fresh (development version)` above it, and under it a bullet marked **This changes output**: which runs move (bundled defaults only) and which do not (any caller passing `params_fresh`, link included).

## Phase 3: One range rule, three modes, on the overlay (#178)

- [ ] Before building: the Phase 1 members re-check, run again.
- [ ] First, with no behaviour change: move the truthiness clause at `R/frs_habitat_overlay.R:345` into `.frs_truthy_sql(expr)` in `R/utils.R` and the range predicate at lines 330-331 into `.frs_range_pred(mode, seg = "s", src = "k")`. Phase 1's baseline test stays green: that is the proof the extraction changed no text (review: done here so Phase 4 does not move it after this phase's proof).
- [ ] Tests first, in `tests/testthat/test-frs_habitat_overlay.R`, on `pg_temp` tables beside the existing bridge fixtures (lines 545-640). Against a source range `[100, 200]`, four segments: A `[100, 200]`; B `[99.6, 200.4]`; C `[80, 130]`; D `[200, 260]`. Expected flips: `"contain"` A; `"contain_round"` A and B; `"overlap"` A, B and C; D under none. D guards the closed-interval defect: restore `>=`/`<=` in the overlap predicate and watch it go red.
- [ ] Two more cases, each guarding a part of `"contain_round"` the four cannot see (review):
  - segment `[100, 200.5]` against `[100, 200]` is **not** flipped: `round(200.5::numeric)` is 201; without the `::numeric` cast it rounds to 200 and flips. Drop the cast and watch it go red.
  - segment `[100, 200]` against a source range `[100.4, 199.6]` **is** flipped: both source ends round. Drop `round()` on the source side and watch it go red.
- [ ] `R/frs_habitat_overlay.R`: add `range_mode = c("contain", "contain_round", "overlap")` after `species_col`, resolved with `match.arg()`. It applies only when `bridge` is set; in direct mode any value but `"contain"` is an error that says so. The three predicates:
  - `"contain"`: lines 330-331 as they stand, copied exactly (line 331 has three spaces before `<=`).
  - `"contain_round"`: `round(s.downstream_route_measure::numeric) >= round(k.downstream_route_measure::numeric) AND round(s.upstream_route_measure::numeric) <= round(k.upstream_route_measure::numeric)`. The cast is part of the rule: `round()` on `double precision` rounds half to even and on `numeric` half away from zero, and bcfishpass casts.
  - `"overlap"`: `s.upstream_route_measure > k.downstream_route_measure AND s.downstream_route_measure < k.upstream_route_measure`. Strict.
- [ ] Roxygen: replace the "Range containment, not point match" paragraph with the three modes and when each fits (a network broken at the range ends: `"contain_round"` is bcfishpass's rule; one that is not: `"overlap"`, which credits a whole segment for any part inside the range, so long segments overhang), and that the default is unchanged. Do not call the modes nested: a sub-metre segment just past a range end, `[200.1, 200.4]`, is taken by `"contain_round"` and not by `"overlap"`. `@param bridge` names `range_mode`.
- [ ] `devtools::document()`; NEWS bullet.

## Phase 4: Known spawning as a rearing trigger (#189)

- [ ] Before building: the Phase 1 members re-check, run again.
- [ ] Read first, all of it: `R/frs_cluster.R`, `.frs_run_connectivity()` at `R/frs_habitat.R:1271-1390`, `.frs_key_match()` / `.frs_lfid_pair()` at `R/utils.R:1639-1680`, and `tests/testthat/test-habitat_partition_293.R:880-951`. `label_connect` is read at five SQL sites (review): `.frs_cluster_upstream()` line 270; `.frs_cluster_downstream()` line 366; `.frs_cluster_both()` phase 2 line 515, phase 3 line 562 (`COALESCE(h2.%s, false)` over a `LEFT JOIN` at 573) and the final UPDATE line 632 (`h.%s IS NOT TRUE`).
- [ ] Tests first, on `pg_temp` synthetic tables (`tests/testthat/helper-synthetic.R`), one fixture per SQL site, because one kept cluster proves one site:
  - `direction = "upstream"`: a rearing cluster with only known spawning upstream is removed without `connect_extra`, kept with it, and removed again with `connect_extra_upstream = FALSE`.
  - `direction = "downstream"`: a cluster with only known spawning downstream is kept with `connect_extra`.
  - `direction = "both"`, known spawning upstream only: kept, and removed with `connect_extra_upstream = FALSE`.
  - `direction = "both"`, known spawning downstream only: kept; with a segment of 5% or more between the cluster and the known reach, removed.
  - `direction = "both"`, a segment that is itself rearing and on known spawning, in an otherwise unconnected cluster: that segment keeps `rearing` (phase 1's protection).
  - In every case `spawning` is identical before and after in every row; extra rows for another species, and for another watershed group at the same `id_segment`, change nothing.
  - `.frs_known_segments()`: resolves a range-keyed source onto segments under each `range_mode`, for the species asked, counting only a truthy indicator (`1`, `'t'`, `'true'`; not `-1`, `-4`, NULL); its rows are distinct when two source rows cover one segment.
  - `frs_habitat_connect(known = )`: a known-spawning reach is the only spawning near a rearing cluster; the cluster keeps `rearing` and `spawning` stays FALSE on the reach. A species outside `known_species` is unaffected; a species outside `known_upstream` loses the upstream-only cluster.
  - Error paths (#189's test plan): `known` that does not exist, lacks `known_col` or the range columns, or is empty (a no-op, not an error); `connect_extra` missing a key column `habitat` carries; a `known_species` or `known_upstream` code that is not alphabetic.
  - `names(formals(.frs_run_connectivity))` is exactly `conn, table, habitat, species, params, params_fresh, verbose`.
- [ ] `R/utils.R`: `.frs_known_segments(conn, from, bridge, species, col, range_mode, to)` writes a session temp table of `SELECT DISTINCT id_segment, watershed_group_code, species_code` (plus `linear_feature_id` when `bridge` carries it), one row per bridge segment that a `from` row for that species matches on `blue_line_key` and `.frs_range_pred(range_mode)` with `.frs_truthy_sql(col)`, indexed on its keys. It calls `.frs_group_required(conn, bridge)` before reading the bridge.
- [ ] `R/frs_cluster.R`: `connect_extra = NULL` (a schema-qualified table of `id_segment`, `watershed_group_code`, `species_code`, and `linear_feature_id` where `habitat` carries it, whose rows count as `label_connect` TRUE for that species) and `connect_extra_upstream = TRUE` (whether they count in the upstream check: `.frs_cluster_upstream()` and phase 2 of `.frs_cluster_both()`). Rules for the SQL:
  - Every site takes the extra rows as an `EXISTS` (or `NOT EXISTS` in the final UPDATE), never a join: at line 562 `h2` can be NULL, so the match is on the **streams** row `st`, and a second `LEFT JOIN` there would multiply rows and inflate the running `SUM(st.length_metre)` (the defect the comment at lines 542-546 records).
  - Each key match is built by `.frs_key_match()` with its third argument the symbol `lfid` or an inline `.frs_lfid_pair()` call: `test-habitat_partition_293.R:892-900` requires that spelling, and line 905 pins the number of `.frs_key_match()` calls at 19. Raise that count by the number of sites added and name them in the commit message; that is the test's own instruction, not a loosened assertion.
  - With `connect_extra = NULL` the text is unchanged: build each predicate whole and conditionally in R, so no empty `%s` leaves a blank line or trailing space. Phase 1's baseline test is the judge.
  - `tests/testthat/test-frs_cluster.R:165` mocks `.frs_cluster_both` with nine fixed formals; the new arguments need that mock's signature extended. An expected edit.
- [ ] `R/frs_habitat.R`: add exported `frs_habitat_connect()` (signature under "Names") holding the body `.frs_run_connectivity()` has today. When `known` is given it builds the trigger table once with `.frs_known_segments(from = known, bridge = table, species = <species with cluster_rearing, within known_species>, ...)`, passes it as `connect_extra` to the `cluster_rearing` call only (line 1287) with `connect_extra_upstream = sp %in% known_upstream` (TRUE when `known_upstream` is NULL), and drops it on exit. `.frs_run_connectivity()` keeps its seven formals and becomes `frs_habitat_connect(conn, table, habitat, species, params, params_fresh, verbose = verbose)`. The existing tests at `tests/testthat/test-frs_habitat.R:574-650` and `tests/testthat/test-frs_bucket_connected.R:235` pass unedited: that, with Phase 1's baseline, is the evidence the wrapper changed nothing.
- [ ] `frs_habitat()` itself is not changed: both of its calls (lines 566 and 706) keep calling `.frs_run_connectivity()`.
- [ ] Roxygen for `frs_habitat_connect()` with an `@examples` block in the package's `\dontrun{}` style for functions that need a database, `@family habitat`, `@export`. It states bcfishpass's pattern (which species, which check) as the settings that reproduce it, and the three recorded differences. `frs_cluster()` documents both new arguments. Add `frs_habitat_connect` to `_pkgdown.yml` beside `frs_habitat_classify`; `devtools::document()`, then `pkgdown::check_pkgdown()`.
- [ ] `CLAUDE.md`, Architecture and Key Patterns: `frs_habitat_connect()` is the exported connectivity step `frs_habitat()` runs after classify.
- [ ] NEWS bullet: the new export, the two `frs_cluster()` arguments, and that no existing call changes.

## Phase 5: link is unchanged

- [ ] Before building: the Phase 1 members re-check, run again.
- [ ] List what link reaches: its exported calls (`lnk_preflight_fresh()` names them) and the four internals it takes through `getFromNamespace()` (`.frs_run_connectivity`, `.frs_habitat_models`, `.frs_near_river_specs`, `.frs_sql_num`), read from link's `R/lnk_preflight_fresh.R` at its `origin/main`, never from an installed link, which can be many releases behind. For each one this branch touched, state what link's call now does. link also reads fresh's bundled thresholds and method CSVs and checks `parameters_fresh.csv`'s column names: confirm this branch changed neither file nor any column name.
- [ ] Run link's test suite against fresh `origin/main` and against this branch, each fresh installed into its own temporary library with link checked out fresh at its `origin/main`, and compare test by test: every status and pass count identical. The method is in `planning/archive/2026-11-issue-318-watershed-group-keying/README.md`. Read link's SKIP count in both runs and confirm its classify, connect and pre-run-check tests ran: two runs that both skip the database tests match and prove nothing.
- [ ] Record the test count, the skip count and the result in `findings.md`.
- [ ] File a link issue (review: #178's benefit has no home otherwise) carrying what link has to do to use the new range rules: opt its overlay into a `range_mode`, give its habitat gate's own containment test the same rule, and measure on a Babine sockeye run whether either rule recovers the known habitat #178 reports missing. This PR closes #178 on the mechanism, with no recovery number, and its body says so.

## Phase 6: Measure tolerance on classify (#258) — only if the owner says build

Skip this phase, and leave #258 out of the PR's `Fixes` line, unless the owner's answer to the open decision says build. Read the answer in #323's body, in the last `### Answered at the plan gate` subsection, before anything else.

- [ ] Before building: the Phase 1 members re-check, run again.
- [ ] Tests first, in `tests/testthat/test-frs_habitat_classify.R`, on synthetic tables: with `tolerance_m = 1`, a segment starting 3 mm above a break and one starting 3 mm below an unrounded break are both blocked, and an override 0.4 m from its break still lifts it (the issue's acceptance). `tolerance_m = 0` is judged by Phase 1's baseline test, not by a new one.
- [ ] `R/frs_habitat_classify.R`: `tolerance_m = 0` after `barrier_overrides`, a single finite non-negative number. At 0 the SQL text is unchanged. Above 0 the same-line test at lines 344 and 636 becomes `b.downstream_route_measure <= s.downstream_route_measure + <tol>` and the override match at lines 640 and 654 becomes `abs(ovr.downstream_route_measure - b.downstream_route_measure) < <tol>`, the number written through `.frs_sql_num()`. Thread it into `.frs_access_with_overrides()`.
- [ ] `frs_habitat()` passes nothing new: the argument is on `frs_habitat_classify()` only, where link calls it.
- [ ] Roxygen, `devtools::document()`, NEWS bullet.

## Owed at the end (reported, done after merge)

- [ ] link moves its fresh pin and takes the trigger: its connectivity phase calls `frs_habitat_connect()` in place of the internal and passes the bundle's known-habitat table with `known_species` and `known_upstream` set to bcfishpass's pattern, and the parity check on a Morice steelhead run is made there, on a database with bcfishpass's tables. That is link's open issue that waits on #189; this PR ships the primitive and no parity number.
- [ ] `planning/backlog.md`: `/gh-pr-merge` ticks move 6. Move 5 (#322) waits on it.

## Validation

- [ ] Tests pass: `Rscript -e 'devtools::test()' 2>&1 | grep -E "(FAIL|ERROR|PASS)" | tail -5`, against a database, not all skipped (read the SKIP count)
- [ ] `lintr::lint_package()` adds no lint over `origin/main` (compared per file and linter, from a worktree of `origin/main`)
- [ ] `/code-check branch` clean
- [ ] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion

How each change is proved:

- **Defaults send today's SQL:** Phase 1's committed fixture, taken from unedited code, against a re-recording in every later phase; the test was shown to fail on a one-character change.
- **#219:** the pinning test fails before and passes after; the cell-by-cell comparison shows 17 cells moved and no other; `data-raw/parameters_fresh.R` run twice leaves no diff.
- **#178:** six cases separate the three modes; each of the closed overlap, the missing cast and the missing source-side `round()` was restored once and turned its own test red.
- **#189:** one fixture per SQL site; `spawning` unchanged in every row; `connect_extra_upstream = FALSE` removes exactly the upstream-only clusters.
- **link:** its suite gives identical results against `origin/main` and the branch with its database tests run, not skipped; the internals' formals are unchanged.
- **PR body:** `Fixes #323`, `Fixes #219`, `Fixes #189`, `Fixes #178`, and `Fixes #258` only if Phase 6 ran; `Bump: minor`.
