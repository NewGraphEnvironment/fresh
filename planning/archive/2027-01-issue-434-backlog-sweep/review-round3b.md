## Checklist read

- code-check-infra.md: in full
- code-check-python.md: in full
- code-check.md: the prose of all fourteen H3 under "Mechanisms" (tables skipped), and "Documentation Staleness"; the other standalone, Security and Spreadsheet headings not read beyond their index lines
- code-check-r.md: part of 1 section, "Postgres row order is never fixed unless the query fixes it, so a pick, a float sum and a presence check can each depend on it"; the rest not read beyond their index lines
- code-check-shell.md: no section read; the diff adds no shell script
- code-check-spatial.md: 1 section, "A relation between FWA watershed codes is not a place"; the rest not read beyond their index lines

index read as the index printed in the repo's `CLAUDE.md`; diff and changed files read in the working tree at a70cfd52, which is clean

## Findings

- **[severity: fragile]** planning/active/task_plan.md:16 (report-13) — "`frs_barriers_minimal()` can also lose barriers at its default tolerance, on lines with out-of-step codes" is stale: most of the barriers lost are on other lines. #435 was corrected in rounds 1 and 2 to say that tributaries lose theirs too, and this copy was not.
  - **Measured.** The function's own `DELETE` at 1 m, on session temp tables, over the rows of #435's table. "Out of step" is taken widely: any line of the network where the local code falls between neighbouring segments on one watershed code, or is not under the watershed code.

    | rows | barriers with none kept at or below | on an out-of-step line | on any other line |
    |---|---:|---:|---:|
    | TATR steelhead | 51 | 16 | 35 |
    | MMUS grayling | 35 | 13 | 22 |
    | ATNA chinook | 807 | 43 | 764 |
    | ELKR westslope cutthroat | 9 | 9 | 0 |

  - **Why it matters:** the sentence is the reason given for #435's priority and scope, and it is archived with the plan. A session that reads it will look for losses on the lines with odd codes, which is the search #435's first task warns against.
  - **Suggested:** "on lines whose local codes do not rise going upstream, and on the tributaries above them". The rest of the bullet holds.
  - **Rule:** code-check.md "Documentation Staleness" ; code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** planning/backlog.md:346 (backlog-37, with backlog-28), planning/active/task_plan.md:149 (432-10, live in #432), planning/active/backlog_edits.py:40 — batch 30's fourth case, "two rows at one position with different local codes both stay", does not say which codes, and with the plainest pair a wrong build passes all four cases.
  - **The wrong build:** at 0, send the statement with a tiny tolerance (0.001) in place of the position test. Run on temp tables:

    | case | today at 0 | settled form | 0.001 sent for 0 |
    |---|---|---|---|
    | pair, one above | none | pair | pair |
    | pair, one below | the lowest | the lowest | the lowest |
    | pair, tributary at the same measure | none | pair | pair |
    | codes `100` / `100` and `100` / `100.3` | none | both | **both** |
    | codes `100` / `100.2` and `100` / `100.3` | none | both | one |

    Only the last row tells the two apart. The pinned text does not help, since it is pinned at 1, 5 and 0.001 and not at 0. That build loses a row at a position with two local codes, which is what the settled form is for.
  - **The same gap makes backlog-28 and 432-10 wider than what was run.** "Two rows at one position with different local codes are reduced to one today" at 1 m holds for `100.2` and `100.3`. It does not where one of the two local codes is the watershed code: `FWA_Upstream()` answers FALSE both ways for `100` / `100` and `100` / `100.3`, at 1 m and at 0.001 m, so both stay today. The decision that rests on it (the test goes in at 0 only) still stands on the first pair.
  - **Suggested:** in the done-when and in both copies of the sentence, write "two different local codes, neither of them the watershed code (`100.2` and `100.3` on `100`)". The probe and `findings.md` already use that pair.
  - **Rule:** code-check.md "A fixture that cannot reach the failure mode"

- **[severity: fragile]** planning/active/task_plan.md:159 (428-6, live in #428) — "spawning on the cluster's own tributaries still counts, from a one-label code and from a longer one" is not what was run for the longer code, and differs from batch 31. What was run is a cluster on `100.3` with spawning on `100.5`, which batch 31 calls "a tributary of the river it joins". The plan review raised exactly this (`review-plan.md`, "`100.5` is not a tributary of `100.3`"), and it was corrected in batch 31 and `findings.md` but not in the issue.
  - **Why it matters:** #428's body is named as the plan's source, and a test written from this sentence cannot fail. Run on four forms of the statement:

    | cluster at its mouth, spawning | today | guard `> 1` | guard `> 2` | step removed |
    |---|---|---|---|---|
    | `100.3`, its own tributary `100.3.5` | TRUE | TRUE | TRUE | TRUE |
    | `100.3`, `100.5` on the river it joins | TRUE | TRUE | FALSE | FALSE |

    The first row is found by the ordinary check and never reaches the step. The second is the behaviour the guard has to leave alone. The seven rows of the `confluence` section read the same under all three changed forms, and the cluster tests in `test-frs_connectivity_wsg.R` and `test-frs_cluster.R` keep their minima at 1,000 m or above, so they do not show it either. The LFRA runs should: 413 to 579 rearing segments a species there, each within 10 m of a mouth on a longer code, have spawning above by the parent step alone.
  - **Suggested:** in #428, "and spawning above still counts on the cluster's own tributaries, from a one-label code, and on other tributaries of the river it joins, from a longer one". Adding that second case to batch 31's done-when, or to the `confluence` section, would pin it.
  - **Rule:** code-check.md "Documentation Staleness" ; code-check.md "A fixture that cannot reach the failure mode"

None of the three hits the sentences reworded earlier (batch 30's "Not covered" and the ones on link's suite). Those were read again and hold.

## Enumeration

226 sentences: 185 held, 5 false or wider than what was run (three findings), 36 no claim. `a..b` is every id from a to b.

| ids | verdict | how checked |
|---|---|---|
| backlog-1..6 | held | #428 and #432 have no comments; 16 issues open without #435 and #436; probe output; link read at 9557e8be; search of link and fwapg for both function names, cluster, confluence and tolerance finds no work on either; the two fwapg issues and NewGraphEnvironment/link#687 open |
| backlog-7..10 | held | rows agree with their sections; `lanes` reads the file; batches 30 and 31 share no path |
| backlog-11,12,15,31,35,44,46,47,50,70,72,73 | no claim | headings, labels and lead-ins |
| backlog-13,14,45,48,71 | held | carry lines and members agree with the Moves rows; batch 30's three files exist and are all its prose needs, NEWS left to the merge |
| backlog-16..20 | held | probe output; function body read. Any two rows at one position answer TRUE both ways at 0 |
| backlog-21..27 | held | roxygen quoted right; the four forms run again; position test at 0 only |
| backlog-28 | false | holds for `100.2` / `100.3`, not where one local code is the watershed code: second finding |
| backlog-29,30 | held | link's one call has `from` and `to` alone; 1e-12 at 1,000,000 m deletes both rows, and R writes it as 0.000000000001 |
| backlog-32,33 | held | reworded earlier; both kinds of code delete each other in the function body and the probe, and "can" is right |
| backlog-34,63 | held | instruction; agrees with the other batches |
| backlog-36,38..40 | held | case one leaves nothing today, case two keeps the lowest in both; `format()` gives 1, 5 and 0.001 |
| backlog-37 | false | the fourth case passes a wrong build with the plainest codes: second finding |
| backlog-41..43 | held | reworded earlier; link's tests of the step mock the function, `test-lnk_pipeline_load.R` runs it live and asserts only that the break stops |
| backlog-49 | held | the issue's search run over the tree: every file that describes the step is listed, with the script, its log and the baseline's four files |
| backlog-51..53 | held | statement and 4-argument body read; the issue holds the table, reach and tasks |
| backlog-54..57 | held | six cases run again; one function, four call sites, one clause to change; known spawning goes through two of them |
| backlog-58,59 | held | 64 statements, 7 with the step; the seven `confluence` rows run guarded: three change, as named; a section runs alone and the script stops on a difference |
| backlog-60 | held | the issue's fifth task says the same |
| backlog-61 | held | link's and the knowledge package's code on their default branches both call the export; both bundles exist |
| backlog-62 | held | link's parameter dictionary, row `cluster_confluence_m` |
| backlog-64,65 | held | five of bcfishpass's queries hold the step, sockeye's does not; only spawning that fails the ordinary check is dropped |
| backlog-66 | held | one stored default build, LFRA: 19 rearing segments at a mouth for each of four species, 517 to 1,125 spawning segments that sort above, none of the 19 resting on the step |
| backlog-67..69 | held | both bundles send spawning through the waterbody path, so "whose only spawning" covers the clusters a run tests; the research file now says the question is #428 |
| backlog-74..76 | held | labels on the seven issues |
| 436-1,4,8,11 | no claim | title and headings |
| 436-2,3,5,6,7 | held | header dates; 556 words without table rows; no script in the October archive folder |
| 436-9,10 | held | counts and unique indexes queried; `R/utils.R`, the three fetchers and the compose file read |
| 436-12..19 | held | each figure found in the file; the probe script takes images and platforms; #335's third task repeats both; no script for the two-database comparison |
| 436-20..23 | held | tasks; one header date today; the index row exists |
| 432-1 | no claim | heading |
| 432-2..9 | held | as batch 30; three identical rows, and a pair with one above, leave nothing at 0 |
| 432-10 | false | as backlog-28: second finding |
| 432-11,12 | held | #435 is that defect; #167 says the same order |
| 428-1 | no claim | heading |
| 428-2..5,7..10 | held | as batch 31; the gate is the issue's first task; #265 and #167 say the same order |
| 428-6 | false | true of its words, but not what was run for the longer code: third finding |
| 265-1 | no claim | label |
| 265-2..4 | held | downstream walks found in both files; agrees with batch 31's files |
| 167-1 | no claim | label |
| 167-2..4 | held | all three files reach a database; agrees with both Touches lines |
| report-1,21,22,24,35,36,38,41,47,49,53,57,60,65,70,78 | no claim | headings, numerals and lead-ins |
| report-2..12 | held | decisions; agree with batches 30 and 31 and with the gate cells |
| report-13 | false | most losses are on other lines: first finding |
| report-14..20 | held | #432 needs a tolerance of 0, which link never passes; review-plan.md counted: 10 and 11 findings, one in part, one settled the other way; no edit to moves 13 and 22 in the diff |
| report-23,25..34 | held | agree with the Moves and Order rows |
| report-37,39,40,42,43 | held | #391 adds columns and keeps the finder's statements; PR #395 merged 2026-12-23; the track's table lists another repo's members first |
| report-44..46 | held | of the three ranked and #435, only #435 has a stored table shown to differ |
| report-48,50..52,54..56 | held | line 45 of the load script on `newgraph` read; issue states read |
| report-58,59 | held | no open pull request; the four open rows are unclaimed |
| report-61..64 | held | `lanes` run again: six FREE; Touches lines of batches 14, 28, 30 and 31 share no path |
| report-66..69 | held | as #265 and #167 |
| report-71..77 | held | both headers read; the walk file's 2026-10-21 figure is the 2,462 sampled, not taken again |
| report-79..95 | held | 2, 1, 2 and the umbrella, 2, 7 and this issue make 16, and match the open list |
| report-96,97 | held | repo is public; the scan is a step of Phase 1, ticked |

Also checked: the five issues' live text holds every quoted line of the plan (`#<new>` read as #435), and `backlog_edits.py` on `origin/main`'s file gives the branch's file byte for byte.
