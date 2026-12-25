## Checklist read

- `code-check-infra.md`: in full
- `code-check.md`: the prose of all 14 headings under `## Mechanisms` (table rows skipped), "Documentation Staleness", "An assertion that matches an interpolated value cannot see the claim around it", "Process Visibility", "Secrets in Committed Files", "Firewall Defaults", "Credentials", "Gitleaks pre-commit hook"; 18 headings not read
- `code-check-r.md`: "Read-back shape must match write-back shape", "A `data-raw/` script must load the source tree, not the installed package", "Regenerated binaries churn git even when nothing changed", "Tests that silently do not run", "testthat counts an uncaught error under `error`, not `failed`", "A `skip_if_not()` skips only its own `test_that()` block", "Under `R CMD check`, tests run from a temp dir against the INSTALLED package", "`identical()` on two reader results tests the reader, not the file", "`sort()` and `order()` collate by `LC_COLLATE`, so a canonical form is locale-dependent", "Postgres row order is never fixed unless the query fixes it, so a pick, a float sum and a presence check can each depend on it", "A `function(...)` mock hides arguments the real callee no longer accepts"; 127 headings not read
- `code-check-shell.md`: "`git diff a..b` compares TIPS; a change on `a` shows up as the branch's", "Paths", and the first part of "`gh` CLI"; 74 headings not read
- `code-check-spatial.md`: "Canonicalize geometry before hashing it — ring order and orientation are not fixed by topology", "sf: name validation must account for the geometry column", "An ogr2ogr load's column order depends on whether it was the database's first"; 100 headings not read

index, diff and changed files read from file

## Clean

No issues found.

## Claims checked

On the merged tree (2fb1b87f). The local fwapg and the Docker daemon did not answer during this round, so nothing here was read from a database or a running container. Rows marked "not re-measured" rest on the branch's own record.

| where | claim | verdict | how |
|---|---|---|---|
| `NEWS.md` | the call returned one threshold's breaks where the help said `classes` won | true | old help text at ac86f09c; the class path in `.frs_break_find_attribute()` needs `threshold` NULL |
| `NEWS.md` | the refusal comes before the table is dropped; one argument alone is unchanged | true | code order; `test-frs_break.R` and `test-sql_baseline_85.R` pass |
| `NEWS.md` | bcfishobs fills `observations` and no longer the old view | true | bcfishobs's `sql/process.sql`; `research/bcfishobs_observations.md` agrees |
| `NEWS.md` | 21 coho observations at 15 places, 27 at 8 before, nothing else changed | true | both bundles compared; only `result$fish_obs` differs; all 21 and all 27 lie in the map's window |
| `NEWS.md` | the old view named without `cols` returns all its columns | true | no remaining pattern in `frs_default_cols()` matches it, so `*` |
| `NEWS.md` | bullets sit under the development heading after the merge | true | none under 0.64.0, no conflict markers |
| `frs_break_find()` help | `classes` or `threshold`, both is an error | true | code and test; `frs_break()` has no `classes` argument and does not inherit the sentence |
| `.frs_break_find_attribute()` comment | `threshold` selects boolean detection | true | code |
| examples | `observations` has the columns named; `observation_key` is its key | true | bcfishobs's table definition |
| `frs_feature_index()` example | `feature_id` is what `frs_feature_find()` writes | true | `.frs_feature_find_table()`; the example still fails for #402, as recorded |
| `man/` | matches the roxygen | true | `devtools::document()` in a copy, no difference |
| script header and comment | code column names, key sorted first, `--bcfishobs` adds the table | true | table definition, `vignette_rows_sort()`, `docker/load.sh` |
| vignette | `frs_network()` looks for `wscode_ltree` and `localcode_ltree`; the shown call is the script's | true | `frs_network_direct()`; the two calls compared |
| vignette | knits on the merged tree, 21 coho of 172 | true | rendered from a copy; map read |
| `CLAUDE.md` | what `docker/` holds, and the fallback to the second database | true | `layers_for()`, `docker/load.sh` |
| `docker/README.md`, compose header | same project and container name from every checkout | true | `docker compose config` here: `docker`, `fresh-db` |
| `docker/README.md` | `.env` and the override file are gitignored; default image; own data directory; clone paths relative to the checkout | true | `docker/.gitignore`; `docker compose config` |
| `docker/README.md` | `COMPOSE_PROJECT_NAME` alone keeps the container name and port | true | `docker compose config` with only that set |
| `docker/README.md` | `docker compose config` starts nothing | true | it ran with no daemon |
| `docker/README.md` | the label names the starting checkout; `down` removes and `up` can replace the container | not re-measured | consistent with how Compose selects containers by project label |
| `docker/README.md`, unchanged sections | "Ports", "Restart after stop", "A second instance" and "Managing data" agree with the new section | true | read together |
| `findings.md` | five calls inside fresh, each with one argument; link's three calls use `classes` alone | true | every call in tracked R and Rmd files parsed; link's default branch read |
| `findings.md` | link lists no fresh internal | true | link at 94bc8293 |
| `findings.md` | 117 and 172 rows, 7 shared places, 8 rows more than 200 m outside | true | both bundles |
| `findings.md` | row counts of the examples, id overlap, suite and lintr counts | not re-measured | need the database or whole suites; the suites and the second `unchanged` run predate the merge of 0.64.0 |

Merge of 0.64.0: its added lines name neither the old view nor a call with both arguments, and it does not change the vignette's helpers. `test-frs_break.R`, `test-frs_network.R`, `test-sql_baseline_85.R` and `test-test_table_names.R` pass with no failure or error; 7 live tests in the first two skipped for want of a database. `pkgdown::check_pkgdown()` finds no problem.

Remaining mentions of the old view in tracked files outside `planning/`: `NEWS.md`, `docker/README.md` and `research/bcfishobs_observations.md`, which say it is not filled, and the design record kept on purpose.

Private text: every added line searched for home paths, host names, network addresses, ports, local environment files, credentials and private repository names. None found.
