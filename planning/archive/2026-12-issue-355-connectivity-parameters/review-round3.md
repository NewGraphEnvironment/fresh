# Code check of #355, branch diff, round 3

## Checklist read

- `code-check-infra.md`: in full.
- `code-check-r.md`: 21 of 138 headings read; the other 117 were not. Read: "`on.exit()` at a script's top level never fires"; "A `data-raw/` script must load the source tree, not the installed package"; "Tests that silently do not run"; "testthat counts an uncaught error under `error`, not `failed`"; "A `skip_if_not()` skips only its own `test_that()` block"; "`$` on a list partial-matches, so a longer sibling key answers for a missing one"; "A database driver's value is not a base R type — and it fails twice"; "Cross-function consistency for label/string normalization"; "`nzchar(NA)` is TRUE — non-empty checks silently pass NA"; "`paste()` with a zero-length argument returns length ONE, not zero"; "CSV whitespace: `trim_ws` and `strip.white` do not do what the name suggests"; "`expect_false(identical(x, y))` cannot fail when the two are different types"; "R's `yaml` returns a mixed int/float sequence as a list, not a numeric vector"; "Postgres row order is never fixed unless the query fixes it, ..."; "`sprintf("%g", x)` writes `Inf` and `NA` into SQL as bare words, ..."; "An `information_schema` lookup by the literal table name misses what Postgres resolves"; "Rscript reads a script as it runs, ..."; "A `function(...)` mock hides arguments the real callee no longer accepts"; "`ifelse()` with an all-NA test returns a logical vector, ..."; "Inserting a helper between a roxygen block and its function rebinds `@export`"; "Under `R CMD check`, tests run from a temp dir against the INSTALLED package".
- `code-check-shell.md`: 1 of 77 headings read, "Paths" (its last lines were cut off); the other 76 were not. The diff holds no shell script.
- `code-check-spatial.md`: headings only, no section read (0 of 103). The diff adds no sf, terra, bcdata or GDAL call.
- `code-check.md`: 19 of 39 H3 headings read; the other 20 were not. Read: the prose of all 14 under `## Mechanisms`, tables skipped; "Documentation Staleness"; "An ordered dispatch makes severity ordering load-bearing, and nothing enforces it"; "An assertion that matches an interpolated value cannot see the claim around it" (its end was cut off); "Bare `y`, `n`, `on`, `off`, `yes`, `no` are booleans in YAML 1.1"; "Secrets in Committed Files".
- index, diff and changed files read from file. The index was read end to end. In the diff, the `times_*.csv` files were read and recomputed by script, two of the four FRAN plans and the bucket plan were read, the other two plans, `groups.csv` and `indexes_*.csv` only in part. Of the changed files, the functions the diff touches, their callers and their neighbours were read in the repo, not every file in full.

## Findings

No finding is in package behaviour. All five are sentences.

**The mechanism.** A fact that holds under a condition is written without the condition. The author measured or read one case (two rules that differ, a species whose rule carries `requires_connected`, a target without measures, a species that clusters) and the sentence names the wider set. The remedy is to put the condition back, not to reword. The table below walks every changed sentence for it.

- **[severity: fragile]** NEWS.md:4 — "`frs_params()` refuses a rules file where a species' spawn rules that carry `requires_connected` give different `connected_distance_max`, **or where one gives none**" is false as written. A species with one connected rule and no distance loads, and so do two connected rules that both leave it out (run: both load; the new test asserts the second). Only a mix of a rule with a distance and one without is refused. A user reading it would add a distance they do not need. The roxygen of `frs_habitat()` has it right ("gives the same one, or none does").
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"
- **[severity: fragile]** NEWS.md:3 — "It is not filtered by connection to spawning, **which `frs_habitat()` does**" is false for sockeye and kokanee. `frs_habitat()` filters `lake_rearing` only where the L rule carries `requires_connected: spawning`; in the bundled rules SK's and KO's L rules do not (read from `frs_params()`: of the nine species with an L rule, seven carry it). The roxygen of `frs_habitat_species()` has it right.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"
- **[severity: fragile]** NEWS.md:6 and research/id_segment_identity.md:281-283 — "It used to write every row with no parent segment" (and, in research, "used to write such rows") leaves out a case that was already refused. Run on `origin/main` (a904e9f9): a habitat target that carries the route measures refuses the same whole-group classify in `.frs_extent_fit()`, before anything is written, and that is every habitat table fresh now writes from a streams table with both measures. The old behaviour holds for a habitat target with no measures (9 of 9 rows NULL) and for `to_streams` with or without them (9 of 9). #353's body says so under "Since PR #405".
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"
- **[severity: fragile]** NEWS.md:5 — "A blank cell reads as an empty string when another row fills the column, **and the run stopped**": it stopped only for a species whose setting is read. The bundled file has blank directions on rows that do not cluster, and runs with it have always finished. A blank `cluster_spawn_direction` is also never read for a species whose rear rule names a lake or wetland (SK and KO), since that path does not use it.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"
- **[severity: fragile]** tests/testthat/test-frs_params.R:1267 and data-raw/logs/connected_waterbody_384/README.md:32,36 — three statements wider than what is behind them:
  - The test comment "Every rules file in use" stands over fresh's bundled file and three fixtures. The fixtures are copies frozen for 0.41.0 that differ from the files fresh and link ship now, and link's own files are not loaded. "The bundled file and the frozen 0.41.0 fixtures" is what the loop reads. (link's files do load; I ran them.)
  - README, last sentence (**an earlier round changed this section**; this sentence came in with the round 2 fixes): "on a second build of the same input the slowest lake insert took 2.5 s in one run and 0.04 s in the next" has no log. The directory holds one bucket run and one plan, and neither the planning files nor #355 record a second build. It may be true; nothing committed shows it.
  - README line 32: BABL's `lake_adjacent` time "is the lake test's". No plan was kept for BABL. The logs show that the gate adds about 4.1 s, which is the clustering and the lake test together; in FRAN, where there is a plan, building the clusters is a large part of it.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

## Claims walked

"True" means checked against the code, a log or a run, as noted.

| where | claim | verdict |
|---|---|---|
| NEWS:3 | lake rearing by the L rule's polygons and floor, whatever the width; what it was before | true (code, live test) |
| NEWS:3 | no lake rule or no rules: no lake rearing | true (mocked test) |
| NEWS:3 | connection filter is what `frs_habitat()` does | **false for SK and KO** |
| NEWS:4 | refused: different distances; a target other than `rearing` | true (run) |
| NEWS:4 | refused: "or where one gives none" | **false as written** |
| NEWS:4 | the first rule has always governed | true (the loop's `break` dates from the first version that read a distance) |
| NEWS:4 | the bundled rules and link's load | true (run over every rules file in link's checkout) |
| NEWS:5 | blank takes its default; reads as an empty string | true |
| NEWS:5 | "the run stopped" | **only where the setting is read** |
| NEWS:6 | refused before any row is deleted or written | true (run: rows unchanged) |
| NEWS:6 | "used to write every row with no parent" | **not for a habitat target with measures** |
| NEWS:7 | once instead of once per spawning segment | true in both FRAN settings (plans: 2,598 loops before) |
| NEWS:7 | 0.02 to 4.3 s against 0.24 to 4.5 s, five groups | true (medians recomputed) |
| NEWS:8, NEWS 0.22.0 line | which indicators count | true (live test) |
| CLAUDE.md, area floors | one table source in every reader; the wide path takes the bucket predicate | true |
| `frs_habitat()`, "Spawning connected to rearing" | one distance or none; covers all spawning when `cluster_spawning` is on; made against the waterbody | true |
| `frs_habitat()`, `params_fresh` | blank takes the listed default | true |
| `frs_habitat_connect()`, details | first connected rule's distance; params built another way not checked | true |
| `frs_habitat_connect()`, `params_fresh` | the eight defaults, and when 3000 is used | true (each matched to its line) |
| `frs_habitat_species()`, "Lake rearing" | every sentence | true |
| `frs_habitat_species()`, code comment | `frs_classify()` needs a range | true enough: a range, breaks or overrides |
| `.frs_direction_or()` | how `read.csv()` returns a blank | true |
| comment on the first connected rule | loader's guarantee, not for rules in memory | true |
| comment on `rearing_segs` (changed by an earlier round) | FRAN has the most rows; 2.1 / 1.1 and 1.0 / 0.05; faster in none | true |
| `frs_habitat_classify()`, `to` | refuses a table without the parent column | true, append and custom AOI included |
| `frs_habitat_overlay()` | what counts and what does not | true (live test) |
| `.frs_waterbody_pred()` | one text for three uses; same floor and tables as the main rule | true |
| `.frs_validate_spawn_requires()` | reads target and distance "from the first spawn rule that has them" | loose: from the first rule with a target, distance or not; its next sentence says so |
| same | the waterbody check never reads the target | true |
| `.frs_persist_delete_key()` roxygen (changed by an earlier round) | refused one way; an append asks too | true |
| `.frs_persist_delete_key()` comment (changed by earlier rounds) | what each writer does the other way | true for all three writers |
| research, provenance and #353 lines | refused since #353; 9 of 9, append included | true |
| research | a target that has the column "used to" get such rows | **not a habitat target with measures** |
| script header and comments | modes, "present" text, one new target per run, flags kept from the first run (changed by an earlier round) | true |
| log README, file table | what each file holds | true; "every statement" leaves out the catalog reads |
| log README, times table | 40 medians, kept counts equal | true (recomputed) |
| log README | one or two other sessions in most runs; largest spread 0.8 s | true (169 of 200 runs; 0.79 s) |
| log README | BABL's time is the lake test's | **not measured** |
| log README, bucket (changed by earlier rounds) | 0.06 to 0.11, at most 3.0, 7.0 under `EXPLAIN`; 1 row for 8,736; 94 million | true (log and plan) |
| log README, bucket (changed by round 2) | a second build: 2.5 s, then 0.04 s | **no log** |
| test-frs_habitat.R comments | polygon list, barrier on a segment end, inlined CTE | true |
| test-frs_habitat_connect.R comments | blank reads as `""`; the other row keeps the columns character | true |
| test-frs_habitat_overlay.R comments | coercion, spaces only | true |
| test-frs_params.R comments | silence differs from a distance; `3000` and `3000.0` types | true |
| test-frs_params.R | "Every rules file in use" | **false** |
| test-habitat_key_322.R, test-utils.R comments | one way only; neither column still writes | true |
| planning (sampled) | fourteen mutations listed; nine species with an L rule; who calls the chooser | true |

## Checked and found right

- **Tests.** Ten files run against the local database, 0 failures and 0 errors: `frs_habitat` 118 passes, `frs_habitat_connect` 36, `frs_params` 273 with 2 skips, `frs_habitat_overlay` 94, `habitat_key_322` 73, `utils` 187, `sql_baseline_323` 12, `frs_habitat_predicates` 120, `test_table_names` 33, `habitat_partition_293` 109.
- **#353 before and after.** The same script on `origin/main` and on the branch: the branch refuses all four shapes (habitat and streams, with and without measures) and leaves the rows as they were.
- **Not run.** link's suite, the bucket and timing modes of the script, `R CMD check`.
- **Private text.** The added lines were searched for home paths, network addresses, tailnet host names, tunnel ports, passwords and tokens: none found. Private repository names were not searched for.
