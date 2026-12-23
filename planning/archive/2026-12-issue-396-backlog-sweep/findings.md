# Findings — Backlog sweep 2026-12-22 (#396)

## Issue context

**If we do it:** this repo's `planning/backlog.md` places every open issue in a move again, so the next move can be started. **If we never do:** the issues filed since the last sweep stay in no move, and nothing starts them.

A backlog sweep, run as planned work (`/backlog-sweep`, "At scale the sweep is planned work"). Its plan session runs the sweep's steps 0 to 4 and parks the report as its plan. The report goes to the owner, whose yes is the go. The build then writes `planning/backlog.md`, files the umbrella issues, comments each agreed closure's reason, and opens one pull request that closes this issue and the agreed closures when it merges. A no closes this issue, with the owner's words as its comment, and the next sweep reads them.

Start it with `/planning-init <this issue> park review`.


## Frozen set

#41
#65
#85
#167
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
#370
#384
#387
#389
#390
#391
#392
#393
#394
#396

## What each unplaced issue rests on (2026-12-22, `origin/main` at e7efe4a9)

- **#387:** `tests/testthat/link_internals.R` on `main` lists four internals; PR #388 drops the stale fourth and adds `test-link_exports.R`. The two readers of the list are `test-link_contract.R` and `.github/scripts/link_tests.R`. `.frs_habitat_models()` and `.frs_near_river_specs()` each have one caller in `R/`, both in `R/frs_habitat_classify.R`; three test files and `data-raw/rear_wetland_floor_check.R` call them too. The link issue for its side is open.
- **#389:** `docker/docker-compose.yml` sets `container_name: ${FRESH_DB_CONTAINER:-fresh-db}` and no project name. Six scripts in link's `data-raw/` name it (`git grep` at link's `origin/main`; the code search missed two): `state_clean.sh` and `study_area_hosts.sh` in commands, `pretest_history_load.sh` and `schema_consolidate.R` as a default, `study_area_run.sh` in a message, and one more in a comment. `tests/testthat/test-study_area_hosts.R` pins it, and scripts in other repos use it. `docker compose down` leaves the data: the directory is a bind mount.
- **#390:** read on a local fwapg: the view holds 0 rows, `bcfishobs.observations` 375,962. The table has `wscode` and `localcode`, and every column `frs_default_cols()` names for `observations`. The issue says that entry is missing; it is at `R/frs_network.R`, below the one for the old view. `frs_network()` takes `wscode_col` and `localcode_col` in a table specification. `frs_break_validate()` and `frs_feature_find()` read only blue line, measure and an id; the table's primary key is `observation_key`. `inst/issues/design-habitat-models.md` also names the old view three times; it is a design record, and the plan may leave it.
- **#390 and move 12:** move 12's branch adds a loader flag that fills the table, a README section that says to read it, and a `CLAUDE.md` sentence saying the script's view stays empty.
- **#391, #392, #393:** label `track:gradient`; the track's umbrella lists all three. #391 asks for the finders' statements to stay as the baseline move 8 freezes, which is on PR #395's branch.
- **#394:** `.frs_break_find_attribute()` takes the class path only when `threshold` is NULL. `frs_break()` passes no `classes`. No call in `R/`, `data-raw/`, `vignettes/` or `tests/` gives both, and none of link's three calls does (`R/lnk_pipeline_prepare.R` and two `data-raw/` scripts).

## State of the open moves (2026-12-22)

- Move 5 (#322): PR #360 merged on 2026-12-04 and carried the first of two pull requests. The `in-flight` label names that branch. Origin does not have it; no open pull request, worktree on this Mac or session listed on either Mac carries the second piece.
- Move 8 (#325): PR #395 open, checks passing. Move 14 (#370): PR #388 open, checks passing. Move 12 (#357): being built.
- Move 13 and #265: the fwapg issues they wait on are open.

## Checks over the draft

- `unplaced` over the frozen set prints #396 alone.
- `lanes` adds 11 clashes (2 ordered) and 2 free pairs with move 13, no `UNKNOWN`.
- `tick` on a copy: all eight open moves tick cleanly.

## Errors Encountered

| Error | Resolution |
|-------|------------|
| The code search for the container name missed two of link's scripts | `git grep` at link's `origin/main` (review, finding 2) |
