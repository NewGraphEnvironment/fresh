# Code check, round 1 (#325, branch diff at 1b50ad95 against e7efe4a9)

## Checklist read

- `code-check-infra.md`: in full.
- `code-check.md`: the prose of all 14 H3 under `## Mechanisms`, plus "Do not edit files a long test run is reading", "Documentation Staleness", "An assertion that matches an interpolated value cannot see the claim around it" and "Secrets in Committed Files"; 21 H3 not read.
- `code-check-r.md`: "A `data-raw/` script must load the source tree, not the installed package", "Regenerated binaries churn git even when nothing changed", "Tests that silently do not run", "testthat counts an uncaught error under `error`, not `failed`", "A `skip_if_not()` skips only its own `test_that()` block", "A database driver's value is not a base R type — and it fails twice", "Inserting a helper between a roxygen block and its function rebinds `@export`", "`identical()` on two reader results tests the reader, not the file" (in part), "Under `R CMD check`, tests run from a temp dir against the INSTALLED package", "`deparse(body(f))` excludes formal defaults, so a body scan cannot see a default", "`expect_false(identical(x, y))` cannot fail when the two are different types", "`tolerance` in testthat is RELATIVE, so it pins a published figure far more loosely than it looks", "Postgres row order is never fixed unless the query fixes it, so a pick, a float sum and a presence check can each depend on it", "`sprintf("%g", x)` writes `Inf` and `NA` into SQL as bare words, which Postgres reads as column names", "Verify a float-formatting fix in its consumer, not through `as.numeric()`", "An `information_schema` lookup by the literal table name misses what Postgres resolves", "Rscript reads a script as it runs, so never edit a script while a run of it is in flight", "A `pkg::` call in a test passes `devtools::test()` and fails `R CMD check` if `pkg` is undeclared", "`system2(stdout = TRUE)` warns on a non-zero exit instead of raising, so a `tryCatch(error =)` around it never fires", "A `function(...)` mock hides arguments the real callee no longer accepts"; 116 not read.
- `code-check-shell.md`: "`git diff a..b` compares TIPS; a change on `a` shows up as the branch's", "Paths"; 75 not read.
- `code-check-spatial.md`: "A name is not a key: `GNIS_NAME` matches features all over BC", "A Freshwater Atlas main stem's downstream end lies on the receiving river's centreline, not at the confluence", "FWA `upstream_route_measure` misses the next segment's start", "FWA main flow is not edge type 1000 alone", "FWA lookup area follows watershed codes, so side channels get the river's", "A relation between FWA watershed codes is not a place"; 95 not read.
- index, diff and changed files read from file

## Findings

- **[severity: fragile]** R/frs_habitat.R:557, R/frs_habitat.R:720, R/utils.R:2197 — a default `frs_habitat()` run does not send main's SQL, and the frozen record cannot see it. The two `UPDATE ... SET label` statements and the `to_barriers` INSERT carry the new `label IS DISTINCT FROM 'gradient_exit'` clause whether or not exits were asked for. The requirement is that the default SQL is byte-identical to main's. Reproduced: every `.frs_db_execute()` statement of one default sequential run (`breaks_gradient = 0.0549`, `to_barriers` set), recorded from main and from the branch, is 206 on each side. Two differ in this way; two more differ only in a generated index name. Both persisted tables came out identical (593 barrier rows, 1,444 habitat rows), so this breaks the stated requirement, not the results. Either add the clause only when exits are on, as `.frs_break_exit_sql()` does, or state the exception where the default is called unchanged.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

  What `test-sql_baseline_85.R` covers of the default paths. The fixture itself is sound: re-recorded from main's `R/`, it is identical to the committed file.

  | default path | in the record | checked here, main against branch |
  |---|---|---|
  | `frs_break_find()`, four classes, with and without options | yes | same |
  | `frs_break_find()`, threshold, with and without options, `overwrite = FALSE` | yes | same |
  | `frs_break()` | yes | same |
  | one class, link's ten-class ladder, unsorted classes, a class at 0, each with every mix of `blk_filter`, `min_length`, `distance`, `overwrite` | no | same (64 calls) |
  | `threshold` and `classes` together, default `to`, another working schema | no | same |
  | `frs_habitat_access()` | no | same |
  | `frs_habitat()`'s own statements and `.frs_persist_barriers()` | **no** | **differ, above** |

  Only the last row matters: it is the one uncovered path the diff edits.

- **[severity: fragile]** research/gradient_breaks.md:45, research/gradient_breaks.md:60 — the subtree is not Richfield Creek's. The AOI these figures come from (data-raw/break_exits_85.R:51, `100.190442.999098.995997.058910.432966`) is in the Adams River group (ADMS). Its named streams there are Burton Creek, whose code it is, and Robert Creek: 189 segments, 113 km. Richfield Creek is in BULK, at `400.431358.773280`. So the 5.2 s and 5.0 s run times and the steelhead rearing gain (16,496 to 16,546 m) are attributed to the wrong stream, in a paragraph about Bulkley. The name is older than this branch in test comments, and an archived findings file already records that the code is in ADMS. This diff carries it into a durable research note, and also into data-raw/break_exits_85.R:18, tests/testthat/test-habitat_exits_85.R:6, planning/active/progress.md:89 and the `area` column of `time_RICHFIELD.csv` and `habitat_RICHFIELD_CO.csv`.
  - **Rule:** code-check-spatial.md "A relation between FWA watershed codes is not a place"

- **[severity: fragile]** research/gradient_breaks.md:9, CLAUDE.md:327, R/frs_break.R:3, R/frs_habitat.R:1019 — "a gradient is taken at every vertex" is wrong, and the research note names only one exception (the top `distance` metres). Both builders sample only edge types 1000, 1050, 1100, 1150, 1250, 1350, 1410, 2000 and 2300. Vertices on 1200, 1300, 1400, 1425 and 1450 (connectors and construction lines, some of them main flow) get no gradient. In BULK that is 11,498 of 916,121 vertices, on 6,183 segments and 730 km; in SKGT, 642 of 169,205. It bears on the exit rule: an exit is the first *sampled* vertex that is not steep, so it can sit past a stretch nobody measured. One BULK exit of 7,701 (four classes) starts directly above a 1,067 m unsampled segment. Line 17's comparison still holds, because bcfishpass has the same edge-type filter.
  - **Rule:** code-check-spatial.md "FWA main flow is not edge type 1000 alone"

- **[severity: fragile]** CLAUDE.md:403 — the default reporter does not start a failure's line with `── Failure`. Reproduced with testthat 3.3.2 and devtools 2.4.6 on one failing and one erroring test: `devtools::test()` prints `Failure ('test-x.R:1:1'): a` from a plain shell, which the anchored grep does match, and `FAILURE: 'test-x.R:1:1'` when run by a coding agent. Only `reporter = "check"` prints `── Failure`. The recommended command works, but the reason given is false, and the recommended grep finds nothing on default output.
  - **Rule:** code-check.md "The probe is broken before the world is"

- **[severity: fragile]** planning/active/task_plan.md:75, planning/active/task_plan.md:76 — two proof statements are contradicted by the branch's own record. Line 75 says only `frs_break_find()` differs among the functions link reaches; `data-raw/logs/break_exits_85/link_reach.txt` lists five changed (`frs_break_find()`, its two builders, `frs_habitat()`, `.frs_persist_barriers()`) and two new ones. `progress.md` notes the change, but this line was not corrected. Line 76 says each number in the research note is in a committed CSV; the mean gradients 0.43 and 0.15 (line 43) and the 16,496 and 16,546 m (line 60, which says it was not logged) are in none. The two gradients are right: the local fwapg gives 0.429 for SKGT and 0.149 for BULK.
  - **Rule:** code-check.md "Documentation Staleness"

- **[severity: fragile]** planning/active/progress.md:37 — text private to the organisation in a public repo. Kind: the name of a private repository.
  - **Rule:** none

## Checked, nothing found

- Exit logic: the finder's rows equal the test helper's R oracle over all of SKGT (tied lines left out) for four classes, one class, threshold 0.05 and threshold 0.2, each at `min_length` 0, 37, 100 and 500.
- An exit is never a barrier and never reaches `to_barriers`: the label filter, both job bodies and the INSERT agree, and the branch's tests for it pass. The filtered run gave 215 passes, 0 failures and 1 skip; the skip is the parallel-worker test, which needs an installed build and was not run here.
- The other figures in `research/gradient_breaks.md` match the CSVs. The bcfishpass statements match its SQL at 7f444f1b, and the User Guide quotations match the text store.
- Private text in the added lines of `CLAUDE.md`, `R/`, `tests/`, `data-raw/` and `research/`: searched for host names, ports, tunnels, local env files, home paths and private repository names; none found.
