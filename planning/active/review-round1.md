## Checklist read

- `code-check-infra.md`: in full.
- `code-check.md`: the prose of all 14 H3s under `## Mechanisms` (table rows skipped), plus "Test a persistent change through its per-process override first", "A preview flag is only safe if it previews", "Documentation Staleness", "An assertion that matches an interpolated value cannot see the claim around it", "Secrets in Committed Files", "Firewall Defaults", "Credentials". 18 of 39 H3s not read.
- `code-check-r.md`: "A `data-raw/` script must load the source tree, not the installed package", "Tests that silently do not run", "testthat counts an uncaught error under `error`, not `failed`", "A `skip_if_not()` skips only its own `test_that()` block", "`R CMD build` ships every top-level directory not in `.Rbuildignore`", "Cross-function consistency for label/string normalization", "Inserting a helper between a roxygen block and its function rebinds `@export`", "Under `R CMD check`, tests run from a temp dir against the INSTALLED package", "`expect_false(identical(x, y))` cannot fail when the two are different types", "A `pkg::` call in a test passes `devtools::test()` and fails `R CMD check` if `pkg` is undeclared", "A `function(...)` mock hides arguments the real callee no longer accepts". 127 of 138 not read.
- `code-check-shell.md`: "Quoting", "Git plumbing calls whose default answers a different question", "An apostrophe in a comment inside a single-quoted program closes the program", "An Actions `run:` step with no `shell:` has no `pipefail`". 73 of 77 not read.
- `code-check-spatial.md`: none; no heading names a shape this diff uses. 103 of 103 not read.

index, diff and changed files read from file

## Findings

- **[severity: fragile]** NEWS.md:5 — "An older link takes the internal by name and stops without it, so link v0.115.1 is the oldest link that runs on this fresh." This is false for links before v0.56.0, which never took `.frs_habitat_models()` (link first added that call in the commit first tagged v0.56.0). Probe: link v0.55.0 and this branch were both loaded from source with `load_all()`, and `lnk_preflight_fresh()` returned `ok = TRUE` with nothing missing. v0.55.0 takes `.frs_run_connectivity()`, which is still here. Only the preflight was run, not a pipeline. A reader on such a link is told it cannot run and must upgrade. What the code supports is narrower: link v0.56.0 to v0.115.0 stops without the internal, and v0.115.1 does not take it. The same "oldest link" wording is planned for the PR body (`planning/active/task_plan.md`, the PR body item), so it should not be copied there as it stands.
  - **Rule:** none

- **[severity: fragile]** tests/testthat/test-link_exports.R:24 — the comment says "link calls by position, so the order is part of the contract." link's main calls `frs_habitat_models()` and `frs_near_river_specs()` with their arguments named (link `R/lnk_config.R:428`, `R/lnk_discharge.R:506`, and the comment in `R/lnk_preflight_fresh.R`). Only `frs_sql_num()` is passed by position. A reader would take the argument names as free to change, when renaming one breaks link. The test itself pins the names, so the risk is someone updating the pin on the strength of the comment. The line is unchanged from origin/main, but the branch rewrote the header above it to state this contract.
  - **Rule:** code-check.md "Documentation Staleness"

## Checked, nothing found

- **CLAUDE.md link paragraph:**
  - "its `R/` none since link v0.115.1": at v0.115.1 and on main, the only `getFromNamespace` hits in `R/` are comments and the walker. v0.115.0 had three calls.
  - "its tests take several": the real fresh internals link's tests take through `getFromNamespace()` number two, `.frs_state` and `.frs_range_pred`. The other names are planted fixtures.
  - The knowledge package takes `.frs_near_river_specs()` and `.frs_run_connectivity()` in `R/`, and has a floor on fresh but no pinned version. Its `data-raw/walk_bank_check.R` also takes `.frs_near_river_walk_sql()`, which is a script rather than the package.
  - The `link-tests` workflow runs on every `pull_request`.
  - `frs_sql_num()` refuses a vector and `NA`, and `test-utils.R` pins both on the internal.
- **Removed exports:** no caller of `frs_habitat_species()`, `frs_habitat_partition()`, `.frs_thr_label()` or the deleted test files remains in `R/`, `tests/`, vignettes, `data-raw/*.R`, README, `_pkgdown.yml`, or link's main. On a `git archive` copy of HEAD, roxygen regenerated `man/` and `NAMESPACE` with no difference, and `pkgdown::check_pkgdown()` passed.
- **Docker (`docker compose config` 2.15.1 on a copy):**
  - The default publishes on 127.0.0.1, and an empty `FRESH_DB_BIND` does too.
  - An address in `FRESH_DB_PORT` is refused, by `config` and by `ps`.
  - `FRESH_DB_BIND` in `.env` applies, and an exported value outranks it.
  - A `ports:` entry in an override is added beside the base one.
  - The override `environment:` entries replace the three login values.
- **Private text:** searched the diff's added lines for home paths, host names, tailnet addresses and private repository names, and found none. The repository the CLAUDE.md paragraph names as taking internals is public.
- **Not run:** no test file or suite, and nothing written to the database.
