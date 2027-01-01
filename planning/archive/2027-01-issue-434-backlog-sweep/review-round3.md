## Checklist read

- code-check-infra.md: in full
- code-check-python.md: in full
- code-check.md: the prose of all fourteen H3 under "Mechanisms" (tables skipped); the standalone, Security and Spreadsheet headings not read beyond their index lines
- code-check-r.md: 1 section, "Postgres row order is never fixed unless the query fixes it, so a pick, a float sum and a presence check can each depend on it" (most of it); the rest not read beyond their index lines
- code-check-spatial.md: 4 sections, "FWA `upstream_route_measure` misses the next segment's start", "FWA main flow is not edge type 1000 alone", "FWA lookup area follows watershed codes, so side channels get the river's", "A relation between FWA watershed codes is not a place"; the rest not read beyond their index lines

index, diff and changed files read from file

## Findings

- **[severity: fragile]** planning/active/task_plan.md:107-108 (published as the second and third tasks of #435; ids 435-31 to 435-39) — the two rules together still cannot place barriers that delete each other in a ring across two lines, and none of the tests or the last done-when would show it. This text was rewritten in rounds 1 and 2.
  - **Smallest case.** At 1 m: `100` / `100.3` at 100 m and `100` / `100.2` at 500 m on one line (the issue's own first pair), and `100` / `100.25` on a second line, a side channel with the river's watershed code. The first is below the second by the measure. The second is below the side channel, and the side channel below the first, by "same watershed code, larger local code", which the first rule leaves in force between lines. Each has another below it, so no first barrier can be kept:

    | rows | kept today | first rule alone | both rules |
    |---|---|---|---|
    | the issue's first pair | none | the first | the first |
    | the pair and the side channel | none | none | none can be placed (3 of 3) |
    | `100.5` / `100.2` on each of two lines | none | none | none can be placed (2 of 2) |

    The last row is 435-35's own case, "two barriers that each count as below the other", on two lines, where the first rule has nothing to say.
  - **Reach on the network.** 296 neighbouring pairs whose local code falls, on 199 lines in 96 watershed groups, have another line of the same watershed code with a local code between the two. `FWA_Upstream()` returned TRUE for all three steps of the ring on all 296. One is line `359567604` in LFRT, 6,320 m and 7,531 m, with line `359011549`. The two-line case can arise on 2 watershed codes (4 lines).
  - **Reach in stored runs: none found.** All 466 stored raw tables that have a reduced one were run with both rules, over the watershed codes that can hold a ring. Every row was placed. So #435's table is right, and its comparison on TATR or MMUS and ATNA passes whatever a build does with a ring.
  - **What a builder would do wrong.** "Keep what has nothing unplaced below it, drop what a kept one is above, repeat" either never ends on a ring or stops and drops what is left. The second is today's defect again. It passes all three tests and the done-when. The probe does print the count ("left"), and the issue does not mention it.
  - **Suggested:** add to the second task that where every barrier left has another one left below it, one of them is kept and the pass goes on. With that step the three-row case keeps the first and the side channel, and the two-line case keeps one; every row then has a kept one at or below it. Add the three-row case and the two-line case to the tests, expecting no row without a kept one at or below it, and have the last task state that no row was left unplaced.
  - **How checked:** the function's `DELETE` and both rules on session temp tables, at 1 m; the network pairs listed by group, each ring then put to the function (the side channel's row at 0 m, which the test between lines does not read).
  - **Rule:** code-check.md "A fixture that cannot reach the failure mode" ; code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** planning/active/findings.md:44 (id findings-61) — "fwapg has open issues that name `fwa_upstream`, neither on tolerance or the confluence step" was asked for the two older issues only. One of the two it found, NewGraphEnvironment/fwapg#3, is the defect of #435, and neither the findings nor #435 says so.
  - **What it holds.** On line `360886339`, segment `189054727` at 25,871 m has local code `900.078372.657022.093449`, and the next one up, at 25,917 m, has `900.078372.630243`. The issue says `FWA_Upstream()` counts the lower one as upstream through its side-channel test, which is #435's first bullet. I read the three segments on the local fwapg and the codes are as it says. It proposes to correct the code in fwapg, where its loads get it.
  - **Why it matters.** Whoever builds #435 would not learn that the same fault is open in the function's own repo with another remedy, or that a change there moves #435's counts. A session reading the findings would take the search as having found nothing near it.
  - **Suggested:** name NewGraphEnvironment/fwapg#3 in the findings bullet and in #435 as the same test on one segment, and say that correcting single codes does not replace #435's rules, since 1,528 of the lines hold only ordinary codes.
  - **Rule:** code-check.md "A proxy is not the property"

## Enumeration

109 ids: 100 held, 3 false or too narrow (435-31, 435-36, findings-61), 6 no claim.

| ids | verdict | how checked |
|---|---|---|
| 435-4, 435-15, 435-27, findings-8, findings-9, findings-47 | no claim | headings, table headers and a lead-in |
| 435-1, 435-3, 435-5 to 435-10 | held | the function body and `R/frs_barriers_minimal.R`; made-up rows. A local code that is an ancestor of the watershed code would be an exception to 435-9; the network has none |
| 435-2 | held for every row run; on a ring only with the step finding 1 adds | both rules on the four river systems, and on 8 whole stored tables (855 to 8,087 rows): none without a kept one, the same number of rows as the stored reduced table |
| 435-11, 435-12 | held | the probe; the falling pairs counted again by watershed group |
| 435-13, 435-14, 435-16 to 435-20 | held | rerun with separate code. The counts do not change when the barriers on the rivers each drains to are added, nor when a kept barrier higher on the same line may not answer for a lower one |
| 435-21, 435-22 | held | the probe: 0, 0, 4 and 3 odd codes |
| 435-23, 435-24 | held | the probe reads the whole stored reduced table; rerun, 16 and 13 |
| 435-25, 435-26 | held | link's preparation and break steps at `origin/main` |
| 435-28 to 435-30 | held | a comparison of each raw table with its reduced one finds the losses; see findings-51 |
| 435-31 | false as a full answer: both are needed, and they are not enough | finding 1 |
| 435-32, 435-33 | held as rules | rows less than 1 m apart, or at one position, are both kept; a chain of three falling codes keeps the lowest |
| 435-34, 435-35 | held | the rows the first rule leaves with none (11, 3, 764) are all on tributaries; 435-35 also holds across two lines, which the first rule does not settle (finding 1) |
| 435-36 | too narrow: a build that drops a ring passes | finding 1 |
| 435-37 to 435-39 | held | each keeps nothing today, and both rules keep what is stated |
| 435-40, 435-41 | held; blind to finding 1, since no stored table holds a ring | the 466 tables |
| 435-42, 435-43 | held | #432's body and the probe |
| findings-1, findings-2 | held | `DESCRIPTION` at 4102bbc9; `version()` and `postgis_lib_version()` |
| findings-3 | held | the script and its output |
| findings-4 to findings-6 | held | both issues have 0 comments; the last commit to either file is 2026-12-23, before both were filed |
| findings-7, findings-10 to findings-20, findings-22 | held | the probe's output, row by row |
| findings-21 | held | no such form in the probe |
| findings-23, findings-24 | held | link at 9557e8be: one call; the code search's other hits are text, logs and old plans |
| findings-25 to findings-27 | held | the probe against the seven rows of `confluence.tsv` |
| findings-28 to findings-32 | held | as 435-5 to 435-12 |
| findings-33, findings-34 | held | the parked plan's text at 89778072; the probe (172 and 397); every odd row of both whole tables sorts above its watershed code |
| findings-35 to findings-41 | held | the probe; made-up pairs rerun |
| findings-42 to findings-46, findings-48 to findings-50 | held | rerun with separate code |
| findings-51, findings-52 | held as an attributed count; no review file records it | of all 466 pairs, 30 tables in 11 schemas (ALBN, ATNA, ELKR, KOTL, MESC, MMUS, NAKR and TATR) lose a barrier on a line whose own codes fall |
| findings-53 | held | nothing in the probe reads access |
| findings-54 to findings-56 | held | link's dictionary, its tests of the step, and the live test |
| findings-57, findings-58 | held | the probe |
| findings-59, findings-60 | held | link#687 is open; line 45 read on fwapg's `newgraph`; link searched with five phrasings |
| findings-61 | too narrow | finding 2 |
| findings-62, findings-63 | held | 1,754, 3,684 and 32,472 counted again; the three unique indexes, `digits = 15` and the callers read |
| findings-64 to findings-66 | held | the six pairs, both ticks on a copy, and the second run, which refuses and writes nothing |
