# fresh

Freshwater Referenced Spatial Hydrology. A composable stream network modelling engine. Query and extract stream networks, classify habitat by gradient and channel width, segment networks at barriers and break points, aggregate features upstream or downstream, and run multi-species habitat modelling with parallel workers.

## Repository Context

**Repository:** NewGraphEnvironment/fresh
**Primary Language:** R (package)
**Version:** see `DESCRIPTION`; changes in [NEWS.md](NEWS.md)
**License:** MIT

## Ecosystem

| Package | Role |
|---------|------|
| **fresh** | Stream network modelling engine (this package) — segment networks, classify habitat, cluster, aggregate |
| [link](https://github.com/NewGraphEnvironment/link) | Feature-to-network interpretation — load and validate override CSVs, score and prioritize crossings, build per-species barrier skip lists, orchestrate bcfishpass-reproducing six-phase pipelines via `lnk_pipeline_*()` + `lnk_config()` |
| [flooded](https://github.com/NewGraphEnvironment/flooded) | Delineate floodplain extents from DEMs and stream networks |
| [drift](https://github.com/NewGraphEnvironment/drift) | Track land cover change within floodplains over time |
| [fly](https://github.com/NewGraphEnvironment/fly) | Estimate airphoto footprints and select optimal coverage for a study area |
| [diggs](https://github.com/NewGraphEnvironment/diggs) | Interactive explorer for fly airphoto selections (Shiny app) |

**Pipelines:**

- Fish habitat / connectivity: **link → fresh**. link's `lnk_pipeline_*()` helpers interpret features (crossings, observations, falls, user-definite barriers, habitat confirmations) and produce the `break_sources` and `barrier_overrides` table that feed `frs_habitat_classify()`. Without link, fresh still runs on any break sources you construct yourself.
- Land cover change: fresh (network) → flooded (floodplains) → drift (land cover change).

**link is fresh's main production user, so a fresh change must not change link's outputs or stop a link run.** link pins fresh in `Remotes:` and gates a pin bump with its own pre-run check, but a break is otherwise found only at that bump. Before merging, check every fresh function link reaches: its exported calls (`lnk_preflight_fresh()` lists them), any internal it takes through `getFromNamespace()` (its tests take several; its `R/` none since link v0.115.1), and what those call. Run link's test suite against fresh `main` and against the branch, each from its own temporary library, and compare test by test. #318's archive README records the method. The `link-tests` workflow (#328) runs link's suite against every pull request and its base. It installs both packages' dependencies in one step, so fresh's `gq` entry in `Remotes:` carries the tag link's has, and the two move together (#430): link's first, then fresh's, because the workflow reads link's default branch. Until fresh's follows, the workflow fails on every pull request at the install step. link calls `frs_habitat_models()`, `frs_near_river_specs()` and `frs_sql_num()`, pinned in `test-link_exports.R` (#365), where it once took internals by name (#387): `.frs_habitat_models()` and `.frs_near_river_specs()` are gone, each export holding its code (#387, #414), and `.frs_sql_num()` is kept because fresh calls it throughout and `test-utils.R` pins its answers for a vector and `NA`, which the export refuses. The knowledge package calls `frs_near_river_specs()` since its v0.23.4 and asks for fresh 0.62.0 or later. Two internals it still takes by name stay: `.frs_run_connectivity()` (one script there, kept as it ran; its formals are pinned in `test-frs_habitat_connect.R`) and `.frs_near_river_walk_sql()` (its `data-raw/walk_bank_check.R`, which has no export), so neither changes without it. The runner has no database, so the workflow covers only link's tests that need none: a change on a database path still gets the run by hand, against a local fwapg.

## Architecture

Legend: `[link]` = building block used directly by `link` (called by `lnk_pipeline_*()` rather than via `frs_habitat()`).

```
R/
  fresh-package.R            — package-level doc, imports
  frs_db_conn.R              — DB connection via standard libpq PG* env vars
                               (PG_*_SHARE = deprecated fallback)
  frs_db_query.R             — execute SQL, return sf
  frs_habitat.R              — orchestrator: multi-WSG/AOI habitat pipeline;
                               frs_habitat_connect(), the connectivity step
                               it runs after classify [link]
  frs_habitat_classify.R     — long-format habitat classification per species [link]
  frs_habitat_predicates.R   — SQL predicates for one species' habitat rules;
                               the near_river pairs a set of species asks for
  frs_habitat_overlay.R      — overlay flags from one table onto another
  frs_network_segment.R      — domain-agnostic network segmentation
  frs_feature_find.R         — locate point features on network
  frs_feature_index.R        — upstream/downstream relationship indexing
  frs_break.R                — gradient break detection (island method);
                               exports frs_break_find/frs_break_apply/
                               frs_break_validate [link]
  frs_barriers_minimal.R     — per-flowpath minimal barrier reduction [link]
  frs_classify.R             — segment classification by attributes/breaks
  frs_categorize.R           — bin continuous attributes to categorical classes
  frs_cluster.R              — connectivity clustering (rearing/spawning linkage) [link]
  frs_extract.R              — extract streams to working table
  frs_clip.R                 — clip a table to an AOI
  frs_aggregate.R            — upstream/downstream feature aggregation [link]
  frs_col_join.R             — join attributes (channel width, discharge) [link]
  frs_col_generate.R         — recompute gradient from geometry [link]
  frs_channel_width.R        — channel width from a bankfull regression;
                               fills NULL widths (first-order streams)
  frs_network.R              — unified multi-table network traversal
  frs_network_upstream.R     — upstream network query (ltree)
  frs_network_downstream.R   — downstream network query (ltree)
  frs_network_features.R     — per-segment arrays of features up/downstream
  frs_network_prune.R        — prune network to connected-waterbody constraints
  frs_waterbody_network.R    — build the waterbody-only network subset
  frs_near_river.R           — distance from each segment down to the nearest river
  frs_watershed_at_measure.R — watershed polygon at a blue-line position
  frs_watershed_split.R      — split a watershed polygon at a position
  frs_point_snap.R           — bulk-snap a dataset of points to the network
  frs_point_locate.R         — locate point on stream network
  frs_point_match.R          — match two point datasets by instream distance
  frs_candidates_pick.R      — score, filter and dedup candidates per key
  frs_stream_fetch.R         — fetch stream segments
  frs_lake_fetch.R           — fetch lakes
  frs_wetland_fetch.R        — fetch wetlands
  frs_order_filter.R         — filter on stream order / order_parent
  frs_order_child.R          — classify rearing on direct children of large-order streams
  frs_params.R               — load species habitat parameters
  frs_wsg_species.R          — species presence per watershed group
  frs_wsg_drainage.R         — WSG drainage closure from FWA topology
  frs_edge_types.R           — FWA edge type lookup
  frs_migration_trial.R      — apply fwapg migrations in a rolled-back transaction
  utils.R                    — internal helpers; exports frs_habitat_models()
                               and frs_sql_num()
tests/testthat/              — unit tests
inst/extdata/                — bundled CSVs (falls, crossings, params, species)
data-raw/                    — data refresh scripts
docker/                      — local fwapg Docker setup
vignettes/                   — .Rmd knitted live from cached data
```

## Key Patterns

- All exported functions prefixed `frs_`, named noun-first: `frs_network_segment()`, `frs_habitat_classify()`, `frs_feature_find()`
- **Two layers:**
  - **Generic primitives (domain-neutral):** `frs_classify()`, `frs_break_find()`, `frs_break_apply()`, `frs_network_segment()`, `frs_barriers_minimal()`, `frs_col_generate()`, `frs_col_join()`, `frs_aggregate()`, `frs_cluster()`. Classify on any attribute into any label column, break at any position, cluster by any rule. No assumptions about what's being modelled.
  - **Fish-habitat wrappers (domain-coupled):** `frs_habitat_classify()`, `frs_habitat()`, `frs_params()`. Output schema is fixed: `accessible / spawning / rearing / lake_rearing` booleans per `species_code`. Parameters YAML is species-keyed with `spawn / rear / spawn_connected` rule sections. For non-fish domains, compose the primitives on your own output schema rather than shoehorning through these wrappers.
- `frs_habitat()` is the fish-workflow orchestrator — wraps `frs_network_segment()` + `frs_habitat_classify()` + the connectivity step with mirai parallel workers. The connectivity step is the exported `frs_habitat_connect()`, which can also take a known-habitat table whose known spawning reaches the rearing cluster as a trigger (#189); `frs_habitat()` itself calls it through `.frs_run_connectivity()`
- `frs_network_segment()` is domain-agnostic — segments any network at any break points
- `frs_habitat_classify()` produces long-format output: one row per segment × species, joined to geometry through `.frs_key_match()`: on the segment's extent (`linear_feature_id`, `downstream_route_measure`, `upstream_route_measure`) and `watershed_group_code` where both tables carry all of it, else on `id_segment`, the group and, where both carry it, `linear_feature_id`
- `break_sources` with `label`, `label_col`, `label_map` for flexible network-referenced classification
- `label_block` controls which labels restrict access (default `"blocked"`, configurable — pass your own domain labels)
- `gate = FALSE` skips accessibility for raw habitat potential
- Direct SQL via DBI/RPostgres against fwapg PostgreSQL
- Scratch tables (the `to` defaults of `frs_break_find()`, `frs_break()`, `frs_feature_find()`, `frs_feature_index()`, `frs_barriers_minimal()`, `frs_habitat_access()`, and every table `frs_habitat()` builds for a job) live in `options(fresh.schema_working)`, default `"working"`, read only through the internal `.frs_working(name)`, which refuses anything but a bare lower-case identifier (#310). `frs_habitat()` resolves it once and carries it in each job spec, because an option does not reach a mirai daemon; a test scans the namespace for a hardcoded `working.`
- Returns sf objects for spatial results
- Requires PostgreSQL with fwapg (bcfishpass/bcfishobs optional, per-function)
- Vignette data cached in `inst/extdata/` by `data-raw/vignette_<name>.R` (or `example_byman_ailport.R`); vignettes knit live from the `.rds`

## Dependencies

- **Runtime:** DBI, RPostgres, sf
- **Suggests:** mirai, tmap (>= 4.0), gq, bookdown, knitr, rmarkdown
- **Database:** PostgreSQL with fwapg (the local Docker setup in `docker/`, or any reachable instance)
- **Connection:** `frs_db_conn()` reads standard `PGHOST`/`PGPORT`/`PGDATABASE`/`PGUSER`/`PGPASSWORD`; legacy `PG_*_SHARE` only when no `PG*` var is set
- **R version:** targets R >= 4.1. Do NOT use `%||%` (R 4.4+ only) without importing from `rlang`; current `Imports:` doesn't include `rlang`. Use `if (is.null(x)) default else x` instead.
- **FWA User Guide ragnar store:** `data/rag/fwa_user_guide.duckdb` (gitignored, built locally). 171 chunks of GeoBC (2010) Freshwater Atlas User Guide — edge types, feature codes, watershed codes, stream network structure. Query:

  ```r
  store <- ragnar::ragnar_store_connect("data/rag/fwa_user_guide.duckdb")
  results <- ragnar::ragnar_retrieve(store, "query", top_k = 5)
  DBI::dbDisconnect(store@con)
  ```

  Zotero source: parent key `S2EMGWR5`, attachment key `NC5QSXCI`.

## Testing on alternate hosts

Integration tests use `frs_db_conn()`, which resolves explicit args →
standard libpq env vars (`PGHOST`, `PGPORT`, `PGDATABASE`, `PGUSER`,
`PGPASSWORD`, `PGSERVICE`) → legacy `PG_*_SHARE` (only when **no**
standard var is set; deprecation message once per session) → libpq
defaults. The two groups are never mixed (#213).

A host that goes **silent** skips too, not only one that refuses (#305).
`frs_db_conn()` passes libpq a `connect_timeout` (argument →
`PGCONNECT_TIMEOUT` → 10 s) plus keepalive defaults, so the connect or `SELECT 1` inside a gate raises instead of
blocking. The bound is per gate call and per address tried (`localhost`
is two), and the suite makes 199 gate calls (counted 2026-11-20), so a
whole run against a silent host still takes about 35 minutes at the
default, or 70 through `localhost`: bounded, not quick. A live test that builds its
own connection passes `fresh:::.frs_conn_bounds()` to `DBI::dbConnect()`,
as `bcfp_conn()` and `frs_fwapg_conn()` do. Through a local tunnel only
the connect is bounded: keepalives are answered by the tunnel's local end.

When a user `.Renviron` sets `PG*` (for example to the local Docker
fwapg from `docker/`, db `fwapg`), a plain `devtools::test()` runs
against it. R's user `.Renviron` overrides shell env, so a
shell-level `export PGPORT=...` does NOT change what R sees — use
`Sys.setenv()` inside R, or `Rscript --no-environ`.

To run against a different database (for example a bcfishpass instance) instead:

```r
# Inside R, before any frs_db_conn() call:
Sys.setenv(PGHOST = "<host>", PGPORT = "<port>",
           PGDATABASE = "bcfishpass",
           PGUSER = Sys.getenv("PG_USER_SHARE"),
           PGPASSWORD = Sys.getenv("PG_PASS_SHARE"))
# Failed connects become skips, not failures: connect once with the dev
# package (not the installed one) so a wrong target errors loudly.
devtools::load_all()
DBI::dbDisconnect(frs_db_conn())
testthat::set_max_fails(Inf)
devtools::test()
```

**Note:** the local Docker fwapg has `whse_basemapping`, `bcfishobs`,
`working` (created by `docker/load.sh`) and `fresh`, but no
`bcfishpass` schema. Tests that read `bcfishpass.*`
(`frs_params(conn)` → `bcfishpass.parameters_habitat_thresholds`) call
`skip_if_no_schema("bcfishpass")` (`tests/testthat/helper-db.R`) and
skip without one. `test-frs_network_features-live.R` builds its own
bcfishpass connection and gates on `skip_if_no_conn(bcfp_conn)` (same
helper file). It skips whenever that connection can't be made, so a set
`PG_PASS_SHARE` with the server unreachable skips instead of erroring. Any new
live test against a non-default DB should gate the same way.

### Per-run test table names (#279)

Two runs against one database (a suite, a mutation sweep, a reviewer's probe)
must not share a table name, or they drop each other's tables and the loser
fails in a way nobody can reproduce. So a live test never writes a fixed
`working.` name:

- `frs_test_tbl("x")` gives `working.<run>_x`; `frs_test_label("a")` gives
  the `frs_habitat(label =)` value `<run>_a`, and `frs_test_label_tbl("a")`
  the `working.streams_<run>_a` table `frs_habitat()` builds from it;
  `frs_test_tbl_parts()` splits a name for `information_schema` /
  `pg_indexes` lookups. `<run>` is `t` + the session tempdir's suffix
  (`tests/testthat/helper-db.R`). An index name is per run too: it is unique
  within its schema.
- Where a test needs no real FWA rows, `pg_temp` is better still: it is
  session-local (`helper-synthetic.R`). Its names are, but catalog views are
  not: `pg_indexes` and `pg_class` list every session's temp tables, so a
  lookup there filters on `pg_my_temp_schema()`.
- A wsg-mode `frs_habitat()` names its tables after the group
  (`streams_<wsg>`), so they cannot carry the run id. A test that needs one
  calls `local_frs_test_schema()` first: it creates the schema `frs_<run>`,
  makes it the working schema (#310) for that test, returns its name, and
  drops it at the end; a role without CREATE on the database skips.
  `test-frs_habitat_schema.R` is the example.
- `test-test_table_names.R` scans the test, helper and setup files (all but
  `helper-db.R` and the guard's own two, though it learns `helper-db.R`'s
  connectors) and fails on a fixed name where a test reaches a database: the schema in any spelling,
  a fixed index name, a `frs_habitat()` label not built by `frs_test_label()`,
  a wsg-mode `frs_habitat()` call in a block that does not call
  `local_frs_test_schema()`, and a call left at a `to` default inside
  `working` (a default spelled `working.` or `.frs_working(`). It cannot see a
  bare table name compared against `table_name`, so use
  `frs_test_tbl_parts()` there.
- `setup-run_namespace.R` drops what a run left under its id, tables and its
  `frs_<run>` schema, and names each, since each is a missed teardown. A
  killed run never gets there; find its leftovers with
  `SELECT relname FROM pg_class c JOIN pg_namespace n ON n.oid = c.relnamespace WHERE n.nspname = 'working' AND relname ~ '(^|_)t[a-z0-9]{6}_'`
  and `SELECT nspname FROM pg_namespace WHERE nspname ~ '^frs_t[a-z0-9]{6}$'`,
  and drop the ones no running suite owns.
- A live test of `frs_habitat(workers > 1)` runs the **installed** fresh: the
  mirai job body calls `library(fresh)`, so a daemon never sees `load_all()`.
  Such a test probes a daemon for the newest function or argument the job body needs and skips without it, since an older install fails on an unknown argument instead; run
  it from `devtools::check()`, or `R CMD INSTALL --library=<lib> .` and
  `R_LIBS=<lib> Rscript -e 'testthat::test_file("tests/testthat/<file>", package = "fresh", load_package = "installed")'`.
- A `FRESH_FWAPG_TRIAL` run (below) holds locks on fwapg's functions for the
  length of a test, so another run that calls them waits on it.

### Tests against a pending fwapg migration (`FRESH_PG*`, #266)

A second group of env vars, independent of `PG*`, names a **local** fwapg:
`FRESH_PGHOST` / `FRESH_PGPORT` / `FRESH_PGDATABASE` / `FRESH_PGUSER` /
`FRESH_PGPASSWORD`, defaulting to the `docker/` container
(`localhost:5432/fwapg`, `postgres`/`postgres`). `frs_fwapg_conn()` and
`local_fwapg()` in `tests/testthat/helper-db.R` use them, with `PGHOSTADDR` and
`PGSERVICE` unset for the connect, since libpq would take the address from
either ahead of `FRESH_PGHOST` (#311); the `data-raw/` scripts that connect
through `FRESH_PG*` do the same. These tests must not
reach the shared instance `PG*` names: a trial DROPs and recreates fwapg's
functions inside its transaction, a `COMMIT` slipping through would migrate a
shared database for everyone, and `dblink` is installed there, so a rollback is
not a full undo.

`frs_migration_trial(conn, files)` applies pending migration files inside one
transaction and rolls them back when the calling frame returns, so tests can run
against a migration no database has yet:

```bash
# absolute paths — testthat runs from tests/testthat. Several files are
# separated by .Platform$path.sep (":" here) and applied in the order given.
F=~/Projects/repo/fwapg; D=$(mktemp -d); git -C $F fetch -q origin
W=202610131654__watershedatmeasure_drop_exbc.sql H=202610240132__indexpoint_tiebreak.sql
git -C $F show origin/newgraph:db/migrations/$W > $D/$W
git -C $F show origin/indexpoint-tiebreak:db/migrations/$H > $D/$H
export FRESH_FWAPG_TRIAL="$D/$W:$D/$H"
Rscript -e 'devtools::test(filter = "frs_fwapg_gate")'
```

The gate has two keys, one per fwapg fix, because a database can have the watershed fix without the head case (#336):

- **Head case** (`frs_fwapg_head_current()`): `fwa_locatealong()` places a measure at a stream's head. It comes with fwapg#41's rework, on branch `indexpoint-tiebreak`. `newgraph` carries a migration of the **same filename** that replaces `fwa_indexpoint()` alone, so a path into a checkout can name the wrong one: write the file out of the branch, as above.
- **Watershed** (`frs_fwapg_watershed_current()`): `fwa_watershedatmeasure()` does not raise the `line_interpolate_point` error that comes from `fwa_upstreambordercrossings()`. `newgraph`'s `drop_exbc` migration removes that call, and the rework keeps it and clamps its fraction. The same error can also come from `fwa_slicewatershedatpoint()`, where a measure is farther above its segment's start than the segment's `length_metre`; only the rework clamps that one, and this key does not cover it.

A gated test **skips** without its fix, saying what is missing.
`FRESH_FWAPG_CURRENT=true` says the database should already have both: then a test
whose fix is absent runs and fails, and so does that fix's gate test in
`test-frs_fwapg_gate.R`, which reads committed state on its own direct
connection (never a trial's) so neither an unreachable database nor a
rolled-back trial can turn the suite green. On a database `docker/load.sh`
builds from `newgraph`, it reports the watershed fix present and the head case
**failing**, which is true of it.

**One trial at a time per database.** A migration's DDL takes
`AccessExclusiveLock` on every function it replaces, held for the whole of the
trial's frame, so two trials on one database block each other.
`frs_migration_trial()` sets `SET LOCAL lock_timeout = '60s'`, which turns that
into `canceling statement due to lock timeout` rather than a hang — don't run
the gated tests and `data-raw/point_snap_tie_sweep.R` at the same time.

## Naming Conventions

### Generated column names

- `id_*` prefix for fresh-generated identifiers: `id_segment` (sub-segment after breaking)
- `id_segment` is at best unique **within a watershed group** (a table link numbers; a shared table fresh builds is not even that, below), so a persisted table keys on `(id_segment, watershed_group_code)` at least — never `id_segment` alone, which multiplies rows by the number of groups sharing that value (measured 2026-09-26: 187 Naver Creek segments matched 22 groups; this was the whole of #218). **Do not reason from "each WSG numbers its segments independently"** — that was the stated mechanism here and it describes neither assignment site: `.frs_add_id_segment()` sets base rows to `linear_feature_id` and only broken rows are derived from `max(id_segment) + row_number()`, while link numbers its working and persisted streams tables (`fresh.streams` among them) 1..n per group in `(blue_line_key, downstream_route_measure)` order, a third assignment site, with a unique index on `id_segment` on its working table and `PRIMARY KEY (id_segment, watershed_group_code)` on its persist tables. The two artifacts collide for different reasons, so a partition-overwrite DELETE keys on neither: `frs_habitat()` overwrites `to_streams` by **`linear_feature_id`**, the parent FWA segment, because an AOI is a row predicate and no `linear_feature_id` spans a watershed group (0, measured). `research/id_segment_identity.md` has both artifacts and that decision, measured.
- **On a shared habitat or `near_river` table the pair is not enough either: match on the extent, `(linear_feature_id, downstream_route_measure, upstream_route_measure)`.** The whole-group delete was the only thing that made the pair sound for *reading* one — after a job ran, the table held no other job's rows for that group. Since #293 scoped the delete to the ground the job reinserts, one group can hold two jobs' rows with independently derived ids (81 of one measured job's 275 derived ids equalled a real `linear_feature_id` **in its own group**), and the parent segment separates those. A species' rows from an earlier cut of the same parent keep that run's ids, and only the extent tells them apart (#300): fresh writes both measures on every habitat and `near_river` row whose streams table carries them and the parent, and matches on them, not on `id_segment`, wherever both tables carry them. `.frs_key_match()`'s `extent` has no default, and comes from `.frs_extent_pair()`; an id carried on from such a match is the streams row's. Every such match in fresh is built by `.frs_key_match()`, and `test-habitat_partition_293.R` enumerates the namespace and fails on any join left spelled inline. `fresh.streams` and `to_streams` carry no species dimension and are keyed by the parent alone for the overwrite, as above.
- **fresh enforces both keys with unique indexes (#322)** on the three tables it writes. The id key: `to_streams` on `(linear_feature_id, id_segment)`, the habitat table on that plus `species_code`, `<to>_near_river` on that plus `measure`, `threshold`, `distance_max`; `(id_segment, watershed_group_code)` replaces the first two on a network with no `linear_feature_id`. The extent key, on a table that carries the extent: the same with both measures in place of `id_segment`. One chooser and one creator, `.frs_unique_keys()` and `.frs_unique_key_ensure()`, called by every writer before its transaction opens. A table with a unique index or primary key on other columns than either (link's persist tables) is left alone; a table holding duplicate keys is refused before anything is deleted. It holds because within one parent and one value of a table's extra key columns every row comes from one job (each delete is scoped to exactly those columns), which needs `id_segment` unique within the working table.
- **`to_barriers` is keyed by the parent segment too (#294).** Barrier detection reads whole blue lines, so a job's barriers cover the neighbouring group's part of a line at this job's classes. `.frs_persist_barriers()` writes only the barriers on the job's own segments, by `linear_feature_id`. Do not reason from "the delete was by blue line, so a group lost its barriers": nothing was lost, the last job's classes won.
- **A NULL `watershed_group_code` is refused, not read (#308).** Every habitat join equates the group, so `.frs_group_required()` runs at every exported reader and writer of habitat rows; `test-habitat_partition_293.R` walks the call graph to keep a new entry point from skipping it.
- FWA columns kept as-is: `linear_feature_id`, `blue_line_key`, `downstream_route_measure`, `wscode_ltree`, `localcode_ltree`
- Habitat classification columns are generic (not species-prefixed): `accessible`, `spawning`, `rearing`, `lake_rearing`. Species is a row value (`species_code`), not a column name.

### Parameter names

- `to`, `from` — complete DB table names (schema-qualified); a scratch `to` defaults to `.frs_working("<name>")`, `<schema>.<name>` in the working schema
- `to_prefix` — table name prefix, suffixed by the function (e.g. `"fresh.streams"` → `fresh.streams_co`)
- `to_streams`, `to_habitat` — explicit output table names in `frs_habitat()`
- `col_*` — column name mappings for flexible table schemas: `col_blk`, `col_measure`
- `break_sources` — list of break source specs with `table`, `where`, `label`, `label_col`, `label_map`, `col_blk`, `col_measure`

### Column-name vectors (`cols_` prefix)

Vectors of column names in internal code use `cols_` prefix so they cluster in the RStudio environment pane and autocomplete:

- `cols_all` — all columns in a table
- `cols_carry` — columns to carry forward from parent
- `cols_split` — columns from the split/new geometry
- `cols_writable` — non-generated columns (can `INSERT INTO`)
- `cols_insert` — final column list for INSERT statement

### Function names

- `frs_noun_verb` pattern: `frs_network_segment`, `frs_point_snap`, `frs_stream_fetch`
- Pipeline orchestrators wrap exported building blocks:
  - `frs_habitat()` wraps `frs_network_segment()` + `frs_habitat_classify()` + `frs_habitat_connect()`
  - `frs_network_segment()` wraps `frs_extract()` + `frs_break_find()` + `frs_break_apply()`
  - `frs_habitat_classify()` wraps `frs_classify()` per species

### Output table structure

- `{to_streams}` — one row per segment, geometry + base attributes + `id_segment`
- `{to_habitat}` — long format, one row per segment × species. Columns: `id_segment`, `linear_feature_id`, `downstream_route_measure` and `upstream_route_measure` (when the streams table carries them), `watershed_group_code`, `species_code`, `accessible`, `spawning`, `rearing`, `lake_rearing`, `wetland_rearing`. No geometry.
- Views per species: `{to_streams}_co_vw` = join streams + habitat WHERE species_code = 'CO'

## Technical notes

Small durable technical reference for internal behavior worth remembering.

### Stream guards (`.frs_stream_guards()`, `.frs_snap_guards()`)

- `.frs_stream_guards()` = placeholder (999 wscode) + unmapped (NULL localcode) only
- `.frs_snap_guards()` excludes **only** edge type 1425 (subsurface flow). 1410 (network connector) is real wetland connectivity — NOT excluded (#52)
- `frs_point_snap(exclude_edge_types = ...)` exposes this as a parameter (default 1425; NULL = no edge-type exclusion, placeholder and unmapped segments are still never candidates)
- `fwa_upstream` / `fwa_downstream` do not keep these out by themselves in every case (`research/fwa_upstream_predicate.md`): from an origin with both codes, the measure forms of both return a segment with no local code on the origin's own blue line, and `FWA_Upstream()`'s returns one on a tributary too. Placeholder segments all carry one code, so the 4-argument `FWA_Upstream()` answers TRUE between any two that have their local code; neither function returns a placeholder segment from a real-coded origin, or the reverse

### Gradient breaks (`frs_break_find()`)

- A gradient is taken at each vertex the finder samples (`blk_filter` in `?frs_break_find`), over the `distance` metres (100) upstream of it, and consecutive vertices of one class form an island. The break is the island's lowest measure: its downstream end, where a fish moving upstream meets it. That is bcfishpass's rule, and it is the default.
- `exits = TRUE` (#85; `breaks_gradient_exits` in `frs_habitat()`) also writes the first sampled vertex above a steep **run** that is not steep. A run is a maximal stretch of steep vertices and may hold several class islands; a change of class inside it is already a break. A run that reaches the last sampled vertex of its stream has no exit.
- An exit is a place to split, not a barrier: `label = 'gradient_exit'`, `gradient_class = 0`. `frs_habitat_classify()` never blocks on it, and `.frs_persist_barriers()` never writes it to `to_barriers`. `frs_classify(breaks = )`, `frs_break_validate()` and `frs_barriers_minimal()` read every row they are given as a barrier, so filter exits out first.
- An exit can still take access away, never add it: `frs_break_apply()` does not split within 1 m of a segment's end, so a barrier there blocks nothing until a second split leaves a piece above it.
- `frs_break_find()`'s and `frs_break()`'s default statements are frozen in `test-sql_baseline_85.R`, because link reads the finder's output. `frs_habitat()`'s label update and `to_barriers` insert skip exit rows in every run, which drops nothing when exits are off. Counts and habitat effects: `research/gradient_breaks.md`.

### Point snap (`frs_point_snap()`)

- One lateral KNN query per dataset (`.frs_point_snap_sql()`). Data frame / `sf` points reach the DB as a session temp table (`.frs_db_write_temp()`), so a call needs one backend throughout (not pgbouncer transaction pooling).
- Candidates are per **segment**, not per `blue_line_key` (unlike fwapg's `fwa_indexpoint()`): `num_features = 5` can list two segments of one stream. link's PSCIS scoring relies on that.
- The placeholder guard is `wscode_ltree <@ '999'` (every `999.*` code). link's `lnk_points_snap()` excludes only `= '999'`, so it can snap to 37,416 placeholder segments fresh cannot (11 of 19,905 PSCIS at 150 m).
- The measure is `CEIL(GREATEST(ds, FLOOR(LEAST(us, m))))` (bcfishpass): rounded down, but never below the segment's start rounded up. So a point equidistant from two segments at a vertex lands 1 m apart depending on which wins the tie, and on a segment shorter than a metre the measure can sit just past its upstream end.
- An exact distance tie goes to the **higher** `downstream_route_measure` — the segment starting at the shared vertex, which is the one a measure there falls on, since measures resolve `[downstream, upstream)` — then to the lower `linear_feature_id` (#266). This is fwapg's rule (NewGraphEnvironment/fwapg#41), so fresh and `fwa_indexpoint()` agree on which segment a tie belongs to. Before #266 it was the lowest `linear_feature_id` alone, which has nothing to do with position.
- The tie is ordered on the **raw** measure, carried out of the lateral as `measure_raw` and ordered on at all three sites (the lateral's KNN pick, the `candidate_rank` window, the final `ORDER BY`). It cannot be ordered on the clamped measure the caller gets: two segments sharing a vertex on a whole metre clamp to the same value, which would fall through to `linear_feature_id` and reinstate the old rule. `measure_raw` is not in the outer `SELECT`, so no new column reaches the caller.
- Within one stream the rule is positional. A tie **across** two blue lines compares measures from different streams — deterministic, but no more positional than the lowest-id rule was; fwapg avoids it by leading on `blue_line_key`, which fresh cannot do without breaking nearest-first ordering.

### Network features (`frs_network_features()`)

- `direction = "downstream"` with an `aoi` copies the AOI's segments into a session temp table (btree on `blue_line_key`, GiST on both codes, `ANALYZE`) and prefilters the features to those on one of its blue lines or whose wscode is an ancestor of, or equal to, a segment's: the whole of `fwa_downstream()`'s reach (#272). The call needs one backend and a session that can create temp tables, as `frs_point_snap()` does. `aoi = NULL` and `"upstream"` are the unprefiltered walk.
- On FWA's own codes the blue-line arm is redundant (no blue line carries two wscodes); it keeps a feature table with missing or different codes correct. A test that drops an arm needs a group and features that reach it: `research/fwa_downstream_walk.md`, "Prefiltering the feature side".
- `result = "exists"` (#281) is the array walk's own join reduced to `SELECT DISTINCT` segment ids. Both results take their FROM, predicate and `aoi` filter from one string, `walk_from`, so the exists mode cannot drift from the array walk; a test pins the two texts equal. Its rows are the array walk's rows, so a segment whose only features have NULL ids counts. A correlated `EXISTS` was 1.1-15x slower: it drives from the segments, against a materialized feature list (`research/fwa_downstream_walk.md`, "Existence walks").

### Indexes built just before a query (#444)

- An index built while an open transaction may still need the old versions of rows updated in place is marked `indcheckxmin`, and PostgreSQL leaves it out of every plan until each writing transaction older than it has ended. So updates, then an index, then a large query, with another writer open all along, can read the whole table once per row, and `VACUUM` does not help. Build the index before the updates, or query a fresh copy: `frs_near_river()` walks one (`.frs_near_river_copy()`).
- A copy is small, so it gets fewer parallel workers, or none, unless made `WITH (parallel_workers = n)`, and a temp table never gets any.
- `options(fresh.near_river_plan = TRUE)` prints each walk's plan and the indexes it could use. `research/index_usability.md` has the rule and the measurements.

### Minimal barriers (`frs_barriers_minimal()`)

- The rule it holds to, whatever the codes: every barrier of the input is kept, or has a kept one at or below it. Three parts give it together (#435): on one blue line `fwa_upstream()`'s answer counts only where the lower barrier has the lower measure, since it also answers from the codes alone there; only a **kept** barrier removes another; and where every barrier left has another below it (a ring), the first position by line, measure and codes is kept, with every row at it, and the loop goes on.
- The loop ends when nothing is left, never because a pass dropped nothing. A test of it checks "at or below" by the measures on one line, not by the function, or a wrong build passes. `research/fwa_upstream_predicate.md` has the codes.

### Numbers in SQL text (`.frs_sql_exact()`, `.frs_sql_num()`)

- A route measure written into SQL as a **position** goes through `.frs_sql_exact()` (`%.17g`), and a blue line key through `%d` on `as.integer()`. `%s` on a double keeps 15 significant digits, which can name a point past a segment's end or below its start, and writes a round key as `3.56e+08` (#274, #286).
- A rule threshold or distance goes through `.frs_sql_num()` (10 digits); it is compared against, never resolved to a segment. `frs_sql_num()` is its exported form, for a caller that matches a number fresh stored (#365).
- `data-raw/` scripts follow the same rule. `format()` over a vector gives every element the decimals the most demanding one needs, so `data-raw/point_snap_tie_sweep.R`'s measures went out rounded to 11 decimals and its counts were of rounded positions (#289).
- To find every site, parse rather than grep: the SQL builders are multi-line `paste0()` templates with their `sprintf()` arguments in a block at the end, so a grep for `sprintf` and `measure` on one line missed 14 of them (#274).

### Waterbody area floors (`.frs_rule_ha_min()`)

- A `waterbody_type` rule's area floor is read **only** through `.frs_rule_ha_min()` (`lake_ha_min` on L, `wetland_ha_min` on W). The rule compiler, the lake / wetland bucket predicates and the waterbody-connected spawning floor all call it. Two readers drifting is what #237 was.
- The loader rejects an empty / null / NA / NaN floor (key-presence check), because the reader treats NULL as "no floor".
- The polygon tables of a type come from `.frs_waterbody_tables()` in every reader: the rule compiler, the lake / wetland bucket predicate and the connectivity pass. L is lakes **and** manmade waterbodies (reservoirs), with the floor on each (#250). A rule that declares no floor has none anywhere, connected spawning included (#251).
- A wetland `waterbody_key` can span many polygons; a floor admits the key when any polygon meets it (`research/fwa_waterbody_key_polygons.md`).

### `frs_col_join()` subquery sources

- A subquery `from` must **not** carry its own alias: the function appends `_src`, so `(...) sub` becomes `(...) sub _src`, which is a syntax error.
- New columns take the source's types, for a table and a subquery alike (#239): `.frs_query_col_types()` prepares `SELECT <cols> FROM <from> _src LIMIT 0` and names each result column with `format_type(oid, NULL)`. Types carry no modifier (`character varying`, `numeric`, `geometry`), except that `char(n)` and `bit(n)` become `character varying` and `bit varying`, since their bare names mean `char(1)` and `bit(1)`. For a table's other scalar built-in columns that is what the `information_schema` lookup it replaced gave, so the columns link joins keep their types (double precision, text, integer). That lookup created `char(n)` and `bit(n)` one wide, and said `USER-DEFINED` for an extension type (`geometry`, `ltree`), whose `ALTER` then failed. A column the source lacks errors before any `ALTER`; a column already on the target keeps its type.

### Watershed family

- `frs_watershed_at_measure()` and `frs_watershed_split()` share `@family watershed`
- `frs_watershed_split()` preserves extra columns from input (e.g. `name_basin`)
- Stable IDs via `blk` / `drm` — never change regardless of point count

## Working Conventions

### Design principles — build functions, not workarounds

Four rules for fresh feature development:

1. **Functions not hacks** — if the vignette needs a workaround, that's a signal to update the function, add a param, or add a helper. The vignette IS the intended use case; optimize the API for it.
2. **Network-agnostic** — fresh operates on networks, not just the Freshwater Atlas. Column names, table names, traversal functions should be configurable (via `.frs_opt()`). Don't hardcode FWA-specific names. Think spyda compatibility.
3. **Leverage PostgreSQL** — use generated columns, GiST indexes, CTEs, lateral joins. Understand what's indexed and what's not. Traversal on indexed tables only. Know when a view will hang vs a table will fly.
4. **No painted corners** — before implementing, ask "does this work with a different network?" If not, abstract it.

**Why:** fresh is the operations layer for any spyda-built network. FWA is just the first network. The API decisions made now set the pattern for all future networks.

**How to apply:** when writing SQL or function signatures, use `.frs_opt()` for table/column names. When traversing, always use the indexed network table. When adding params, think "would this name/type make sense for a LiDAR-derived channel network?"

### Test output — combine, don't double-run

When running tests, pipe stderr to grep in the same command to avoid running twice:

```bash
Rscript -e 'devtools::test()' 2>&1 | grep -E "(FAIL|ERROR|PASS)" | tail -5
```

For full error context:

```bash
Rscript -e 'devtools::test()' 2>&1 | grep -E "(ERROR:|FAIL )" -A 10 | head -25
```

The default reporter words a failure differently in a plain shell and under a coding agent, so a
grep for it can show only the count; for the detail use `devtools::test(reporter = "check")` and
`grep -E -A 12 "── (Failure|Error)"`.

**Why:** integration tests against remote DB can take 30-60s. Running once + grepping is much faster than running, seeing failures, running again.

**How to apply:** use the combined pattern on every `devtools::test()` call.

### Version tagging — bump freely, tag sparsely

Bump `DESCRIPTION` version with each feature merge, but don't create git tags on every bump. Tags are for milestones someone would pin to: release announcements, dependency pins, SRED claim boundaries. Pre-1.0, the semver contract hasn't started — version numbers are cheap; tags are noise.

**Why:** rapid tagging (v0.8.0 → v0.9.0 → v0.10.0 in days) creates clutter with no consumers. PRs and commits document everything for SRED — tags don't add to that.

**How to apply:** `git tag` only when batching a coherent set of features worth announcing. Version bumps in `DESCRIPTION` and `NEWS.md` still happen per feature merge.

### Data generation — scripts in `data-raw/`, never ad-hoc

All cached test/vignette data must be regenerable via a script in `data-raw/`. Never use ad-hoc `Rscript -e` commands for data regeneration.

**Why:** reproducibility. The next person (or next-you on a new machine) needs to be able to rebuild the data from source.

**How to apply:** before committing a cached `.rds` / `.gpkg` / `.tif`, ensure a `data-raw/<name>.R` script that produces it exists. Example: `data-raw/example_byman_ailport.R` generates all byman-ailport cached data.

### Vignette data: `data-raw/` scripts, live knits

- Each vignette's data comes from a `data-raw/` script that writes an `.rds` to `inst/extdata/`; the vignette loads it with `system.file()` and every chunk runs at knit time, so no vignette needs a database. The setup chunk names its script. No `.Rmd.orig` pre-knit sources (#342).
- `habitat-pipeline`: `data-raw/vignette_habitat_pipeline.R`; `subbasin-query`: `data-raw/vignette_subbasin_query.R`; `fwa-network-query`: `data-raw/vignette_fwa_network_query.R`. Helpers they share (loading the bundled `falls.csv` / `crossings.csv` with network position, running `frs_habitat()` on an area) are in `data-raw/vignette_shared.R`.
- A `rules-sync` PR (the weekly copy of link's sample rules YAML) fails R-CMD-check and pkgdown where a check pins the bundled rules' content: `habitat-pipeline`'s `params-check` chunk, `test-frs_params.R`'s bundled-rules test, and prose that names a rule. Fix them on that branch, list in its body what changes in the fallback, and merge before the next Thursday run, which force-pushes the branch back to link's file alone (#348). The `fwa-network-query` and `subbasin-query` bundles are `frs_habitat()` output on the bundled rules, so a sync makes them stale until rebuilt.
- The habitat they show is fresh's own classification: falls from `falls.csv` block access (labelled `blocked`); crossings do not. No vignette reads a `bcfishpass.*` table; bcfishpass is named as the CSVs' source and the parity reference.
- They run against a database fwapg built (`docker/`), except the road, forest service road and railway layers `subbasin-query` reads, which a `docker/` database never holds. That script also reads fish observations, from `bcfishobs.observations`, which a `docker/` database holds when loaded with `--bcfishobs`. It reads each from a second database named by `LAYERS_PG*` when the first lacks it.
- Each script rewrites a bundle only when its content changed, and sorts feature tables `frs_network()` returns in no fixed order, so a rerun on the same database leaves git clean.
- Bookdown cross-refs (`\@ref`) don't work on the pkgdown site — don't use them in vignettes

<!-- BEGIN SOUL CONVENTIONS — DO NOT EDIT BELOW THIS LINE -->


# Agent Operating Rules

How an agent session works here: clocks and waiting, subagents, evidence, and when to come
back to the user. Worked commands and background, under the same headings, are in
soul's `conventions/reference/agent-operations.md`, which no `CLAUDE.md` loads.

Citations sit in `<!-- evidence -->` blocks, which a repo's `CLAUDE.md` omits, counting them
in one line at its end; the full text is in `conventions/agent-operations.md`. A new citation goes in its rule's block, and the
remedy stays in the rule (`code-check.md`'s header; `/compact-prep` step 5).

## 1. You Have No Clock Between Tool Calls

**Every duration claim comes from `date`, never from how much waiting felt like
it happened.**

Background `sleep` returns at once, and a count of polls is not elapsed time: two tool calls
15 seconds apart by the clock can feel like ten minutes of waiting.

**How to apply:** before saying *any* duration — "still running after N
minutes", "this has been X a while", "longer than usual" — run `date -u` and
subtract a real start time. `gh run list --json createdAt` gives it for CI. If a
claim about slowness would change what the user does next, it needs a measured
number or it does not get made.

The same rule covers process state: `ps` and task-status listings have both been observed
wrong. Check the artifact (an output file's size, its mtime, the service's own API), not the
wrapper, and the file, not a link to it (`ls -lL`; §2, "Don't trust status").

**Measure in UTC; report clock times to the user in Vancouver time, and write those words.**
An ETA or a "finished at" for the user reads `9:22 AM Vancouver time`, not `16:22Z`, and never
the tz abbreviation, which prints `MST` since BC dropped the clock change; add UTC only when the
exact instant matters. Convert with a tool, never by hand, on a host whose tz database knows BC's
change (`TZ=America/Vancouver date +%z` reads `-0700` in winter; `-0800` means a stale one):
`TZ=America/Vancouver date '+%-I:%M %p Vancouver time'`, or the converter in the reference file for a given instant; keep
an input's trailing `Z`, because a time with no offset is read as machine-local. Durations need
no zone. Stored artifacts stay in UTC: commits, logs, filenames, `research/`, PR and issue bodies.

### The same blind spot picks the wrong waiting tool

Not having a clock also makes a **chain of background sleeps** feel like
waiting when it is not. Pick the instrument by how many answers you need:

| you need | use |
|---|---|
| one notification when a condition becomes true | `Bash(run_in_background)` with an `until` loop that exits, its probe local or the whole loop on the remote host |
| one per state change, ending on its own | `Monitor` with a command that emits and then exits |
| a value you must have before the next step | a **foreground** call, so the blocking is explicit |
| a long job that notifies when it exits | `Bash(run_in_background)` with the command as plain foreground text: no `&`, no `nohup` |

A repeated `sleep N; grep` suits none of them. **Every background loop has a deadline**
(`timeout 6h …`, or a count), never a `pgrep -f` gate. **Tell: if you are about to spawn a
second waiter for the same thing, the first was the wrong shape.**

**An `until` waiter over `ssh` to a Mac exits 0 whatever the remote command did:** gate on
what it prints (`code-check-shell.md`, "Over Tailscale SSH to a Mac, `ssh` exits 0").

**And a waiter's notification is a wrapper's exit too.** Re-read the condition and the job's
own state in a foreground call before reporting it done, against a marker only this run's end
can produce: clear it at launch, or check it is newer than a stamp touched at launch
(`code-check.md`, "A wrapper's exit is not the work"), never a string grepped out of a log.

A `Monitor` filter must match failure states too: silence reads as "still running".

**Never end a backgrounded call's command with a trailing `&`.** Nothing in it waits on the
job, so the call's wrapper exits at once and notifies **exit 0** whatever the job then does. Pick one mechanism from the table, never two.

### Don't edit files a long-running suite is still reading

`devtools::test()` and its equivalents load each test file **when they reach it**, so edits
made mid-run are half-applied and the result describes a tree that never existed. **The tell
is a moving denominator:** 3490 passes, then 3496, then 3500, on "the same" tree.
`Rscript file.R` parses incrementally too, and there the tell is a **syntax error quoting a
line that does not exist**.

Before a long run, commit. While it runs, touch nothing it reads: do issue bodies, PR text,
reading, planning. If an edit cannot wait, kill the run rather than keep a result that has to be re-litigated. When a long run fails, get the `file:line` before forming any theory: a
mid-flight edit and a real regression look identical in a summary line. **A commit is an edit too** where a pre-commit hook stashes unstaged files: stage what the run reads, or hold the commit.

## 2. Subagents Are Evidence, Not Dependencies

**Spawn on your own judgment. Don't block on one. Don't trust its status. Verify its claims in both directions.**

### Spawning is your call, not the user's

Deciding to spawn a subagent is an engineering judgment, like writing a test. **Do not ask
permission for it.** Under **Always Away** the work stalls on an answer that was yours to make.

This does not soften `karpathy.md` §1's asks — *"if uncertain, ask"*. Those are about
**what the user wants**: intent, scope, a tradeoff only they can weigh. Ask about intent;
decide about mechanism.

#### Standing authorization: the harness bars the Agent tool by default on Opus 5

Opus 5 sessions carry a hardcoded CLI instruction, *"Do not call the AgentTool unless the
user requested it"*, which no local setting reaches. **The clause is conditional, so this
convention is the request:** invoking a skill that mandates subagents (`/code-check`'s
rounds, the Plan review in `planning.md`) **is** the user requesting them. Spawn them. This
is a standing user instruction (the owner, 2026-08-29), for the mandated spawns only: the
bounds below hold, and a workflow or deep-research fan-out still needs an explicit ask.

**Spawn without asking** when a skill or convention mandates it, when you want fresh eyes on
your own work, when a sweep will **locate** what matters faster than reading serially (then
read directly whatever you will act on), or when independent items can run concurrently.
**Do it yourself** when one grep answers it, or when the work depends on conversation context
a subagent will not have.

**Bounds you enforce yourself, rather than converting into questions:**

- **Two or three concurrent is the working default, and about five per task.** Bound both.
  Past that total, **say so in your next message.**
- **Do not let a subagent fan out again.** `Explore` and `Plan` cannot spawn;
  `general-purpose` can, so put "do not spawn subagents" in its prompt.
- Unnamed, delivering by file — `planning.md` carries the mechanics.
- **Stop only a run you started**, by its PID or process group, never `pkill` or `killall` on
  a pattern: other sessions run the same suites, and one such kill ended a session's Claude.
- **Report after, not before.** Say what you spawned, and relay what it found — a subagent's
  report never reaches the user on its own.

### Don't block

Spawn a background subagent, then keep working on the lowest-risk part of the task
(scaffolding, data files, tests). Treat findings as a review of landed work, not a
precondition. If a result must precede the next step, wait for its report
before that step (`/code-check` says how).

### When your own queue is empty, wait; a new move starts elsewhere

With nothing of the task left while a review or a long run is in flight, wait or finish without
asking, and name the free moves (`planning/backlog.md`, `umbrella.sh next`) in the report. A
waiting session starts none.

### Don't trust status

**Never report an agent as stalled, or as still working, on status alone.** A subagent's
`tasks/<id>.output` is a symlink that `ls -l` reports as frozen; `ls -lL` follows it.
Never read the transcript itself, it overflows the context; even a growing one shows activity,
not that a report will arrive. Decide nothing on it; wait for the event, against a clock:

- **Note the spawn time with `date -u`** (§1) and wait for the completion notification, not a
  file waiter. Until it arrives, the report is "spawned at T, no notification yet", never
  "stalled". Keep working, outside the diff.
- **Deadline:** 60 minutes from the spawn for a `/code-check` reading round, 120 for an
  enumeration round; none for a background Plan review, checked against `date -u` at each wake.
- A replacement gets its own findings path, and is a spawn, so it counts toward the bound. The
  original may still deliver: read whichever arrives, both if both do.

**Never record a review as "Clean" on an idle notification.** The reviewer **writes its
findings to a file and reports only the path**; a missing or empty file after the
notification or the deadline means the round is re-run.

### Verify claims, in both directions

Subagent output is evidence, not verdict: acting on a wrong finding and dismissing a late
review wholesale both happen. **Cheap probe first, then act.** Reproduce the claim before you fix it
and before you dismiss it: a finding you cannot reproduce is one you do not yet understand.
Probe a quoted source by reading the passage around the quote, not by finding it.

### Fan out inside one process

A workflow that shells out **once per item** costs one permission prompt per item; **inside
one process** it costs one. An unattended run that stops for approval on item 3 of 200 has
gone idle, and the wrapper reports nothing.

- **Prefer one process doing N items over N processes doing one.** Loop inside the
  language runtime; shell out once, for the batch.
- Where a per-item subprocess is genuinely required, allowlist its command **before**
  the run.
- If a run keeps stopping for approval, look at whether the loop sits inside or outside
  the process boundary before adding allowlist entries.

### A subagent that must not know the answer must be a Plan or Explore type

A `general-purpose` subagent carries the project's `CLAUDE.md`; `Plan` and `Explore` do not.
So a blind reader, a blind reviewer or any control that must not see prior results is spawned
as `Plan` or `Explore`. Check it rather than trusting the brief: a canary of each type, given
no tools and asked whether its context mentions the term, settles it in seconds. Neither
type can write, so take its output from the transcript by script, not by retyping, and audit
the transcript's tool calls for reads outside what it was given.

---

## 3. Evidence, Not Impressions

**Measure before you characterise. Presence is not provenance. "Unknowable" is a
claim.**

### Measure before you characterise

When a decision turns on **what something contains**, open it and count. Do not
describe it from its structure, from an issue's claim about it, or from a tag list.
A heading tells you a thing is *present*, never that it is *populated*.

**A measurement carries the time it was taken.** One made earlier in the same session is not
a current one, least of all for anything another session can change underneath it. For
anything git-backed, `git fetch` first: reading a local clone and reporting it as the state of the world is the same error
with a longer fuse. **And before hand-rolling a parser for a probe, check whether the code
already has one**: a bespoke parser silently narrows the population it can see.

**It also carries the artifact it was taken from, so two measurements that contradict are
usually two artifacts rather than one wrong number.** A schema and a migrated database, a
changelog and the code, a freshly built table and the persisted one it writes into: each
answers differently, and a rule written from one is wrong about the other. Name the artifact
each was taken from, and which one the claim is about, before calling either wrong.

**A host that times out from one machine is not blocked until the local link is ruled out**:
ping the gateway, try a second machine.

### A share is not robust to an unresolved definition until you measure the spread

When a result is expressed as a share, a ratio or a ranking and called "unaffected by
whichever definition proves correct", **compute the statistic under each candidate
definition and report the spread beside it.** If the spread is material against the claim
being made, the definition is a blocker, so schedule it first. A share is invariant to a
filter only when the filter is uncorrelated with the thing being measured.

### Presence is not provenance

When something's **presence** is offered as evidence for **how it got there**, find
the fact that actually discriminates. **Consistency is not support.** Before offering
"X shows Y", ask what else would produce X. If anything would, X is not evidence. When the
user pushes back on an inference, re-derive rather than defend.

### Documents that share an ancestor corroborate nothing

Finding the same claim in three places is not triangulation if one was written from
another. **The tell is agreement with no independent derivation.** Ask of each
restatement: what did its author read? Prose repeats; code does not, so the discriminating
check is almost always to read the thing the prose describes.

- **A search engine's summary is not a source:** fetch the document it names and read the
  sentence's passage, or attribute the claim to the snippet.
- **Derive every number in a release note from the artifact it describes**, not the issue.
- **For "you can tell X by looking at Y", check that Y separates X from not-X.**
- **A carve-out is a number too:** run the check over the population before writing it.
- **Read the code behind a stated quantity or scope before repeating it;** when one instance
  is stale, grep for the sentence, not the file.
- **Treat `every`, `each`, `all N`, `nothing else`, `roughly doubles` and `between X and Y`
  as words to check:** walk the per-member evidence before writing the quantifier. When review
  keeps finding them, list every claim the diff wrote or changed and each copy of a fact it changed, with a measured verdict
  (`code-check.md`, "A guard's scope, escape hatches, and remedies").

### "It can only be answered by testing" is a claim with an author

An issue or a colleague saying a question needs a field season, a device or a deploy
is stating a claim, not a property of the problem. Spend the cheap probe first. Then
**bound what the probe closed**: reading a desktop plugin says nothing about the mobile app.
An over-claimed probe is worse than none.

### A real bug is not necessarily the reported bug

A defect found while investigating a symptom is **evidence, not the answer**. Before
offering it as the cause, check that it produces *exactly* the symptom described,
including the details that sound incidental. Write the reported symptom out and ask whether
the proposed cause produces **all** of it, and say which parts are still unexplained: "this
is a real bug and it may not be your bug" is honest and cheap.

### An enumeration is not a checklist

A probe listing what exists — subkeys present, columns found, files listed — answers
"what is here", never "what do we want". Before a probe's output becomes work, grep for
each item and ask whether anything consumes it. When it duplicates something already done
another way, name the comparison.

### A relative descriptor is meaningless without its anchor

"Upstream", "downstream", "above", "below", "before", "after", "parent" — each is
relative to something named **elsewhere in the document**. Resolve the anchor before
drawing any inference from the term; getting it wrong produces a confident and specific
wrong answer. **Where a source describes a sequence — crossings on a stream, releases in a
changelog, stages in a pipeline, commits on a branch — write the order out before
interpreting a single relative term in it.**

### A safeguard whose mechanism is a human reading a diff is not a control

When a design says "the writes are uncommitted, so the diff is the review", check
whether anyone reads diffs. Here nobody does, so gate on **blast radius** instead: a write
that reaches one repo just happens; a write that reaches every repo (a soul convention) may
be appended to within its budget but edited or removed only through an issue. Where a real check is
needed, make it mechanical — a grep for a contradicting rule, an assertion that nothing
above the `CLAUDE.md` marker moved, a guard that resolves every heading against a base SHA.
The user still wants a short, honest account of what was written: a report, not a review.

### Not finding it is not evidence it does not exist

Before building a fetcher, harvester, backup or sourcing routine, **search the sibling
packages for the verb** — enumerate the org's installed packages and grep their exports
(the command is in the reference file), and list the directory it names where
operational drivers live outside any package. **Then read the README ownership table and the
above-marker `CLAUDE.md` of any package plausibly adjacent — exports understate remit.**

**Tell:** you are about to write something whose name is a verb the ecosystem already does
somewhere. Fetch, sync, harvest, backup, source, register, publish. **A function existing
in two places is worse than it existing in neither**, and **check what the *architecture*
says, not just what exists**: an issue that already assigned the boundary settles it.

#### The storage version: one store is not the world

A negative result is only as wide as the store you looked in. **`aws s3` and `s3cmd` address
different clouds and are invisible to each other**, so enumerate the stores before searching
them, and prefer the job that stages data to whatever a bucket happens to hold.
The same holds for **checkouts**: a local `grep` across the local checkouts answers a question
about this disk. Use `gh api -X GET search/code -f q="org:NewGraphEnvironment <term>"`,
which indexes **default branches only**: a file on a feature branch needs
`gh api repos/<owner>/<repo>/contents/<path>?ref=<branch>`. Its index is not complete even
there, so confirm a negative that matters by cloning and grepping the repos it covers. Each
S3 tool lists only its own provider's buckets; the backup script names the rest.

#### The temporal version: what you build against may be about to change

**Before a design depends on a peer repo's artifact** (a guard comparing against its files,
an extractor reading its output, automation keyed to its layout), **search the peer repo's
open issues and PRs for work that changes it**, and read the body of each adjacent hit, not
only its title. Unquoted words match anywhere; a quoted phrase must match exactly and misses
rewordings. An underscore name is not split: search it whole and as its words, and read 0 on one form
alone as unmeasured. A full 100 rows of either type means the list was cut: narrow the words.

```bash
for t in issue pr; do gh api -X GET search/issues -f q="repo:NewGraphEnvironment/<peer> is:$t is:open <artifact words>" -f per_page=100 --jq '.items[] | "\(.number) \(.title)"'; done
```

## 4. Decisions Up Front, Then Run

**Ask at the plan gate. After approval, run to the PR. Before a plan exists, a question wants an answer.**

The first three subsections are one rule on one axis, *when* to come back to the user, and
are only correct as a set. The rest decide what the user is handed when you do.

### After plan approval, run every phase to the PR

Plan approval is the authorization for every mechanical step after it. Run every
phase, commit atomically per phase, archive the PWF, push, open the PR, and report
**once**, at the end. Do not stop between phases to report progress. **The merge is a
separate instruction** — *to the PR* ends at the open PR, and `/gh-pr-merge` runs when the
user invokes it or the instruction says so. One exception: soul's `/coordinator` merges a PR
that passes its every merge gate, and builds a parked plan that passes its plan gate.

- **Inside it:** correcting the plan when a review disproves it (reported in the summary),
  unless the correction is itself a fork of the kind below; filing issues, opening PRs and
  editing bodies in NGE repos; pushing the feature branch. Blockers that cannot be resolved
  are filed as issues and named in the final report rather than held open.
- **Not inside it:** posting outside our repos (below), and anything a convention names as
  its own gate — the merge, a change to the machine (`newgraph.md`), a push into an artifact
  a human is testing on (`code-check.md`).

### Before a plan exists, a question wants an answer

The same terseness that means "go" after approval means "answer me" before it. A turn that
ends in a question mark, with no approved plan, gets an answer and a one-line offer of the
work, not the first commit toward it. To explain something, be short and concrete: a worked
example beats a taxonomy. **The mandate starts at plan approval.**

**When the owner agrees a plan or a scope change about an open issue, write it into #N's body**
as `## Plan` / `## Decisions` (a fold names both issues) and say so in the reply: the next
session reads the body, not this conversation.

### What still interrupts, and where it goes

A decision that permanently shapes stored data — a key, an identifier, a schema
choice, a shim or a hard rename — goes to the user at the
**plan gate**, batched, as two or three concrete options with the recommended one
first and the consequence stated, including a word or field an upstream contract lacks. Found mid-run, still theirs:
ask it the same way, commit, and go on with the phases that do not need it
(`planning.md`, "When Something Keeps Failing": escalating is not stopping).

In plan mode, ask the "this changes what I build" forks together before `ExitPlanMode`.
**Ask only a real fork** (stored data, a post outside our repos, a machine change bar the first-party install `newgraph.md` allows, a merge, scope
and priority); do anything else and report it. A question opens with what is happening (what
started, where, what it does first), a link to catch up from, then the options. A count it
quotes names what it counts.

### Record the owner's answers; promote a class only on the record

A hook (`settings/hooks/answers_log.py`) records each `AskUserQuestion`; record a question
asked in prose with its `--manual` form. `/backlog-sweep` in soul proposes a class after 5
recommended answers in a row; an issue writes an accepted one here. The real forks above,
scope included, are never proposed; work under a promoted class is still reported. The coordinator's gated merge is not a promotion.

**Promoted 2026-11-22: mechanism** (decide it, name it in the report; one reaching upstream
is still asked) **and idle-work** (§2).

### Never post outside our own repos without approval

Never post to a venue outside NGE's own repositories (upstream GitHub issues and PR comments,
mailing lists, forums, third-party trackers) without the user's explicit approval for that
specific post. **Drafting is welcome and expected**: write the
comment, show it, wait. The sending needs the word: an upstream comment is published under
our name, indexed at once, and cannot be unpublished.

- Our own repos are unaffected; filing and editing issues there needs no asking.
- **Reading upstream is unrestricted and worth doing.**
- Offer the draft in the reply, and say plainly that nothing has been posted.

### Upstream, we are guests: fork first, offer an issue, disclose AI

We build on other people's work, with gratitude and humility. Maintainers may read anything
we write about their code: describe what we saw rather than diagnose their design, offer
rather than propose (no imperative, a polite one included), and leave them every road to lead.

- **The finding session captures; a fork session fixes.** The finder files the reprex, versions,
  exact lines and whether it blocks as an `upstream-draft` stub on our fork (in soul if none; the `upstream` track queues them),
  never opens the fork, and files nothing that would not help their other users. The fork
  session fixes, does the homework and drafts: one concern per branch from upstream's default
  branch, no planning files, no `#N` in commits, no whitespace-only hunks (Edit drops trailing
  spaces). Only a blocking defect is fixed the same day, the finder pinning the fork's
  integration branch until upstream holds every fix.
- **Upstream gets a short issue that offers:** thanks, a reprex, the options as we see them,
  and a pull request if it helps; about 200 words besides an inline diff, no SRED line, a design
  change as a question. Send one when asked, or first only where outside pull requests are
  routinely merged. One open item per repo, timed around the maintainers' load. Never say what
  the maintainer is doing or testing. A separate defect gets its own issue, not a comment on a
  related open one.
- **Smallest first, written their way.** When they ask for more, send the smallest fix alone
  and offer the rest one at a time. Match their merged commits; leave their changelog to them
  where their log shows they write it.
- **A fix of a few lines (about 20) goes in the issue as its reviewed diff,** as what we tested, branch and test linked, pull request on offer; only the version that survived `/code-check`. A larger fix is described, linked and offered.
- **Say plainly that Claude Code helped,** from the `upstream-draft` on, and offer an
  `Assisted-by` reword in the pull request unless they have merged a Claude co-authored commit
  (check their log). Where AI help is unwelcome, send no code.
- **Never ping by accident:** in our repos' issues and pull requests an upstream item is
  backticked, never a URL, link or bare `#N`, unless the user wants the ping; commit messages
  name none. In a fork checkout `gh` targets upstream: pass
  `--repo` for our fork.
- **Homework before, notes after:** who contributes, policy, AI use, load, pace, kept in
  soul's `research/upstream-projects.md`, revised after every reply.

### Review and thank outside PRs

Default contributor files: `NewGraphEnvironment/.github`. Review an outside PR as ours, by its
template: first ask, once, when "AI use" is blank or missing, and for `Assisted-by:` where it names
a tool a commit lacks; then close what the guide says we may, with its reason. Thank in `NEWS.md`
where kept, `ctb` if we judge it earned.

### Credit Claude; a session link only on a cloud PR in a private repo

In our repos, commits end with `Co-Authored-By`, PR bodies with "Generated with Claude Code",
and issues carry no Claude line bar an `upstream-draft`'s sentence. A session link has one
home: the PR body a **cloud** session opens in a **private** repo keeps the harness's footer;
commits, local sessions and public repos carry none. The harness's attribution reminder asks
for a `Claude-Session:` trailer and a URL, and defers to a repo's rule: this one.
A cloud session reads no user settings, so in a public repo
only this line guards it. `/gh-pr-merge` step 3b strips a public PR body's link; trailers stay.

### Auto mode refuses a production write whatever the chat says

Auto mode's classifier can refuse a command as a production write (a live store rewritten, a
deploy, a publish), and approval given in chat does not reach it. On the **first** such
refusal, say so once and offer two routes: the user leaves auto mode for that step (Shift+Tab)
and approves the prompt, or runs the bare command themselves (below). Do not retry or suggest a restart.

It names a **category** ("Production Deploy"), not *earlier conversation content*, so it is
not the secret-read clamp (`newgraph.md`), which needs a restart.

**It classifies the command text, so it also fires on a write the file tools can make
safely.** Where what was refused is an edit to a tracked file rather than the publish itself,
take Read and Edit first, as the denial text offers, and say the classification was wrong.
Keep the two routes above for the command that really does publish.

### Hand the user bare commands

When the user must run a command themselves (an interactive login, a sudo-needs-TTY
operation, anything the Bash tool is blocked from running), give the **bare command** in a
fenced block, ready to paste. Never prefix it with `!`: here it does not run, or runs from `$HOME`.

- **Anchor every path**: absolute, or after `cd <repo-root> &&` on the same line.
- Keep it paste-safe, **short enough not to wrap**, and say what the first output line must read (`PUBLISH run`), so a
  dropped flag shows before anything is written.
- **Several commands go on one line.** A multi-line paste can run only its first line, with no
  error: join them with `&&` or a `for` loop over the list, still short enough not to wrap;
  past that, hand one per turn.

**A file under `~/Downloads` may be unreadable by the agent process.** Probe with
`ls ~/Downloads >/dev/null 2>&1 && echo readable || echo blocked`; Desktop and Documents are
granted separately, so probe each. If blocked, ask for one copy into the repo, with absolute
paths.

### Read a name for what it sounds like: the user dictates

Messages often arrive by voice, so names come spelled by sound ("maxxam creek" was Maxan
Creek). Resolve a place name against BC Geographic Names or the Freshwater Atlas before it
lands in an issue, code or a query, and read an odd phrase for the word it sounds like
before asking about it.

### Link every issue and PR you name to the user

When a message to the user names an issue or a PR, make the number a link:
`[repo#12](https://github.com/<owner>/<repo>/issues/12)`,
`[repo PR #13](https://github.com/<owner>/<repo>/pull/13)`.

- **Say what each one is** in a few words, unless its sentence already does: a list of bare
  links fails this. A `Stop` hook, `settings/hooks/reply_links-check.py`, holds a reply that
  breaks either half; its no-context check is a heuristic, so a reply it misjudges may stand.
- **Cross-repo references carry the repo** (`other#12`): a bare `#N` is a working link to the
  wrong repo, and naming the collision in prose afterwards does not fix it; re-qualify the link.
- Before sending a report with many numbers, spot-check two or three through `gh`: the ones
  typed from memory or whose type you inferred.
- Scope is messages to the user, and PR and issue bodies read from outside the repo; commit
  messages autolink already. An upstream item in our repos' GitHub text is backticked (§4, pings).

### Surface upstream defects and gaps; do not work around them

When a dependency or an external API misbehaves, or its contract lacks a concept you need,
surface it and ask rather than coding around it: a workaround hides the defect from whoever
could fix it, and most such dependencies are **first-party**, so a local patch leaves the bug
for every other consumer.

**How to apply:** first check an installed package is current (`check_pkg_stale.sh`, then our
package's tag and `main`, a CRAN package's CRAN) and state the versions beside the diagnosis.
Then reproduce it minimally, file an issue in the owning repo with the
repro and the exact lines (a third party's: a fork stub, above), report it, and carry on if it is not blocking: *do not hide it*, not *do not continue*.

**A gap is a change request:** file it with the contract's owner before coining a name, and
bring the choice to the plan gate. Tell: you are explaining why your names are not the contract's.

*499 lines of evidence for the rules above are in `conventions/agent-operations.md`.*


# Cartography

## Style Registry

Use the `gq` package for all shared layer symbology. Never hardcode hex color values when a registry style exists.

```r
library(gq)
reg <- gq_reg_main()  # load once per script — 51+ layers
```

**Core pattern:** `reg$layers$lake`, `reg$layers$road`, `reg$layers$bec_zone`, etc.

### Translators

| Target | Simple layer | Classified layer |
|--------|-------------|-----------------|
| tmap | `gq_tmap_style(layer)` → `do.call(tm_polygons, ...)` | `gq_tmap_classes(layer)` → field, values, labels |
| mapgl | `gq_mapgl_style(layer)` → paint properties | `gq_mapgl_classes(layer)` → match expression |

### Custom styles

For project-specific layers not in the main registry, use a hand-curated CSV and merge:

```r
reg <- gq_reg_merge(gq_reg_main(), gq_reg_custom("path/to/custom.csv"))
```

Install: `pak::pak("NewGraphEnvironment/gq")`

## Map Targets

| Output | Tool | When |
|--------|------|------|
| PDF / print figures | `tmap` v4 | Bookdown PDF, static reports |
| Interactive HTML | `mapgl` (MapLibre GL) | Bookdown gitbook, memos, web pages |
| QGIS project | Native QML | Field work, Mergin Maps |

## Key Rules

- **`sf_use_s2(FALSE)`** at top of every mapping script
- **Compute area BEFORE simplify** in SQL
- **No map title** — title belongs in the report caption
- **Legend over least-important terrain** — swap legend and logo sides when it reduces AOI occlusion. No fixed convention for which side.
- **Four-corner rule** — legend, logo (our north arrow), scale bar, keymap each get their own corner. Never stack two in the same quadrant.
- **Bbox must match canvas aspect ratio** — compute the ratio from geographic extents and page dimensions. Mismatch causes white space bands, and tmap pads the panel so its scale bar reads short: draw each panel on a canvas of its own box's shape (`tmap_save(width, height = width * dy / dx)`) and stack the PNGs.
- **Consistent element-to-frame spacing** — equal margins from the frame edge
- **Map fills to frame** — basemap extends edge-to-edge, no dead bands. Use near-zero `inner.margins` and `outer.margins`.
- **Suppress auto-legends** — build manual ones from registry values
- **ALL CAPS labels appear larger** — use title case for legend labels (gq `gq_tmap_classes()` handles this automatically via `to_title()` fallback)
- **Google imagery is a link, never an embed beside our map** — its terms bar its services "with or near a non-Google Map", key or not. Link per feature (template in the `cartography` skill), as an undated look
- **A maptiles custom provider URL ends in `.jpg`** (`.../MapServer/tile/{z}/{y}/{x}.jpg`) — an extensionless one fails at `get_tiles()` in maptiles 0.11.0 and is read as PNG from 0.12
- **Ask Wayback, not the map, for newer Esri imagery** — call `dft_wayback_captures(zoom = z)` once per zoom, 10 to 22, and compare: one call keeps one zoom per feature
- **Give a web map hex colours, never R colour names** — MapLibre (mapgl) cannot parse `grey80` and drops the whole layer. Convert with `m <- grDevices::col2rgb(x, alpha = TRUE); grDevices::rgb(t(m[1:3, ]), alpha = m[4, ], maxColorValue = 255)`, refusing `NA` first: it converts to transparent
- **Choose the window by measuring** — grid the area and draw the part where the story separates; the first window tried rarely shows it
- **Every map places its reader** — town labels on every map (from `gns_geographical_names_sp`, gq's `town`, or, on a web map, a basemap naming them), and the river named on the map and in the caption. An article's static map also gets Esri World Topographic Map blended with World Shaded Relief (`gq_basemap_tiles()`, `gq_basemap_blend()`), Freshwater Atlas stream names, and data colours that stand off its blue water
- **Labels follow the registry, with a halo, never a box**
- **Compare two rules side by side** — a pair across the page, each map showing what that rule alone holds
- **Draw in BC Albers with tiles warped to it** (`crs = 3005`), and rasterize a large polygon onto the window rather than `st_crop()` it: both failures cut the layer silently

## Self-Review (after every render)

Read the PNG and check before showing anyone.

### Placement

1. Correct polygon/study area shown? (verify source data, not just the bbox)
2. Map fills the page? (no white/black bands)
3. Keymap inside frame with spacing from edge?
4. No element overlap? (each in its own corner)
5. Legend over least-important terrain?
6. Consistent spacing across all elements?
7. Scale bar breaks appropriate for extent?

### Does it communicate?

Every check above is about **where elements sit**; a map can pass all seven and
still not say what it is about. These are the half placement cannot reach.

8. **Is every prominent feature in the legend?** Rank what draws the eye *in the
   rendered image*, then confirm each of the top few is in the legend. A legend
   checked against the layer list always says yes.
9. **Is the subject obvious to someone who has never seen this area?** An AOI
   that renders identically to its surroundings is not delineated by a thin
   boundary line — the reader has to be told where to look. Containment (a fill,
   a dimmed exterior, a mask) is what does it.
10. **Does the symbology have a hierarchy, or is it flat?** If one class holds
    the great majority of the features, it will dominate regardless of how
    correct its size is. Ask what the map is *for* and de-emphasise or filter
    accordingly — and say in the caption or prose that you did.
11. **Does the basemap earn its contrast cost?** A basemap that adds no readable
    terrain is not neutral: it lowers the contrast of everything drawn over it.
    Blend parameters that mute it into a flat field are worse than no basemap; fade
    it only as far as the data reads and the terrain and names still do.
12. **Is the type sized for the width it is published at, not rendered at?** A
    7 in figure in a ~700 px column shrinks about 40%, so `size = 0.5` text lands
    at a few pixels. Check it at its delivered width.
13. **Does every layer's data cover the whole window?** Dim the part of the
    window a layer's data does not reach, in every map that shares the window: a
    layer read for some watershed groups, catalogue items or one model run leaves
    the rest blank, and blank reads as none: no access, no floodplain.
14. **Does it look finished?** Thin bars, white separators between classes, no
    boxes or shadows.

### Why this half exists

Placement checks can all pass on a map nobody can read; these ask whether it communicates.

See the `cartography` skill for full reference: basemap blending, BC spatial data queries, label hierarchy, mapgl gotchas, and worked examples.

## Land Cover Change

Use [drift](https://github.com/NewGraphEnvironment/drift) and [flooded](https://github.com/NewGraphEnvironment/flooded) together for riparian land cover change analysis. flooded delineates floodplain extents from DEMs and stream networks; drift tracks what's changing inside them over time.

**Pipeline:**

```r
# 1. Delineate floodplain AOI (flooded)
valleys <- flooded::fl_valley_confine(dem, streams, area_field = "upstream_area_ha")

# 2. Fetch, classify, summarize (drift)
rasters   <- drift::dft_stac_fetch(aoi, source = "io-lulc", years = c(2017, 2020, 2023))
classified <- drift::dft_rast_classify(rasters, source = "io-lulc")
summary    <- drift::dft_rast_summarize(classified, unit = "ha")

# 3. Interactive map with layer toggle
drift::dft_map_interactive(classified, aoi = aoi)
```

- Class colors come from drift's shipped class tables (IO LULC, ESA WorldCover)
- For production COGs on S3, `dft_map_interactive()` serves tiles via titiler — set `options(drift.titiler_url = "...")`
- See the [drift vignette](https://www.newgraphenvironment.com/drift/articles/land-cover-change.html) for a worked example (Neexdzii Kwa floodplain, 2017-2023)

*41 lines of evidence for the rules above are in `conventions/cartography.md`.*

# CI Monitoring
When this repo has GitHub Actions workflows, scan recent runs on session start, so a failed deploy, vignette build or citation update does not linger until someone notices.

*Index only: each rule's heading and first sentence. The full text is soul's `conventions/ci-monitoring.md`; read a rule's section there before you act on it.*

## On Session Start
Scan the last 20 runs (the block in this section) and surface each workflow whose run on a branch failed, timed out, never started or awaits approval (`action_required`) with no passing run of it there since, unless the branch's PR has merged or closed.

## A green run does not mean the site is current
Check the deploy commit on `gh-pages` against the last commit that started a run before calling a site current: a green run and published content are two different facts.

## Don't push to the default branch between a merge and its CI settling
Watch a merge's runs to completion before pushing anything else to the default branch: a cancelled run reads like a failed one.

## Don't use `gh run watch` to wait
Poll a run sparingly with `gh run view <id> --json status,conclusion`, never `gh run watch`, which polls hard enough to trip GitHub's *secondary* rate limit, which `gh api /rate_limit` does not report — every primary bucket reads full while calls return 403.

## A setup failure and a build failure look identical in the status column
Read which step failed (`gh run view <id> --log-failed`) before drawing a conclusion from a red run: `gh pr checks` and the Actions UI report one word per job.

## A timed-out run reads `cancelled`
Read a `cancelled` run's annotations before calling it superseded: its job ids from `gh run view <id> --json jobs --jq '.jobs[].databaseId'`, then `gh api repos/<o>/<r>/check-runs/<job id>/annotations`.

## R workflows live in NewGraphEnvironment/flows
Change a runner, timeout or step in flows, fast-forward `v1`, then re-run all jobs, since re-run failed reuses the old copy; a workflow marked at its top as its own is changed in its repo.

## A workflow names an action by its commit
Write `owner/action@<commit> # vX.Y.Z`, a version at least 7 days old; calls to our own `flows` workflows stay on `@v1`.

## A hung setup step holds the concurrency group for six hours
A run `in_progress` long past its usual duration, a newer run `pending` behind, no step moving (`gh run view <id> --json jobs`) and no package compiling (`ℹ Building <pkg>`) is a hang: `gh run cancel <id>`; the lasting fix is `timeout-minutes:`.

## A job-level `concurrency` group must vary with the matrix, or the jobs cancel each other
Put the matrix value in a job-level `concurrency` group's name.

## A push `paths:` filter skips an empty commit, and dispatch and schedule run only from the default branch
Before re-running a branch's workflow, read its trigger: a `push` with a `paths:` filter skips an empty commit silently, so re-run it with `gh run rerun <id>` or a commit touching a filtered path; dispatch and schedule run only from the default branch.

## A commit pushed by the Actions token starts no workflow, so wait on the SHA you pushed
Key a CI waiter on the SHA you pushed, never on the default branch's tip: a bot commit made with `GITHUB_TOKEN` lands on top of yours and, by GitHub's design, starts no run.

## A pending run cancelled by a `concurrency` group runs no steps, so its failure alarm never fires
Count on the next scheduled run, or a dispatch by hand, to pick up a pending run its `concurrency` group cancelled, never on an `if: failure() || cancelled()` step.

## A deploy commit on `gh-pages` is not yet a served page
Before telling anyone a Pages URL is live, fetch it and compare the bytes with the source: the deploy commit lands on `gh-pages` before the `pages-build-deployment` run publishes it, and until that run finishes the URL still answers 404.

## A Quarto website renders every Markdown file unless `project: render:` lists its pages
Set `render:` in `_quarto.yml` (`["*.qmd", "!comms/"]`, or the site's own pages): with none, a Quarto website renders every `.md` in the repo, `CLAUDE.md` and `comms/` included, so one file Quarto cannot read fails every publish and one it can is published.

## `gh run list --commit` needs the full SHA, and `--workflow` cannot name the Pages run
Key a CI waiter on `gh run list --commit "$(git rev-parse <ref>)"` and pick a run by name in `--jq`: a short SHA returns an empty list with exit 0, and `--workflow` cannot name the Pages run.

# Code Check Conventions — Infrastructure
Checks for repos that provision or run infrastructure.

*Index only: each rule's heading and first sentence. The full text is soul's `conventions/code-check-infra.md`; read it before writing or reviewing code in its area. `/code-check` loads it in full.*

## Cloud-Init (YAML)

### ASCII
- Must be pure ASCII — em dashes, curly quotes, arrows cause silent parse failure

### YAML flow-mapping in runcmd
- Any runcmd item containing both `{` and `:` is at risk of being parsed as a YAML flow-mapping (dict), not a literal string.

### State
- `cloud-init clean` causes full re-provisioning on next boot — almost never what you want before snapshot

### Template Variables
- Secrets rendered via `templatefile()` are readable at `169.254.169.254` metadata endpoint

### Repo + key install ordering
- `apt-key adv --keyserver` is deprecated on Ubuntu 24.04 noble — silently fails AND APT ignores resulting keyring.

### Cloud-init users vs DO SSH key injection
- DO injects `ssh_key_ids` only into `/root/.ssh/authorized_keys` (cloud-init's `cc_ssh` module).

### A system service never reads `/etc/environment` unless it sets `PAMName=`
Load it with `EnvironmentFile=/etc/environment`; a run over ssh gets it through PAM, so it cannot show the gap.

## OpenTofu / Terraform

### State
- Parsing `tofu state show` text output is fragile — use `tofu output` instead

### Duplicate module blocks across envs double-track global resources
- A module instantiated in two env dirs (`env/prod` and `env/dev`) can track account-global resources (IAM users, roles) in BOTH local states.

### Destructive Operations
- Validate resource IDs before destroy: `[ -n "$ID" ] || exit 1`

### "Has been deleted" in plan output is not authoritative — verify against the cloud API first
- The AWS provider (5.x, some 6.x) can read a transient error (false 404, regional-endpoint hiccup) as "resource deleted outside of OpenTofu."

### A plan run where the local state is absent proposes creating everything, and exits 0
Before trusting a plan for a local-state env, confirm the state file exists on this machine (`ls terraform.tfstate`).

### A filesystem grep in an IaC repo reads local state, and state holds secrets in plaintext
Search an OpenTofu repo with `git grep`, never a plain `grep -r`, and say so in any subagent's brief.

### Check IaC ownership before CLI-mutating cloud config
- Before changing bucket policies, lifecycle rules, IAM policies, etc. with the aws CLI, grep the Terraform modules for the resource.

### `aws s3 sync` has no rename detection — a prefix rename is a delete plus a full re-upload
`sync` compares keys, not content.

### `aws_s3_bucket_lifecycle_configuration` diffs its `rule` blocks by position
Add a lifecycle rule after every existing one: its `rule` blocks are a list, so a rule inserted ahead of others re-IDs every rule after it in the plan.

### `tofu init` reads the selected workspace's state
Run `init` with `TF_WORKSPACE` naming an existing workspace the identity may read: in `default`, an identity scoped to named workspaces fails.

## DigitalOcean

### Snapshot disk-size constraint
- DO snapshots include the source droplet's disk size.

### Reserved IP detach behavior
- Targeted destroy (`tofu destroy -target=module.droplet -target=...assignment...`) preserves the reserved IP at $4/mo.

### Reserved IP assignment race
- DO returns 422 "Droplet already has a pending event" when reserved IP assignment fires immediately after droplet+firewall creation.

### SSH keys apply at droplet creation only — guard the ForceNew edit
- DO injects `ssh_key_ids` into `/root/.ssh/authorized_keys` **once, at first boot** (cloud-init's `cc_ssh`) and never revisits the list.

### A rotated credential written to the wrong lookup key fails as if it were invalid
- Tools that support **named contexts/profiles** read the credential for the *active* one, not the obvious top-level key.

### A rotation cadence longer than the credential's own maximum lifetime is not a cadence
- Check the ceiling the *provider* enforces before writing a policy interval.

## Docker / Postgres

### "The database is down" is usually the probe, not the server
Two ways to conclude a containerised Postgres is down when it is up, both authoritative-looking negatives that nothing contradicts.

### `env -u` before `Rscript` does not unset what `~/.Renviron` sets
Unset a credential inside R (`Sys.unsetenv()`), or pass `R_ENVIRON_USER=/dev/null` and unset the shell's export as well.

### A bare `docker compose up -d` starts one-shot job services too
A compose project routinely mixes long-running services with **job** containers (`loader`, `migrate`, `seed`, `init`) meant to be run as `docker compose run --rm <job>`.

### Compose `!reset` discards the value written after it, so a service can silently lose its volume
Write `!override` to replace a list from the base file, and check that `docker compose config` shows the service's volume before trusting an override.

### `docker compose run` ignores `container_name`
Stop or exec a one-off container with `run --name <n>` or by the `com.docker.compose.project` and `.service` labels, never by its service's `container_name`.

### Postgis init time
- `imresamu/postgis` (and similar postgis images) on first cold start (empty data volume) take **5-12 min** to install all extensions.

### Tuning vs host RAM
- fresh's `docker/docker-compose.yml` defaults are tuned for a 128 GB host (`shared_buffers=32GB`, `shm_size=36gb`).

### `search_path` is data, not config
- `ALTER DATABASE <db> SET search_path TO ...` is a database-level setting **stored in the postgres data dir**.

### `pkill <R/Python/etc. client>` does NOT cancel its Postgres query
- Killing the client (R, Python, psql) closes its connection.

### Set `statement_timeout` + `lock_timeout` on long DB ops
- Any long-running DB op from an R/Python/etc. client should set both at session start.

### Function-as-join-predicate: index visibility depends on inlineability
- `JOIN b ON some_function(a.cols, b.cols)` — Postgres can only use the underlying indexes if `some_function` is `LANGUAGE sql` (inlineable).

### A SQL function test that cannot fail: pruned columns and a function in `FROM`
Select the column whose computation a test is about, and wrap a check on a set-returning function in a scalar subquery.

### Joining on a per-tenant key (e.g. `id_segment` per-WSG) against a multi-tenant table is cartesian
- `id_segment` in link's persist schema is unique *within* a WSG, not globally (link#203).

### View vs. real table changes the planner's join direction
- A `CREATE VIEW v AS SELECT * FROM big_table WHERE … ` carries no row-count statistics.

### Two-statement DELETE/INSERT into a persist table is not atomic
- A "DELETE WHERE wsg='X'; INSERT …" pair into a persist table from a script: if the INSERT fails (e.g. a duplicate key), the DELETE already ran → **data loss for that WSG**.

### `COPY ... HEADER` skips the first line unread, so a reordered CSV loads into the wrong columns
Load a CSV with `COPY ... (format csv, header match)`, which refuses a header that does not name the table's columns in order.

### Benchmark Postgres with a SELECT on an idle server, settings interleaved
Consume rows under one aggregate, check `pg_stat_activity` first, and run settings A B B A with a control.

### Decide on the server what a `drop … cascade` takes, and resolve each dependent's schema per catalog
Count a schema's outside dependents in the drop's own transaction, resolving each one that `pg_identify_object()` leaves without a schema through its owner.

### A killed `docker exec` client leaves the process running in the container
Have the shell inside the container write the status to a file, and read that.

## Tailscale

### ACL "users" semantics
- Tailscale SSH ACL `"users": ["autogroup:nonroot"]` for `tag:compute` blocks `ssh root@<node>` over the tailnet.

### Reusable + ephemeral auth keys
- Ephemeral compute droplets need both flags on the auth key: **Reusable** (works across destroy/recreate) + **Ephemeral** (entries auto-clean when offline >5 min).

### S3 does not normalise `..` in a key, so a "parent" path uploads to a literal one
An S3 key is an opaque string.

### An IAM Deny on an object ARN leaves `s3:ListBucket` allowed, so the key names still list
Restrict listing in the Allow, not with a Deny.

# Code Check — Python
Traps in Python: the interpreter, pytest, the HTTP stack under pystac, and MkDocs.

*Index only: each rule's heading and first sentence. The full text is soul's `conventions/code-check-python.md`; read it before writing or reviewing code in its area. `/code-check` loads it in full.*

### A script named after a stdlib module shadows that module when run by path
Name a script so it cannot collide with the standard library (`enum_sites.py`, not `enum.py`).

### Proxy variables do not take a pystac test offline: block at the socket
To make Python tests network-proof, patch the socket layer to refuse every non-loopback lookup and connection, in `pytest_configure`, and clear the proxy variables with `NO_PROXY=*`.

### A conftest guard covers only the invocations that load it
Put a session-wide guard in the repository's root `conftest.py`, and pin it by behaviour in a child process.

### `mkdocs build --strict -q` passes a dead link
Run `mkdocs build --strict` without `-q`, and set all seven `validation:` keys to `warn` in `mkdocs.yml`.

### `tempfile.mkstemp` then `os.replace` leaves the target at mode 0600
Set the temp file's mode before the rename: the target's own (`os.stat(path).st_mode & 0o7777`) when it exists, `0o666 & ~umask` when it does not.

### A line break inside an f-string's braces parses only on Python 3.12+
Parse or test a script under its declared `requires-python` floor (`uv run --python 3.11 --script …`).

### Drive LibreOffice over UNO as an `soffice` macro, not with its bundled Python
Put the script in the private profile's `user/Scripts/python/` and start it as a macro, since on macOS LibreOffice's bundled interpreter run directly is killed at once.

### `re.match` with `$` accepts a trailing newline
Validate a whole string with `re.fullmatch()`, and write `[0-9]` for an ASCII digit.

### A path recorded on Windows may not exist as written once copied
Resolve it part by part with trailing dots and spaces stripped, and accept a rootless `Users/`.

### `urllib.parse` normalises differently on different routes
Remove dot segments yourself (RFC 3986 §5.2.4) and merge by hand before comparing a path from a URL with a key: `urljoin`, `urlsplit`, `urldefrag` and `posixpath.normpath` each normalise more, on some routes only.

### `Path.glob()` matches hidden files, and `glob.glob()` does not
Skip names that start with a dot when you list inputs with `pathlib.Path.glob()` or `rglob()`: `*.tif` matches `.x.partial.tif` there, while the shell and `glob.glob()` leave it out.

# Code Check — R
Traps in R: the language and base/utils behaviour, package internals (`R CMD build`, `.Rbuildignore`, roxygen, lintr, `data-raw/`, testthat, pak), and the DBI/duckdb/arrow data layer.

*Index only: each rule's heading and first sentence. 51 rules no review has applied are left out; `/code-check` still lists them. The full text is soul's `conventions/code-check-r.md`; read it before writing or reviewing code in its area. `/code-check` loads it in full.*

### Read-back shape must match write-back shape
A script that reads a file and writes it **back to the same path** is idempotent only if the reader accepts what the writer produces.

### Moving prose into a code chunk hides it from tools that scan the document
- Tools that scan an R Markdown document for prose (citations, cross-references, spell-check, word counts) skip code chunks.

### `fs::dir_ls(glob = )` matches the FULL path, so a bare filename pattern matches nothing
Give `fs::dir_ls()` an anchored `regexp =`, never a `glob =`: a glob matches the whole path, with `[...]` classes escaped.

### A replacement function on an `xml_missing` node is a silent no-op
`xml2::xml_find_first()` returns an `xml_missing` object when nothing matches — not `NULL`, not an error.

### A URL handed to a reader goes through R's 60 s connection timeout
Download a large remote file to a `tempfile()` with httr2 or curl and read the copy, never `jsonlite::fromJSON(url)`, `readRDS(url(u))`, `read.csv(u)`.

### A raw-accept `gh::gh()` result is bytes, and a GraphQL failure arrives with HTTP 200
Read a raw-accept `gh::gh()` result with `rawToChar(unclass(x))`, and stop on non-NULL `$errors` after `gh::gh_gql()`.

### `on.exit()` at a script's top level never fires
- `on.exit()` registers a handler on the *current frame*.

### A `data-raw/` script must load the source tree, not the installed package
- `requireNamespace("pkg")` succeeds whenever **any** version is installed.

### Regenerated binaries churn git even when nothing changed
- Formats that embed a creation timestamp or other run-varying metadata produce a different file on every rebuild.

### Tests that silently do not run
`expect_snapshot()` **skips on CRAN**, and `testthat` treats a non-interactive run as CRAN by default.

### testthat counts an uncaught error under `error`, not `failed`
Count `r$failed > 0 | r$error` over `r <- as.data.frame(testthat::test_file(f))`, never `failed` alone, and skips from `ProgressReporter`'s `n_skip`.

### A `skip_if_not()` skips only its own `test_that()` block
Before blaming a failure, or its absence, on a skip, find the `test_that()` block the skip sits in.

### pak Behavior
- pak stops on first unresolvable package — all subsequent packages are skipped

### Reproducibility
- Branch pins (`pkg@branch`) are not reproducible — document why used; the fuller pin policy (no suffix by default, never a bare SHA) is under "Two repos pinning the same remote" below

### A duplicate knitr chunk label fails the build, and reading the diff will not find it
Chunk labels must be unique **within a document**.

### `R CMD build` ships every top-level directory not in `.Rbuildignore`
- Internal coordination directories (`comms/`, `research/`, `planning/`, `dev/`) land in the tarball and so in the library of anyone installing from GitHub.

### `R CMD build` ships the `.git` FILE when you build from a worktree
A package built from a `git worktree` ships `.git` (a file holding an absolute path); list `^\.git$` in `.Rbuildignore`.

### Shiny serves a dependency's whole `src`
Give an `htmlDependency` a `src` holding only its files: Shiny ignores `all_files`.

### Base name shadowing in formal args
- Avoid `names`, `length`, `data`, `c`, `t`, `T`, `F`, etc. as formal argument names.

### Cross-function consistency for label/string normalization
- When two functions in a package both decide whether a string is a "system value" (or any normalized form), they MUST use the same comparison.

### `$` on a list partial-matches, so a longer sibling key answers for a missing one
- `x$foo` on a list returns `x$foo_bar` when `foo` is absent and `foo_bar` is the only key with that prefix.

### `modifyList()` can ignore an unnamed or empty list
Set whole named fields, `x[names(val)] <- val`, with every element of `val` named.

### A database driver's value is not a base R type — and it fails twice
A column fetched through DBI does not arrive as the base type its SQL type suggests.

### A value compared as `::text` in SQL has PostgreSQL's spelling, not R's
Write native types from R and cast once in SQL.

### arrow in R: grouped slice needs the duckdb bridge, and `col_select` is tidy-evaluated
- arrow's dplyr backend errors on grouped `slice_max`/`slice_min` (`arrow_not_supported("Slicing grouped data")`).

### as.POSIXct on a Date pins UTC midnight; on a character it uses the machine zone
Construct instants explicitly, passing `tz =` at parse time.

### as.POSIXct on character infers ONE format for the whole vector
- `as.POSIXct(x)` on a character vector picks one format, the first that parses **every** element, and `strptime` **ignores trailing characters**.

### `nzchar(NA)` is TRUE — non-empty checks silently pass NA
- `nzchar(NA)` returns `TRUE`, so the natural "is this cell filled in" test — `all(nzchar(trimws(x)))` — waves through a column full of `NA`.

### `paste()` with a zero-length argument returns length ONE, not zero
`paste0("x", character(0))` is `"x"`, so a key built per element gains a phantom member for an empty vector; guard that case.

### `strsplit()` drops a trailing empty field, so a trailing separator vanishes
Leading empties survive and trailing ones do not, which is what makes it hard to reason about from memory.

### `identical()` on two reader results tests the reader, not the file
Compare the file itself (`tools::md5sum()`) to show it was not modified, never two reader results.

### Under `R CMD check`, tests run from a temp dir against the INSTALLED package
Three shapes, all green under `devtools::test()` and broken under `R CMD check`, the direction that costs the most time.

### CSV whitespace: `trim_ws` and `strip.white` do not do what the name suggests
- `readr::read_csv()` defaults to **`trim_ws = TRUE`** and silently strips leading and trailing whitespace.

### readr crashes R on a byte its declared encoding does not define
Before a `readr` read with a single-byte `locale(encoding = )`, refuse a file holding a byte it leaves undefined.

### `sort()` and `order()` collate by `LC_COLLATE`, so a canonical form is locale-dependent
Sort with `method = "radix"` wherever the order builds a canonical string.

### A library call that dispatches on a global option is not a pure function
A function whose *units* or *algorithm* a session-wide setting chooses behaves differently by what the caller did before reaching it.

### Two repos pinning the same remote at different tags is an unsolvable install
`Remotes:` pins are per-repo, but resolution is global.

### `file(open = "wb", encoding = )` does not re-encode on write
The `encoding` argument to `file()` governs how bytes coming *in* are interpreted.

### Never name a durable artifact by a hash the library reserves the right to change
`rlang::hash()` carries **no cross-version stability guarantee**, and rlang says so in its own NEWS for 1.3.0:

### Two renders of one Rmd at the same time swap their text, because both write `<name>.knit.md`
Render one Rmd's outputs one at a time, or give each `rmarkdown::render()` its own `intermediates_dir`: runs that overlap share `<name>.knit.md` beside the source, and each page can carry another run's text with exit 0.

### chromote waits on a private event loop, and a throw inside a paged.js hook hangs `chrome_print()`
Serve a page chromote must load from a separate process, and never `throw` inside a paged.js hook.

### `pagedown::chrome_print()` in a test leaves Chrome's scratch directories in `$TMPDIR`
Run it under `withr::with_envvar(c(TMPDIR = tempdir()))`: on Linux R CMD check reports the leftover `com.google.Chrome.*` directories.

### `kable()` with no `format` writes a pipe table, and `kable_styling()` rebuilds it without `table.attr`
Pass `format = "html"` to `knitr::kable()` when its `table.attr` must survive `kableExtra::kable_styling()`, and leave `label` at its default.

### `stats::aggregate()` has three separate silent behaviours, and each fails in a different direction
All three measured on R 4.5, all three met inside one 800-line script (drift#67).

### A design matrix does not hold everything a formula says
Refuse an `offset()` or `|` your design matrix loses (`attr(terms(f), "offset")`, `all.names(f)`), and say what `predict()` re-evaluates.

### `deparse(body(f))` excludes formal defaults, so a body scan cannot see a default
A guard that scans function bodies for a forbidden literal is blind to that literal in a **signature**.

### `deparse()` re-encodes non-ASCII, so it answers about itself rather than the file
Scan R source for non-ASCII with `tools:::.check_package_ASCII_code()`, as `R CMD check` does, never `parse()` and `deparse()`.

### `chk::chk_whole_number()` passes `Inf` and near-whole doubles
Round the value after `chk::chk_whole_number()`, before arithmetic, and refuse non-finite values separately.

### `tryCatch(warning = )` DISCARDS the value the expression produced
A `warning =` handler is not a filter: it replaces the whole expression.

### `match()` treats NA as a matchable VALUE, so two unknowns join to each other
`match(NA, c("1", NA))` is **2**.

### `expect_false(identical(x, y))` cannot fail when the two are different types
`identical()` is type-strict, so it is already `FALSE` for any pair that differs in storage mode.

### `tolerance` in testthat is RELATIVE, so it pins a published figure far more loosely than it looks
`expect_equal(x, 12.529, tolerance = 2e-2)` accepts anything within **two percent**.

### `cli` reads `{.name}` as a STYLE, not a variable, and a fold can swallow an interpolation
A `cli` message can lose a value or run code.

### `[[` on a named ATOMIC vector with an absent key is an error, not `NULL`
A list returns `NULL` for a missing `[[` key.

### `data.frame()` recycles a scalar against a zero-length column
It does not yield a 0-row frame — it raises, because a length-1 column and a length-0 column cannot be recycled together:

### `\<` and `\>` are word boundaries in R's default regex, not escaped `<` and `>`
Leave `<` and `>` unescaped when you build a pattern from data.

### Long non-ASCII text makes base R extraction crawl
Use stringr or stringi, not `gregexpr(perl = TRUE)`, `regmatches()` or `substring()`.

### `tempfile()` lives in the session tempdir, so a path printed in an error names a file R is about to delete
R removes its session `tempdir()` on exit, including after `stop()`.

### testthat's failure snapshots land in `tests/` and ride in on `git add -A`
testthat 3e writes `tests/testthat/_problems/*.R` and `tests/testthat/testthat-problems.rds` when tests fail.

### Postgres row order is never fixed unless the query fixes it, so a pick, a float sum and a presence check can each depend on it
End every `ORDER BY` on a unique key.

### A CTE used once can re-run for every outer row
Time a slow statement's parts alone, and write `AS MATERIALIZED` where they take seconds and the whole takes hours.

### `sprintf("%g", x)` writes `Inf` and `NA` into SQL as bare words, which Postgres reads as column names
A numeric formatter such as `sprintf("%.10g", x)` has no SQL form for non-finite values.

### Verify a float-formatting fix in its consumer, not through `as.numeric()`
Compare where the literal is parsed, or compare IEEE 754 bytes, never through `as.numeric()`.

### An `information_schema` lookup by the literal table name misses what Postgres resolves
`WHERE table_schema = 's' AND table_name = 'T'` compares the text you passed.

### Rscript reads a script as it runs, so never edit a script while a run of it is in flight
Run a copy of the script for anything long-running, or leave the file alone until the run exits.

### A `pkg::` call in a test passes `devtools::test()` and fails `R CMD check` if `pkg` is undeclared
List every package a test reaches with `::` in `DESCRIPTION`.

### `earthdatalogin`'s search and download calls overwrite the netrc when they find no Earthdata entry
Search NASA's CMR and download with `curl` given the netrc, or check `earthdatalogin:::has_edl_netrc()` first.

### `bind_rows()` of all-`NULL` is a 0 x 0 tibble, and a typed template must take its types from the rows' source
Bind per-group results under a zero-row template so an all-dropped result keeps its columns.

### `system2(stdout = TRUE)` warns on a non-zero exit instead of raising, so a `tryCatch(error =)` around it never fires
Read the exit status off the result: `st <- attr(out, "status")`, `NULL` on success (exit 127 raises an error instead).

### `c(name = x)` keeps `x`'s own name, so a value from a named vector becomes `name.X`
Strip the name before you label it: `c(axis = unname(v[1]))` or `c(axis = v[[1]])`.

### `read.delim()` quotes by default, so a `"` in a field silently swallows rows
Read a TSV you wrote unquoted with `quote = "", na.strings = character(), comment.char = "", fill = FALSE`.

### duckdb in R: the query that autoloads `icu` binds unreliably, so `LOAD icu` before it
Run `LOAD icu` on the connection before any query that needs it, or use a function that needs no extension.

### duckdb refuses a parent delete in the transaction that deleted its children
Delete rows a foreign key still points at as separate autocommit statements, children first, never in one `DBI::dbWithTransaction()`.

### `utils::URLencode()` returns its input unchanged once it holds any `%xx`
Encode a URL's raw-unsafe characters with an encoder of your own: `URLencode()` does nothing to a partly encoded string.

### `curl`'s `timeout` handle option drops the fraction of a second
Pass `timeout_ms = round(seconds * 1000)` to `curl::new_handle()`, not `timeout = seconds`, when the limit can be fractional.

### A `function(...)` mock hides arguments the real callee no longer accepts
Assert a `function(...)` mock's argument names against the real callee's `formals()`.

### `load_all()` refuses an installed dependency below the `Imports:` floor, so measure old-against-new from a frozen worktree
Run the old-dependency side of a before/after comparison from a `git worktree` of the pre-bump commit.

### `fs::file_move()` onto an existing directory nests the source inside it
Move a directory into place with `base::file.rename()` and check its return value, FALSE for a non-empty directory, a symlink or a file target.

### `normalizePath()` renames through a symlink and returns a missing path as it was
Make a path absolute with `file.path(normalizePath(dirname(x), mustWork = TRUE), basename(x))`, which keeps its name.

### `cffr::cff_create()` writes a CRAN DOI for any package that shares a name with a CRAN package
Drop the generated DOI (`x$doi <- NULL`) unless it is your own, and supply your own through `keys = list(doi = ...)`.

### `load_all()` runs every `.R` file at the top of a package's `data/` as a data script
Keep helper and ad hoc scripts out of `data/`: `load_all()` sources any `data/*.R` it finds there as package data.

### `ifelse()` with an all-NA test returns a logical vector, whatever `yes` and `no` are
Resolve NA before an `ifelse()` whose result must keep a type (`!is.na(x) & x`), or use `dplyr::if_else(..., missing = )`.

### `officer::body_replace_all_text()` misses a phrase that spans Word runs
Replace whole paragraphs, not phrases inside them.

### Fill an xlsx template through its sheet XML, not openxlsx's `saveWorkbook()`
Write the input cells into the sheet XML with xml2 and re-zip, so only the parts you edit change.

### Copy a live SQLite database with its `-wal`
Keep the pair only if both files' mtime and size held across the copy.

### jsonlite writes an empty name as the element's position
Write a JSON object with an empty key as text, not through `toJSON()`.

### Probing a TMB objective can break `vcov()` on the fit
Compute `vcov()` and `SE()` before probing a TMB objective, or save and restore `env$last.par.best` and `env$value.best`.

### Numeric routines that err at their edge, and `round()`
`besselI(x, nu, expon.scaled = TRUE)` returns 0 with no warning for large `x`.

### knitr and pandoc rewrite a caption: `fig.cap` is evaluated late, and `alt` copies it
Set `fig.alt` from a call, not from the caption's value.

### A test from n random resamples cannot report a p below 1/n, so a 0 is not "< 0.001"
Print a resampling p of 0 from n draws as `< 1/n`, or compute it as `(r + 1) / (n + 1)`, where r counts the draws at least as extreme as the data.

### `lme4::glmer()`'s default likelihood can be badly wrong when groups differ a lot and hold few rows
Refit a mixed count or binary model at `nAGQ = 25` before reading its AIC or slopes.

# Code Check — Shell
Tool-level traps in bash, sed, git and `gh`, and in the host toolchain those commands depend on.

*Index only: each rule's heading and first sentence. 28 rules no review has applied are left out; `/code-check` still lists them. The full text is soul's `conventions/code-check-shell.md`; read it before writing or reviewing code in its area. `/code-check` loads it in full.*

### Reading a file line-by-line drops the last line without a trailing newline
- `while IFS= read -r line; do ...; done < file` skips a final line that has no newline after it.

### Two bash 3.2 traps under `set -u`
Two traps: an empty array, and `BASH_SOURCE` after an imported function.

### Quoting
- Variables in double-quoted strings containing single quotes break if value has `'`

### A heredoc whose body contains its own delimiter ends early, and the rest runs as shell
Give an outer heredoc a delimiter its body cannot contain, or run the script from a file.

### Paths
- Hardcoded absolute paths (`/Users/<name>/...`) break for other users

### Diagnose env/PATH problems in the shell that actually runs, not the ambient one
- Get ground truth **before** forming any theory: `env -i HOME=$HOME TERM=$TERM bash -lc 'echo $PATH | tr ":" "\n" | nl'`.

### Parallel writers sharing one output file interleave mid-record
- `xargs -P N ... >> shared_file` (or any fan-out appending to one path) is safe only while each record fits in one `write()`.

### `mktemp` template needs enough X's, and a failed `mktemp` leaves an empty var
- BSD/macOS `mktemp -d -t <name>` requires the template to contain at least 3 `X`s (`XXXXXX` is the safe default).

### A `curl` in a parallel fan-out needs `--max-time`
- Without it, one hung connection pins a worker slot indefinitely.

### BSD vs GNU sed/grep portability (macOS hits this constantly)
- macOS ships BSD `sed`/`grep`.

### On this Mac `stat` and `date` are GNU, so the same flag letter means something else
Prefer a flavour-free form (`find -newermt`, `python3`), or call the binary by absolute path.

### `gh` CLI
- **`gh pr create` resolves branch from CWD, not `--repo`**.

### A destructive setup and its undo must not share one timeout-able command
Never chain a destructive setup and its undo (`git stash && slow && git stash pop`) in one timeout-able command.

### `git checkout <path>` restores from the index, not from HEAD
After a `git add`, `git checkout <path>` reinstates the broken *staged* copy, so the "fix" reproduces the failure.

### Git plumbing calls whose default answers a different question
Pass the flag that names the question you mean.

### A value validated with one numeric grammar and consumed with another
Normalise a numeric string once (digits only and at most 9 of them, then `x=$((10#$x))`, then a bounded range).

### A `pgrep -f` waiter matches a waiter's command line, so it never exits
Wait on a PID with `while ps -p "$PID" >/dev/null 2>&1; do sleep 30; done`, never `pgrep -f "job"`.

### `timeout` is GNU coreutils — a portable deadline
An assertion around something that might hang can only pass or hang, never fail (`code-check.md`, "Restore the bug and prove the guard fires").

### `aws s3 cp` cannot tell a missing key from a missing bucket
Probe `s3api head-bucket` then `head-object`: only a 404 from a reachable bucket means absent, and a 403 is permissions.

### An S3 multipart ETag depends on the uploader's part size, so try every size that gives its part count
Verify an upload by comparing each object's ETag with its file, trying every part size that gives its part count.

### A verification command can be shadowed by a shell function or alias
- The shell loads the user's profile, so `diff`, `grep`, `ls` and `cat` may be wrappers, not the binary you assume.

### `pwd` keeps typed case; key on `env pwd -P`
Key on `env pwd -P`.

### A second `trap … EXIT` replaces the first
`trap` registers **one** handler per signal.

### A `git filter-repo` seed carries the source repo's tags, and a path sed misses the language's path constructor
Two traps from seeding one repo out of another's history (2026-09-02), both silent.

### `git check-ignore -v` prints the matching pattern, and its exit status is not a per-file verdict
`-v` reports the **last matching pattern**, negations included.

### Assert capabilities, not versions — a tool upgrade can remove one silently
A tool upgrade across the fleet can remove a capability without reporting failure.

### An Excel save driven by AppleScript can report success while the file keeps the old version
Read the saved file back from disk (readxl or openpyxl) before every commit, never the save's return.

### An amd64-only image needs `--platform`, and it works on your machine because it is cached
Pass `--platform` to `docker run` for an amd64-only image.

### `grep -c` prints the count AND exits 1 when it is zero
Write `n=$(grep -c …) || n=0`, never `|| echo 0` inside the substitution.

### A failed `git fetch` leaves the comparison you make next reading stale refs
`git fetch` and the check that follows it are two commands, and nothing links them.

### macOS `/usr/bin/awk` aborts when a regex meets a byte slice that cuts a multibyte character
Test a `substr()` slice with `==`, never with `~`, `match()` or `sub()`.

### macOS `sed` dies on an invalid byte, and GNU sed misparses it
Parse logs with `LC_ALL=C sed`: invalid UTF-8 exits 1 on macOS and misparses silently with GNU sed.

### A variable in a sed replacement is parsed, so its `\` and `&` are not literal
Never interpolate data into the replacement half of `sed "s#…#$var#"`: sed reads `\(` as `(` and `&` as the whole match.

### A failed `cd` lets every later command run in the directory you were already in
Write `cd "$D" || exit 1` (or `cd "$D" && …`), never `cd "$D"; …`.

### A skill's bash blocks run as separate calls, and its `$` + digits are replaced by its arguments
Open every block after the first with guards.

### An apostrophe in a `${VAR:?message}` inside double quotes is an unterminated quote
Keep apostrophes out of the message of a `"${VAR:?…}"` guard.

### An apostrophe in a comment inside a single-quoted program closes the program
Keep apostrophes out of comments inside an `awk '…'`, `sed '…'` or `python3 -c '…'` program in a script.

### A `git push` can land and still report failure, so confirm the ref rather than the exit code
After a rejected push, read the remote ref first: `git fetch -q origin && git merge-base --is-ancestor HEAD origin/<branch>`.

### Over Tailscale SSH to a Mac, `ssh` exits 0 whatever the remote command returned
Test what `ssh <mac-host> cmd` prints over Tailscale SSH, never its exit status.

### awk `==` compares version strings as numbers, so `1.1` matches `1.10`
Compare a field to a version as strings, `($i "") == (v "")`.

### `gh api` prints an HTTP error's body on stdout and exits 1, ignoring `--jq`
Branch on `gh api`'s exit status before reading its output.

### Put cleanup on the EXIT trap, not RETURN: a shell killed by a signal never runs RETURN
Clean up temp files and worktrees in one EXIT handler that reads globals.

### `git worktree prune` deregisters every missing worktree in the repo, not only yours
Remove only your own registration: `git worktree remove --force "$wt"`, and on failure delete only its admin dir.

### `for x in $(cmd | grep … || true)` hides a failing `cmd`
Assign the command on its own line under `set -e` (`out=$(cmd)`), then filter `out` with `|| true`.

### A sed/awk range can run to EOF
Never pipe a `sed`/`awk` range extract into an interpreter.

### `a && b || c` runs `c` when any step before the `||` fails
Give each setup step its own `|| exit 1` and branch with `if`.

### An Actions `run:` step with no `shell:` has no `pipefail`
Set `defaults: run: shell: bash` on the job, since a Linux step with no `shell:` runs `bash -e {0}`.

### `git mv -k` on an untracked file exits 0 and moves nothing
Rename an untracked file with `mv` and a tracked one with `git mv` without `-k`, then check the new path exists.

### `pipefail` fails `cmd | head -N | grep -q` on SIGPIPE
Capture the output first (`out=$(cmd 2>&1)`) and test the variable, or run the probe without `pipefail`.

### A list read page by page repeats an item when the list grows between pages
Drop repeats (`awk '!seen[$1]++'`) before anything counts the list or refuses a repeat.

### An `ssh` inside a remote command whose script arrives on stdin reads that script
Pass `-n` to every `ssh` that runs before `bash -s` in a remote command, or the inner `ssh` takes the piped script.

# Code Check — Spatial
terra, sf, bcdata, GDAL/OGR CLIs.

*Index only: each rule's heading and first sentence. The full text is soul's `conventions/code-check-spatial.md`; read it before writing or reviewing code in its area. `/code-check` loads it in full.*

### Negative coordinates get parsed as CLI options — every BC bbox hits this
- BC longitudes are all negative, so `--bounds -124.73 49.485 -124.595 49.565` fails with `Error: No such option: -1`.

### bcdata: an empty result raises AttributeError, it does not return an empty collection
- A bbox query matching nothing exits non-zero with an `AttributeError` from geopandas about an unset geometry column.

### bcdata: `filter()` translates the calls inside it, so build strings, value lists and transforms before the query
Compute any query string, value list or transformed geometry into a variable before `bcdata::filter()`, or wrap the call in `local()`.

### terra: operator dispatch and edge cases in package code
- **SpatRaster `%in%` is not dispatched when terra is *imported* (only when *attached*).**

### A classed abort raised while computing an argument to a terra S4 generic loses its class
Compute an argument whose evaluation can abort before calling the terra generic: `pre <- f(); post <- g(); terra::cover(pre, post)`, never `terra::cover(f(), g())`.

### terra: `extract()` returns no row for ground beyond the raster, and counts cells by centre
- Two traps in one call, and both make a partial result look complete.

### A `...` constructor may discard trailing arguments based on the class of the first one
- A constructor that takes `...` is free to branch on **what its first argument is** and build the result from that alone.

### terra: `mask()` is `touches = TRUE`, so two "clip to the polygon" routines disagree by a cell ring
Swapping one polygon clip for another looks like a refactor and is a **methodology change**.

### terra: `sources()` on a derived raster is `""` or a random temp path, never the input
- A raster that came out of `crop()`, `project()`, `mask()`, or arithmetic is **derived**, so it has no source file.

### `sf::st_as_binary()` returns a LIST of raw vectors, so `is.raw()` on it is FALSE
The obvious way to feed WKB into a canonicalizer is a `is.raw(x)` branch that hex-encodes it.

### Canonicalize geometry before hashing it — ring order and orientation are not fixed by topology
`code-check.md`'s cache-key row prescribes hashing WKB (`sf::st_as_binary(sf::st_geometry(x), endian = "little")`) rather than the sfc object.

### sf: `st_join(largest = TRUE)` ignores the join predicate
`st_join(largest = TRUE)` matches by intersection area whatever `join =` says, and drops zero-area geometries, so point and line overlays cannot use it.

### A point on a polygon edge can test outside on arm64 and inside on amd64
Where a point can lie on an edge, use `ST_DWithin(p, geom, 0)` and break ties explicitly: `ST_Intersects` and `ST_Covers` differed between arm64 and amd64.

### sf: name validation must account for the geometry column
- The active geometry column is a named entry in `names(x)`, but its name is **not fixed**.

### sf: `st_intersection()` / `st_difference()` return a GEOMETRYCOLLECTION that QGIS will not draw
- Intersecting or differencing two polygon layers yields a `GEOMETRYCOLLECTION` wherever the inputs *also* touch along a line or at a point.

### sf: reproject the polygon to get a lat/lon bbox, never transform the projected bbox corners
- To hand a geographic (EPSG:4326) bounding box to a bbox-filtered query (WFS/OGC features, `?bbox=`), reproject the whole AOI **geometry** then take its bbox: `sf::st_bbox(sf::st_transform(aoi, 4326))`.

### An offset regex must be anchored to a time, or a date looks like a zone
- Refusing or stripping a trailing UTC offset with something like `[+-][0-9]{2}(:?[0-9]{2})?$` also matches the end of a plain ISO date.

### A reader that accepts a UTC offset may not be applying it
GDAL accepts a UTC offset in a GeoPackage `DATETIME` and silently drops it, returning wall-clock digits that are then read in the machine's zone, so one file gives a different instant on every machine.

### Ask the file about its field names, not R
`sf::st_read()` returns a data frame, and R makes column names syntactic on the way in.

### QGIS embeds a layer's style in the `.qgs`, so rewriting the `.qml` sidecar changes nothing
A `.qgs` carries each layer's style **inside** its `<maplayer>` node — the sidecar's children are copied in when the layer is declared.

### A QGIS value map's empty choice is a fixed GUID value; its `<NULL>` label is editable
When reading a value map's choices from a `.qml` or `.qgs`, drop QGIS's empty choice by its value, `{2839923C-8B7D-419E-B84B-CA2FE9B80EC7}`, not its editable `<NULL>` label.

### An XML comment written into a `.qgs` must not contain `--`, which xml2 writes and every reader refuses
Check comment text for `--` before `xml2::xml_comment()`: XML forbids it inside a comment, xml2 writes it without complaint, and QGIS then refuses the whole project with `Expected '>', but got '[a-zA-Z]'`, a message that names no comment.

### A GeoPackage is a SQLite database, and that leaks in three ways
Writing to one directly (a `layer_styles` row, an attribute fix) is a plain `INSERT` and needs no GDAL.

### The same leak reaches R and OGR SQL, and a GeoPackage's bytes are not its content
Edit a live GeoPackage through GDAL (`ogrinfo -sql`) rather than RSQLite, and assert row state rather than `dbExecute()`'s count, which includes trigger writes.

### Restoring a GeoPackage from a copy: refuse sidecars before the first read, delete them before the copy-back
A byte copy of the main file is a snapshot only when no `-journal`, `-wal` or `-shm` exists and the header is in rollback mode (bytes 18-19 = `01 01`).

### A coordinate stored as an attribute can disagree with the geometry it describes
A spatial layer that also carries `LATITUDE` / `LONGITUDE` columns has the same fact twice, and nothing keeps them consistent.

### GeoJSON in a projected CRS is silently non-portable
`sf::st_write()` and `ogr2ogr` will write GeoJSON from a projected object and emit a `crs` member naming it:

### `sf::st_perimeter()` needs lwgeom on projected data, and lwgeom is not a dependency of sf
An exported sf function whose body branches on `requireNamespace("lwgeom")` is an undeclared dependency.

### terra keeps a result in memory whenever it fits, so a per-class loop over a large grid accumulates full-grid rasters
`ifel()`, `focal()`, arithmetic and `rasterize()` return in-memory SpatRasters whenever the result fits under `memfrac` (60% of RAM by default).

### `geom_sf(data = NULL)` draws nothing, silently
A `NULL` `data` argument does not error and does not warn — the layer inherits the plot's data, which for `ggplot()` with no global data is empty, so it contributes a **zero-row layer**.

### terra: `app()` calls a vector-tolerant `fun` once per CELL, and reads a 5-column return on a 5-column raster as transposed
Two contracts inside `terra::app()` that read as the opposite of what they are, both measured on terra 1.9.34 (drift#9, 2026-09-05):

### terra: `levels<-` and `coltab<-` copy first; `set.cats()` mutates in place, setting or stripping
`terra::set.cats()` mutates the raster it is given whether it strips (`value = NULL`) or sets levels.

### terra `metags()`: the empty case is `NULL`, and the sidecar is half the artefact
Three measured facts about raster **container** metadata, all of which fail quietly (floodplains#83, 2026-09-05, terra 1.9.34 / GDAL 3.8.5).

### terra `metags<-` merges into the tags a raster already has, and its setters work only from 1.8-54
To replace a raster's dataset tags, clear them first (`metags(x) <- NULL`, only when there are any) and then set, and require `terra (>= 1.8-54)`.

### `ggmap`: a fixed `zoom` silently crops points off the basemap, and `calc_zoom()` does not fix it
`ggmap::get_map()` fetches ONE fixed-size image at whatever `zoom` it is given.

### terra: `zonal()` outside its six-function fast path materializes the WHOLE grid in R
`terra::zonal()` dispatches to C++ only when `fun` is one of `max`, `min`, `mean`, `sum`, `notNA`, `isNA`.

### sf: close a rotated ring by copying the first vertex, never by recomputing it
Rotating a polygon by multiplying its whole vertex matrix — `xy %*% rot` — looks exact, and for a ring built closed it is not.

### terra: `plot(type = "classes", levels =, col =)` maps colours by POSITION, per layer
A `levels`/`col` pair is not a value-to-colour mapping.

### terra: `wrap()` carries the tempfile basename in `varnames`, so a committed artifact churns
Set `varnames` and `longnames` before `wrap()` or writing a raster produced with `filename = tempfile()`, or its random basename makes a committed artifact churn.

### `terra::plot()` leaves the device in a state where a keyword-placed `legend()` draws nothing
`graphics::legend("topleft", …)` after a `terra::plot()` or `terra::plotRGB()` **silently draws nothing**.

### A name is not a key: `GNIS_NAME` matches features all over BC
`filter(GNIS_NAME == "Buck Creek")` returns every Buck Creek in the province.

### `sf::st_read()` on a KML drops `<SchemaData>`, silently
GDAL has two KML drivers and picks `KML` by default, which does not read the `<SchemaData>` block.

### GDAL applies `-srcnodata` and an alpha mask together, and the mask loses
Two ways of saying "these pixels are not data" reach `gdalwarp` independently, and giving it both is not an error — it is an instruction to do both.

### Check an alpha-masked raster by its mask flags, not its colorinterp
Assert that rasterio's `ds.mask_flag_enums` is `[per_dataset, alpha]` on every image band, as an absolute check.

### `parallel::mclapply()` over a remote raster aborts every fork on macOS, and the wrapper exits 0
GDAL's curl handles do not survive a fork.

### terra: `align()` defaults to `snap = "near"`, so the aligned window need not contain the input
`terra::align(e, r)` snaps each edge of `e` to the **nearest** cell boundary of `r`, which moves an edge *inward* as readily as outward.

### GDAL reserves 3,276 MB per process before reading a cell, and PSOCK workers outlive their master
Two independent reasons a parallel raster job uses far more memory than its data, both measured on a 64 GB machine (fly#58).

### `terra::distance(x, target = NA)` measures FROM the NA cells, so every data cell reads 0
Reaching for it to answer "how far is each data cell from the nearest nodata" gives the opposite.

### `summarise()` on a grouped `sf` returns an `sf`, and the geometry rides into your CSV
`dplyr::summarise()` dispatches to `summarise.sf` on an `sf` object.

### A raster's drawn footprint is its valid data, not its extent
Before comparing a rendered shape against a raster, get the raster's valid-data window, not its bbox.

### `sf::gdal_utils()` does not raise when GDAL cannot open the source
Test the result for `character(0)` or `NA` before parsing it.

### A shift measured on one grid is wrong when applied on another
Apply a displacement in the CRS it was measured in: transform the point there, add the shift, transform back.

### Writing KML: `<color>` is `aabbggrr`, and a remote icon href renders nothing offline
Do the hex swap in **one** helper and omit `<Icon><href>` entirely.

### `rio cogeo validate` exits 0 when the file is NOT a valid COG
It reports the verdict in text and returns success either way, so the exit status carries no information at all:

### `terra::rast()` on a SpatRaster returns an empty template, not a copy
Pass a SpatRaster through as is (`if (inherits(x, "SpatRaster")) x else terra::rast(x)`): `rast(x)` on one returns a template with the same geometry and **no values**.

### terra integer rasters: `rasterize(filename =)` writes the background as 0, and `project()` keeps NoData as data
Rasterise in memory and then `writeRaster(datatype = …)`, and cast an integer raster to float (`x * 1`) before `terra::project()`.

### GDAL's `average` warp across a rotated CRS weights the wrong pixels; average in the target CRS instead
To move class fractions or means from a fine grid onto a coarser grid in another CRS, resample nearest onto a grid aligned with the target and `fact` times finer, then `terra::aggregate(fact, mean)`.

### `terra::densify()` on lon/lat follows great circles, so a raster extent's parallel edges bow poleward
Pass `flat = TRUE` (with the interval in degrees) when densifying a lon/lat extent before projecting it.

### Planetary Computer STAC: a floodplain-scale read hits three limits a reach never does
Query a large AOI by its convex hull, re-sign items before each tile, and give `datetime` explicit times (`…T00:00:00Z/…T23:59:59Z`).

### gdalcubes records only a failed image OPEN; check `chunk_status`, and know what it misses
Read the `chunk_status` variable of every `write_ncdf()` output with ncdf4 and abort on any value but 0 or the int fill, and on the warning `could not be added to output` once the call returns.

### `gdalcubes::cube_view()` reads an aggregation or resampling it does not know as a default, with no error
Validate `aggregation` and `resampling` against sets measured by round-tripping each value through `cube_view()`, not against `?cube_view`.

### terra reads a multi-variable gdalcubes NetCDF with its variables in alphabetical order
Select layers by name after `terra::rast()` of a `gdalcubes::write_ncdf()` output, never by position.

### terra's COG writer emits a `.aux.json` sidecar when the raster carries a time
Strip `time` (and `units`, `varnames`, `longnames`, `metags`, `scoff`) before `writeRaster(filetype = "COG")`, or have the publisher move `<file>.aux.json` with the raster.

### `sf::st_read()` promotes a mixed POLYGON/MULTIPOLYGON layer to all-MULTIPOLYGON
Read with `promote_to_multi = FALSE` whenever a layer will be written back.

### `sf::st_make_valid()` rewrites geometry that was already valid
Run it on the invalid rows only (`!st_is_valid(x)`), or keep the original geometry and use the made-valid copy just for the computation.

### `st_union()` fails after `st_transform()` of a source mixing XY and XYZ rings
Drop Z with `sf::st_zm()` before any `st_union()` or `st_combine()` on data that may mix XY and XYZ rings and has been through `st_transform()`.

### terra: `unique()` and `freq()` on a factor return its labels, not its codes
Read a factor raster's codes from a copy with its levels stripped (`levels(y) <- NULL`), never from `terra::unique(x)[, 1]` or `terra::freq(x)$value`.

### A GDAL failure partway through `sf::st_read()` returns the rows read so far, with only a warning
Treat any warning during a read whose completeness matters as a failed read: wrap it in `withCallingHandlers(st_read(...), warning = function(w) stop(...))`, retry, then stop.

### `terra::project()` over a remote strip-organised TIFF issues a range request per strip, so download it first
Check `gdalinfo` for `Block=<width>x1` before reading a remote raster through `/vsicurl/`, and where it is strip-organised download the whole file to a tempfile and read that.

### LidarBC tiles can carry an undeclared nodata of -3.4e38, which a mean takes as data
Clamp a LidarBC DEM or DSM to plausible elevations before any aggregate: `terra::clamp(r, -100, 5000, values = FALSE)`.

### bcdata returns a column whose values are all missing as character, not numeric
Coerce every field you do arithmetic on (`as.numeric(v$PROJ_AGE_1)`) right after `bcdata::collect()`.

### The BC WFS caps an un-paged `GetFeature` at 10,000 features and still answers HTTP 200
Hold any raw WFS read to the server's own count.

### bcdata's error text does not carry a WFS failure's cause, so read it from the response
To tell a throttle from any other bcdata failure, record the status off the request itself (wrap `crul:::crul_fetch`), not from the message.

### sf and terra can link different GDALs, so a probe through one says nothing about the other
Check `sf::sf_extSoftVersion()[["GDAL"]]` and `terra::gdal()` before concluding that "GDAL" cannot read something.

### `arrow::write_parquet()` of a geoarrow table is not GeoParquet
Write GeoParquet with GDAL's Parquet driver (`ogr2ogr -f Parquet`), and check the file's schema metadata carries a `geo` key.

### `atan2(0, 0)` is 0, so two points at one place have a bearing of due north
Treat a zero-length step as having no heading: test the step length before taking its azimuth, and return `NA` rather than a bearing when it is 0.

### gdalwarp writes INTO an existing destination and keeps its grid
Delete the output before re-warping to the same path (`unlink(out)` before `sf::gdal_utils("warp", ...)`, or pass `-overwrite`).

### GDAL caches a failed `/vsicurl/` open, so an in-process retry sends no request
Before retrying a `/vsicurl/` read in the same process, set `CPL_VSIL_CURL_NON_CACHED` to the URL's prefix.

### THREDDS NCSS returns one time step unless the request says `temporal=all`
Add `&temporal=all` (or an explicit `time_start`/`time_end`) to every NetCDF Subset Service grid request.

### BC's water rights licence view repeats a row per licensee, so deduplicate before summing quantities
Keep one row per licence, purpose, point of diversion, `QUANTITY_FLAG` and units before summing `QUANTITY` from `WHSE_WATER_MANAGEMENT.WLS_WATER_RIGHTS_LICENCES_SV`.

### QGIS cannot draw Esri Wayback, and a Wayback release date is not a capture date
Fetch Wayback imagery with GDAL or curl into a local raster, choosing the release by its **capture** date (from the release's `metadataLayerUrl`), never by its release date.

### A VRT composites over a source's mask band, so overlapping chips must be clipped with nodata
Clip overlapping rasters bound for one VRT with a nodata value, not a mask band.

### Test HTTP range support by a 206, not by `Accept-Ranges`
Trust a `Range` GET's `206`, not a HEAD's `Accept-Ranges`, and refuse a `200` (the whole object).

### A label slice that ends exactly on a grid edge drops that edge when the stored coordinates drift
Pad a label slice by half a cell (`sel(latitude=slice(60.05, 47.95))`, not `slice(60, 48)`) and assert the cell count of the result before fetching anything.

### `terra::cells(r, lines, touches = FALSE)` gives each line's own cells, so a shared cell can belong to both
Take per-feature cell membership from `terra::cells(r, terra::vect(x), touches = FALSE)`, which returns `ID` and `cell` for exactly the cells `rasterize(touches = FALSE)` burns.

### A Freshwater Atlas main stem's downstream end lies on the receiving river's centreline, not at the confluence
Do not use the `DOWNSTREAM_ROUTE_MEASURE = 0` point of a tributary's main stem as its mouth on the ground.

### `terra::project()` given only a CRS lets GDAL and PROJ choose the grid and the datum step, and their choices move between versions
Pass `terra::project()` a template grid, and between east/north NAD83 CRSs a pinned `pipeline`, when a reprojection must reproduce.

### pystac `Collection.add_item()` rewrites the item's self href and fetches the root over the network
Re-set the item's self href after `add_item()`, and call `collection.set_root(collection)` once its self href is set.

### `pdist::pdist()` loses centimetres at projected coordinates
Subtract a local origin before `pdist::pdist()`: at BC Albers magnitudes it returns 0 for points up to 7 cm apart.

### FWA `upstream_route_measure` misses the next segment's start
Take a segment's top from the next segment's `downstream_route_measure`, and compare measures from different sources within 1 mm.

### FWA main flow is not edge type 1000 alone
Select main flow with `edge_type IN (1000, 1050, 1200, 1250, 1450)`, and test what the layer is for rather than that it is non-empty.

### FWA lookup area follows watershed codes, so side channels get the river's
Never take from `fwa_streams_watersheds_lut` the area of a side channel (edge type 1100, 1150, 1300 or 1350) or of a main-flow segment whose polygon's `localcode_ltree` sorts below its own, and check a mouth segment's polygon has its own `wscode_ltree`.

### A relation between FWA watershed codes is not a place
A placement derived from watershed codes needs an independent check before it is trusted: codes say which watersheds are related, not which polygon a segment touches.

### terra: `focal(na.rm = TRUE)` drops NA cells from the vote, so where you fill NA around a filter changes its output
Fill NA with the value you mean (`ifel(is.na(x), 0L, x)`) **before** a `focal()` majority or min/max filter, not after it, whenever those cells should count.

### `terra::plot()` and `plotRGB()` draw at most 500,000 cells, so a large raster's thin features break up
Pass `maxcell = terra::ncell(r)`, or draw with `rasterImage()` at one cell per device pixel, whenever a figure's point is a thin feature.

### lidR's `rasterize_terrain()` masks every cell beyond the points' hull by default, whatever `extrapolate` says
Pass `shape = "bbox"` (or a polygon) to `rasterize_terrain()` when the DTM must cover the whole window.

### A plain difference of two DEMs can hide a half-cell shift between them
Before calling two DEMs the same surface, regress their difference on the reference's gradient, or difference them at each half-cell shift.

### A nodata value written to PNG comes back from magick as alpha
Read a PNG that terra or GDAL wrote with `magick::image_convert(magick::image_read(f), matte = FALSE)`: their nodata becomes a tRNS chunk, which magick reads as alpha.

### An ogr2ogr load's column order depends on whether it was the database's first
Set a loaded table's column order and row number yourself when anything hashes its rows: the first load into a database puts the geometry last, every later one second, and `ogc_fid` follows arrival order.

### Headless Chrome's `--screenshot` captures a MapLibre map before it draws
Capture a mapgl or MapLibre page after a real wait (`chromote`, `Sys.sleep(15)`), never with Chrome's `--screenshot --virtual-time-budget`.

### tippecanoe stamps its command line into the file and tiles past an input it cannot open
Run tippecanoe in its own directory with relative names, set `-n` and `-N`, and check each input exists before the call.

### terra's `flowdir` is 0 at every pit, so fill depressions before accumulating flow
Fill depressions before `terra::terrain(v = "flowdir")`, then check that only outlets keep `flowdir == 0`: the DEM's edge and the cells beside missing ones.

### Read a GDAL `/vsizip/` path by GDAL's own split, never by a pattern of your own
Name the archive in `/vsizip/`, `/vsitar/`, `/vsi7z/` or `/vsirar/` paths by the first leading part that ends in that handler's own extension list and exists, read braces (`/vsizip/{./a.zap}/x.shp`), and treat a remainder starting with `vsi` as a chained handler, never a local file.

# Code Check Conventions
Structured checklist for reviewing diffs before commit.

*Index only: each rule's heading and first sentence. 4 rules no review has applied are left out; `/code-check` still lists them. The full text is soul's `conventions/code-check.md`; read it before writing or reviewing code in its area. `/code-check` loads it in full.*

## Mechanisms
Fourteen shapes that keep producing bugs.

### A guard that fails toward pass
A check decides whether to do something consequential — cut a tag, run a migration, report a sweep clean.

### A fixture that cannot reach the failure mode
Hand-picked fixtures test the cases you thought of.

### A proxy is not the property
A condition that stands in for the thing you actually want.

### Verification that reads its own output
A check whose reference was produced by the thing it checks cannot disagree with it.

### A guard's scope, escape hatches, and remedies
Every guard grows the things that silently disable it.

### A fix lands in one of two callers that share a harness
Two entry points over one library, two workflows over one action, two scripts sourcing one shell lib.

### Restore the bug and prove the guard fires
A test that stays green against the code it was written to reject is decoration, and reading it will not tell you.

### A shared working tree, and what generators leave in it
A working tree has one checked-out branch.

### A wrapper's exit is not the work
A wrapper reports its own exit.

### Zero-length, empty, and unset are three different things
`paste0(character(0), "x")` is `"x"` — one phantom row from an empty frame.

### The probe is broken before the world is
When an ad-hoc probe reports that long-shipped code is broken, the prior belongs on the probe.

### Written data outlives the fix
Changing the writer changes nothing already written.

### Serialization loses meaning silently
Set `na=` and `null=` explicitly on every writer.

### One fact derived twice
A count taken from one artifact and the things counted produced from another, with a guard comparing the two.

## Rules that stand alone
General, and not an instance of a mechanism above.

### Do not edit files a long test run is reading
- `devtools::test()` (and most runners) load each test file **when they reach it**, not at launch.

### Test the cold/create path of idempotent code, not just the warm no-op
- Idempotent provisioning has a **cold** path that creates and a **warm** path that finds the artifact present and skips.

### Do not write to an artifact a human is testing on
- Handing someone a deployed thing to test (a synced project, a staging database, a preview build) and then pushing changes into it makes two writers for one artifact.

### Percent-encode a URL at construction, not at consumption
- A URL built by string-concatenation from filenames inherits whatever those filenames contain.

### A preview flag is only safe if it previews
- `--dry-run`, `DRY=1`, `--plan` conventionally mean "show me what would happen".

### Bare `y`, `n`, `on`, `off`, `yes`, `no` are booleans in YAML 1.1
- The YAML 1.1 core schema resolves `y`, `Y`, `n`, `N`, `yes`, `no`, `on`, `off`, `true`, `false` (and their case variants) to **booleans**.

### Documentation Staleness
- Moving/renaming scripts: update CLAUDE.md, READMEs, usage comments

### An ordered dispatch makes severity ordering load-bearing, and nothing enforces it
A `CASE`, an `if/elif` chain, or any first-match dispatch that reports a *verdict* carries an unwritten invariant: every serious arm precedes every advisory one.

### A link to a repo-hosted artifact must be *tracked*, not merely present
When the published site **is** the repository (Pages serving `docs/`, or a `raw.githubusercontent.com` URL), "does this file exist" is the wrong predicate.

### An assertion that matches an interpolated value cannot see the claim around it
`expect_error(f(x), "some_column")` looks like it pins the guard.

### A pluralisation marker takes the quantity of whatever was substituted last
`cli`'s `{?a/b}` reads the most recent quantity in the string, and **any** substitution resets it, even a length-1 one the marker is not about.

## Security

### Process Visibility
- Secrets passed as command-line args are visible in `ps aux`

### Secrets in Committed Files
- `.tfvars` must be gitignored (contains tokens, passwords)

### Firewall Defaults
- `0.0.0.0/0` for SSH is world-open — document if intentional

### Credentials
- Passwords with special chars (`'`, `"`, `$`, `!`) break naive shell quoting

### Gitleaks pre-commit hook
Configuration patterns and false-positive handling for the `gitleaks` pre-commit hook:

### "Public bucket" ≠ listable: GetObject vs ListBucket
- A bucket policy granting only `s3:GetObject` on `bucket/*` makes exact-key fetches public but NOT listing.

## Spreadsheets and PDFs

### A `"<>"` criterion counts a formula's `""` as filled
Over a column of formulas, write "has a value" as `"?*"`, never `"<>"`: LibreOffice counts a formula returning `""` as non-empty under `"<>"`.

### Verify PDF links from the annotations, not the extracted text
`pdftotext` returns anchor text, not the href.

### Extracted PDF text carries corrupted glyphs, and a tolerant parser turns them into wrong numbers
Never strip non-digits to clean a number extracted from PDF text.

### Merge PDFs with `qpdf`, and check the merged file
Merge with `qpdf --empty --pages a.pdf b.pdf -- out.pdf`, not `pdfunite`, and run `qpdf --check` on the result.


# NGE Feature Workflow

For non-trivial issue-driven work, follow this checklist. Each step exists for a reason — skipping leads to rework, broken builds, and avoidable bugs that we've hit repeatedly.

## The Sequence

1. **Start with `/planning-init <N>`** — given an issue number, enters plan mode for codebase exploration, presents a phase breakdown for user approval, then scaffolds branch + PWF baseline with the approved phases. One command replaces the manual issue → explore → plan → branch → scaffold dance.
2. **Write robust tests first** — failing tests that reproduce the issue or document the new behavior. Tests are the contract; they fail until the work makes them pass.
3. **Name with intent** — functions, parameters, internal helpers carry the naming style of the package they live in. Look at existing exports as the guide; consistency over cleverness. For files rather than functions — shell scripts and operational R scripts under `scripts/` or `data-raw/` — the standard is the `noun_verb-detail` pattern in `newgraph.md`, noun first.
4. **Examples that run** — every exported function gets a runnable `@examples` block. Pkgdown renders them; CI executes them. An example that doesn't run is documentation rot.
5. **Code-check before it merges** — `/code-check` on the staged diff before each commit, or `/code-check branch` once over the branch before the PR ("When to Skip" below). Catches what tests miss: edge cases, hard-coded paths, unguarded variables, security issues.
6. **Atomic commits** — each commit bundles code change + checkbox flip in `task_plan.md`. The diff and the progress live in the same commit, a tick or review file with no code riding in the next one; `git log -- planning/` tells the full story.
7. **`/planning-archive` when complete** — moves PWF to `archive/YYYY-MM-issue-N-slug/`, creates a fresh `active/`. Then `/gh-pr-push` opens the PR; `/gh-pr-merge` handles the release bookkeeping.

## Where the checkpoints are not

Step 1's plan approval is the authorization for every step after it. Run steps 2–7
through to the **open PR** without stopping to report between phases — the merge in
step 7 is outside the mandate unless the instruction includes it; put the decisions that
genuinely change what gets built at the plan gate, batched, with a recommendation
first; report once when the PR is open. The rule, its boundary (before a plan
exists, a question wants an answer) and its exceptions are `agent-operations.md` §4.

## Re-read origin before you open the PR, not just before you cut the branch

Verifying local is current with origin (`code-check-shell.md`, "Before you *cut* a
branch") protects the branch point. It
says nothing about the build window, which is where a parallel session lands, and both
sessions' pre-flight checks pass.

Before opening a PR, and again before merging:

```bash
git fetch -q origin
git log --oneline HEAD..origin/main          # what landed while you worked
git diff origin/main -- DESCRIPTION NEWS.md  # a NEWS bullet you did not write
```

**A release you did not make is the tell**, and usually the only one — the tree is
clean, the branch is healthy, and nothing in git hints that someone solved your problem
an hour ago.

On a collision, do not resolve conflicts file by file. The merge conflict hides the
useful question, which is *which body of work survives*. Ask, then re-land the delta on
top of what shipped; two independent attempts at one problem are usually complementary
rather than redundant, and a mechanical resolution keeps whichever half git preferred.

When main only moved under you, with other work and no duplicate, bring it in with
`git merge origin/main`, not a rebase: `progress.md` and the archive README cite the
branch's commit SHAs, and a rebase rewrites every one they name (2026-10-12).

When a merge replaces an earlier, unpushed one that you resolved by hand, compare every file,
not only the conflicted ones: read `git diff <old resolution> <new merge>` beside
`git diff <old base> <new base>`, since a change only in the first can be a hand fix the new
merge lost.

## Re-read the issue body before the baseline

Re-fetch it and diff against the copy you planned from. An edit made during plan mode
is invisible to a plan built on the first read: in stac_airphoto_bc#47 the body gained
two requirements that way, caught only by the plan review after three phases had landed.

## An issue number you did not file yet is somebody else's

GitHub allocates one sequence across issues **and** PRs, on creation. So a number
written down before the issue exists — a branch name, a code comment, a config header,
a commit trailer — is a reservation nobody honours, and in an active repo it will
eventually name a real issue about something else entirely.

That is the expensive direction. A number pointing at *nothing* is obvious; a number
pointing at a **stranger's issue** resolves, renders as a link, and reads as provenance.
Nothing downstream checks that the issue it names has anything to do with the code
beside it.

- **Cite an issue only after it exists.** If the work has no issue and does not warrant
  one, write no number: a comment that explains itself is better than a wrong pointer.
- **Before merging, resolve every issue number the branch introduces** and check the
  title is about this work — one call, and it is the only thing that separates a good
  citation from a plausible one:

  ```bash
  git diff --stat origin/main...HEAD >/dev/null   # three-dot: the branch's own changes
  git diff origin/main...HEAD | grep -oE '(^\+.*)(rtj|rfp|gq|soul|link)#[0-9]+' \
    | grep -oE '[a-z_]+#[0-9]+' | sort -u
  # then, per hit:
  gh issue view <N> --repo NewGraphEnvironment/<repo> --json title -q .title
  ```

- **Name the branch for the work when there is no issue** (`<client>-<area>-<year>`), and
  rename it once one exists — `git branch -m` before the first push costs nothing.

Sibling of the section above: both are parallel sessions moving underneath work that
looked settled when it started.

## The version lives in one place

Do not restate the current version in `README.md` or `CLAUDE.md` prose. A version
string typed into prose drifts from the moment it is written — the release step
maintains `DESCRIPTION` and `NEWS.md`, and one report repo's
`CLAUDE.md` was found eight minor versions behind, its `README.md` one behind, with both
canonical files correct. Link to `NEWS.md` instead. Where a claim genuinely must stay in
prose, `/gh-pr-merge` step 7 greps for the previous version string outside the two
canonical files and updates the prose restatements it finds, reporting each.

## When to Skip

The skip covers the **workflow**, never the **review**. Two questions, answered separately:

- **PWF, branch, archive: decided by size.** For one-line fixes, version-bump-only PRs, or
  small documentation edits, the scaffolding is overhead. Use judgment. The threshold is
  roughly: **multi-step issue, multi-file change, or anything that requires scoping** →
  use the workflow.
- **`/code-check`: not decided by size.** Every change to something that runs or is
  loaded as instructions (code, a script, a skill, a convention, config) is reviewed
  before it merges, however short it is. For a lone commit that means before the commit.
  On a PWF branch it means once over the branch's diff (`/code-check branch`), with the
  same three-round floor. Size does not predict whether a review finds something; where
  the change lands does, and a one-line edit to something every repo loads is still a
  one-line edit to something every repo loads.

Three things are exempt, each for a stated reason:

- **Whitespace, and spelling inside a single word.** Changing a word changes what a rule
  says, and one batch's wrong claims each read correctly on their own.
- **Commits a skill writes itself and gates mechanically**: `/gh-pr-merge`'s release
  bookkeeping, CLAUDE.md syncs, `CITATION.cff` refreshes.
- **Unattended skills' capture commits**: `/compact-prep` step 2's, which can carry code,
  and `/claude-memory-audit`'s `CLAUDE.md` and `research/` writes. Not covered, as each
  reaches one repo; a soul `skills/` commit on `main` is the open exception. Convention
  appends get one reviewer instead, held on a finding.

The review is the cheap half. Scaffolding costs a plan, a branch and an archive; a review
costs a few reviewer agents, and its three-round floor stays, because small edits are
exactly where its findings have come from.

## Skills That Slot In

- `/planning-init <N>` — start
- `/planning-update` — sync checkboxes mid-session
- `/code-check` — before each commit, or once over the branch (`/code-check branch`)
- `/planning-archive` — when issue closes
- `/gh-pr-push` — open the PR
- `/gh-pr-merge` — merge with release bookkeeping

## Issue bodies get edited, not appended

When work changes what an issue should say, **edit the body**. Don't add a
comment that corrects it, and retitle when the scope moves.

**Why:** an issue is read as a spec by whoever picks it up. A body saying one
thing with a comment three screens down saying the opposite costs the reader the
reconciliation, every time.

**How to apply:** `gh issue view N --json body -q .body` into a file, revise,
`gh issue edit N --body-file`. Name what changed and why when the correction is
load-bearing — the goal is a body that reads correctly top to bottom, not an
erasure of history (a public scrub names neither, below). Comments are for genuine commentary: a merge notice, a
cross-repo pointer, a question. Applies to PR bodies too. Commit messages are
immutable history and are never rewritten this way.

**The failure mode that keeps recurring: research findings feel like
commentary.** They are not — they are the spec. If a finding changes what
someone would *build*, it belongs in the body, with the durable version in
`research/` and the body linking to it. What `research/` holds, how a file is
named and what its header carries is `planning.md`, "`research/` — what is
known, outliving the issue that found it".

**Bodies drift at the moment work finishes, not while it is in flight.** Four
instances in a single day of rfp work, all of the same shape — the code learned
something and the issue did not:

| drift | what a reader saw |
|---|---|
| premise disproved by measurement | an issue arguing for a fix that was no longer needed |
| a conclusion asserted in the body but never landed in code | body and tree contradicting each other |
| the shape of the work moved during exploration | a spec describing a design nobody built |
| a decision made and shipped, body still listing options A–D | "decision needed" on a decision a year old |

Vigilance does not catch this, because the drift happens exactly when attention
moves to the merge. `/gh-pr-merge` reconciles at that moment — see its step 3b.

## Work owed between two open issues stays in both bodies

A task whichever PR merges second must do stays in both issue bodies until it is done, and
the merge that does it ticks both copies. Never write "moved to #M": a move bets on a merge
order nobody has decided. `/gh-pr-merge` 3b re-reads the other issue before writing a pointer to it.

## Public-repo text describes the package, and points nowhere private

In a public repo, issues, PRs, comments, commit messages, NEWS and roxygen describe
behaviour **in terms of the package's own inputs and conditions**. Our machines, tunnels,
ports, local env files and private repos stay out, with the two exceptions below. Check
where the text lands before you draft it, naming the destination: with no argument, `gh`
reports the repo the session stands in, which reads private when you file from a private
repo into a public one. A `pre-public` repo (`.claude/visibility`) is held to it from its
first commit.

```bash
gh repo view <owner>/<repo> --json nameWithOwner,visibility --jq '"\(.nameWithOwner): \(.visibility)"'
```

**Why:** a public package is a tool for anyone who installs it. "On our dev box the
tunnel on port N is down" tells an outside reader nothing about the package, and it
publishes our setup. A link to a private repo 404s outside the organisation, and names
internal work.

**How to apply:**

- **Restate an infrastructure-only repro as its general condition.** "Credentials are
  set and the server is unreachable, so the test errors instead of skipping" is the bug.
  Which host it happened on is not. Propose a general mechanism, such as gating on a
  reachable connection, not a workaround for one setup.
- **Host names, tunnels, ports and local env files** (`~/.Renviron` and its like) stay in
  private repos or machine-local notes. A public repo's `planning/` is committed, so it
  is public too. One exception: where the machine is the subject of a measurement, such
  as a benchmark between hosts or a run log named for the host that produced it, its
  label stays. The setup around it still goes.
- **No links to private repos, and no `owner/private-repo#N`, not even as provenance.**
  Describe the dependency in words, or leave it out. `soul` and `logic` may be named bare in
  prose (the owner, 2026-12-16).
- **One exception: the R&D tracking cross-reference.** `/gh-pr-push` writes it into PR
  bodies, resolved from the tracking issues' titles. It stays: it is deliberate claim
  tagging, and the only private pointer this rule allows.
- **Say what is built and where it goes, never why work is kept private or when it opens:**
  licence questions about others' data, those reasons and plans to open it stay in private records.
- **Name the work, not a campaign** ("habitat map", not "publish").
- **Write about another project's work as its maintainer would read it:** what we do with it,
  never a review of their licence or choices.
- **A scrub's public trace is neutral:** its commit, PR, issue, NEWS and `planning/` describe
  the change ("tighten descriptions"), never what was removed or why.
- **A scrub covers the surfaces you were editing; re-grep the others before merging.** The
  issue body is drafted at plan time and the code later, so scrubbing the tree and the PR
  body leaves the body untouched. `/gh-pr-merge` step 3b is the moment to grep it, then
  read it for the bare names a grep misses. It also refuses a branch whose diff adds a
  private repo's URL, `name#N` or, for the names on its bare list, the bare name to tracked
  files (`private_refs.sh`).
- **A leaked body is recreated, not edited: GitHub shows its edit history to anyone.** A fresh
  issue with no discussion is deleted (`gh issue delete`, admin) and refiled clean, the private
  side in a private-repo issue. Where the number must stay, edit it, then delete each older
  revision in the web UI (the "edited" menu); the API cannot. GraphQL `userContentEdits` lists
  the revisions. A leaked title stays in its `RenamedTitleEvent`, so only deleting the issue
  removes it. A private repo flipping public meets this for every body at once, before the flip.
- **A public repo's `CLAUDE.md` is contributor text, and it is still public.** Package-level
  setup, such as which env vars the connection helper reads and how live tests skip, stays.
  Our host topology does not: which machine runs what, cross-host ssh recipes, tunnel ports.
  Write those as a generic example, or keep them in machine-local memory. The
  conventions synced below the marker are generated, so fix a private reference in them
  at their source, never in place; soul's `check_public_render.sh` fails on one there.

This is the public-repo half of the rule that keeps project and client identifiers out of
public text. Both apply wherever the destination is public, whichever repo the session is
running in.

*52 lines of evidence for the rules above are in `conventions/feature-workflow.md`.*


# LLM Behavioral Guidelines

<!-- Source: https://github.com/forrestchang/andrej-karpathy-skills/main/CLAUDE.md -->
<!-- Last synced: 2026-02-06 -->
<!-- These principles are hardcoded locally. We do not curl at deploy time. -->
<!-- Periodically check the source for meaningful updates. -->
<!-- Only the upstream guidelines live here. NGE's own operating rules, once sections 5-8 of this file, are in agent-operations.md. -->

Behavioral guidelines to reduce common LLM coding mistakes. Merge with project-specific instructions as needed.

**Tradeoff:** These guidelines bias toward caution over speed. For trivial tasks, use judgment.

## 1. Think Before Coding

**Don't assume. Don't hide confusion. Surface tradeoffs.**

Before implementing:
- State your assumptions explicitly. If uncertain, ask.
- If multiple interpretations exist, present them - don't pick silently.
- If a simpler approach exists, say so. Push back when warranted.
- If something is unclear, stop. Name what's confusing. Ask.

## 2. Simplicity First

**Minimum code that solves the problem. Nothing speculative.**

- No features beyond what was asked.
- No abstractions for single-use code.
- No "flexibility" or "configurability" that wasn't requested.
- No error handling for impossible scenarios.
- If you write 200 lines and it could be 50, rewrite it.

Ask yourself: "Would a senior engineer say this is overcomplicated?" If yes, simplify.

## 3. Surgical Changes

**Touch only what you must. Clean up only your own mess.**

When editing existing code:
- Don't "improve" adjacent code, comments, or formatting.
- Don't refactor things that aren't broken.
- Match existing style, even if you'd do it differently.
- If you notice unrelated dead code, mention it - don't delete it.

When your changes create orphans:
- Remove imports/variables/functions that YOUR changes made unused.
- Don't remove pre-existing dead code unless asked.

The test: Every changed line should trace directly to the user's request.

## 4. Goal-Driven Execution

**Define success criteria. Loop until verified.**

Transform tasks into verifiable goals:
- "Add validation" → "Write tests for invalid inputs, then make them pass"
- "Fix the bug" → "Write a test that reproduces it, then make it pass"
- "Refactor X" → "Ensure tests pass before and after"

For multi-step tasks, state a brief plan:
```
1. [Step] → verify: [check]
2. [Step] → verify: [check]
3. [Step] → verify: [check]
```

Strong success criteria let you loop independently. Weak criteria ("make it work") require constant clarification.

---

**These guidelines are working if:** fewer unnecessary changes in diffs, fewer rewrites due to overcomplication, and clarifying questions come before implementation rather than after mistakes.


# pkgdown Publishing

What a pkgdown deploy puts on the public internet, and the two ways that has
already gone wrong.

## A pkgdown site publishes every root-level markdown file

`pkgdown:::package_mds()` renders **every** `.md` in the package root except a
hardcoded allowlist — `README`, `LICENSE`, `NEWS`, and two GitHub templates.
There is **no config option to exclude a file**.

So `CLAUDE.md` gets published. So would `INTERNAL.md`, `NOTES.md`, or a PWF
`task_plan.md` left at the root.

**Repo visibility does not protect you.** GitHub Pages serves publicly
regardless of whether the repo is private, and there is no private Pages mode
below Enterprise Cloud. A private repo with a pkgdown deploy has public docs.

Measured 2026-08-23: `CLAUDE.html` was live on six NGE sites. On `rfp` and `gq` —
both private repos, so their `CLAUDE.md` legitimately carried the internal-only
conventions — that put the SR&ED section on the public web: claim structure,
field code, fiscal year, and the consultant by name.

The visibility filter was working correctly the whole time. It rests on an
assumption pkgdown breaks: that a private repo's `CLAUDE.md` stays private.

Pages from a private repo's **branch root** goes further and publishes the repository itself.
With `main` `/` as the source and legacy Jekyll building it, the repository's files are served,
`CLAUDE.md`, `planning/`, `research/` and `comms/` among them. Serve a site from `/docs` or `gh-pages`, and
check a private repo's Pages source with `gh api repos/<owner>/<repo>/pages --jq .source`:
`gh-pages` at `/` is the built site, the default branch at `/` is the repository.

### Remove it before the build, not after

There are three copies, not one:

| file | what it is |
|---|---|
| `CLAUDE.html` | the rendered page |
| `CLAUDE.md` | a **verbatim copy of the source**, served as-is |
| `search.json` | the full-text index, containing the text |

Deleting `docs/CLAUDE.html` after the build leaves the other two. It looks like a
fix and achieves nothing. Remove the file from the CI checkout **before**
`build_site()` runs:

```yaml
- name: Keep internal notes out of the published site
  run: rm -f CLAUDE.md
```

### Gate on a declared allowlist

Each repo states which extra root pages it *intends* to publish. Anything else
fails the build, so a new root markdown file cannot leak silently:

```yaml
- name: Fail if an unexpected page reached the site
  run: |
    allowed="404 authors index LICENSE LICENSE-text"   # + declared extras
    ...
```

Add to `allowed` only after deciding the page should be public. `link` publishes
`NOTICE` and `RUNBOOK` deliberately — it is a public repo and both are genuine
documentation. That is the decision the allowlist is meant to record.

Test the gate against **both** known answers before shipping it: it must exit
non-zero on a site that does contain the file, and zero on one that does not. A
guard that only ever returns one value is indistinguishable from a broken one.

## Deploy with `clean: true`

`JamesIves/github-pages-deploy-action` defaults matter here. With
`clean: false`, the action **never deletes** — every file ever deployed stays on
`gh-pages` forever, whether or not the source still produces it.

Two consequences, both observed:

- Removing a file from the repo does **not** unpublish it. Measured on `gq`:
  `task_plan.html`, `progress.html` and `findings.html` were still returning 200
  long after the PWF documents had been moved out of the root.
- A leak cannot be fixed by fixing the build. The stale copies need a separate
  explicit purge, which is a step people forget.

`clean: true` makes the deployed site equal to what the build produced, so
removing a file from source removes it from the web on the next deploy. That is
the property you want, and it makes the site auditable.

### Check before flipping it

`clean: true` deletes anything on `gh-pages` not present in `docs/`. Confirm
none of these exist first:

- **`CNAME`** — a custom domain file would be deleted and the domain would break.
  (NGE repos have none; the domain comes from the org site repo, and project
  sites inherit it as subpaths.)
- **`dev/`** — versioned docs from `development: mode: devel`, if the deploying
  build is not the dev one.
- **hand-added assets** not produced by the build. Favicons and web manifests
  under `pkgdown/favicon/` *are* produced by the build and are safe.

Use `clean-exclude` for anything that must survive.

```bash
gh api "repos/OWNER/REPO/contents?ref=gh-pages" --jq '.[] | "\(.type) \(.name)"'
```

## A local render writes `pkgdown/favicon/` into the source tree

In a repo with a logo and no committed `pkgdown/favicon/`, a local `build_home()` or
`build_site()` builds favicons into the source tree, whatever `destination` says. Commit them
once (`pkgdown::build_favicons()`), or delete the directory before any `git add`.

## Removing something already published

1. **Stop generating it** — the pre-build removal above.
2. **Remove the deployed copy** — automatic once `clean: true` is in; otherwise
   an explicit purge.
3. **De-index** — a Search Console removal request per property, *after* the URL
   404s.

Do **not** add a `robots.txt` block first. Blocking crawl prevents crawlers from
seeing the 404, which keeps stale search entries alive longer than doing
nothing.

`gh-pages` history is not a problem the way normal git history is: on a private
repo the branch is not publicly browsable, and only the currently-served content
is public. Deleting the file genuinely ends the exposure — no history rewriting.

## pkgdown drops a footnote's body and keeps its marker

A pandoc footnote — `text[^k]` with a `[^k]: …` block — renders in an article as a
**superscript marker with no footnote section under it**. The marker is emitted
(`class="footnote-ref"`), the content is not, and nothing warns.

So the failure is silent and lands on exactly the material a footnote is for: the caveat, the
definition, the reconciliation. Measured 2026-09-06 in drift#66, where a footnote carrying the
reconciliation of two circulating hectare totals — the sentence that stops a reader treating them
as a disagreement — was absent from the published page while `rmarkdown::render()` of the same
source showed it fine.

- **Do not write footnotes in a pkgdown article.** Promote the content to a block quote, a
  parenthetical, or its own short paragraph. If it is worth a footnote it is usually worth being
  visible.
- **Check the rendered HTML, not the source.** The tell is a marker with nothing to jump to:

  ```bash
  grep -c 'footnote-ref' docs/articles/<name>.html     # markers emitted
  grep -c 'class="footnotes' docs/articles/<name>.html # section emitted — expect these to agree
  ```

Same family as the cross-reference gotcha already noted for vignettes (`\@ref(fig:…)` compiling
to a literal): bookdown output formats do not carry all of bookdown's machinery through pkgdown,
and each missing piece fails quietly in its own way. Verify anything structural — footnotes,
cross-references — against the built page the first time you use it. Numbered captions
are not on the site at all: `r-packages.md`, Vignettes, says why and what `as_is` costs.

## Tables in an article: a footnote goes through kableExtra on an HTML kable

Write a table that needs a note as `knitr::kable(x, format = "html", caption = ) |>
kableExtra::kable_styling(full_width = FALSE) |> kableExtra::footnote(general = , general_title = "")`,
with `kableExtra` in `Suggests`. A pandoc footnote is dropped (above), and a note long enough to
need one does not belong in the caption. Both pieces matter: `footnote()` on a bare `kable()`
numbers the caption twice ("Table 2: Table 3:") and writes `NA` into the table's `style`
attribute, and adding `kable_styling()` without `format = "html"` still doubles the caption.

*10 lines of evidence for the rules above are in `conventions/pkgdown-publishing.md`.*

# Planning Conventions
How Claude manages structured planning for complex tasks using planning-with-files (PWF).

*Index only: each rule's heading and first sentence. The full text is soul's `conventions/planning.md`; read a rule's section there before you act on it.*

## When to Plan
Use PWF when a task has multiple phases, requires research, or involves more than ~5 tool calls.

## The Workflow
Explore read-only, write the plan into `planning/active/` as `task_plan.md`, `findings.md` and `progress.md`, spawn a `Plan` agent to review it without waiting on it, commit the baseline, then work in atomic commits, `/code-check` before each lands, and `/planning-archive` at the end.

## The archive README is the measurement record
Where the work produced measurements, give the archive README a `## Measurement` section (numbers with units, and what changed because of them) and an `## Evidence` section (a log prefix, never a file list), and keep the wrong turns.

## `research/` — what is known, outliving the issue that found it
Put what is now known, a settled finding that outlives its issue, in `research/<topic>.md`.

### One topic file, revised in place — git is the version record
`research/<topic>.md`, noun-first, **no date in the filename**.

### The header is the provenance, in prose
Give a research file one provenance line under its H1, in prose: when it was last verified, what produced it, and which issues it came from and spawned.

### The directory carries a README
An index: one row per file, what it covers — rfp's is the model.

### R packages and public repos
`research/` is top-level and excluded from the tarball: `^research$` in `.Rbuildignore` (`code-check-r.md`, "`R CMD build` ships every top-level directory not in `.Rbuildignore`").

## Atomic Commits (Critical)
A commit that completes a planned task carries its code and its checkbox flip in `task_plan.md`, so `git log -- planning/` tells the full story.

## File Formats

### task_plan.md
Phases with checkboxes.

### findings.md
Append-only research log.

### progress.md
One entry per phase, with commit references.

## The Reboot Test
Before a long wait, a compaction or a machine switch, check that the planning files alone say where you are, where you are going, the goal, what you learned and what you did, and commit them.

## Directory Structure
Keep `planning/active/` tracked, never gitignored (`git check-ignore -v planning/active/task_plan.md` prints nothing), with completed work under `planning/archive/YYYY-MM-issue-N-slug/`.

## When Something Keeps Failing
Before a second attempt, name the failure class: re-run unchanged only a transient failure, change the inputs or the approach for a deterministic one, and escalate a clamped session or a rate limit at once.

### Log the errors that cost a retry
An error that took more than one attempt to get past goes in `findings.md`, so one task does not hit the same wall twice:

## Skills

# Python Conventions
How New Graph Environment repos declare and run Python, the sibling of `r-packages.md`.

*Index only: each rule's heading and first sentence. The full text is soul's `conventions/python.md`; read a rule's section there before you act on it.*

### Declare dependencies in `pyproject.toml` and commit `uv.lock`
A repo whose Python is a package, or whose scripts import a shared module of the repo's own, declares its dependencies in `pyproject.toml`, commits the `uv.lock` that `uv lock` writes, runs through `uv run`, and adds no `environment.yml`.

### A loose script carries its dependencies inline
A standalone script that imports no module of the repo's own declares its third-party imports in PEP 723 inline metadata and runs with `uv run --script`; one that imports only the standard library needs none.

### A script run unattended, or holding a credential, commits its lock
A script that names a third-party package, and that a schedule or workflow runs or that reads a key or token itself, commits the `<script>.lock` that `uv lock --script <script>` writes.

### Two exceptions, each named in the repo's `CLAUDE.md`
Conda stays where a conda-forge binary that has no wheel is load-bearing, and PyQGIS scripts declare nothing, because QGIS's own interpreter runs them.

### Never `conda run -n` an environment the repo does not declare
A script that runs `conda run -n <env>` against an environment declared in no file of its own repo cannot run from a fresh clone, so declare the dependencies here instead.


# R Package Development Conventions

Standards for R package development across New Graph Environment repositories.
Based on [R Packages (2e)](https://r-pkgs.org/) by Hadley Wickham and Jenny Bryan.

**Reference packages:** When starting a new package, study these existing
packages for patterns: `flooded`, `gq`. They demonstrate the conventions below
in practice (DESCRIPTION fields, NEWS.md style, pkgdown setup, test structure,
hex sticker, etc.). README layout is `readme.md`, with `link` as its worked example.

## Style

- tidyverse style guide: snake_case, pipe operators (`|>` or `%>%`)
- Match existing patterns in each codebase
- Use `pak` for package installation (not `install.packages`)
- Prefer `fs::` helpers over base R for filesystem path operations in build
  scripts and scaffolds: `fs::dir_create()` (creates parents by default, no
  `recursive`/`showWarnings` fiddliness), `fs::path()`, `fs::file_delete()`,
  `fs::file_exists()`, `fs::path_file()`. Avoids cross-platform separator
  issues and silent no-ops on empty paths.
- Prefix column name vectors with `cols_` for discoverability in the
  environment pane: `cols_all`, `cols_carry`, `cols_split`, `cols_writable`.
  Same principle for other grouped vectors (`params_`, `tbl_`, etc.)
- For SQL DDL+INSERT pairs that share a schema, use a single named
  vector as the source of truth. Both `CREATE TABLE` and
  `INSERT (cols) SELECT cols` derive their column lists from the same
  `cols_*` vector. Avoids drift between table shape and write
  projection — when columns change, you edit one place. Example:
  ```r
  cols_streams <- c(
    id_segment           = "integer NOT NULL",
    watershed_group_code = "varchar(4) NOT NULL",
    geom                 = "geometry(MultiLineStringZM, 3005)"
    # …
  )
  # CREATE TABLE consumes both names + types
  ddl_body <- paste(names(cols_streams), unname(cols_streams), sep = " ",
                    collapse = ", ")
  # INSERT consumes names only
  proj <- paste(names(cols_streams), collapse = ", ")
  ```

## Package Structure

Follow R Packages (2e) conventions:
- `R/` for functions, `tests/testthat/` for tests, `man/` for docs
- `DESCRIPTION` with proper fields (Title, Description, Authors@R)
- `NAMESPACE` managed by roxygen2 (`#' @export`, `#' @import`, `#' @importFrom`)
- Never edit `NAMESPACE` or `man/` by hand

## One Function, One File

Each exported function gets its own R file and its own test file:
- `R/fl_mask.R` → `tests/testthat/test-fl_mask.R`
- Commit the function and its tests together
- Use `Fixes #N` in the commit message to close the corresponding issue

## GitHub Issues and SRED Tracking

### Issue-per-function workflow

File a GitHub issue for each function before building it. This creates a
traceable record of what was planned, built, and verified.

### Branching for SRED

For new packages or major features, work on a branch and merge via PR:

```
main ← scaffold-branch (PR body carries the R&D tracking cross-reference)
```

This gives one PR that contains all commits — a single SRED cross-reference
covers the entire body of work. Individual commits within the branch close
their respective function issues with `Fixes #N`.

### Closing issues

Close function issues via commit messages — see Closing Issues in newgraph conventions.

## Testing

- Use testthat 3e (`Config/testthat/edition: 3` in DESCRIPTION)
- Run `devtools::test()` before committing
- Test files mirror source: `R/utils.R` -> `tests/testthat/test-utils.R`
- Test for edge cases and potential failures, not just happy paths
- Tests must pass before closing the function's issue
- Always grep for errors in the same command as the test run to avoid
  running twice:
  ```bash
  Rscript -e 'devtools::test()' 2>&1 | grep -E "(FAIL|ERROR|PASS)" | tail -5
  ```
  For error context: `grep -E "(ERROR:|FAIL )" -A 10 | head -25`

### Common pitfalls

- **`cli::cli_alert_warning()` is not `warning()`.** It's visual only —
  callers can't catch it with `withCallingHandlers(warning = ...)` and
  testthat's `expect_warning()` won't fire. When a function offers a
  `warn` mode that callers may want to react to programmatically, use
  `warning()`. Reserve `cli_alert_warning()` for FYI messages with no
  programmatic contract.

- **`expect_match(x, ..., all = FALSE)` passes silently on `character(0)`.**
  If the input is empty (e.g. no warnings fired), the assertion succeeds
  vacuously and defeats the test. Always pair with
  `expect_gt(length(x), 0)` first when input may be empty.

- **`skip_on_cran()` does not skip on GitHub Actions.** It skips when
  `NOT_CRAN` is unset — and `devtools`, `usethis`'s check workflow and
  `r-lib/actions` all set `NOT_CRAN=true`, precisely so your tests *do* run in
  CI. So a network test guarded only by `skip_on_cran()` runs on every push,
  and any upstream hiccup reddens the build for a reason unrelated to the
  change under review.
  - Use **`skip_on_ci()`** for a test that is meant for a human's machine — a
    live canary against a third-party service, something slow, anything whose
    failure needs a person to interpret it.
  - `skip_if_offline()` is not a substitute: it tests whether the network is
    reachable, not whether the *service* is behaving, and it calls
    `skip_if_not_installed("curl")`, so add `curl` to Suggests or the guard
    itself is what breaks.
  - Read the guard, not the comment above it.

- **`testthat::test_file()` does NOT set `NOT_CRAN`, so re-running one file to
  diagnose a failure can execute none of it.** The mirror of the rule above, and
  the more dangerous direction: `devtools::test()` sets `NOT_CRAN=true`, so a
  `skip_on_cran()`-guarded test runs there and fails; re-running that same file
  with `testthat::test_file()` to investigate reports `SKIP` and looks like
  exoneration.

  ```
  devtools::test()                 -> [ FAIL 1 | PASS 4495 ]
  testthat::test_file("that.R")    -> [ FAIL 0 | SKIP 6 ]   Reason: On CRAN
  NOT_CRAN=true testthat::test_file("that.R") -> [ FAIL 0 | PASS 259 ]
  ```

  Only the third line is evidence. Prefix `NOT_CRAN=true` on any single-file re-run, or
  read the SKIP count rather than the FAIL count.

- **`local_mocked_bindings(.package = )` needs testthat >= 3.2.0.** A package
  pinned at `testthat (>= 3.0.0)` errors rather than skipping on an older
  install. Bump the pin when you first mock another package's binding.

## Examples and Vignettes

### Runnable examples on every exported function

Examples are how users discover what a function does. They must:
- **Actually run** — no `\dontrun{}` unless external resources are required
- **Use bundled test data** via `system.file()` so they work for anyone
- **Show why the function is useful** — not just that it runs, but what it
  produces and why you'd use it
- **Use qualified names** for non-exported dependencies (`terra::rast()`,
  `sf::st_read()`) since examples run in the user's environment

### Vignettes

At least one vignette showing the full pipeline on real data:
- Demonstrates the package solving an actual problem end-to-end
- Uses bundled test data (committed to `inst/testdata/`)
- Hosted on pkgdown so users can read it without installing

What a vignette says, and in what order, is `writing.md`.

**Output format:** Use `bookdown::html_vignette2`, with `bookdown` in Suggests and
`fig.cap` / `caption =` on chunks. It numbers captions in the
installed vignette (R CMD check, `rmarkdown::render()`), **not on the pkgdown site**, which
renders articles through its own `html_document` and prints them unnumbered.
`pkgdown: as_is: true` restores site numbering but drops every knit-time dependency (widgets,
kableExtra's assets), so an article that needs one does not use it.

**Gotcha: `Table \@ref(tab:foo)` and `Figure \@ref(fig:foo)` compile to a literal `\@ref(...)`
on the site.** Write prose that holds either way ("the table below") and let the captions speak. For real
cross-refs use `bookdown::html_document2` and accept that it is no longer a true package vignette.

**Vignettes that need external resources (DB, API, STAC):** Do NOT use
the `.Rmd.orig` pre-knit pattern: knitr evaluates the chunks during
pre-knit and emits `![](path)` markdown that bookdown can't number in the installed vignette.

Instead, separate data generation from presentation:
1. `data-raw/vignette_data.R` — runs the queries, saves results as `.rds`
   to `inst/testdata/` (or `inst/vignette-data/`)
2. Vignette loads `.rds` files, all chunks run live during pkgdown build
3. A comment in the vignette's setup chunk names the script: `# data from data-raw/script.R`
4. bookdown controls all chunks, so the installed vignette's captions number

Then keep the vignette and its bundle true as both move:

1. **Run the code the vignette shows.** The `data-raw/` script runs each `eval = FALSE`
   recipe as written and refuses to bundle unless it returns the bundled values.
2. **A recipe readers copy works on a fresh machine:** it installs what it loads
   (`code-check-r.md`, "duckdb in R: the query that autoloads `icu`…").
3. **Check every number the prose quotes** with a `stopifnot()` in the chunk that computes
   it, so the build fails when the data no longer supports the sentence.
4. **Prove a refactor did not move the numbers:** render before and after, strip the HTML
   to text, and diff, then compare `alt`, `title`, `aria-label`, `id` and `href` as well: a
   text diff is blind to attributes. Only the prose you meant to change differs.
5. **The bundle carries provenance**, the commit and date it was built at, which the
   vignette prints. A regeneration forced by a script change asserts every other element
   `identical()` to the old bundle; rebuild where it was built when values pass through BLAS.
6. **Install the branch before building an article whose bundle changed.** pkgdown renders
   articles against the installed package, so `system.file("vignette-data", …)` reads the
   installed copy's bundle, while `rmarkdown::render()` after `pkgload::load_all()` reads
   the source tree's: the same article can pass one way and fail the other.

### Test data

- Created via a script in `data-raw/` that documents exactly how the data
  was produced (database queries, spatial crops, etc.)
- Committed to `inst/testdata/` — small enough to ship with the package
- Used by tests, examples, and vignettes — one dataset, three purposes

## Documentation

- roxygen2 for all exported functions
- `@import` or `@importFrom` in the package-level doc (`R/<pkg>-package.R`)
  to populate NAMESPACE — don't rely on `::` everywhere in function bodies
- pkgdown site for public packages with `_pkgdown.yml` (bootstrap 5)

## lintr

Run `lintr::lint_package()` before committing R package code. Fix all warnings — every lint should be worth fixing.

Where the package already carries a standing count, its total cannot say whether the branch
added a lint: compare per file, linter class and source line, in a `git worktree` of `origin/main` and on
the branch, then diff the two. Never stash for the baseline (`code-check-shell.md`, "A destructive
setup and its undo must not share one timeout-able command"), and lint against a scratch install, not a reinstall over the shared library, before trusting a lint
on a name the branch added (`code-check-r.md`, "`lintr` also resolves against the installed
package, not the source tree").

```r
as.data.frame(lintr::lint_package()) |>
  dplyr::count(filename, linter, line) |>   # `line` is the source text, so it survives renumbering
  readr::write_csv("<side>.csv")   # once per side, then diff the two files
```

### Recommended .lintr config

```r
linters: linters_with_defaults(
    line_length_linter(120),
    object_name_linter(styles = c("snake_case", "dotted.case")),
    commented_code_linter = NULL
  )
exclusions: list(
    "renv"
  )
```

- 120 char line length (default 80 is too strict for data pipelines)
- Allow dotted.case (common in base R and legacy code)
- Suppress commented code lints (exploratory R scripts often have commented alternatives)
- Exclude renv directory entirely: an **unnamed** entry excludes a file or directory whole.
  A **named** entry's value must be line numbers or `Inf`, never a string: lintr's
  `validate_named_exclusion()` aborts `lint_package()` in `read_settings()`, before any file is
  read, so a `.lintr` carrying `"renv" = list(linters = "all")` lints nothing at all (lintr
  3.3.0.1, measured 2026-11-01; the snippet matched no documented form at any version). The named form is
  for excluding particular linters from particular files:

  ```r
  exclusions: list(
      "renv",
      "R/legacy.R" = list(pipe_consistency_linter = Inf)
    )
  ```

## Dependencies

- Minimize Imports — use `Suggests` for packages only needed in tests/vignettes
- Pin versions only when breaking changes are known
- Prefer packages already in the tidyverse ecosystem

## Releasing

1. Update `NEWS.md` — keep it concise:
   - First release: one line (e.g., "Initial release. Brief description.")
   - Later releases: describe what changed and why, not function-by-function.
     Link to the pkgdown reference page for details — don't duplicate it.
   - Don't list every function; the pkgdown reference page is the single
     source of truth for what's in the package.
2. **Leave the version to the merge:** add the bullet under the development heading, change no
   version, and put `Bump: major|minor|patch|none` on its own line in the PR body; `/gh-pr-merge`
   releases (the first: `first-release=0.1.0`).
3. With no merge: commit "Release vX.Y.Z", then `git tag vX.Y.Z && git push && git push --tags`.

## Repository Setup

### Scaffold checklist

- Right after `gh repo create`, the repo's `ecosystem.yml` row, with a tagline, in its own soul PR with soul's README re-rendered (`uv run --script scripts/ecosystem/ecosystem_registry.py render --readme README.md`), merged within 7 days, when the daily registry check starts failing a repo with no row
- `usethis::create_package(".")`
- `usethis::use_mit_license("New Graph Environment Ltd.")`; `Authors@R` as in `/citation-cff`
- `usethis::use_testthat(edition = 3)`, with one real test: git keeps no empty `tests/testthat/`, and testthat aborts on one with `No test files found.`
- `NEWS.md` opens `# <pkg> 0.0.0.9000 (development version)`: R never reads entries under a version-less heading, and `R CMD check` notes `No news entries found` until a release sits below it
- `usethis::use_pkgdown()`, then the site URL in `_pkgdown.yml`'s `url:` and in DESCRIPTION's `URL` beside the repo (`URL: https://github.com/OWNER/PKG, https://owner.github.io/PKG/`): `pkgdown::check_pkgdown()` aborts without either
- `usethis::use_directory("dev")` — reproducible setup script
- `usethis::use_directory("data-raw")` — data generation scripts
- Hex sticker: copy soul's `templates/make_hexsticker.R` to `data-raw/` (a repo named `stac_<type>_bc` gets the catalogue layout, `stac` / icon / `<type> bc`, which `Rscript data-raw/make_hexsticker.R <type>` also draws)
- CI: copy soul's `templates/R-CMD-check.yaml` and `templates/pkgdown.yaml` (callers of `NewGraphEnvironment/flows`) to `.github/workflows/`
- Set GitHub Pages to serve from `gh-pages` branch
- Bound for public: `/claude-md-init --pre-public` first

### dev/dev.R

Keep a `dev/dev.R` file that documents every setup step. Not idempotent —
run interactively. This is the reproducible recipe for the package scaffold.

## README

What a README says, in what order, and what stays out of it is `readme.md`, which loads
wherever this file does.

## LLM Workflow

When an LLM assistant modifies R package code:
1. Run `lintr::lint_package()` — fix issues before committing
2. Run `devtools::test()` with error grep — ensure tests pass in one call:
   ```bash
   Rscript -e 'devtools::test()' 2>&1 | grep -E "(FAIL|ERROR|PASS)" | tail -5
   ```
3. Run `devtools::document()` and grep for results:
   ```bash
   Rscript -e 'devtools::document()' 2>&1 | grep -E "(Writing|Updating|warning)" | tail -10
   ```
4. If the repo has a `_pkgdown.yml`, run `Rscript -e 'pkgdown::check_pkgdown()'`
   after adding or removing an export. A new export missing from the reference
   index is an **error**, not a note, so it reddens the pkgdown workflow after
   the PR is already open — the check costs a second locally and saves the round
   trip. (Adding to the index is usually right; `@keywords internal` is the
   alternative it names.)
5. Check `devtools::check()` passes for releases — capture results in one call:
   ```bash
   Rscript -e 'devtools::check()' 2>&1 | grep -E "(ERROR|WARNING|NOTE|errors|warnings|notes)" | tail -10
   ```

*24 lines of evidence for the rules above are in `conventions/r-packages.md`.*

# Writing a README
A README tells a stranger what a package is, why it is worth their time, and how to try it, in that order and in the fewest words that stay true.

*Index only: each rule's heading and first sentence. The full text is soul's `conventions/readme.md`; read a rule's section there before you act on it.*

### Open with what the package is and why it is valuable, not with a list of features
Open with one to three sentences on what the package is, what data it works on, and why that is valuable, naming the conservation or restoration decision it informs where there is one.

### Write the tagline, the description field, the GitHub About and the opening together
Change the README tagline, the DESCRIPTION `Title` (or pyproject `description`) and the GitHub About text together so they say the same thing, and keep the `Description` field and the README opening in step.

### Show a little code and its real output, a figure of real output, or both
Show the package working instead of listing what it can do: a figure of real output where it is spatial or visual, a short example with its real printed output, or both.

### Describe nothing that is not fully built
Leave out every capability that has not shipped, including partly built ones and those framed as a target, a next iteration or a roadmap; add each one when it ships.

### Check each claim against the code path a run takes
Before publishing a README sentence, find the code path a real run takes for it, and check that each "every", "each", "both" or plural holds for every member of its set.

### Sections run in a fixed order
Order a README as: name, hex sticker, a lifecycle badge while unstable, and tagline; the opening; the figure; Installation; the example; Learn more; Ecosystem; Data and methods it builds on; Citation, License and NOTICE.

### State development status with a lifecycle badge, not a warning in the prose
Mark an unstable installable package with a lifecycle badge under the title, and after the install command say that functions change between releases, link NEWS, and show how to pin one.

### A README figure of output is made by committed code
Make every README figure of the package's output from a committed script that runs on real data, check it at its published width, give it alt text and a short caption saying what it shows, and style a map through gq.

### Leave out what another file already keeps
Leave out roadmaps, changelogs, function tables, version strings in prose, counts of published things, and internal hosts or private repos, because each is kept elsewhere and goes stale in a README.

# Writing for the Reader
Anything an outside reader sees answers their questions in their order and carries nothing that served only its authors.

*Index only: each rule's heading and first sentence. The full text is soul's `conventions/writing.md`; read a rule's section there before you act on it.*

### Headings are the reader's questions, in the order they ask them
Make each heading a question the reader brings, in their order, within any sections a report template fixes; in a data product's article, limits and validation go last.

### Open with the answer
State the finding, with its numbers, in a sentence or two before any method, so a reader who stops there has the right answer.

### Orient the reader in one sentence per place
Place each site by the river it joins and the nearest town with a compass direction, checked against the Freshwater Atlas, on regional maps with keymaps.

### Write each article to stand alone
Describe each method, bar and comparison on its own terms, never by a sibling article, and carry the sentence the reader needs rather than the sibling's figure or paragraph.

### Organize several articles as hubs and spokes
When a package has more than one article, answer each question briefly in a hub, link it to the spoke with the full story, and link the spoke back.

### A number says what it is of, in the sentence that carries it
Write a difference of two shares in percentage points, and a transformed value as what it means.

### Each section, bullet and caption reads alone
Restate in a few words what a passage depends on, since a reader arrives from a link.

### Define a term in its own place, before it is used
Give a term the article depends on its own short section before its first use, with its rule, why it exists, and how many cases fall each way.

### Prefer a plain phrase to a term
Name a quantity by what it does for the reader ("the score; lower is better"), and keep a term only if the article reuses it, giving it its own place.

### Species common names in lower case
Write chinook salmon, coho and steelhead in lower case in prose and captions: it is our house style.

### Choose the form that lands with the reader
Pick a sentence, table, figure or map by which tells the reader the story fastest, judged by its effect on the reader, not a preference for prose.

### A sentence beside a table says what it shows, never what it holds
Say the pattern beside a figure or table and leave its values to it: a restated value is read twice, and one the table lacks has no source on the page.

### A caption names every mark the figure draws
When a figure gains a mark, its caption gains a phrase, or the new mark reads as one the caption already names.

### Define, read and cite every statistic you name
At the table that carries a statistic, say what it compares, how to read its values and its source, with a published rating scale where one exists.

### Cut what serves the authors
Remove what the authors needed and the reader does not: parity with superseded products, paths to internal research, and how a decision was reached.

### State a weakness as what the product does, not what the reader should do
Describe each weakness in one sentence about what the product does, with no advice on working around it beyond the product's own rule.

### State each claim by the code's definition
Describe a set the code defines by that definition, never by its best-known member or a proxy, or the sentence and its guard cover the proxy, not the set.

### State the version a claim holds from, and link code at its tag
State the version a claim about software holds from ("since link 0.81.0") and the build a result came from, and link code at a release tag, not `main`.

### Check that each guard covers the set its sentence names
Guard each claim over the whole set its sentence names, at the precision written, and re-read the guard whenever the sentence moves or is reworded.

### When explaining a decision, list every check and the way it points
Count the checks from the data, not the conclusion, give each its direction, and call a choice the evidence did not make a decision.

### Name, link and cite the software
Cite each package inline at first mention, ours included, data to its publisher and each claim to its page, from one `.bib` of Zotero entries and `citation()`.

### Measure the simplification
Report word and line counts before and after a rewrite, against the forecast, and name what set the floor.

### Lead with what the product does and why it matters
Open every public piece with what the product does for the reader and why it matters, before anything about how it was made.

### Write shared work as one team, and fence nothing off
Where work is shared outside the organisation, write "we" as everyone doing it, say who does what once, and state needs and offers without assigning any part of the work.

### Let visuals carry the story where they land better
Put the story in a map, figure or table when the reader takes it in faster than from prose, and keep the prose to what the visual cannot say.

### Show one case before the statistic that counts cases
Show an effect in one case, a figure or worked example, before the table counting how often it happens, and say in its lead-in why the count matters.

### Review a rendered article where the reader will read it
Offer the rendered page in a form that opens on a phone, before the merge, without being asked.

### Cut any number or caveat that does not change what the reader understands
Drop a number, a precision or a caveat that leaves the reader's understanding where it was: detail the reader does not need walls them off.
