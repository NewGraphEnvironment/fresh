## Outcome

Three backlog moves in one branch. The internal `.frs_habitat_models()` folded into the export `frs_habitat_models()`, and the list of internals link once called, with its contract test, is gone ([#387](https://github.com/NewGraphEnvironment/fresh/issues/387)). `frs_habitat_species()` and `frs_habitat_partition()` are removed ([#407](https://github.com/NewGraphEnvironment/fresh/issues/407)). The docker database is published on 127.0.0.1 unless `FRESH_DB_BIND` says otherwise ([#409](https://github.com/NewGraphEnvironment/fresh/issues/409)). The code changes passed the first review rounds; the findings were nearly all in prose written for someone upgrading an existing database, where a sentence about every reader had been settled from the one setup in front of the author. Rewording kept finding another case. What ended it was listing every sentence the diff wrote or changed, checking each against every case it covers, and cutting the ones that failed back to what had been measured.

## Measurement

- link's suite (link v0.117.0, commit 4fd701f1), compared test by test: 1834 tests, 0 failing, 10 skipped against fresh main (8d41069f) and against the branch (eeb608fb; only comments changed under `R/` and `tests/` afterwards). No test lost or newly skipped. `compare` exits 0 on two equal runs and 1 on a doctored copy.
- What link can reach in fresh: of 25 entry points, only `frs_habitat_classify` and `frs_habitat_models` changed, and only `.frs_habitat_models` exists on main alone.
- fresh's suite: 1035 tests, 0 failed, 7 skipped on the branch; 1041, 1 failed, 7 skipped on main. That failure (`test-frs_habitat_schema.R`, the count of rows without measures) passed on both sides when the file was rerun alone.
- `R CMD check`: 0 errors, 0 warnings, 0 notes. `pkgdown::check_pkgdown()` clean. Lints 2347 on main, 2325 on the branch.
- link releases v0.56.0 to v0.115.0 take the removed internal; v0.115.1 and later do not.
- Docker: on Docker Desktop for Mac a `0.0.0.0` publish also answers on `::1`, and a `127.0.0.1` publish refuses it. An override's `ports:` entry is appended to the base list (`!override` replaces it on Compose 2.33.0 and is ignored on 2.15.1), and an entry with no address on the same port as the loopback one stops the container from starting.
- Code review: 6 rounds, ending by enumeration (76 sentences, then the 21 changed by its fixes).

## Owed

- Every existing database, by its owner: bring its checkout up to date first; cut an address in `FRESH_DB_PORT` (in `docker/.env`) to its port number; remove a `ports:` entry of its own from an override file; see one loopback port entry on the port its clients use, and the image and data directory of the running container; then recreate the container while nothing is running on it, and confirm the published port is on 127.0.0.1 only

Closed by: the pull request for branch 412-backlog-move-18-retire-the-link-internal
