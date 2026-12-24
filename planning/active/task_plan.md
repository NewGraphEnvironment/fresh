# Task: Backlog move 17: fish observations, the break finder's arguments and a second checkout's database (#398)

**If we do it:** the subbasin vignette and the help pages read fish observations from the table that holds them, a call that gives `frs_break_find()` two ways to find breaks is refused, and the docker README says that a bare `docker compose` command from a second checkout reaches the first one's database. **If we never do:** the examples find no fish, the call goes on returning one threshold's breaks when classes were asked for, and one `docker compose down` in a worktree can remove the running database's container.

Move 17 of `planning/backlog.md`: batch 19 (#390, #394) in Phases 1 to 3, batch 20 (#389) in Phase 4. One pull request.

## Decided at the gate

Mechanism, settled while planning (2026-12-24), each with its reason:

- **#394: refuse a call that gives both `threshold` and `classes`**, before the `DROP TABLE`, so a refused call leaves an existing `to` in place. The issue's own suggestion. No call in fresh or link gives both (read at link's `origin/main` b3b2dacd: one in `R/`, two in `data-raw/`, all `classes` alone).
- **The help text goes on `classes` only.** `frs_break()` inherits the `threshold` text and has no `classes` argument, so a sentence there would be wrong on its page.
- **#390: the table specification names its own columns**, `observation_key` first and without `fish_observation_point_id`, which changes between source editions. The script sorts rows by their columns in order, so the bundle's order then rests on the table's key.
- **#390: the `obsrvtn_events` entry of `frs_default_cols()` goes.** A caller who still names the old view gets all its columns, as for any table fresh has no preset for. The `observations` entry stays as it is.
- **#390: the script keeps its fallback** to the second database when the first holds no observations.
- **What changed on the map is said in `NEWS.md` and the pull request**, not in the vignette, whose reader never saw the old map. #390 asks that it be said, not where; #398's "Done when" can be read as asking for it in the vignette, so the pull request names this reading. The vignette says instead that a later edition of the source adds, removes and moves observations.
- **No refresh of the observations alone.** The road and railway layers could be copied from the present bundle, but the script could then not reproduce the bundle it is the record of.
- **`inst/issues/design-habitat-models.md` keeps the old view's name.** It is a design record, not a script, example or vignette.
- **#402 is not built here.** `frs_feature_index()` fails on the table `frs_feature_find()` writes, because that table has no watershed codes (found while planning, filed). This move corrects the id column its example names; the example still fails until #402.
- **Bump: minor.** A call that was accepted is now an error.

## Answered by the owner

From #398, "Answered at the plan gate, 2026-12-24":

- **1. The docker README's warning is enough for #389: (a).** The README and the compose file's header say that two checkouts share one project and one container, and give the safe way to run a command. Nothing is renamed.
- **2. The connection to the second database: (a), opened before the build.** Phase 3 checks it first. If it is closed, ask rather than fall to (b).

## Phase 1: Batch 19, `frs_break_find()` refuses `threshold` with `classes` (#394)

- [x] Before building: the backlog's members re-check for batch 19, as /planning-init step 4 gives it
- [x] Read link's `frs_break_find()` calls again at its `origin/main`: none gives both arguments
- [x] Tests first in `tests/testthat/test-frs_break.R`: a call with both raises an error naming both arguments, and sends no statement (the mocked `.frs_db_execute()` log is empty, so `to` is not dropped). Each argument alone still builds its own statement
- [x] `R/frs_break.R`: the check beside "threshold or classes is required"; the `classes` help says to give one or the other and that both is an error; the comment in `.frs_break_find_attribute()` that calls `threshold` with `classes` a fallback is corrected
- [x] `devtools::document()`: `man/frs_break_find.Rd` changes and `man/frs_break.Rd` does not
- [x] `test-sql_baseline_85.R` passes unedited: the statements for either argument alone are the same text
- [x] Remove the check and see the new test fail, then restore it

## Phase 2: Batch 19, every example and preset reads `bcfishobs.observations` (#390)

- [x] Before building: the backlog's members re-check for batch 19, as /planning-init step 4 gives it
- [x] `frs_break_validate()`'s two examples: the table name only
- [x] `frs_feature_find()`'s example: the table name, and `col_id = "observation_key"`
- [x] `frs_feature_index()`'s follow-on example: `col_feature_id = "feature_id"`, the column `frs_feature_find()` writes
- [x] `frs_default_cols()`: remove the `obsrvtn_events` entry. `tests/testthat/test-frs_network.R`: `bcfishobs.observations` in place of the old view, checked for `species_code` and `geom`
- [x] `tests/testthat/test-frs_break.R`: the two mocked `frs_break_validate()` tests name the new table
- [x] `devtools::document()`, then run the changed `frs_break_validate()` and `frs_feature_find()` examples on the local fwapg with session temp tables: each returns or removes rows
- [x] `git grep -n fiss_fish_obsrvtn_events` over `R/`, `man/`, `tests/`, `data-raw/*.R` and `vignettes/` finds only the vignette and its script, which Phase 3 changes

## Phase 3: Batch 19, the subbasin vignette's script, bundle and text (#390)

- [x] Before building: the backlog's members re-check for batch 19, as /planning-init step 4 gives it
- [x] Check the second database first: the three road and railway tables each hold a row. If it refuses, ask the owner to open it (decision 2 is (a)). Only if they then choose to go without: change nothing in this phase, file the whole phase as its own issue naming move 17 (placed nowhere in `planning/backlog.md`), and go to Phase 4. #390 then closes with a pointer to that issue, and `NEWS.md` says nothing of the map
- [x] `data-raw/vignette_subbasin_query.R`: `tbl_obs` is `bcfishobs.observations`, and the `frs_network()` call passes a specification with `wscode_col = "wscode"`, `localcode_col = "localcode"` and the named `cols`; the header names the table
- [x] `vignettes/subbasin-query.Rmd`: the call it shows readers is the script's, specification included, with one line on why the code columns are named; one sentence says a later edition of the source changes the observations
- [x] Take the old bundle from git into the scratchpad. Run the script with both databases set, then compare element by element: everything but `result$fish_obs` is `identical()` to the old bundle, or the difference is explained in `findings.md`
- [x] Record the observations old against new: rows, coho rows, and distinct coho positions (planning read 117 to 172, 27 to 21, and 8 to 15 with 7 shared)
- [x] Commit the bundle, then run the script again: it prints `unchanged` and git is clean
- [x] Install the branch into a scratch library, knit the vignette from it, read its counts against the bundle, and look at the map: the coho triangles show, and none covers the legend or the inset
- [x] `CLAUDE.md`, "Vignette data": the script reads `bcfishobs.observations`, which a `docker/` database holds when loaded with `--bcfishobs`; only the road and railway layers need the second database
- [x] `git grep -n obsrvtn_events -- R man tests vignettes 'data-raw/*.R' CLAUDE.md` finds nothing

## Phase 4: Batch 20, a second checkout's `docker compose` (#389)

- [x] Before building: the backlog's members re-check for batch 20, as /planning-init step 4 gives it
- [x] `docker/README.md`, a section "A second checkout" before "A second instance": every checkout's `docker/` gives Compose the same project name and container name, so a bare command from a worktree or a second clone acts on the database the first checkout started. What differs, without a word: the second checkout has no `docker/.env`, so the default image is used, and no `docker-compose.override.yml` if the first has one (both are gitignored); `./postgres-data` is its own, empty directory; and the fwapg and bcfishobs clones are looked for beside it
- [x] The same section gives the safe ways: run Compose from the checkout that started the database (with the `docker inspect` line that prints which one, from the container's `com.docker.compose.project.working_dir` label), or set every export of "A second instance" first. The project name alone is not enough, because the container name and port are still the first one's
- [x] "Restart after stop" and "Managing data" point to it in a line each, since those hold the `up` and `down` a reader copies. `docker/docker-compose.yml`'s header says it in a sentence
- [x] Check with `docker compose config` alone, in both checkouts, that the project, container, image, data directory and clone paths are what the section says. The override file is read from `docker/.gitignore`, since neither checkout here has one. Never `up`, `run` or `down`

## Phase 5: Checks and the pull request

- [x] `NEWS.md` under `# fresh (development version)`: the refusal; the examples' observations table; `frs_network()` given the old view by name returns all its columns, since its preset is gone; what changed on the map; the README
- [x] link's suite against fresh `main` and against this branch, each fresh in its own temporary library, on the local fwapg, compared test by test. One run after the other if link's live tests write fixed table names
- [x] fresh's suite on the local fwapg, split by file into groups that run at once (each run has its own table names); failures and skips compared with `main`
- [ ] `lintr` compared with `main` per file and linter; `pkgdown::check_pkgdown()`; `devtools::check()`
- [ ] `/code-check branch`, three rounds or more
- [ ] `/planning-archive`, then `/gh-pr-push` with `Bump: minor`, `Closes #398`, `Closes #394`, `Closes #389` and `Closes #390`; if Phase 3 was split off, the body names the issue that carries it

## Validation

- [ ] Tests pass
- [ ] `/code-check` clean (each commit, or once over the branch with `/code-check branch`)
- [ ] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion

Proof of each change: #394 by a test that fails without the check; #390 by the examples returning rows, the grep that ends Phase 3, the second `unchanged` run and the knit page; #389 by `docker compose config` in two checkouts.
