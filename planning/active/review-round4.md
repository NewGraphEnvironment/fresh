# Code check, round 4 — Backlog sweep (#338)

## Checklist read

- code-check-infra.md: in full (Cloud-Init, OpenTofu, DigitalOcean, Docker / Postgres, Tailscale and the S3 rules at its end; Docker / Postgres read closely, since batch 13 builds a second compose instance).
- code-check.md: the prose of all 14 H3s under `## Mechanisms` (table rows and evidence blocks skipped). No heading under "Rules that stand alone", Security or Spreadsheets and PDFs read in full (about 25 unread): none names a tool or shape this diff uses.
- code-check-r.md, code-check-shell.md, code-check-spatial.md: no heading read in full. The diff changes no R, shell or spatial code; every heading in each was left unread.

How checked, all against fresh `origin/main` 70ac0230 (extracted with `git archive` into the scratchpad) and link `origin/main` 3a0eadca:
- Every gate option of batches 10-14, in `planning/backlog.md` and in the live bodies of #354-#358, traced to the files it would edit and to every link call that reaches those files.
- Every rules YAML link ships (`inst/extdata/parameters_habitat_rules.yaml` and the four `configs/*/rules.yaml`) and fresh's bundled copy parsed: in each, SK and KO (only SK in `configs/bcfishpass`) carry two spawn rules with `requires_connected`, all with one target and one distance (`rearing`, 3000). link's `lnk_rules_build()` stamps one `spawn_rc` and `spawn_cdm` per species onto every spawn rule it builds (`add_rc()`, lines 336-341 and 434-441).
- `tests/testthat/helper-sql_baseline_323.R`'s recorded calls, link's tests that reach the connectivity step, `docker/README.md`'s "A second instance", `docker/docker-compose.yml`'s header, `research/fwapg_channel_width.md:48`, bcfishobs's upstream `process.sh` and `load_supporting_data.sh`, and link's use of the lut's Parquet copy (none).
- The `findings.md` umbrella drafts compared with the live bodies of #354-#358 (blank lines, title lines and fences aside): identical, all five. `backlog_moves.sh` `list`, `next` and `lanes` on the committed file: no `UNKNOWN`, six `CLASH` pairs, each with a `waits on`.

## Round 3's fixes

| round-3 finding | copies checked | verdict |
|---|---|---|
| 1, #352 "refuses a second" | batch 11, Order row 11, #355, task_plan.md:52, #352's Question | fixed in all five. "a second target or distance" holds for every rules file link ships and for every rule link builds. #352's "What was seen" still says one such rule per species (finding 5) |
| 2, #330's oracle | batch 11, #355, task_plan.md:51 | fixed there. Order row 11 still says "cover all four" (finding 1) |
| 3, task_plan's move-12 recipe | task_plan.md:18 and the move-12 Report entry | fixed |
| 4, a declined batch-14 option | batch 14, #358, Order row 14, task_plan | dropped everywhere. Order row 14 words a remaining option as decided (finding 3) |
| 5, `FRESH_DB_IMAGE` | batch 13, #357, task_plan.md:18 | fixed: all three point at the README section, and its export list (`COMPOSE_PROJECT_NAME`, `COMPOSE_FILE`, `FRESH_DB_IMAGE`, `FRESH_DB_CONTAINER`, `FRESH_DB_PORT`, `FRESH_DB_DATA`, `FWAPG_DIR`) is what "every variable that section exports" names. The reason given (a `docker/.env` pin outranked only by an export) matches the README and the compose header |
| 6, the research file | batch 14 Touches, #358 Touches | fixed; the reason given (the Bulkley count of segments with no lut input) is line 48's statement |

## Gate-option table

"On Touches" is checked against the batch's Touches line; the batch and its umbrella carry the same path set.

| batch | option | files it would edit | all on Touches? | could change link's outputs or stop a link run without the text saying so? | row |
|---|---|---|---|---|---|
| 10 | #328 workflow in this repo | new `.github/workflows/link-tests.yaml` | yes | no: CI only | pass |
| 10 | #328 workflow in the shared workflows repo | a caller `.github/workflows/link-tests.yaml` here; the rest in that repo (the text names it) | yes | no | pass |
| 10 | #329 contract test (the batch's base work) | new `tests/testthat/test-link_contract.R`; pins formals itself, so no `DESCRIPTION` entry for link | yes | no | pass |
| 10 | #329 export: filed as its own issue, or not | nothing in this move | n/a | no | pass |
| 11 | #352 one target per species, the loader refusing a second target or distance | `R/frs_params.R`, `tests/testthat/test-frs_params.R`, `NEWS.md`; docs where the contract is written (`man/frs_habitat_connect.Rd` is on the line; `man/frs_habitat.Rd`, where `frs_habitat()`'s roxygen documents `requires_connected`, is not) | partly (finding 4) | no: every rules file link ships and every rule link builds has one target and distance per species | pass on link; Touches see finding 4 |
| 11 | #352 a check per rule | `R/frs_habitat.R` (`frs_habitat_connect()`, `.frs_connected_waterbody()`), `tests/testthat/test-frs_habitat_connect.R`, `tests/testthat/test-frs_habitat.R`, `man/frs_habitat_connect.Rd`, `NEWS.md` | yes | yes: this is the waterbody arm SK and KO take through `.frs_run_connectivity()`, which link calls. The text says link's suite and the SQL baseline cover it, and neither reaches that arm | **fail** (finding 2) |
| 11 | #351 correct the two sentences | `R/frs_habitat_overlay.R:24`, `man/frs_habitat_overlay.Rd`, `NEWS.md` | yes | no | pass |
| 11 | #351 widen the test | `R/utils.R` (`.frs_truthy_sql()`, two callers: `R/frs_habitat_overlay.R:389` and `R/utils.R:1776`), `tests/testthat/fixtures/sql_baseline_323.rds` (re-frozen by running, not editing, `data-raw/sql_baseline_323.R`), `tests/testthat/test-frs_habitat_overlay.R`, `tests/testthat/test-frs_habitat_connect.R`, `NEWS.md` | yes | changes overlay rows link reads (`lnk_pipeline_classify()` calls `frs_habitat_overlay()`); the text says "changes which rows count" and names link's open range-mode work | pass |
| 11 | #330 read reservoirs | `R/frs_habitat.R:1232`, a new test in `tests/testthat/test-frs_habitat.R`, `CLAUDE.md:351`, `NEWS.md` | yes | no: link does not call `frs_habitat_species()` | pass |
| 11 | #330 say the wide path is frozen | `R/frs_habitat.R` roxygen, `man/frs_habitat_species.Rd`, `CLAUDE.md` | yes | no | pass |
| 11 | #349 `""` as missing at the two reads | `R/frs_habitat.R:1424`, `:1496`, `tests/testthat/test-frs_habitat_connect.R`, `NEWS.md` | yes | no: link passes its own `parameters_fresh`; a row that stops today would run, and no working run changes | pass |
| 11 | #349 `na.strings` at every read site in `R/`, examples included | `R/frs_habitat.R:309`, `R/frs_habitat_classify.R:197`; examples `R/frs_cluster.R:118`, `R/frs_habitat.R:835`, `:1160`, `:1343` (their four `.Rd` are on the line) and `R/frs_habitat.R:213`, which reads a user's `parameters_fresh`-shaped CSV and renders at `man/frs_habitat.Rd:284` | partly (finding 4) | no: link supplies `params_fresh` to both calls it makes, so fresh's own default read never runs for link | pass on link; Touches see finding 4 |
| 12 | #345 read fresh's persisted outputs | `vignettes/`, the four `data-raw/` scripts, the six `inst/extdata/` caches | yes | no: reads only | pass |
| 12 | #345 run fresh's classification with the bundled CSVs | same | yes | no | pass |
| 12 | #342 ship the sources | nothing | n/a | no | pass |
| 12 | #342 exclude them | `.Rbuildignore` | yes | no | pass |
| 12 | fixed work: #340, #346, #341, `frs_db_conn()`'s example | `data-raw/` headers, `vignettes/` (sources, `references.bib`), `R/frs_channel_width.R`, `man/frs_channel_width.Rd`, `R/frs_db_conn.R`, `man/frs_db_conn.Rd` | yes | no | pass |
| 13 | #336 key each gated test on its own behaviour | `tests/testthat/helper-db.R`, `test-frs_fwapg_gate.R`, `test-frs_migration_trial.R`, `CLAUDE.md`'s gate paragraph (`data-raw/point_snap_tie_sweep.R:138` uses the same name for its own branch, not a gate, and needs no change) | yes | no | pass |
| 13 | #336 point the trial example at the rework's branch | `CLAUDE.md:251` | yes | no | pass |
| 13 | #336 carry the rework onto the fwapg branch | the fwapg fork (named) | n/a | not by itself: link uses `FWA_LocateAlong` (`lnk_barriers_unify()`), so a database later migrated from that branch changes link's outputs. That migration is batch 14's "bring the database's fwapg functions current", which has its own before/after | pass |
| 13 | #334 call `process.sh` and stop it before it publishes | `docker/load.sh`, `docker/README.md`, new `data-raw/logs/bcfishobs_load_334/` (stage 4 copies the checkout to a temp dir, so the read-only mount takes no `duplicates.csv` write) | yes | no: a scratch instance under its own project | pass |
| 13 | #334 repeat its load steps | same | yes | no | pass |
| 14 | the machine change: window, stopping link runs | new `data-raw/fwapg_move_335.R`, new `data-raw/logs/fwapg_move_335/`, `research/fwapg_channel_width.md` | yes | stated: link runs stopped, before/after of link's outputs | pass |
| 14 | bring the database's fwapg functions current | none in this repo | n/a | yes, and #335 says so; #358 says "its own before/after". Order row 14 writes it as "also bring fwapg functions current", a step rather than a choice | **fail** in Order row 14 only (finding 3) |
| 14 | re-publish the lut's Parquet copy | none in this repo (a bucket) | n/a | no: link reads no copy of the lut | pass |

## Code-claim table

| # | claim (where) | verdict |
|---|---|---|
| 1 | link reaches four internals through `getFromNamespace()`, and its list names the same four (batch 10, #354) | holds: link `R/lnk_preflight_fresh.R:228-234`; call sites `R/lnk_config.R:410`, `R/lnk_discharge.R:412`, `R/lnk_persist_write.R:377`, `R/lnk_pipeline_connect.R:101` |
| 2 | `CLAUDE.md` already names #328 and #329 as the automation (batch 10, #354) | holds: `CLAUDE.md:28` |
| 3 | the first `requires_connected` spawn rule decides, and the waterbody arm ignores the target (batch 11) | holds: `R/frs_habitat.R:1450-1454` breaks at the first; `.frs_connected_waterbody()` (`:1489`) gets no target |
| 4 | SK and KO each carry two rules with the same target and distance in the bundled rules, which link also ships (batch 11, Order row 11, #355, task_plan.md:52, #352) | holds: bundled YAML lines 149-150, 155-156, 247-248, 253-254; link's copy and its `default`, `default_extrabreaks` and `default_rearbreaks` rules the same; `configs/bcfishpass` SK only |
| 5 | a blank `cluster_direction` reads as `""`; the fallbacks test `is.na()` (batch 11) | holds: `R/frs_habitat.R:1424`, `:1496`; `read.csv()` gives `""` for six species' direction |
| 6 | `frs_habitat_species()` reads lakes only (batch 11) | holds: `R/frs_habitat.R:1232` |
| 7 | the overlay docs and a NEWS bullet say whitespace insensitive; the test trims spaces only (batch 11) | holds: `R/frs_habitat_overlay.R:24`, `man/frs_habitat_overlay.Rd:99`, `NEWS.md:624`; `.frs_truthy_sql()` at `R/utils.R:1727` |
| 8 | #352, #349 and #351 reach code link calls (batch 11, #355) | holds: `.frs_run_connectivity()` calls `frs_habitat_connect()`'s logic; link calls `frs_habitat_overlay()` |
| 9 | one before/after of link's suite and #323's SQL baseline cover #352, #349 and #351 (batch 11, #355, task_plan.md:51) | **fails for #352** (finding 2); holds for #349 (the NA path is recorded) and #351 (`overlay_bridged` records the truthy SQL) |
| 10 | no test calls `frs_habitat_species()` today (batch 11, #355, task_plan) | holds: only `tests/testthat/helper-test_names.R:40`, a comment |
| 11 | one link before/after and the SQL baseline cover all four (Order row 11) | **fails** (finding 1) |
| 12 | `R/frs_cluster.R` and `R/frs_habitat.R` read the CSV in examples (#355) | holds; `R/frs_habitat.R:213` is a fifth example, reading a user's copy (finding 4) |
| 13 | the habitat vignette and its data script read the file for `access_gradient_max` alone (batch 11, #355) | holds: `vignettes/habitat-pipeline.Rmd:74-76,145`; `data-raw/vignette_habitat_pipeline.R:54-65,120` |
| 14 | reading reservoirs makes `CLAUDE.md`'s sentence on #330 false (batch 11, #355) | holds: `CLAUDE.md:351` |
| 15 | two vignettes read coho habitat, two read crossings or falls, and the habitat data script reads crossings, from `bcfishpass` (batch 12) | holds: both `.Rmd.orig`, `vignettes/habitat-pipeline.Rmd`, `data-raw/vignette_habitat_pipeline.R` |
| 16 | four scripts and three vignette files describe one connection; `frs_db_conn()`'s example passes the same port (batch 12, #356) | holds: the knitted `vignettes/subbasin-query.Rmd` carries it once; `R/frs_db_conn.R:89` passes a port |
| 17 | the vignette's lake-rearing sentence and the channel-width paragraph (batch 12) | holds: `vignettes/habitat-pipeline.Rmd:180`, `R/frs_channel_width.R:75-80` |
| 18 | `.Rbuildignore` does not exclude the `.Rmd.orig` sources (batch 12) | holds: only `^vignettes/figure$` |
| 19 | stage 4 runs `make all`, and bcfishobs has had no Makefile since October 2024 (batch 13) | holds: `docker/load.sh:150`; upstream `ba52e62`, 2024-10-17 |
| 20 | the gate keys both behaviours on one argument; the trial example names the migration carrying only the watershed fix (batch 13) | holds: `tests/testthat/helper-db.R:76`, `test-frs_fwapg_gate.R:135`, `test-frs_migration_trial.R:304`; `CLAUDE.md:251` |
| 21 | the second-instance recipe, and why it needs its own project and image (batch 13, #357, task_plan.md:18) | holds: `docker/README.md`, "A second instance"; `docker/docker-compose.yml:16-38` |
| 22 | the lut rebuild changes the research file's Bulkley count (batch 14, #358) | holds: `research/fwapg_channel_width.md:48` |
| 23 | 2,835 rows in 239 groups; only the lut uses a spatial predicate in fwapg's load (batch 14, #358) | the count is #304's own; the predicate claim is #304's and #335's own measurement, not re-measured here |
| 24 | link does not depend on the lut's Parquet copy (implicit in batch 14's gate) | holds: no reference to the lut or its bucket path in link |

## Findings

- **[severity: fragile]** planning/backlog.md:48 (`## Order` row 11, "why here": "one link before/after and #323's SQL baseline cover all four") — Round 3 fixed the #330 claim in batch 11, #355 and task_plan.md:51 ("no test calls `frs_habitat_species()` today, so its reservoirs option needs a new one"). This Order cell kept the old wording. It now contradicts the batch section beside it: no named oracle covers #330, and #352 has the gap in the next finding. The table is what `/backlog-sweep` and a reader scan first. Fix: say what the batch says, for example "link's suite and #323's SQL baseline cover #349 and #351; #330 and #352 need new tests".
  - **Rule:** code-check.md "A fix lands in one of two callers that share a harness"

- **[severity: fragile]** planning/backlog.md:139 ("#352, #349 and #351 ... so one before/after of link's suite and #323's committed SQL baseline cover them"), the same sentence in #355's "Why here", and task_plan.md:51 — Neither oracle reaches the code #352's per-rule option changes. In production the connected spawning check runs only for SK and KO: they are the only species with a `requires_connected` spawn rule in any rules file link ships. Both have a lake rearing rule, so they take the waterbody arm, `.frs_connected_waterbody()` (`R/frs_habitat.R:1489-1493`). `sql_baseline_323_record()` records CO, whose rear rules are streams only, so it takes the generic `frs_cluster()` arm. It also records BT, whose spawn rules carry no `requires_connected`, so the spawning check never runs for it. Neither emits the waterbody arm's SQL. link's suite reaches `lnk_pipeline_connect()` only through input validation and mocks that stop before fresh (`tests/testthat/test-lnk_pipeline_connect.R` at link `main`), and #328 says database tests skip in CI. So a per-rule rewrite, or passing the target into the waterbody arm, can change link's SK and KO spawning with every named check green. fresh's own `test-frs_habitat.R:427-620` pins the waterbody arm's SQL text, but not a before/after. Fix: say that #352's per-rule option, and any change to the waterbody arm, needs a before/after of SK and KO output, for example a baseline entry that records a species on the waterbody arm, or link outputs on a group with SK. Do not claim the existing oracles cover it.
  - **Rule:** code-check.md "A fixture that cannot reach the failure mode"

- **[severity: fragile]** planning/backlog.md:51 (`## Order` row 14, gate: "a change to the owner's machine; also bring fwapg functions current; re-publish the lut's Parquet copy") — Batch 14's section and #358 present bringing the functions current as a choice ("whether to ..., its own before/after"). This cell writes it as a step. That step changes link's outputs (#335: "That changes link's outputs too, so it is its own before/after"), and the cell does not say so. Same shape as round 3's batch-14 finding: one copy of a gate disagreeing with the umbrella the move plans from. Fix: "whether to bring fwapg functions current".
  - **Rule:** none

- **[severity: low]** planning/backlog.md:137 (batch 11 Touches) and #355's Touches — Two options reach `man/frs_habitat.Rd`, which is not on the line. #349's second option covers every read site in `R/`, "roxygen examples included". One of those examples is `R/frs_habitat.R:213`: `params_fresh = read.csv("path/to/my_fresh_params.csv")`, a user's copy with the same blank-direction cells, rendered at `man/frs_habitat.Rd:284`. #352's first option ("the docs could say so", in #352's Question) most naturally lands in `frs_habitat()`'s roxygen, where `requires_connected` is documented (`R/frs_habitat.R:24-35`). No other open move edits `man/frs_habitat.Rd`, so `lanes` hides nothing today. Fix: add `man/frs_habitat.Rd` to batch 11's and #355's Touches.
  - **Rule:** none

- **[severity: low]** #352's body, "What was seen", last paragraph ("The bundled parameters carry one such rule per species, so today's outputs do not depend on this") — The pass edited #352's Question to say SK and KO carry two such rules each. The premise sentence above it still says one, so the body contradicts itself. The conclusion still holds, since both rules share one target and distance. A move-10 session reads this body as the spec. Fix: "carry one target and distance per species (SK and KO on two rules each)".
  - **Rule:** none

index, diff and changed files read from file.
