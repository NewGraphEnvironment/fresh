# Task: Backlog sweep 2026-12-24 (#401)

**If we do it:** this repo's `planning/backlog.md` places every open issue in a move again, so the next move can be started. **If we never do:** the issues filed since the last sweep stay in no move, and nothing starts them.

A backlog sweep run as planned work: this plan is the sweep's report (`/backlog-sweep` steps 0 to 4).

Sweep: 1 moves, 2 batches, 0 closures, 30/30 placed

## Decided at the gate

No plan gate in this pane: a coordinator dispatched this park, and the coordinator's plan gate reads it. These were decided while planning, as mechanism, and nothing is left for the owner:

- **#402 and #399 make one new move, 19.** #402 was found while move 17 was planned, so it does not join that one. Move 5 is being built and move 10 waits on it; moves 13 and 18 wait on other repos, and would hold these two up.
- **#402 is fixed in `frs_feature_index()`,** which looks the watershed codes up when the features table lacks them. The other options were to have `frs_feature_find()` write the codes, which changes a table two other functions build and read, or to say in the help that the caller must add them.
- **#402's body gets a second failure in the same function,** found while planning: with no id column the help promises row position, and the query stops with `column f.ctid does not exist`.
- **Move 19 waits on no move.** Every shared file is a clash, not a wait.
- **Row position stands in for an id only when the caller names no id column.** Otherwise a mistyped name would return row positions as if they were ids.
- **The Plan review ran before this baseline:** no blocker, 14 findings, 13 folded in and one declined (`review-plan.md`).
- **No closure, no owner decision, and no change to an existing move's batches, gate, model or `waits on`.**

## The report

### Proposed closures

None.

### The moves and their batches

- **Move 19, a new umbrella** (body in `umbrella_19.md`; lane A, waits on none, model `opus`: a new lookup inside a query, and judgement on which measurements to retake).
  - **Batch 22, the feature index on the table the finder writes: #402.** No gate, headless `likely`. Both failures were run on a local fwapg on 2026-12-24, with session temp tables. No repo calls either function outside fresh, and link's modelling path does not reach them.
  - **Batch 23, the downstream walk's record re-verified: #399.** No gate, headless `likely`. Two scripts capture SQL through a function `frs_network_features()` no longer uses, so they are fixed first. Timings are retaken only on an idle server.

### Ranked top three

1. **Move 17 (#398).** Planned, reviewed and parked. It is free since move 12 merged on 2026-12-23, and its plan holds two questions for the owner.
2. **Move 10 (#355), after move 5.** Two of its members stop a run or write rows with no parent segment (#349, #353).
3. **Move 19 (new).** Two documented uses of an exported function fail outright, with no known caller.

Already under way, so not ranked: move 5 (#322), whose second pull request is being built. No failure has recurred since its issue was filed.

### The waits

- **Move 13** waits on fwapg's fix to the lookup table's fallback predicate, noted since 2026-12-03. Read 2026-12-24: the issue is open, and the load script on fwapg's `newgraph` branch still tests with `ST_Intersects`. It stays waiting.
- **Move 18** waits on a link release that calls fresh's three exports, noted since 2026-12-22. Read 2026-12-24: link 0.114.2 still takes all three internals and pins fresh 0.61.3; its own move for this is claimed. It stays waiting.
- The #265 single waits on fwapg's choice of downstream walk, still open.

### What claimed branches already build

- **Move 17's branch** holds its plan only. The plan names #402 as not built there, so all of #402 is placed in batch 22.
- **Move 5's branch** touches neither unplaced issue. It edits more files than its Touches line names, `R/frs_habitat_predicates.R` among them; that adds no new pair of clashing moves, so the line is left.

### Lanes

`lanes` over the draft adds four pairs and no `UNKNOWN`:

| pair | shared | mark |
|---|---|---|
| 17, 19 | `R/frs_feature_index.R`, its help page, `CLAUDE.md` | unordered |
| 10, 19 | `NEWS.md`, `CLAUDE.md` | unordered |
| 5, 19 and 18, 19 | `CLAUDE.md` | unordered |

In none does one move need the other's code, so neither waits. No Touches line is narrowed. Two stale sentences are corrected: the Lanes paragraph still said move 17 waits on an open move, and the gradient track now records that #391 can start, since move 8 merged.

### Research issue

None: the one file the check flags is `research/fwa_downstream_walk.md`, which #399 already covers.

### Placed count

All 30 of the frozen set are placed:

- 15 in batches: #300; #352, #349, #330, #362, #351, #384; #353; #335, #304; #390, #394; #389; #402; #399.
- 1 batch that is its own umbrella: #387.
- 4 move umbrellas: #322, #355, #358, #398.
- 2 singles: #265, #41.
- 7 on tracks: speed #65, #167, #275; package boundaries #288; gradient #391, #392, #393.
- This sweep's own issue: #401, on the `**Verified:**` line.

None was left open by a ticked batch.

public repo: the file and the umbrella body will be scanned before writing.

## Phase 1: Write the pass and check it (`/backlog-sweep` steps 0, 5 and 6)

- [ ] `/backlog-sweep` step 0 again (`NWO`, `VIS`, `T`). Write `findings.md`'s `## Frozen set` to `$GD/backlog_frozen.txt` every time, replacing whatever file is there. Refuse when that section is missing or empty.
- [ ] Step 5's re-list against the frozen set, applying each `GO-CLOSED`, `GO-NEW` and `GO-MERGED` as that step says. If move 5 or 17 has merged, bring `main` in first, and correct each sentence in the patch and `umbrella_19.md` that calls it open.
- [ ] Apply the edits: `git apply --unidiff-zero planning/active/backlog_edits.patch`. If `planning/backlog.md` has moved since ac86f09c, make the same edits by hand. `#9901` stands in for move 19's umbrella until Phase 2.
- [ ] Coverage check with `SWEEP_ISSUE=401`.
- [ ] Step 6: copy `umbrella_19.md` to `$GD/umbrella_19.md` after the go stamp, set `UMBRELLAS=1`, and scan it with `planning/backlog.md`.

## Phase 2: File what was agreed (`/backlog-sweep` step 7)

- [ ] File move 19's umbrella, titled "Backlog move 19: the feature index on the finder's table, and the downstream walk's record re-verified", from the scanned body. Check that the member check reads #402 in batch 22 and #399 in batch 23.
- [ ] Replace every `#9901` in `planning/backlog.md` with its number, and check none is left.
- [ ] Draft #402's new body and run step 6's public scan over it, since it is public text. Then edit it through `gh issue edit 402 --body-file`: add the row-position failure with its error under "Problem", and under "Options" say that the first is chosen, with the reason in batch 22. Change nothing else.
- [ ] The tick check on a copy (every open move), `lanes` (the pairs above, no `UNKNOWN`) and the model read.
- [ ] No closure to comment.

## Phase 3: Commit, review, PR (`/backlog-sweep` step 8)

- [ ] Step 8's `prwaits` / `unwait` block (no row waits on a pull request today, so it should print nothing).
- [ ] Commit `planning/backlog.md` on this branch, never the default branch ("Backlog pass: 1 move, 2 batches, 0 closures"). Run step 8's `git add`, `git commit` and scratch `rm -f` lines, not its `git push`: `/gh-pr-push` does the push, after the review.
- [ ] `/code-check` after the last edit to `planning/backlog.md`.
- [ ] `/planning-archive`, then `/gh-pr-push`, the PR body carrying `Closes #401` outside any code span and `Bump: none` (there are no agreed closures to add).

## Validation

- [ ] Coverage check: all 30 frozen issues placed (#401 exempt)
- [ ] Public scan clean over `planning/backlog.md` and the umbrella body
- [ ] Every open move ticks cleanly on a copy
- [ ] `/code-check` clean (once over the branch)
- [ ] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion

How each change is proved: the coverage check proves placement; `lanes` and the tick check prove the file still parses; the member check proves the umbrella's batches can be read; the public scan proves the text names nothing private.
