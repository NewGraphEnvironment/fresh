## Checklist read

- code-check-infra.md: in full.
- code-check-python.md: in full.
- code-check-r.md: read "`R CMD build` ships every top-level directory not in `.Rbuildignore`"; the other headings not read.
- code-check-shell.md: none of its headings read (the diff adds no shell of its own; the Resume block is out of scope).
- code-check-spatial.md: none of its headings read (no spatial code or QGIS project file in the diff).
- code-check.md: the prose of every H3 under "Mechanisms"; "Documentation Staleness", "An assertion that matches an interpolated value cannot see the claim around it", "Secrets in Committed Files", "Credentials"; the other headings outside "Mechanisms" not read.

index, diff and changed files read from file

## Mechanism

Each sentence was written, or fixed, from what its writer had in front of them (their machine, their default instance, their session with the package attached, their recollection of a release note), not re-derived from what the sentence is about: a reader's clean session, another instance, the cited source. That gives round 1, round 2 (the port the writer's database sat on, and a version range from memory) and the findings below (one is a result described from a session with the package already attached).

## Findings

- **[severity: security]** planning/active/task_plan.md:16 — private text: local machine state.
  - **Rule:** code-check.md "Written data outlives the fix"

- **[severity: fragile]** planning/active/task_plan.md:22 — false. The ticked box says the block as it stood stops with `unused argument (falls = "working.falls")`. The block had no `library(fresh)`, so in a clean session it stops with `could not find function "frs_habitat"`. Reproduced both ways against the branch's code. progress.md:100 and the bullet at task_plan.md:12 say the same as the measurement.
  - **Rule:** none

## Enumeration

Set: every sentence or claim the diff wrote or changed in docker/README.md and the planning files (the Resume block and review-round*.md skipped), then the other copies in the repository. Quoted issue text counts, since the diff writes it. Unticked checkboxes and section headings that claim nothing are not counted. Verdicts are true, false, or n/c (not checkable, with why).

"base" is faadc6e0. "src" is fwapg `db/schema.sql`, `db/migrate.sh`, `db/migrations`, `load.sh` and `load/` at `upstream/main` and `origin/newgraph`, docker/load.sh, and bcfishobs `db/` at `upstream/main`.

### docker/README.md

| id | sentence | verdict | measured against |
|---|---|---|---|
| D1 | schema list should include the seven, and `bcfishobs`, `whse_fish` once observations are loaded | true | `CREATE SCHEMA` in src |
| D2 | `working` is made after the data load, so a list without it means the load did not finish | true | order in docker/load.sh; `set -e` there and in both fwapg `load.sh` |
| D3 | spatial tables appear: `fwa_*` layers; observations and source; `working.streams_adms` | true, not exhaustive | geometry columns in schema.sql, bcfishobs DDL, local database read. Empty spatial tables (`hydrosheds`, `usgs`, the three bcfishobs event relations) also appear |
| D4 | port line comment, "or the FRESH_DB_PORT you started it with" (earlier-round change) | true | docker-compose.yml `ports:` |
| D5 | "Run the habitat pipeline on one watershed group" | true | `match.call()` on the parsed call |
| D6 | "The falls the loader put in working.falls block access" | true | label `blocked` is the `label_block` default; none of the 7 ADMS falls is within 100 m of a segment end |
| D7 | the call names no output table, so results stay in `working`: `streams_adms` with geometry, `streams_adms_habitat` one row per segment and species | true | R/frs_habitat.R job body and cleanup |
| D8 | a second run for the same group replaces them | true | `DROP TABLE` of the streams table; delete and insert in one transaction in classify |

The code lines of the block match the function's formals and parse to the same calls as at 0993de05. Not run here (it writes).

### planning/active/findings.md

| id | sentence | verdict | measured against |
|---|---|---|---|
| F1 | title | true | issue 415 |
| F2 | "Connect from R" ends with the `falls =` call | true | base README |
| F3 | no `falls` argument, so the call stops with unused argument | true | formals; reproduced with the package attached |
| F4 | `break_sources` replaced it (#70) | true | NEWS.md |
| F5 | what to change, and run it before committing | n/c | instruction |
| F6 | load.sh's closing message prints a connect example | true | docker/load.sh |
| F7 | found while working on #412 | n/c | session history |
| F8 | move 20, batch 26 is the plan's source | true | backlog.md |
| F9 | the file lists schemas a loaded database should show | true | base README |
| F10 | `bcfishpass_ref`, `cabd`, `fresh` created by nothing the loader runs | true | src |
| F11 | name only schemas the sources create | n/c | instruction |
| F12 | closing message has no `frs_habitat()` call, needs no change | true | docker/load.sh |
| F13 | `bcfishobs`, `whse_fish` only once observations are loaded | true | docker/load.sh stage 4, bcfishobs DDL |
| F14 | run the example in a scratch schema | n/c | instruction |
| F15 | a run in `working` replaces `streams_adms`; a database can lack `working.falls` | true | code; local database read |
| F16 | `frs_habitat()` has `break_sources`, no `falls` | true | formals |
| F17 | the only `falls =` call on it is the README's | true | parse of 38 calls in tracked code at base; 4 unparsable blocks name it, none passes `falls` |
| F18 | with `to_streams = NULL` the streams table is kept | true | R/frs_habitat.R |
| F19 | habitat table is `<streams>_habitat` | true | same |
| F20 | `label` in WSG mode is the lower-case group | true | same |
| F21 | working schema from the option, via `.frs_working()`, carried in the spec | true | same, R/utils.R |
| F22 | the six schemas of upstream `db/schema.sql` | true | `git grep` |
| F23 | `newgraph` adds `pcic` | true | `git grep` |
| F24 | no migration creates a schema | true | `db/migrations` at both refs |
| F25 | who creates `working`, `whse_fish`, `bcfishobs` | true | src |
| F26 | local database has no `working.falls` | true | `to_regclass`, read only |
| F27 | bundled CSVs load when `params = NULL` | true | R/frs_habitat.R |
| F28 | 7 ADMS falls, all `barrier_ind` true | true | inst/extdata/falls.csv |
| F29 | `BT` 25 %, `CH`, `CO`, `SK` 15 % | true | parameters_fresh.csv |

### planning/active/progress.md

| id | sentence | verdict | measured against |
|---|---|---|---|
| P1 | explored, drafted, parked for the gate | n/c | session history |
| P2 | branch created off origin/main | true | merge-base |
| P3 | baseline scaffolded with drafted phases | true | fdb2982b |
| P4 | built by the plan session, PLAN-GATE pass line | n/c | who ran it; the sha matches the merge-base |
| P5 | run on local database, scratch library, scratch schema | n/c | past run; DESCRIPTION does say 0.67.0 |
| P6 | old block: could not find function; with `library` unused argument | true | reproduced |
| P7 | new block counts | n/c | needs a write; 47,029 x 5 = 235,145 and ADMS has 5 modelled species |
| P8 | second run same counts, no duplicates | n/c | needs a write |
| P9 | `BT` above each fall not accessible, below accessible | n/c | needs a write; premise checked (V9) |
| P10 | without the label all four accessible | n/c | needs a write |
| P11 | left `streams_adms` and `_habitat` | true | cleanup drops the breaks and barrier tables |
| P12 | scratch schema dropped, `working` empty before and after | n/c | past state; `working` is empty now |
| P13 | how the set difference was taken | true | reproduced |
| P14 | old README: three names created by no source | true | base README against src |
| P15 | new README: none, nine names | true | current README against src |
| P16 | `pcic` is the fork's alone, so not listed | true | src |
| P17 | upstream bcfishobs creates `bcfishobs` as the fork does | true | both `db/v0.2.0.sql` |
| P18 | each table the QGIS paragraph names from a loader stage has geometry | true | the `fwa_*` layers and the two named tables; the glob also matches non-spatial lookups, which are not layers |
| P19 | no other statement names a removed schema or argument | true | read of docker/README.md |
| P20 | the block did not change after Phase 1's run | true | as of that entry; P21 records the later change |
| P21 | round 2 added a comment on the port line | true | ee4d7b5b |
| P22 | parsed, the same calls as ran | true | `identical()` of the parsed block at 0993de05 and HEAD |

### planning/active/task_plan.md

| id | sentence | verdict | measured against |
|---|---|---|---|
| T1 | title | true | issue |
| T2 | README ends with the `falls =` call | true | base (task statement) |
| T3 | no `falls` argument; `break_sources` replaced it | true | formals, NEWS |
| T4 | three listed schemas are created by nothing | true | src |
| T5 | move 20, batch 26 | true | backlog.md |
| T6 | one-issue move | true | backlog.md |
| T7 | one file changes | true | diff stat outside planning/ |
| T8 | no plan gate in this pane; decided while drafting | n/c | session history |
| T9 | falls passed as a break source | true | README |
| T10 | no `where`: every bundled fall is a barrier | true | 3,294 of 3,294 |
| T11 | gains `library()` and `dbDisconnect()` | true | README |
| T12 | without `library` a pasted block stops at `frs_habitat()` | true | reproduced |
| T13 | README says where results land and that a rerun replaces | true | README |
| T14 | schema lists name only what sources create | true | src |
| T15 | only schemas both fwapg repositories create | true | src |
| T16 | observation schemas marked as conditional | true | README |
| T17 | load.sh unchanged, for the stated reason | true | diff, load.sh |
| T18 | check run installs into a scratch library, no other written (earlier-round change) | n/c | past run |
| T19 | scratch library removed | n/c | past run |
| T20 | `working.crossings` loaded, not mentioned, left out | true | load.sh, README |
| T21 | PR body names it | n/c | no PR yet |
| T22 | NEWS and version left to merge | true | diff |
| T23 | PR body says `Bump: patch` | n/c | no PR yet |
| T24 | old block stops with unused argument | **false** | finding 2 |
| T25 | block rewritten, results sentence added | true | diff |
| T26 | scratch schema setup | n/c | past run |
| T27 | ran the extracted block | n/c | past run |
| T28 | one substitution, matched once | n/c | past run |
| T29 | asserted the returned value | n/c | past run |
| T30 | second run | n/c | past run |
| T31 | falls block `BT` | n/c | past run; premise checked |
| T32 | positive control without label | n/c | past run |
| T33 | tables left are named in the README | true | cleanup code, README |
| T34 | scratch dropped, `working` as before | n/c | past run |
| T35 | "Restart after stop" rewritten as described | true | README |
| T36 | says `working` follows the load | true | README |
| T37 | QGIS shows spatial tables, so a different list | true | QGIS default |
| T38 | QGIS list names those tables, no `bcfishpass_ref` | true | README |
| T39 | set difference empty now, three names before | true | reproduced |
| T40 | sources and where the output went | true | progress.md |
| T41 | README re-read | true | agrees with P19 |
| T42 | rerun if the block changed | true | only a comment changed; same calls |
| T43 | run on a database built by an older loader, names checked from source | n/c | the build's loader cannot be read from here |
| T44 | `working.crossings` left as is | true | README |
| T45 | no `docker compose` command run | n/c | past session |
| T46 | tests not rerun: `docker/` is in `.Rbuildignore`, no test reads the README | true | .Rbuildignore, grep of tests/ |
| T47 | proof is the run of the committed block and the source read | true | same calls (P22) |

### planning/active/review-plan.md

| id | sentence | verdict | measured against |
|---|---|---|---|
| V1 | blockers raised 0 | n/c | the reviewer's own count |
| V2 | owner forks 0 | n/c | same |
| V3 | read-only review against issue, batch, code | n/c | session history |
| V4 | it ran neither command | n/c | session history |
| V5 | `blocked` matches the default | true | formals |
| V6 | a source with no label never blocks | true | `NULL::text` label; `is.na` returns FALSE in the access filter |
| V7 | no `where`; scratch option reaches every table | true | falls.csv; `.frs_working()` |
| V8 | rerun replaces, habitat in one transaction | true | R/frs_habitat_classify.R |
| V9 | both named falls: no vertex at 25 % or more below | true | read-only 100 m gradient query on their blue lines (max 0.236, 0.164) |
| V10 | not so for `CH`, `CO`, `SK` | true | both exceed 0.15 |
| V11 | QGIS shows tables, by default spatial | true | QGIS default |
| V12 | empty `hydrosheds`/`usgs` tables; no spatial table in `postgisftw`/`psf`; `working.falls` has none | true | database read; loader DDL |
| V13 | the one spatial table in `fwapg` is named in no `db/` or load script | true | database read, `git grep` |
| V14 | folded into Phase 2 | true | task_plan.md |
| V15 | schemas exist before data | true | schema.sql order |
| V16 | `working` made in stage 3 | true | load.sh |
| V17 | README says so | true | README |
| V18 | README does not mention `working.crossings` | true | README |
| V19 | declined as an omission outside the issue | n/c | judgement |
| V20 | PR body names it | n/c | no PR yet |
| V21 | value is invisible; assert on it | true | `invisible(results)` |
| V22 | falls check given a query and control | true | task_plan.md |
| V23 | set difference shown to report three names | true | reproduced |
| V24 | ordering folded | true | task_plan.md |
| V25 | scratch library tests `library(fresh)`, writes no other (earlier-round change) | n/c | past run |
| V26 | database older than the loader; PR says so | n/c | no PR yet |
| V27 | files the plan names | true | the seven the park's resume diff lists, all exist |

### Other copies in the repository

| id | copy | verdict | measured against |
|---|---|---|---|
| C1 | load.sh header: stages 1-3 need an empty database | true | schema.sql |
| C2 | load.sh closing connect example with the port comment | true | compose ports |
| C3 | docker-compose.yml header connect example, port 5432 | true | the default; connects only |
| C4 | docker-compose.yml usage lines | true | load.sh arguments |
| C5 | docker/README "What's loaded": schemas, 3,294 falls to `working.falls` | true | load.sh, falls.csv |
| C6 | root README Docker quick start | true | compose file |
| C7 | root README falls break source, label `blocked` | true | matches the new block |
| B1 | backlog batch 26 carried by move 20 | true | backlog.md |
| B2 | the call stops with unused argument | true | reproduced with the package attached |
| B3 | `break_sources` replaced it | true | NEWS |
| B4 | the fix is the issue's | true | issue |
| B5 | label makes a fall block; no `where` | true | as V6, T10 |
| B6 | results in the two `working` tables, README says so | true | README |
| B7 | `fresh.*` targets need the schema, which the loader does not make | true | src; no `CREATE SCHEMA` in R/ |
| B8 | three listed names created by nothing, QGIS repeats one | true | base README against src |
| B9 | schemas at `newgraph`, plus the two with observations | true | src |
| B10 | README names only shared schemas, marks the two | true | README |
| B11 | closing message needs no change | true | load.sh |
| B12 | run before commit on a local database | n/c | past run |
| B13 | a run in `working` would replace; scratch schema used | true | code |
| B14 | run differs from README only in schema | n/c | past run |
| B15 | NEWS left to the merge | true | diff |
| B16 | done-when: only two ADMS falls lack 25 % below; all 7 have 15 % | true | same query (other five 0.31 to 0.72) |
| B17 | header line: example "run as written ... stops on its `falls` argument" | n/c | what that session had attached; a clean session stops earlier (finding 2) |
| B18 | order table: one file, two statements a reader follows that fail | true | base README |

## Totals

Set: 8 (README) + 29 (findings) + 22 (progress) + 47 (task_plan) + 27 (review-plan) + 25 (copies) = 158. True 119, false 1, n/c 38. No member left unchecked.

Outside this diff, seen while reading copies and not counted: the root README's example and the `frs_habitat()` roxygen examples write to `fresh.*`, a schema a loader-built database does not have (backlog.md batch 26 already says so). Not run.

Private text in the diff at HEAD: searched for home paths, host names and private repository names; none found.
