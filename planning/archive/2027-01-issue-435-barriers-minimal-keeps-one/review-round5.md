## Checklist read

- `code-check-infra.md`: in full
- `code-check-python.md`: in full
- `code-check-r.md`: 21 of 144 headings read, 123 not: `on.exit()` at top level; `data-raw/` loads the source tree (part); tests that silently do not run; testthat counts an error under `error` (part); `skip_if_not()`; database driver values (part); RPostgres can commit nothing; `::text` spelling; Postgres row order; a CTE used once; `sprintf("%g")`; `information_schema` lookup (part); Rscript reads as it runs; `read.delim()` quotes (part); `aggregate()`; `expect_false(identical())`; `tempfile()`; `sort()`/`order()` collation (part); tests under `R CMD check` (part); `function(...)` mock; `paste()` zero-length
- `code-check-shell.md`: 6 of 81 headings read, 75 not, for the one small shell script: quoting (part); parallel writers; bare `wait`; `timeout` (part); `a && b || c`; `grep -c`
- `code-check-spatial.md`: 5 of 103 headings read, 98 not: the four FWA rules (route measures and lookup area in part, main flow, watershed codes) and the main stem's downstream end
- `code-check.md`: the prose of all 14 Mechanisms, and 6 more headings (edits during a test run; preview flag; documentation staleness; interpolated-value assertions; committed secrets; credentials); 19 not

index, diff and changed files read from file

Reviewed as of commit 9b02318b; line numbers are that commit's.

## Findings

No bug found in the function. One bug in the help's example, and three places with a false statement. None of the cut sentences left a neighbour in the help, the script or findings.md that is now false.

- **[severity: bug]** R/frs_barriers_minimal.R:57-60 and man/frs_barriers_minimal.Rd:73-76 — the help's example joins the codes by `blue_line_key` alone, so a barrier gets the local code of an arbitrary segment of its line, not of the segment it stands on. `frs_col_join()` runs one `UPDATE ... FROM`, and with several matching rows Postgres takes whichever it reaches first. The local code is what places a tributary above or below a barrier, so the reduction then answers for the wrong place, and can lose a barrier in the way this branch is about. Run on the throwaway database: line 1 is `100` / `100.2` below 500 m and `100` / `100.4` above, and line 2, `100.3` / `100.3`, joins it between them. With barriers at 900 m on line 1 and at 100 m on line 2, neither is below the other, and a join by position keeps both. The example's join, with the upper segment stored after the lower one, also keeps both; with the two stored the other way round it gives the first barrier `100.2` and deletes the tributary's, though the only other barrier is 400 m above its mouth. With the line 1 barrier at 100 m instead, one storage order keeps a barrier too many. A join that works, run here in both orders: `from` a subquery that matches each barrier to the segment holding its measure, `by = c("blue_line_key", "downstream_route_measure")`. The example is as old as the function (2026-04-22) and no earlier round names it. `@param from` ("Enrich with ltree columns via `frs_col_join()`") is true, but sends the reader to this example.
  - **Rule:** code-check-r.md "Postgres row order is never fixed unless the query fixes it, so a pick, a float sum and a presence check can each depend on it"

- **[severity: fragile]** R/frs_barriers_minimal.R:7-8 and man/frs_barriers_minimal.Rd:44-45 — "On a full watershed group this typically reduces ~27,000 raw gradient barriers to ~700" is not what the branch's own log shows as typical. In `reduction.tsv`, counting each group's distinct sets once, 96 hold 24,000 to 30,000 rows: the median keeps 2,272, 90% of them keep 628 to 4,410, and 8 of the 96 keep 800 or fewer. Over all 775 sets the median share removed is 91%, where 27,000 to 700 is 97%, which 9% of sets reach. The old statement gives almost the same counts, so the fix did not change this. One limit on the comparison: the log's sets are per species, after overrides, and hold falls and user-definite barriers as well as gradient ones. The figure reads as one group's result (#160) stated for all; "in one group" or a range from the log would be true. The sentence is older than the branch, and round 3 passed it as "not changed". NEWS.md:778 has the same figure, as a dated release note.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** planning/active/progress.md:122 — two claims in the line this commit added are false. (a) "three of them in round 3's rewording": it is four. review-round4.md's F1, F2, F3 and F4 each quote a sentence that commit d39d938c wrote (`git show d39d938c`), and that file's own first table marks all four. (b) "The sentences were cut, not reworded": three were cut (the clause on bcfishpass's set, the script's note on `near`, the clause on #440), and the others were reworded: the help's first sentence, the ring sentence ("Points on different lines can count ..."), the example's comment, both boxes in task_plan.md (:41, :42) and progress.md:106. The commit message says neither.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** planning/active/task_plan.md:44 — the ticked box says the help states "that the result is a superset of the plain rule on lines whose codes fall". The help no longer says it: this commit cut the last sentence that compared the two ("where they do not, it can hold more"). What is left, "a point more than strictly needed can stay", compares the result with what is needed, not with the old rule. The fact itself holds: in 250 random sets every row the plain rule keeps is kept, and `lost_by_new` is 0 in the log. So either the box or the help wants the change. task_plan.md was changed in round 4, at two other boxes.
  - **Rule:** code-check.md "Documentation Staleness"

## Enumeration

57 entries, in the three parts the brief sets. "R/…" is `R/frs_barriers_minimal.R` and "man" its help page, which roxygen regenerates byte for byte; "script" is `data-raw/barriers_minimal_435.R`, "predicate" and "walk" the two research files.

### (1) Sentences commit 9b02318b added or changed, and those beside a cut: 21

| where | claim | verdict |
|---|---|---|
| R/…:3-5, man description | removes the points that one downstream makes redundant | held, as limited by lines 12-21: 0 of 250 random sets removed a row with no kept one below it; 10 kept a row that could go |
| R/…:7-8, beside the cut | about 27,000 to about 700, typically | **F2** |
| R/…:8-10, beside the cut | a barrier above the downstream-most one is redundant | held |
| R/…:12-16, beside the change | kept, or a kept one at or below; what counts as downstream | held: 250 sets, tolerances 0, 1 and 5, codes missing in some |
| R/…:18 | points on different lines can count as upstream of one another in a ring | held: the package's ring tests; no set on one line kept a row that could go |
| R/…:19-20 | the first position is kept, with every point at it, and the pass goes on | held |
| R/…:21 | "So" a point more than needed can stay | held: 10 of 250 sets |
| R/…:21-22 | no dependence on row order | held: 250 sets shuffled, 0 differ |
| R/…:49-50, man example | the comment: detect, enrich, reduce for segmentation | held as a comment; the join below it is **F1** |
| script:27-29 | `kept_uncut` counts kept barriers the rule would still cut; 0 when the sets match | held: 0 in all 2,422 rows; stands without the cut sentence |
| script:29-30 | `scan` lists accessible segments with a barrier inside, not among the missing cuts | held, read in the query |
| script:27 | two checks need no reduction of their own | held: both reuse one |
| findings:71 | no barrier kept today is a missing cut by the break rule, 0 in every set | held, `reduction.tsv` |
| findings:72, beside the cut | 430 rows, a kept barrier within a rounded metre of the end, #440 | held: kept barrier 1.106 to 1.48 m above the start in all 430, which is #440's case |
| progress:106 | UFRA is the one group where Phase 1 found a habitat change; GLAR where access does; TATR and ATNA on blocked segments | held: of the accessible segments in `segments.tsv` only UFRA's has habitat; 2 and 184 rows, all blocked. Access changes in seven groups, and the line does not say only GLAR |
| progress:119 | round 3: 133 sentences, seven false, no bug; round 4's scope | held |
| progress:120 | the whole suite again, 1,047 tests, 4,062 expectations | no log; findings:92's 1,046 and 4,058 are the earlier run |
| progress:121 | sixteen schemas dropped | sixteen is held (four groups, two sides, two schemas each, `scripts/`); the drop was not checked, on the shared database |
| progress:122 | round 4: 66 entries, seven more, no bug; three in round 3's rewording; cut, not reworded | the first part held; the last two **F3** |
| task_plan:41 | the function can give NULL for a missing watershed code | held: round 4's probe, and the body |
| task_plan:42, :52 | the largest raw set of each of three groups; the schemas dropped | held: KOTL, SETN and TOAD in `reduction.tsv`; the drop as progress:121 |

### (2) Copies elsewhere of a fact that commit changed or cut: 20

| where | claim | verdict |
|---|---|---|
| R/…:1, man title; R/…:31, "minimal barriers" | downstream-most per flow path; the table's name | held, as labels |
| R/…, `.frs_barriers_reduce()` title and text | what a pass keeps, the ring, the ending rule | held; claims no ring on one line |
| R/…, comments in it | direction, `pos`, ties, a missing watershed code | held |
| CLAUDE.md, "Minimal barriers", bullet 1 | the rule and its three parts | held; does not say where a ring can be |
| CLAUDE.md, the same, bullet 2 | the ending rule; how a test must read "below" | held |
| CLAUDE.md:53, 100, 341; README.md:92; _pkgdown.yml:52 | name the function | held |
| NEWS.md:778 | the release that added it, its pattern and figure | held as dated; the figure is F2's |
| R/frs_break.R:56, man/frs_break_find.Rd:77 | treats every row as a barrier | held |
| vignettes/ | no mention | held |
| predicate:99-107 | the two kinds of line | held |
| predicate:112-122 | take the answer where the measures agree; what the function does, and did | held |
| predicate:122-125 | 7,197 barriers, 57 places, 19 groups | held, logs |
| research/README.md:12; walk:12 | the file's row; the access walk does not guard yet | held |
| tests, titles and comments | rings only across two lines; rising codes for its own fixture | held: 19 tests, 61 expectations, 0 failures |
| script:8-10, 97-106, 110-118 | the three steps; `bm_below()`; starting from the old statement's rows | held |
| script:21-24, and the comment on `bm_near()` | a barrier 1 to 1.5 m above a start | held: 1.04 to 1.488 m |
| findings:23-28, 48 | the two tests; the three steps, in the issue's words | held, read as the quoted issue |
| findings:79-80, 105 | everything the plain rule keeps is kept; the sets timed; the gradient of each new piece | held on my sets, `reduction.tsv`, and #435's body |
| task_plan:16 | every barrier kept today is still kept | held |
| task_plan:44 | the help says the result is a superset of the plain rule | **F4** |

### (3) The rest of the help page, read top to bottom: 16

| part | claim | verdict |
|---|---|---|
| title, description, paragraph 2 | the sentences listed in part 1 | see there |
| details, paragraph 3, a | removed only where a point that is itself kept is downstream | held |
| details, paragraph 3, b | downstream is the function's answer; on one line only at the lower measure | held |
| `conn`, a | session temp tables, so the session must be able to create them | held, read in the code |
| `conn`, b | every statement must reach the same backend | held |
| `from`, a | the four columns are required | held: missing ones are refused |
| `from`, b | enrich through `frs_col_join()` if needed | held; how is F1 |
| `to` | default table and schema | held |
| `tolerance`, a | metres, on the same reach | held, as the function's argument |
| `tolerance`, b | default 1, bcfishpass's convention | held, as rounds 3 and 4 read it |
| `overwrite` | `TRUE` drops `to` first | held |
| value | `conn`, invisibly | held |
| example, `frs_break_find()` | arguments exist; its output has the line and the measure, and no codes | held, so the join is needed |
| example, `frs_col_join()` | the codes by `blue_line_key` | **F1** |
| example, the call and the counts | source and destination, rows before and after | held |
| example, the message | share removed | held |

## Checked and held

- The test file on the throwaway database: 19 tests, 61 expectations, 0 failures, 0 errors, 2 skips (the two that need the real network).
- 250 random sets against the help's rules: nothing lost, no dependence on row order, nothing the plain rule keeps is missing.
- Not checked: the figures marked "no log", and anything on the shared database.
- Searched what the commit added for home paths, private addresses, tailnet names, e-mail addresses, tunnels, local env files and credential values: nothing found.
- The probe tables in schema `working` were dropped.
