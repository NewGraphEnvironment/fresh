# Findings — Backlog move 18: retire the link internals and the older habitat path, and bind the docker database to loopback (#412)

## Issue context

**If we do it:** fresh has one name for each function link uses and one way to classify habitat, and the database `docker/` starts answers only the machine it runs on. **If we never do:** a test and a workflow step guard a contract nobody relies on, two exported functions can give different habitat for the same stream, and anyone who follows the README publishes a Postgres with a default login on every network interface.

This is move 18 of `planning/backlog.md` (#411). Run `/planning-init <this issue>`: its batches are the scope, one phase per batch, one PR.

When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move 18, and places it nowhere in `planning/backlog.md`: the next `/backlog-sweep` reads it as unplaced, and folds it into a move other than this one.

Waits on no move, and shares no file with the one other open move, 13 (#358).

### Batch 21: Retire the internals link used to call

**Why here:** split from move 14, which added the exports. Its wait is met: link's list of fresh internals has been empty since link v0.115.1, whose floor is fresh 0.62.0 (read at v0.116.0).

**Touches:** `tests/testthat/link_internals.R`, `tests/testthat/test-link_contract.R`, `tests/testthat/test-link_exports.R`, `.github/scripts/link_tests.R`, `.github/workflows/link-tests.yaml`, `R/utils.R`, `R/frs_habitat_predicates.R`, `R/frs_habitat_classify.R`, `tests/testthat/test-utils.R`, `tests/testthat/test-near_river_inherit.R`, `tests/testthat/test-near_river_rules.R`, `data-raw/rear_wetland_floor_check.R`, `CLAUDE.md`, `NEWS.md`

**To decide at the gate:** nothing for the owner. #387's list is the scope. If `.frs_habitat_models()` or `.frs_near_river_specs()` folds into its export, the pull request and NEWS name link v0.115.1 as the oldest link that runs on this fresh. link is not the only taker: `knw_compare_rules()` in the knowledge package takes `.frs_near_river_specs()` the same way, with no pin on fresh, so that internal folds only once its default branch calls `frs_near_river_specs()` (the knowledge package's open issue for that), and is kept, with that as the reason, until then. An org code search on 2026-12-25 found no other taker of the three. link's tests, though not its `R/`, still take `.frs_state` and `.frs_range_pred`; neither is retired here.

**Done when:** fresh's list and contract test are gone, `.github/scripts/link_tests.R` and `.github/workflows/link-tests.yaml` no longer compare the two lists, each of the three internals is folded or kept with its reason, `CLAUDE.md`'s link paragraph says so, and link's suite passes on the branch as on `main`.

Member: #387, Retire the internals link used to call, and the contract test and list that guard them.

### Batch 24: Remove the older one-species habitat path

**Why here:** both batches take functions out of the same files, and one run of link's suite and one package check cover both.

**Touches:** `R/frs_habitat.R`, `R/frs_habitat_predicates.R`, `NAMESPACE`, `man/`, `_pkgdown.yml`, `README.md`, `CLAUDE.md`, `NEWS.md`, `tests/testthat/test-frs_habitat.R`, `tests/testthat/helper-test_names.R`

**To decide at the gate:**

- Whether `frs_habitat_partition()` goes too. The `jobs` it returns are made for `frs_habitat_species()`, and nothing else reads them. Recommended: yes, remove it.
- Whether both go in one release, or warn for a release first. No code calls either outside fresh's own tests and help examples. Recommended: remove both in one release. If the gate chooses to warn first, this pull request adds the warning and its NEWS entry instead, and the removal is filed as its own issue naming move 18.

Settled as mechanism: the live test move 10 added also checks `frs_habitat_classify()`'s lake rearing against made-up lakes, a reservoir, a lake below the floor and a line with no channel width, and those checks stay on that function alone where no other test has them. `frs_habitat_access()` stays: a vignette, two `data-raw/` scripts and tests use it. `.frs_thr_label()` goes if `frs_habitat_partition()` does.

**Done when,** for a removal: the function is gone from the code, the exports, the help pages and the site; `NEWS.md` has a **Breaking** entry naming `frs_habitat()`; `R CMD check` and `pkgdown::check_pkgdown()` pass; link's suite passes on the branch as on `main`.

Member: #407, Remove frs_habitat_species(), the older one-species habitat path.

### Batch 25: The docker database on loopback

**Why here:** one line of the compose file and its README. No other open move edits `docker/`, and it is too small for a move of its own.

**Touches:** `docker/docker-compose.yml`, `docker/README.md`, `NEWS.md`

**To decide at the gate:** nothing for the owner. The fix is #409's, `"${FRESH_DB_BIND:-127.0.0.1}:${FRESH_DB_PORT:-5432}:5432"`. Rendered on 2026-12-25 with `docker compose config`, it gives one entry on 127.0.0.1 by default and with `FRESH_DB_PORT=5433`, and on 0.0.0.0 with `FRESH_DB_BIND=0.0.0.0`. With an address already in `FRESH_DB_PORT` (`127.0.0.1:5432`) compose refuses the file, so every compose command in that checkout stops until the value is a bare port. The order matters for a checkout that has an address there: update the checkout first, then change the value to a bare port, then run `up`. The reverse opens the database, since a bare port under the present file binds every interface. The README and NEWS say so, and that an `up`, or a `run --rm loader`, after the change recreates the container on whatever image and data directory `docker/.env` names. Checks use `docker compose config`, never `up`, `run` or `down` against a database in use. Changing a machine's own `docker/.env` is done by its owner after the merge, so the pull request carries it as an owed step. The login is written in the compose file (the database's `POSTGRES_PASSWORD`, which the image reads only on an empty data directory, and the loader's `PGPASSWORD` and `DATABASE_URL`), so changing it before widening means `ALTER ROLE` on an existing database and the same value in the loader's two. `FRESH_DB_BIND` joins the README's `unset` line for a second instance, or an exported `0.0.0.0` carries over to the first.

**Done when:** `docker compose config` shows one port entry on 127.0.0.1 for the default and for a second instance; the README and the compose file's header say what the variable does, that the login should change before widening it, and what to do with an address in `FRESH_DB_PORT`.

Member: #409, docker compose publishes the database on every interface; bind it to loopback by default.

## Exploration (2026-12-25, at 8d41069f, v0.66.0)

- **link** (default branch at v0.116.0): `.lnk_fresh_required_internal_formals()` returns an empty list at v0.115.1 and later; v0.115.0 still lists all three internals. `R/` calls `fresh::frs_habitat_models()`, `fresh::frs_near_river_specs()` and `fresh::frs_sql_num()`. No link code or test names `frs_habitat_species()`, `frs_habitat_partition()`, the three internals, or fresh's `link_internals.R`. Its tests take `.frs_state`, `.frs_range_pred`, `.frs_find_waterbody_rule`, `.frs_near_river_walk` and `.frs_validate_rear_connected`, none of which this work touches.
- **knowledge package** (default branch): `R/compare_rules.R` takes `.frs_near_river_specs()` with `utils::getFromNamespace()` and calls it positionally, `(params, sp, "cw")`; it takes `.frs_run_connectivity()` the same way (found in exploration, named by the Plan review). Its issue to call the export is open, with no open pull request.
- **Uses of the internals in fresh:** `.frs_habitat_models()` is called from `R/frs_habitat_classify.R`, the export, and `data-raw/rear_wetland_floor_check.R`; tests in `test-utils.R`, `test-link_exports.R`, `test-link_contract.R`. `.frs_near_river_specs()` from `R/frs_habitat_classify.R` and the export. `.frs_sql_num()` has dozens of callers in `R/`.
- **Uses of the older path:** only its own two tests in `test-frs_habitat.R`, help examples, `_pkgdown.yml`, `README.md`, `CLAUDE.md`, a comment in `helper-test_names.R`, the `.frs_waterbody_pred()` docstring and `man/` family lists. No vignette.
- **Lake rearing coverage:** `test-frs_habitat_predicates.R` covers the predicate text (union of lakes and reservoirs, floor, no floor, no rule). The live made-up-lakes test in `test-frs_habitat.R` is the only one that runs `frs_habitat_classify()`'s lake rearing on chosen polygons.
- **Port entry:** rendered again on 2026-12-25 from a scratch copy of the compose file with the proposed line: 127.0.0.1 by default and at 5433, 0.0.0.0 with `FRESH_DB_BIND`, and "too many colons in address" with an address in `FRESH_DB_PORT`. Compose 2.15.1.
- **roxygen2:** 7.3.3 matches `RoxygenNote`.

## Phase 3 (2026-12-26)

- **`0.0.0.0` is not IPv4 only everywhere** (corrects the plan review's item 4). Measured with a throwaway container on Docker Desktop for Mac (Engine 20.10.23): a `0.0.0.0::81` publish and a bare publish each accept on `127.0.0.1` and `::1`; a `127.0.0.1::82` publish accepts on `127.0.0.1` and refuses `::1`. The README says "every IPv4 interface and, with Docker Desktop for Mac, over IPv6 too".
- **Docker's port-publishing page:** Engine releases older than 28.0.0 let hosts on the same L2 segment reach ports published to localhost. In the README.
- **Renders (Compose 2.15.1, scratch copy, no `.env`):** default and second instance give one entry on 127.0.0.1 (5432, 5433); `FRESH_DB_BIND=0.0.0.0` gives 0.0.0.0; an address in `FRESH_DB_PORT` is refused ("too many colons in address"); an override's `ports:` entry is added beside ours, with no `host_ip`, `!override` included; an override's `environment:` for `db` and `loader` replaces the login.

## Compose overrides and the new default (code-check round 4, 2026-12-26)

An override's `ports:` entry is appended to the base file's. Before this change an override with the same host port rendered as one entry; with `host_ip: 127.0.0.1` in the base it renders as two, and a container holding both fails to start (`bind: address already in use`, measured with a throwaway `docker run`). Upgrade step 3 must require exactly one port entry.

Code-check round 5: on Compose 2.24 or newer an entry tagged `!override` replaces the base `ports:` list instead of joining it (measured on 2.33.0), so the round-4 account above holds for untagged entries only. The README now gives the instruction and no mechanism.
