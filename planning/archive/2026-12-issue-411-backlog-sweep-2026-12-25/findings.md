# Findings — Backlog sweep 2026-12-25 (#411)

## Issue context

**If we do it:** this repo's `planning/backlog.md` places every open issue in a move again, so the next move can be started. **If we never do:** the issues filed since the last sweep stay in no move, and nothing starts them.

A backlog sweep, run as planned work (`/backlog-sweep`, "At scale the sweep is planned work"). Its plan session runs the sweep's steps 0 to 4 and parks the report as its plan. The report goes to the owner, whose yes is the go. The build then writes `planning/backlog.md`, files the umbrella issues, comments each agreed closure's reason, and opens one pull request that closes this issue and the agreed closures when it merges. A no closes this issue, with the owner's words as its comment, and the next sweep reads them.

Start it with `/planning-init <this issue> park review`.


## What was read (2026-12-25, `origin/main` at 587bdb13, v0.66.0)

- **#387's wait is met.** link's `.lnk_fresh_required_internal_formals()` returns an empty list at v0.115.1 and v0.116.0, and still names three internals at v0.115.0. At v0.116.0 link's `R/` calls `frs_habitat_models()` and `frs_near_river_specs()` as exports. Its tests take `.frs_state` and `.frs_range_pred`, and one checks that `.frs_validate_rear_connected` exists; batch 21 leaves all three alone.
- **#407's premise holds.** `git grep` finds `frs_habitat_species()` called in two tests of `tests/testthat/test-frs_habitat.R` and two help examples, and `frs_habitat_partition()` in its own help example. An org code search finds no caller elsewhere. `frs_habitat_access()` has other users (`data-raw/pipeline_wsg.R`, `data-raw/vignette_habitat_pipeline.R`, the `habitat-pipeline` vignette). `.frs_thr_label()` is called only inside `frs_habitat_partition()`.
- **#409's premise holds.** `docker/docker-compose.yml` publishes `"${FRESH_DB_PORT:-5432}:5432"`, which renders with no `host_ip`. The proposed form, rendered with `docker compose config` (Compose 2.15.1):

| setting | result |
|---|---|
| none | `host_ip: 127.0.0.1`, 5432 |
| `FRESH_DB_PORT=5433` | `host_ip: 127.0.0.1`, 5433 |
| `FRESH_DB_BIND=0.0.0.0` | `host_ip: 0.0.0.0`, 5432 |
| `FRESH_DB_PORT=127.0.0.1:5432` | refused: too many colons in address |

- **The two fwapg checks are unmet:** both issues are open, and the lookup table's load script on `newgraph` still tests with `ST_Intersects`.
- **Open work elsewhere:** no open issue or pull request in link, fwapg or flooded names `frs_habitat_species`, `FRESH_DB_PORT` or `getFromNamespace` (searched by each term).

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
#387
#391
#392
#393
#407
#409
#411
