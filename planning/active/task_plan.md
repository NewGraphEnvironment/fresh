# Task: Backlog sweep 2026-11-28 (#338)

**If we do it:** this repo's `planning/backlog.md` places every open issue in a move again, so the next move can be started. **If we never do:** the issues filed since the last sweep stay in no move, and nothing starts them.

A backlog sweep, run as planned work. This plan is the sweep's report (`/backlog-sweep` steps 0 to 4). The owner's yes to it is the go; the build then writes `planning/backlog.md`, files the umbrella issues and opens one pull request that closes this issue when it merges.

Sweep: 5 moves, 5 batches, 0 closures, 32/32 placed

## Decided at the gate

No plan gate in this pane: a `/coordinator` dispatched this session (`GATE=coordinator`), so the plan is parked for the owner, whose yes is the go. A Plan review ran before the park (`review-plan.md`). It raised no blocker, and its corrections are folded in below. Decided in the plan, as mechanism:

- **The draft travels as a patch.** `planning/active/backlog_draft.patch` is the whole change to `planning/backlog.md` against `main` at 70ac023. It reproduces the draft byte for byte and passes `git apply --check`, so a session on the other Mac writes exactly what this report shows.
- **Move 5's `data-raw/` is narrowed** to its orphan audit: a new `data-raw/id_segment_audit_300.R`, or the existing `data-raw/habitat_audit_293.R` extended. As a whole directory it clashed with moves 11 and 13, which edit other `data-raw/` files. #322's body still says `data-raw/`, so the build comments on #322 to say so; move 5's session may rename the script.
- **The link guard does not edit `CLAUDE.md`.** Its line 28 already names #328 and #329 as the automation, and stays true once they ship. So move 9, the top-ranked move, is free now, in a lane of its own (C).
- **#329's export option is filed as its own issue if wanted.** It edits `R/`, `NAMESPACE`, `man/` and `_pkgdown.yml` (move 8's), which the guard's Touches do not cover.
- **`CLAUDE.md` clashes are settled by the default.** Move 12 waits on moves 5 and 8 (the owner kept that order at the gate). Move 10 waits on move 5 for `R/utils.R`, `R/frs_habitat_classify.R`, `R/frs_habitat_overlay.R` and `CLAUDE.md`, and on move 9 for the link check. Code-check round 1 (2026-12-04) found move 10 edits `CLAUDE.md` too (#330's sentence), so moves 8 and 12 also wait on move 10, which ranks above both: move 8's row gains `10`, a row the owner already had.
- **Moves 12 and 13 share one machine's `docker/` stack.** Move 12's scratch build is a second instance set up exactly as `docker/README.md`'s "A second instance" does, with every variable it exports (its own compose project and image among them), said in its batch. Without its own project, compose recreates the existing database's container (code-check round 2).
- **Move 13's state cell describes its check in words:** fwapg's lut fallback fix, the one #304 names, merged to fwapg's `newgraph` branch. Neither the file nor these notes carry another repo's issue number.
- **The `## Order` table gains the `headless` column.** Every row reads `—`, since every batch has a gate.
- **The header's split paragraph takes the current wording:** a split recorded in a `**Verified:**` paragraph, a state cell, a carry line or a gate cell is provenance, and still reads as unplaced.

- **The owner's answers to the plan's open decisions** (#338's body, "Answered at the plan gate, 2026-12-03"), each the default:
  1. #105 and #246: keep both as singles; no closures this pass.
  2. Order of moves 8 and 12: move 12 waits on move 8.
  3. Move 13: wait for fwapg's lut fix.
  4. `frs_db_conn()`'s example: kept in move 11.

## Report

### Proposed closures

None to make. #258 (a measure tolerance on classify) was closed at 21:37Z on 2026-12-03, before the frozen re-list, as no longer wanted. The owner had decided at move 6's plan gate to build nothing. The file records it under `## Closed and transferred`. The owner kept the singles #105 and #246 at the gate.

### Moves and batches

Five new moves, one batch each. Every model is `opus`: each is multi-file work with a real design choice, and none has a hard plan with a routine build.

**Move 9, batch 10: link guard** (#329, #328). Lane C; free now.
- #329: a test pins the formals of the four fresh internals link reaches through `getFromNamespace()`: `.frs_run_connectivity()`, `.frs_habitat_models()`, `.frs_near_river_specs()`, `.frs_sql_num()`. Read today in link's `origin/main`, the list is still those four, and link's half of the contract has shipped.
- #328: a pull-request workflow runs link's suite against the branch's fresh and against `main`, and fails only on a test that passes on `main` and fails on the branch.
- Why here: one oracle, link's own suite and its internals list. It automates the check this repo's `CLAUDE.md` asks of every merge.
- Gate: the workflow lives in this repo or in the shared workflows repo; #329's export part as its own issue, or not.
- Touches: a new `tests/testthat/test-link_contract.R`, a new `.github/workflows/link-tests.yaml`.

**Move 10, batch 11: connectivity step and parameter reads** (#352, #349, #330, #351). Lane A; waits on 5 and 9.
- #352: the first `requires_connected` spawn rule decides the check for all of a species' spawning (`R/frs_habitat.R:1439-1452`), and the waterbody arm ignores the named target.
- #349: a blank `cluster_direction` reads as `""`, so the fallbacks at `R/frs_habitat.R:1424` and `:1496` never fire and `frs_cluster()` stops.
- #330: `frs_habitat_species()` still reads `fwa_lakes_poly` alone (`R/frs_habitat.R:1232`).
- #351: `R/frs_habitat_overlay.R:24`, `man/frs_habitat_overlay.Rd:99` and `NEWS.md:624` say "whitespace insensitive"; `.frs_truthy_sql()` is `lower(trim(x::text))`.
- Why here: #352, #349 and #351 came from #323's review and reach code link calls, so one before/after of link's suite and #323's SQL baseline cover #349 and #351; #352's per-rule option changes the waterbody arm SK and KO take, which neither reaches (the baseline's connectivity record runs CO and BT), so it needs a test on that arm (code-check round 4). #330 came from #319's review; it shares `R/frs_habitat.R`, and no test calls `frs_habitat_species()` today, so its reservoirs option needs a new test (code-check round 3).
- Gate: #352 one target per species (the loader refuses a second target or distance; SK and KO each carry two rules with the same one in the bundled rules, which link also ships) or a check per rule; #351 correct the docs, or widen the test, which changes which rows count; #330 read reservoirs, or freeze the wide path; #349 `""` as missing at the two reads, or `na.strings` at every read site in `R/`, roxygen examples included; the habitat vignette and its data script read the file for `access_gradient_max` alone and need no change (code-check round 2).
- In flight elsewhere: link is opting its overlay call into fresh's range rules (search `repo:NewGraphEnvironment/link is:open range_mode`); a wider #351 test would change rows under it.

**Move 11, batch 12: vignettes on fresh's own outputs** (#345, #340, #346, #341, #342). Lane B; free now.
- #345: two vignettes read coho habitat from `bcfishpass`, and two read crossings or falls. The habitat vignette's data script also reads crossings.
- #340: one machine's tunnel and port in four `data-raw/` scripts and three vignette files (both `.Rmd.orig` files and the knitted `subbasin-query.Rmd`). `frs_db_conn()`'s published example (`R/frs_db_conn.R:89`) passes the same port, so it is folded in, as the owner kept at the gate.
- #346: `references.bib` cites the stream network, lakes and wetlands only.
- #341: `vignettes/habitat-pipeline.Rmd:180` says lake rearing uses channel width; `R/frs_channel_width.R:75-80` overstates the group-max recipe.
- #342: `.Rbuildignore` does not exclude the two `.Rmd.orig` files.
- Why here: one regeneration of the vignette data and one re-knit of every vignette verify all five. #345's choice decides what #340's headers say. A re-knit shows output from before moves 5, 8 and 10, which is accepted.
- Gate: #345 read fresh's persisted outputs, or run fresh's classification with the bundled `falls.csv` and `crossings.csv`; #342 ship the sources, or exclude them.

**Move 12, batch 13: local database build checks** (#334, #336). Lane A; waits on 5, 8 and 10 (all edit `CLAUDE.md`; 10 added by code-check round 1).
- #334: `docker/load.sh` stage 4 still runs `make all` (line 150), and bcfishobs has no Makefile.
- #336: the gate keys both behaviours on `include_disconnected` (`tests/testthat/helper-db.R:76`, `test-frs_fwapg_gate.R:135`, `test-frs_migration_trial.R:304`). `CLAUDE.md:251`'s trial example names the migration that carries only the watershed fix.
- Why here: one scratch fwapg built from `docker/` with `--bcfishobs`, set up as `docker/README.md`'s second instance, verifies the loader and runs the gate under `FRESH_FWAPG_CURRENT=true`.
- Gate: #336 key each test on its own behaviour, point the trial example at the rework's branch, or carry the rework onto the fwapg branch the loader builds (fwapg fork work); #334 call `process.sh` and stop it before it publishes, or repeat its two load steps.

**Move 13, batch 14: move an existing local fwapg, and rebuild the lut** (#335, #304). Lane D; **waiting** on fwapg's lut fallback fix merged to its `newgraph` branch.
- #304 was left open in move 7's ticked batch. It was reopened after an accidental close, and the fix is fwapg's, open there.
- #335's last step is the same lut rebuild, so one before/after of link's outputs covers both: one window, link runs stopped, a new `data-raw/fwapg_move_335.R` recording the before and after.
- #304's third ask (list other derived tables built under GEOS 3.9.0) is read against its later measurement: the miss is the architecture, and only the lut uses a spatial predicate in fwapg's load.
- Gate: a change to the owner's machine and its database; whether to bring its fwapg functions current in the same window; re-publishing the lut's Parquet copy.
- In flight elsewhere: fwapg also has a larger lut gap open (segments with no lookup row), which the same rebuild would pick up if it lands first.

The existing moves stay as they are, except move 5's narrowed Touches. Move 5 is being planned in its own session now (claimed 21:32Z).

### Ranked top three

1. **Move 9, link guard.** It is free now. Until it ships, every merge pays a by-hand run of link's suite, and an internal's signature change reaches link unseen.
2. **Move 11, vignettes.** It is free now. #340 removes one machine's connection details from a public repo's scripts, vignettes and one example, and #345 makes the vignettes show fresh's own output.
3. **Move 10, connectivity step and parameter reads.** #349 stops a run on a valid-looking parameter row, and #352 and #351 misreport what link-facing code does.

No recurrence promotes anything this pass.

### Lanes the pass makes

`lanes` on the draft printed four `CLASH` pairs, each with a wait; code-check round 1 added two more, 8/10 and 10/12:
- 5/8 (existing).
- 5/10 (`R/utils.R`, `R/frs_habitat_classify.R`, `R/frs_habitat_overlay.R`): 10 waits on 5.
- 5/12 and 8/12 (`CLAUDE.md`): 12 waits on both.
- 8/10 and 10/12 (`CLAUDE.md`, added by code-check round 1): 8 and 12 wait on 10.

Move 8's existing row gains `10` in `waits on` (code-check round 1); no other existing row's changes. Move 5's `data-raw/` directory clashes with 11 and 13 are gone after the narrowing. Free now: move 5 (lane A, in its own session), move 9 (lane C) and move 11 (lane B).

### Placed count

All 32 frozen issues are placed:
- 19 in batches: move 5 #218, #300; move 8 #85, #257; and the 15 above.
- 2 move umbrellas: #322, #325.
- 5 singles: #105, #246, #265, #44, #41.
- 5 on tracks: #65, #167, #199, #275 (speed) and #288 (package boundaries).
- 1 sweep issue: #338, on the `**Verified:**` line.

#304 was left open in a ticked batch (move 7) and is placed this pass in batch 14. #258 was closed before the re-list.

public repo: the file and the umbrella bodies will be scanned before writing. The draft and these notes already scan clean (`public_leak_scan`, 2026-12-03).

Umbrella titles and bodies: `findings.md`, `## Umbrella drafts`.

## Phase 1: Write the pass

- [x] `git fetch` and `git merge origin/main`: the branch is off 70ac023, and a move that merges first ticks `planning/backlog.md` on `main`. Then `git apply --check planning/active/backlog_draft.patch`. If move 5 is ticked by then, drop the patch's hunk that narrows its Touches and redo the lanes check below.
- [x] `/backlog-sweep` step 0 again (`NWO`, `VIS`, `T`). Write `findings.md`'s `## Frozen set` to `$GD/backlog_frozen.txt` every time, replacing whatever file is there, and refuse when that section is missing or empty.
- [x] `/backlog-sweep` step 5's re-list against the frozen set, and its go stamp. Note each `GO-CLOSED` (placed under Closed after the apply) and each `GO-NEW` (left for the next pass).
- [x] Apply this plan's draft (`git apply planning/active/backlog_draft.patch`), then each `GO-CLOSED` and any change the owner's answers make. Run step 5's coverage check with `SWEEP_ISSUE=338`.
- [x] `/backlog-sweep` step 6: draft the five umbrella bodies from `findings.md` to `$GD/umbrella_<n>.md` after the go stamp, with `UMBRELLAS=5`. Then run the public scan over `planning/backlog.md` and every draft.

## Phase 2: File and record

- [x] Step 7: file the five umbrellas through `--body-file`, titles and bodies as in `findings.md`. Replace the stand-ins #9001-#9005 in `planning/backlog.md` with the filed numbers (Moves row, Order row and carry line, three each).
- [x] Step 7: comment on #322 that the sweep narrowed its batch's `data-raw/` Touches to the orphan audit, naming the two paths.
- [x] Step 7: run the tick check on a copy, then `lanes` again. Expect the pairs above (5/8, 5/10, 5/12, 8/12, and after code-check round 1 8/10 and 10/12), each with its wait, and no `UNKNOWN`. Then the model check.
- [x] Step 7: for each closure the owner agreed at the gate (none this pass), scan its reason with `public_leak_scan`, then post it as a comment on the issue without closing it.
- [x] `/code-check` on the staged `planning/backlog.md`, before the commit.
- [x] Step 8 on this branch, never on `main`: open any move whose PR has merged, then commit `planning/backlog.md` (`Backlog pass: 5 moves, 5 batches, <c> closures`) and push the branch.

## Phase 3: PR

- [ ] `/planning-archive`, then `/gh-pr-push`. The PR body carries `Closes #338`, and `Closes #<N>` for each agreed closure, outside any code span.

## Validation

- [x] Tests pass (nothing in `R/` or `tests/` changes; `planning/` is in `.Rbuildignore`)
- [x] `/code-check` clean (once over the branch with `/code-check branch`)
- [ ] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion

Verification:
- `backlog_moves.sh unplaced` over the frozen set prints only #338.
- `lanes` prints no `CLASH` pair without a `waits on`, and no `UNKNOWN`.
- `tick` passes on a copy for every open move.
- `public_leak_scan` is clean on the file, every umbrella draft and every closure comment.
- `list` reads 13 moves: 1, 2, 3, 4, 6 and 7 `done`; 5 and 8 to 12 `open`; 13 `waiting`.
