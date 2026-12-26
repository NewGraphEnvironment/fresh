## Checklist read

- `code-check-infra.md`: in full.
- `code-check.md`: the prose of all 14 H3s under `## Mechanisms` (table rows skipped), plus "Do not edit files a long test run is reading", "Documentation Staleness", "An assertion that matches an interpolated value cannot see the claim around it" (opening), "Process Visibility", "Secrets in Committed Files", "Firewall Defaults", "Credentials". 18 of 39 H3s not read.
- `code-check-r.md`: "A `data-raw/` script must load the source tree, not the installed package", "Tests that silently do not run", "testthat counts an uncaught error under `error`, not `failed`", "Cross-function consistency for label/string normalization", "Inserting a helper between a roxygen block and its function rebinds `@export`", "Under `R CMD check`, tests run from a temp dir against the INSTALLED package", "A `pkg::` call in a test passes `devtools::test()` and fails `R CMD check` if `pkg` is undeclared", "A `function(...)` mock hides arguments the real callee no longer accepts". 130 of 138 not read.
- `code-check-shell.md`: "Quoting", "Git plumbing calls whose default answers a different question", "A verification command can be shadowed by a shell function or alias", "An Actions `run:` step with no `shell:` has no `pipefail`". 73 of 77 not read.
- `code-check-spatial.md`: none; no heading names a shape this diff uses. 103 of 103 not read.

index, diff and changed files read from file

## Findings

- **[severity: fragile]** docker/README.md:107 (and the same sentence in NEWS.md:3): the upgrade steps say `up -d db` recreates the container "on whatever image and data directory `docker/.env` names". In a checkout with no `docker/.env`, nothing is named there, and the image is the compose default, `17-3.6.1-trixie` (rendered on a copy with no `.env`). The data directory is `./postgres-data`. So a database built on an older image in such a checkout, whose container still runs that image, is moved to the new one by step 4. That is the move "Image" (line 156) says must not happen (collation change, `REINDEX`, `ALTER EXTENSION`). Step 3 tells the reader to read only the port entry, and nothing in the steps points at "Image". A reader with no `.env` can take the sentence to mean nothing about the image changes. An `image:` in an override file also beats `.env` (rendered), so "`docker/.env` names" is not the whole answer there either. The fix is to have step 3 read the `image:` and volume `source:` lines too, and compare the image with the running container's before step 4.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** docker/README.md:102-107: the upgrade steps do not reach a second instance. One started by the earlier recipe (`FRESH_DB_PORT=5433`, no bind address) is published on every interface with the public login. The paragraph says any container made before this change is published until recreated. Its steps then run a bare `docker compose config` and `docker compose up -d db` "from the checkout that started it", which act on the first project only, unless the shell still holds the second's `COMPOSE_PROJECT_NAME`, `COMPOSE_FILE`, `FRESH_DB_IMAGE`, `FRESH_DB_CONTAINER`, `FRESH_DB_PORT` and `FRESH_DB_DATA`. A reader who follows the steps sees one loopback entry and thinks the machine is closed while `fresh-db-2` is still open. The fix is one sentence: repeat the steps for each other instance with that instance's exports set (plus `FRESH_DB_BIND`), or remove it.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

## Checked, nothing found

- **`.github/scripts/link_tests.R`:** run on stand-in `fresh` and `link` packages in scratch. `run` wrote both CSVs and meta files. `compare` with the three directories found a planted regression, re-ran the file and exited 1. `compare` on two equal runs exited 0. No remaining code reads the removed `internals` field.
- **Rewritten live test (`test-frs_habitat.R`):** run alone against the local database with temp tables only, 3 passes and no skip. With `.frs_waterbody_pred()` reading only the first polygon table it fails (2, 5 for 2, 4, 5). No `wide*` relation was left behind.
- **CLAUDE.md link paragraph:**
  - `link` v0.115.1 is the first tag whose `R/` takes none of the three; its main lists no internals.
  - `link` calls the three exports, named for the first two and by position for `frs_sql_num()`.
  - `link`'s tests take `.frs_state` and `.frs_range_pred` through `getFromNamespace()`.
  - The `knowledge` package takes `.frs_near_river_specs()` and `.frs_run_connectivity()` in `R/`, and its `Remotes:` names no version.
  - `test-utils.R` pins the vector and `NA` answers of `.frs_sql_num()`.
  - The formals of `.frs_run_connectivity()` are pinned in `test-frs_habitat_connect.R`.
- **NEWS "link v0.56.0 to v0.115.0":** checked across the tags; v0.56.0 is the first to take `.frs_habitat_models()` and v0.115.1 the first after it that does not.
- **Comment in `test-link_exports.R` on how link passes arguments:** matches link's three call sites.
- **Removed exports:** no reference left outside NEWS, planning and old logs. An organisation code search found no other caller.
- **Private text:** searched the diff's added lines and the branch's commit messages for home paths, host names, tunnel terms and local env files, and found none.
- **Not run:** no whole test suite, `R CMD check`, or `docker compose up`, `run` or `down`.
