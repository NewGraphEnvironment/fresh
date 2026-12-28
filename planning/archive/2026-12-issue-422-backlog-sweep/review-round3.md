# Review round 3: #423's tables, batch 28's helper by order of loads, batch 27's "Done when", and the plan notes (#422)

## Checklist read

- `code-check-infra.md`: in full.
- `code-check-python.md`: in full.
- `code-check.md`: the prose of all 14 headings under Mechanisms (tables skipped, lines cut at 700 characters), and Documentation Staleness. 24 of 39 headings not read.
- `code-check-r.md`: A `data-raw/` script must load the source tree; `on.exit()` at a script's top level; A database driver's value; A value compared as `::text`; An `information_schema` lookup; `data.frame()` recycles a scalar (the opening of each). 133 of 139 not read.
- `code-check-shell.md`: `gh` CLI (the opening). 77 of 78 not read.
- `code-check-spatial.md`: A relation between FWA watershed codes is not a place. 102 of 103 not read.
- Limits: the index was read as its headings; of `planning/backlog.md`, the diff's hunks and the Moves rows, not batches 1 to 23.
- index, diff and changed files read from file

## Clean

No issues found.

## The mechanism behind round 1's findings

A batch was written from reading a script and its old record, without running it on today's functions, and an acceptance clause was not checked against the state it would run in. It can reach five places in this diff: the helper's reading of the load, the counts batch 28 expects, both batches' "Done when", and #423's statements about an installed function. The first two rounds ran the counts. The rest are below.

## 1. Issue #423

Run as read-only SELECTs on a local fwapg that was already up.

| claim | verdict | evidence |
|---|---|---|
| the rows of the 4-argument table hold | held | TRUE, TRUE, FALSE, as the file has them |
| the rows of the 8-argument table hold | held | FALSE, TRUE, FALSE, as the file has them |
| the same codes on two blue lines return FALSE | held | `100` / `100` on both, blue lines 1 and 2: FALSE |
| a tributary counts as upstream of a position below its own mouth | held | `100` / `100` at 1000 m against `100.300000` / `100.300000` on another line: TRUE |
| eight arguments reach a 10-argument function that only calls the 11-argument one | held | both bodies; the last two of the 10 have defaults |
| the quoted comment is in the function | held | in the 11-argument body, twice |
| 488 words, flagged for age alone | held | the research check, run again, prints 488 words, no sections, age only. It leaves out table rows and fenced code, which is why a plain count is higher |
| 61 days since 2026-10-28 | held | the check's limit is 60 |
| `research/fwa_downstream_walk.md` is flagged from 2026-10-21 | held | same run |

## 2. Batch 28's helper, by order of loads

Read from `R/wet_db_load.R` on wet's default branch (v0.17.1). The row column comes from replaying its delete-then-insert rule in memory; no load was run.

| order of loads | monthly `historical` row in `wet_load` | table comment names | `area_source` | does the batch's rule name the right load? |
|---|---|---|---|---|
| monthly by a wet from before the load table | no table | `historical` and its build | absent | yes, by the comment. This is the local table today |
| monthly `historical` alone, current wet | yes | the same build | present | yes |
| daily alone | table there, no row | no monthly table | no monthly table | neither script can run: both read the monthly table, and stop at an error |
| daily beside an older monthly | table there, no row | the older monthly build, since a daily load comments on its own table | absent | yes, by the comment |
| daily after a current monthly | yes | the monthly build | present | yes |
| another scenario last, `historical` recorded | yes | the other scenario | either | yes, by the row; the comment is not needed |
| another scenario last, `historical` from before the load table | no row | the other scenario | absent | the `historical` build is not recorded anywhere. The batch has the stamp say that the comment names another scenario, which is right |
| a subset (`months`, `pick_only`, `groups`) | yes, with its filter in `subset` | the build, then the filter | as the build | yes. link's own loader keeps the annual pick, which is all the two scripts read. A `groups` load without the group asked for would show as 0 segments with flow in the stamp |

- `area_source` separates the two sides. wet's 0.16.0 is the first release whose segment flow carries it, the loader refuses parts whose columns differ from the table's, and so no table can hold rows from both sides.
- The load table is one per schema, so a load of the catchment traits writes to another one.
- One state the batch does not name: the monthly table dropped, then only another scenario loaded. The old `historical` row stays in `wet_load`, with no `historical` rows behind it. The stamp would show 0 segments with flow, so it cannot pass for a real run. Not raised.
- Both scripts name their stamp `<wsg>_stamp.txt`. "Each into a folder of its own" in the "Done when" already rules out sending both to one folder.

## 3. Batch 27's "Done when", clause by clause

| clause | verdict | evidence |
|---|---|---|
| the internal is gone and the export holds its code | can be met | `R/frs_habitat_predicates.R:417` and `:477`; the one caller in `R/` passes only `"cw"` and `"mad"`, never empty (`R/frs_habitat_classify.R:288-298`), so the export's check cannot stop a classification |
| a code search finds no taker on a default branch | can be met | the search hits today are fresh's own files, planning notes and saved logs. No other repo's code calls it |
| `CLAUDE.md`'s link paragraph says so | can be met | the paragraph is at `CLAUDE.md:28` and is wrong today in the two ways the batch says |
| NEWS names v0.23.4 | right | knowledge's `NEWS.md` and `R/compare_rules.R:711`; its floor is fresh 0.62.0 |
| a test still calls the export with `NULL`, an unknown species and none | right, and needed | `tests/testthat/test-link_exports.R:67-76` is the only place the export is called so. The later tests cover a species with no rules and a refused model |
| `R CMD check` and link's suite pass | can be met | nothing in link's `R/`, tests, scripts or vignettes names the internal |

The Touches line covers every tracked R and test file that names it.

## 4. The plan notes

- `task_plan.md`: 1 + 1 + 3 + 2 + 7 + 1 is 15 placed. Move 8 is ticked, fwapg's two issues are open, line 45 of the load script on `newgraph` still tests with `ST_Intersects`, and the network package #41 waits for has no repo. The quoted text for #420 lacks the bullet round 1 added; the issue and batch 28 both have it, and batch 28 is named as the source, so no builder is misled.
- `findings.md`: the line numbers and the statements about the two scripts, the load and the knowledge package hold. "One old log" is narrower than what a code search returns now, which includes other saved logs; none is a taker.
- `progress.md`, `review-plan.md` and the two round files: nothing a later session would build from is false. The resume block is the parked one, and names this branch only.
- `backlog_edits.py`, run on a copy of main's file, gives the branch's file byte for byte.
- `planning/backlog.md` and the notes refer only to public repos.

Searched the notes and the file for home and temporary paths, addresses, host names, ports, tunnels and credentials: none found.
