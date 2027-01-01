## Checklist read

- code-check-infra.md: in full
- code-check-python.md: in full
- code-check.md: the prose of all fourteen H3 under "Mechanisms" (tables skipped); the standalone, Security and Spreadsheet headings not read beyond their index lines
- code-check-r.md: 1 section, "Postgres row order is never fixed unless the query fixes it, so a pick, a float sum and a presence check can each depend on it"; the rest not read beyond their index lines
- code-check-spatial.md: no section; its index lines name no shape this commit uses

index, diff and changed files read from file

## Clean

No issues found. HEAD was f5cc020c, "Code-check round 4 fixes".

**The five tests against right and wrong builds.** Each was run on session temp tables, with the rows in both orders. "Fails" counts the two orders. The third test was run with the side channel at 0, 100, 300 and 900 m, and the fifth with the second line at 0, 100 and 500 m, since the issue gives no measure for them; the measure changed no count.

| build | 1 | 2 | 3 | 4 | 5 |
|---|---:|---:|---:|---:|---:|
| today's `DELETE` (keeps nothing in any) | 2 | 2 | 2 | 2 | 2 |
| the three steps, a ring's first, last or lowest row kept | 0 | 0 | 0 | 0 | 0 |
| no "the measure decides" | 1 | 1 | 0 | 1 | 0 |
| no "only a kept one" | 0 | 2 | 2 | 0 | 2 |
| the same, but one row kept where none is left | 0 | 2 | 2 | 0 | 0 |
| a ring dropped | 0 | 0 | 2 | 0 | 2 |

- Each wrong build fails at least one test as written, and the right one passes all. The first wrong build is caught only because both orders are run: it passes all five when a ring's first row in the listed order is kept.
- The named barriers come out the same in both orders: 100 m in the first and fourth tests, 100 m and the other line in the second. In the third and fifth the barrier kept depends on the order, and the issue names none there.
- Two other builds that leave out "the measure decides" pass all five: the lowest measure kept in a ring, and today's `DELETE` with the lowest lost barrier put back. They are not a finding. With one watershed code per line, which is how the atlas codes its lines, neither broke the requirement on 3,000 random sets; they only keep more rows (18 against 4 on TATR). Round 4's failures of these two need a line with two watershed codes.

**What was run where.** The database was used for the tests above, the four stored sets and the two single lines. It was then needed for other work, so the rest comes from code and saved output. The function's rule was written in plain R from `fwa_upstream_body.sql`; it gives the same kept rows as the database in all 480 saved test runs. Not rerun: the count of neighbouring pairs (p2.out), and the changed section of `probe_434.R` as a script. My own code gave that section's results for the four stored sets.

## Enumeration

59 items (7 sentences or code lines HEAD changed outside the issue's text, 40 sentences of #435, 12 copies): 57 held, 0 false, 2 no claim. The five sentences HEAD changed inside #435's text are counted once, as b-18, b-19, b-29, b-30 and b-38.

| ids | verdict | how checked |
|---|---|---|
| a-1, findings.md:33, one line read by the measures alone | held | code: the probe's `none()` takes the function's pairs only where `!p$same` |
| a-2, findings.md:33, the counts are the same under both readings | held | database: 51/11/0, 35/3/0, 807/764/0 and 9/0/0 under each reading, in both row orders; 4, 3, 22 and 5 kept |
| a-3, findings.md:33, the other reading would pass a wrong fix | held | database: with no "the measure decides", the looser reading gives 0 lost on all four sets, and the new one up to 2 (TATR), 1 (MMUS), 4 (ATNA) and 3 (ELKR) |
| a-4, task_plan.md:74, rounds 1 to 4 | held | the review files |
| a-5, a-6, probe_434.R, the two halves of the new comment | held | code: the two earlier sections join with `or fwa_upstream(...)` on any line; counts as a-2 |
| a-7, probe_434.R, the changed line of `none()` | held | code: an empty `keep` gives every row as lost; database, by separate code: the same counts |
| b-1, b-2 | held | the three steps lose none on any set; today's `DELETE` keeps nothing in tests 1 to 5 |
| b-3 to b-8 | held | code: R/frs_barriers_minimal.R and the function body. "Falls" here needs the upper row's two codes to differ, as b-4 says |
| b-9 | held | database: the second test, and the 11, 3 and 764 left by the first step alone |
| b-10, b-11 | held | saved output, p2.out: 3,681 on 1,695 lines; 3,329 on 1,528 lines in 184 groups |
| b-12 to b-17, the table and what its columns count | held under the new definition | database, as a-2; ELKR's first step leaves 0, as the table says |
| b-18, the definition | held; can be applied as written | it accepts the three steps on every set, and rejects the 500 m barrier as "below" the 100 m one |
| b-19, asking the function on one line too | held, for codes that b-4 covers | database: tests 1 to 3. Code: where the local code falls to the watershed code itself the function answers FALSE, so "wherever" is slightly wide; it changes nothing to build |
| b-20 | held | saved output, p3.out: 0, 0, 4 and 3 rows |
| b-21, TATR's and MMUS's single lines | held under the new definition | database: 16 of 16 and 13 of 13 with none at or below in the stored reduced tables, one line read by the measures alone |
| b-22 | held | nothing in the branch traces access |
| b-23 | no claim | an instruction |
| b-24 | held | follows from b-11 |
| b-25, b-26 | held | database: 0 lost on the five tests and the four sets. R rule: 0 lost on 6,000 random sets, 697 of them where dropping a ring changes the result |
| b-27 | held | the table: 11, 3 and 764; it leaves none on ELKR |
| b-28 | held | database: only tests 3 and 5 fail when a ring is dropped, and the four sets keep the same number of rows. Saved output: 293 places on 197 lines |
| b-29 | held | database: nothing kept in either order |
| b-30 to b-35, both orders and the five tests | held | the table above |
| b-36 | held | whatever today's `DELETE` keeps, the three steps keep too (R rule, 6,000 sets), so a changed barrier is one that came back |
| b-37 | held | fwapg#3's body: open, names the "same watershed code, larger local code" test, proposes to correct the segment's code |
| b-38, one of the 3,681 pairs | held | from its codes: `900.078372.657022.093449` at 25,871.1 m, then `900.078372.630243` at 25,917.2 m, one watershed code, neither equal to it, which is the count's own condition. Not queried again |
| b-39 | held | #432's text |
| b-40 | no claim | where it was found |

| copy | where | fact | agrees |
|---|---|---|---|
| c-1 | #435, live | the whole body | equal to task_plan.md's quote, bar the end of the file |
| c-2 | task_plan.md:78 | each barrier removed has a kept one at or below | yes |
| c-3 | task_plan.md:107 and 114 | the same words in the requirement and the last task | yes; both take the definition at line 100 |
| c-4 | findings.md, the ATNA and ELKR table | none kept at or below, 807, 764, 9 and 0 | yes. Counted under the older reading; the new one can only add to the lost rows, and the counts are equal, so the rows and their lines are the same |
| c-5 | probe_434.R, third section and p1.out | the same four counts | yes, as its comment now says |
| c-6 | probe_434.R, the round 1 section and p2.out | 16 of 16 and 13 of 13 | yes, as b-21 |
| c-7 | p3.out | the changed section's output | yes for the four sets and the made-up ones, by separate code |
| c-8 | findings.md:33 | 3,681, 1,695, 3,329, 1,528 and 184 | yes |
| c-9 | findings.md, the waits | fwapg#3 is a cause of #435 on one segment, a local code that falls | yes |
| c-10 | task_plan.md:89 | a check for odd codes does not find them | yes; the reason round 4 found false is gone from every file but the review files |
| c-11 | task_plan.md, #432's added section | barriers at different positions that delete each other are the new issue | yes; task_plan.md only, the live #432 was not read |
| c-12 | backlog.md:346 and backlog_edits.py:40 | batch 30's text on #432 | yes; neither copies the definition or the counts |
