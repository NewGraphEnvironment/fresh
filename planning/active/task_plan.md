# Task: Backlog sweep 2026-12-14 (#378)

**If we do it:** this repo's `planning/backlog.md` places every open issue in a move again, so the next move can be started. **If we never do:** the issues filed since the last sweep stay in no move, and nothing starts them.

A backlog sweep, run as planned work. This plan is the sweep's report (steps 0 to 4 of `/backlog-sweep`); the owner's yes to it is the go, and the build writes the pass.

Sweep: 1 moves, 1 batches, 0 closures, 30/30 placed

## Decided at the gate

No plan gate in this pane: this plan was drafted for the coordinator's plan gate, and the owner's yes there is the go. Mechanism decisions made in the plan, each with why:

- **#376 gets a new move (16, batch 18), not a fold into an open move.** Its body names move 15 as the move it was split from, so it joins a move other than move 15, and no other open move lists its files (`inst/extdata/subbasin_data.rds`, `vignettes/subbasin-query.Rmd`).
- **#372 is named in batch 18 as well as batch 17.** PR #377 (move 15) rebuilds its `fwa-network-query` half and leaves it open, owing a hand close once #376's piece lands. Once move 15 merges, its ticked batch reads only as provenance, so the next sweep would find #372 unplaced. Naming it in batch 18 places it now, and batch 18's pull request closes it with #376.
- **Move 16 is `open`, waits on move 15, and carries the database as its gate, not as a `**waiting**` state.** #376 says the rebuild could not run because no reachable database held the road, forest service road and railway layers. A lookup on 2026-12-14 found a database reachable from this session holding all three, with rows and every column the script reads (`transport_line_type_code`, `life_cycle_status_code`, `file_type_description`, `track_name`), and the FWA stream network. The local fwapg built from `docker/` holds none of the three. Move 15's plan left naming that database to the owner, since it supplies a public bundle's layers, so that is Open decision 1 here; once answered, the move's plan gate has nothing left. Move 16 waits on move 15 only on paper: `lanes` reports `CLASH 15 16` because batch 17's Touches line lists both files, though PR #377 edits neither. The in-flight move's line is left alone.
- **Model `sonnet`, headless `—`:** #376's body already carries the plan (the rubric's "well-specified work"); headless is `—` because the gate cell names the database decision, and the build needs that database reachable from its session.
- The public repo's text names no host, port or connection detail for that database: the file and the umbrella say "a database reachable from the planning session".

## The report

### Closures

None. No code merged since the last pass (`origin/main` is still 6677dbd, that pass's merge), so no placed issue's premise moved. The frozen set is the last pass's 28 open issues, minus #373 (closed by its merge), plus #374 (move 15's umbrella, filed by that pass), #376 and #378 (this sweep).

### Moves and batches

**Move 16, #<umbrella> (new):** batch 18, the subbasin-query bundle on the synced habitat rules: #376, #372. Model `sonnet` (rubric: well-specified work, its plan written in #376's body). Lane B, waits on move 15. Gate: which database supplies the road, forest service road and railway layers (Open decision 1); headless `—`. Why here: split from move 15, whose build found no database holding the three layers. One rerun of the subbasin script, checked by one re-knit.

No existing row's `lane`, `waits on` or `model` changes, and no older batch's Touches line is narrowed.

### Ranked top three

1. Move 15 (#374): PR #377 is open and ready for review. Its merge finishes the in-flight move and frees move 16.
2. Move 5 (#322): every move it waits on is ticked, and it heads lane A. Moves 8, 10, 12 and 14 wait on it. #322 still carries a 2026-12-03 claim naming branch `322-backlog-move-5-id-segment-identity-at-as`, which is on neither origin nor this checkout: either work unpushed on another machine, or a stale claim. Whoever starts move 5 settles which first.
3. Move 16 (new): runs once move 15 merges, beside lane A.

No recurrence promotes an issue: no failure an open issue names has happened again since the last pass.

### Lanes the pass makes

`LANES-NEW: CLASH 15 16: inst/extdata/subbasin_data.rds, vignettes/subbasin-query.Rmd`. Move 16 waits on move 15, an open move already above it, and the wait is on paper only (PR #377 edits neither file). No existing row's `waits on` changes.

### The umbrella, as step 7 files it

Title: `Backlog move 16: the subbasin-query bundle on the synced habitat rules`

Body (the `#<umbrella>` cells in the file take its number once filed):

> **If we do it:** the `subbasin-query` vignette shows the coho habitat `frs_habitat()` gives on the rules fresh bundles now. **If we never do:** it keeps showing what the rules fresh bundled up to 0.60.1 gave, and says so.
>
> This is move 16 of `planning/backlog.md` (#378); start it with `/planning-init <this issue>`.
>
> When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move 16, and places it nowhere in `planning/backlog.md`: the next `/backlog-sweep` reads it as unplaced, and folds it into a move other than this one.
>
> ## Batch 18: the subbasin-query bundle on the synced habitat rules
>
> **Why here:** the `subbasin-query` half of batch 17, split from move 15 because no database reachable when that build ran held the road, forest service road and railway layers `data-raw/vignette_subbasin_query.R` reads from its `LAYERS_PG*` database. A lookup on 2026-12-14 found a reachable database holding all three, with rows and every column the script reads, and the FWA stream network, so the rebuild can run once the owner names the database to use. One rerun of the script, checked by one re-knit.
>
> **Touches:** `inst/extdata/subbasin_data.rds`, `vignettes/subbasin-query.Rmd`.
>
> **Decided at the gate:** which database supplies the three layers (the one the 2026-12-14 lookup found, or another the owner names): the owner's answer is written here before the build. #376's body carries the plan: no script edit (move 15 measured 10 lake-only segments in this area, so the "Lake rearing" class stays), and the vignette says what move 15 measured here (the 10 km spawning check loses nothing; a segment both rearing and lake rearing is counted and drawn once, as rearing). #372 is a member too: PR #377 rebuilds its `fwa-network-query` half and leaves it open for this piece, so this move's pull request closes it. The build needs that database reachable, as `LAYERS_PG*`, and checks it still holds all four tables before the rerun. Waits on move 15, which lists the same two files. Output from before moves 5, 8 and 10 is accepted. The NEWS line is left to `/gh-pr-merge`.
>
> **Done when:** the bundle is rebuilt on the bundled rules, a second run of the script leaves git clean, the vignette knits, says its bundle is classified on the rules fresh bundles with no version qualifier, and its prose reads true against the bundle.
>
> | issue | title |
> |---|---|
> | #376 | Rebuild the subbasin-query bundle on the synced habitat rules (backlog move 15) |
> | #372 | Rebuild the fwa-network-query and subbasin-query bundles on the synced habitat rules |

### What the file gains

- A `**Verified:** 2026-12-14 against 30 open issues` paragraph after the 2026-12-13 one, naming what was read (#376 and its comments, PR #377's branch and archived findings, the lookup of the three layers, link's open work on the habitat rules: none changing the default rules, the fwapg checks move 13 and the #265 single wait on: both still open) and this sweep's issue.
- A Moves row: `| - [ ] 16 | #<umbrella> | 18: the subbasin-query bundle on the synced habitat rules (2 issues) | open | B | 15 | sonnet |`.
- An `## Order` row 18 (`#376, #372`, 2 issues, gate: which database supplies the three layers, headless `—`).
- A `### 18.` section with its carry line, its Touches line and the batch's text, as in the draft this plan was checked from.

### Placed count

30 frozen: 16 batch members (#372 in two batches) and 7 move umbrellas (#322, #325, #355, #357, #358, #370, #374), 2 singles (#265, #41), 4 on tracks (#65, #167 and #275 on speed, #288 on package boundaries), 0 closed, 0 transferred, and #378, this sweep, exempt. No issue was left open in a ticked batch.

public repo: the file and the umbrella bodies will be scanned before writing (the draft and the umbrella above already scan clean).

## Open decisions

1. Which database supplies `data-raw/vignette_subbasin_query.R`'s road, forest service road and railway layers (its `LAYERS_PG*` database) for batch 18's rebuild, a public bundle?
   a. The one this sweep's lookup found on 2026-12-14, which holds all three with rows and every column the script reads, and the FWA network (recommended). The build session's notes name it privately, and the public text says only "the database the owner named".
   b. Another the owner names.
   c. Neither now: move 16 is written `**waiting**` on the owner naming one.

## Phase 1: Write the pass

- [ ] `/backlog-sweep` step 0 again (`NWO`, `VIS`, `T`); write `findings.md`'s `## Frozen set` to `$GD/backlog_frozen.txt` every time, replacing whatever file is there, and refuse when that section is missing or empty
- [ ] Read the owner's answers first, in the issue body's last `### Answered at the plan gate` subsection; write decision 1's answer into the move 16 umbrella draft's "Decided at the gate" (in words, no connection detail) and batch 18's text, and on answer c set move 16's state to `**waiting** on the owner naming the database for the subbasin script's road layers`
- [ ] `/backlog-sweep` step 5 (re-list against the frozen set, apply any `GO-CLOSED`, `GO-NEW` or `GO-MERGED` as step 5 says, append the pass to `planning/backlog.md` as "What the file gains" above, the coverage check with `SWEEP_ISSUE=378`), then step 6 (draft `umbrella_16.md` under the git dir after the go stamp, `UMBRELLAS=1`, and the scan)
- [ ] Step 7: file the move 16 umbrella from its draft, write its number into the Moves row, the `## Order` row and the batch 18 carry line, run the tick check, the lanes check and the model check; then `command grep -n 9016 planning/backlog.md` must print nothing (the draft's stand-in umbrella number, which `backlog_moves.sh` accepts). No closure to comment on
- [ ] If PR #377 merged after this branch was cut, `git merge origin/main` (not a rebase), keeping `main`'s tick of move 15 and adding move 16's row below it; rerun the tick and lanes checks
- [ ] Step 8 on this branch, never the default branch: `prwaits`/`unwait`, commit `Backlog pass: 1 move, 1 batch, 0 closures (#378)`, push the branch

## Phase 2: Review and PR

- [ ] `/code-check` after the last edit to `planning/backlog.md`
- [ ] `/planning-archive`, then `/gh-pr-push`, the PR body carrying `Closes #378`, outside any code span

## Validation

- [ ] Tests pass (no code changes: `planning/` only)
- [ ] `/code-check` clean (once over the branch with `/code-check branch`)
- [ ] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion

How each change is proved: step 5's coverage check (every frozen issue placed, #378 exempt); step 6's scan of the file and the umbrella (clean); step 7's tick check (every open move ticks cleanly on a copy), `lanes` (move 16 clashes with move 15 only, and waits on it), and the model check; `members_check.sh --list` reads #376 and #372 under batch 18 from the umbrella body.
