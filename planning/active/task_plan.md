# Task: Backlog move 18: retire the link internals and the older habitat path, and bind the docker database to loopback (#412)

**If we do it:** fresh has one name for each function link uses and one way to classify habitat, and the database `docker/` starts answers only the machine it runs on. **If we never do:** a test and a workflow step guard a contract nobody relies on, two exported functions can give different habitat for the same stream, and anyone who follows the README publishes a Postgres with a default login on every network interface.

One pull request, three batches: Phase 1 is batch 21 (#387), Phase 2 batch 24 (#407), Phase 3 batch 25 (#409), Phase 4 the checks over the whole branch.

## Decided at the gate

Nobody approved this plan before the baseline; the coordinator's plan gate reads it. These are mechanism, decided in the plan by the planning session, 2026-12-25:

- `.frs_habitat_models()` folds into `frs_habitat_models()`. It has one caller in fresh, one in a `data-raw/` script, and the export adds nothing to it.
- `.frs_near_river_specs()` is kept: the knowledge package's default branch still takes it by name from inside fresh, positionally (read 2026-12-25; its open issue to call the export is not done). Phase 1 re-reads that before acting and folds it if the call is gone.
- `.frs_sql_num()` is kept: dozens of callers, and `test-utils.R` pins its answers for a vector and a missing value, which the export refuses.
- Removing exports and an internal an older link takes is breaking, before 1.0: the PR body says `Bump: minor`.
- The second-instance recipe in `docker/README.md` exports `FRESH_DB_BIND=127.0.0.1` as well as unsetting it at the end: a `docker/.env` is read by every project in that directory, and only an exported value outranks it.
- The one comment on the issue is the claim; it asks for nothing.

## Phase 1: Retire the internals link used to call (batch 21, #387)

- [ ] Before building: the backlog's members re-check for batch 21, as /planning-init step 4 gives it
- [ ] Re-read the takers on their default branches: link lists no fresh internals and takes none of the three in `R/`; the knowledge package still takes `.frs_near_river_specs()` (fold it too only if it no longer does)
- [ ] Fold `.frs_habitat_models()` into `frs_habitat_models()`: move the body into the export; update the call in `R/frs_habitat_classify.R`, `data-raw/rear_wetland_floor_check.R`, the roxygen link on `.frs_preds_by_model()`, `test-utils.R`, and drop the export-against-internal comparison in `test-link_exports.R`, keeping its literal expectations
- [ ] Delete `tests/testthat/link_internals.R` and `test-link_contract.R`; move to `test-link_exports.R` only a shape check it lacks (compare them line by line). While `.frs_near_river_specs()` is kept, its "answers as the internal does" test calls it positionally, which is the call to protect: say so in its comment
- [ ] `test-link_exports.R` (review): rewrite its header, which cites `link_internals.R` and "the internal of the same name"; the dropped `frs_habitat_models()` comparison loop was the only check of a `NULL` and of a repeated group code, so give both literal expectations
- [ ] Remove the comparison of the two lists from `.github/scripts/link_tests.R` (header comment, `internals_text()`, the block that reads link's list, the `internals` meta field, the closing `message()` of `run_link()` that prints it, the `Internals` block in `compare_runs()`) and both mentions in `.github/workflows/link-tests.yaml` (the header's "calls fresh internals" and the list comparison). The run of link's suite against both freshes stays
- [ ] Rewrite the link paragraph in `CLAUDE.md`: no internals list and no contract test; which of the three folded, and why the other two are kept. Name both internals the knowledge package takes by name, `.frs_near_river_specs()` and `.frs_run_connectivity()` (review; the second is pinned in `test-frs_habitat_connect.R`), and keep the instruction to check whatever link takes through `getFromNamespace()`, since its tests still take several
- [ ] If `.frs_near_river_specs()` is kept, file an issue here to fold it once the knowledge package calls the export, naming move 18 and placed nowhere in `planning/backlog.md`
- [ ] `NEWS.md`: the internals change, and link v0.115.1 as the oldest link that runs on this fresh (an older link takes `.frs_habitat_models()` by name and its preflight refuses a fresh without it)

## Phase 2: Remove the older one-species habitat path (batch 24, #407)

Written for the recommended answers under "Open decisions". Read the owner's answers first (the issue body's last `### Answered at the plan gate`).

If the answer to decision 2 is (b), warn first (review): after the re-check, do only this in place of the steps below. `.Deprecated("frs_habitat")` in `frs_habitat_species()`, and in `frs_habitat_partition()` too unless decision 1 is (b); tests that see each warning, with the existing tests of `frs_habitat_species()` kept and their warnings expected; the help pages and `NEWS.md` say the functions go in a later release and that `frs_habitat()` takes other inputs and can give different habitat; file the removal as an issue here naming move 18, placed nowhere in `planning/backlog.md`; the PR body then has no closing line for #407 and says `Bump: minor` for Phase 1's change.

- [ ] Before building: the backlog's members re-check for batch 24, as /planning-init step 4 gives it
- [ ] Tests first: rewrite the live made-up-lakes test so it runs `frs_habitat_classify()` alone (a lake above the floor, one below it, a reservoir, a lake on a line with no channel width, a lake above the barrier). Run it against a local fwapg so it does not skip. Prove it fails: the test mocks `.frs_waterbody_tables()`, so breaking that list proves nothing (review); make `.frs_waterbody_pred()` take only `.frs_waterbody_tables(wb_type)[1]`, see the reservoir's segment drop out, restore. Keep `.wide_params()` and `.wide_fresh()`, which it uses
- [ ] Remove the mocked `frs_habitat_species()` test and `.wide_lake_sql()`. `test-frs_habitat_predicates.R` already covers lakes plus reservoirs, the floor on each, no floor, and no lake rule
- [ ] Remove `frs_habitat_species()`, `frs_habitat_partition()` and `.frs_thr_label()` from `R/frs_habitat.R`; then check each internal they called still has a caller
- [ ] Update the mentions: the `.frs_waterbody_pred()` docstring, `_pkgdown.yml`, the wrapper list in `README.md`, the waterbody-floors note in `CLAUDE.md`, the comment in `tests/testthat/helper-test_names.R`
- [ ] `devtools::document()` (roxygen 7.3.3, as `RoxygenNote` says): the diff is `NAMESPACE`, the two removed help pages and the family lists on the others
- [ ] `frs_habitat_access()` is unchanged; its tests and the vignette that uses it still pass
- [ ] `NEWS.md`: a **Breaking** entry naming both removed functions, saying to use `frs_habitat()`, and that it is not a drop-in: it takes other inputs, runs the connectivity step (so habitat can differ) and writes one long table rather than one table per species

## Phase 3: The docker database on loopback (batch 25, #409)

Checks render with `docker compose config` in a scratch copy of `docker/` that has no `.env`. Never `up`, `run` or `down` against a database in use.

- [ ] Before building: the backlog's members re-check for batch 25, as /planning-init step 4 gives it
- [ ] `docker/docker-compose.yml`: the port becomes `"${FRESH_DB_BIND:-127.0.0.1}:${FRESH_DB_PORT:-5432}:5432"`. `FRESH_DB_BIND=0.0.0.0` opens every IPv4 interface; today's bare port also opens IPv6, so the README and `NEWS.md` say "every IPv4 interface" (review)
- [ ] Its header says what `FRESH_DB_BIND` does, and that the login should change before widening it: `POSTGRES_PASSWORD` is read only on an empty data directory, so an existing database needs `ALTER ROLE`, and the loader's `PGPASSWORD` and `DATABASE_URL` take the same value. The new values go in the gitignored `docker/docker-compose.override.yml`, as `environment:` for both `db` and `loader`, never into the tracked file (review)
- [ ] `docker/README.md`: the same under "Ports"; `FRESH_DB_BIND` in the second instance's `export` and `unset` lines and in the header's example
- [ ] `docker/README.md` and `NEWS.md`: with an address already in `FRESH_DB_PORT` compose refuses the file, so update the checkout first, then make the value a bare port, then run `up` (the reverse publishes on every interface); an `up` or `run --rm loader` after the change recreates the container on whatever image and data directory `docker/.env` names
- [ ] `docker/README.md` and `NEWS.md` (review): a container that already exists keeps the port it was created with, so a database stays open until its container is recreated (`up -d db` from its own checkout, with nothing running on it); a start of the old container does not change it. Anyone connecting from another machine then needs `FRESH_DB_BIND`
- [ ] Render and read the port entry for: the default, a second instance, `FRESH_DB_BIND=0.0.0.0`, an address in `FRESH_DB_PORT` (refused), and an override file that adds a `ports:` entry. The entry is added beside the loopback one, and one with no address publishes on every interface (rendered in review, `!override` included, which Compose 2.15.1 ignores): the README says so and does not offer `!override` as the way to change the port
- [ ] Read Docker's documentation on what else can reach a loopback-published port (older Linux engines); if it applies, say so in one sentence in the README

## Phase 4: Checks over the whole branch

- [ ] Every fresh function link reaches, base against branch, with `Rscript data-raw/break_exits_85_link_reach.R <link checkout> <lib with fresh main> <lib with the branch>`: changed is `frs_habitat_models` and `frs_habitat_classify`, "only on main" is `.frs_habitat_models`, and nothing else (review)
- [ ] link's suite, its default branch, against fresh `main` and against this branch, each from its own temporary library, compared test by test with `.github/scripts/link_tests.R` (`run` twice, then `compare`), each run from its own clean checkout of link at one commit, with a local fwapg for the live tests and no other run of link's suite on that database at the time. Install a missing or outdated first-party dependency of link's first and report it; never install the branch into the shared library
- [ ] The changed `compare` still fails on a doctored regression and passes on two equal runs. Give it the two CSVs only, each with its `.meta` file: with the three extra arguments it re-runs the file and drops a doctored regression as flaky (review)
- [ ] fresh's suite on `main` and on the branch against a local fwapg, compared test by test: no new failure, and the only tests gone are the removed ones and the old names of renamed ones (the `test-utils.R` titles naming `.frs_habitat_models`, the rewritten live test) (review)
- [ ] `R CMD check`, `pkgdown::check_pkgdown()`, and lints compared per file against `main`
- [ ] PR body: the link result, link v0.115.1 as the oldest link, the owed step below, `Bump: minor`, and closing lines for #412, #387, #407 and #409

## Open decisions

1. **Remove `frs_habitat_partition()` along with `frs_habitat_species()`?** It only prepares jobs for `frs_habitat_species()`, and no code of ours calls either outside fresh's own tests and examples.
   - (a) Recommended: remove it. A script of anyone's that calls it stops with "could not find function". No data changes, and it can be restored in a later release.
   - (b) keep it. It stays exported and documented, returning jobs that no function in fresh reads.
   If not answered: it is removed, as (a).
2. **Remove the old habitat functions in this release, or have them warn for one release first?**
   - (a) Recommended: remove them now. A script calling one stops at its next upgrade of fresh. Moving it to `frs_habitat()` is a rewrite, not a rename: it takes other inputs, can give different habitat and writes one long table. No data changes, and they can be restored in a later release.
   - (b) warn first. Both keep working and print a warning for one release, the removal becomes a new issue, and both habitat paths are kept up until then.
   If not answered: they are removed now, as (a).

## Owed at the end (reported, done after merge)

- [ ] Every existing database, by its owner: bring its checkout up to date first; make an address in `FRESH_DB_PORT` (in `docker/.env`) a bare port or drop the line; check an override file for a `ports:` entry of its own; see one loopback port entry; then recreate the container while nothing is running on it, and confirm the published port is on 127.0.0.1 only

## Validation

- [ ] Tests pass
- [ ] `/code-check` clean (each commit, or once over the branch with `/code-check branch`)
- [ ] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion

Verification: Phase 1 by the fresh suite, the changed link-tests script run on real and doctored results, and link's suite on both freshes; Phase 2 by the rewritten live test seen to fail and pass, `R CMD check` and `check_pkgdown()`; Phase 3 by the rendered port entries.
