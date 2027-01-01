## Checklist read

- code-check-infra.md: in full
- code-check-python.md: in full
- code-check.md: the prose of all fourteen H3 under "Mechanisms" (tables skipped); the standalone, Security and Spreadsheet headings not read beyond their index lines
- code-check-r.md: 3 sections, "A `data-raw/` script must load the source tree, not the installed package" (most of it), "Postgres row order is never fixed unless the query fixes it, so a pick, a float sum and a presence check can each depend on it", "Verify a float-formatting fix in its consumer, not through `as.numeric()`"; the rest not read beyond their index lines
- code-check-shell.md: no section read; the diff adds no shell script
- code-check-spatial.md: 2 sections, "A relation between FWA watershed codes is not a place", "FWA lookup area follows watershed codes, so side channels get the river's"; the rest not read beyond their index lines

index, diff and changed files read from file

## Findings

- **[severity: bug]** planning/active/task_plan.md:109-111 (published as the second, third and fourth tasks of #435), with planning/active/findings.md:33 ("each keeps its lowest") and planning/active/review-plan.md:12 ("is not enough in ATNA") — the proposed fix, letting the measure decide between two barriers on one line, is said to fall short in ATNA only. It also loses barriers on the tributaries in TATR and MMUS, where every code is ordinary, and the tests proposed would not show it. This text was rewritten in round 1.
  - **Measured.** Run on session temp tables as the ATNA and ELKR rows of the issue were: every barrier whose watershed code is the line's, is under it, or is a river it drains to, at 1 m. "None below" is the issue's own last column.

    | rows | barriers | none below, as is | none below, measure decides |
    |---|---:|---:|---:|
    | TATR steelhead, `990.295215.297059.168420` | 70 | 51 | 11 |
    | MMUS grayling, `200.692231.350733.577347.402991.245140.841879` | 97 | 35 | 3 |

    The 11 are on lines `360555900` (4) and `360747940` (7), the 3 on `359128709`. link's stored reduced tables lose the same 14 today.
  - **Why.** The barrier that deletes them is itself deleted. In TATR the main line's barrier at 1,196.3 m has local code `...222030`, so it counts tributary `...240073` as upstream, though by the codes that tributary joins at 934.7 m, below it. The main line's lowest barrier, at 1,056.5 m, has local code `...240073` and does not count the tributary as upstream, which is right. With the measure deciding, the barrier at 1,056.5 m deletes the one at 1,196.3 m, and the one at 1,196.3 m still deletes all 11. In MMUS the barrier at 1,234.7 m does the same to the 3.
  - **Why the probe missed it.** `probe_434.R:85` runs TATR and MMUS on the one line's rows alone, where ATNA and ELKR are run with what is under them. So the table's 16 and 13 also leave out 35 and 22 barriers on tributaries that lose theirs now.
  - **What a builder would do wrong.** The third task offers two ways on, and the first, "correct the codes where the barriers get them", reads as the ATNA case (codes not under the watershed code). On these lines the codes are under it. A build that takes the measure rule and that correction passes both made-up pairs, keeps the lowest barrier on each named line, and still leaves tributaries with no barrier. "TATR or MMUS" in the fourth task is also a comparison of outputs with no pass condition.
  - **Smallest case:** `100` / `100.3` at 100 m and `100` / `100.2` at 500 m on one line, with `100.3` / `100.3` at 0 m on another. Today nothing is kept. With the measure deciding, only the first is kept; the third is deleted by the second, which is deleted by the first.
  - **Suggested:** say in the second task that the rule is not enough in TATR or MMUS either, with the two rows above. In the third, name the chain (a barrier deleted by one that is itself deleted) as the cause there, and say that only "keep a barrier unless the one below it is itself kept" answers it on ordinary codes. Add the three-row case to the tests, with the third row expected to stay. Extend the probe's two runs to what is under each line, and correct findings.md the same way.
  - **Rule:** code-check.md "A fixture that cannot reach the failure mode" ; code-check.md "A guard's scope, escape hatches, and remedies"

## Checked and true

| claim | how checked |
|---|---|
| #435: the two tests in `FWA_Upstream()` that read codes alone, and when each answers both ways | the function body; 172 of 172 network rows whose local code sorts below the watershed code answer both ways, 0 of the other 397 |
| #435: 3,681 pairs on 1,695 lines; 3,329 on 1,528 lines in 184 groups; 569 segments on 210 lines | the probe; the first also counted with the segments that have no local code left in, same answer |
| #435: every figure of its table for the rows it names | the probe. No ELKR or ATNA count changes when a kept barrier higher on the same line is not allowed to answer for a lower one |
| #435: ATNA's four lowest and 39 above, 328 m kept, 764 all on tributaries; ELKR none left | the probe and a query of the kept rows. No barrier of the ELKR 40 is on a river the line drains to, so that phrase names rows looked for and not found |
| #435 and #436 as filed are task_plan.md's texts; the additions to #432, #428, #265 and #167 too | compared by script, `#<new>` read as #435 |
| Batch 30: the results at 0, 0.001 and 1 m, each done-when case, the different-local-codes case, 1e-12 at 1,000,000 m | the probe, `R/frs_barriers_minimal.R`, and two direct calls: the probe itself does not run 0.001, three identical rows, or 1,000,000 m |
| Batch 30 on link: one call, no tolerance; stand-ins in the tests of the step; one live test that sends the real `DELETE` and checks nothing in the reduced table | link's `origin/main` at 9557e8be |
| Batch 31: one function writes the check at four call sites; three expected values change; 7 of 64 frozen statements hold the step and no other fixture does | `R/frs_cluster.R`, the probe, the checks script, every `.rds` fixture read |
| Batch 31: what the guard removes is only spawning on another river | the 4-argument body with an empty watershed code: nothing under the cluster's own code passes |
| Batch 31's Touches against the issue's search | search run; no file that describes the step is missing |
| The `**Verified:**` paragraph, the Moves and Order rows, the singles, 16 of 16 placed | open issues listed; #428 and #432 have no comments; NewGraphEnvironment/link#687 is open |
| `backlog_edits.py` on main's copy gives the branch's file byte for byte | run |
| Private text | searched for home paths and private network names; none found |
