# fresh backlog: move order

**Verified:** 2026-11-22 against 53 open issues · **Produced by:** a read of every open issue body (`gh issue list --state open`) and its comments, each premise checked against `origin/main` at 1dcc7a3 (v0.55.1), every closure claim probed in the tree · the sweep's own issue, #315

**Verified:** 2026-12-03 against 32 open issues · **Produced by:** a read of every open issue this file did not place (`backlog_moves.sh unplaced`) and its comments, each premise checked against `origin/main` at 70ac023 (v0.59.0); link's `getFromNamespace()` calls into fresh read at link's `origin/main`; the fwapg and link issues the bodies name, read for state · the sweep's own issue, #338

**Verified:** 2026-12-04 against 37 open issues · **Produced by:** a read of every open issue this file did not place (`backlog_moves.sh unplaced`: #353) and its comments, its premise checked against `origin/main` at e3186ad (v0.60.0); link's `frs_habitat_classify()` call and its streams table read at link's `origin/main`; the fwapg issues move 13 and the #265 single wait on, read for state (both still open); a Plan review of the report, folded in · the sweep's own issue, #361

**Verified:** 2026-12-05 against 30 open issues · **Produced by:** a read of every open issue this file did not place (`backlog_moves.sh unplaced`: #362, #365) and its comments, each premise checked against `origin/main` at 777c0f7 (v0.60.1); link's `getFromNamespace()` call sites and its required-internals list read at link's `origin/main`; the fwapg issues move 13 and the #265 single wait on, read for state (both still open); the open pull requests and claims read for state · the sweep's own issue, #369

**Verified:** 2026-12-11 against 26 open issues · **Produced by:** `backlog_moves.sh unplaced` over the open list (none unplaced); the closing comments of the four issues closed on 2026-12-11 (#44, #105, #199, #246), each moved to Closed and transferred; no move, batch or lane changed

**Verified:** 2026-12-13 against 28 open issues · **Produced by:** a read of every open issue this file did not place (`backlog_moves.sh unplaced`: #372) and its comments, its premise checked against `origin/main` at 747c7e7 (v0.60.1) and against PR #348's branch and the workflow that writes it, then against `origin/main` at e72c8ca (v0.61.0) once PR #348 merged (2026-12-13T02:56Z); link's open issues and pull requests searched for further changes to the habitat rules (none); the fwapg checks move 13 and the #265 single wait on, read for state (both still open); the open pull requests and claims read for state; a Plan review of the report, folded in · the sweep's own issue, #373

**Verified:** 2026-12-14 against 30 open issues · **Produced by:** a read of every open issue this file did not place (`backlog_moves.sh unplaced`: #376) and its comments, its premise checked against `origin/main` at 6677dbd (v0.61.0) and against PR #377's branch, its archived findings and its owed item (#372 stays open for #376's piece); the three layers `data-raw/vignette_subbasin_query.R` reads from its second database, looked up with `to_regclass()` in each database reachable from the planning session (one held all three, with rows and the columns the script reads, and the FWA stream network); link's open issues and pull requests searched for changes to the habitat rules (none changing the default rules); the fwapg checks move 13 and the #265 single wait on, read for state (both still open); the open pull requests and claims read for state; PR #377 (move 15) merged on 2026-12-15 before the pass was written, closing #374 and leaving #372 open for #376's piece; the owner's answer at the plan gate (2026-12-15) named the database the planning session's lookup found for the three layers · the sweep's own issue, #378

**Verified:** 2026-12-20 against 29 open issues · **Produced by:** a read of every open issue this file did not place (`backlog_moves.sh unplaced`: #382, #384) and its comments, each premise checked against `origin/main` at 56b8f9b7 (v0.61.2) and against PR #383's branch; the query plans and timings captured for #382, read on link's open branch; the bodies of moves 8, 10, 12 and 14 and their members read for what each needs from another move; the fwapg checks move 13 and the #265 single wait on, read for state (both still open); the open pull requests and claims read for state; a Plan review of the report, folded in; PR #383 merged on 2026-12-20 before the pass was written, closing #382 · the sweep's own issue, #385

**Verified:** 2026-12-22 against 34 open issues · **Produced by:** a read of every open issue this file did not place (`backlog_moves.sh unplaced`: #387, #389, #390, #391, #392, #393, #394) and its comments, each premise checked against `origin/main` at e7efe4a9 (v0.61.3); the open pull requests of moves 8 and 14 (#395, #388) and move 12's branch read for the files they change; every `frs_break_find()` call in fresh and in link's `R/` and `data-raw/` read for its arguments; the two observation relations compared on a local fwapg (columns and row counts); an org code search for the container name `docker/` fixes; the fwapg checks move 13 and the #265 single wait on, read for state (both still open); a Plan review of the report, folded in; PR #388 (move 14) merged on 2026-12-23 before this pass landed, closing #365 and #370 · the sweep's own issue, #396

**Verified:** 2026-12-24 against 30 open issues · **Produced by:** a read of every open issue this file did not place (`backlog_moves.sh unplaced`: #399, #402) and its comments, each premise checked against `origin/main` at ac86f09c (v0.63.1); both failures of `frs_feature_index()` that batch 22 names run on a local fwapg with session temp tables; the branches of moves 5 and 17, the two claimed, read for what they already change; an org code search for callers of `frs_feature_index()` and `frs_feature_find()` (none outside fresh); link's calls into fresh at link's `origin/main` (0.114.2), for move 18's wait; the fwapg checks move 13 and the #265 single wait on, read for state (both still open); a Plan review of the report, folded in · the sweep's own issue, #401

How to use this file: `/backlog-sweep` writes it. Take the first move in **Moves** that is not ticked and not **waiting**; `/planning-init <umbrella>` plans it, one phase per batch, one PR.
A move that waits only on other moves is `open`, with them in `waits on`; `**waiting**` is for a blocker outside this file (the owner, another repo, a PR, a count).
When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue, naming the move it was split from, and places it nowhere in this file. The split may be recorded by number only in a `**Verified:**` paragraph, the move's state cell, its batch's carry line or an `## Order` table's `gate` cell, which `backlog_moves.sh unplaced` reads as provenance: the next `/backlog-sweep` reads the issue as unplaced, and folds it into a move other than the one it was split from.
`/gh-pr-merge` step 9c ticks the move on merge, and opens a move `**waiting** on PR #N` (this repo's PR, and no other condition) when that PR merges; `/compact-prep` names the next, skipping a move whose `waits on` names a move not yet ticked. A plan that defers one of its batches sets that section's first line to `- [ ] Not yet in a move`: the tick leaves it open and says so, and `next` names it once the move is done, for the next pass to place. A `NONE` from `backlog_moves.sh next` that names batch sections means those batches have no move yet, and a plain `NONE` is not the end either while an open issue is named nowhere here (`/compact-prep` counts them): run `/backlog-sweep` again, the backlog is not finished.

## Moves

| move | umbrella | batches | state | lane | waits on | model |
|---|---|---|---|---|---|---|
| - [x] 1 | #318 | 1: watershed-group keying fixes (3 issues) | done: https://github.com/NewGraphEnvironment/fresh/pull/327 | A | — | opus |
| - [x] 2 | #319 | 3: rules loading and persist validators (5 issues) | done: https://github.com/NewGraphEnvironment/fresh/pull/331 | A | 1 | opus |
| - [x] 3 | #320 | 4, 5: frs_habitat() job plumbing, frs_db_query read path (6 issues) | done: https://github.com/NewGraphEnvironment/fresh/pull/347 | A | 1, 2, 4, 7 | opus |
| - [x] 4 | #321 | 9: docs, naming and research re-verification (7 issues) | done: https://github.com/NewGraphEnvironment/fresh/pull/343 | B | 1, 7 | sonnet |
| - [ ] 5 | #322 | 2: id_segment identity at assignment (2 issues) | open | A | 1, 3, 4, 6 | fable then opus |
| - [x] 6 | #323 | 6: bcfishpass parity (4 issues) | done: https://github.com/NewGraphEnvironment/fresh/pull/350 | A | 1, 2, 3 | fable then opus |
| - [x] 7 | #324 | 7: docker image and loader rebuild (5 issues) | done: https://github.com/NewGraphEnvironment/fresh/pull/337 | D | — | opus |
| - [x] 8 | #325 | 8: gradient breaks (2 issues) | done: https://github.com/NewGraphEnvironment/fresh/pull/395 | A | 1, 3 | fable then opus |
| - [x] 9 | #354 | 10: link guard (2 issues) | done: https://github.com/NewGraphEnvironment/fresh/pull/368 | C | — | opus |
| - [ ] 10 | #355 | 11, 15: connectivity step and parameter reads, whole-group persist key (7 issues) | open | A | 5, 9 | opus |
| - [x] 11 | #356 | 12: vignettes on fresh's own outputs (5 issues) | done: https://github.com/NewGraphEnvironment/fresh/pull/366 | B | — | opus |
| - [x] 12 | #357 | 13: local database build checks (2 issues) | done: https://github.com/NewGraphEnvironment/fresh/pull/397 | A | — | opus |
| - [ ] 13 | #358 | 14: move an existing local fwapg, and rebuild the lut (2 issues) | **waiting** on fwapg's fix to the lut's fallback predicate, the one #304 names, merged to fwapg's `newgraph` branch | D | — | opus |
| - [x] 14 | #370 | 16: an exported API for the internals link calls (1 issue) | done: https://github.com/NewGraphEnvironment/fresh/pull/388 | A | — | opus |
| - [x] 15 | #374 | 17: vignette bundles on the synced habitat rules (1 issue) | done: https://github.com/NewGraphEnvironment/fresh/pull/377 | B | — | sonnet |
| - [x] 16 | #379 | 18: the subbasin-query bundle on the synced habitat rules (2 issues) | done: https://github.com/NewGraphEnvironment/fresh/pull/381 | B | 15 | sonnet |
| - [ ] 17 | #398 | 19, 20: fish observations and the break finder's arguments, a second checkout's database (3 issues) | open | A | 12 | opus |
| - [ ] 18 | #387 | 21: retire the internals link used to call (1 issue) | **waiting** on a link release that calls fresh's three exports and lists no fresh internal (the link issue #387 names) | A | 14 | sonnet |
| - [ ] 19 | #403 | 22, 23: the feature index on the table the finder writes, the downstream walk's record re-verified (2 issues) | open | A | — | opus |

Lanes: a shared file is no wait. Moves that share one may run at once, and whichever merges second brings `main` in and resolves it; `waits on` names only a move whose merged code, decision or output another needs. Lane A is the core habitat code and every move that edits `CLAUDE.md`; docker (D) shares no file with it. One move waits on an open one: move 10 waits on move 5, whose second pull request rewrites the key, the insert and the habitat joins that batches 15 and 11 measure. Move 17 waited on move 12, whose loader fills the observations table batch 19 reads (merged 2026-12-23), so it is free. Move 19 waits on none. Move 18 waits on link's release that calls the exports move 14 added (merged 2026-12-23). Moves 8 and 12 wait on none: until 2026-12-20 they waited on others for shared files alone. Move 5's `data-raw/` was narrowed on 2026-12-03 to the orphan audit its batch plans (a new script, or the existing habitat audit extended), so it no longer holds every `data-raw/` file; its plan may rename the new script.

Tracks are separate efforts, not moves, each worked across several repos from its own umbrella: speed (`track:speed`) carries #65, #167 and #275; package boundaries (`track:package-boundaries`) carries #288; gradient (`track:gradient`) carries #391, #392 and #393, split from #257 by move 8's plan.

## Order

| # | tracking | batch | issues | gate | headless | why here |
|---|---|---|---:|---|---|---|
| 1 | #318 | watershed-group keying fixes: #294, #308, #277 | 3 | #308's option; #277 refuse or document | — | the keying family's third recurrence; #294 deletes other groups' rows |
| 2 | #322 | id_segment identity at assignment: #218, #300 | 2 | the persisted key (stored data) | — | one key design; waits on batch 1 |
| 3 | #319 | rules loading and persist validators: #267, #222, #239, #251, #250 | 5 | #251 floor; #222 missing flag column | — | three silent misclassifications, one loader |
| 4 | #320 | frs_habitat() job plumbing: #310, #312, #311 | 3 | schema option or argument; `conn_args` | — | one job-setup path |
| 5 | #320 | frs_db_query read path: #21, #30, #244 | 3 | `drop_zm` default (breaking) | — | one function |
| 6 | #323 | bcfishpass parity: #219, #189, #178, #258 | 4 | what bcfishpass uses; trigger or rewrite | — | one parity oracle |
| 7 | #324 | docker image and loader rebuild: #253, #68, #304, #306, #302 | 5 | the image move | — | one full rebuild verifies all |
| 8 | #325 | gradient breaks: #85, #257 | 2 | exit breaks vs parity | — | one vertex walk |
| 9 | #321 | docs, naming and research re-verification: #303, #255, #299, #11, #227, #316, #317 | 7 | the README opening line | — | one writing pass |
| 10 | #354 | link guard: #329, #328 | 2 | #328's workflow here or in the shared workflows repo; #329's exports as their own issue or not | — | one oracle, link's own suite and internals list, for every later merge |
| 11 | #355 | connectivity step and parameter reads: #352, #349, #330, #362, #351, #384 | 6 | #352 one target per species (a second target or distance refused) or per rule; #351 correct the docs or widen the test; #330 and #362 together: the wide path's lake rearing reads the rules (reservoirs and the area floor, no channel width) or is said to be frozen; #349 `""` as missing or `na.strings` | — | one link before/after and #323's SQL baseline cover #349 and #351; #352's waterbody arm, #330 and #362 need new tests; #384 edits the same waterbody arm as #352 and is settled by timing it |
| 12 | #356 | vignettes on fresh's own outputs: #345, #340, #346, #341, #342 | 5 | #345 persisted outputs or a fresh run with the bundled CSVs; #342 ship the `.Rmd.orig` sources or not | — | one regeneration and re-knit of every vignette |
| 13 | #357 | local database build checks: #334, #336 | 2 | #336's option (re-key, point the trial example elsewhere, or carry the fwapg rework); #334 call `process.sh` or repeat its load steps | — | one scratch fwapg built from `docker/` verifies both |
| 14 | #358 | move an existing local fwapg, and rebuild the lut: #335, #304 | 2 | a change to the owner's machine; whether to bring fwapg functions current (its own before/after of link's outputs); re-publish the lut's Parquet copy | — | one before/after of link's outputs over one maintenance window |
| 15 | #355 | whole-group persist key: #353 | 1 | refuse a whole-group job whose two tables disagree on `linear_feature_id` (in the chooser, for every writer, or in classify alone), or take the insert's columns from the target and refuse only a column the source cannot supply | — | move 5's second PR rewrites the same insert and key first, and this move waits on it |
| 16 | #370 | an exported API for the internals link calls: #365 | 1 | which of the three become exports as they are, which get an `frs_` equivalent, and which link keeps its own copy of | — | split from move 9, which pinned the internals link called; no defect, so it ranks last; it needs no other move's code |
| 17 | #374 | vignette bundles on the synced habitat rules: #372 | 1 | — | likely | one rerun of the two vignette data scripts on the rules PR #348 brought, checked by one re-knit |
| 18 | #379 | the subbasin-query bundle on the synced habitat rules: #376, #372 | 2 | decided at the plan gate: the database the planning session's lookup found supplies the three layers; the build needs it reachable as `LAYERS_PG*` | — | split from move 15, whose build found no database holding the three layers; one rerun of the subbasin script, checked by one re-knit |
| 19 | #398 | fish observations and the break finder's arguments: #390, #394 | 2 | — | likely | both edit `R/frs_break.R`'s help and `tests/testthat/test-frs_break.R`; waits on move 12's loader |
| 20 | #398 | a second checkout's `docker compose`: #389 | 1 | say so in the README alone, or also derive the default project and container name from the checkout | — | a bare command from a worktree reaches the running database |
| 21 | #387 | retire the internals link used to call: #387 | 1 | — | likely | split from move 14; its own umbrella, since one issue needs no second one |
| 22 | #403 | the feature index on the table the finder writes: #402 | 1 | — | likely | one function; found while move 17 was planned, so it joins another move |
| 23 | #403 | the downstream walk's record re-verified: #399 | 1 | — | likely | no open move touches the file; both batches are checked on the same local fwapg |

### 1. Watershed-group keying fixes

- [x] Carried by move 1, #318 (merged in https://github.com/NewGraphEnvironment/fresh/pull/327)

**Touches:** `R/frs_habitat.R`, `R/frs_break.R`, `R/utils.R`, `R/frs_cluster.R`, `R/frs_near_river.R`, `R/frs_habitat_classify.R`, `R/frs_habitat_overlay.R`, `research/id_segment_identity.md`

#294 keys the `to_barriers` delete on `blue_line_key` alone, so a job removes another group's barriers on the 259 lines that span groups. #308: rows with a NULL `watershed_group_code` are written and never read. #277: direct-mode overlay still accepts an `id_segment`-only join (its parts 1-3 shipped in PR #296 and #297). Gate: #308's option 1, 2 or 3; #277 refuse or document.

### 2. id_segment identity at assignment

- [ ] Carried by move 5, #322

**Touches:** `R/utils.R`, `R/frs_break.R`, `R/frs_network_segment.R`, `R/frs_habitat_classify.R`, `R/frs_habitat_overlay.R`, `R/frs_near_river.R`, `R/frs_habitat.R`, `R/frs_cluster.R`, `R/frs_order_child.R`, `research/id_segment_identity.md`, a new `data-raw/id_segment_audit_300.R`, `data-raw/habitat_audit_293.R`, `CLAUDE.md`

#218's docs are mostly done; its unique index is not, and as proposed it is unsafe (81 of 275 derived ids collide inside one group), so the key must include `linear_feature_id`. #300's orphaned rows need the same design, and a migration or audit. Gate: the persisted key (stored data). Waits on batch 1.

### 3. Rules loading and persist validators

- [x] Carried by move 2, #319 (merged in https://github.com/NewGraphEnvironment/fresh/pull/331)

**Touches:** `R/frs_params.R`, `R/frs_habitat_predicates.R`, `R/frs_col_join.R`, `R/frs_feature_find.R`, `R/utils.R`, `R/frs_habitat.R`, `R/frs_habitat_classify.R`, `CLAUDE.md`

#267: the rules YAML read depends on the session locale. #250: the lake bucket ignores reservoirs. #251: a hidden 200 ha floor. #222: five validator gaps left after #114 (the habitat delete and insert are already one transaction, from #293). #239: `frs_col_join()` types a subquery's columns `text`. Gate: #251 no floor or refuse at load; #222 alter or refuse a target missing a flag column.

### 4. frs_habitat() job plumbing

- [x] Carried by move 3, #320 (merged in https://github.com/NewGraphEnvironment/fresh/pull/347)

**Touches:** `R/frs_habitat.R`, `R/frs_break.R`, `R/frs_feature_find.R`, `R/frs_feature_index.R`, `R/frs_barriers_minimal.R`, `R/frs_db_conn.R`, `R/utils.R`, `tests/testthat/helper-db.R`, `CLAUDE.md`

#310: scratch tables hardcode the working schema. #312: workers cannot carry a caller's connection options. #311: `frs_fwapg_conn()` can be redirected by `PGHOSTADDR`. Gate: #310 `options()` or `schema_working`; #312 add `conn_args` at all; #311 which fix.

### 5. frs_db_query read path

- [x] Carried by move 3, #320 (merged in https://github.com/NewGraphEnvironment/fresh/pull/347)

**Touches:** `R/frs_db_query.R`, `R/frs_network_features.R`, `R/frs_stream_fetch.R`, `R/frs_lake_fetch.R`, `R/frs_wetland_fetch.R`, `vignettes/subbasin-query.Rmd.orig`, `vignettes/subbasin-query.Rmd`, `_pkgdown.yml`

#21: bound parameters. #30: drop Z/M by default. #244: the geometry warning on every `frs_network_features()` call. Gate: `drop_zm = TRUE` as the default, a breaking change.

### 6. bcfishpass parity

- [x] Carried by move 6, #323 (merged in https://github.com/NewGraphEnvironment/fresh/pull/350)

**Touches:** `inst/extdata/parameters_fresh.csv`, `data-raw/bcfishpass_params.R`, `R/frs_habitat_overlay.R`, `R/frs_habitat_classify.R`, `R/frs_habitat.R`, `vignettes/habitat-pipeline.Rmd`, `data-raw/vignette_habitat_pipeline.R`

#219: bundled parameters disagree with link. #189: known spawning as a rearing trigger. #178: bridge mode from containment to range overlap. #258: a measure tolerance, prompted by a link case link has since fixed on its side. In flight elsewhere: link's own open work waits on #189 (search `repo:NewGraphEnvironment/link is:open fresh#189`). Gate: what bcfishpass uses; trigger or rewrite; #258 still wanted.

### 7. Docker image and loader rebuild

- [x] Carried by move 7, #324 (merged in https://github.com/NewGraphEnvironment/fresh/pull/337)

**Touches:** `docker/`, `research/fwa_fetch_determinism.md`, `research/fwapg_channel_width.md`, `research/fwa_downstream_walk.md`, `R/frs_lake_fetch.R`, `R/frs_wetland_fetch.R`, `R/frs_watershed_at_measure.R`, `tests/testthat/test-frs_network_features-local.R`

One full rebuild verifies all five: the loader fix in the open PR #254 (closes #253 and #68), the GEOS move (#304), the simplify repeat probe (#306) and the re-derived answer-pair counts (#302). The open PR #252 also edits `docker/tuning.md`. Gate: move the image to bookworm. If #306 takes the client-side simplify option, it leaves `.frs_geom_select()` in `R/utils.R` as it is (its polygon branch included): `R/utils.R` belongs to moves 1 and 2, which run beside this one, so removing that branch is a later issue. The image move also makes a GEOS 3.9.0 comment in `tests/testthat/test-frs_near_river.R` stale: leave it to move 1, which edits that file.

### 8. Gradient breaks

- [x] Carried by move 8, #325 (merged in https://github.com/NewGraphEnvironment/fresh/pull/395)

**Touches:** `R/frs_break.R`, `CLAUDE.md`, `_pkgdown.yml`, `DESCRIPTION`

#85: no break at the drop below the lowest threshold. #257: fixed-window, mouth-reach and lidar gradients, in a new file beside the vertex walk. Gate: exit breaks diverge from bcfishpass; whether #257 belongs to the gradient track.

### 9. Docs, naming and research re-verification

- [x] Carried by move 4, #321 (merged in https://github.com/NewGraphEnvironment/fresh/pull/343)

**Touches:** `README.md`, `DESCRIPTION`, `_pkgdown.yml`, `data-raw/audit_persist_282.R`, `data-raw/audit_habitat_293.R`, `data-raw/pipeline_wsg.R`, `vignettes/`, `research/fwa_waterbody_key_polygons.md`, `research/fwapg_channel_width.md`, `research/id_segment_identity.md`

#303 and #255: the README's opening and its capability list and roadmap. #299: two verb-first `data-raw/` names now. #11: vignette citations. #227: `pipeline_wsg.R` defaults to BULK. #316 and #317: two research files with no Verified date. Gate: the README opening line.

### 10. Link guard

- [x] Carried by move 9, #354 (merged in https://github.com/NewGraphEnvironment/fresh/pull/368)

**Touches:** a new `tests/testthat/test-link_contract.R`, a new `.github/workflows/link-tests.yaml`

#329: a test pins the formals of the four internals link reaches through `getFromNamespace()`: `.frs_run_connectivity()`, `.frs_habitat_models()`, `.frs_near_river_specs()` and `.frs_sql_num()` (link's own list, read 2026-12-03, names the same four; link's side of the contract has shipped). #328: a pull-request workflow runs link's test suite against the branch's fresh and against `main`, and fails only on a test that passes on `main` and fails on the branch. Together they automate the link check `CLAUDE.md` asks of every merge, which every later move here would otherwise repeat by hand. `CLAUDE.md` already names both issues as the automation, so it needs no edit here. Gate: #328's workflow lives in this repo or in the shared workflows repo; #329's second part, exporting the four, is filed as its own issue if wanted, since it edits `R/`, `NAMESPACE`, `man/` and `_pkgdown.yml`.

### 11. Connectivity step and parameter reads

- [ ] Carried by move 10, #355

**Touches:** `R/frs_habitat.R`, `R/frs_params.R`, `R/frs_habitat_predicates.R`, `R/frs_habitat_overlay.R`, `R/frs_habitat_classify.R`, `R/frs_cluster.R`, `R/utils.R`, `man/frs_habitat_overlay.Rd`, `man/frs_habitat_species.Rd`, `man/frs_habitat_connect.Rd`, `man/frs_cluster.Rd`, `man/frs_habitat_partition.Rd`, `man/frs_habitat.Rd`, `NEWS.md`, `CLAUDE.md`, `tests/testthat/test-frs_habitat_connect.R`, `tests/testthat/test-frs_params.R`, `tests/testthat/test-frs_habitat_overlay.R`, `tests/testthat/test-frs_habitat.R`, `tests/testthat/fixtures/sql_baseline_323.rds`, `tests/testthat/helper-sql_baseline_323.R`, a new `data-raw/connected_waterbody_384.R`, a new `data-raw/logs/connected_waterbody_384/`

Five defects in what the connectivity step and the habitat readers take from their inputs. #352: the first `requires_connected` spawn rule decides the check for all of a species' spawning, and the waterbody arm ignores the named target. #349: a blank `cluster_direction` reads as `""`, so the default never applies and `frs_cluster()` stops. #330: `frs_habitat_species()`'s `lake_rearing` reads lakes only, while the long-format bucket reads reservoirs too. #351: the overlay's docs and a NEWS bullet say the indicator test is whitespace insensitive, and it trims spaces only. #352, #349 and #351 were found in #323's review and reach code link calls, so one before/after of link's suite and #323's committed SQL baseline cover #349 and #351. #352's per-rule option changes the waterbody arm SK and KO take (`.frs_connected_waterbody()`), which neither reaches: the baseline's connectivity record runs CO and BT only, so that option needs a test on the arm. And #330, from #319's review, shares `R/frs_habitat.R`; no test calls `frs_habitat_species()` today, so its reservoirs option needs a new one in `tests/testthat/test-frs_habitat.R`. #362, found while move 11 was built, is the same call's rule: `frs_habitat_species()`'s `<sp>_lake_rearing` still tests channel width on lake segments with no area floor, while `frs_habitat()`'s lake rearing is membership in a lake or reservoir of at least the L rule's `lake_ha_min` and nothing else (read on `origin/main` at 777c0f7, `R/frs_habitat.R`). When move 11 moved the `habitat-pipeline` walkthrough to the rules (lakes and reservoirs of at least 2 ha, no channel width), its coho lake rearing on the Byman-Ailport subbasin went from 13.3 km to 37.4 km, a gap #330's reservoirs and #362's rule make together. One change to that call closes #330 and #362 together, and one new test covers both. Gate: #352 one target per species (the loader refuses a second target or distance; SK and KO each carry two rules with the same one in the bundled rules, which link also ships) or a check per rule; #351 correct the two sentences, or widen the test, which changes which rows count; #330 and #362 together: the wide path reads the tables through `.frs_waterbody_tables("L")` and the floor through `.frs_rule_ha_min()` and drops the channel-width test, reusing the area join `build_wb_pred()` builds inside `frs_habitat_predicates()` (`R/frs_habitat_predicates.R`) or writing it inline (which also makes `CLAUDE.md`'s sentence on #330 false), or its roxygen says it is frozen at the old rule; no link code calls `frs_habitat_species()`, so neither option changes a link run; #349 treat `""` as missing at the two reads, or read the CSV with `na.strings` everywhere fresh reads it in `R/`, roxygen examples included. The habitat vignette and its data script read the file for `access_gradient_max` alone, so neither read needs changing. Waits on move 5, whose second pull request rewrites the key and insert batch 15 re-measures and the habitat joins #384 times, and on move 9, whose workflow is the link check. #384, found in the review of PR #383, is in the waterbody arm #352 may change (`.frs_connected_waterbody()`): its upstream spawning test inlines `rearing_segs` into a correlated `EXISTS`, which the planner runs once per spawning segment when it estimates the outer side at one row. Read in the seven plans captured for #382: it does run once per segment (713 to 1,408 runs, 0.8 to 1.2 ms each, 0.7 to 1.7 s in all), and each run finds the stream segments below it through the streams table's indexes, then reads the habitat table until one of them is rearing. `rearing_segs AS MATERIALIZED`, the fix the issue offers, reads the rearing set without those indexes, also stopping at the first match. Which is faster has not been timed, so both are, and not changing the statement is a valid outcome. The text is shared by both settings of `lake_adjacent`, so a change reaches sockeye under link's `default` bundle as well as the lake-adjacent case the title names. It is planned after #352's choice is made and starts from a `main` that holds PR #383. Done when, for #384: both texts are timed on the same inputs with the lake gate on and off, the sockeye or kokanee group with the most rearing segments among them and named in the plan; the segments they keep are identical; and the present text stays unless the new one is faster on the largest input and no slower on the rest beyond noise. Members add #384. Changed since: PR #348 brought link's rules (merged 2026-12-13), under which coho's L rule has no area floor and keeps `lake_rearing` only where coho spawning lies within 10 km, so this section's sentence on what `frs_habitat()`'s lake rearing is, and its 13.3 km and 37.4 km figures, describe the rules before it; the plan reads #330 and #362 against the rules `main` carries.

### 12. Vignettes on fresh's own outputs

- [x] Carried by move 11, #356 (merged in https://github.com/NewGraphEnvironment/fresh/pull/366)

**Touches:** `vignettes/`, `data-raw/example_byman_ailport.R`, `data-raw/vignette_habitat_pipeline.R`, `data-raw/bcfishpass_crossings.R`, `data-raw/bcfishpass_falls.R`, `inst/extdata/byman_ailport.rds`, `inst/extdata/byman_ailport_aoi.gpkg`, `inst/extdata/byman_ailport_subbasins.rds`, `inst/extdata/byman_ailport_subbasins_no_aoi.rds`, `inst/extdata/byman_ailport_habitat.rds`, `inst/extdata/subbasin_data.rds`, `R/frs_channel_width.R`, `man/frs_channel_width.Rd`, `R/frs_db_conn.R`, `man/frs_db_conn.Rd`, `.Rbuildignore`

#345: two vignettes read coho habitat, two read crossings or falls, and the habitat vignette's data script reads crossings, all from `bcfishpass` tables. #340: four `data-raw/` scripts and three vignette files describe one machine's database connection, and `frs_db_conn()`'s published example passes the same port. #346: the watershed layers the vignettes read carry no citation. #341: a habitat-vignette sentence says lake rearing uses channel width, and `frs_channel_width()`'s parity paragraph overstates its recipe. #342: the `.Rmd.orig` sources ship in the tarball. One regeneration of the vignette data and one re-knit of every vignette verify all five, and #345's choice decides what #340's headers say. A re-knit that runs fresh's classification shows output from before moves 5, 8 and 10, which is accepted. Gate: #345 read fresh's persisted outputs, or run fresh's classification with the bundled `falls.csv` and `crossings.csv`; #342 ship the sources or exclude them.

### 13. Local database build checks

- [x] Carried by move 12, #357 (merged in https://github.com/NewGraphEnvironment/fresh/pull/397)

**Touches:** `docker/load.sh`, `docker/README.md`, `tests/testthat/test-frs_fwapg_gate.R`, `tests/testthat/helper-db.R`, `tests/testthat/test-frs_migration_trial.R`, a new `data-raw/logs/bcfishobs_load_334/`, `CLAUDE.md`

#334: `docker/load.sh --bcfishobs` runs `make all`, and bcfishobs has had no Makefile since October 2024, so stage 4 fails. #336: the fwapg gate folds the head-case measure and the watershed fix into one key, and `CLAUDE.md`'s `FRESH_FWAPG_TRIAL` example names a migration that carries only the second. One scratch fwapg built from `docker/` with `--bcfishobs` verifies the loader and runs the gate under `FRESH_FWAPG_CURRENT=true`. The scratch build is a second instance set up exactly as `docker/README.md`'s "A second instance" does, with every variable that section exports (its own compose project and image among them). Without its own project, compose would recreate the existing database's container from the changed values, and without the image an older pin in `docker/.env` would build it on the old image. Gate: #336 key each gated test on its own behaviour, point the trial example at the rework's branch, or carry the rework onto the fwapg branch the loader builds (work in the fwapg fork); #334 call `process.sh` and stop it before it publishes, or repeat its two load steps in fresh's loader. Waits on no move: it shares only `CLAUDE.md` with moves 5, 8, 10 and 14.

### 14. Move an existing local fwapg, and rebuild the lut

- [ ] Carried by move 13, #358

**Touches:** a new `data-raw/fwapg_move_335.R`, a new `data-raw/logs/fwapg_move_335/`, `research/fwapg_channel_width.md`

#335: an existing local fwapg is still on the old image (GEOS 3.9.0), so moving it means a collation rebuild, a PostGIS extension update and a before/after of link's outputs. #304: a database built on arm64 misses lut rows whose stream midpoint lies on a watershed edge (2,835 in 239 groups); the fix is the lut's fallback predicate in fwapg, open there, after which the lut is rebuilt and its per-group Parquet copy re-published. #304's third ask, listing the other derived tables built under GEOS 3.9.0, is read against its own later measurement, which puts the miss in the architecture rather than the GEOS version: only the lut uses a spatial predicate in fwapg's load. #335's last step is the same rebuild, so the move waits for the fwapg fix and pays for one before/after of link's outputs, over one window with link runs stopped. Gate: a change to the owner's machine and its database; whether to bring the database's fwapg functions current in the same window; re-publishing the Parquet copy. In flight elsewhere: fwapg has a second, larger lut gap open (segments with no lookup row at all; search `repo:NewGraphEnvironment/fwapg is:open fwa_streams_watersheds_lut`), which the same rebuild would pick up if it lands first.

### 15. Whole-group persist key

- [ ] Carried by move 10, #355

**Touches:** `R/utils.R`, `R/frs_habitat_classify.R`, `man/frs_habitat_classify.Rd`, `tests/testthat/test-utils.R`, `tests/testthat/test-habitat_key_322.R`, `NEWS.md`, `research/id_segment_identity.md`

#353: a whole-group `frs_habitat_classify()` from a streams table with no `linear_feature_id` into a habitat target that has the column writes every row with a NULL parent. `.frs_persist_delete_key()` returns `watershed_group_code` for a whole-group job before it compares the two tables' `linear_feature_id`, so the one-sided refusal a custom-AOI job meets never runs, and the insert leaves the column out (read on `origin/main` at e3186ad). A later custom-AOI run into that target is refused by the NULL-key guard, and the unique key move 5 adds does not constrain a row holding a NULL. The chooser has four callers: the habitat target, the `near_river` guard, the delete statement and `to_streams`' persist. The `to_streams` writer has the same hole (it adds a source's missing columns to the target, never the reverse), though `frs_habitat()`'s working table always carries the column. The `near_river` writer already refuses a one-sided `linear_feature_id` for every job, so a classify meets #353 only with no `near_river` walk, or with a `near_river` table that lacks the column too. Found while move 5 was built and named there, so it joins a move other than move 5. Move 5's second PR moves the key and the insert to the segment's extent and edits the same lines, so this batch re-measures #353 on `main` after that PR merges. link calls `frs_habitat_classify()` with no `wsg_code`, so it never reaches the whole-group branch and neither option changes a link run. Gate: refuse, as the custom-AOI branch does, in the chooser (every writer) or in classify alone; or take the insert's column list from the target and refuse only when the source cannot supply a column the target has, which changes `research/id_segment_identity.md`'s sentence that one table carrying the column while the other does not is an error.

### 16. An exported API for the internals link calls

- [x] Carried by move 14, #370 (merged in https://github.com/NewGraphEnvironment/fresh/pull/388)

**Touches:** `R/frs_habitat.R`, `R/frs_habitat_predicates.R`, `R/utils.R`, `NAMESPACE`, `_pkgdown.yml`, `man/frs_habitat_connect.Rd`, a new `man/frs_habitat_models.Rd`, a new `man/frs_near_river_specs.Rd`, a new `man/frs_sql_num.Rd`, `tests/testthat/link_internals.R`, `tests/testthat/test-link_contract.R`, a new `tests/testthat/test-link_exports.R`, `NEWS.md`, `CLAUDE.md`

#365: link reaches three fresh internals through `getFromNamespace()`: `.frs_habitat_models()` and `.frs_sql_num()` (`R/utils.R`), and `.frs_near_river_specs()` (`R/frs_habitat_predicates.R`); its three call sites in `R/` were read at link's `origin/main` on 2026-12-20. It reached a fourth, `.frs_run_connectivity()` (`R/frs_habitat.R`), until link PR #599 (merged 2026-12-11) moved it to the exported `frs_habitat_connect()`. `tests/testthat/link_internals.R` still lists that fourth, so the two lists differ today: the `link-tests` run on PR #383 reports it as "fresh only". #365's body, `CLAUDE.md`'s note on `.frs_run_connectivity()`'s seven formals, the first test in `tests/testthat/test-link_contract.R` (which expects the four names) and the first in `tests/testthat/test-frs_habitat_connect.R` (which says link pins that internal's formals) still name it as one link calls. Move 9 pinned them with a contract test and the `link-tests` workflow; this batch is #329's second part, split from move 9 because exporting edits `R/`, `NAMESPACE`, `man/` and `_pkgdown.yml`. `.frs_sql_num()` is a SQL formatting helper link may be better served copying. Each export is a new function beside its internal: the internal keeps its name, its formals and its callers in `R/`, so the contract test and the workflow keep passing through the change, and no other `R/` file moves. The exports' formals are pinned in a test of their own, never added to `frs_link_internals`, which `.github/scripts/link_tests.R` compares entry by entry with link's list. The build files link's side as its own issue in link (its list drops each internal at a `fresh (>=)` floor), and a fresh issue naming move 14 to retire the internals once link's floor is released, placed nowhere in this file. No link open issue or pull request names this work (searched `repo:NewGraphEnvironment/link is:open getFromNamespace` and `fresh internals`). The planned `man/` names follow whatever the gate names the exports. Done when: each of the three is exported, has an exported `frs_` equivalent, or is named for link to copy; `test-link_contract.R` passes unchanged; the link issue and the retirement issue are filed and linked from #365. Gate: which of the three become exports as they are, which get an `frs_` equivalent (and its name), and which link copies instead. Waits on no move: it shares files with moves 5, 8, 10 and 12, and needs none of their code, since each export sits beside an internal whose name and formals are pinned. Nothing here is a defect, so it ranks below each.

### 17. Vignette bundles on the synced habitat rules

- [x] Carried by move 15, #374 (merged in https://github.com/NewGraphEnvironment/fresh/pull/377)

**Touches:** `data-raw/vignette_shared.R`, `data-raw/vignette_fwa_network_query.R`, `data-raw/vignette_subbasin_query.R`, `inst/extdata/fwa_network_query.rds`, `inst/extdata/subbasin_data.rds`, `vignettes/fwa-network-query.Rmd`, `vignettes/subbasin-query.Rmd`

#372: the `fwa-network-query` and `subbasin-query` bundles were built on the habitat rules fresh bundled up to 0.60.1. PR #348 (merged 2026-12-13, v0.61.0) brought link's rules into `inst/extdata/parameters_habitat_rules.yaml` (coho's lake and wetland rules lose their area floor and keep their `lake_rearing` or `wetland_rearing` flag only where coho spawning lies within 10 km; the 1050 / 1150 rule takes the gradient and width thresholds) and added a sentence to each vignette saying its bundle was classified on the rules fresh bundled up to 0.60.1. Both scripts load the source tree and call `frs_habitat()` through `data-raw/vignette_shared.R` with no rules file of their own, so a rerun from a checkout of `main` is the rebuild. One choice is the plan's: the 10 km spawning check reads only the job's own streams (the connectivity step's documentation in `R/frs_habitat.R`), and `vignette_habitat_run()` limits the job to the area's segments, so a lake whose connecting spawning lies outside the area loses `lake_rearing`; the plan either says so in each vignette's prose or classifies a wider network and keeps the area's rows. The plan drops `data-raw/vignette_shared.R` and the two scripts from this line if it edits none of them; `data-raw/vignette_habitat_pipeline.R` sources that file but calls none of the functions the rebuild would change. Every count the two vignettes print is an inline value read from its bundle, so the re-check is the prose around those values (coho's L rule still feeds `rearing` with no floor, so the rearing count can grow) and the sentence about the rules. `subbasin-query`'s script reads the road layers and fish observations from a second database named by `LAYERS_PG*` where the first lacks them, so the build needs both databases reachable. `habitat-pipeline` is not part of this: its walkthrough keeps its own 2 ha lake rule, and its text says so. The NEWS line is left to `/gh-pr-merge`, which writes it, so this batch lists no `NEWS.md` and does not wait on moves 10 and 14, which do. A rebuild shows output from before moves 5, 8 and 10, which may each move these numbers again; that is accepted, as batch 12 accepted it. In flight elsewhere: the rules-sync workflow opens a new pull request at its weekly run (Thursdays, 12:00 UTC) whenever link's rules differ from fresh's, and a change to link's rules before this move is built changes what it rebuilds on. link has no open issue or pull request changing the rules today (searched `repo:NewGraphEnvironment/link is:open parameters_habitat_rules` and `rules.yaml`). Done when: both bundles are rebuilt on the rules `main` carries, a second run of each script leaves git clean, both vignettes knit and say their bundles are classified on the rules fresh bundles, with no version qualifier, and the prose around each count reads true against the new bundle.

### 18. The subbasin-query bundle on the synced habitat rules

- [x] Carried by move 16, #379 (merged in https://github.com/NewGraphEnvironment/fresh/pull/381)

**Touches:** `inst/extdata/subbasin_data.rds`, `vignettes/subbasin-query.Rmd`

#376: the `subbasin-query` half of batch 17, split from move 15 because no database reachable when that build ran held the road, forest service road and railway layers `data-raw/vignette_subbasin_query.R` reads from its `LAYERS_PG*` database (which also needs the FWA stream network). Read on 2026-12-14: a database reachable from the planning session holds all three, with rows and every column the script reads, and the FWA network; the local fwapg built from `docker/` holds none of the three, as before. Move 15's plan left naming that database to the owner, since it supplies a public bundle's layers; the owner chose it at this pass's plan gate (2026-12-15), and the build checks it still holds all four tables before the rerun. #376's body carries the plan: rerun the script with `LAYERS_PG*` set, commit the bundle, run it again for `unchanged` with git clean; no script edit (move 15 measured 10 lake-only segments in this area, so the "Lake rearing" class stays); replace the vignette's "bundled up to version 0.60.1" with the rules it bundles, and add what move 15 measured here (the 10 km spawning check loses nothing: 0 of the area's 2,167 segments differ against a whole-group run; a segment both rearing and lake rearing is counted and drawn once, as rearing). #372 is named here too: PR #377 rebuilds its `fwa-network-query` half and leaves it open for this piece, so this batch's pull request closes it. Every count the vignette prints is an inline value read from its bundle, so the re-check is the prose around those values and the figure caption. Waits on move 15, which lists the same two files; its pull request (merged 2026-12-15) edited neither. A rebuild shows output from before moves 5, 8 and 10, which is accepted, as batches 12 and 17 accepted it. The NEWS line is left to `/gh-pr-merge`. Decided at the gate: the database the planning session's lookup found supplies the three layers. Done when: the bundle is rebuilt on the bundled rules, a second run leaves git clean, the vignette knits, says its bundle is classified on the rules fresh bundles with no version qualifier, and its prose reads true against the bundle.

### 19. Fish observations and the break finder's arguments

- [ ] Carried by move 17, #398

**Touches:** `R/frs_break.R`, `R/frs_feature_find.R`, `R/frs_feature_index.R`, `R/frs_network.R`, `man/frs_break_find.Rd`, `man/frs_break_validate.Rd`, `man/frs_feature_find.Rd`, `man/frs_feature_index.Rd`, `tests/testthat/test-frs_break.R`, `tests/testthat/test-frs_network.R`, `data-raw/vignette_subbasin_query.R`, `vignettes/subbasin-query.Rmd`, `inst/extdata/subbasin_data.rds`, `CLAUDE.md`

#390: the subbasin script, its vignette and the examples of `frs_feature_find()` and `frs_break_validate()` read `bcfishobs.fiss_fish_obsrvtn_events_vw`, which bcfishobs no longer fills. On a local fwapg read on 2026-12-22 the view holds 0 rows and `bcfishobs.observations` 375,962. `frs_default_cols()` already has an entry that matches `observations`, and the table has all ten columns it names, so only the entry for the old view is stale. The table calls its codes `wscode` and `localcode`, and `frs_network()` already takes those names (`wscode_col`, `localcode_col`), so the script and the vignette pass a table specification and no function gains an argument. `frs_break_validate()`'s examples change only the table name; `frs_feature_find()`'s also takes `observation_key`, the table's primary key, as `col_id`, and `frs_feature_index()`'s follow-on example names the column that call writes (`feature_id`). `frs_default_cols()` lists `fish_observation_point_id` first for `observations`, and the script sorts rows by their columns in order, so the plan says whether the table specification names its own `cols` without that id. Nothing fresh stores is keyed on `observation_key` or `fish_observation_point_id`, which both change between source refreshes. The bundle is rebuilt once: the roads, forest service roads and railway still come from the `LAYERS_PG*` database, the one the owner chose for move 16 (#379), and the text says what changed on the map. #394: `?frs_break_find` says `classes` overrides `threshold`, and the code does the reverse. The suggested fix refuses a call that gives both. No call in fresh or in link's `R/` or `data-raw/` gives both (read 2026-12-22), so refusing changes no link run; link's suite is still run before and after. If move 8 has merged, its frozen default statements (`test-sql_baseline_85.R`) show that a call with one argument sends the SQL it did. Waits on move 12, whose loader fills the table in a database `docker/` builds; #394 needs nothing from it and waits only because it shares the move. Done when: no script, example or vignette in fresh reads the old view; a second run of the script leaves git clean and the vignette knits and says what changed on the map; a call giving both `threshold` and `classes` does what the help page says, with a test. Members: #390, #394.

### 20. A second checkout's docker compose

- [ ] Carried by move 17, #398

**Touches:** `docker/README.md`, `docker/docker-compose.yml`, a new `docker/compose.sh` (only if the names are derived)

#389: compose takes its project name from the directory, which is `docker` in every checkout, and the compose file fixes the container name and port. So a bare `docker compose` command in a worktree addresses the first checkout's running database, on the default image and with an empty data directory of its own. `docker/README.md`'s "A second instance" gives the exports that avoid it and says that without the project name a command addresses the first database, but only for a second instance started from the same directory: it never says that a second checkout or a worktree does the same, nor that a worktree has no `docker/.env`. Gate: say that in the README alone, or also derive the default project and container name from the checkout. Deriving them needs a small wrapper script or a generated `docker/.env`, since a compose file cannot compute a name from its path. It also renames the container of every existing database: six scripts in link's `data-raw/` name the present one, four of them in commands they run or defaults they set, one link test pins it, and scripts in other repos use it, so that option needs changes outside fresh and a migration note. Any check uses `docker compose config`, which starts nothing, never `up`, `run` or `down` against the first database. Done when: the README says what a bare command from a second checkout reaches, and, if the names are derived, `docker compose config` in two checkouts names two projects and two containers. Members: #389.

### 21. Retire the internals link used to call

- [ ] Carried by move 18, #387

**Touches:** `tests/testthat/link_internals.R`, `tests/testthat/test-link_contract.R`, `tests/testthat/test-link_exports.R`, `.github/scripts/link_tests.R`, `.github/workflows/link-tests.yaml`, `R/utils.R`, `R/frs_habitat_predicates.R`, `R/frs_habitat_classify.R`, `tests/testthat/test-utils.R`, `tests/testthat/test-near_river_inherit.R`, `tests/testthat/test-near_river_rules.R`, `data-raw/rear_wetland_floor_check.R`, `CLAUDE.md`

#387: move 14 added an export beside each of the three internals link takes with `getFromNamespace()`. Once link calls the exports, fresh's list of those internals, the test that pins them and the step of the `link-tests` workflow that compares the two lists guard nothing. The run of link's suite against both freshes stays. The issue's body is the plan's source, and it is its own umbrella. `R/frs_habitat_classify.R` calls `.frs_habitat_models()` and `.frs_near_river_specs()`; `test-utils.R` and `data-raw/rear_wetland_floor_check.R` call the first, and the two `near_river` test files the second. So those five change only if one of the two folds into its export; `.frs_sql_num()` has callers across `R/` and its export refuses input the internal answers, so it probably stays. Waits on link's release that calls the exports: retiring an internal while a released link still takes it stops that link's runs. Done when: link's list of fresh internals is empty in a release, fresh's list and contract test are gone, and link's suite passes on the branch as on `main`. Members: #387.

### 22. The feature index on the table the finder writes

- [ ] Carried by move 19, #403

**Touches:** `R/frs_feature_index.R`, `man/frs_feature_index.Rd`, `tests/testthat/test-frs_feature_index.R`, `dev/mutation_sweep_sites_feature_index.csv`, `NEWS.md`

#402: `?frs_feature_index` takes its features "from `frs_feature_find()`", and the call stops with `column f.wscode_ltree does not exist`, because the finder writes no watershed codes. A second documented path fails in the same query: with no id column the help says the function "uses row position", and it reads `f.ctid` through a subquery that does not carry it (`column f.ctid does not exist`; both run on 2026-12-24). The tests build their own features table, with codes and an id, so neither is reached. Settled here, as mechanism: `frs_feature_index()` looks the codes up when the features table lacks them, and leaves the caller's table as it found it. Having `frs_feature_find()` write them would add two columns to a table `frs_network_segment()` and `frs_habitat_access()` also build and read. The existing lookup, `.frs_enrich_breaks()`, alters the table it is given, and its default arm ends a segment at its own `upstream_route_measure`, which can stop millimetres short of the next segment's start; the plan takes the segment's top from the next segment's start, as that helper's other arm does, and says how many features found no segment. It reads `whse_basemapping.fwa_stream_networks_sp`, as that helper does, so its test uses real FWA rows where the present fixture's blue lines are invented. The label filter is applied before the lookup is joined, since a filter naming `blue_line_key` is ambiguous after it. Every one of the 4,332 observations in the Bulkley and Adams groups finds a segment by either rule, so a test of the gap needs a made-up feature. Row position is used only when the caller leaves `col_feature_id` at its default: a column the caller names and the table lacks is refused, since it would otherwise return row positions in place of ids. A view has no row position and is refused too, as is a table with only one of the two codes. Every refusal comes before the `DROP`. A features table that carries the codes and the id column gets the statement it gets today, NULL codes included, which match on their own line only. No repo calls either function outside fresh, and link's modelling path does not reach them, so no link run changes. Move 17 corrects the names in this function's example and leaves it failing, so this batch runs the corrected pair of calls itself, whichever merges first. Done when: a test runs `frs_feature_find()` and then `frs_feature_index()` in both directions, with a feature on another blue line that only the codes can match, and fails without the lookup; a feature in a gap is counted in the message and matched on its own line only; a filter on `blue_line_key` works with the lookup; a table with no id column returns arrays; an absent column the caller named, a view with no id column and a table with one code are each refused by name, with an existing `to` left in place; the features table has the columns it had before the call; the statement for a table with codes and an id is the same text as before. Members: #402.

### 23. The downstream walk's record re-verified

- [ ] Carried by move 19, #403

**Touches:** `research/fwa_downstream_walk.md`, `data-raw/network_features_prefilter.R`, `data-raw/network_features_exists.R`, a new `data-raw/fwa_downstream_counts_399.R`, a new `data-raw/logs/fwa_downstream_399/`, `CLAUDE.md`, `tests/testthat/test-frs_network_features-local.R`

#399: the research file on `FWA_Downstream()` was first verified on 2026-10-21, and its check flags the age. Both `network_features` scripts capture the walk's SQL by replacing `frs_db_query()`, which `frs_network_features()` has not read through since #244 (read on `origin/main` at ac86f09c), so the capture moves first, for the new form only. #399's checklist is the scope, the installed function's body and the SETN rerun included. The counts with no kept query get one, in the new script (the Bulkley and province-wide counts, and the answer pairs of CHWK, SAHD, UPET and UTRE), so the next re-verification is a rerun. The 6 of 2,462 cannot have one: its reference walk is not kept in this repo, so it rests on the kept log, keeps its date, and is corrected from it (the six differ by 24 to 67 m, not 14 to 67). The new script takes the 2,426 and the 238 itself, because `data-raw/near_river_check.R` writes over its October record. Both `network_features` scripts append to their own old logs unless `NF272_OUT` and `NF281_OUT` point at the new folder. `CLAUDE.md` changes only if the ratio it quotes or the count of blue lines with two wscodes does, and the header of `tests/testthat/test-frs_network_features-local.R` only if the SKGT pair count does. A count can be re-derived at any time. A timing is re-taken only on an idle server, checked in `pg_stat_activity`, and otherwise keeps its old date, which is a valid outcome: move 5's build and link's suite use the same database. Each number says which database image it was taken on, and move 13 is not waited on: moving the image changes no count of codes, and the two geometric statements (the connectors inside their polygons, the 17.8 km gap) carry their image. Done when: every section has its own `**Verified:**` date with the oldest first in the header; each count has a kept query or is named as resting on the kept log; each script's new capture is proved by a run of one small group in which the forms agree (the prefilter script gains the same override for a busy server the other has), and the full default run is made only when the timings are retaken; the research-file check no longer flags the file, or the section still holding an old date is named with its reason. Members: #399.

### Singles, tracks and closures, 2026-12-24

- Tracks: gradient (`track:gradient`) keeps #391, #392 and #393. #391 can start: move 8, whose frozen statements it reuses, merged on 2026-12-23.

### Singles, tracks and closures, 2026-12-22

- Tracks: gradient (`track:gradient`) keeps #391, #392 and #393. #391's build reuses the statements move 8 freezes, so it starts after move 8 merges.

## Singles

- #265: **waiting** on fwapg's decision on the default downstream walk (NewGraphEnvironment/fwapg#36).
- #41: spyda design placeholder; closes when that repo exists.

## Closed and transferred

- #64: closed, done: `frs_habitat()` runs each group's job in mirai workers (PR #94).
- #73: closed, done: the org's database skill registers a `db-local` MCP on demand.
- #243: closed, done: tibble is in Suggests (50f3fa4).
- #256: closed, superseded by #255's roadmap task.
- #295: closed, done: NEWS and CLAUDE.md were corrected; #231's paragraph was edited in this pass.
- #231: closed, superseded: #242 and #225 done, #277 parts 1-3 done, the rest in batches 1 and 2.
- #232: closed, superseded by batch 6.
- #233: closed, superseded by batch 5.
- #235: closed, superseded: #64 done, #199, #65 and #167 on the speed track (#199 closed since).
- #236: closed, superseded: #227 in batch 9, #85 in batch 8, #105 a single (closed since).
- #258: closed, no longer wanted: the owner decided at move 6's plan gate (2026-12-03) to build nothing, since link fixed the case that prompted it on its own side.
- #44: closed, not planned (2026-12-11): no spyda repository exists and nothing consumes configurable column names; #41 holds the spyda design.
- #105: closed, not planned (2026-12-11): nothing in fresh or link reads feature-code categories, and the eligibility work that would have used them is closed.
- #199: closed, done (2026-12-11): the SSD planner settings landed in #200 (`docker/docker-compose.yml`, `tuning.md`).
- #246: closed, done with option 1 (2026-12-11): `R/frs_channel_width.R` documents that placeholder and unmapped segments stay NULL unless `value` is given.
- #374: closed since the report: move 15's umbrella, closed by PR #377's merge (2026-12-15).
- #382: closed since the report: PR #383 carried its fix and closed it on merge (2026-12-20).
- #257: closed (2026-12-22): split into #391, #392 and #393 when move 8 was planned.
- #365, #370: closed since the report: move 14's member and umbrella, closed by PR #388's merge (2026-12-23).
