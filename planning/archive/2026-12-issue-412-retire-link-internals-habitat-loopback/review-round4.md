## Checklist read

- `code-check-infra.md`: in full.
- `code-check.md`: the prose of all 14 H3s under `## Mechanisms` (table rows skipped), plus "Do not edit files a long test run is reading", "Test a persistent change through its per-process override first", "Documentation Staleness", "An assertion that matches an interpolated value cannot see the claim around it", "Process Visibility", "Secrets in Committed Files", "Firewall Defaults", "Credentials". 17 of 39 H3s not read.
- `code-check-r.md`: "A `data-raw/` script must load the source tree, not the installed package", "Tests that silently do not run", "testthat counts an uncaught error under `error`, not `failed`", "Under `R CMD check`, tests run from a temp dir against the INSTALLED package", "Inserting a helper between a roxygen block and its function rebinds `@export`", "A `function(...)` mock hides arguments the real callee no longer accepts", "A `pkg::` call in a test passes `devtools::test()` and fails `R CMD check` if `pkg` is undeclared", "A `skip_if_not()` skips only its own `test_that()` block". 130 of 138 not read.
- `code-check-shell.md`: "Git plumbing calls whose default answers a different question", "Quoting", "An Actions `run:` step with no `shell:` has no `pipefail`". 74 of 77 not read.
- `code-check-spatial.md`: none; no heading names a shape this diff uses. 103 of 103 not read.

index, diff and changed files read from file

## Findings

- **[severity: fragile]** docker/README.md:100 and :106-114: an override `ports:` entry on the same host port does not "publish on every interface". The container fails to start, and the upgrade steps let a reader reach that. This touches the upgrade steps that earlier rounds changed (their sentence (c), steps 3 and 4).
  - With `ports: ["5432:5432"]` in an override, the file on origin/main renders one port entry (Compose folds the two identical ones), so the override was harmless. This branch's file renders two: one with no `host_ip` and one on 127.0.0.1, both published on 5432. `"0.0.0.0:5432:5432"` renders two as well. (`docker compose config` on a copy.)
  - Docker refuses to start a container that holds both: `bind: address already in use`, tried in both orders with a throwaway container. So step 4's `up -d db` replaces the running container with one that cannot start, and the database is down (the data directory is untouched).
  - Step 3 says to read "the port entry" but not what it must show, and compares only `image:` and `source:` with the running container. A reader whose override publishes a different host port also passes step 3, and stays open on every interface.
  - Fix: have step 3 require exactly one port entry, on 127.0.0.1 (or on the `FRESH_DB_BIND` value), and say to remove the override's `ports:` before step 4 if there is a second. Reword line 100: on the same host port the container does not start; on another port it publishes on every interface. NEWS.md:3, "check both against the running container first", could name the port entry as well.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies" ; "A proxy is not the property" (the sentence was settled from the rendered config, not from a start)

## Checked, nothing found

- **CLAUDE.md link paragraph, by member:**
  - link's `R/` takes all three internals at v0.115.0 and none at v0.115.1, v0.116.0 or v0.117.0.
  - link's tests take two through `getFromNamespace()`, `.frs_state` and `.frs_range_pred`; its other names there are planted fixtures. "several" is loose, but the instruction it carries is right.
  - link calls the three exports, the first two with named arguments and `frs_sql_num` by position.
  - The knowledge package takes `.frs_near_river_specs()` (positionally) and `.frs_run_connectivity()` in `R/`, has a floor on fresh and no pin.
  - `test-utils.R` pins the vector and `NA` answers; `test-frs_habitat_connect.R` pins the formals.
- **NEWS link range:** the endpoints hold at the tags v0.55.0, v0.56.0, v0.114.0, v0.115.0 and v0.115.1, and v0.56.0's classify path calls the internal.
- **Comment in `test-link_exports.R`:** matches link's three call sites on its current main.
- **`.github/scripts/link_tests.R`:** nothing left reads the removed `internals` field.
- **Removed names:** `git grep` finds no reference to the two removed functions, `.frs_habitat_models`, `.frs_thr_label` or the deleted test files outside NEWS, planning and old logs.
- **Changed R files and long test files:** reviewed by their diff hunks and a search for stale wording, not read end to end again. Nothing further.
- **Private text:** searched the diff's added lines and the branch's commit messages for home paths, host names, tailnet addresses and private repository names, and found none.
- **Not run:** no test file or suite, nothing written to any database, no `docker compose up`, `run` or `down`. The one container started was a throwaway one for the port probe; it failed to start as expected and none is left.
