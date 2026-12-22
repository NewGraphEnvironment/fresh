# Code check, round 2 (#325, branch diff at e517c1df against e7efe4a9)

## Checklist read

- `code-check-infra.md`: in full.
- `code-check.md`: the prose of all 14 H3 under `## Mechanisms`, plus "Do not edit files a long test run is reading", "Test the cold/create path of idempotent code, not just the warm no-op" (in part), "Documentation Staleness", "An ordered dispatch makes severity ordering load-bearing, and nothing enforces it", "An assertion that matches an interpolated value cannot see the claim around it" (in part) and "Secrets in Committed Files"; 19 H3 not read.
- `code-check-r.md`: "`on.exit()` at a script's top level never fires", "Tests that silently do not run", "A `skip_if_not()` skips only its own `test_that()` block", "`sprintf("%g", x)` writes `Inf` and `NA` into SQL as bare words, which Postgres reads as column names", "Rscript reads a script as it runs, so never edit a script while a run of it is in flight", "A `function(...)` mock hides arguments the real callee no longer accepts", "`expect_false(identical(x, y))` cannot fail when the two are different types", "`paste()` with a zero-length argument returns length ONE, not zero", "Base name shadowing in formal args", "`ifelse()` with an all-NA test returns a logical vector, whatever `yes` and `no` are", "`Rscript -e` supplies `--args` itself, so adding your own shifts every argument by one", "Cross-function consistency for label/string normalization", "`unlist()` prefixes a `split()` group's name, so reassembling by name silently yields all-NA", "Inserting a helper between a roxygen block and its function rebinds `@export`", "A `pkg::` call in a test passes `devtools::test()` and fails `R CMD check` if `pkg` is undeclared". In part: "A `data-raw/` script must load the source tree, not the installed package", "Under `R CMD check`, tests run from a temp dir against the INSTALLED package", "`deparse(body(f))` excludes formal defaults, so a body scan cannot see a default", "Postgres row order is never fixed unless the query fixes it, so a pick, a float sum and a presence check can each depend on it", "Verify a float-formatting fix in its consumer, not through `as.numeric()`", "An `information_schema` lookup by the literal table name misses what Postgres resolves", "`system2(stdout = TRUE)` warns on a non-zero exit instead of raising, so a `tryCatch(error =)` around it never fires", "`tolerance` in testthat is RELATIVE, so it pins a published figure far more loosely than it looks", "A database driver's value is not a base R type — and it fails twice", "`sort()` and `order()` collate by `LC_COLLATE`, so a canonical form is locale-dependent", "Regenerated binaries churn git even when nothing changed". The other 110 not read.
- `code-check-shell.md`, each in part: "Paths", "`git diff a..b` compares TIPS; a change on `a` shows up as the branch's"; and "A heredoc whose body contains its own delimiter ends early, and the rest runs as shell". The other 74 not read.
- `code-check-spatial.md`: "FWA main flow is not edge type 1000 alone", "A relation between FWA watershed codes is not a place", "A name is not a key: `GNIS_NAME` matches features all over BC", and "FWA `upstream_route_measure` misses the next segment's start" (in part). The other 97 not read.

index, diff and changed files read from file

## Findings

- **[severity: fragile]** R/frs_habitat.R:1019 (and man/frs_habitat_access.Rd:44) — hits a round 1 fix. `frs_habitat_access()` is said to compute "a gradient at the vertices of every blue line in `table`". It does not: it calls `frs_break_find()` without `blk_filter`, so the default TRUE applies and a line whose `blue_line_key` is not its `watershed_key` gets no gradient at all. Reproduced with a near-zero threshold: the 358 side-channel lines of BULK (of 11,657) and the 29 of SKGT (of 3,157) returned 0 rows; with `blk_filter = FALSE`, 280 and 21 of them returned rows. A reader would take a steep side channel as checked for access when it was not.
  - **Rule:** code-check.md "Documentation Staleness"

- **[severity: fragile]** CLAUDE.md:327, research/gradient_breaks.md:9, R/frs_break.R:38 — hits round 1 fixes. The new wording gives the edge types as the whole sampling rule and leaves out the main-flow filter that the default also applies (same evidence as above). The research note is explicit about what is not used ("nor has any vertex on a segment of another edge type") and says nothing of side channels. In BULK 602 side-channel segments (152.1 km) are of a listed edge type and still get no gradient. The new description also contradicts the `blk_filter` entry on the same help page (R/frs_break.R:38, man/frs_break_find.Rd:56; the internal copy is at R/frs_break.R:164): "`FALSE` samples all edge types including side channels". The SQL keeps the edge-type list either way; FALSE only adds the side channels. The comparison with bcfishpass still holds, because its query has both filters.
  - **Rule:** code-check.md "Documentation Staleness"

- **[severity: fragile]** data-raw/break_exits_85.R:70, :179, :188, :227 — a run that stops leaves its `working.x85_<pid>_*` tables behind. The drops (lines 145, 202 to 206, 273, 282) are reached only on success, and no handler runs otherwise. The names carry the process id, so a rerun does not replace them. Reproduced: `link SKGT` with a library path that does not exist stopped at the `stopifnot()` on line 189 and left `working.x85_<pid>_seg` (dropped since). By reading, `breaks` leaves two copies of a group's segments when the oracle check on line 105 fails, which is the case the check exists for, and `habitat` leaves up to four output tables. The header lets the script run on any database that holds fwapg.
  - **Rule:** code-check-r.md "`on.exit()` at a script's top level never fires"

- **[severity: fragile]** data-raw/logs/break_exits_85/README.md:7, data-raw/break_exits_85.R:10 — "The run also checks every row against an R-side oracle over the whole group" is not true of BULK. The script leaves out lines with two vertices at one measure (line 102), and BULK has one, 360881038. At the ten-class ladder that line has 15 entries and 9 exits, so 24 of the 151,576 rows were not checked against the oracle. At link's four classes it has none. The research note states the exclusion for the run lengths only.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** planning/active/task_plan.md:20 — text private to the organisation in a public repo. Kind: the name of a private repository, inside a function name. Round 1 flagged the same kind in progress.md, and that one is fixed.
  - **Rule:** none

## What the frozen SQL record covers

`test-sql_baseline_85.R` compares text, so it covers only the calls it records. I sent the inputs it leaves out through both builds (e7efe4a9 and e517c1df), using a stub for the execute helper, and compared the statements.

| input on a default path | in the record | main and branch, compared here |
|---|---|---|
| class mode, link's four classes, defaults | yes | not repeated |
| class mode with `blk_filter`, `min_length`, `distance` changed | yes | not repeated |
| threshold mode, defaults and the same three options | yes | not repeated |
| `frs_break()`, threshold 0.05 | yes | not repeated |
| `overwrite = FALSE` | yes, class mode only | not repeated |
| link's ten-class ladder | no | identical |
| one class; classes in descending order; unnamed classes | no | identical |
| `threshold` and `classes` together | no | identical |
| threshold 0; threshold 1/3 | no | identical |
| `blk_filter = NA`; another `interval` | no | identical |
| default `to`; every argument given by position | no | identical |
| neither `threshold` nor `classes` | no | the same error, no SQL |
| `frs_habitat_access()` | no | identical (5 statements) |
| `frs_habitat()`'s own statements | no | not compared: they carry the accepted always-on label filter |

No uncovered input gives different SQL, so none of the gaps matters today. With `exits = FALSE` both added pieces are empty strings whatever the other arguments are.

## Checked, nothing found

- The filtered tests, run from a detached worktree at e517c1df: 215 passes, 0 failures, 1 skip (the parallel-worker test, which needs an installed build and was not run here).
- Round 1's other fixes hold. The subtree is Burton Creek's, in ADMS; steelhead rearing there is 16.496 to 16.546 km in the CSV; the mean gradients are in `mean_gradient.csv`; `frs_habitat()` and `.frs_persist_barriers()` are not called from link's `R/`.
- The figures in `research/gradient_breaks.md` agree with the CSVs.
- NULL and NA: `exits` refuses NA, NULL, a number, a string and a vector before any SQL is sent. No sampled BULK vertex (837,864) has a NULL gradient.
- Exits over a table straight from `frs_extract()`, with no index or statistics: SKGT 2.3 s against 1.3 s without, BULK 8.5 s against 6.0 s.
- An exits table given to a reader that ignores labels (`frs_habitat_species(breaks = )`, or a break source with one static `label`): by reading, each exit lies above an entry of the same table on the same line, so it blocks no more than that entry does, apart from the 1 m effect the docs state.
- The test stream in `test-habitat_exits_85.R` has the shape its comment gives: segment start 18.96 m, barrier at 18.96 m that rounds to 19, exit at 164.32 m.
- Private text in the added lines of the changed files: searched for host names, ports, tunnels, local env files, home paths and private repository names. Only the finding above, and home-relative checkout paths in the Resume block of planning/active/progress.md, a form earlier archived plans in this repo also carry.
