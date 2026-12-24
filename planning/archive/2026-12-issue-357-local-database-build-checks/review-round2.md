# Code check, round 2 (#357)

Reviewed: the committed HEAD of the fixes branch, `b21a8a6d`, against its base.

## Checklist read

- `code-check-infra.md`: in full.
- `code-check.md`: the prose of the 14 headings under "Mechanisms" (tables skipped), and 8 more: "Do not edit files a long test run is reading", "Test the cold/create path of idempotent code, not just the warm no-op", "A preview flag is only safe if it previews", "Documentation Staleness", "An assertion that matches an interpolated value cannot see the claim around it", "Process Visibility", "Secrets in Committed Files", "Credentials". 17 of its 39 headings not read past the index.
- `code-check-r.md`: 26 headings: `on.exit()` at top level, source tree in `data-raw/`, tests that silently do not run, `error` against `failed`, `skip_if_not()`, `R CMD build` directories and the `.git` file, driver values, `::text`, zero-length `paste()`, `identical()` on reader results, tests under `R CMD check`, `sort()` and `order()`, `match()` and NA, `expect_false(identical())`, `summarise()` order, `tempfile()`, failure snapshots, Postgres row order, float formatting, `information_schema`, Rscript reading as it runs, `pkg::` in a test, `Rscript -e`, `\<` and `\>`, `ifelse()`. 110 not read past the index.
- `code-check-shell.md`: 26 headings: `git diff a..b`, bash 3.2 traps, Quoting, Paths, `mktemp`, BSD against GNU, `&` over `&&`, `main` on a fork, git plumbing, `if ! cmd`, psql, second EXIT trap, `local`, `grep -c`, failed `git fetch`, a fetch that delivers, `curl -o`, failed `cd`, apostrophe in a comment, awk `==`, EXIT against RETURN, `for x in $(cmd …)`, sed/awk range, Python CLI log, `a && b || c`, SIGPIPE. 51 not read past the index.
- `code-check-spatial.md`: 11 headings: bcdata's empty result, all-missing column and error text, the WFS cap, point on a polygon edge, GDAL's partial read and cached failed open, HTTP range, FWA `upstream_route_measure`, FWA main flow, ogr2ogr column order. 90 not read past the index.
- index, diff and changed files read from file

## What each token covers

| Token | Computed from | What the guarded code reads | Not covered, and whether it matters |
|---|---|---|---|
| "the schema is whole" (`docker/load.sh:209`) | `bcfishobs.observations` exists, and constraint `uq_species_code` on `whse_fish.species_cd`, which the last schema file adds | `observations`, `whse_fish.species_cd`, `whse_fish.wdic_waterbodies`, the source table | `wdic_waterbodies` dropped by hand with the rest intact: the schema is kept and the load then stops at its truncate. Loud, before `process.sql`, so `observations` is untouched. Not a finding. Column shapes are not read either; a run stopped after any one schema file is caught by `HAS_PART`. |
| "the source table is there" (`docker/load.sh:200`) | the table exists | its columns and types | A table of another shape fails in the load or in `process.sql`, loudly, and `process.sql` is one transaction. |
| `require_rows` | one count above 0 | the whole table | A short load. Accepted already. |
| head case (`frs_fwapg_head_current()`) | `fwa_locatealong()` source lacks the open-top comparison | `fwa_locatealong()` | An unfixed function worded another way counts as current; the test then runs and fails, not skips. The key matches the old text in fwapg's `newgraph` schema and not the rework's, whose function body carries no comment repeating the old comparison. |
| watershed (`frs_fwapg_watershed_current()`) | `fwa_watershedatmeasure()` source lacks `exbc`, or `fwa_upstreambordercrossings()` has the clamp | both functions | Same direction: a wrong "current" runs the test and it fails. `newgraph`'s `drop_exbc` leaves no `exbc` inside the function body, and the rework has the clamp. |

## Findings

- **[severity: fragile]** data-raw/logs/bcfishobs_load_334/compare.R:12-13,72-73 — The class "tie" does not test for a tie. It tests that the match type and the distance are unchanged, which is also true of an observation still on the same stream segment whose measure moved, and of a stream whose measures were renumbered between the two fwapg loads. Such a row is printed as "tie" and never reaches "other: needs explaining", the one class meant to surface it. Run on made-up rows, lines 66-73 class a row on the same blue line, same distance, measure 100 against 100.5, as `tie`. Both tables carry `linear_feature_id`, and the query at lines 32-34 does not fetch it; a real tie needs two different segments. This matters because the counts are to be quoted as the explanation of every moved row.
  - **Rule:** code-check.md "A proxy is not the property"
- **[severity: fragile]** data-raw/logs/bcfishobs_load_334/compare.R:10-11,71,73 — "input" wins over the other classes and is set by any of three columns, whichever match type the row has. `process.sql` reads `wbody_id` for lakes and wetlands only (types D and E) and `new_watershed_code` for the other types only (A to C). So a D row whose `new_watershed_code` changed is classed `input`, although that column cannot have moved it: a made-up D row with distance 0 against 250 and only that column changed comes out as `input`. An unexplained move is reported as explained.
  - **Rule:** code-check.md "A proxy is not the property"
- **[severity: fragile]** data-raw/logs/bcfishobs_load_334/compare.R:12-13 — "process.sql picks among those in no fixed order" is false for match types D and E. Their final pick is `DISTINCT ON (e.observation_key) … ORDER BY e.observation_key, e.downstream_route_measure`, so among equally far blue lines the lowest measure wins. Only the A, B and C picks have no order past the key (as does the pick of a segment within one blue line, for every type). A D or E row that changed blue line at equal distance is therefore not explained by the stated reason.
  - **Rule:** code-check-r.md "Postgres row order is never fixed unless the query fixes it, so a pick, a float sum and a presence check can each depend on it"
- **[severity: fragile]** CLAUDE.md:258 (and tests/testthat/helper-db.R, the comment above `frs_fwapg_src()`'s two keys, "a database can have either without the other") — False in one direction. The only fix named for the head case is the rework, and CLAUDE.md:261 says the rework also ends the watershed error by itself, which its migration confirms (it clamps the fraction in `fwa_upstreambordercrossings()`). So a database can have the watershed fix alone, as a `newgraph` build does, and none of the named migrations gives the head case alone. A reader who trusts the sentence would look for a state no fwapg branch produces.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

## Checked and found sound

- The gate tests: with `FRESH_FWAPG_CURRENT=true` and a fix absent, that fix's test and its gate test run and fail; an unreachable database is an error in both gate tests, each on its own connection. Read, not run.
- The last test of `test-frs_migration_trial.R`: a trial that changes no function in `whse_basemapping` fails, and the rollback is compared with the state before it.
- The three places round 1 changed (`docker/load.sh` stage 4, the partial-failure sentence in `docker/README.md`, the header of `instance.sh`): nothing found in the fixes.
- `gate_run.R`, `suite_run.R`, `suite_cmp.R`: failures and errors are counted apart, and skips apart from both. Read, not run.
- `NEWS.md` and `docker/README.md`: each changed sentence checked against `load.sh`, bcfishobs's SQL and fwapg's schema.
- The trial recipe in `CLAUDE.md`: both files exist on the branches it names.
- `CLAUDE.md`'s sentence on the subbasin script: the script asks for a row, not just the view, before it uses a database, so an empty view does send it to the second one.
- Private text in the diff's added lines: absolute home-directory paths, host names, network addresses, tunnels, access keys, machine sizes. The only passwords are the local container's published default.
- Not run: the test suite, `load.sh`, and any database query. The class lines of `compare.R` were run on made-up rows.
