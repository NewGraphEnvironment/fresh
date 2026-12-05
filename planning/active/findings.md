# Findings — Backlog sweep 2026-12-05 (#369)

## Issue context

**If we do it:** this repo's `planning/backlog.md` places every open issue in a move again, so the next move can be started. **If we never do:** the issues filed since the last sweep stay in no move, and nothing starts them.

A backlog sweep, run as planned work (`/backlog-sweep`, "At scale the sweep is planned work"). Its plan session runs the sweep's steps 0 to 4 and parks the report as its plan. The report goes to the owner, whose yes is the go. The build then writes `planning/backlog.md`, files the umbrella issues, comments each agreed closure's reason, and opens one pull request that closes this issue and the agreed closures when it merges. A no closes this issue, with the owner's words as its comment, and the next sweep reads them.

Start it with `/planning-init <this issue> park review`.

## Frozen set

#41
#44
#65
#85
#105
#167
#199
#246
#257
#265
#275
#288
#300
#304
#322
#325
#330
#334
#335
#336
#349
#351
#352
#353
#355
#357
#358
#362
#365
#369

## Measurements this pass took (2026-12-05, `origin/main` at 777c0f7, v0.60.1)

- **Unplaced:** `backlog_moves.sh unplaced` over the 30 open issues named #362, #365 and this sweep's own #369. Nothing else is unplaced.
- **#362's premise holds:** `frs_habitat_species()` classifies `<sp>_lake_rearing` with `ranges = list(channel_width = params_sp$ranges$rear$channel_width)` and `waterbody_key IN (SELECT waterbody_key FROM whse_basemapping.fwa_lakes_poly)` (`R/frs_habitat.R`, the `frs_classify()` call after `_rearing`): a channel-width test, lakes only, no area floor. No test calls `frs_habitat_species()` (`grep` over `tests/testthat/`: only a comment in `helper-test_names.R`). No repo in the org outside fresh calls it (org code search).
- **#365's premise holds:** the four internals are defined at `R/frs_habitat.R` (`.frs_run_connectivity`), `R/utils.R` (`.frs_sql_num`, `.frs_habitat_models`) and `R/frs_habitat_predicates.R` (`.frs_near_river_specs`), and `tests/testthat/link_internals.R` lists the same four with their formals. link's `getFromNamespace()` calls in its `R/` are in `lnk_config.R`, `lnk_discharge.R`, `lnk_persist_write.R` and `lnk_pipeline_connect.R` (org code search, link's default branch), plus its preflight's list. `frs_habitat_connect()` is exported (`NAMESPACE`).
- **link's open work:** no open issue or pull request in link matches `getFromNamespace`, `fresh internals` or `lake_rearing`.
- **Outside waits, unchanged:** fwapg's decision on the default downstream walk (the #265 single) and fwapg's fix to the lut's fallback predicate (move 13) are both still open there.
- **In flight here:** move 5 (#322) is claimed for its branch; its first PR (#360) merged and its second is to come. One open PR, #348, the bot's weekly sync of the sample habitat rules from link, which edits `inst/extdata/parameters_habitat_rules.yaml` only: no batch's Touches names that file, so it clashes with no move (noted for batch 11's #352 gate, which reads that file's SK and KO rules).
- **#41:** the spyda repository still does not exist (GitHub 404), so the single stays.
- **research/:** `research_check.sh` flagged no file.
- **Lanes over the draft:** four new pairs, all with move 14: `CLASH 5 14` (`R/utils.R`, `CLAUDE.md`), `CLASH 8 14` (`CLAUDE.md`, `_pkgdown.yml`), `CLASH 10 14` (`R/frs_habitat.R`, `R/frs_habitat_predicates.R`, `R/utils.R`, `man/frs_habitat_connect.Rd`, `NEWS.md`, `CLAUDE.md`), `CLASH 12 14` (`CLAUDE.md`). Move 14 waits on all four; no existing row's `waits on` changes; no `UNKNOWN`.
- **Coverage over the draft:** `backlog_moves.sh unplaced` against the frozen set prints only #369, exempt as the sweep's own issue.
- **Public scan (pre-check):** `public_leak_scan` over the draft, #355's edited body and the new umbrella body: clean.
- **Plan review (2026-12-05):** ten findings, no blocker; corrections folded in (`review-plan.md`). Probed: `.github/scripts/link_tests.R` compares `frs_link_internals` entry by entry with link's list; `build_wb_pred()` is nested in `frs_habitat_predicates()` (`R/frs_habitat_predicates.R`); `.frs_rule_ha_min()` and `.frs_waterbody_tables()` are in `R/utils.R`; the 13.3 km and 37.4 km are the walkthrough's coho lake rearing before and after move 11 (its archive's findings), under reservoirs, the floor and no channel width together.
- **Member lists probed:** `members_check.sh --list` reads #355's edited body as #352, #349, #330, #362, #351 under 11 and #353 under 15, and the new umbrella's body as #365 under 16.

## Backlog edits

The draft step 4 ran `lanes` over, as a diff against `planning/backlog.md` at 777c0f7. The build applies it, with `#9001` replaced by the umbrella number step 7 files.

```diff
--- a/planning/backlog.md
+++ b/planning/backlog.md
@@ -8,2 +8,4 @@
 
+**Verified:** 2026-12-05 against 30 open issues · **Produced by:** a read of every open issue this file did not place (`backlog_moves.sh unplaced`: #362, #365) and its comments, each premise checked against `origin/main` at 777c0f7 (v0.60.1); link's `getFromNamespace()` call sites and its required-internals list read at link's `origin/main`; the fwapg issues move 13 and the #265 single wait on, read for state (both still open); the open pull requests and claims read for state · the sweep's own issue, #369
+
 How to use this file: `/backlog-sweep` writes it. Take the first move in **Moves** that is not ticked and not **waiting**; `/planning-init <umbrella>` plans it, one phase per batch, one PR.
@@ -26,3 +28,3 @@ When the plan finds that a batch, or one of its members, is more than one PR's w
 | - [x] 9 | #354 | 10: link guard (2 issues) | done: https://github.com/NewGraphEnvironment/fresh/pull/368 | C | — | opus |
-| - [ ] 10 | #355 | 11, 15: connectivity step and parameter reads, whole-group persist key (5 issues) | open | A | 5, 9 | opus |
+| - [ ] 10 | #355 | 11, 15: connectivity step and parameter reads, whole-group persist key (6 issues) | open | A | 5, 9 | opus |
 | - [x] 11 | #356 | 12: vignettes on fresh's own outputs (5 issues) | done: https://github.com/NewGraphEnvironment/fresh/pull/366 | B | — | opus |
@@ -30,4 +32,5 @@ When the plan finds that a batch, or one of its members, is more than one PR's w
 | - [ ] 13 | #358 | 14: move an existing local fwapg, and rebuild the lut (2 issues) | **waiting** on fwapg's fix to the lut's fallback predicate, the one #304 names, merged to fwapg's `newgraph` branch | D | — | opus |
+| - [ ] 14 | #9001 | 16: an exported API for the internals link calls (1 issue) | open | A | 5, 8, 10, 12 | opus |
 
-Lanes: moves sharing a file run one after the other (A, the core habitat code and every move that edits `CLAUDE.md`); the link guard (C), vignettes (B) and docker (D) run beside lane A once their `waits on` moves are ticked. Move 5's `data-raw/` was narrowed on 2026-12-03 to the orphan audit its batch plans (a new script, or the existing habitat audit extended), so it no longer holds every `data-raw/` file; its plan may rename the new script.
+Lanes: moves sharing a file run one after the other (A, the core habitat code and every move that edits `CLAUDE.md`); the link guard (C), vignettes (B) and docker (D) run beside lane A once their `waits on` moves are ticked. Move 14 edits `R/utils.R`, `R/frs_habitat.R`, `_pkgdown.yml` and `CLAUDE.md`, so it runs after every open lane A move. Move 5's `data-raw/` was narrowed on 2026-12-03 to the orphan audit its batch plans (a new script, or the existing habitat audit extended), so it no longer holds every `data-raw/` file; its plan may rename the new script.
 
@@ -49,3 +52,3 @@ Tracks are separate efforts, not moves, each worked across several repos from it
 | 10 | #354 | link guard: #329, #328 | 2 | #328's workflow here or in the shared workflows repo; #329's exports as their own issue or not | — | one oracle, link's own suite and internals list, for every later merge |
-| 11 | #355 | connectivity step and parameter reads: #352, #349, #330, #351 | 4 | #352 one target per species (a second target or distance refused) or per rule; #351 correct the docs or widen the test; #330 read reservoirs or freeze the wide path; #349 `""` as missing or `na.strings` | — | one link before/after and #323's SQL baseline cover #349 and #351; #352's waterbody arm and #330 need new tests |
+| 11 | #355 | connectivity step and parameter reads: #352, #349, #330, #362, #351 | 5 | #352 one target per species (a second target or distance refused) or per rule; #351 correct the docs or widen the test; #330 and #362 together: the wide path's lake rearing reads the rules (reservoirs and the area floor, no channel width) or is said to be frozen; #349 `""` as missing or `na.strings` | — | one link before/after and #323's SQL baseline cover #349 and #351; #352's waterbody arm, #330 and #362 need new tests |
 | 12 | #356 | vignettes on fresh's own outputs: #345, #340, #346, #341, #342 | 5 | #345 persisted outputs or a fresh run with the bundled CSVs; #342 ship the `.Rmd.orig` sources or not | — | one regeneration and re-knit of every vignette |
@@ -54,2 +57,3 @@ Tracks are separate efforts, not moves, each worked across several repos from it
 | 15 | #355 | whole-group persist key: #353 | 1 | refuse a whole-group job whose two tables disagree on `linear_feature_id` (in the chooser, for every writer, or in classify alone), or take the insert's columns from the target and refuse only a column the source cannot supply | — | move 5's second PR rewrites the same insert and key first, and this move waits on it |
+| 16 | #9001 | an exported API for the internals link calls: #365 | 1 | which of the four become exports as they are, which get an `frs_` equivalent, and which link keeps its own copy of | — | split from move 9, which pinned the four; exporting edits the files moves 5, 8, 10 and 12 edit, so it runs last in lane A |
 
@@ -139,5 +143,5 @@ One full rebuild verifies all five: the loader fix in the open PR #254 (closes #
 
-**Touches:** `R/frs_habitat.R`, `R/frs_params.R`, `R/frs_habitat_overlay.R`, `R/frs_habitat_classify.R`, `R/frs_cluster.R`, `R/utils.R`, `man/frs_habitat_overlay.Rd`, `man/frs_habitat_species.Rd`, `man/frs_habitat_connect.Rd`, `man/frs_cluster.Rd`, `man/frs_habitat_partition.Rd`, `man/frs_habitat.Rd`, `NEWS.md`, `CLAUDE.md`, `tests/testthat/test-frs_habitat_connect.R`, `tests/testthat/test-frs_params.R`, `tests/testthat/test-frs_habitat_overlay.R`, `tests/testthat/test-frs_habitat.R`, `tests/testthat/fixtures/sql_baseline_323.rds`, `tests/testthat/helper-sql_baseline_323.R`
+**Touches:** `R/frs_habitat.R`, `R/frs_params.R`, `R/frs_habitat_predicates.R`, `R/frs_habitat_overlay.R`, `R/frs_habitat_classify.R`, `R/frs_cluster.R`, `R/utils.R`, `man/frs_habitat_overlay.Rd`, `man/frs_habitat_species.Rd`, `man/frs_habitat_connect.Rd`, `man/frs_cluster.Rd`, `man/frs_habitat_partition.Rd`, `man/frs_habitat.Rd`, `NEWS.md`, `CLAUDE.md`, `tests/testthat/test-frs_habitat_connect.R`, `tests/testthat/test-frs_params.R`, `tests/testthat/test-frs_habitat_overlay.R`, `tests/testthat/test-frs_habitat.R`, `tests/testthat/fixtures/sql_baseline_323.rds`, `tests/testthat/helper-sql_baseline_323.R`
 
-Four defects in what the connectivity step and the habitat readers take from their inputs. #352: the first `requires_connected` spawn rule decides the check for all of a species' spawning, and the waterbody arm ignores the named target. #349: a blank `cluster_direction` reads as `""`, so the default never applies and `frs_cluster()` stops. #330: `frs_habitat_species()`'s `lake_rearing` reads lakes only, while the long-format bucket reads reservoirs too. #351: the overlay's docs and a NEWS bullet say the indicator test is whitespace insensitive, and it trims spaces only. #352, #349 and #351 were found in #323's review and reach code link calls, so one before/after of link's suite and #323's committed SQL baseline cover #349 and #351. #352's per-rule option changes the waterbody arm SK and KO take (`.frs_connected_waterbody()`), which neither reaches: the baseline's connectivity record runs CO and BT only, so that option needs a test on the arm. And #330, from #319's review, shares `R/frs_habitat.R`; no test calls `frs_habitat_species()` today, so its reservoirs option needs a new one in `tests/testthat/test-frs_habitat.R`. Gate: #352 one target per species (the loader refuses a second target or distance; SK and KO each carry two rules with the same one in the bundled rules, which link also ships) or a check per rule; #351 correct the two sentences, or widen the test, which changes which rows count; #330 read reservoirs (which also makes `CLAUDE.md`'s sentence on #330 false), or say the wide path is frozen; #349 treat `""` as missing at the two reads, or read the CSV with `na.strings` everywhere fresh reads it in `R/`, roxygen examples included. The habitat vignette and its data script read the file for `access_gradient_max` alone, so neither read needs changing. In flight elsewhere: link has open work opting its overlay call into fresh's range rules (search `repo:NewGraphEnvironment/link is:open range_mode`), which a wider #351 test would change under it. Waits on move 5, which edits `R/utils.R` and `R/frs_habitat_overlay.R`, and on move 9, whose workflow is the link check. Moves 8 and 12 wait on this one, since all three edit `CLAUDE.md` and this move ranks above both.
+Five defects in what the connectivity step and the habitat readers take from their inputs. #352: the first `requires_connected` spawn rule decides the check for all of a species' spawning, and the waterbody arm ignores the named target. #349: a blank `cluster_direction` reads as `""`, so the default never applies and `frs_cluster()` stops. #330: `frs_habitat_species()`'s `lake_rearing` reads lakes only, while the long-format bucket reads reservoirs too. #351: the overlay's docs and a NEWS bullet say the indicator test is whitespace insensitive, and it trims spaces only. #352, #349 and #351 were found in #323's review and reach code link calls, so one before/after of link's suite and #323's committed SQL baseline cover #349 and #351. #352's per-rule option changes the waterbody arm SK and KO take (`.frs_connected_waterbody()`), which neither reaches: the baseline's connectivity record runs CO and BT only, so that option needs a test on the arm. And #330, from #319's review, shares `R/frs_habitat.R`; no test calls `frs_habitat_species()` today, so its reservoirs option needs a new one in `tests/testthat/test-frs_habitat.R`. #362, found while move 11 was built, is the same call's rule: `frs_habitat_species()`'s `<sp>_lake_rearing` still tests channel width on lake segments with no area floor, while `frs_habitat()`'s lake rearing is membership in a lake or reservoir of at least the L rule's `lake_ha_min` and nothing else (read on `origin/main` at 777c0f7, `R/frs_habitat.R`). When move 11 moved the `habitat-pipeline` walkthrough to the rules (lakes and reservoirs of at least 2 ha, no channel width), its coho lake rearing on the Byman-Ailport subbasin went from 13.3 km to 37.4 km, a gap #330's reservoirs and #362's rule make together. One change to that call closes #330 and #362 together, and one new test covers both. Gate: #352 one target per species (the loader refuses a second target or distance; SK and KO each carry two rules with the same one in the bundled rules, which link also ships) or a check per rule; #351 correct the two sentences, or widen the test, which changes which rows count; #330 and #362 together: the wide path reads the tables through `.frs_waterbody_tables("L")` and the floor through `.frs_rule_ha_min()` and drops the channel-width test, reusing the area join `build_wb_pred()` builds inside `frs_habitat_predicates()` (`R/frs_habitat_predicates.R`) or writing it inline (which also makes `CLAUDE.md`'s sentence on #330 false), or its roxygen says it is frozen at the old rule; no link code calls `frs_habitat_species()`, so neither option changes a link run; #349 treat `""` as missing at the two reads, or read the CSV with `na.strings` everywhere fresh reads it in `R/`, roxygen examples included. The habitat vignette and its data script read the file for `access_gradient_max` alone, so neither read needs changing. In flight elsewhere: link has open work opting its overlay call into fresh's range rules (search `repo:NewGraphEnvironment/link is:open range_mode`), which a wider #351 test would change under it. Waits on move 5, which edits `R/utils.R` and `R/frs_habitat_overlay.R`, and on move 9, whose workflow is the link check. Moves 8 and 12 wait on this one, since all three edit `CLAUDE.md` and this move ranks above both.
 
@@ -175,2 +179,10 @@ Four defects in what the connectivity step and the habitat readers take from the
 
+### 16. An exported API for the internals link calls
+
+- [ ] Carried by move 14, #9001
+
+**Touches:** `R/frs_habitat.R`, `R/frs_habitat_predicates.R`, `R/utils.R`, `NAMESPACE`, `_pkgdown.yml`, `man/frs_habitat_connect.Rd`, a new `man/frs_habitat_models.Rd`, a new `man/frs_near_river_specs.Rd`, a new `man/frs_sql_num.Rd`, `tests/testthat/link_internals.R`, `tests/testthat/test-link_contract.R`, `NEWS.md`, `CLAUDE.md`
+
+#365: link reaches four fresh internals through `getFromNamespace()`: `.frs_run_connectivity()` (`R/frs_habitat.R`), `.frs_habitat_models()` and `.frs_sql_num()` (`R/utils.R`), and `.frs_near_river_specs()` (`R/frs_habitat_predicates.R`); its four call sites in `R/` were read at link's `origin/main` and match `tests/testthat/link_internals.R`. Move 9 pinned them with a contract test and the `link-tests` workflow; this batch is #329's second part, split from move 9 because exporting edits `R/`, `NAMESPACE`, `man/` and `_pkgdown.yml`. `.frs_run_connectivity()` already has an exported counterpart in `frs_habitat_connect()`, and `.frs_sql_num()` is a SQL formatting helper link may be better served copying. Each export is a new function beside its internal: the internal keeps its name, its formals and its callers in `R/`, so the contract test and the workflow keep passing through the change, and no other `R/` file moves. The exports' formals are pinned in a test of their own, never added to `frs_link_internals`, which `.github/scripts/link_tests.R` compares entry by entry with link's list. The build files link's side as its own issue in link (its list drops each internal at a `fresh (>=)` floor), and a fresh issue naming move 14 to retire the internals once link's floor is released, placed nowhere in this file. No link open issue or pull request names this work (searched `repo:NewGraphEnvironment/link is:open getFromNamespace` and `fresh internals`). The planned `man/` names follow whatever the gate names the exports. Done when: each of the four is exported, has an exported `frs_` equivalent, or is named for link to copy; `test-link_contract.R` passes unchanged; the link issue and the retirement issue are filed and linked from #365. Gate: which of the four become exports as they are, which get an `frs_` equivalent (and its name), and which link copies instead. Waits on moves 5, 8, 10 and 12: all edit `CLAUDE.md`, moves 5 and 10 edit `R/utils.R`, move 10 also edits `R/frs_habitat.R`, and move 8 edits `_pkgdown.yml`; nothing here is a defect, so it ranks below each.
+
 ## Singles
```

## Umbrella #355: the edited body

Title unchanged. The body below replaces the current one; the changes are the opening line's reservoir clause, batch 11's **Why here** and **Touches** (`R/frs_habitat_predicates.R`), its #330 gate bullet, and a #362 row in its members table.

````markdown
**If we do it:** the connectivity step and the habitat readers take from their inputs what the docs say they take. **If we never do:** a blank cluster direction stops a run, a second connectivity rule is silently ignored, the wide and long outputs disagree on reservoirs and on the lake rearing rule, the overlay's docs promise rows that do not count, and a whole-group classify from a table without linear_feature_id writes rows with no parent segment.

This is move 10 of `planning/backlog.md` (#338). Run `/planning-init <this issue>`: its batches are the scope, one phase per batch, one PR.

When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move 10, and places it nowhere in `planning/backlog.md`: the next `/backlog-sweep` reads it as unplaced, and folds it into a move other than this one.

## Batch 11: Connectivity step and parameter reads

**Why here:** #352, #349 and #351 were found in #323's review and reach code link calls, so one before/after of link's suite and #323's committed SQL baseline (`tests/testthat/fixtures/sql_baseline_323.rds`) cover #349 and #351 together. #352's per-rule option changes the waterbody arm SK and KO take (`.frs_connected_waterbody()`), which neither reaches: the baseline's connectivity record runs CO and BT only, so that option needs a test on the arm. #330, from #319's review, shares `R/frs_habitat.R`; no test calls `frs_habitat_species()` today, so its reservoirs option needs a new one in `tests/testthat/test-frs_habitat.R`. #362, found while move 11 was built, is the same call's rule: the wide path's `<sp>_lake_rearing` tests channel width on lake segments with no area floor, while `frs_habitat()`'s lake rearing is membership in a lake or reservoir of at least the L rule's `lake_ha_min` and nothing else (when move 11 moved the `habitat-pipeline` walkthrough to the rules, its coho lake rearing on the Byman-Ailport subbasin went from 13.3 km to 37.4 km, a gap #330's reservoirs and #362's rule make together). One change to that call closes #330 and #362, and one new test covers both.

**Touches:** `R/frs_habitat.R`, `R/frs_params.R`, `R/frs_habitat_predicates.R`, `R/frs_habitat_overlay.R`, `R/frs_habitat_classify.R`, `R/frs_cluster.R`, `R/utils.R`, `man/frs_habitat_overlay.Rd`, `man/frs_habitat_species.Rd`, `man/frs_habitat_connect.Rd`, `man/frs_cluster.Rd`, `man/frs_habitat_partition.Rd`, `man/frs_habitat.Rd`, `NEWS.md`, `CLAUDE.md`, `tests/testthat/test-frs_habitat_connect.R`, `tests/testthat/test-frs_params.R`, `tests/testthat/test-frs_habitat_overlay.R`, `tests/testthat/test-frs_habitat.R`, `tests/testthat/fixtures/sql_baseline_323.rds`, `tests/testthat/helper-sql_baseline_323.R`

**To decide at the gate:**

- #352: one `requires_connected` target per species, with the loader refusing a second target or distance (SK and KO each carry two connected spawn rules with the same target and distance in the bundled `inst/extdata/parameters_habitat_rules.yaml`, which link also ships, so refusing a second rule outright would stop link runs); or a check per rule over the segments that rule classified.
- #351: correct the two sentences; or widen the test, which changes which rows count.
- #330 and #362 together: the wide path reads its tables through `.frs_waterbody_tables("L")` and its floor through `.frs_rule_ha_min()` and drops the channel-width test, reusing the area join `build_wb_pred()` builds inside `frs_habitat_predicates()` (`R/frs_habitat_predicates.R`) or writing it inline, which also makes `CLAUDE.md`'s sentence on #330 false; or its roxygen says it is frozen at the old rule. No link code calls `frs_habitat_species()`, so neither option changes a link run.
- #349: treat `""` as missing at the two direction reads; or read the CSV with `na.strings` at every read site in `R/`, roxygen examples included (`R/frs_cluster.R` and `R/frs_habitat.R` read it in examples). The habitat vignette and its data script read the file for `access_gradient_max` alone, so neither read needs changing.

In flight elsewhere: link is opting its overlay call into fresh's range rules (search `repo:NewGraphEnvironment/link is:open range_mode`), and a wider #351 test would change rows under it. Waits on move 5 (`R/utils.R`, `R/frs_habitat_classify.R`, `R/frs_habitat_overlay.R`) and on move 9, whose workflow is the link check. Moves 8 (#325) and 12 (#357) wait on this one, since all three edit `CLAUDE.md`.

| issue | title |
|---|---|
| #352 | Connectivity step: the first requires_connected spawn rule governs all of a species' spawning |
| #349 | A blank cluster_direction in parameters_fresh.csv reads as "", so the connectivity step's default never applies |
| #330 | frs_habitat_species() lake_rearing reads lakes only, while the long-format bucket reads reservoirs too |
| #362 | frs_habitat_species() lake_rearing tests channel width with no area floor, unlike the habitat rules |
| #351 | frs_habitat_overlay(): docs say indicators are whitespace insensitive; the test trims spaces only |

## Batch 15: Whole-group persist key

**Why here:** #353, found while move 5 was built and named there, so it joins a move other than move 5. A whole-group classify from a streams table with no `linear_feature_id` into a habitat target that has the column writes NULL parents, because `.frs_persist_delete_key()` returns `watershed_group_code` before it compares the two tables. The chooser also serves the `to_streams` writer, which has the same hole; the `near_river` writer already refuses. Move 5's second PR rewrites the same insert and key first, so the plan re-measures #353 on `main` after it merges. link calls classify with no `wsg_code`, so neither option changes a link run.

**Touches:** `R/utils.R`, `R/frs_habitat_classify.R`, `man/frs_habitat_classify.Rd`, `tests/testthat/test-utils.R`, `tests/testthat/test-habitat_key_322.R`, `NEWS.md`, `research/id_segment_identity.md`

**To decide at the gate:**

- Refuse a whole-group job whose two tables disagree on `linear_feature_id`, in the chooser (every writer) or in classify alone; or take the insert's columns from the target and refuse only a column the source cannot supply.

| issue | title |
|---|---|
| #353 | A whole-group classify from a table without linear_feature_id writes NULL parents into a target that has the column |

````

## Umbrella for move 14: title and body

Title: `Backlog move 14: an exported API for the internals link calls`. Labels: none (move 9's umbrella carries none).

````markdown
**If we do it:** link calls fresh through exported, documented functions, and the four internals it now reaches with `getFromNamespace()` gain a stated contract. **If we never do:** link keeps depending on functions fresh does not document, guarded by a contract test and a workflow rather than by the API.

This is move 14 of `planning/backlog.md` (#369). Run `/planning-init <this issue>`: its batches are the scope, one phase per batch, one PR.

When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move 14, and places it nowhere in `planning/backlog.md`: the next `/backlog-sweep` reads it as unplaced, and folds it into a move other than this one.

## Batch 16: An exported API for the internals link calls

**Why here:** #365 is the second part of #329, split from move 9 (#354), which pinned the four internals link reaches through `getFromNamespace()` with `tests/testthat/link_internals.R`, `test-link_contract.R` and the `link-tests` workflow. Exporting edits `R/`, `NAMESPACE`, `man/` and `_pkgdown.yml`, which move 9 did not touch. The four are `.frs_run_connectivity()` (`R/frs_habitat.R`), `.frs_habitat_models()` and `.frs_sql_num()` (`R/utils.R`), and `.frs_near_river_specs()` (`R/frs_habitat_predicates.R`); link's four call sites in its `R/` match that list (read at link's `origin/main`). Each export is a new function beside its internal: the internal keeps its name, its formals and its callers in `R/`, so the contract test and the workflow keep passing through the change, and no other `R/` file moves. The exports' formals are pinned in a test of their own, never added to `frs_link_internals`, which `.github/scripts/link_tests.R` compares entry by entry with link's list.

**Touches:** `R/frs_habitat.R`, `R/frs_habitat_predicates.R`, `R/utils.R`, `NAMESPACE`, `_pkgdown.yml`, `man/frs_habitat_connect.Rd`, a new `man/frs_habitat_models.Rd`, a new `man/frs_near_river_specs.Rd`, a new `man/frs_sql_num.Rd`, `tests/testthat/link_internals.R`, `tests/testthat/test-link_contract.R`, `NEWS.md`, `CLAUDE.md` (the `man/` names follow the exports the gate names)

**To decide at the gate:**

- Which of the four become exports as they are, which get an `frs_` equivalent (and its name), and which link copies instead. `.frs_run_connectivity()` already has an exported counterpart in `frs_habitat_connect()`; `.frs_sql_num()` is a SQL formatting helper link may be better served copying.
- Not a gate, done in the build: file link's side as its own issue in link (its list of required internals, `.lnk_fresh_required_internal_formals()`, drops each one as it moves to an export, with a `fresh (>=)` floor at the release that exports it), and a fresh issue naming move 14 to retire the internals once that floor is released, placed nowhere in `planning/backlog.md`.

**Done when:** each of the four is exported, has an exported `frs_` equivalent, or is named for link to copy; `test-link_contract.R` passes unchanged; the link issue and the retirement issue are filed and linked from #365.

No link open issue or pull request names this work (searched `repo:NewGraphEnvironment/link is:open getFromNamespace` and `fresh internals`). Waits on moves 5 (#322), 8 (#325), 10 (#355) and 12 (#357): all four edit `CLAUDE.md`, moves 5 and 10 edit `R/utils.R`, move 10 also edits `R/frs_habitat.R`, and move 8 edits `_pkgdown.yml`. Nothing here is a defect, so it runs after each.

| issue | title |
|---|---|
| #365 | Export the fresh internals link calls, or give link exported equivalents |
````

## Errors Encountered

| Error | Resolution |
|-------|------------|
