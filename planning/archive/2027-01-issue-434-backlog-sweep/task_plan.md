# Task: Backlog sweep 2027-01-01 (#434)

**If we do it:** this repo's `planning/backlog.md` places every open issue in a move again, so the next move can be started. **If we never do:** the issues filed since the last sweep stay in no move, and nothing starts them.

A backlog sweep run as planned work: this plan is the sweep's report (`/backlog-sweep` steps 0 to 4).

Sweep: 2 moves, 2 batches, 0 closures, 16/16 placed

## Decided at the gate

No plan gate in this pane: a coordinator dispatched this park, and the coordinator's plan gate reads it. These were decided while planning, as mechanism, and nothing is left for the owner in this pass:

- **#428 and #432 become a move each, and each is its own umbrella.** They share no file. #428 needs an answer before it is built and #432 does not, so one move would hold the small fix back for it. The two other open moves both wait on something outside this repo and take no fold that could start now.
- **#432 is settled as a third form, neither of the two its body names:** at a tolerance of 0, rows at one position all stay. The help already says that of coincident points at the default. Keeping one row would drop the others silently, and rows at one vertex can carry different gradient classes.
- **#428's question stays a gate of its own plan:** guard the step, or keep the rule fresh follows for parity with bcfishpass. This pass recommends the guard and decides nothing.
- **The defect the Plan review found is filed as its own issue, and not added to #432.** `frs_barriers_minimal()` can also lose barriers at its default tolerance, on lines whose local codes do not rise going upstream and on the tributaries above them. It needs measuring and a design, and reaches link's runs; #432 is small and reaches none.
- **One research file is flagged for age alone,** so the build files an issue to re-verify it. The next pass places both new issues.
- **The Plan review ran before this baseline,** in two halves: no blocker, 21 findings, 19 folded in, 1 folded in part, 1 settled another way (`review-plan.md`).
- **No closure, and no change to moves 13 and 22, their batches, or any track.**

## The report

### Proposed closures

None.

### The moves and their batches

- **Move 24, #432** (new, lane A, waits on nothing, model `sonnet`: a well-specified small fix with tests in place).
  - **Batch 30, coincident barriers at zero tolerance.** No gate, headless `likely`. `frs_barriers_minimal(tolerance = 0)` deletes every copy of a barrier listed twice, and with it the block on everything upstream. The fix applies at 0 only, so link, which calls the function at its default, sends the statement it sends now.
- **Move 25, #428** (new, lane A, waits on nothing, model `opus`: a change to a rule that link's runs reach, with a frozen baseline and several texts to set right).
  - **Batch 31, the cluster check's confluence step on a one-label watershed code.** Gate: guard the step in fresh (recommended), or keep bcfishpass's rule and say so. Headless `—`.

### Ranked top three

1. **Move 25 (#428).** The only one of the three that can touch a habitat flag in a link run, though none was seen to rest on it.
2. **#391, on the gradient track.** Its prerequisite, move 8, merged on 2026-12-23. The track's own umbrella sets its order, and names another repo's issue as next.
3. **Move 24 (#432).** Small and free now; no caller in link uses a tolerance of 0.

Once the first new issue below has a number, the next pass should weigh it ahead of these: it is the only one seen to change a table link stored.

No failure has recurred since its issue was filed.

### The waits

- **Move 13** waits on fwapg's fix to the lookup table's fallback predicate, noted since 2026-12-03. Read 2027-01-01: that issue is open, and the load script on fwapg's `newgraph` branch still tests with `ST_Intersects` (line 45). It stays waiting.
- **Move 22** waits on NewGraphEnvironment/link#687. Read the same day: open.
- The #265 single waits on fwapg's choice of downstream walk, still open. The #41 single waits on a repo that does not exist yet.

### What claimed branches already build

Nothing: no move is claimed, and no pull request is open.

### Lanes

`lanes` over the draft prints `FREE` for all six pairs of 13, 22, 24 and 25: no clash and no `UNKNOWN`. No file is one that two open moves name. `NEWS.md` and `docker/README.md` are named above the Moves table as things an earlier pass read, not as files each move adds to.

### Orders outside the moves

- **#265** (single, waiting) would change the downstream walks in `R/frs_cluster.R` and `R/frs_habitat.R`, and with them the frozen statements in `tests/testthat/fixtures/sql_baseline_323.rds`, all of which move 25 edits if it guards the step. Move 25 goes first.
- **#167** (speed track) would tag the test files that reach a database, `tests/testthat/test-frs_barriers_minimal.R`, `tests/testthat/test-frs_cluster.R` and `tests/testthat/test-frs_connectivity_wsg.R` among them. Moves 24 and 25 go first.

### Research files

The research check flags two files, both for age alone:

- **`research/fwa_fetch_determinism.md`** (verified 2026-10-31): the second issue below.
- **`research/fwa_downstream_walk.md`**: no issue. #399 re-verified it on 2026-12-24, and the flag comes from its oldest date, 2026-10-21, kept on figures that were not taken again. Putting the newer date first would silence the check and hide those figures, so it is left.

### Issues the build files

Two, each after a search for one already open. The pass does not place them. Titles and bodies:

**First, a defect found by this plan's review, at the default tolerance** (corrected by rounds 1 to 4 of the build's review, which found the cause, the reach and the remedy wrong or short; the text filed first is in this file's history):

> **frs_barriers_minimal() can delete every barrier on a line whose local codes do not rise going upstream**
>
> **If we do it:** each barrier this removes still has a kept one at or below it. **If we never do:** a line, and the tributaries above it, can lose all their barriers at the default tolerance, and a network cut at the reduced table is not cut there.
>
> ## Problem
>
> `frs_barriers_minimal()` deletes each row that has another row downstream of it, in one statement, and asks `FWA_Upstream()` (measure form) which is downstream. Where the two codes of the row it is given as the downstream one differ, that function also answers from the codes alone, and neither of these two tests reads a measure or asks whether both positions are on one line:
>
> - **same watershed code, larger local code.** Where the local code falls going upstream, the lower barrier counts as upstream of the higher one, which the measures already put upstream of it. The two delete each other.
> - **tributary.** Where the local code sorts below the line's own watershed code, any two positions on the line count as upstream of each other.
>
> A barrier on a tributary can then go too, deleted by one that is itself deleted.
>
> On the network, 3,681 pairs of neighbouring segments on 1,695 lines have the lower segment counted as upstream of the upper one. 3,329 of them, on 1,528 lines in 184 watershed groups, are on lines where every local code is the watershed code or under it, so a check for odd codes does not find them.
>
> Run on 2027-01-01 on a local fwapg, over the barriers of stored link runs on a line and under its watershed code, at the default of 1 m. The last three columns count barriers with no kept one at or below them:
>
> | barriers | rows | today | the measure decides on one line | that, and only a kept barrier removes another |
> |---|---:|---:|---:|---:|
> | TATR steelhead, `990.295215.297059.168420` | 60 | 51 | 11 | 0 |
> | MMUS grayling, `200.692231.350733.577347.402991.245140.841879` | 38 | 35 | 3 | 0 |
> | ATNA chinook, `910.275583.999439.282241` | 808 | 807 | 764 | 0 |
> | ELKR westslope cutthroat, `300.625474.584724.668704` | 40 | 9 | 0 | 0 |
>
> "At or below" means, here and in the tasks: on one line, by the measures alone (the same measure, a lower one, or no more than 1 m above); between two lines, what `FWA_Upstream()` answers. Asked of the function on one line too, a barrier at 500 m would count as below one at 100 m wherever the local code falls, and a wrong fix would pass. The codes of the TATR and MMUS barriers are ordinary; 4 of the ATNA and 3 of the ELKR ones have a local code that is not under the watershed code. link's stored reduced tables show the loss: none of the 16 barriers on TATR's line `360827040`, or the 13 on MMUS's line `359442812`, has a kept one at or below it there.
>
> Barriers were read, not access: link cuts its network at the reduced table, and what a missing cut does to the access of a segment was not traced.
>
> ## Proposed
>
> - [ ] Measure first: the groups and species whose reduced table loses a barrier this way, and what it changes in access and habitat. Find them by comparing each raw table with its reduced one, not by looking for odd codes.
> - [ ] What must hold, whatever the codes: every barrier of the input is kept, or has a kept one at or below it. Three steps together give that on every set tried: between two barriers on one line the measure decides; a barrier goes only where a **kept** one is below it; and where every barrier left has another one left below it, one of them is kept and the pass goes on. The first alone leaves tributaries with none (the table). The third is for a ring across two lines, the third and fifth of the tests below: none of the four sets in the table has one, but 293 places on the network, on 197 lines, have the codes for it.
> - [ ] Tests at 1 m, written as watershed code / local code. Each keeps nothing today. Run each with its rows in both orders, and hold it to the rule above, with the barrier named here kept:
>   - one line, `100` / `100.3` at 100 m and `100` / `100.2` at 500 m: the first;
>   - that pair, and `100.3` / `100.3` at 0 m on another line: the first and the one on the other line;
>   - that pair, and `100` / `100.25` on another line: no one barrier is named;
>   - one line, `100.5` / `100.2` at 100 m and at 500 m: the first;
>   - `100.5` / `100.2` on each of two lines: no one barrier is named.
> - [ ] link's outputs compared before and after on TATR or MMUS and on ATNA: every barrier of a raw table is kept or has a kept one at or below it, and each changed flag is explained by a barrier that came back.
>
> NewGraphEnvironment/fwapg#3 is the first of the two tests above met on one segment, and proposes to correct that segment's code. It is one of the 3,681 pairs counted above.
>
> This is not #432, which is two rows at one position at a tolerance of 0. Found by the backlog sweep #434.

**Second, the research file flagged for age:**

> **Re-verify research/fwa_fetch_determinism.md**
>
> **If we do it:** the file that says what makes a fetch return the same `sf` twice describes the code and database as they are now, and the counts one database can give can be taken again by running a script. **If we never do:** it keeps figures from October and November 2026, the October ones with no kept script.
>
> ## Why now
>
> The research check flags the file for age: its `**Verified:**` date is 2026-10-31, and the section added for #324 is dated 2026-11-26. It is 556 words with no issue-headed section, so it needs re-reading, not consolidating.
>
> ## Read on 2027-01-01, and still true
>
> - Bulkley holds 1,754 lakes, 3,684 wetlands and 32,472 streams, and the three tables have unique indexes on `waterbody_poly_id` (lakes and wetlands) and `linear_feature_id` (streams).
> - `.frs_resolve_aoi()` passes `digits = 15`, the lake and wetland fetchers wrap the simplifier in `ST_Normalize()` and the stream fetcher does not, and `docker/docker-compose.yml` defaults to the PostGIS 3.6.1 image.
>
> ## Proposed
>
> - [ ] One script in `data-raw/` that takes again the counts one local fwapg can give, with its log: the row order without `ORDER BY`, the line `ST_Normalize()` reverses, the `upstream_route_measure` values that reach the next segment's start at 15 digits, and the round trip of random doubles through Postgres.
> - [ ] The Tahtsa Reach table: `data-raw/docker_image_probe.sh` takes it again, and `data-raw/logs/docker_rebuild_324/simplify_repeat.R` the 20 calls through `frs_lake_fetch()`. #335 runs both again once an existing database is on the new image; whichever comes second uses the other's logs.
> - [ ] The comparison of streams and lakes between GEOS 3.9.0 and 3.10.2 needs a second full fwapg, and its script was not kept. Keep those figures with their date, or take them between two databases that exist.
> - [ ] Give each section its own `**Verified:**` date, say what each figure was taken on, and correct what has changed. Set the file's row in `research/README.md` to agree. Where figures of 2026-10-31 are kept, the check goes on flagging the file, and the header says which they are.
>
> Found by the backlog sweep #434.

### Issue bodies the build edits

Step 7's block finds nothing to write in #428 and #432, since a one-issue move is its own umbrella. By hand, each of these goes at the end of its issue, with the first new issue's number in place of `<new>`:

- **#432**, whose first task is also rewritten, since the merge closes the issue and the task as written must not be done: "- [ ] At `tolerance = 0`, do not compare rows at one position with each other, so all of them stay. (First written as: refuse 0, or keep one row. Settled by the sweep of 2027-01-01, below.)"

  > ## Added by the backlog sweep of 2027-01-01
  >
  > This is move 24 of `planning/backlog.md`; batch 30 there is the plan's source.
  >
  > - The first task is settled as a third form: at 0, rows at one position are not compared with each other, so all of them stay. A tie-break would drop all but one, and rows at one vertex can carry different gradient classes. The help already says coincident points are both kept at the default.
  > - Three identical rows all go today, and so does a barrier above them, which leaves nothing on that line.
  > - The statement for any tolerance above 0 keeps its text. In every statement the new test would also change an answer at 1 m, for two rows at one position with two different local codes, neither of them the watershed code.
  > - Barriers at different positions that delete each other, at the default too, are #<new>, not this issue.
  > - This goes before #167 tags the same test file.

- **#428**:

  > ## Added by the backlog sweep of 2027-01-01
  >
  > This is move 25 of `planning/backlog.md`. The body above stays the plan's source; batch 31 there adds what this pass ran and the files it touches. Its gate is the first task above.
  >
  > - With the guard, the first row of the table reads "removed", and two other answers stay TRUE: spawning on `100.5` for a cluster on `100` (its own tributary), and for one on `100.3` at its mouth (a tributary of the river it joins, which only this step finds).
  > - `data-raw/fwa_upstream_checks_423.R` evaluates the same statement and stops when a row differs from the value it expects. Three rows of its `confluence` section change with the guard.
  > - The LFRA run is made on link's `default` and `bcfishpass` bundles.
  > - This goes before #265 changes the downstream walks, and before #167 tags the same test files.

- **#265**:

  > **Order** (backlog sweep of 2027-01-01): #428 goes first. It may change the upstream check in `R/frs_cluster.R`, help in `R/frs_habitat.R`, and the frozen statements in `tests/testthat/fixtures/sql_baseline_323.rds`. The downstream walks in those two files are this issue's.

- **#167**:

  > **Order** (backlog sweep of 2027-01-01): #432 adds tests to `tests/testthat/test-frs_barriers_minimal.R`, and #428 may add tests to `tests/testthat/test-frs_cluster.R` and edit `tests/testthat/test-frs_connectivity_wsg.R`. Both go first; tag those files after them.

### Placed count

All 16 of the frozen set are placed:

- 2 in new batches: #432 (batch 30), #428 (batch 31).
- 1 in move 22's batch: #420.
- 2 in move 13's batch: #335, #304; and its umbrella, #358.
- 2 singles: #265, #41.
- 7 on tracks: speed #65, #167, #275; package boundaries #288; gradient #391, #392, #393.
- This sweep's own issue: #434, on the `**Verified:**` line.

None was left open by a ticked batch.

public repo: the file and the issue bodies will be scanned before writing.

## Phase 1: Write the pass and check it (`/backlog-sweep` steps 0, 5 and 6)

- [x] `/backlog-sweep` step 0 again (`NWO`, `VIS`, `T`). Write `findings.md`'s `## Frozen set` numbers to `$GD/backlog_frozen.txt` every time, replacing whatever file is there. Refuse when that section is missing or empty. The record stays in `findings.md`.
- [x] Step 5's re-read with `SWEEP_ISSUE=434`, which makes the draft with `backlog_edits.py`. Apply each line it prints as that step says.
- [x] Copy the draft over `planning/backlog.md`, then the coverage check with `SWEEP_ISSUE=434`.
- [x] Write the six texts above (without the `> ` marks) to `$GD/umbrella_432.md` (its rewritten task included), `umbrella_428.md`, `umbrella_265.md`, `umbrella_167.md`, `umbrella_codes.md` and `umbrella_research.md`, after the go stamp, so step 6's scan reads them. Set `UMBRELLAS=6` and scan them with `planning/backlog.md`.

## Phase 2: File what was agreed (`/backlog-sweep` step 7)

- [x] No umbrella to file and no stand-in number to replace. Run the tick check on a copy (every open move), `lanes` (no clash, no `UNKNOWN`) and the model read.
- [x] File the two new issues, each after a search for one already open. Place neither in the file.
- [x] Step 7's body block with `MOVES="24 25"`, which should say both agree. Then the four hand edits, with the first new issue's number in #432's, each through `gh_issue_set_body`.
- [x] No closure to comment.

## Phase 3: Commit, review, PR (`/backlog-sweep` step 8)

- [x] Step 8's `prwaits` / `unwait` block (no row waits on a pull request of this repo, so it should print nothing).
- [x] Commit `planning/backlog.md` on this branch, never the default branch ("Backlog pass: 2 moves, 2 batches, 0 closures"). Run step 8's `git add`, `git commit` and scratch `rm -f` lines, not its `git push`.
- [x] `/code-check branch` after the last edit to `planning/backlog.md`: before each round, merge `origin/main` and run step 8's re-read with `MODE=round`, applying each new line before the round reads. After any fix to batch 30, batch 31 or their rows, run step 6's scan and step 7's body block again, and correct the hand-written texts where they repeat the changed fact: the commit above removed the drafts, so write each corrected text to `$GD/umbrella_<n>.md` again and run step 6's scan block (not its count block) over it before `gh_issue_set_body`.
- [x] Step 8's re-read with `MODE=push` before each push.
- [x] `/planning-archive`, then the push re-read over the archived `findings.md` (`FROZEN=`), then `/gh-pr-push`, the PR body carrying `Closes #434` outside any code span and `Bump: none` (there are no agreed closures to add).

## Validation

- [x] Coverage check: all 16 frozen issues placed (#434 exempt)
- [x] Public scan clean over `planning/backlog.md` and the six texts
- [x] Every open move ticks cleanly on a copy
- [x] `/code-check` clean (once over the branch)
- [x] PWF checkboxes match landed work
- [x] `/planning-archive` on completion

How each change is proved: the coverage check proves placement; `lanes` and the tick check prove the file still parses; the public scan proves the text names nothing private.
