# Findings — Backlog sweep 2026-12-27 (#417)

## Issue context

**If we do it:** this repo's `planning/backlog.md` places every open issue in a move again, so the next move can be started. **If we never do:** the issues filed since the last sweep stay in no move, and nothing starts them.

A backlog sweep, run as planned work (`/backlog-sweep`, "At scale the sweep is planned work"). Its plan session runs the sweep's steps 0 to 4 and parks the report as its plan. The report goes to the owner, whose yes is the go. The build then writes `planning/backlog.md`, files the umbrella issues, comments each agreed closure's reason, and opens one pull request that closes this issue and the agreed closures when it merges. A no closes this issue, with the owner's words as its comment, and the next sweep reads them.

Start it with `/planning-init <this issue> park review`.


## What was read (2026-12-27, `origin/main` at a66f3cfc, v0.67.0)

- **#415's premise holds.** `docker/README.md` line 91 passes `falls =`, and `frs_habitat()` has no such argument: run from the source tree, the call stops with `unused argument (falls = "working.falls")` before it touches the connection. The corrected shape is already in use, in `data-raw/vignette_shared.R` (`vignette_falls_source()`) and `scripts/habitat/habitat_benchmark_island.R`. `inst/extdata/falls.csv` has 3,294 rows, `barrier_ind` TRUE on each, 7 of them in ADMS.
- **It is the only call of its kind.** Every `frs_*()` call in the tracked R files, help examples, vignettes and Markdown (`planning/`, `research/`, `NEWS.md`, `inst/issues/` and logs left out) was parsed and its named arguments set against the function's formals: 1,916 calls, one bad argument.
- **What a run with no targets leaves:** `frs_habitat()` drops the working streams table only when `to_streams` is given, so the README's call leaves `working.streams_adms` and `working.streams_adms_habitat`.
- **The README's schema list is wrong too.** It names `bcfishpass_ref`, `cabd` and `fresh`. Schemas the loader's sources create:

| source | schemas |
|---|---|
| fwapg `db/schema.sql`, `newgraph` branch and upstream alike | `fwapg`, `hydrosheds`, `postgisftw`, `psf`, `usgs`, `whse_basemapping` |
| fwapg `load/pcic_schema.sql`, `newgraph` branch only | `pcic` |
| `docker/load.sh` | `working`; `whse_fish` with the fish observations |
| bcfishobs `db/v0.2.0.sql` | `bcfishobs` |

- **A local database can lack `working.falls`** though its FWA layers are loaded (seen on 2026-12-27), so batch 26 says how to check the example without it.
- **#414's wait is not met.** `R/compare_rules.R` line 162 on the knowledge package's `main` (0.23.3, floor `fresh (>= 0.54.0)`) takes `.frs_near_river_specs`. NewGraphEnvironment/knowledge#531 is open and has no pull request. An org code search finds no other taker of it outside fresh.
- **link and the near-river internal:** taken from v0.67.0, no longer from v0.115.1. fresh 0.67.0 removed `.frs_habitat_models()`, which link v0.56.0 to v0.115.0 take, so folding this one stops no further link release.
- **#414's own list misses one place:** a help comment in `R/utils.R` (`.frs_rule_near_river()`) names the internal.
- **The two fwapg checks are unmet:** both issues are open, and the lookup table's load script on `newgraph` still tests with `ST_Intersects`.
- **`lanes` over the draft:** `FREE 13 20`, `FREE 13 21`, `FREE 20 21`. Each open move ticks cleanly on a copy. `backlog_edits.py` refuses its second run.

## Frozen set

#41
#65
#167
#265
#275
#288
#304
#335
#358
#391
#392
#393
#414
#415
#417

frozen: 2026-12-27T01:57:56Z a66f3cfc5d3b7d1fbab924b9c71e4e5972ace8dc
since: 2026-12-27T02:07:30Z a66f3cfc5d3b7d1fbab924b9c71e4e5972ace8dc
state: MOVE-STATE: move 13 (#358) unclaimed
state: MOVE-STATE: move 20 (#415) unclaimed
state: MOVE-STATE: move 21 (#414) unclaimed
