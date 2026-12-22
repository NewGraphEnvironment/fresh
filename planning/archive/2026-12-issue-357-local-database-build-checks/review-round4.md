# Code check, round 4: the enumeration (#357)

## Checklist read

- `code-check-infra.md`: in full.
- `code-check.md`: the prose of all 14 headings under "Mechanisms" (table rows skipped), and 10 more: "Do not edit files a long test run is reading", "Test a persistent change through its per-process override first", "Test the cold/create path of idempotent code, not just the warm no-op", "Percent-encode a URL at construction, not at consumption", "Documentation Staleness", "An ordered dispatch makes severity ordering load-bearing, and nothing enforces it", "An assertion that matches an interpolated value cannot see the claim around it", "Process Visibility", "Secrets in Committed Files", "Credentials". 15 not read past the index.
- `code-check-shell.md`: 25 headings, evidence blocks skipped and long ones cut short: bash 3.2 traps, Quoting, Paths, `mktemp`, BSD against GNU, GNU `stat`/`date`, `sed -n` with `d`, last line without a newline, `&` over `&&`, shadowed commands, psql, second EXIT trap, `local`, `if ! cmd`, `grep -c`, `pwd` case, failed `git fetch`, `curl -o`, failed `cd`, apostrophe in a comment, EXIT against RETURN, `for x in $(cmd …)`, Python CLI log, `a && b || c`, SIGPIPE under `pipefail`. 52 not read past the index.
- `code-check-r.md`: 22 headings, cut the same way: top-level `on.exit()`, `data-raw/` and the source tree, tests that silently do not run, `error` against `failed`, `skip_if_not()`, `expect_gt()` and `info`, `R CMD build` directories, `.Rbuildignore` comments, driver values, `::text`, tests against the installed package, CSV whitespace, `sort()`/`order()`, a global option, `match()` and NA, `expect_message()`, `tolerance`, Postgres row order, `%g` in SQL, float formatting, `information_schema`, Rscript reading as it runs. 115 not read past the index.
- `code-check-spatial.md`: 11 headings, cut the same way: bcdata's empty result, a point on a polygon edge, coordinates kept as attributes, `-srcnodata` with alpha, `gdal_utils()` not raising, bcdata's all-missing column, the WFS cap, bcdata's error text, FWA `upstream_route_measure`, FWA lookup area, ogr2ogr column order. 90 not read past the index.
- index, diff and changed files read from file

## What each token covers

| Token | Computed from | What the guarded code reads | Not covered, and whether it matters |
|---|---|---|---|
| "the schema is whole" (`HAS_SCHEMA`, `docker/load.sh:209`) | `bcfishobs.observations` exists, and `uq_species_code` is on `whse_fish.species_cd` | also `whse_fish.wdic_waterbodies`, the columns of all three, any schema file newer than v0.3.2 | `wdic_waterbodies` dropped alone stops at its truncate, before anything changes. A newer schema file is not applied to a kept schema; `process.sql` then fails inside its own transaction if it needs it. Both loud: no finding. |
| "something of the schema is there" (`HAS_PART`, 213) | any table in `bcfishobs`, or either lookup | the schema files' bare `CREATE TABLE` statements | Nothing. An empty `bcfishobs` schema sets none of it, and v0.2.0 creates that with `IF NOT EXISTS`. After the two printed DROPs it is false. |
| "the source table is there" (`HAS_SOURCE`, 200) | its name | its columns and types | A wrong shape fails loudly. The two shapes known give equal keys on all 382,527 rows. |
| `require_rows` (182) | a count above 0 | whole tables | A short load. The comment claims only the empty case, and the README says no more. |
| head case (`frs_fwapg_head_current()`) | the open-top comparison is absent from `fwa_locatealong()` | `frs_point_locate()`, which calls that function | Nothing that matters: a function broken another way runs the test and fails it. |
| watershed (`frs_fwapg_watershed_current()`) | `exbc` absent from `fwa_watershedatmeasure()`, or the clamp in `fwa_upstreambordercrossings()` | `fwa_watershedatmeasure()`, which also calls `fwa_slicewatershedatpoint()` | The second source of the error. Every place that describes the key now says so (rows below), and the test pins the first source alone. No finding. I looked for a third source: `ST_LineInterpolatePoint` is called nowhere else in `whse_basemapping`, and the one other fraction, in `fwa_watershedatmeasure()`, passes 1 only on a segment under 0.004 m, where the shortest is 0.00985 m. |
| "both fixes are there" (the migration-trial skip) | both keys | the text of every `whse_basemapping` function before and after the trial | With the rework alone both keys hold, though `drop_exbc` would still change a function. The test then skips rather than fails; no database in use is in that state. |
| `instance.sh` config guard | project, container, port, data directory, image, as compose resolves them | also the loader's mounts and `DATABASE_URL` | The mounts are read-only and resolved by `cd` first. `DATABASE_URL` names the project's own `db` service. No finding. |
| "the first instance is untouched" (`first_instance.tsv`) | container id and start time | the database's contents | The contents. The records claim the container only. |

## Every claim and guard

"Saved" output or results are the run's own files kept outside the repo. Queries were read-only: `SELECT`s on the scratch build (5433), catalog `SELECT`s only on the live database (5432).

| # | Where | Claim or guard | How checked | Verdict |
|---|---|---|---|---|
| 1 | NEWS.md:3 | `loader --bcfishobs` loads observations again | `full.log` ends in 375,959 rows, `full.done` 0 | TRUE |
| 2 | NEWS.md:3 | it ran a Makefile bcfishobs no longer has, so it stopped after the fwapg load | `make all` in `origin/main`'s `load.sh`; the Makefile was removed in bcfishobs ba52e62; stage 4 follows stage 3 | TRUE |
| 3 | NEWS.md:3 | `--bcfishobs-only` adds or replaces observations in a loaded database | `load.sh` 26-34, 192-255; `again.log`, `after_drops.log` | TRUE |
| 4 | NEWS.md:3 | an unknown argument is refused | `load.sh:32`; `refusals.txt`, rc=2 | TRUE |
| 5 | NEWS.md:3 | read them from `bcfishobs.observations` | `process.sql` fills that table only; query on the scratch build: 375,963 rows, the events tables 0 | TRUE |
| 6 | NEWS.md:4 | each fix is checked on its own, so a database with one runs that fix's test | gate file 89, 116; `gate_states.txt` `scratch_plain`, recomputed from the saved result files | TRUE |
| 7 | NEWS.md:4 | no package code changes | `git diff --stat origin/main...HEAD -- R inst` is empty | TRUE |
| 8 | docker/README.md:24,27 | `--bcfishobs` does both in one run on an empty database; a filled one takes `--bcfishobs-only` | `load.sh` read; `full.log`, `again.log` | TRUE |
| 9 | docker/README.md:27 | stages 1-3 cannot run twice: `schema.sql` creates its schemas outright | six `CREATE SCHEMA` with no `IF NOT EXISTS` in fwapg `db/schema.sql` at 7e4327b | TRUE |
| 10 | docker/README.md:132 | stage 4 fills the source table, two lookups and `bcfishobs.observations` | `load.sh` 233-253; row counts on the scratch build | TRUE |
| 11 | docker/README.md:136 | bcfishobs creates three `fiss_fish_obsrvtn_*` relations and no longer fills them, so they stay empty | `db/v0.2.0.sql` creates them, no insert into them in bcfishobs's `sql/`; 0 rows in each on the scratch build | TRUE |
| 12 | docker/README.md:138 | stage 4 repeats `process.sh`'s two load steps and never calls it | `load.sh` 236-252 against `process.sh`, option by option; no call to it | TRUE |
| 13 | docker/README.md:138 | that script goes on to publish the result | `process.sh` 46 and 89, both after the load | TRUE |
| 14 | docker/README.md:140 | a rerun empties and reloads the source, the two lookups and `observations` | `OGR_TRUNCATE=YES`; truncates in `load_supporting_data.sh`; `TRUNCATE` in `process.sql` | TRUE |
| 15 | docker/README.md:140 | it reaches the first instance unless the shell holds a second one's exports | `docker compose config` with nothing exported: project `docker`, container `fresh-db`, port 5432 | TRUE |
| 16 | docker/README.md:140 | the source is refreshed upstream, so observations come and go | 378,971 against 382,527 source rows; `compare.txt`: 1,769 keys gone, 1,770 new | TRUE |
| 17 | docker/README.md:140 | where two segments are equally near, bcfishobs keeps either one | `process.sql` 157-163: `DISTINCT ON` with no order among equals | TRUE |
| 18 | docker/README.md:140 | 0.6% of 375,958 changed place between two runs | recomputed from the two saved snapshots: 2,386 of 375,958, 0.63% | TRUE |
| 19 | docker/README.md:140 | some by more than a kilometre | same snapshots: 12 rows whose distance from the point changes by over 1,000 m, which is a lower bound on the move | TRUE |
| 20 | docker/README.md:140 | six were in one run only | same snapshots: 1 and 5 | TRUE |
| 21 | docker/README.md:140 | a run that fails partway leaves the old observations beside newer or empty inputs until one finishes | `process.sql` is one transaction and runs last; the inputs are truncated before it | TRUE |
| 22 | docker/README.md:140 | the stage ends by printing the four row counts | `load.sh` 248-253: three are printed before `process.sql`, one after; `full.log` 8175-8177 against 8211 | **FALSE** |
| 23 | docker/README.md:140 | it exits non-zero if any is 0 | `require_rows`; `smoke.log`, rc=1 | TRUE |
| 24 | docker/docker-compose.yml:7-8 | `--bcfishobs-only` adds observations; `--bcfishobs` does both in one run | `load.sh` 26-34 | TRUE |
| 25 | docker/load.sh:10-13 | usage: three forms and what each loads | `load.sh` 26-34, 75, 192 | TRUE |
| 26 | docker/load.sh:15-17 | stages 1-3 need an empty database, so `--bcfishobs-only` is how observations are added or replaced | as README 27 | TRUE |
| 27 | docker/load.sh:58 | checked before stage 1, so a missing checkout does not cost a full load | order of the script; `refusals.txt`, second case | TRUE |
| 28 | docker/load.sh:62-63 | message: the named file is missing; set `BCFISHOBS_DIR` to a current clone | printed with the failing `$f`; the three files exist at bcfishobs dd9a5e5 | TRUE |
| 29 | docker/load.sh:176-178 | `process.sh` publishes after loading; its two load steps are repeated here | `process.sh` read | TRUE |
| 30 | docker/load.sh:178 | `load_supporting_data.sh` only loads | that file read: truncate, `curl`, `\copy` | TRUE |
| 31 | docker/load.sh:180-181 | `curl -s` hands an error page to `\copy`, which can load no rows and exit 0 | a one-line body read as a CSV header loads 0 rows, exit 0 | TRUE |
| 32 | docker/load.sh:196-198 | the first schema file has a view on the source table, so that table comes first | `db/v0.2.0.sql:79`, the view joins it | TRUE |
| 33 | docker/load.sh:197-198 | `observation_key` is a hash of the columns as text | `process.sql:84`: `digest(concat_ws('\|', ...), 'sha1')` | TRUE |
| 34 | docker/load.sh:205 | its schema files cannot be run twice | `db/v0.2.0.sql` 6, 20, 31: bare `CREATE TABLE` | TRUE |
| 35 | docker/load.sh:205-207 | v0.3.2, the last, adds `uq_species_code` to a table outside the `bcfishobs` schema | `db/v0.3.2.sql`; the constraint is on `whse_fish.species_cd` on the scratch build | TRUE |
| 36 | docker/load.sh:207 | with that and the output table both there, the schema is kept | `load.sh` 209-217; `again.log` | TRUE |
| 37 | docker/load.sh:207-208 | with only some of its relations there, a run stopped partway or something was dropped by hand | a third route: a finished schema older than v0.3.2 also sets HAS_PART and not HAS_SCHEMA; the message at 221 names it | **FALSE** |
| 38 | docker/load.sh:217 | message: schema already in place, keeping it | printed only when HAS_SCHEMA is t | TRUE |
| 39 | docker/load.sh:219-221 | message: what is needed, and three causes | needs match 209-212; the three causes cover the routes found | TRUE |
| 40 | docker/load.sh:221-224 | message: run both DROPs, then the loader again | after both, no arm of HAS_PART holds; `after_drops.log` applies v0.2.0 to v0.3.2 and ends in 375,963 rows, rc 0 | TRUE |
| 41 | docker/load.sh:235 | `process.sh`'s load, with its options | `ogr2ogr` options compared one by one | TRUE |
| 42 | docker/load.sh:246-247 | `process.sql` empties `observations` and refills it from these | `process.sql` read; it reads all three tables | TRUE |
| 43 | docker/load.sh:187 | message: the table is empty after its load | printed only when the count is 0 | TRUE |
| 44 | CLAUDE.md:250-254 | the recipe writes the two migrations out of their branches | both paths resolve on `origin/newgraph` and `origin/indexpoint-tiebreak`; md5 equal to the files trialled | TRUE |
| 45 | CLAUDE.md:258 | a database can have the watershed fix without the head case | function sources on the scratch build: no `exbc`, open top | TRUE |
| 46 | CLAUDE.md:260 | the head case comes with fwapg#41's rework on `indexpoint-tiebreak` | its migration replaces `fwa_locatealong()` with a closed top | TRUE |
| 47 | CLAUDE.md:260 | `newgraph` has a migration of the same filename that replaces `fwa_indexpoint()` alone | md5 differ; the only `CREATE FUNCTION` in newgraph's file | TRUE |
| 48 | CLAUDE.md:261 | `drop_exbc` removes the call; the rework keeps it and clamps its fraction | both migrations read | TRUE |
| 49 | CLAUDE.md:261 | the same error can also come from `fwa_slicewatershedatpoint()`, where a measure is farther above its segment's start than `length_metre` | ran `frs_watershed_at_measure()` read-only at all four positions: raises, context names that function; each measure is past `length_metre` | TRUE |
| 50 | CLAUDE.md:261 | only the rework clamps that one, and the key does not cover it | the two migrations read; key at `helper-db.R` 99-105 | TRUE |
| 51 | CLAUDE.md:263 | a gated test skips without its fix, saying what is missing | `helper-db.R` 156-157 | TRUE |
| 52 | CLAUDE.md:264-268 | with `FRESH_FWAPG_CURRENT=true` that fix's test and its gate test fail, on a direct connection | gate file 145-159; saved results of `live_current` and `scratch_current` | TRUE |
| 53 | CLAUDE.md:268-270 | on a newgraph build: watershed present, head case failing | `scratch_current`: pass and FAIL | TRUE |
| 54 | CLAUDE.md:431 | the road and railway layers are never in a `docker/` database | no such load in `load.sh` or fwapg's `load.sh` | TRUE |
| 55 | CLAUDE.md:431 | the script reads fish observations from a view bcfishobs no longer fills, empty even with `--bcfishobs` | script read; 0 rows on the scratch build; #390 says the same | TRUE |
| 56 | CLAUDE.md:431 | the script reads each from a second database named by `LAYERS_PG*` when the first lacks it | `has_layers()` needs a row, so an empty view counts as lacking | TRUE |
| 57 | research/fwa_point_snap.md:3 | 2026-12-22 for which migration does what; #336 among the issues | matches 87-96 and #336's body | TRUE |
| 58 | research/fwa_point_snap.md:87-88 | every change in the sweep came with the rework; adding `drop_exbc` moved nothing more | `indexpoint_266/sweep.txt`: state `both` equals `tiebreak` | TRUE |
| 59 | research/fwa_point_snap.md:88 | the sweep never ran `drop_exbc` alone | its states are base, tiebreak and both | TRUE |
| 60 | research/fwa_point_snap.md:89-90 | by itself it ends the error above, by removing the call the rework keeps and clamps | 359434058 at 159 raises nothing on the scratch build; both migrations read | TRUE |
| 61 | research/fwa_point_snap.md:90-92 | it leaves the same error where `fwa_slicewatershedatpoint()` raises it, which the rework clamps | as CLAUDE.md 261 | TRUE |
| 62 | research/fwa_point_snap.md:92-94 | it does not resolve a measure at a stream's head | saved results of `live_trial_exbc` and `scratch_plain`: head case skips on its key; the function still has the open top | TRUE |
| 63 | research/fwa_point_snap.md:94-96 | "the tiebreak migration" here is the rework; newgraph's same-named file replaces `fwa_indexpoint()` alone | md5 of the file the 2026-10 sweep used equals the rework's | TRUE |
| 64 | tests/testthat/helper-db.R:66-67 | source lower case, whitespace removed; `character(0)` if absent | `frs_fwapg_src()` read; a query of no rows gives `character(0)` | TRUE |
| 65 | tests/testthat/helper-db.R:75-76 | a database can have the watershed fix without the head case | as CLAUDE.md 258 | TRUE |
| 66 | tests/testthat/helper-db.R:77-79 | each key reads source, never the behaviour; an absent function is never current | 84-105: `length(src)` tested in both | TRUE |
| 67 | tests/testthat/helper-db.R:81-82 | `fwa_locatealong()`'s first version could not place a head measure because it compared the rounded upstream measure with `>` | fwapg history: the versions from ceb59ac (2020-09) to f28ec82 (2022-04) compare unrounded | **FALSE** |
| 68 | tests/testthat/helper-db.R:82-83 | that comparison being gone is the key, so another wording still counts | regex read; it matches the live source and not the rework's | TRUE |
| 69 | tests/testthat/helper-db.R:90-93 | `fwa_upstreambordercrossings()` raises the error, reached through `exbc`; one migration drops the step, another clamps | function sources and both migrations read | TRUE |
| 70 | tests/testthat/helper-db.R:94-96 | the key covers that route alone; the other is clamped only by the second migration | as CLAUDE.md 261 | TRUE |
| 71 | tests/testthat/helper-db.R:96-98 | 355995099 at 617.995870748357 still raises on a newgraph build | run read-only on the scratch build: raises | TRUE |
| 72 | tests/testthat/helper-db.R:107-110 | with the variable set, the test of an absent fix fails, and so does its gate test | 156-157 and gate file 145-159 | TRUE |
| 73 | tests/testthat/helper-db.R:139-141 | gives a connection a key says has the fix, trial applied first, or a skip | 142-160 read | TRUE |
| 74 | tests/testthat/helper-test_names.R:11 | `local_fwapg_current()` counts as a connector | the scan learns `helper-db.R`'s connectors; `test-test_table_names.R:122` uses the name | TRUE |
| 75 | tests/testthat/test-frs_fwapg_gate.R:1-3 | two fixes on fresh's own paths, each on its own key | 89, 116 | TRUE |
| 76 | tests/testthat/test-frs_fwapg_gate.R:3-7 | runs with its fix or a trial, else skips; fails under `FRESH_FWAPG_CURRENT` | saved results of the eight states | TRUE |
| 77 | tests/testthat/test-frs_fwapg_gate.R:10-13 | the head case comes with the rework; newgraph's same-named file replaces `fwa_indexpoint()` alone, so its build lacks it | as CLAUDE.md 260 | TRUE |
| 78 | tests/testthat/test-frs_fwapg_gate.R:14-15 | the watershed error is ended by `drop_exbc`, or by the rework by itself | saved results of `live_trial_exbc` and `live_trial_rework`; both migrations read | TRUE |
| 79 | tests/testthat/test-frs_fwapg_gate.R:15-17 | the rework also clamps a second source that `drop_exbc` leaves and no test here covers | as CLAUDE.md 261; the file pins only 359434058 at 159 | TRUE |
| 80 | tests/testthat/test-frs_fwapg_gate.R:87-88 | skip message: cannot place a head measure; the rework does | shown only when the key is false | TRUE |
| 81 | tests/testthat/test-frs_fwapg_gate.R:103-106 | the error comes through `fwa_upstreambordercrossings`; dropped by one, clamped by the other | called directly on the scratch build at 359434058, 159: raises | TRUE |
| 82 | tests/testthat/test-frs_fwapg_gate.R:113-115 | skip message: can raise the error of `fwa_upstreambordercrossings()`; `drop_exbc` drops the call | as above | TRUE |
| 83 | tests/testthat/test-frs_fwapg_gate.R:122-124 | the red side means something only while committed state lacks the fix | 126 asks the key of an untrialled connection | TRUE |
| 84 | tests/testthat/test-frs_fwapg_gate.R:139-144 | one gate test per fix, own direct connection, so nothing unreachable or rolled back turns it green | 145-159; `frs_fwapg_conn()` raises when it cannot connect | TRUE |
| 85 | tests/testthat/test-frs_migration_trial.R:298-299 | skipped only when nothing is left for either fix to change; otherwise a trial that changes nothing fails | 301-314 read. True of the behaviours. On a database with the rework alone, `drop_exbc` would still change a function and the test would skip; no such database is in use | TRUE |
| 86 | tests/testthat/test-test_table_names.R:122 | fixture line calls the renamed connector | name exists in `helper-db.R:142` | TRUE |
| 87 | data-raw/logs/bcfishobs_load_334/instance.sh:2-5 | the only place this move calls `docker compose`; a bare call addresses the first instance | no other committed script calls it; `docker compose config` read. `findings.md:57` records two read-only calls made before the script existed | TRUE |
| 88 | data-raw/logs/bcfishobs_load_334/instance.sh:4-5 | every setting the README section exports is set here, by absolute path | README 102-104 against 22-26 | TRUE |
| 89 | data-raw/logs/bcfishobs_load_334/instance.sh:7-9 | what `up`, `load`, `down` do | 52-57 | TRUE |
| 90 | data-raw/logs/bcfishobs_load_334/instance.sh:11-12 | defaults to checkouts beside the repo; `fwapg-357` is at the commit in `full_stamp.txt` | `git rev-parse` there: 7e4327b, as stamped | TRUE |
| 91 | data-raw/logs/bcfishobs_load_334/instance.sh:14-15 | each call notes the first instance before and after, and fails if it differs | 38-46, 51, 58. A call the config guard refuses exits before either note, having touched nothing | TRUE |
| 92 | data-raw/logs/bcfishobs_load_334/instance.sh:28 | refuse unless what compose resolved is all ours | 29-36 | TRUE |
| 93 | data-raw/logs/bcfishobs_load_334/run.sh:3-5 | forms: `full` on an empty directory, `again` on a loaded one | 28-31, 51 | TRUE |
| 94 | data-raw/logs/bcfishobs_load_334/run.sh:6-7 | files written, `.done` last with the loader's exit status | 16, 52-54. It holds 90 or 91 when the run stops before the loader | TRUE |
| 95 | data-raw/logs/bcfishobs_load_334/run.sh:8 | adapted from `docker_rebuild_324/run.sh` | that file exists and has the same watchdog and stamps | TRUE |
| 96 | data-raw/logs/bcfishobs_load_334/run.sh:35 | stops the loader below FLOOR_G GB free | 36-47 | TRUE |
| 97 | data-raw/logs/bcfishobs_load_334/compare.R:1-6 | compares 5433 with 5432 (only read); rerun and snapshot modes | file read: no write on the live connection | TRUE |
| 98 | data-raw/logs/bcfishobs_load_334/compare.R:8-9 | the live observations and live source table are different editions | `compare.txt`: 76,464 live keys are not in the live source | TRUE |
| 99 | data-raw/logs/bcfishobs_load_334/compare.R:8-9 | most of the first are not in the second | `compare.txt:7`: 299,498 of 375,962 (79.7%) are in it | **FALSE** |
| 100 | data-raw/logs/bcfishobs_load_334/compare.R:9-10 | one-sided keys are described by their own source and looked for in the scratch source | lines 72-80 | TRUE |
| 101 | data-raw/logs/bcfishobs_load_334/compare.R:13-16 | `input`: the columns each match type reads | `process.sql` stages read: D and E on `wbody_id`, A and C on `new_watershed_code`, B on what no code matched | TRUE |
| 102 | data-raw/logs/bcfishobs_load_334/compare.R:17-20 | `tie, line`: equal segments on a chosen line; the one kept decides measure, codes and waterbody key | `process.sql` 157-184 | TRUE |
| 103 | data-raw/logs/bcfishobs_load_334/compare.R:21 | `tie`: two lines equally near, not ordered for A, B and C | `process.sql` 341-345, 386-390, 435-439 | TRUE |
| 104 | data-raw/logs/bcfishobs_load_334/compare.R:98 | counts how many segments of each chosen line are nearest | query below it read | TRUE |
| 105 | data-raw/logs/bcfishobs_load_334/compare.txt:3-6 | row counts | queried on the scratch build; live by catalog estimate only, which agrees for observations and source | TRUE |
| 106 | data-raw/logs/bcfishobs_load_334/compare.txt:7 | 299,498 of 375,962 live keys are in the live source | live table contents were out of bounds; one figure in the file | CANNOT CHECK |
| 107 | data-raw/logs/bcfishobs_load_334/compare.txt:10-12 | counts by match type | scratch queried; live sums to 375,962 | TRUE |
| 108 | data-raw/logs/bcfishobs_load_334/compare.txt:15-22 | 1,769 only in live, 1,770 only in scratch | 375,962 - 374,193 and 375,963 - 374,193 | TRUE |
| 109 | data-raw/logs/bcfishobs_load_334/compare.txt:25-36 | 374,193 shared, 371,755 in place, classes, 1,547 over 1 m, at most 1,479 m | recomputed from `placed_differently.csv`: 2,438 rows, 69 and 2,369, all match pairs, 1,547, 1479.3 | TRUE |
| 110 | data-raw/logs/bcfishobs_load_334/compare_rerun.txt:1-2 | run 1 is a snapshot between the runs, its input columns filled from run 2 | the raw snapshot has no input columns, the one compared has; when it was taken is not recorded in a file | CANNOT CHECK |
| 111 | data-raw/logs/bcfishobs_load_334/compare_rerun.txt:5-17 | counts by type; 1 and 5 keys on one side | recomputed from the two saved snapshots | TRUE |
| 112 | data-raw/logs/bcfishobs_load_334/compare_rerun.txt:20-31 | 375,958 shared, 373,572 in place, 1,533 over 1 m, at most 1,479 m | same: 2,386 moved, 1,533, 1479.3; the class split was not rebuilt | TRUE |
| 113 | data-raw/logs/bcfishobs_load_334/refusals.txt:1-7 | typo rc=2, empty directory rc=1, with their messages | saved output of both runs; `first_instance.tsv` 6 and 8 | TRUE |
| 114 | data-raw/logs/bcfishobs_load_334/refusals.txt:9-13 | three states each refused with this message, rc=1 | saved output of three runs; `first_instance.tsv` 24, 26, 32 | TRUE |
| 115 | data-raw/logs/bcfishobs_load_334/refusals.txt:12-13 | the two DROPs, then the loader: rc=0, 375,963 | `after_drops.log`, `after_drops.done` | TRUE |
| 116 | data-raw/logs/bcfishobs_load_334/refusals.txt:12 | the DROPs were run "as printed" | no output of the DROPs is kept; the reapplied schema shows they took effect | CANNOT CHECK |
| 117 | data-raw/logs/bcfishobs_load_334/refusals.txt:14 | an earlier wording refused a schema stopped after v0.2.0, rc=1 | saved output; `first_instance.tsv:12` | TRUE |
| 118 | data-raw/logs/bcfishobs_load_334/refusals.txt:15-20 | the message | byte for byte the saved output and `load.sh` 219-224 | TRUE |
| 119 | data-raw/logs/bcfishobs_load_334/gate_states.txt:1-5 | what each state is; 5433 is newgraph 7e4327b with the watershed fix only; the two trial files | stamps; function sources on both databases; branch and commit resolve | TRUE |
| 120 | data-raw/logs/bcfishobs_load_334/gate_states.txt:7-24 | the eight states' results | rebuilt from the eight saved result files: every cell agrees. The runs themselves need DDL and were not repeated | TRUE |
| 121 | data-raw/logs/bcfishobs_load_334/gate_states.txt:26 | after the live trials every definition was as before (md5) | no earlier md5 is kept; the three functions read are still the old ones | CANNOT CHECK |
| 122 | data-raw/logs/bcfishobs_load_334/suites.txt:1-7 | live: 966 and 967 blocks, 965 shared, 0 differ, 0 failed, 3256 and 3256 | recounted from the saved shards | TRUE |
| 123 | data-raw/logs/bcfishobs_load_334/suites.txt:9-19 | scratch: 965 shared, 1 differs (skipped by main's single gate, passes here), 3256 and 3257 | recounted from the saved shards | TRUE |
| 124 | data-raw/logs/bcfishobs_load_334/source_table.txt:1-19 | schema of the source table, live against bc2pg's | both catalogs read | TRUE |
| 125 | data-raw/logs/bcfishobs_load_334/source_table.txt:21 | `observation_key` equal on 382,527 of 382,527, `utm_*` numeric or integer | query on the scratch build | TRUE |
| 126 | data-raw/logs/bcfishobs_load_334/source_table.txt:23-26 | the live source table is not the live observations' edition; what follows compares two editions | follows from `compare.txt:7` | TRUE |
| 127 | data-raw/logs/bcfishobs_load_334/source_table.txt:27-62 | key counts by hashed column left out, and the sources of the keys that differ | needs the live table's contents; the arithmetic agrees (378,947 - 306,027 = 72,920) | CANNOT CHECK |
| 128 | data-raw/logs/bcfishobs_load_334/source_keys.R:1-3 | the id, then the eight hashed columns | `process.sql:84` names eight | TRUE |
| 129 | data-raw/logs/bcfishobs_load_334/gate_run.R:1-5 | runs the gate and trial files, one row per test, skips apart from passes | file read; the saved files have that shape | TRUE |
| 130 | data-raw/logs/bcfishobs_load_334/suite_run.R:1-4 | adapted from `docker_rebuild_324/suite_run.R`; shards can go at once | that file exists; per-run test names in `helper-db.R` | TRUE |
| 131 | data-raw/logs/bcfishobs_load_334/suite_cmp.R:1 | compares two runs test by test | file read | TRUE |
| 132 | data-raw/logs/bcfishobs_load_334/second_source.R:1-4 | is the second source on the newgraph build, and does the rework end it; rolled back | file read: `frs_migration_trial()` inside `local()` | TRUE |
| 133 | data-raw/logs/bcfishobs_load_334/second_source.txt:1-4 | committed: raises at all four | run read-only on the scratch build: the same | TRUE |
| 134 | data-raw/logs/bcfishobs_load_334/second_source.txt:5-8 | rework: 1 row at all four | would apply DDL. The rework's clamp in `fwa_slicewatershedatpoint()` supports it | CANNOT CHECK |
| 135 | planning/active/findings.md:31 | the order of `process.sh`'s steps, and which are the load | `process.sh` read | TRUE |
| 136 | planning/active/findings.md:32 | the source must exist before v0.2.0; upstream's README creates it with `bcdata bc2pg -e -c 1` | `db/v0.2.0.sql`; bcfishobs `README.md:53` | TRUE |
| 137 | planning/active/findings.md:32 | the image's bcdata version, GDAL 3.12.1 with Parquet | GDAL from the Dockerfile's base image, Parquet from the loads; the bcdata version needs a container run | CANNOT CHECK |
| 138 | planning/active/findings.md:33 | inferred types could give other keys | `observation_key` hashes text | TRUE |
| 139 | planning/active/findings.md:34 | the sources' sizes and dates; 382,527 features; 192 species, no repeat | the counts are in the scratch build (192 distinct codes); size and date on 2026-12-21 are gone | CANNOT CHECK |
| 140 | planning/active/findings.md:35 | `CREATE SCHEMA fwapg;` and five more | `schema.sql` counted: six | TRUE |
| 141 | planning/active/findings.md:36 | live counts: 375,962 by match type, source 378,971 | types sum to 375,962; both agree with the catalog estimates | TRUE |
| 142 | planning/active/findings.md:40 | `process.sql` fills `observations` only; both events relations hold 0 rows on live | first half read. The live tables were never analysed, so the catalog gives no count | CANNOT CHECK |
| 143 | planning/active/findings.md:40 | the vignette script and two examples name the view | grep: script, `frs_feature_find()`, `frs_break_validate()` | TRUE |
| 144 | planning/active/findings.md:44-49 | table of four functions in three places | sources on both databases and the rework's file, every cell | TRUE |
| 145 | planning/active/findings.md:51 | the rework is a8d00b9; the branch #336 named has newgraph's file (equal md5); only the rework's replaces `fwa_locatealong()` | md5 of the file on every branch | TRUE |
| 146 | planning/active/findings.md:52 | either migration ends the error at the pinned position; the second source and its correction | as CLAUDE.md 261; `sweep.txt` | TRUE |
| 147 | planning/active/findings.md:52 | newgraph's tie-break replaces `fwa_indexpoint()` alone | that file read | TRUE |
| 148 | planning/active/findings.md:53 | `fwa_upstreambordercrossings()` still raises when called directly on newgraph; fresh does not call it | called on the scratch build: raises; no hit in `R/` | TRUE |
| 149 | planning/active/findings.md:57 | what a bare compose command resolves to here | `docker compose config` gives the same five values | TRUE |
| 150 | planning/active/findings.md:57 | `docker/.env` is gitignored, so a worktree has none | `git check-ignore`; absent here | TRUE |
| 151 | planning/active/findings.md:61 | the #324 data directory is gone and `fresh-db-rebuild` still points at it | `docker ps -a` and `docker inspect`: stopped, its source directory absent | TRUE |
| 152 | planning/active/findings.md:65 | types bc2pg makes, `objectid`, no primary key; keys equal on all rows | as `source_table.txt` 1-21 | TRUE |
| 153 | planning/active/findings.md:67 | 306,027 of 378,947 keys shared; release ids 22,948-27,489 in the live source | live table contents were out of bounds; the first pair matches `source_table.txt` | CANNOT CHECK |
| 154 | planning/active/findings.md:67 | the new source's release ids run 13-83,289; all 74,495 live release keys are in the new build | range and count queried on the scratch build; `compare.txt`: the only keys lost are FDIS | TRUE |
| 155 | planning/active/findings.md:71-74 | row counts of the three states | `full.log`, `again.log`; scratch queried | TRUE |
| 156 | planning/active/findings.md:76 | 374,193 shared, 99.35% in place; 1,769 lost, all FDIS, about 0.5% | `compare.txt`; 0.47% | TRUE |
| 157 | planning/active/findings.md:77 | 375,958 shared, 99.37%; one in the first only, five in the second; the build moves as much against itself | recomputed: 2,386 against 2,438 moved | TRUE |
| 158 | planning/active/findings.md:78 | every observation placed differently, in both, is a tie | `compare.txt`, `compare_rerun.txt`: `other` and `input` are 0; `placed_differently.csv` classes | TRUE |
| 159 | planning/active/findings.md:78 | one nearest segment per blue line, no order among equals; the one kept decides `waterbody_key` | `process.sql` 157-184 | TRUE |
| 160 | planning/active/findings.md:78 | losing its lake's line, an observation can match one up to 1,479 m farther | the 1,479 m rows are the other way about: see the finding | **FALSE** |
| 161 | planning/active/findings.md:79 | the final insert calls `FWA_LocateAlong()` in its SELECT list, so no row where it finds nothing | `process.sql:539` | TRUE |
| 162 | planning/active/findings.md:79 | 375,965 matches in both runs | sum of the per-type insert counts in both logs | TRUE |
| 163 | planning/active/findings.md:79 | 359500676 at 900: two segments, the upper starting 8.5e-6 m above, and nothing found | queried on the scratch build: 0 rows, starts 900.0000085 | TRUE |
| 164 | planning/active/findings.md:79 | not the head case, and the rework has the same comparison | the stream goes on to 941 m; the rework still rounds to 4 decimals | TRUE |
| 165 | planning/active/findings.md:80 | filed as NewGraphEnvironment/bcfishobs#3 | issue read, open | TRUE |
| 166 | planning/active/progress.md:84 | nothing in the plan's files had moved on main | `git log e7efe4a..origin/main` on them: only a later conventions sync | TRUE |
| 167 | planning/active/progress.md:84 | "Members FREE" | output of a tool run, not kept | CANNOT CHECK |
| 168 | planning/active/progress.md:85 | what `load.sh` gained; three inputs checked before `process.sql`, `observations` after | `load.sh` 248-253 | TRUE |
| 169 | planning/active/progress.md:86 | smoke test 56 s, stopped on 0 observations; three refusals behave | `smoke.log`; `first_instance.tsv` 5-12 | TRUE |
| 170 | planning/active/progress.md:90 | full load 3 h 15 min, exit 0, 375,959; again 14 min, 375,963 | stamps, `.done` files, logs | TRUE |
| 171 | planning/active/progress.md:91 | every difference a tie; one container id and start time throughout | `compare*.txt`; `first_instance.tsv` has one distinct value in 36 rows | TRUE |
| 172 | planning/active/progress.md:95 | two keys, the helper, the trial test; 965 shared, none differ on live | source; recounted from the saved shards | TRUE |
| 173 | planning/active/progress.md:92,96 | the commits named | all four exist on the branch and carry that work | TRUE |
| 174 | planning/active/progress.md:99 | eight gate states as planned | as `gate_states.txt` 7-24, against task_plan.md's Phase 4 list | TRUE |
| 175 | planning/active/progress.md:99 | the live functions are unchanged after the trials | as `gate_states.txt:26` | CANNOT CHECK |
| 176 | planning/active/progress.md:100 | one shared test differs on scratch; 0 failed or errored anywhere | recounted from the saved shards | TRUE |
| 177 | planning/active/progress.md:104 | three findings; claims narrowed and the key kept, as #336's option 1 pins one position; the other source still raises on the newgraph build | `review-round3.md`; #336's body; `git diff e70ab314..HEAD`; run on the scratch build | TRUE |
| 178 | planning/active/progress.md:104 | the rework ends it at the four positions tried | as `second_source.txt` 5-8 | CANNOT CHECK |
| 179 | planning/active/progress.md:105 | a recorded remedy had not been run, and now has | `after_drops.log` | TRUE |
| 180 | docker/load.sh:25-34 | guard: argument check | at most one argument, two known, all else rc 2; saved runs | TRUE |
| 181 | docker/load.sh:200-203 | guard: HAS_SOURCE | sound: tests the name; a table of the wrong shape fails loudly in v0.2.0's view or the append | TRUE |
| 182 | docker/load.sh:209-212 | guard: HAS_SCHEMA | sound for v0.3.2; see the token table | TRUE |
| 183 | docker/load.sh:213-215 | guard: HAS_PART | sound: any leftover that would make the schema files collide sets it | TRUE |
| 184 | docker/load.sh:182-190 | guard: `require_rows` | sound for what its comment says; a short load passes and no text claims otherwise | TRUE |
| 185 | tests/testthat/helper-db.R:84-88 | guard: head key | true on the rework's source, false on both databases' | TRUE |
| 186 | tests/testthat/helper-db.R:99-105 | guard: watershed key | sound for the route it names; see the token table | TRUE |
| 187 | tests/testthat/test-frs_migration_trial.R:300-301 | guard: skip when both keys hold | sound for the two fixes; see the token table | TRUE |
| 188 | data-raw/logs/bcfishobs_load_334/instance.sh:29-36 | guard: config check | compares project, container, port, data directory and image, and refuses on any difference | TRUE |
| 189 | data-raw/logs/bcfishobs_load_334/instance.sh:38-46 | guard: first-instance check | fails on any second value in the file; `docker inspect` failing stops the script under `set -e` | TRUE |
| 190 | data-raw/logs/bcfishobs_load_334/run.sh:28-31 | guard: empty data directory | sound, and stricter than its name: any existing path stops the run | TRUE |

**Total: 190 rows.** 172 TRUE, 5 FALSE, 13 CANNOT CHECK.

CANNOT CHECK rows need the live tables' contents, a migration trial (DDL), a container run, or an output nobody kept. Nothing found contradicts any of them.

## Code changed since round 3

`git diff e70ab314..HEAD`: the watershed key, its skip message and the red-side test are unchanged in behaviour, and only their wording moved. `second_source.R` probes each state inside a transaction and a savepoint, and the rework is applied through `frs_migration_trial()` in a `local()` frame, so it is rolled back. `docker/` did not change after the run in `after_drops.log`. No defect found.

## Findings

No finding is a fault in what the loader, the keys or the tests do. All five are sentences.

- **[severity: fragile]** data-raw/logs/bcfishobs_load_334/compare.R:8-9 — The comment says most of the live observations' keys are not in the live source table. `compare.txt:7`, which this script printed, has 299,498 of 375,962 in it: 79.7% are, 20.3% are not. That the two are different editions stands. The reason the comment gives for describing one-sided keys by their own source also stands.
  - **Rule:** code-check.md "One fact derived twice"
- **[severity: fragile]** planning/active/findings.md:78 — "a lake or wetland observation can lose its lake's line and match one farther off, up to 1,479 m farther". The 1,479 m rows run the other way. In `placed_differently.csv`, keys `620d4d7acd` and `fb0cc084a6` match their lake's line at 1,499 m on live (type D). Without it, on the scratch build, they match the closest line of all, at 20 m (type E). A match of type E is the nearest line, so an observation that loses its lake's line altogether never moves farther: every D to E row in that file is nearer or level (0 to -1,479 m). It moves farther only where it falls to another line of the same lake, at most 1,369 m against live and 1,323 m between the two runs. 1,479 m is the largest change in distance either way, which is what `compare.txt:36` says.
  - **Rule:** code-check.md "A proxy is not the property"
- **[severity: fragile]** docker/load.sh:207-208 — "With only some of its relations there, a run stopped partway or something was dropped by hand." There is a third route to that state: a schema finished by a bcfishobs older than v0.3.2 has every relation of its version, lacks `uq_species_code` (and, before v0.3.0, `observations`), and is refused here too. The message at line 221 names that cause; the comment above it does not. Nobody dropped or stopped anything in that case. An earlier round changed `HAS_SCHEMA`, `HAS_PART` and the message here.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies" ; code-check.md "Documentation Staleness"
- **[severity: fragile]** docker/README.md:140 — "The stage ends by printing the four row counts, and exits non-zero if any is 0." Only the count of `bcfishobs.observations` comes at the end. The three input counts are printed before `process.sql`, the long step (`load.sh` 248-250 against 253; `full.log` 8175-8177 against 8211), and an empty input stops the stage there, before `observations` is touched. A reader who looks at the end of the log for four counts finds one. The non-zero exit is right. An earlier round changed other sentences of this paragraph.
  - **Rule:** code-check.md "Documentation Staleness"
- **[severity: fragile]** tests/testthat/helper-db.R:81-82 — "Its first version could not, because it compared the rounded upstream measure with `>`." In fwapg's history the function compares the measures unrounded from its first commits (ceb59ac, 2020-09) until f28ec82 (2022-04) added the rounding. The rounded comparison is the one before the rework, which is what `test-frs_fwapg_gate.R` and `research/fwa_point_snap.md` call it. The key is not affected: the unrounded versions lived in the `postgisftw` schema, and the key reads `whse_basemapping`, where the function arrived (ea23af2, 2023-03) already rounded.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

## Also checked, nothing found

- Private text in the diff's added lines: home-directory paths, host names, network and tailnet addresses, access keys, tokens. None found. The only passwords are the local container's published default, and paths under `/home/` are the container's own mounts. The three `_disk.tsv` files hold free-disk readings, the kind `data-raw/logs/docker_rebuild_324/disk.tsv` already holds on `main`.
- One run in `first_instance.tsv` (lines 29-30, rc=137) is in no record. No claim is wrong because of it.
- No command was refused.
