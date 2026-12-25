# Code check of #355, branch diff, round 4 (enumeration)

Reviewed at a8e81da7 against `origin/main` (a904e9f9).

## Checklist read

- `code-check-infra.md`: in full.
- `code-check-r.md`: 23 of 138 headings read, their evidence blocks and tables skipped; the other 115 were not. Read: "`on.exit()` at a script's top level never fires"; "A `data-raw/` script must load the source tree, not the installed package"; "Tests that silently do not run"; "testthat counts an uncaught error under `error`, not `failed`"; "A `skip_if_not()` skips only its own `test_that()` block"; "Cross-function consistency for label/string normalization"; "`$` on a list partial-matches, so a longer sibling key answers for a missing one"; "A database driver's value is not a base R type — and it fails twice"; "A value compared as `::text` in SQL has PostgreSQL's spelling, not R's"; "Inserting a helper between a roxygen block and its function rebinds `@export`"; "`nzchar(NA)` is TRUE — non-empty checks silently pass NA"; "`paste()` with a zero-length argument returns length ONE, not zero"; "Under `R CMD check`, tests run from a temp dir against the INSTALLED package"; "CSV whitespace: `trim_ws` and `strip.white` do not do what the name suggests"; "`expect_false(identical(x, y))` cannot fail when the two are different types"; "`[[` on a named ATOMIC vector with an absent key is an error, not `NULL`"; "R's `yaml` returns a mixed int/float sequence as a list, not a numeric vector"; "Postgres row order is never fixed unless the query fixes it, ..."; "`sprintf("%g", x)` writes `Inf` and `NA` into SQL as bare words, ..."; "An `information_schema` lookup by the literal table name misses what Postgres resolves"; "Rscript reads a script as it runs, ..."; "A `function(...)` mock hides arguments the real callee no longer accepts"; "`ifelse()` with an all-NA test returns a logical vector, ...".
- `code-check-shell.md`: headings only, no section read (0 of 77). The diff holds no shell script.
- `code-check-spatial.md`: headings only, no section read (0 of 103). The diff adds no sf, terra, bcdata or GDAL call.
- `code-check.md`: 20 of 39 H3 headings read; the other 19 were not. Read: the prose of all 14 under `## Mechanisms`, tables skipped; "Do not edit files a long test run is reading"; "Bare `y`, `n`, `on`, `off`, `yes`, `no` are booleans in YAML 1.1"; "Documentation Staleness"; "An ordered dispatch makes severity ordering load-bearing, and nothing enforces it"; "An assertion that matches an interpolated value cannot see the claim around it"; "Secrets in Committed Files".
- index, diff and changed files read from file. The index: infra and most of the R part with their first sentences, the rest by heading. The diff: every prose line in scope, all code; of the logs, the `times_*`, `bucket_*` and `groups` CSVs by script, two FRAN plans and the bucket plan by eye, `indexes_*` and `inputs_*` by eye. Of the changed files, the functions the diff touches, their callers and neighbours, in the repo.

## Findings

No finding is in package behaviour. Both are sentences, and both are in places an earlier round changed, so the remedy is to cut, not to reword.

- **[severity: fragile]** NEWS.md:6 and research/id_segment_identity.md:281-284 — both name one exception to the old behaviour and there are two. NEWS: "It used to write every row with no parent segment, **except into a habitat table that carries the route measures**, which already refused it." Research: "used to write such rows, **unless the target was a habitat table with the route measures**". A `near_river` table is also a table "that has the column", and `frs_near_river()` takes a `wsg_code`. On `origin/main` it refused the same whole-group write, with and without measures, and kept its rows (run: 6 rows, 0 with no parent; `.frs_near_river_check_shape()`). So the rows a reader would go looking for in `<to>_near_river` were never written. The branch's own comment in `.frs_persist_delete_key()` says the near_river writer refuses the pair itself.
  - An earlier round changed both sentences (round 3, a8e81da7, which added the exception). Second time short: cut them. In NEWS, end the entry at "before any row is deleted or written (#353)". In research, keep "A row with a NULL in a key column is not constrained. A whole-group write from a table with no `linear_feature_id` into a target that has it is refused (#353)".
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"
- **[severity: fragile]** data-raw/logs/connected_waterbody_384/README.md:3 and :37 — two claims about the file round 3's fix added, `bucket_bulk_bt_repeat.csv`:
  - Line 3 says the directory was "Written by `data-raw/connected_waterbody_384.R`". The script does not write that file. Its `bucket` mode writes `bucket_bulk_bt.csv` and `plan_bucket_slowest.txt` only, all 36 statements, with no `run` column. The repeat file has a `run` column and 12 rows, so it was put together by hand from two runs. Someone re-running to check it would overwrite the first run's log and never get this one. Line 3 was true until a8e81da7.
  - Line 37: "**That plan is not a stable one**: on a second build ... 2.5 s in one run and 0.04 s in the next". The times are in the CSV. The plan is not: no plan was kept for either run of the second build, so a changed plan is inferred from a changed time. The two runs also differ in load: 3 other sessions were active at the 2.514 s insert and 1 at the 0.042 s one. The inference is likely right, but it is written as an observation. #355's body carries a copy ("The slowest insert's plan is not stable").
  - An earlier round changed line 37 (all three rounds have; this sentence came in with round 2 and got its log in round 3). Cut the sentence, and with it the CSV and its table row, which nothing else uses. That also makes line 3 true again. The body's copy goes too.
  - **Rule:** code-check.md "Verification that reads its own output" for the inference; code-check.md "Documentation Staleness" for line 3

## Enumeration

**How the set was built.** A script took every added line of `git diff -U0 origin/main...HEAD` in NEWS.md, CLAUDE.md, `R/`, `tests/testthat/`, `research/`, the script and the log README, kept all of a Markdown line and every comment, roxygen line, trailing comment and `test_that()` name of an R file, joined runs of lines, and split at sentence ends. No word filter. It gave **188 pieces** (a split at a colon makes a few of one sentence two): NEWS 22, CLAUDE.md 4, `R/` 56, tests 42, research 5, script 27, README 32. Error messages are code, so the two new `stop()` texts in `R/frs_params.R` and the one in `R/utils.R` were added by hand: **191**. `man/` is one line. Copies elsewhere came from `git grep` for the issue numbers, `requires_connected`, `connected_distance_max`, `cluster_*direction`, `lake_rearing`, `frs_habitat_species`, `rearing_segs`, `indicator` and "no parent" / "no `linear_feature_id`": 8 places.

Sentences whose text changed in a8e81da7 were measured afresh and are marked (r3). The rest were re-read against the source; "run" means run again in this round.

| place | claim | verdict | how measured |
|---|---|---|---|
| CLAUDE.md:372 (4) | the polygon tables come from one function in the three readers named; L is lakes and reservoirs; no floor means none; the wide path takes the bucket predicate | true | `.frs_waterbody_tables()` callers; `frs_habitat_species()` |
| NEWS:3 | by the rules, as classify does; reservoirs, floor, any width; what it did before | true | code of both sides; live test run |
| NEWS:3 | returns different values from this release; no lake rule or no rules, none | true | code; mocked test run |
| NEWS:3 (r3) | not filtered by connection; `frs_habitat()` filters where the lake rule carries `requires_connected` | true | run: 7 of the 9 bundled species with an L rule carry it, SK and KO do not; the bucket pass has no other switch |
| NEWS:4 (r3) | refused where two connected spawn rules differ in distance, one giving it and the other not included | true | loader read; tests run: differ, none/3000, 3000/none refused; none/none and a single rule load |
| NEWS:4 | refused where the target is not `rearing` | true | test run |
| NEWS:4 | the first rule was read and applied to all spawning | true | `frs_habitat_connect()`, the `break` in the loop |
| NEWS:4 | bundled and link's rules load | true | run: fresh's file and link's six |
| NEWS:5 | a blank takes `"upstream"` / `"both"` | true | tests run |
| NEWS:5 (r3) | reads as an empty string when another row fills the column; a run that used it stopped | true | run: `read.csv()`; `frs_cluster(direction = "")` stops |
| NEWS:6 | refused before any row is deleted or written | true | run: habitat (overwrite, append) and streams, with and without measures, rows unchanged |
| NEWS:6 (r3) | the old behaviour, with one exception | **false: `near_river` tables were refused too** | run on `origin/main` |
| NEWS:7 | once instead of once per spawning segment | true | FRAN plans: 2,598 loops before |
| NEWS:7 | 0.02 to 4.3 s against 0.24 to 4.5 s, five groups | true of the medians the README gives (single runs reach 4.6 and 5.2) | recomputed |
| NEWS:7 | output does not change | true | kept counts equal; the script compares ids |
| NEWS:8 (3) and NEWS:686 (2) | which indicators count; spaces only; no behaviour change | true | run: 10 forms; `.frs_truthy_sql()` unchanged |
| `frs_habitat()`, "Spawning connected to rearing" (5) | one distance or none, refused otherwise; covers all spawning where `cluster_spawning` is on; made against the waterbody | true | loader; the step's branches. The distance caps the trace below the waterbody, not spawning upstream of it; the text does not say otherwise |
| `frs_habitat()`, `params_fresh` (2) | blank takes the listed default | true | the eight defaults |
| `frs_habitat_species()`, "Lake rearing" (7) | what is marked, `habitat_type`, no connectivity check, which species get nothing or no column | true | code; live and mocked tests run |
| `frs_habitat_species()`, comment | as classify marks it; `frs_classify()` needs a range | true (a range, breaks or overrides) | code |
| `frs_habitat_connect()`, details (3) | first connected rule's distance; `params` built another way unchecked; the waterbody | true | code |
| `frs_habitat_connect()`, `params_fresh` (6) | the eight defaults; when 3000 is used | true | each matched to its line |
| `frs_habitat_connect()`, comment (2) | the first rule stands for all; rules in memory are not checked | true | code |
| `.frs_direction_or()` (3) | how `read.csv()` returns a blank, a column of blanks, spaces, and a numeric blank | true | run: `""`, NA, `"  "`, NA |
| comment on `rearing_segs` (4; changed in round 1) | read once; joined again per spawning segment; FRAN 2.1 / 1.1 and 1.0 / 0.05; inlined faster in none | true | plans; medians recomputed, 20 of 20 pairs |
| `frs_habitat_classify()`, `to` (2) | refuses a `table` without the parent column | true | run: overwrite and append, group and custom |
| `frs_habitat_overlay()` (4) | what counts and what does not | true | run |
| `.frs_waterbody_pred()` and its params (7) | one text for three uses; floor and tables shared with the main rule; `"FALSE"` for no rule | true | code |
| `.frs_validate_spawn_requires()` (5) | first rule's target and distance; a later different one is read by nothing; the waterbody check never reads the target | true; "from the first spawn rule that has them" is exact only with the sentence after it | code: `rc_target` unused in that branch |
| two `stop()` texts, `R/frs_params.R` | target must be `rearing`; the two rules and what each says; "give every such rule the same one" | true; giving both the same distance loads | tests run |
| `.frs_persist_delete_key()` roxygen (2; changed in round 1) | refused one way; an append to a habitat table asks too | true | `.frs_habitat_target()` calls it before `overwrite` is read |
| its comment (2; changed in rounds 1 and 2) | what each writer does the other way | true | all three writers read |
| its `stop()` text | the rows would have no parent; write from, or to, another table | true | run |
| script header (18) | modes, what each writes, "present" and "materialized", the recorded statement, a new target per run | true | read against the code |
| script comments (9; the restore comment changed in round 1) | as stated | true | code; the lake pass clears only its own flag, so the wetland pass starts from the entry flags |
| README:3 | written by the script | **false for `bucket_bulk_bt_repeat.csv`** (true before r3) | `write.csv()` / `writeLines()` calls of the script |
| README, file table (8, one r3) | what each file holds | true. "Largest input" is by rows entering the statement, as the table under it shows; SETN has more segments. "Every statement" leaves out the catalog reads | CSVs, plans |
| README, times table and its text (14) | 40 medians; four runs each; same segments kept | true | recomputed, 200 runs |
| README:33 (r3) | one or two other sessions in most runs; largest spread 0.8 s, BABL with the gate on | true | 169 of 200 runs; 0.792 s |
| README:37 (changed in rounds 1 and 2) | 75 to 85 s noted; 0.06 to 0.11, at most 3.0, 7.0 under `EXPLAIN`; 1 row for 8,736; 94 million | true | #355's body, CSV, plan |
| README:37, last sentence (r3) | 2.5 s then 0.04 s on a second build | true | the CSV |
| README:37, last sentence | "That plan is not a stable one" | **not measured: no plan was kept** | directory listing; the CSV's `others` |
| research:3, :10 | dates and what #353 was | true | the diff |
| research:281-282 | a NULL key is not constrained; what #353 changed, 9 of 9, append included | true for habitat without measures and for streams | run on `origin/main` |
| research:282-284 (r3) | the one exception | **false: `near_river` too** | run on `origin/main` |
| research:284 (r3) | refused for every target since | true | run on the branch |
| test-frs_habitat.R (14; one changed in round 1) | joined again when inlined; bundled CO has no floor; what the fixture holds; nothing splits | true | rules read by run; tests run |
| test-frs_habitat_connect.R (7) | how a blank reads; the mock's arguments; the other row keeps the columns character | true | tests run |
| test-frs_habitat_overlay.R (3) | spaces only; text form compared | true | tests run |
| test-frs_params.R:1211 and :1231 | first rule read; its silence would win | true together (see the validator's row) | code |
| test-frs_params.R:1267 (r3) | "The bundled file, and the three of the 0.41.0 predicates fixture" | true | the loop's four files |
| test-frs_params.R, the rest (8) | types of 3000 and 3000.0; what the messages name | true | tests run |
| test-habitat_key_322.R (3), test-utils.R (4) | one way only; neither column still writes; the statement builder refuses too | true | tests run |
| `man/` | copies of the roxygen | true | `roxygenise()` on an export of HEAD gives the same files and NAMESPACE |
| copy: `frs_habitat()`, `to_streams` | a one-sided parent column is an error | true | code |
| copy: `.frs_lfid_pair()` | one side only is the mismatch the chooser refuses | true for a custom AOI and, since #353, one way for a group; no writer reaches the other way | code |
| copy: `.frs_truthy_sql()`, `frs_habitat_predicates()` | which indicators count; the lake bucket | true | code |
| copy: `vignettes/habitat-pipeline.Rmd` | its own lake rearing recipe, lakes and reservoirs of 2 ha | true, and not about this function | read |
| copy: README.md | names the wrappers only | true | read |
| copy: NEWS:61, an earlier release | #353 is one way NULL keys are written | true of that release | read |
| copy: #355's body | "The slowest insert's plan is not stable" | **not measured**, as README:37 | read |

## Checked and found right

- **Behaviour after round 1.** The parsed code of all six changed `R/` files, `test-frs_params.R` and `test-frs_habitat.R` is identical at 904a5b3b and at HEAD. 23498cac changed the timing script's `bucket` mode; c67ccb75 and a8e81da7 changed no code.
- **Tests.** Seven files against the local database, 0 failures and 0 errors: `frs_habitat` 118 passes, `frs_habitat_connect` 36, `frs_params` 273 with 2 skips, `frs_habitat_overlay` 94, `habitat_key_322` 73, `utils` 187, `sql_baseline_323` 12.
- **#353 before and after.** One script on `origin/main` and on the branch, over habitat (overwrite and append), streams and `near_river`, with and without measures. Before: habitat without measures and streams both ways wrote 9 of 9 rows with no parent; the rest refused. On the branch all refuse and keep their rows.
- **Not run.** The timing script in any mode, link's suite, `R CMD check`.
- **Private text.** The added lines were searched for home paths, network addresses, tailnet names, ports, machine labels, passwords and tokens, and email addresses: none found.
