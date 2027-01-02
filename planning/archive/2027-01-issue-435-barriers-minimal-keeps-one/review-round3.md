## Checklist read

- `code-check-infra.md`: in full
- `code-check-python.md`: in full
- `code-check-r.md`: 31 of 144 headings read, 113 not: `on.exit()` at top level; `data-raw/` loads the source tree; regenerated binaries; tests that silently do not run; testthat counts an error under `error`; `skip_if_not()`; base name shadowing; `$` partial-matches (part); database driver values; RPostgres can commit nothing; `::text` spelling; `paste()` zero-length; `read.delim()` quotes; `aggregate()`; Postgres row order; a CTE used once; `sprintf("%g")`; float formatting; `information_schema` lookup; Rscript reads as it runs; `tempfile()`; tests under `R CMD check`; `pkg::` in a test; `function(...)` mock; `sort()`/`order()` collation; `expect_false(identical())`; `ifelse()` all-NA; `tolerance` is relative (part); range totals; `vapply(USE.NAMES)`; `c(name = x)`
- `code-check-shell.md`: 0 of 81 headings read; the diff has no shell outside the generated Resume block
- `code-check-spatial.md`: 5 of 103 headings read, 98 not: the four FWA rules (route measures, main flow, lookup area, watershed codes) and the main stem's downstream end
- `code-check.md`: the prose of all 14 Mechanisms, and 6 more headings (edits during a test run; preview flag; documentation staleness; interpolated-value assertions; committed secrets; credentials); the rest not

index, diff and changed files read from file

Reviewed as of commit d1417f58, which the diff holds; line numbers are that commit's. Two commits landed during the review: they change findings.md's Phase 3 (ATNA added), progress.md and the task list, and add planning/active/scripts/. Those are **not** reviewed here. None of the files with a finding moved, apart from findings.md below line 96.

## Findings

No bug found in the function. All seven are sentences that are false as written.

- **[severity: fragile]** (F1) R/frs_barriers_minimal.R:165 — "a missing local code makes it NULL" is false. The function's rule is a `CASE` that ends in `ELSE FALSE`, so a missing local code, on either side or both, gives TRUE or FALSE. Run: 1,224 combinations of codes with one or both local codes missing, on one line and on two, gave 0 NULL. Only a missing **watershed** code gives NULL. `research/fwa_upstream_predicate.md`'s own table ("Missing and placeholder codes", the 8-argument columns for upstream) says the same, so the comment contradicts it. The advice, to use `EXISTS`, is sound; its reason is wrong, and a reader who trusts it would guard the wrong column. planning/active/task_plan.md's Phase 2 box says "a missing code", which is true of the watershed code alone.
  - **Rule:** none

- **[severity: fragile]** (F2) planning/active/findings.md:71 and data-raw/barriers_minimal_435.R:26-28 — "all barriers kept today are cuts in the builds (0 exceptions)", and "`kept_uncut` counts barriers the old statement keeps that the build did not cut at", both claim more than was counted. `kept_uncut` counts kept barriers that `frs_break_apply()`'s rule **would** cut at, more than 1 m inside a segment of the group, where no cut was made. Kept barriers that the rule skips are not counted, and the branch's own `scan.tsv` holds them: in sets where old and new keep the same rows, 39 kept barriers in `default_minimal` and 40 in `default` stand 1.1 to 1.5 m above the start of a segment that was not cut there, each with `kept_uncut` 0. They are #440's case, which the next bullet of findings.md describes. What holds: no kept barrier is a missing cut by the break rule. The body of #435 has the same sentence ("Every barrier today's statement keeps is a cut in both builds").
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** (F3) R/frs_barriers_minimal.R:39-41 and man/frs_barriers_minimal.Rd:31-33 — the `tolerance` argument still says it "prevents near-coincident gradient barriers (different gradient classes at the same vertex) from cancelling each other out". After this change the tolerance does not do that: the lower-measure rule does. Run at `tolerance = 0`: two rows at one vertex both stay, and of two rows 0.5 m apart the lower stays, so nothing cancels at any tolerance. What the tolerance still does, on ordinary codes, is keep the upper of two barriers that stand within it. This is the argument rounds 1 and 2 changed; the sentence they cut stood beside this one, which the fix made stale.
  - **Rule:** code-check.md "Documentation Staleness"

- **[severity: fragile]** (F4) R/frs_barriers_minimal.R:5-7 and man/frs_barriers_minimal.Rd:44-46 — "The result is the minimal set of points needed ... equivalent to bcfishpass's 'non-minimal removal' step" was true of the statement this branch replaces and is not true of the new one. That step (read in a local bcfishpass checkout) deletes in one statement every barrier that has another downstream, as `frs_barriers_minimal()` did at v0.68.1. The new function keeps more where codes fall: 84 places per build in `back.tsv`. "The minimal set" also disagrees with the new line 23-24, "a point more than strictly needed can stay" (run: 4 of 240 random sets kept a row that could go). The diff did not touch this sentence; it is a copy of the fact the diff changed. It needs only the limit: the same rows on codes that rise going upstream.
  - **Rule:** code-check.md "Documentation Staleness"

- **[severity: fragile]** (F5) R/frs_barriers_minimal.R:20-21 and man/frs_barriers_minimal.Rd:60-61 — "On a line whose local codes fall going upstream, the codes can put two points each upstream of the other, across lines too" gives the wrong cause for "across lines". Two points on two lines are each upstream of the other only where a local code sorts below its own watershed code. With every local code at or under its watershed code, 0 of 1,296 pairs of codes were mutual across two lines. And `100.5` / `100.2` at every position of two lines is mutual though nothing falls. On falling ordinary codes what crosses lines is a ring of three or more, as in the test "a ring across two lines". Round 1 rewrote the sentences after this one.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** (F6) research/fwa_upstream_predicate.md:105-107, with planning/active/findings.md:26 and the comment at data-raw/barriers_minimal_435.R:413-414 — "the local code sorts below the line's own watershed code: any two positions on it, and on two such lines, are each upstream of the other" is false for two kinds of such codes. (a) A local code that is an ancestor of the watershed code sorts below it, but the tributary test excludes it ("is not under it"): `100.5` / `100` at 100 m and 500 m gives TRUE one way and FALSE the other. (b) Two such lines with different watershed codes, `100.5` / `100.2` and `100.7` / `100.2`, give FALSE both ways. It holds where the watershed code is not under the local code and, for two lines, where they share the watershed code. This is the section round 1 changed.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** (F7) tests/testthat/test-frs_barriers_minimal.R:47 and data-raw/barriers_minimal_435.R:8-9 — "on one line the measure decides" is the sentence round 1 found false and fixed in the help and CLAUDE.md; these two copies stayed, as did the label in planning/active/findings.md:85. A lower row with no local code does not remove the upper one: `100` / NULL at 100 m and `100` / `100.2` at 500 m keeps both (run again). The comment at data-raw/barriers_minimal_435.R:103 has it right: "on one line only where its measure is lower".
  - **Rule:** code-check.md "Documentation Staleness"

## Enumeration

133 entries: every sentence the diff wrote or changed, each figure in findings.md, and the copies; where sentences state one fact they share a line. "F" numbers are the findings above. "Held" means run on the throwaway database, read in the function bodies, or recomputed from the logs.

### R/frs_barriers_minimal.R (man/ is the same text: regenerated from the source and byte-identical)

| line | claim | verdict |
|---|---|---|
| 3-5 | remove any points that have another downstream | held on rising codes; else limited by 14-25 |
| 5-7 | the minimal set, equivalent to bcfishpass's step | F4 |
| 9-10 | about 27,000 to about 700 | not changed; the logs have sets of that size |
| 10-12 | a barrier above the downstream-most one is redundant | held |
| 14 | every point is kept, or has a kept one at or below | held: 240 random sets, tolerances 0, 1, 5, 0 exceptions |
| 14-15 | removed only where a kept one is downstream | held |
| 16-18 | downstream is the function's answer, and on one line only at a lower measure | held |
| 20-21 | falling codes put two points each upstream of the other, across lines too | F5 |
| 21-23 | a ring keeps its first position, with every point at it | held, ties included |
| 23-24 | a point more than needed can stay | held: 4 of 240 sets, none of the 80 on rising codes |
| 24-25 | no dependence on row order | held: 240 sets shuffled, 0 differ |
| 27-30 | temp tables, one backend | held |
| 37-38 | tolerance in metres on the same reach, default 1 | held |
| 38-41 | matches bcfishpass; prevents barriers at one vertex from cancelling | F3 |
| 134 | title: delete every row with a kept one downstream | held |
| 136-137 | works on `left` and `kept` | held |
| 137-139 | what a pass keeps and drops | held |
| 139-141 | no such row means a ring; its first position is kept | held |
| 141-142 | ends when `left` is empty, not when a pass drops nothing | held; the mutant that ends early fails a test |
| 153 | registered before the CREATEs | held |
| 161-162 | direction of `fwa_upstream(b, a)` | held |
| 162-164 | on one line it also answers from the codes | held |
| 164-165 | never behind a bare NOT: a missing local code makes it NULL | F1 |
| 177 | `row_id` finds the row, nothing else writes meanwhile | held |
| 178-179 | `pos` is a fixed order, ties settled together | held |
| 179-180 | a row is never below itself or a tie | held, at tolerance 0 too |

### CLAUDE.md, "Minimal barriers"

| line | claim | verdict |
|---|---|---|
| bullet 1, a | the rule, whatever the codes | held, missing codes included |
| bullet 1, b | on one line only at a lower measure, since it also answers from codes | held |
| bullet 1, c | only a kept barrier removes another | held |
| bullet 1, d | a ring keeps its first position, every row at it | held |
| bullet 2, a | ends when nothing is left | held |
| bullet 2, b | a test reads one line by the measures, or a wrong build passes | held |
| bullet 2, c | pointer to the research file | held |

### research/

| line | claim | verdict |
|---|---|---|
| predicate:3 | header: dates, issues, script, logs | held |
| predicate:99-100 | the last two tests ask neither line nor measure | held, read in the body |
| predicate:102-104 | falling pair, each upstream of the other | held |
| predicate:105-107 | local code below the watershed code | F6 |
| predicate:109-110 | 3,681 pairs, 1,695 lines | held, `falling.tsv` |
| predicate:110-112 | 1,528 lines where every such pair is ordinary | held, `falling.tsv` |
| predicate:114-116 | take the answer only where the measures agree; remove only for a row that stays | held |
| predicate:117-120 | what the function does now | held; "the first" is every row at the first position |
| predicate:120-121 | what it did before | held |
| predicate:121-123 | 7,197 barriers; 57 places in 19 groups | held: in each of the two builds |
| predicate:124-125 | `fwa_downstream()` has the same trait, not guarded | held, #439 |
| predicate:139 | passes 1 m by default | held, not changed |
| walk:12 | the access walk does not yet; #439 has the stream | held, read in #439 |
| README:12 | the file's row | held |

### tests/testthat/test-frs_barriers_minimal.R

| line | claim | verdict |
|---|---|---|
| 29 | title: reduces its copy on temp tables it drops | held |
| 47 | on one line the measure decides | F7 |
| 49 | the source table is only ever read | held |
| 226-228 | section head; what a row is | held |
| 233-238 | the helper's rule, one line by measures, order | held |
| 271 | falls: 100.3 below, 100.2 above | held |
| 283 | the lower of a falling pair | held |
| 288 | the tributary | held |
| 294-297 | ring across two lines, and its comment | held |
| 302 | local code below its watershed code keeps the lower | held |
| 308 | two lines each upstream of the other keep one | held |
| 314 | rising codes keep the lowest of each path | held |
| 319-322 | four row comments (joins below 1, above 1, side channel, another river) | held |
| 327 | two at one position both stay, whatever their codes | held |
| 333-335 | a ring keeps its first position; 1 and 4 at one position | held |
| 341 | ring beside another river's barrier | held |
| 348 | no local code: kept or a kept one below | held |
| 356 | columns of the source, no temp table left | held |

### data-raw/barriers_minimal_435.R

| line | claim | verdict |
|---|---|---|
| 1-2 | what it measures, before the fix | held |
| 4-5 | link reduces per species and group, cuts, drops | held, read in link's prepare step |
| 5-8 | the set is rebuilt, and reduced by v0.68.1's text | held |
| 8-9 | the three steps | F7 for the first; the other two hold |
| 11 | `falling` | held |
| 12 | `known`, on the stored tables it names | held where they still exist (3 of 6 sets); the log's `read_from` says which, and both builds are read too |
| 14-15 | A | held |
| 16-17 | B | held, same rule as `frs_break_apply()` |
| 18 | C | held |
| 19-20 | D | held |
| 21-23 | `near`: 1 to 1.5 m, neither cuts nor blocks | held: 1.04 to 1.488 m in the log |
| 24 | `summary` | held |
| 26 | two checks need no reduction of their own | held (`kept_uncut` reuses the old one) |
| 26-28 | `kept_uncut` | F2 |
| 28-29 | `scan` | held |
| 31-35 | usage, cache, logs | held |
| 37-38 | connection; reads, and temp tables only | held |
| 63-64 | PGHOSTADDR and PGSERVICE | held |
| 95 | `hi` upstream of `lo` at 1 m | held |
| 103 | the same, one line only at a lower measure | held |
| 110-114 | what `bm_reduce()` takes and returns | held |
| 116-118 | starting from what the old statement keeps is the same | held, by argument: those rows are free in the first pass |
| 134 | v0.68.1 word for word | held against origin/main |
| 152 | every row dropped here has a kept one below | held |
| 179-180 | the break rule | held |
| 187 | the access view's filter | held, read in link |
| 235-238 | which barriers are read | held, read in link |
| 250-251 | what part D reads | held |
| 281 | reduce a shared set once | held |
| 290, 314 | labels B and C | held |
| 341-342 | the scan and its kept barrier | held |
| 359-360 | label D and the walk | held |
| 367 | part below the first barrier inside | held |
| 412-414 | neighbouring segments, the two kinds | F6 for the second kind |
| 434 | ordinary where all its rows are | held |
| message, 437 | with ordinary codes throughout | held for the falling pairs, which is what is counted |
| 516-517 | found by `scan` | held |

### planning/active/findings.md, figures

| line | claim | verdict |
|---|---|---|
| 30 | 3,681 and 1,695; 3,329, 1,528 and 184 | held, `falling.tsv` |
| 26 | any two positions, local below watershed code | F6 |
| 36-39 | rows 60, 38, 808, 40; today 51, 35, 807, 9; last column 0 | held, `known.tsv`; the middle column (11, 3, 764, 0) is in no log here |
| 41 | 16 and 13 barriers, none with a kept one below | held, `known.tsv`; MMUS from the builds, its stored table being gone |
| 41 | 4 of ATNA's and 3 of ELKR's codes are odd | not checked, no log |
| 48 | 293 places on 197 lines | not in these logs; agrees with the sweep's record |
| 49-54 | the five cases keep nothing today | held, run on the old function |
| 66 | 20:24 to 21:05 UTC | held against the logs' times |
| 70 | 7,197; 84; 57; 19 groups | held, the same in each build |
| 70 | 2.9 and 2.5 km; 0.04 km; 34 blocked | held: 2.858, 2.458, 0.038; 34 of 41 and of 42 |
| 71 | table and two lines the same on both builds | held |
| 71 | all kept barriers are cuts, 0 exceptions | F2 |
| 71 | walk recomputed, 0 differences; no ring in 2,422; nothing lost | held |
| 72 | 430 rows, a kept barrier within a rounded metre of the end | held: all at the segment's start |
| 74 | 500 random sets, 5 groups; 343 s to 74 s | 74 held (73.8 in `timing.tsv`); the rest not checked, no log |
| 75 | neither build uses subsurface flow | held for what came back and `scan` |
| 79 | 480 sets, 180 with a ring | not checked, no log; 240 of my own agree |
| 80 | 84,259, 139,917 and 102,193 rows, the three groups with the largest sets | held; the timings have no log |
| 83-88 | the four builds with one step left out | held: each re-run on a scratch copy, failing exactly the tests named |
| 90 | third case keeps 1 and 3 | held |
| 91 | old statement fails all five, passes the ordinary set | held, re-run |
| 92 | 1,046 tests, 4,058 expectations, 7 skips | not checked, no log |
| 96 | after the sixth decimal; three groups row for row | not checked, no log |
| 100-102 | 51, 14, 14, 168, 168 before; 1 segment each; 0.038 and 1.124 km | before-side held in `reduction.tsv` and `segments.tsv`; after-side has no log |
| 104 | every barrier kept before is kept after | held for the province in `reduction.tsv` |
| 106 | why the sentence was cut | held: two codes, and the odd code, each remove a row within 1 m |

### Copies elsewhere

| line | claim | verdict |
|---|---|---|
| R/frs_break.R:56, man/frs_break_find.Rd:77 | treats every row as a barrier | held |
| README.md:92; CLAUDE.md:53, 100, 109, 341; _pkgdown.yml | name it, or its scratch table | held |
| NEWS.md:778 | the release that added it | held, dated |
| planning/backlog.md:346 | #432's case, as run that day | held, dated |
| vignettes/ | no mention | held |

### The statements `.frs_barriers_reduce()` writes

`to` already there with `overwrite = FALSE` never reaches these: `CREATE TABLE <to>` in the caller fails first ("relation already exists"), and the old table is left as it was (run).

| statement | empty table | ties on all four keys | a NULL code |
|---|---|---|---|
| `CREATE TEMP TABLE left AS SELECT rank() ...` | 0 rows | one `pos` shared | ranks last; NULLs tie with each other |
| `CREATE TEMP TABLE kept ... WHERE false` | made, empty | n/a | n/a |
| four `CREATE INDEX` | fine | fine | fine |
| `ANALYZE left` / `ANALYZE kept` | fine; `kept` is not reached | fine | fine |
| keep the free rows (`INSERT ... NOT EXISTS`) | 0 rows | neither is below the other, so both are kept or neither | no local code: TRUE or FALSE, decided. No watershed code: NULL, so nothing is below it or above it and it is kept |
| keep the first position (`pos = min(pos)`) | `min()` is NULL, 0 rows, the loop ends | every tied row | `pos` is never NULL |
| settle (`DELETE ... EXISTS`) | not reached | tied rows leave together | as above; a row with no watershed code goes by `pos` |
| final `DELETE ... NOT EXISTS (row_id = ctid)` | 0 rows | by row, so each tied row stays | not read |
| two `DROP TABLE IF EXISTS` on exit | fine | n/a | n/a |

## Checked and held

- The test file on the throwaway database: 19 tests, 61 expectations, 0 failures, 0 errors, 2 skips (the two that need the real network).
- Nothing in link's code was run; its two recipes that the script copies were read in a local checkout.
- Searched the diff, the Resume block left out, for home paths, private addresses, tailnet names, e-mail addresses and credential values: nothing beyond the docker default login the brief accepts.
