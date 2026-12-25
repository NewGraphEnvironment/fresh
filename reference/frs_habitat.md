# Run Habitat Pipeline

Orchestrate the full habitat pipeline: generate gradient access
barriers, segment the network via
[`frs_network_segment()`](https://newgraphenvironment.github.io/fresh/reference/frs_network_segment.md),
classify habitat via
[`frs_habitat_classify()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat_classify.md),
and persist results.

## Usage

``` r
frs_habitat(
  conn,
  wsg = NULL,
  aoi = NULL,
  species = NULL,
  label = NULL,
  to_streams = NULL,
  to_habitat = NULL,
  break_sources = NULL,
  breaks_gradient = NULL,
  gate = TRUE,
  label_block = "blocked",
  rules = NULL,
  gradient_recompute = TRUE,
  measure_precision = 0L,
  barrier_overrides = NULL,
  to_barriers = NULL,
  params = NULL,
  params_fresh = NULL,
  params_method = NULL,
  workers = 1L,
  password = "",
  cleanup = TRUE,
  verbose = TRUE,
  conn_args = list(),
  breaks_gradient_exits = FALSE
)
```

## Arguments

- conn:

  A
  [DBI::DBIConnection](https://dbi.r-dbi.org/reference/DBIConnection-class.html)
  object (from
  [`frs_db_conn()`](https://newgraphenvironment.github.io/fresh/reference/frs_db_conn.md)).

- wsg:

  Character or `NULL`. One or more watershed group codes. When provided,
  species are auto-detected via
  [`frs_wsg_species()`](https://newgraphenvironment.github.io/fresh/reference/frs_wsg_species.md).

- aoi:

  AOI specification or `NULL`. Overrides the spatial extent. Accepts
  anything
  [`frs_extract()`](https://newgraphenvironment.github.io/fresh/reference/frs_extract.md)
  handles: `sf` polygon, character WSG code, WHERE clause string, or
  named list. When `NULL` with `wsg`, uses the WSG polygon.

- species:

  Character or `NULL`. Species codes to classify (e.g. `c("CO", "BT")`).
  When `NULL` with `wsg`, auto-detected. Required when `wsg` is `NULL`.

- label:

  Character or `NULL`. Short label for working table names.
  Auto-generated from `wsg` when available. Required when `wsg` is
  `NULL` and `aoi` is provided.

- to_streams:

  Character or `NULL`. Schema-qualified table for persistent stream
  segments. Accumulates across runs, and must not be the working table
  `<schema>.streams_<label>` that this call builds, where the schema is
  `getOption("fresh.schema_working", "working")`.

  Each run overwrites its own partition of the table and inserts its
  rows in one transaction, so a run that fails leaves the partition as
  it was. With `wsg` and no `aoi`, the partition is the watershed group.
  Otherwise — a custom `aoi`, or `wsg` **and** `aoi` together, where a
  character `aoi` is ANDed into the group filter and an `sf` or list
  `aoi` replaces it, so the run covers part of the group or ground
  outside it — the partition is the FWA segments the run covers, keyed
  on `linear_feature_id`. An AOI selects whole segments, never part of
  one, so every row the run is about to replace goes, including
  sub-segments an earlier run broke at different measures. Rows for
  ground the run does not cover are untouched, whichever watershed group
  they belong to.

  Two limits. A target that carries no `linear_feature_id` is not the
  Freshwater Atlas, and the custom-AOI key falls back to `id_segment`,
  which is only sound where that column is unique across the whole
  table; a target carrying it while the working table does not, or the
  reverse, is an error rather than a fallback. And a table written by a
  release before 0.53.0 may be missing rows: a custom-AOI run then keyed
  its delete on `id_segment` alone, which is at most unique within a
  watershed group, so it could remove rows no run put back. Re-running
  an affected group with `wsg` and no `aoi` repairs it, the whole-group
  overwrite being self-healing — but a table that must also gain
  `linear_feature_id` is repaired one group at a time, and a custom-AOI
  run refuses a target still holding NULL-keyed rows from the groups not
  yet re-run.

  The table gets a unique index on `(linear_feature_id, id_segment)` and
  one on
  `(linear_feature_id, downstream_route_measure, upstream_route_measure)`,
  or one on `(id_segment, watershed_group_code)` without
  `linear_feature_id`, unless it already carries a unique index or
  primary key on other columns. An existing table holding duplicate keys
  is refused before the run classifies, so the shared habitat tables are
  not rewritten first.

- to_habitat:

  Character or `NULL`. Schema-qualified table for habitat
  classifications. Long format: one row per segment x species. Has the
  columns and unique indexes of
  [`frs_habitat_classify()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat_classify.md)'s
  `to`, and an existing table is treated as it says there, the message
  about rows without measures being given once, after the last job.

- break_sources:

  List of additional break source specs (falls, crossings, etc.), or
  `NULL`. Gradient access barriers are generated automatically from
  species parameters.

- breaks_gradient:

  Numeric vector or `NULL`. Extra gradient thresholds at which to break
  the network for sub-segment resolution (in addition to species access
  thresholds, which are always generated). Three modes:

  - `NULL` (default) — auto-derive from `spawn_gradient_max` and
    `rear_gradient_max` in `params`. Captures every biologically
    meaningful threshold for the species being classified.

  - Numeric vector — explicit list (e.g. `c(0.06, 0.12)`). Replaces
    auto-derivation.

  - `numeric(0)` — disable extras. Only access thresholds are generated
    (the fresh 0.9.0 behavior).

  Auto-derived breaks give cluster analysis
  ([`frs_cluster()`](https://newgraphenvironment.github.io/fresh/reference/frs_cluster.md))
  the gradient resolution to detect within-segment steep sections that
  would otherwise be hidden by averaging.

- gate:

  Logical. If `TRUE` (default), breaks restrict classification —
  segments upstream of a blocking break are marked inaccessible. If
  `FALSE`, all segments are classified regardless of breaks (raw habitat
  potential).

- label_block:

  Character vector. Labels that always block access. Default
  `"blocked"`. Gradient labels (`gradient_NNNN`, the canonical 4-digit
  basis-point format like `gradient_1500` for 15%, or the legacy
  `gradient_N` like `gradient_15`) are always threshold-aware regardless
  of this parameter. Set to `c("blocked", "potential")` for conservative
  analysis.

- rules:

  Character path to a habitat rules YAML, `FALSE`, or `NULL`. Default
  `NULL` uses the bundled `inst/extdata/parameters_habitat_rules.yaml`.
  Pass a path string to load a custom rules file (e.g. one shipped by
  the `link` package). Pass `FALSE` to disable rules entirely and use
  only the CSV ranges path (the pre-0.12.0 behavior).

  Only consulted when `params = NULL`. If you pass your own `params`
  from
  [`frs_params()`](https://newgraphenvironment.github.io/fresh/reference/frs_params.md),
  the rules are baked into that object and `rules` here is ignored.

  See
  [`frs_params()`](https://newgraphenvironment.github.io/fresh/reference/frs_params.md)
  for the rules format. A rule's `near_river` pair, its own or inherited
  from the thresholds CSV (see
  [`frs_habitat_predicates()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat_predicates.md)),
  makes classify write `<to_habitat>_near_river` (or
  `<streams>_habitat_near_river`), which is kept.

- gradient_recompute:

  Logical. If `TRUE` (default), recompute gradient from DEM vertices
  after splitting segments. If `FALSE`, child segments inherit the
  parent gradient. See
  [`frs_network_segment()`](https://newgraphenvironment.github.io/fresh/reference/frs_network_segment.md)
  for details.

- measure_precision:

  Integer. Number of decimal places to round break point measures before
  splitting. Default `0` (integer rounding, matching bcfishpass v0.5.0).
  Also rounds the breaks table and deduplicates collapsed measures.

- barrier_overrides:

  Character or `NULL`. Schema-qualified table of barrier overrides
  prepared by link via `lnk_barrier_overrides()`. Must have columns
  `blue_line_key`, `downstream_route_measure`, `species_code`. When
  provided, matched barriers are excluded from per-species access
  gating. Default `NULL` (no overrides).

- to_barriers:

  Character or `NULL`. Schema-qualified table for persisting gradient
  barriers. Includes `blue_line_key`, `downstream_route_measure`,
  `gradient_class`, `label`, `source`, `wscode_ltree`,
  `localcode_ltree`, and the `linear_feature_id` and
  `watershed_group_code` of the segment each barrier falls on. Each job
  replaces only the barriers on its own segments, keyed by
  `linear_feature_id`, so a table shared by several watershed groups or
  AOIs keeps each one's barriers at its own gradient classes. Barrier
  detection reads whole blue lines, but the part of a line outside the
  job's segments (another watershed group, or beyond a custom AOI) is
  left to the job that covers it: run that group too if you need its
  barriers. Two jobs over the same segments still replace each other's.
  A table written before these two columns existed is refused: drop it
  and re-run. Useful for link's `lnk_barrier_overrides()`. Default
  `NULL` (barriers dropped after segmentation).

- params:

  Named list from
  [`frs_params()`](https://newgraphenvironment.github.io/fresh/reference/frs_params.md),
  or `NULL` to use bundled `parameters_habitat_thresholds.csv` and rules
  YAML.

- params_fresh:

  Data frame from `parameters_fresh.csv`, or `NULL` to use bundled
  default. A cluster setting left blank takes the default
  [`frs_habitat_connect()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat_connect.md)
  lists.

- params_method:

  Data frame with `watershed_group_code` and `model` (`"cw"` or `"mad"`)
  columns picking the habitat size model per watershed group (bcfishpass
  `parameters_habitat_method.csv`), or `NULL` to use the bundled default
  (all `cw`). Groups missing from it use `cw`. See
  [`frs_habitat_classify()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat_classify.md).

- workers:

  Integer. Number of parallel workers. Default `1`. Values \> 1 require
  the `mirai` package. Only used in WSG mode.

- password:

  Character. Database password for parallel workers.

- cleanup:

  Logical. Drop working tables when done. Default `TRUE`.

- verbose:

  Logical. Print progress. Default `TRUE`.

- conn_args:

  Named list of libpq connection keywords for the parallel workers'
  connections, used only when `workers > 1`. A worker cannot read back
  the options `conn` was opened with, so pass them again here: for
  example `list(connect_timeout = 30, sslmode = "require")`. Merged over
  [`frs_db_conn()`](https://newgraphenvironment.github.io/fresh/reference/frs_db_conn.md)'s
  defaults the way its `...` is: a value replaces a default, `NULL`
  removes one. A `connect_timeout` here wins over `PGCONNECT_TIMEOUT`.
  `dbname`, `host`, `port`, `user` and `password` are refused: workers
  take them from `conn` and `password`. Default
  [`list()`](https://rdrr.io/r/base/list.html).

- breaks_gradient_exits:

  Logical. If `TRUE`, also split the network where the stream is gentle
  again upstream of each steep run, so that water is classified on its
  own gradient instead of one averaged with the steep water below it
  (see `exits` in
  [`frs_break_find()`](https://newgraphenvironment.github.io/fresh/reference/frs_break_find.md)).
  A run is steep at or above the lowest gradient the job breaks at.
  Default `FALSE`: gradient then splits the network only where a class
  begins.

  An exit is not a barrier. It never blocks access and is never written
  to `to_barriers`, so a persisted run holds splits that table does not
  name. It can still change access in one case: a barrier within 1 m of
  a segment's start is too close to split at, so that segment reads
  accessible, and a split further up it makes a piece that reads
  blocked.

## Value

A data frame with columns `label`, `n_segments`, `n_species`,
`elapsed_s`.

## Details

Supports three modes:

- **WSG mode** (`wsg`): one or more watershed group codes. Species
  auto-detected. Parallelizes across WSGs.

- **Custom AOI** (`aoi` + `species`): any spatial extent with explicit
  species. For sub-basins, territories, or cross-WSG study areas.

- **WSG + custom AOI** (`wsg` + `aoi`): WSG for species lookup and table
  naming, custom AOI for spatial extent.

## Lake and wetland rearing

`lake_rearing` / `wetland_rearing` come from a species' first rear rule
with `waterbody_type: L` / `W`: an accessible segment inside a lake or
wetland polygon of at least the rule's `lake_ha_min` / `wetland_ha_min`
hectares. No channel-width or discharge test applies, under either
habitat model. That rule may also carry

    - waterbody_type: L
      lake_ha_min: 10
      requires_connected: spawning
      connected_distance_max: 3000

After classification, a polygon then keeps the flag only if same-species
spawning lies on one of its lines, or within `connected_distance_max`
metres downstream of it, or upstream of it within that distance (traced
down mainstem lines to the polygon). The polygon is the unit: one
connected line keeps all of it. Spawning on a sibling tributary or in
another watershed group does not connect, and the trace has no gradient
stop. Only the bucket flag is filtered: if the L / W rule also feeds the
main `rearing` predicate (no `area_only: true`), `rearing` is unchanged.
A rule without `requires_connected` keeps every polygon that passes the
area test.

## Spawning connected to rearing

A spawn rule may carry `requires_connected: rearing`, with a
`connected_distance_max` in metres. A species has one such distance:
every spawn rule that carries `requires_connected` gives the same one,
or none does, and
[`frs_params()`](https://newgraphenvironment.github.io/fresh/reference/frs_params.md)
refuses a rules file where they differ. Where `params_fresh` turns
`cluster_spawning` on, the check then covers all of the species'
spawning, whichever rule classified it, so a rule without
`requires_connected` beside one with it is checked too. When the
species' rear rules name a lake or wetland (`waterbody_type: L` / `W`),
the check is made against that waterbody.

## See also

Other habitat:
[`frs_aggregate()`](https://newgraphenvironment.github.io/fresh/reference/frs_aggregate.md),
[`frs_break()`](https://newgraphenvironment.github.io/fresh/reference/frs_break.md),
[`frs_break_apply()`](https://newgraphenvironment.github.io/fresh/reference/frs_break_apply.md),
[`frs_break_find()`](https://newgraphenvironment.github.io/fresh/reference/frs_break_find.md),
[`frs_break_validate()`](https://newgraphenvironment.github.io/fresh/reference/frs_break_validate.md),
[`frs_categorize()`](https://newgraphenvironment.github.io/fresh/reference/frs_categorize.md),
[`frs_channel_width()`](https://newgraphenvironment.github.io/fresh/reference/frs_channel_width.md),
[`frs_classify()`](https://newgraphenvironment.github.io/fresh/reference/frs_classify.md),
[`frs_cluster()`](https://newgraphenvironment.github.io/fresh/reference/frs_cluster.md),
[`frs_col_generate()`](https://newgraphenvironment.github.io/fresh/reference/frs_col_generate.md),
[`frs_col_join()`](https://newgraphenvironment.github.io/fresh/reference/frs_col_join.md),
[`frs_extract()`](https://newgraphenvironment.github.io/fresh/reference/frs_extract.md),
[`frs_feature_find()`](https://newgraphenvironment.github.io/fresh/reference/frs_feature_find.md),
[`frs_feature_index()`](https://newgraphenvironment.github.io/fresh/reference/frs_feature_index.md),
[`frs_habitat_access()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat_access.md),
[`frs_habitat_classify()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat_classify.md),
[`frs_habitat_connect()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat_connect.md),
[`frs_habitat_models()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat_models.md),
[`frs_habitat_overlay()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat_overlay.md),
[`frs_habitat_partition()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat_partition.md),
[`frs_habitat_predicates()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat_predicates.md),
[`frs_habitat_species()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat_species.md),
[`frs_near_river()`](https://newgraphenvironment.github.io/fresh/reference/frs_near_river.md),
[`frs_near_river_specs()`](https://newgraphenvironment.github.io/fresh/reference/frs_near_river_specs.md),
[`frs_network_segment()`](https://newgraphenvironment.github.io/fresh/reference/frs_network_segment.md)

## Examples

``` r
if (FALSE) { # \dontrun{
conn <- frs_db_conn()

# WSG mode — species auto-detected
frs_habitat(conn, "BULK",
  to_streams = "fresh.streams",
  to_habitat = "fresh.streams_habitat",
  break_sources = list(
    list(table = "working.falls", where = "barrier_ind = TRUE",
         label = "blocked")))

# Custom AOI — sub-basin via ltree filter
frs_habitat(conn,
  aoi = "wscode_ltree <@ '100.190442.999098'::ltree",
  species = c("BT", "CO"),
  label = "south_thompson",
  to_streams = "fresh.streams",
  to_habitat = "fresh.streams_habitat")

# WSG + custom AOI — WSG for species, polygon for extent
frs_habitat(conn, "ADMS",
  aoi = my_study_area_polygon,
  to_streams = "fresh.streams",
  to_habitat = "fresh.streams_habitat")

# Multiple WSGs, parallel
frs_habitat(conn, c("BULK", "MORR", "ZYMO"),
  to_streams = "fresh.streams",
  to_habitat = "fresh.streams_habitat",
  workers = 4, password = "postgres",
  break_sources = list(
    list(table = "working.falls", label = "blocked")))

# Custom parameters — project-specific thresholds override bundled
# defaults. Use when species have different gradient/channel width
# ranges for your study area, or when adding species not in the
# default parameter set.
frs_habitat(conn, "BULK",
  params = frs_params(csv = "path/to/my_thresholds.csv"),
  params_fresh = read.csv("path/to/my_fresh_params.csv"),
  to_streams = "fresh.streams",
  to_habitat = "fresh.streams_habitat")

# --- Custom habitat rules YAML ---

# Default: ships parameters_habitat_rules.yaml with NGE-derived
# multi-rule species (SK and KO lake-only, other species'
# lake_rearing and wetland_rearing kept only where connected to
# spawning, all anadromous waterbody_type=R spawn). Behavior matches what
# consumers like the `link` package expect.

# Custom rules from a project: pass a path string
frs_habitat(conn, "BULK",
  rules = "path/to/project_habitat_rules.yaml",
  to_streams = "fresh.streams",
  to_habitat = "fresh.streams_habitat")

# Disable rules entirely (pre-0.12.0 behavior — only CSV ranges)
frs_habitat(conn, "BULK",
  rules = FALSE,
  to_streams = "fresh.streams",
  to_habitat = "fresh.streams_habitat")

# --- Controlling gradient resolution with breaks_gradient ---

# Default: auto-derive breaks from spawn_gradient_max +
# rear_gradient_max in params. For BULK with CO/BT/ST that's
# roughly: 0.0449, 0.0549, 0.0849, 0.1049 plus access (0.15, 0.20,
# 0.25). Every biologically meaningful threshold is captured.
# Recommended — gives frs_cluster() the resolution to find
# within-segment steep sections.
frs_habitat(conn, "BULK",
  to_streams = "fresh.streams",
  to_habitat = "fresh.streams_habitat")

# Custom override: explicit list. Use when you have project-specific
# gradient thresholds (e.g. local channel-type classification scheme)
# that aren't tied to a species threshold.
frs_habitat(conn, "BULK",
  breaks_gradient = c(0.03, 0.06, 0.10, 0.15),
  to_streams = "fresh.streams",
  to_habitat = "fresh.streams_habitat")

# Disable extras: only species access thresholds (15/20/25). Faster
# but coarser — fresh 0.9.0 behavior. Not recommended unless you
# specifically don't want sub-segment gradient resolution.
frs_habitat(conn, "BULK",
  breaks_gradient = numeric(0),
  to_streams = "fresh.streams",
  to_habitat = "fresh.streams_habitat")

# Split where steep water ends as well as where it begins, so the gentle
# stretch above it is classified on its own gradient
frs_habitat(conn, "BULK",
  breaks_gradient_exits = TRUE,
  to_streams = "fresh.streams",
  to_habitat = "fresh.streams_habitat")

DBI::dbDisconnect(conn)
} # }
```
