## Checklist read

- code-check-infra.md: in full
- code-check-python.md: in full
- code-check.md: the prose of all fourteen H3 under "Mechanisms" (tables skipped), and "Documentation Staleness"; the other standalone, Security and Spreadsheet headings not read beyond their index lines
- code-check-r.md: part of 1 section, "Postgres row order is never fixed unless the query fixes it, so a pick, a float sum and a presence check can each depend on it"; the rest not read beyond their index lines
- code-check-spatial.md: 1 section, "A relation between FWA watershed codes is not a place"; the rest not read beyond their index lines

index, diff and changed files read from file

## Findings

- **[severity: fragile]** planning/active/task_plan.md:107-114, with line 100 (live in #435; ids c-11, c-20, c-25, c-26, c-31) — the property that now decides the tests and the last done-when is read with the issue's own "at or below", and that reading accepts a higher barrier on the same line as "below" a lower one. A build that leaves out the first step passes all five tests and the comparison on TATR, MMUS and ATNA.
  - **Where it comes from.** Line 100 says "at or below" asks `FWA_Upstream()` itself, or a kept barrier on the same line no more than 1 m above. On a falling pair `FWA_Upstream()` answers TRUE for the 500 m barrier as the one below the 100 m one: that is the defect the issue describes. So in the third test, keeping only the 500 m barrier meets the rule, and no barrier is named there to catch it. In the first test it also meets the rule, and only the named barrier fails it.
  - **The wrong build.** Steps 2 and 3 as written, with the function's answer used on one line too (no "the measure decides"), and the first row of the table kept where every barrier left has another below it:

    | rows, in the stored table's own row order | rows kept | none at or below, as line 100 reads it | none, where only a kept barrier at the same or a lower measure (within 1 m) counts on one line |
    |---|---:|---:|---:|
    | TATR steelhead | 38 of 60 | 0 | 2 |
    | MMUS grayling | 8 of 38 | 0 | 0 |
    | ATNA chinook | 335 of 808 | 0 | 4 |
    | ELKR westslope cutthroat | 6 of 40 | 0 | 3 |

    It keeps what each of the five tests asks, because they list the lower barrier first. On 1,500 random sets it never fails the rule as line 100 reads it, and fails the stricter reading on 191. Two builds that do not depend on row order do the same on fewer sets, 12 of 1,500 each: the same steps with the lowest measure kept in a ring, and today's `DELETE` followed by putting back the lowest barrier that has none at or below it.
  - **Why it matters:** the barrier lost is the lower one on its line, so the line is not cut between it and the kept one above. That is the loss #435 is filed for, and a test helper written from line 100 reports it as kept.
  - **The three steps themselves hold.** On the same 1,500 sets neither reading ever fails, and the pass always ends. The table's numbers do not change under the stricter reading either (51, 11, 0; 35, 3, 0; 807, 764, 0; 9, 0, 0).
  - **Suggested:** in line 100 and in the second task, say that on one line only a kept barrier at the same or a lower measure (within the tolerance) counts, and that `FWA_Upstream()` is asked only between lines. Under that reading the third test rejects keeping only the 500 m barrier. Giving one test its rows in the other order, the higher barrier first, catches the build in the table.
  - **Where:** line 100 is older text; the rule as the requirement, "held to the rule above" and "no one barrier is named" are round 3's fixes.
  - **How checked:** every pair of every set put to the function in one query on session temp tables, then each build run on the answers.
  - **Rule:** code-check.md "Verification that reads its own output" ; code-check.md "A fixture that cannot reach the failure mode"

- **[severity: fragile]** planning/active/task_plan.md:116 (live in #435; ids c-33, c-34) — "Correcting single codes does not replace this: 1,528 of the lines hold only ordinary ones" gives a reason that NewGraphEnvironment/fwapg#3 itself disproves: the code it proposes to correct is an ordinary one, and its line is one of the 1,528.
  - **Measured.** The issue calls a code ordinary where the local code is the watershed code or under it. On line `360886339` the watershed code is `900.078372` and segment `189054727` has local code `900.078372.657022.093449`, which is under it. None of the line's 227 segments has a local code outside the watershed code. Its local code falls to `900.078372.630243` on the next segment up, so the line is in the 3,329 pairs on 1,528 lines.
  - **Why it matters:** the sentence says lines with ordinary codes are out of reach of code corrections. A session weighing a correction table in fwapg against the change in fresh would count it as helping only the other 167 lines, and would take fwapg#3 for an odd code, which is the search the issue's first task warns against.
  - The conclusion can stand on another reason: the count. There are 3,681 such pairs on 1,695 lines, each needing its own correction, and fwapg#3 is one.
  - **Suggested:** "Correcting single codes does not replace this: it is one of 3,681 such pairs, and its own code is an ordinary one."
  - **Where:** round 3's fixes wrote it, from a reviewer's suggested wording.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

## Enumeration

58 items (40 sentences and 18 copies): 51 held (33 sentences, and all 18 copies agree), 7 sentences in the two findings (5 in the first, 2 in the second).

| ids | verdict | how checked |
|---|---|---|
| c-1, c-2 | held | both rings run: with steps 1 and 2 alone nothing is placed; no set on one line alone ever gave a ring (400 sets) |
| c-3 | held | by construction a row goes only for a kept one, and each pass keeps at least one; 1,500 random sets, 72 with a ring, none failed and all ended, with the first, the last or a random row kept in a ring |
| c-4, c-18 | held, for the third test's codes, on neighbouring segments | the probe's 293, 197 and 95. The fifth test's codes are counted apart: 2 watershed codes, 4 lines |
| c-5 | held | rings 0 on all four in the probe's output; the steps rerun with separate code |
| c-6, c-7, c-32 | held | fwapg#3 is open; its three segments read on the local database; it names the "same watershed code, larger local code" test and proposes to correct that segment |
| c-8 | held | TATR, MMUS and ATNA lose barriers on other lines than the falling one; agrees with #435's title and second sentence |
| c-9 | held | the three review files |
| c-10, c-12 to c-16 | held | the steps rerun; the first alone leaves 11, 3, 764 and 0. At one position, or under 1 m apart on one line, two readings of "the measure decides" keep different rows, and both meet the property |
| c-11, c-20, c-25, c-26, c-31 | too weak as written: a wrong build passes | finding 1 |
| c-17 | held | only the third and fifth tests give a ring |
| c-19, c-21 to c-24, c-27 to c-30 | held | each of the five keeps nothing under today's `DELETE`; the three steps keep {100 m}, {100 m, other line}, {100 m, side channel}, {100 m} and one of two. The side channel's measure, not given, changes nothing (0, 100, 300 and 900 m tried). Keeping every row also passes all five; the live test that reduces two points on one reach, already in the suite, rejects that |
| c-33, c-34 | false as a reason; the count itself is right | finding 2 |
| c-35, c-38 | held | `100.2` and `100.3` on `100` at one position: one is deleted at 1 m and at 0.001 m; with one code equal to the watershed code neither is |
| c-36, c-37 | held | the probe's output: first row TRUE to FALSE, the two others TRUE under both; the ordinary check is FALSE from `100.3` to `100.5`, so only the parent step finds it |
| c-39 | held | at 0 both stay under the settled form; at 0.001 one goes, and the first three cases agree under both |
| c-40 | held | as c-37; a guard of more than two labels, or the step removed, fails the second test |

| copy | where | fact | agrees |
|---|---|---|---|
| x-1 | findings.md:33 | 3,329 pairs, 1,528 lines, 184 groups, "under the watershed code" | yes |
| x-2 | task_plan.md:89 | the same, and "a check for odd codes does not find them" | yes; it contradicts the reason in finding 2 |
| x-3 | task_plan.md:100 | what "at or below" asks | yes; it is what finding 1 rests on |
| x-4 | task_plan.md:78 | "each barrier this removes still has a kept one at or below it" | yes |
| x-5 | task_plan.md:87 | a tributary's barrier goes, deleted by one that is itself deleted | yes |
| x-6 | probe_434.R, comment above the third form | keeps the first in a ring and goes on | yes, and the code does so |
| x-7 | probe_434.R, last query | places with a ring's codes | yes, 293, 197 and 95 |
| x-8 | backlog_edits.py:40 | batch 30's two sentences | yes; the script run on `origin/main`'s file gives the branch's file byte for byte |
| x-9 | backlog_edits.py:52 | batch 31's second test | yes, the same run |
| x-10 | findings.md, the table of forms for #432 | `100.2` and `100.3` at one position, 1 m and 0 | yes |
| x-11 | findings.md:32 | `100.5` from `100` and from `100.3` | yes |
| x-12 | backlog.md:346, "Not covered" | barriers at different positions can each delete the other | yes; it says "can", of one line |
| x-13 | #435, live | the whole body | equal to task_plan.md's quote |
| x-14 | #436, live | the whole body | equal to the quote |
| x-15 | #432, live | the added section, `#<new>` read as #435 | equal to the quote |
| x-16 | #428, live | the added section | equal to the quote |
| x-17 | progress.md, the line on #435 | barriers that delete each other at the default tolerance | yes |
| x-18 | review-plan.md:17 | `100.5` is not a tributary of `100.3` | yes; all copies now say "of the river it joins" |
