## Checklist read

- `code-check-infra.md`: in full.
- `code-check.md`: the prose of all 14 H3s under `## Mechanisms` (table rows skipped), plus "Test a persistent change through its per-process override first", "Documentation Staleness", "Process Visibility", "Secrets in Committed Files", "Firewall Defaults", "Credentials". 19 of 39 H3s not read.
- `code-check-r.md`: "A `data-raw/` script must load the source tree, not the installed package", "Tests that silently do not run", "testthat counts an uncaught error under `error`, not `failed`", "Inserting a helper between a roxygen block and its function rebinds `@export`", "Under `R CMD check`, tests run from a temp dir against the INSTALLED package", "A `function(...)` mock hides arguments the real callee no longer accepts", "A `pkg::` call in a test passes `devtools::test()` and fails `R CMD check` if `pkg` is undeclared". 131 of 138 not read.
- `code-check-shell.md`: "Quoting", "Git plumbing calls whose default answers a different question", "An apostrophe in a comment inside a single-quoted program closes the program". 74 of 77 not read.
- `code-check-spatial.md`: none; no heading names a shape this diff uses. 103 of 103 not read.

index, diff and changed files read from file

## Findings

- **[severity: fragile]** NEWS.md:3 and docker/docker-compose.yml:22: "so it answers only the machine it runs on" and "The database answers this machine only" are written for every Docker Engine. The same branch says otherwise in docker/README.md:96: Docker Engine older than 28.0.0 also lets other hosts on the same network segment reach a port published to 127.0.0.1. A reader on an older Linux engine who goes by the release note or the file header will believe the public login is unreachable and leave it in place. The README qualifies the claim; these two copies of it do not. This is not one of the sentences (a) to (d) that earlier rounds changed. The fix is to add the same qualification, or "on Docker Engine 28.0.0 or later", to both.
  - **Rule:** code-check.md "Documentation Staleness"

## The mechanism behind the earlier findings

A sentence written over a whole population was settled from the one member in front of the author, or carried over from what it replaced. Two things that agree there were taken to agree everywhere:

- (a) The newest link stood for every release.
- (b) The old internals were called by position, so that was carried to the export calls, which name their arguments.
- (c) Where a checkout has a `docker/.env`, "what `.env` names" and "what Compose resolves" agree. Without one they do not.
- (d) One instance stood for every instance.

Every place it reaches:

| Place | Population the sentence covers | Result |
|---|---|---|
| NEWS "Breaking for link v0.56.0 to v0.115.0" | every link release | Holds. Grepped every tag: v0.56.0 to v0.115.0 name the internal in `R/`, earlier and later tags do not, and no tag names either removed function. |
| NEWS and compose header, "this machine only" | every Docker Engine | Fails below 28.0.0: the finding above. |
| docker/README.md "Ports", first sentence | every engine | Holds, qualified in the same paragraph. |
| README step 2, "for every command" | Compose commands that read the file | Holds for `config` and `ps`, both run here. Others not run. |
| README step 3, "With no `FRESH_DB_IMAGE` set, the image is this file's default" | every configuration | Not true where an override file sets `image:`, which outranks even an exported `FRESH_DB_IMAGE` (rendered). Step 3 reads the rendered `image:`, so the comparison still catches it, and "Image" already says not to set it in an override. Not raised. |
| README step 3, comparing `source:` with the mount's `.Source` | every mount kind | Agree for a bind mount. A named volume would print differently, which only makes a reader stop. Not raised. |
| CLAUDE.md, "its `R/` none since link v0.115.1; its tests take several" | link's takers | `R/` holds. The tests take two through `getFromNamespace()`, `.frs_state` and `.frs_range_pred`. link also has a `data-raw/` script that reaches one internal with `:::`, off the run path; the paragraph's list did not cover that before this branch either. Not raised. |
| CLAUDE.md, the knowledge package's two internals and no pinned version | knowledge's `R/` | Holds: two takes in `R/`, a floor on fresh and an unpinned `Remotes:`. |
| test-link_exports.R, how link passes arguments | link's three call sites | Holds: two named, `frs_sql_num()` positional. |
| test-link_exports.R, "the calls below protect that" | a reorder of the internal's formals | Holds: either the export-against-internal comparison or the export's literal expectations would fail. |
| planning/active/findings.md:56, the internals link's tests "take" | link's tests | Overstated, five named against two taken: one is a comment mention, one appears only as a temp table name, one is an `exists()` check. Work record only, errs toward caution. |
| planning/active/task_plan.md:35 and :58, checked-off bullets | - | Still carry the wording rounds 1 and 2 corrected ("oldest link", "`docker/.env` names"). Do not copy either into the PR body. |

## Checked, nothing found

- **Generated files:** roxygen on a `git archive` copy of HEAD gives the committed `man/` and `NAMESPACE`.
- **Removed names:** no reference to either removed function, `.frs_habitat_models`, `.frs_thr_label` or the deleted test files remains outside NEWS, planning and old logs.
- **`link_tests.R` and the workflow:** nothing left reads the removed `internals` field, and the header's list of failing conditions matches `compare_runs()`.
- **Compose, on a copy of `docker/`:** the default publishes one entry on 127.0.0.1, and an address in `FRESH_DB_PORT` is refused.
- **Private text:** searched the diff's added lines for home paths, host names, tailnet addresses and private repository names, and found none.
- **Not run:** no test file or suite, nothing written to any database, no `docker compose up`, `run` or `down`.
