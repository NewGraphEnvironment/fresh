# Findings — Backlog move 17: fish observations, the break finder's arguments and a second checkout's database (#398)

## Read while planning (2026-12-24, at ac86f09c, fresh 0.63.1)

"First database" is a local fwapg built from `docker/`; "second database" is the one named by `LAYERS_PG*`.

### Fish observations (#390)

- First database: `bcfishobs.observations` 375,962 rows, `fiss_fish_obsrvtn_events_vw` 0. The table has every column the examples and the vignette name.
- `frs_network(tables = "bcfishobs.observations")` fails (`column s.wscode_ltree does not exist`); with `wscode_col` and `localcode_col` named it returns 172 rows for the vignette's area, no duplicate `observation_key`, and two calls sorted by `vignette_rows_sort()` are identical.
- Present bundle against that result: rows 117 and 172; coho rows 27 and 21; distinct coho positions 8 and 15, 7 shared. Both hold 8 rows more than 200 m outside the subbasin polygon, since the selection is by network.
- `fish_observation_point_id` does not identify an observation across editions: of the 172 rows, 154 ids are in the first database's source table, and 18 of those carry the same species there.
- The corrected examples on session temp tables: `frs_feature_find()` wrote 446 rows with 446 ids for one stream; `frs_break_validate()` removed rows with each `where`.
- `frs_feature_index()` on that table fails: `column f.wscode_ltree does not exist`. Its id argument is not the cause. Filed as #402.
- The second database refused connections, so whether its road and railway layers still read as they did was not checked.

- Outside fresh, one data script in gq names the old view in an `frs_network()` call. That call gives no connection, so it already fails on current fresh.

### Break finder (#394)

- `.frs_break_find_attribute()` takes the class path only when `threshold` is NULL. The five calls inside fresh (`frs_habitat()` twice, its legacy path, `frs_habitat_access()`, `frs_break()`) each give one argument.
- link at b3b2dacd: `R/lnk_pipeline_prepare.R` and two `data-raw/` scripts, all `classes` alone. An org code search found no other caller.

### Second checkout (#389)

`docker compose config`, nothing started, Compose 2.15.1:

| | first checkout | this worktree |
|---|---|---|
| project | `docker` | `docker` |
| container | `fresh-db` | `fresh-db` |
| image | the older one its `docker/.env` names | the compose file's default |
| data directory | its own `docker/postgres-data` | the worktree's `docker/postgres-data`, which does not exist |

The fwapg and bcfishobs clone paths are relative to the checkout too: a copy of the compose file elsewhere resolved both beside itself. They match here only because the two checkouts are siblings.

With only `COMPOSE_PROJECT_NAME` set, the project changes and the container name does not. The running container's `com.docker.compose.project.working_dir` label names the checkout that started it.

## Issue context

**If we do it:** the subbasin vignette and the help pages read fish observations from the table that holds them, a call that gives `frs_break_find()` two ways to find breaks is no longer answered with the wrong one, and the README says that a bare `docker compose` command from a second checkout reaches the first one's database. **If we never do:** the examples find no fish, the call goes on returning one threshold's breaks when classes were asked for, and one `docker compose down` in a worktree can stop and remove the running database's container, or a `run` can start one on another image over an empty data directory.

This is move 17 of `planning/backlog.md` (#396). Run `/planning-init <this issue>`: its batches are the scope, one phase per batch, one PR.

When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move 17, and places it nowhere in `planning/backlog.md`: the next `/backlog-sweep` reads it as unplaced, and folds it into a move other than this one.

Waits on move 12 (#357): its loader fills `bcfishobs.observations` in a database `docker/` builds, which #390's text will say. #394 and #389 need nothing from it and wait only because they share the move. A shared file is no wait, so moves 5 (#322), 8 (#325), 10 (#355) and 14 (#370) are not waited on.

## Batch 19: Fish observations and the break finder's arguments

**Why here:** both edit `R/frs_break.R`'s help and `tests/testthat/test-frs_break.R`. #390 was split from move 12, and #394 was found while move 8 was reviewed.

**Touches:** `R/frs_break.R`, `R/frs_feature_find.R`, `R/frs_feature_index.R`, `R/frs_network.R`, `man/frs_break_find.Rd`, `man/frs_break_validate.Rd`, `man/frs_feature_find.Rd`, `man/frs_feature_index.Rd`, `tests/testthat/test-frs_break.R`, `tests/testthat/test-frs_network.R`, `data-raw/vignette_subbasin_query.R`, `vignettes/subbasin-query.Rmd`, `inst/extdata/subbasin_data.rds`, `CLAUDE.md`

**To decide at the gate:** nothing for the owner. Settled in the build:

- #390: `frs_network()` already takes the table's own code columns (`wscode_col = "wscode"`, `localcode_col = "localcode"`), so the script and the vignette pass a table specification and no function gains an argument. `frs_break_validate()`'s examples change only the table name; `frs_feature_find()`'s also takes `observation_key`, the table's primary key, as `col_id`, and `frs_feature_index()`'s follow-on example names the column that call writes (`feature_id`). `frs_default_cols()` already has an entry that matches `observations`; whether the one for the old view goes is the plan's.
- #390: `frs_default_cols()` lists `fish_observation_point_id` first for `observations`, and the script sorts rows by their columns in order, so the plan says whether the table specification names its own `cols` without that id.
- #390: nothing fresh stores is keyed on `observation_key` or `fish_observation_point_id`, which both change between source refreshes.
- #390: the rebuild still reads the road, forest service road and railway layers from the `LAYERS_PG*` database, the one the owner chose for move 16 (#379); the build checks first that it can reach it.
- #394: refuse a call that gives both `threshold` and `classes`, the issue's suggestion. No call in fresh or in link's `R/` or `data-raw/` gives both (read 2026-12-22). Read link's again before changing it, and run link's suite before and after.

**Done when:** no script, example or vignette in fresh reads the old view; a second run of the script leaves git clean and the vignette knits and says what changed on the map; a call giving both arguments does what the help page says, with a test.

| issue | title |
|---|---|
| #390 | Fish observation examples and the subbasin vignette read a bcfishobs view that is no longer filled |
| #394 | frs_break_find(): help says classes overrides threshold, the code does the reverse |

## Batch 20: A second checkout's docker compose

**Why here:** a small change to `docker/`'s own files, found while move 12 was planned. It shares `docker/README.md` with move 12.

**Touches:** `docker/README.md`, `docker/docker-compose.yml`, a new `docker/compose.sh` (only if the names are derived)

**To decide at the gate:**

- #389: say in `docker/README.md` alone that a second checkout reaches the first one's database (today it says so only of a second instance started from one directory); or also derive the default project and container name from the checkout. Deriving them needs a small wrapper script or a generated `docker/.env`, since a compose file cannot compute a name from its path. It also renames the container of every existing database: six scripts in link's `data-raw/` name the present one, four of them in commands they run or defaults they set, one link test pins it, and scripts in other repos use it, so that option needs changes outside fresh and a migration note.

Any check uses `docker compose config`, which starts nothing. Never run `up`, `run` or `down` against the first database.

**Done when:** the README says what a bare command from a second checkout reaches; if the names are derived, `docker compose config` in two checkouts names two projects and two containers.

| issue | title |
|---|---|
| #389 | docker compose run from a second checkout addresses the first checkout's database |




## Measured in the build (2026-12-24)

- **Bundle, old against new:** every element `identical()` except `result$fish_obs`: 117 to 172 rows, coho rows 27 to 21, distinct coho places 8 to 15 with 7 shared. A second run printed `unchanged`.
- **Second database:** it refused connections when the build started and was opened by the owner. All three road and railway tables held rows, and they gave the same roads, forest service roads and railway as before.
- **Corrected examples, on session temp tables for the Bulkley group:** `frs_feature_find()` wrote 3,889 rows with 3,889 ids; `frs_break_validate()` took 2,524 breaks to 2,473 (coho or chinook) and to 2,430 (5 or more since 1990). `frs_feature_index()` on the first still fails (#402).
- **#394:** the new test failed on the code without the check (the call was accepted and dropped `to`), and passes with it.
- **link's suite (94bc8293), fresh `main` against the branch:** 1,822 tests each, same names. One differed: an error on the `main` side only, a fixed-name schema dropped under it by another run on the same database. That file and the two that share a schema name were run again, one side after the other: 336 expectations each, none failing.
- **fresh's suite:** 990 tests on `main`, 991 on the branch (the new one), none failing, the same 7 skipped.
- **lintr:** 2,028 on `main`, 2,027 on the branch.
- link's `main` no longer lists any fresh internal, on either side of the comparison. That is what move 18 (#387) waits on, once released.

### After merging `main` (0.64.0 and 0.64.1)

- The second database was still open after 0.64.0 came in: the script printed `unchanged` on the merged code. 0.64.1 changes only `frs_feature_index()`, which the script does not call.
- 0.64.1 fixes #402, so the corrected `frs_feature_index()` example no longer stops.
- A first pass of both suites on the merged tree ran without a database, which had been stopped meanwhile, and 279 of fresh's tests skipped. It is not counted. The runs below are after it was started again.
- **fresh's suite, `main` 0.64.1 against the branch, database up:** 1,029 tests and 1,030 (the new one), none failing, the same 7 skipped, every shared test with the same expectations.
- **The find and index examples together:** `frs_feature_find()` then `frs_feature_index()` on `bcfishobs.observations` for the five Bulkley streams with the most observations gave 698 of 782 segments with features.
- **The review** ran five rounds. Rounds 1 and 2 were clean. Round 3 found two gaps in `docker/README.md`, round 4 one inside round 3's fix and one in `docker/tuning.md`. Round 5 listed every docker line in the tree (193) and every sentence the branch wrote (78): none of the branch's was wrong, and three older lines were, each fixed.
- **link's suite (e1ba81b6), fresh 0.64.1 against the branch:** 1,822 tests on each side, same names. 17 differed at first, 15 failing on the branch side and 2 on `main`'s. 16 were in the two files whose tests write schemas of fixed names, while another run of link's suite used the same database: "already exists" and "does not exist" errors. The 17th is a timing test that uses no database, and it passed on both sides alone. A plain rerun of the two files collided again, so their schemas were renamed per side in scratch copies: 558 expectations on each side (with the band file, which shares a schema), none failing.
- **`R CMD check`:** 0 errors, 0 warnings, 0 notes, with the database up (3,987 expectations passed, 7 tests skipped).
