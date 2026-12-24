# Code-check round 1: branch 357 (#334, #336)

## Checklist read

- `code-check-infra.md`: in full.
- `code-check.md`: the prose of all 14 headings under Mechanisms, plus "Do not edit files a long test run is reading", "Test the cold/create path of idempotent code, not just the warm no-op" and "Documentation Staleness". The other 22 of its 39 headings were not read.
- `code-check-shell.md`: 20 of 77 headings, each from its start and the long ones cut short: the two bash 3.2 traps, quoting, paths, the `mktemp` template, BSD vs GNU sed/grep, `&` over a `&&` list, git plumbing defaults, `if ! cmd`, a second EXIT trap, a failed fetch, `curl -o` without `-L`, a failed `cd`, cleanup on EXIT, `a && b || c`, `for x in $(cmd ...)`, `pipefail` and SIGPIPE, a Python CLI's log, `local`, `wait`, psql interpolation. 57 not read.
- `code-check-r.md`: 21 of 136 headings, each from its start and the long ones cut short: tests that do not run, testthat's `error` column, `skip_if_not()`, driver value types, `::text` comparisons, top-level `on.exit()`, `data-raw/` and the source tree, `identical()` on reader results, tests under `R CMD check`, `sort()`/`order()` collation, `match()` and NA, `expect_false(identical())`, Postgres row order, Rscript reading as it runs, float formatting, `read.delim()` quoting, `information_schema` lookups, undeclared `pkg::`, `ifelse()` on all-NA, zero-length `paste()`, what `R CMD build` ships. 115 not read.
- `code-check-spatial.md`: 7 of 101 headings: ogr2ogr column order, a GDAL failure partway through a read, GDAL's cached failed open, FWA `upstream_route_measure`, the BC WFS cap, bcdata's all-missing column, bcdata's empty result. 94 not read.
- Index: its headings, not every first sentence. Diff: in full. Changed files: read from the bundle or the checkout.

index, diff and changed files read from file, with the limits above.

## What each token covers

| Token | Computed from | The guarded code reads | Not covered |
|---|---|---|---|
| `uq_species_code` ("the schema is whole") | one constraint on `whse_fish.species_cd` | schema `bcfishobs`, `bcfishobs.observations` and its columns, `whse_fish.wdic_waterbodies` | the `bcfishobs` schema itself, and any `db/v*.sql` added after v0.3.2: finding 1 |
| the source table exists (`to_regclass`) | its name | its columns and types | columns and types; no effect seen, `observation_key` was equal on all 382,527 rows compared |
| head fix | source of `fwa_locatealong` | the same function | nothing that matters: the tests behind it still assert the behaviour |
| watershed fix | source of `fwa_watershedatmeasure` and `fwa_upstreambordercrossings` | the same functions | a hand-edited function that drops the text but keeps the defect; the test then runs and fails, so it is loud |
| `require_rows` | the count is not 0 | a complete load | a load that is short but not empty; the comment claims only the empty case |

The function-source keys were checked against fwapg's `schema.sql` and both pending migrations: each key reads "missing" on the old source and "present" on its own fix.

## Findings

- **[severity: fragile]** docker/load.sh:205-214 — The token for "the schema is whole" is on a table outside the `bcfishobs` schema, so the loader can keep a schema that is not there. If schema `bcfishobs` is dropped and `whse_fish.species_cd` is not (only the first of the two statements printed at 219-220 was run, or someone dropped the schema by hand), line 213 is true. The loader prints "already in place: keeping it", empties and reloads the lookups and the source table, then fails in `process.sql` because the schema is missing. Every rerun does the same and never reaches the message that says what to drop. The comment at 205-206 is also true only while v0.3.2 is the last schema file: line 223's glob applies any later one on a fresh database, but a database stopped before it, or built before it existed, is accepted as whole. Also requiring `to_regclass('bcfishobs.observations')` in `HAS_SCHEMA` closes the first case, provided `HAS_PART` also counts a leftover `whse_fish.species_cd`; it already counts `wdic_waterbodies`. From reading the code and the bcfishobs SQL; not run.
  - **Rule:** code-check.md "A proxy is not the property" ; code-check.md "A guard's scope, escape hatches, and remedies"
- **[severity: fragile]** docker/README.md:140 — "A run that fails partway leaves the old observations beside newer source tables" is false for one failure. bcfishobs's `load_supporting_data.sh` runs each `truncate` and each `\copy` as its own `psql -c`, so the truncate commits first. If the copy then fails or loads nothing, that lookup is left empty, not newer. The old observations do survive, because `process.sql` is one transaction. A reader who joins the lookups after a failed run gets no species names.
  - **Rule:** code-check-infra.md "Two-statement DELETE/INSERT into a persist table is not atomic"
- **[severity: fragile]** data-raw/logs/bcfishobs_load_334/instance.sh:12 — The header says the fwapg commit is "in stamp.txt". No script writes that file: `run.sh` writes `<label>_stamp.txt` (run.sh:6, 25). Someone rebuilding the instance from this header looks for a file that is not there.
  - **Rule:** code-check.md "Documentation Staleness"

## Checks that found nothing

- Private text in the diff's added lines: absolute home-directory paths, host names, tailnet names and addresses, literal passwords, access keys. CLAUDE.md's trial example uses a home-relative checkout path, as the example it replaces did.
- Names the branch removed (`frs_indexpoint_current`, `local_fwapg_indexpoint`): none left in code.
- Not run: the test suite, any mutation of the gate, `load.sh`, and any database query.
