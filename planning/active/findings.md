# Findings — frs_barriers_minimal() can delete every barrier on a line whose local codes do not rise going upstream (#435)

## Read while planning, 2027-01-01, from code only

No database was read: link's `default` run was still going on the shared one.

- **link calls the function once,** in `.lnk_pipeline_prep_minimal()` (`R/lnk_pipeline_prepare.R`, link's `origin/main`), per present species, with `from` and `to` alone. Its reduced tables feed `gradient_barriers_minimal`, a source of cuts.
- **Access does not read the reduced set.** `.lnk_pipeline_classify_build_breaks()` gives `frs_habitat_classify()` the full set, and the access walk reads the `barriers_<sp>_access` views. In `frs_habitat_classify()` a segment is blocked by a barrier on its own line at or below its **start**. So at that step a lost cut leaves one segment accessible above a barrier inside it.
- **That is not the stored answer.** `lnk_habitat_gate()` then sets the persisted flags FALSE wherever `access_<sp>` is 0, and `access_<sp>` comes from `fwa_downstream()` through `frs_network_features()`. Its local-code test has no blue-line check (`data-raw/logs/fwa_downstream_399/fwa_downstream_body.sql`; `research/fwa_downstream_walk.md` says so). From a segment on `100` / `100.3` a barrier on `100` / `100.2` at 500 m counts as downstream whatever the segment's measure. So on a falling line the stretch below the barriers can read blocked, and a restored cut does not open it. Found by the Plan review, read again in both function bodies.
- **Falls and user-definite barriers are sources of cuts of their own** in link, never reduced. So a lost one is still cut, and what a build can miss is a gradient barrier, or subsurface flow in the bundle that uses it.
- **`default` cuts at more places than `default_minimal`** (fish records, habitat ends, crossings), so the two builds can differ in which losses show.
- **link's runs drop `working_<group>`** unless told to keep it, so stored raw and reduced tables are left from older runs only. The access view is the same recipe as the raw table, read from the persisted barriers and overrides. A run makes the view in its working schema, so the plan uses its SQL. Two differences to allow for: the raw table holds falls of the group itself only, and the view holds one row per position whatever group scans the line.
- **The existing sweep record** (`planning/archive/2027-01-issue-434-backlog-sweep/`): `probe_434.R` has the three steps in R, and its fifth review ran wrong builds against the five tests. A build without the measure rule passes all five when a ring keeps its lowest row, which is what this plan's fixed order does; the sweep's fifth review says so, and the plan adds a test for it. On 6,000 random sets the three steps kept whatever today's statement keeps.
- **`frs_barriers_minimal()` looks its columns up in `information_schema` by schema name,** so a `pg_temp` input is refused; the live tests use `frs_test_tbl()`.
- **Installed packages:** fresh is current. link is far behind its release in the shared library; Phase 3 uses temporary libraries and leaves that one alone.

## Issue context

**If we do it:** each barrier this removes still has a kept one at or below it. **If we never do:** a line, and the tributaries above it, can lose all their barriers at the default tolerance, and a network cut at the reduced table is not cut there.

## Problem

`frs_barriers_minimal()` deletes each row that has another row downstream of it, in one statement, and asks `FWA_Upstream()` (measure form) which is downstream. Where the two codes of the row it is given as the downstream one differ, that function also answers from the codes alone, and neither of these two tests reads a measure or asks whether both positions are on one line:

- **same watershed code, larger local code.** Where the local code falls going upstream, the lower barrier counts as upstream of the higher one, which the measures already put upstream of it. The two delete each other.
- **tributary.** Where the local code sorts below the line's own watershed code and is not an ancestor of it, any two positions on the line count as upstream of each other.

A barrier on a tributary can then go too, deleted by one that is itself deleted.

On the network, 3,681 pairs of neighbouring segments on 1,695 lines have the lower segment counted as upstream of the upper one. 3,329 of them, on 1,528 lines in 184 watershed groups, are on lines where every local code is the watershed code or under it, so a check for odd codes does not find them.

Run on 2027-01-01 on a local fwapg, over the barriers of stored link runs on a line and under its watershed code, at the default of 1 m. The last three columns count barriers with no kept one at or below them:

| barriers | rows | today | the measure decides on one line | that, and only a kept barrier removes another |
|---|---:|---:|---:|---:|
| TATR steelhead, `990.295215.297059.168420` | 60 | 51 | 11 | 0 |
| MMUS grayling, `200.692231.350733.577347.402991.245140.841879` | 38 | 35 | 3 | 0 |
| ATNA chinook, `910.275583.999439.282241` | 808 | 807 | 764 | 0 |
| ELKR westslope cutthroat, `300.625474.584724.668704` | 40 | 9 | 0 | 0 |

"At or below" means, here and in the tasks: on one line, by the measures alone (the same measure, a lower one, or no more than 1 m above); between two lines, what `FWA_Upstream()` answers. Asked of the function on one line too, a barrier at 500 m would count as below one at 100 m wherever the local code falls, and a wrong fix would pass. The codes of the TATR and MMUS barriers are ordinary; 4 of the ATNA and 3 of the ELKR ones have a local code that is not under the watershed code. link's stored reduced tables show the loss: none of the 16 barriers on TATR's line `360827040`, or the 13 on MMUS's line `359442812`, has a kept one at or below it there.

Barriers were read, not access: link cuts its network at the reduced table, and what a missing cut does to the access of a segment was not traced.

## Proposed

- [ ] Measure first: the groups and species whose reduced table loses a barrier this way, and what it changes in access and habitat. Find them by comparing each raw table with its reduced one, not by looking for odd codes.
- [ ] What must hold, whatever the codes: every barrier of the input is kept, or has a kept one at or below it. Three steps together give that on every set tried: between two barriers on one line the measure decides; a barrier goes only where a **kept** one is below it; and where every barrier left has another one left below it, one of them is kept and the pass goes on. The first alone leaves tributaries with none (the table). The third is for a ring across two lines, the third and fifth of the tests below: none of the four sets in the table has one, but 293 places on the network, on 197 lines, have the codes for it.
- [ ] Tests at 1 m, written as watershed code / local code. Each keeps nothing today. Run each with its rows in both orders, and hold it to the rule above, with the barrier named here kept:
  - one line, `100` / `100.3` at 100 m and `100` / `100.2` at 500 m: the first;
  - that pair, and `100.3` / `100.3` at 0 m on another line: the first and the one on the other line;
  - that pair, and `100` / `100.25` on another line: no one barrier is named;
  - one line, `100.5` / `100.2` at 100 m and at 500 m: the first;
  - `100.5` / `100.2` on each of two lines: no one barrier is named.
- [ ] link's outputs compared before and after on TATR or MMUS and on ATNA: every barrier of a raw table is kept or has a kept one at or below it, and each changed flag is explained by a barrier that came back.

NewGraphEnvironment/fwapg#3 is the first of the two tests above met on one segment, and proposes to correct that segment's code. It is one of the 3,681 pairs counted above.

This is not #432, which is two rows at one position at a tolerance of 0. Found by the backlog sweep #434.

## Decisions

- **2027-01-01 (the owner):** the first task, the measuring, comes before link's next province-wide build, and that build waits for it (NewGraphEnvironment/link#502). Planning starts now. Anything that reads or writes the shared fwapg database waits until the `default` run there has ended and passed its checks: link#502 says when. Report what it changes in access and habitat to the owner as soon as it is measured, before the fix is built.


## Phase 1, measured 2027-01-01 (20:24 to 21:05 UTC)

Script `data-raw/barriers_minimal_435.R`, logs `data-raw/logs/barriers_minimal_435/`. The account is in #435 under `## Measured`.

- Both builds: 7,197 barriers with no kept one at or below them, 84 places come back, 57 of them a missing cut, in 19 groups. Accessible stream above a missing cut: 2.9 km (`default_minimal`), 2.5 km (`default`), 0.04 km of it spawning and rearing. 34 of the segments with a missing cut read blocked already.
- Checks: the issue's table and its two lines come out the same on both builds; no barrier kept today is a missing cut by the break rule (0 in every set); stored access equals the walk recomputed on every segment of the falling lines; no ring in 2,422 sets; the three steps lose nothing today's statement keeps.
- The scan for accessible segments with a barrier inside found 430 rows that are not missing cuts. All have a kept barrier within a metre (rounded) of the segment's end: #440, not this issue.
- The walk's defect is #439.
- **The three steps can start from what the plain rule keeps.** A row with nothing below it by the function is kept by the first step in any order, so the loop only has to decide the rows with no such row below. On 500 random sets and 5 groups this gave the same rows as the full loop. What cost time in the first version was indexes nobody read: 343 s to 74 s on TATR without them.
- Subsurface flow is read from the group alone in link's raw set, as falls are, not from every line as the plan said. Neither build uses it.

## Phase 2, 2027-01-01

- **The new function against a second version in R:** 480 random sets at tolerances 0, 1 and 5, 180 with a ring: same rows kept in every one, and everything the plain rule keeps (at 1 and 5 m) is kept. (Taken again after review round 1; before it, 360 sets.)
- **Time, old, new, new, old, on the largest raw set of each of the three groups with the largest ones** (the three ran side by side, on a busy machine): KOTL kokanee, 84,259 rows, 5.7 / 6.4 / 8.5 / 5.8 s; SETN kokanee, 139,917 rows, 12.3 / 11.4 / 12.5 / 11.5 s; TOAD grayling, 102,193 rows, 11.2 / 12.8 / 10.6 / 11.0 s. No row the old one keeps is missing from the new. The indexes of `to` are now made after the reduction, on the rows that stay, which pays for the second pass.
- **Builds with one step left out, and the tests that fail:**

| left out | fails |
|---|---|
| the lower measure on one line | two barriers at one position; the SQL test |
| only a kept row removes another | the tributary; the three rings; the missing local code |
| a ring keeps its first position | the three rings; the two lines upstream of each other |
| the loop ends only when nothing is left (here: ends when nothing was dropped) | the ring beside another river's barrier |

- **The third case of the issue keeps two barriers, not one:** 1 is kept and removes 2, and 2 was the only one below 3, so 3 stays. The test names both.
- Old statement against the new tests: all five of the issue's cases fail on it, and the set of ordinary codes passes.
- The whole suite against the local fwapg, in five parts side by side: 1,046 tests, 4,058 expectations, 0 failures, 7 skips.

## Phase 3, 2027-01-01

link v0.129.3, `default`, on fresh main and on the branch, each build in schemas of its own. Seeded with the barriers and overrides of other groups that the group's walks can reach (on its lines, or on a watershed code above it), from `fresh_default`. The build on fresh main gives the stored province build's access, habitat and mapping code row for row in all four; stream lengths, gradients and near-river distances differ past the sixth decimal in TATR, GLAR and ATNA. ATNA's first pair stalled together in the near-river walk for 11 minutes (link#487), was cancelled, and built alone in under 3 minutes each.

| group | barriers with no kept one below, before / after | segments replaced | what changes |
|---|---|---|---|
| TATR | steelhead 51 / 0 | 1 by 2 | no flag |
| UFRA | bull trout 14 / 0, rainbow trout 14 / 0 | 1 by 2 | both species lose 0.038 km of access, spawning and rearing |
| GLAR | chinook 168 / 0, grayling 168 / 0 | 1 by 2 | both species lose 1.124 km of access; no habitat |
| ATNA | five salmon species 807 / 0, steelhead 496 / 0 | 21 by 52 | no access; rainbow trout rearing moves on six pieces, 0.255 km less in all |

The access changes are the ones Phase 1 gave. **Phase 1 missed one kind of change:** a restored cut gives each piece its own gradient, for every species that reads the segment accessible, so ATNA's rainbow trout rearing moves at cuts that came back for salmon and steelhead. Exposed that way in the province: rainbow trout 31 to 32 segments (14 to 15 km, 1.6 km of it rearing today), bull trout 8 to 9 (2.3 km, 0.2 km rearing), other species no habitat. #435's body and the comment on link#502 are corrected. Every change is at a barrier that came back. Every barrier kept before is kept after, in every set. Review round 1 changed the function after these builds (ties in a ring); run again on every raw set of the builds it gives the same reduced tables.

**Cut from the help in review round 2:** the `tolerance` argument said that two points within 1 m on one line are both kept. It was reworded once in round 1 and was still false where a local code sorts below its own watershed code, or where two codes differ. The measures alone never remove a point within the tolerance; the codes can. The sentence is gone rather than worded a third time.

## Seen on the way, not changed here

- link gives a gradient barrier in the millimetre overlap of two segments the **lower** segment's codes, so that repeated runs agree (link#367: 3,513 positions, 1,530 with different local codes). fresh's own rule is the upper one. With the lower codes, a tributary that joins at that boundary reads as upstream of the barrier, and on made-up rows its own barrier was then removed (review round 6). Not measured on the network.
