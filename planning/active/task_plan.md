# Task: Backlog sweep 2026-12-05 (#369)

**If we do it:** this repo's `planning/backlog.md` places every open issue in a move again, so the next move can be started. **If we never do:** the issues filed since the last sweep stay in no move, and nothing starts them.

A backlog sweep run as planned work: this plan is the sweep's report (`/backlog-sweep` steps 0 to 4). The owner's yes to it is the go; a no closes this issue with the owner's words as its comment.

Sweep: 1 moves, 1 batches, 0 closures, 30/30 placed

## Decided at the gate

No plan gate in this pane: a coordinator dispatched this park, and the coordinator's plan gate puts this report to the owner. These were decided while planning, as mechanism:

- **#362 joins batch 11 in move 10 (#355), as a fifth member, not a batch of its own.** It is the same `frs_classify()` call as #330 (`frs_habitat_species()`'s `<sp>_lake_rearing`, `R/frs_habitat.R`), the same new test in `tests/testthat/test-frs_habitat.R` covers both, and its own body says one change can close both. It was found while move 11 was built, and move 11 is done, so the rule that sends a split issue to a move other than its source is met.
- **#365 gets a new move 14 (batch 16), not a third batch in move 10.** Move 10 fits it by files (`R/frs_habitat.R`, `R/utils.R`, `man/frs_habitat_connect.Rd`) but shares no cost with it: batch 11 and 15 fix defects, #365 designs an API, and the link check that would have been the shared cost is now the `link-tests` workflow on every pull request. Folding it in would grow move 10's PR by an export decision its owner has not asked for there. It was split from move 9 (#354), which is done.
- **Move 14 runs in lane A and waits on moves 5, 8, 10 and 12.** `lanes` over the draft pairs it with each (below). Nothing in #365 is a defect, so each open move keeps its place and move 14 runs last.
- **Move 14's model is `opus`**, the rubric's "multi-file code with real design choices" clause: four functions, `NAMESPACE`, `man/`, `_pkgdown.yml` and the contract test, with one design decision (which to export, under what name). Not `fable`: link's side is link's own issue.
- **Batch 16's Touches names three planned `man/` files** (`man/frs_habitat_models.Rd`, `man/frs_near_river_specs.Rd`, `man/frs_sql_num.Rd`), the plan free to rename them to whatever the gate names the exports; `lanes` reads only backticked paths.
- **Move 14's umbrella carries no label**, as move 9's carries none.
- **Batch 16's exports are new functions beside the internals** (review finding 3): each internal keeps its name, formals and callers in `R/`, so no other `R/` file moves and the contract test passes unchanged. Renaming `.frs_sql_num()` alone would reach ten more `R/` files.
- **The exports' formals are pinned in a test of their own, never in `frs_link_internals`** (finding 4): `.github/scripts/link_tests.R` compares that list entry by entry with link's, so the PR that added an export there would fail the internals check.
- **Move 14's build files two issues itself** (finding 6): link's side in link (drop each internal from its list at a `fresh (>=)` floor), and a fresh issue naming move 14 to retire the internals once that floor is released, placed nowhere in the file. Filing issues in our own repos is inside the build's mandate, so this is mechanism, not a gate.
- **Batch 16 gains a Done when** (finding 7), in the file and the umbrella.
- **Batch 11's Touches gains `R/frs_habitat_predicates.R`** (finding 5): #362's area join may reuse `build_wb_pred()`, nested in `frs_habitat_predicates()`. Its only new pair is with move 14, which already waits on move 10.
- **#355's body is edited, not refiled:** its opening line's reservoir clause, batch 11's **Why here** and **Touches** (`R/frs_habitat_predicates.R`), its #330 gate bullet (now #330 and #362 together) and a #362 row in batch 11's members table. Its title is unchanged. Both bodies are public text, so step 6's scan reads them: they are drafted as `$GD/umbrella_355.md` and `$GD/umbrella_move14.md`, and `UMBRELLAS=2` counts them, though step 7 edits #355 rather than filing it.
- **The Plan review ran before this baseline**, and its corrections are folded in (`review-plan.md`).

## The report

### Proposed closures

None. Nothing in the frozen set is done, superseded or of no consequence by a measurement taken this pass. The singles still waiting on the owner's word stay as they are: #105 (keep, or close on the owner's word) and #246 (close, or build option 2). #41 stays: the spyda repository still does not exist.

### The moves and their batches

One new move and one fold. Every other move is unchanged: move 13 still waits on fwapg's fix to the lut's fallback predicate, and the #265 single on fwapg's decision on the default downstream walk, both still open there.

- **Move 10 (#355), lane A, waits on moves 5 and 9, model `opus` (unchanged):** batch 11 gains **#362**; batch 15 (#353) is unchanged.
  - **The defect:** `frs_habitat_species()`'s `<sp>_lake_rearing` tests channel width on lake segments with no area floor, while `frs_habitat()`'s lake rearing is membership in a lake or reservoir of at least the L rule's `lake_ha_min` and nothing else. When move 11 moved the `habitat-pipeline` walkthrough to the rules, its coho lake rearing on the Byman-Ailport subbasin went from 13.3 km to 37.4 km, a gap #330's reservoirs and #362's rule make together.
  - **Why here:** the same call as #330 (lakes only, no reservoirs), so one change closes both and one new test covers both; no test calls `frs_habitat_species()` today.
  - **Gate (batch 11's #330 bullet, rewritten):** #330 and #362 together: the wide path reads its tables through `.frs_waterbody_tables("L")` and its floor through `.frs_rule_ha_min()` and drops the channel-width test, reusing `build_wb_pred()`'s area join or writing it inline (which also makes `CLAUDE.md`'s sentence on #330 false), or its roxygen says it is frozen at the old rule.
  - **link:** no link code calls `frs_habitat_species()` (org code search), so neither option changes a link run. No link open issue or PR matches `lake_rearing`.
  - **Touches:** gains `R/frs_habitat_predicates.R`.
  - **headless:** `—`, since the batch has a gate.
- **Move 14 (new umbrella), lane A, waits on moves 5, 8, 10 and 12, model `opus`:** batch 16, **an exported API for the internals link calls: #365**.
  - **What it does:** link reaches four fresh internals through `getFromNamespace()`: `.frs_run_connectivity()` (`R/frs_habitat.R`), `.frs_habitat_models()` and `.frs_sql_num()` (`R/utils.R`), and `.frs_near_river_specs()` (`R/frs_habitat_predicates.R`). Move 9 pinned them (`tests/testthat/link_internals.R`, `test-link_contract.R`, the `link-tests` workflow); this is #329's second part. Each export is a new function beside its internal, which keeps its name, formals and callers, so the contract test and the workflow keep passing through the change. The exports' formals are pinned in their own test, never in `frs_link_internals`. The build files link's side in link and a fresh issue to retire the internals once link's floor is released.
  - **Touches:** `R/frs_habitat.R`, `R/frs_habitat_predicates.R`, `R/utils.R`, `NAMESPACE`, `_pkgdown.yml`, `man/frs_habitat_connect.Rd`, a new `man/frs_habitat_models.Rd`, a new `man/frs_near_river_specs.Rd`, a new `man/frs_sql_num.Rd`, `tests/testthat/link_internals.R`, `tests/testthat/test-link_contract.R`, `NEWS.md`, `CLAUDE.md`.
  - **Gate:** which of the four become exports as they are, which get an `frs_` equivalent (and its name), and which link copies instead (`.frs_run_connectivity()` already has `frs_habitat_connect()`; `.frs_sql_num()` is a SQL formatting helper).
  - **Done when:** each of the four is exported, has an exported `frs_` equivalent, or is named for link to copy; `test-link_contract.R` passes unchanged; the link issue and the retirement issue are filed and linked from #365.
  - **link:** no link open issue or PR names this work.
  - **headless:** `—`, since the batch has a gate.

### Ranked top three

1. **Move 5 (#322), its second PR** (in flight: claimed, first PR merged as PR #360). Moves 8, 10, 12 and now 14 wait on it.
2. **Move 10 (#355).** The recurrence rule promotes it: `frs_habitat_species()`'s lake rearing has drifted from the rules a second time (#330's reservoirs, now #362's rule), and three of its members reach code link calls.
3. **Move 8 (#325), gradient breaks.** Next in lane A once moves 5 and 10 are ticked.

### Lanes

`lanes` over the draft prints four `LANES-NEW` lines, all pairing the new move 14 with an open one: `CLASH 5 14` (`R/utils.R`, `CLAUDE.md`), `CLASH 8 14` (`CLAUDE.md`, `_pkgdown.yml`), `CLASH 10 14` (`R/frs_habitat.R`, `R/frs_habitat_predicates.R`, `R/utils.R`, `man/frs_habitat_connect.Rd`, `NEWS.md`, `CLAUDE.md`), `CLASH 12 14` (`CLAUDE.md`). In each, the open move keeps its place and move 14 waits on it. No existing row's `waits on` changes, no older Touches line is narrowed, and nothing prints `UNKNOWN`. Move 14 is free beside move 13 (lane D).

### Research issues

None: `research_check.sh` flagged no file.

### Umbrellas

- **#355, edited:** the full body is in `findings.md`, "Umbrella #355: the edited body". Title unchanged.
- **Move 14, new:** title `Backlog move 14: an exported API for the internals link calls`, full body in `findings.md`, "Umbrella for move 14: title and body".

### Placed count

All 30 of the frozen set are placed:

- 14 in batches: #300; #85, #257; #352, #349, #330, #362, #351, #353; #334, #336; #335, #304; #365.
- 5 singles: #105, #246, #265, #44, #41.
- 5 on tracks: speed carries #65, #167, #199 and #275; package boundaries carries #288.
- 5 move umbrellas: #322, #325, #355, #357, #358.
- This sweep's own issue: #369, on the `**Verified:**` line.

None was closed or transferred. #304 is also named in ticked batch 7, but open batch 14 is what places it. Batch 2's Order row and move 5's row still count #218, which PR #360 closed; left for move 5's merge to tick, as the last pass left it.

public repo: the file and the umbrella bodies will be scanned before writing.

## Phase 1: Write the pass and check it (`/backlog-sweep` steps 0, 5 and 6)

- [x] `/backlog-sweep` step 0 again (`NWO`, `VIS`, `T`). Write `findings.md`'s `## Frozen set` to `$GD/backlog_frozen.txt` every time, replacing whatever file is there; refuse when that section is missing or empty.
- [x] Step 5: the re-list against the frozen set, applying each `GO-CLOSED` / `GO-NEW` / `GO-MERGED` as that step says. Then apply `findings.md`'s `## Backlog edits` diff to `planning/backlog.md` (the new `**Verified:**` line, move 10's and move 14's rows, the lanes sentence, Order rows 11 and 16, batch 11's Touches line and paragraph, the `### 16.` section), `#9001` standing for move 14's umbrella until step 7, and pass the coverage check with `SWEEP_ISSUE=369`.
- [x] Step 6: draft #355's edited body and move 14's body from `findings.md` to `$GD/umbrella_355.md` and `$GD/umbrella_move14.md` after the go stamp, set `UMBRELLAS=2`, then the scan over `planning/backlog.md` and both drafts.

## Phase 2: The umbrellas (`/backlog-sweep` step 7)

- [x] File move 14's umbrella from the scanned draft (`gh issue create --body-file`), and edit #355's body to its scanned draft (`gh issue edit 355 --body-file`). Check `members_check.sh --list` on each: #365 under 16; #352, #349, #330, #362, #351 under 11 and #353 under 15.
- [x] Write the new umbrella's number into `planning/backlog.md` in place of `#9001` (move 14's row, Order row 16, batch 16's carry line), and prove it with `grep -c 9001 planning/backlog.md` printing 0.
- [x] Step 7's file checks: the tick check on a copy, `lanes` (expect the four `CLASH … 14` pairs above and no new pair), and the model read. Fix the file before step 8.
- [x] No closure to comment.

## Phase 3: Commit, review, PR (`/backlog-sweep` step 8)

- [x] Step 8's `prwaits` / `unwait` block (no row waits on a PR today, so it should print nothing).
- [x] Commit `planning/backlog.md` on this branch, never the default branch ("Backlog pass: 1 move, 1 batch, 0 closures").
- [x] `/code-check branch` over `origin/main...HEAD`, after the last edit to `planning/backlog.md`; its fixes land as follow-up commits.
- [ ] `/planning-archive`, then `/gh-pr-push`, the PR body carrying `Closes #369` outside any code span (there are no agreed closures to add).

## Validation

- [x] Coverage check: all 30 frozen issues placed (#369 exempt)
- [x] Public scan clean over `planning/backlog.md`, `umbrella_355.md` and `umbrella_move14.md`
- [x] Every open move ticks cleanly on a copy
- [x] `/code-check` clean (once over the branch)
- [x] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion

How each change is proved:

- The coverage check proves placement.
- `lanes` and the tick check prove the file still parses and that the only new pairs are move 14's.
- `members_check.sh --list` proves each umbrella body lists its members under the right batch.
- The public scan proves the public text names nothing private.
