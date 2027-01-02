## Checklist read

- `code-check-infra.md`: in full
- `code-check-python.md`: in full
- `code-check-r.md`: 2 of 144 headings read, 142 not: Postgres row order; `information_schema` lookup
- `code-check-shell.md`: 0 of 81 headings read, 81 not: the commit holds no shell
- `code-check-spatial.md`: 2 of 103 headings read, 101 not: FWA `upstream_route_measure` misses the next segment's start; a relation between FWA watershed codes is not a place
- `code-check.md`: the prose of all 14 Mechanisms, and Documentation Staleness; 24 not

index, diff and changed files read from file, apart from these parts: review-plan.md and review-round1.md to review-round3.md, and the unchanged parts of `research/fwa_downstream_walk.md`, `research/README.md` and the test file, were not read; review-round4.md, the scripts in `planning/active/scripts/` and the task plan were read in part. None of them is in this round's candidate set beyond the lines listed below.

Reviewed as of commit eeae8fde; line numbers are that commit's.

## Findings

No bug found in the function. One in the help's new example.

- **[severity: fragile]** R/frs_barriers_minimal.R:64-65 and man/frs_barriers_minimal.Rd:80-81, with the comment at R/…:47-48 and man:63-64 — where two segments hold a barrier's measure, the example gives it the codes of the **lower** one (`ORDER BY … s.downstream_route_measure`, ascending), and its comment says "the segment it stands on". Where this package chooses between the two on purpose, it takes the upper one: `frs_aggregate()` states and uses "the highest `downstream_route_measure`" (R/frs_aggregate.R:37, :185), `research/fwa_point_snap.md`:130 gives it as the rule for any such join, and `frs_habitat()`'s own placing of these same gradient breaks ends each segment where the next one starts (`.frs_enrich_breaks(parent = TRUE)`, R/frs_habitat.R:1015-1027), which is the upper one too (its default arm fixes no order). It is also the segment the barrier came from: `frs_break_find()` samples a segment's vertices from its first to its last but one, so a barrier at a boundary is the first vertex of the segment above.
  - **What it costs, run on the throwaway database with the example's text as written:** line 1 is `100` / `100.2` from 0 to 500.005 m and `100` / `100.3` from 500 m up, and line 2, `100.3` / `100.3`, joins it at 500 m. With barriers at 500 m on line 1 and at 100 m on line 2, the first gets `100.2`, and the tributary's barrier is deleted, though the only one kept stands at the tributary's mouth and not below it. With `s.downstream_route_measure DESC` the first gets `100.3` and both are kept. Both results are the same in all four storage orders, so this is a choice of segment, not a matter of row order. It is the kind of loss round 5's F1 was about, left in one place.
  - **How often:** rare. link's source, which picks the lower segment by name and on purpose (link#367, `.lnk_pipeline_prep_locate()`), counts 3,513 gradient positions in the province that match two segments, 1,530 of them with different local codes. So the example does what link does. It does not do what its comment, or fresh's own rule, says.
  - **Either of these makes it true:** `s.downstream_route_measure DESC` in the `ORDER BY` (run here), or a comment that says the lower segment is taken, as link takes it.
  - **The same claim in planning/active/progress.md:123:** "11,923 with codes, all of them the codes of their own segment". The query behind it counts a barrier as right when its local code is that of **any** segment holding its measure, so it cannot tell the two apart. What it shows is "of a segment that holds them". Whether any of the 11,923 is such a barrier was not checked, on the shared database.
  - **Rule:** code-check-spatial.md "FWA `upstream_route_measure` misses the next segment's start"

## Enumeration

34 entries, in the three parts the brief sets. "R/…" is `R/frs_barriers_minimal.R` and "man" its help page. review-round5.md, which the commit also added, is a record and is not listed.

### (1) What commit eeae8fde added or changed: 16

| where | claim or code | verdict |
|---|---|---|
| R/…:7-8, man:44-45 | once the downstream-most barrier is there, one upstream of it is redundant | held; stands without the cut sentence |
| R/…:47-48, man:63-64 | the pipeline: detect, give codes, reduce | held |
| the same | "the ltree codes of the segment it stands on" | **finding**, for a barrier two segments hold. One that none holds stands on no segment and gets none |
| R/…:56-58, man:72-74 | `DISTINCT ON` line and measure, and the four columns | held: one row per position, so the `UPDATE` has one source row for each barrier |
| R/…:59-63, man:75-79 | the join: same line, start at or below, end above | held: half-open, as the rest of the package has it |
| R/…:64-65, man:80-81 | the order that picks one segment | fixed in every storage order; it picks the lower: **finding** |
| R/…:66-67, man:82-83 | `cols`, and `by` line and measure | held: `frs_break_find()` writes the measure as `numeric` at two decimals, run here with that type, and both sides read the same column |
| man as a whole | generated from the roxygen block | held: byte for byte; the example parses |
| progress:122 | round 4: 66 entries, seven more, four of them in sentences round 3's fixes wrote, no bug | held: review-round4.md, F1 to F4 |
| progress:122 | three were cut and the others reworded | held: `git show 9b02318b` cuts F1's clause, F3 and F4, and rewords F2, F5, F6 and F7 |
| progress:123 | round 5: 57 entries, no bug in the function, one in the example, three false statements | held, by its three findings |
| progress:123 | codes joined by line alone, so a barrier got those of any segment of its line | held: round 5's probe |
| progress:123 | link joins by position | held, read in link's source |
| progress:123 | 400 lines of UFRA, 11,930 barriers, 11,923 with codes, 7 that match no segment | adds up; no log, and not checked on the shared database |
| progress:123 | all of them the codes of their own segment | not shown for a position two segments hold: see the **finding** |
| task_plan:44 | the help says more points than strictly needed can stay | held: R/…:19, man:56 |

### (2) Copies elsewhere of a fact the commit changed or cut: 11

| where | claim | verdict |
|---|---|---|
| NEWS.md:778 | the figure the commit cut, 27,000 to 700 | a released entry; dated, not a candidate |
| README.md, vignettes/, CLAUDE.md, research/, tests, data-raw/, findings.md, task_plan.md | the same figure | none of them has it |
| R/…:28-29, man:23-24 | enrich through `frs_col_join()` if needed | held; sends the reader to the example |
| R/…:111-115, the error for missing columns | use `frs_col_join()` to add the codes from the network | held; does not say by what key |
| vignettes/habitat-pipeline.Rmd:153, 247; man/frs_col_join.Rd; man/frs_channel_width.Rd; man/frs_network.Rd | the other `frs_col_join()` examples | held: none joins by line alone |
| CLAUDE.md:380 | a subquery source must not carry its own alias | held: the example's has none |
| R/frs_aggregate.R:33-39, 185 | a point two segments hold takes the highest start | the package's rule; the example differs: **finding** |
| research/fwa_point_snap.md:130 | the same, for any range join from a point to its segment | the same |
| R/frs_break.R:56, man/frs_break_find.Rd:77 | filter exits out before this function | held: the example asks for no exits |
| findings:74, 79 | what the plain rule keeps is kept | held; a statement about the function, not about the help |
| task_plan, findings, progress | the word "superset", or the help comparing the result with the old rule | none left |

### (3) The help's example, run from `frs_col_join()` to the message, on made-up rows: 7

Each in four orders: segments and barriers as given and reversed. `frs_break_find()` itself was not run, since the throwaway network has no geometry; its rows were written by hand, with its column types.

| case | result | verdict |
|---|---|---|
| round 5's case: each barrier in one segment, the tributary joining below the higher one | codes `100.4` and `100.3`; both kept, in all four | held: round 5's F1 is fixed |
| a position two segments hold, upper local code `100.3`, equal to the tributary's | code `100.2`; the tributary's barrier deleted, in all four | **finding** |
| the same, upper local code `100.4` | the same | **finding** |
| both again with the highest start first | codes `100.3` and `100.4`; both kept, in all four | the change works |
| a position no segment holds, the lowest on its line | no codes; it is kept and removes nothing, so the one above it on its line stays too | held: nothing lost, one more than needed |
| a position no segment holds, between two others | no codes; it stays, and the lowest barrier still removes the coded one above it and the tributary's | held: nothing lost, one more than needed |
| `n_before`, `n_after` and the message | run without error | held |

## Checked and held

- The test file on the throwaway database: 19 tests, 61 expectations, 0 failures, 0 errors, 2 skips (the two that need the real network).
- Searched what the commit added for home paths, private addresses, tailnet names, e-mail addresses, tunnels, local env files and credential values: nothing found.
- The probe tables in schema `working` were dropped.
