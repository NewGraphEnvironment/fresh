## Checklist read

- `code-check-infra.md`: in full
- `code-check.md`: the prose of all 14 headings under `## Mechanisms` (table rows skipped), "Test the cold/create path of idempotent code, not just the warm no-op", "A preview flag is only safe if it previews", "Documentation Staleness", "An assertion that matches an interpolated value cannot see the claim around it"; 21 headings not read
- `code-check-r.md`: "A `data-raw/` script must load the source tree, not the installed package", "Regenerated binaries churn git even when nothing changed", "Tests that silently do not run", "Under `R CMD check`, tests run from a temp dir against the INSTALLED package", "`sort()` and `order()` collate by `LC_COLLATE`, so a canonical form is locale-dependent", "Postgres row order is never fixed unless the query fixes it, so a pick, a float sum and a presence check can each depend on it", "A `function(...)` mock hides arguments the real callee no longer accepts"; 131 headings not read
- `code-check-shell.md`: "Paths", "A verification command can be shadowed by a shell function or alias", "A failed `cd` lets every later command run in the directory you were already in"; 74 headings not read
- `code-check-spatial.md`: "Canonicalize geometry before hashing it — ring order and orientation are not fixed by topology", "An ogr2ogr load's column order depends on whether it was the database's first"; 101 headings not read

index, diff and changed files read from file

## Findings

All three are lines this branch did not write (each dates from the first docker commit). They are here because Set A asked for every such line in the tree. No sentence the branch added or changed is wrong.

- **[severity: fragile]** docker/README.md:78 — "Directory layout" gives `FWAPG_DIR=/path/to/fwapg docker compose run --rm loader` with no word on a second checkout and no pointer to the section that has it.
  - Why a reader gets there: a second checkout is the case where the clones are not beside it, and this section is where the README says what to do about that.
  - Effect: `run` brings the database up to the second checkout's settings first, so it replaces the first checkout's container with one on an empty directory, then loads into that for hours. The first data directory is not touched.
  - Evidence, nothing started: `docker compose config --hash db` differs between this checkout and the first one even with the same image named, because the data directory's absolute path is part of the service. The project and container name are the same. The recreate itself was not run; round 3 read it in Compose's source.
  - Round 4's table called this line covered, because "A second checkout" names the command. That section is further down the file and this one does not point to it, so by this round's test it is not covered.
  - Smallest fix: the pointer the other sections carry.
  - **Rule:** code-check.md "A fix lands in one of two callers that share a harness"

- **[severity: fragile]** docker/load.sh:266-269 — the loader ends by printing "Connect from R" with `port = 5432`, whichever instance it loaded. After loading a second instance, which "A second checkout" now sends readers to build, that snippet connects to the first database.
  - Effect: the reader works on the wrong database, with the same name and password, and nothing says so. `frs_habitat()` writes tables there.
  - Evidence: with the exports of "A second instance", `docker compose config` publishes the database on 5433, and nothing in the loader's environment carries that port. The printed line is a literal.
  - README.md's own connection sections are covered by the sentence that every other section assumes a shell without the exports. The script's output has no such sentence.
  - Smallest fix: print the port as "5432, or your `FRESH_DB_PORT`".
  - **Rule:** code-check.md "A fix lands in one of two callers that share a harness"

- **[severity: fragile]** docker/docker-compose.yml:10 — the header says `docker compose down -v` is "stop + delete data". With this file it deletes no data, from any checkout.
  - Evidence: `docker compose config` shows one data mount, a bind of `./postgres-data`, and no named volume. `docker compose down --help` says `-v` removes named volumes declared in the file and anonymous volumes. The README's own block pairs it with `rm -rf postgres-data`, which is what deletes the data.
  - Effect: someone resetting the database starts again on the old one. The loader then stops, because stages 1-3 need an empty database.
  - Smallest fix: "stop; the data stays in postgres-data/ until you delete it", or add the `rm -rf`.
  - **Rule:** code-check.md "Documentation Staleness"

## Set A (193)

How it was taken: `git grep` over the tree for docker, compose, loader, container, the data directory, the `FRESH_DB_*` and `FRESH_PG*` names, the ports, `rm -rf` and `pg_isready`, outside the four exclusions and the bundled data, gave 338 lines. Each was read and 193 kept: a docker command, a removal of a data directory, a setting that decides which database a command reaches, or a statement of which one it is. The 145 left out are other uses of the words ("composes with", the rules loader), benchmark logs, image names, build steps, and connection arguments in tests that open nothing.

"First" is the checkout that started the running database.

| Lines | From a second checkout | Said there, or where it points? | Verdict |
|---|---|---|---|
| docker/README.md 11-29, Quick start (9) | `up` and `run` replace the first's container; an empty database answers | yes, line 13 (rounds 3 and 4) | covered |
| docker/README.md 33-46, Restart (7) | `up` replaces it; `docker exec fresh-db` reaches whichever container has the name | yes, line 33 | covered |
| docker/README.md 56, 86, QGIS and R (2) | reaches whatever answers on 5432 | nothing needed; line 129 limits it to a shell without the exports | true |
| docker/README.md 78, Directory layout (1) | as Quick start | no | **WRONG**, first finding |
| docker/README.md 96, Ports (1) | the same | nothing needed | true |
| docker/README.md 100-114, A second checkout (7) | each statement holds, see Set B | is the section | true |
| docker/README.md 118-137, A second instance (12) | with every export set: own project, container, port and directory. `rm -rf postgres-data-2` is relative to that checkout | names are examples, line 112 (round 4) | covered |
| docker/README.md 143, Image (1) | no `docker/.env` there, so the default image | yes, line 102 | covered |
| docker/README.md 152, 160, What's loaded (2) | `--bcfishobs-only` reaches the replaced, empty database | yes, line 160 (rounds 3 and 4) | covered |
| docker/README.md 164-174, Managing data (6) | `down` removes the first's container; `rm -rf postgres-data` removes only its own directory | yes, line 164 | covered |
| docker/README.md 175, `build loader` (1) | rebuilds the one image, `docker-loader`, that both checkouts use | not said; touches no database or data | true |
| docker/README.md 3, 188 (2) | intro, and a connection to another database | nothing needed | true |
| docker/docker-compose.yml 4-9, 13 (7) | as Quick start and `down` | yes, lines 12-15 | covered |
| docker/docker-compose.yml 10 (1) | removes the first's container; deletes no data anywhere | no | **WRONG**, third finding |
| docker/docker-compose.yml 19 (1) | whatever answers on 5432 | nothing needed | true |
| docker/docker-compose.yml 23-27 (5) | a separate database, by the same example names | points to the README section | covered |
| docker/docker-compose.yml 37-41 (4) | `.env` and override apply only where they exist | README line 102 | covered |
| docker/docker-compose.yml 46, 47, 68, 70, 76, 89, 97, 100 (8) | the defaults the rows above rest on | checked in `docker compose config` | true |
| docker/load.sh 2-23, 31, 32 (10) | as Quick start | yes, line 9 (round 4) | covered |
| docker/load.sh 49, 70, 224 (3) | messages of a run already under way; they name no other database | nothing needed | true |
| docker/load.sh 268 (1) | right for the first instance, wrong for any other | no | **WRONG**, second finding |
| docker/tuning.md 3, 33, 38 (3) | about settings and the override file | nothing needed | true |
| docker/tuning.md 71 (1) | `exec` finds the container by project, so it reads the running, first database; changes nothing | nothing needed | true |
| docker/tuning.md 76-83 (4) | `down` then `up`: replaced, empty | yes, line 76 (round 4) | covered |
| README.md 30, 31, 34, 44 (4) | as Quick start; 44 is whatever answers on 5432 | yes, line 34 (round 4) | covered |
| CLAUDE.md 118-270 (11) | "the `docker/` container" on 5432 is the first's | nothing needed: connections, not Compose | true |
| CLAUDE.md 445, NEWS.md 5 (2) | see Set B | | true |
| data-raw/docker_image_probe.sh (16) | the source container is an argument and is only read; its own containers have unique names and no port | nothing needed | true |
| Other data-raw scripts, 12 files (40) | default to 5432, or say what a `docker/` database holds | nothing needed | true |
| R/frs_db_conn.R and its help page (6); scripts/habitat, 2 files (3); tests, 3 files (12) | connections, whatever answers on 5432 | nothing needed | true |

Counts: 3 wrong, the rest true or covered.

## Set B (78)

How it was taken: a script split every added line outside `planning/` into sentences or code statements and numbered them in diff order. Copies elsewhere follow the table.

| # | Where | Claim | Verdict | How checked |
|---|---|---|---|---|
| 1 | CLAUDE.md:445 | a `docker/` database never holds the road, service road and railway layers | true | `docker/load.sh` loads none; all three absent from the local one |
| 2 | CLAUDE.md:445 | observations are there with `--bcfishobs` | true | stage 4; 375,962 rows |
| 3 | CLAUDE.md:445 | each is read from the second database when the first lacks it | true | `layers_for()`, called once for each |
| 4, 5 | NEWS.md | heading; both arguments refused | true | call made: "give threshold or classes, not both" |
| 6 | NEWS.md | help said `classes` won, the call used the threshold | true | help and code on `origin/main` |
| 7 | NEWS.md | refused before the table is dropped | true | code order; a call on a mock connection never reached SQL |
| 8 | NEWS.md | either alone unchanged | true | only the check was added |
| 9 | NEWS.md | the two examples and the vignette read the filled table | true | read; 375,962 rows |
| 10 | NEWS.md | the old view is not filled, so the examples found no fish | true | the view holds 0 rows |
| 11 | NEWS.md | 21 coho at 15 places, was 27 at 8 | true | both bundles counted |
| 12 | NEWS.md | nothing else on the map changes | true | every other bundle element is `identical()` |
| 13 | NEWS.md | the old view without `cols` returns all columns | true | the default is now `*` |
| 14 | NEWS.md | what the docker README says | true | README, "A second checkout" |
| 15-17 | R/frs_break.R:32 | class bounds; one pass; one or the other | true | code |
| 18 | R/frs_break.R:119 | the check | true | as 5 |
| 19 | R/frs_break.R:147 | `threshold` selects boolean detection; both refused | true | code |
| 20, 21 | R/frs_break.R:558, 564 | examples | true | the table has every column the statement and filters use |
| 22 | R/frs_feature_find.R:63 | `observation_key` is the id | true | unique over all rows |
| 23 | README.md:34 | read `docker/README.md` first where another checkout runs a database (round 4) | true | Set A |
| 24 | README.md:34 | connection variables | true | unchanged text |
| 25, 26 | data-raw script header | loader option; the fallback | true | as 2 and 3 |
| 27, 30 | data-raw script | the call | true | run on the local database: `identical()` to the bundled observations |
| 28, 29 | data-raw script:106 | code column names; key sorted first | true | table columns; `vignette_rows_sort()` |
| 31, 32 | docker/README.md:13 | empty there while a database runs; these commands replace its container (rounds 3, 4) | true | config: own directory, same project and name, different hash |
| 33, 34 | docker/README.md:33 | which instance; read the section first | true | config |
| 35 | docker/README.md:96, 100 | port; same project and container name | true | `docker compose config` in both checkouts |
| 36, 37 | docker/README.md:100 | `down`, `up` and `run` act on the first (round 3) | true | `docker compose ps` here lists the first's container; hashes differ. Replacement not run |
| 38 | docker/README.md:100 | first data untouched, an empty database answers (round 3) | true | separate bind paths |
| 39 | docker/README.md:102 | no `.env` or override there; default image | true | `git check-ignore`; config |
| 40 | docker/README.md:103, 104 | own directory; clones beside that checkout | true | config |
| 41-43 | docker/README.md:106-112 | which checkout; the label; set every export | true | the line run on the container; config with the exports |
| 44 | docker/README.md:112 | the project name alone leaves container name and port | true | config with only that set |
| 45 | docker/README.md:112 | names, port and directory are examples; `docker ps -a` lists containers (rounds 3, 4) | true | run: stopped containers are listed too |
| 46 | docker/README.md:112 | never share a data directory (round 4) | true | round 4's reading of PostgreSQL's lock; not tried |
| 47 | docker/README.md:114 | `config` prints these and starts nothing | true | run; no container changed |
| 48 | docker/README.md:160 | which database `--bcfishobs-only` reaches (rounds 3, 4) | true | config; Set A |
| 49-53 | docker/README.md:160 | reruns, ties, failure, row counts | true | unchanged text; `load.sh` and `research/bcfishobs_observations.md`; the move over a kilometre and the six were not re-measured |
| 54, 55 | docker/README.md:164 | `rm -rf` and `down` | true | Set A |
| 56, 57 | docker/docker-compose.yml:12 | run from the first checkout; why | true | as 36 |
| 58, 59 | docker/load.sh:9 | the same (round 4) | true | as 36 |
| 60-62 | docker/tuning.md:76 | settings; from another checkout, an empty database (round 4) | true | config |
| 63-68 | man/ | copies of 15-17 and 20-22 | true | same text as the roxygen |
| 69-71 | test-frs_break.R | the old behaviour; no drop; each alone builds its own statement | true | code; tests read, not run |
| 72-74 | tests | table names; preset has `species_code` and `geom` | true | the preset printed |
| 75 | vignette | the call shown | true | the script's call, as 27 |
| 76, 77 | vignette:111 | why columns are named | true | `falls.csv` header; `frs_network()` |
| 78 | vignette | a later edition adds, removes and moves observations | true | `research/bcfishobs_observations.md`; the two bundles differ so |

Copies elsewhere, 6 facts:

- Old view not filled: docker/README.md:156 and `research/bcfishobs_observations.md` agree. The design record keeps the old name on purpose.
- One argument or the other: every parsed `frs_break_find()` call in tracked `.R` files outside tests gives one. No other help text states the old rule.
- Preset: only the function and its test.
- Bundle counts: the vignette computes its own from the bundle.
- Same project and container name: docker/README.md, the compose header, `load.sh`, `tuning.md`, README.md, NEWS.md, all agreeing. The gap is README line 78, the first finding.
- Observations in a `docker/` database: CLAUDE.md:172, the script header and the README's stage table agree.

## Limits

No container was started, stopped or recreated. No test file, whole script or vignette was run. Database reads were a few counts and the script's one observation query. Added lines were searched for home paths, network addresses, tunnel ports, host names and credentials: none found.
