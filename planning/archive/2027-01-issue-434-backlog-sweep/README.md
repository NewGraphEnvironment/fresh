## Outcome

Backlog sweep of 2027-01-01, run as planned work. All 16 open issues of its frozen set are placed; two had no place before it. Move 24 (#432, coincident barriers at a tolerance of 0) and move 25 (#428, the cluster check's confluence step) are new and free to start. Move 13 and move 22 were read and still wait. No issue was closed. #435 and #436 were filed, and are left for the next pass to place.

The review was five rounds. In the text of this sweep's own moves it found two test cases and two sentences that did not name the codes that had been run, and one wrong statement about link's tests. Most of its work was on #435, a defect the plan review had found: `frs_barriers_minimal()` can lose every barrier on a line at its default tolerance. Each of rounds 1 to 4 found a fault in that issue, three of them inside the rewrite from the round before:

1. The cause and the reach were wrong. The issue named one test of `FWA_Upstream()` and 210 lines with odd codes. A second test does it too, on 1,528 lines whose codes are all ordinary.
2. The remedy, letting the measure decide between two barriers on one line, was said to fall short in one stored set. It falls short in three of the four: two had been run on one line's rows alone.
3. Two rules together still could not place barriers that delete each other in a ring across two lines.
4. The requirement asked the faulty function itself what is below, so a wrong fix would have passed it.

Each fault was one statement, measured on fewer rows than it named or read from one branch of a function. Two things ended it: stating what must hold instead of the steps that give it, and running wrong builds against the tests the issue asks for. The fifth round did both and found nothing. So #435 as it stands, title included, is not the text the parked plan showed.

`backlog_edits.py`, run on the file as it stood at 4102bbc9, gives this pass's `planning/backlog.md`.

## Measurement

Read on a local fwapg on 2027-01-01. Barriers of stored link runs on one line and under its watershed code, at the default tolerance of 1 m. The last three columns count barriers with no kept one at or below them:

| barriers | rows | today | the measure decides on one line | that, and only a kept barrier removes another |
|---|---:|---:|---:|---:|
| TATR steelhead | 60 | 51 | 11 | 0 |
| MMUS grayling | 38 | 35 | 3 | 0 |
| ATNA chinook | 808 | 807 | 764 | 0 |
| ELKR westslope cutthroat | 40 | 9 | 0 | 0 |

On the network, 3,681 pairs of neighbouring segments on 1,695 lines have the lower one counted as upstream of the upper one; 3,329 of them, on 1,528 lines, are on lines where every local code is the watershed code or under it. 293 falling pairs on 197 lines have the codes for a ring. What the lost barriers do to access was not traced; #435 asks for that first.

## Evidence

`probe_434.R` in this directory takes every count above again, where the database holds the stored runs it names.

Closed by: the pull request for branch 434-backlog-sweep-2027-01-01
