# Run the connectivity checks on classified habitat

The step
[`frs_habitat()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat.md)
runs after
[`frs_habitat_classify()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat_classify.md):
per species, rearing clusters with no spawning connected to them lose
`rearing`
([`frs_cluster()`](https://newgraphenvironment.github.io/fresh/reference/frs_cluster.md),
when `params_fresh` sets `cluster_rearing` and the species' `params`
carry rules), then the spawning and lake and wetland bucket connectivity
checks its rules and `params_fresh` call for run, as in
[`frs_habitat()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat.md).

## Usage

``` r
frs_habitat_connect(
  conn,
  table,
  habitat,
  species,
  params,
  params_fresh,
  known = NULL,
  known_col = "spawning",
  known_species = NULL,
  known_upstream = NULL,
  range_mode = "contain",
  verbose = TRUE
)
```

## Arguments

- conn:

  A
  [DBI::DBIConnection](https://dbi.r-dbi.org/reference/DBIConnection-class.html)
  object (from
  [`frs_db_conn()`](https://newgraphenvironment.github.io/fresh/reference/frs_db_conn.md)).

- table:

  Character. Schema-qualified segmented streams table (from
  [`frs_network_segment()`](https://newgraphenvironment.github.io/fresh/reference/frs_network_segment.md)),
  carrying `watershed_group_code`, and `blue_line_key` and both route
  measures when `known` is given.

- habitat:

  Character. Schema-qualified habitat table (from
  [`frs_habitat_classify()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat_classify.md)),
  updated in place.

- species:

  Character vector. Species codes to check.

- params:

  Named list from
  [`frs_params()`](https://newgraphenvironment.github.io/fresh/reference/frs_params.md).

- params_fresh:

  Data frame from `parameters_fresh.csv`. A cluster setting left blank
  (NA, or an empty cell) takes its default. For the rearing cluster:
  `cluster_direction` `"upstream"`, `cluster_bridge_gradient` 0.05,
  `cluster_bridge_distance` 10000 and `cluster_confluence_m` 10. For
  spawning: `cluster_spawn_direction` `"both"`,
  `cluster_spawn_bridge_gradient` 0.05, `cluster_spawn_bridge_distance`
  3000 (used where the spawn rule gives no `connected_distance_max`) and
  `cluster_spawn_confluence_m` 10.

- known:

  Character or `NULL`. Schema-qualified known-habitat table with
  `blue_line_key`, `downstream_route_measure`, `upstream_route_measure`,
  `species_code` and `known_col`. `NULL` (default): no trigger, the step
  as
  [`frs_habitat()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat.md)
  runs it. An empty table changes nothing.

- known_col:

  Character. The indicator column of `known` read as spawning. Default
  `"spawning"`.

- known_species:

  Character vector or `NULL`. Species whose rearing cluster takes the
  trigger, in the checks `known_upstream` and the species'
  `cluster_direction` allow. `NULL` (default): every species in
  `species` with `cluster_rearing`.

- known_upstream:

  Character vector or `NULL`. Species whose upstream check (spawning
  upstream of the cluster) takes the trigger. `NULL` (default): every
  species that takes the trigger. What a species left out still takes
  depends on its `cluster_direction`: with `"both"`, the downstream
  check and the protection of a segment that is itself known spawning;
  with `"downstream"`, the downstream check; with `"upstream"`, nothing.

- range_mode:

  Character. How a segment is matched to a known range: `"contain"`
  (default), `"contain_round"` or `"overlap"`, as in
  [`frs_habitat_overlay()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat_overlay.md).

- verbose:

  Logical. Print progress. Default `TRUE`.

## Value

`conn` invisibly.

## Details

The spawning check covers all of a species' spawning, whichever rule
classified it, with one `connected_distance_max`: that of the first
spawn rule carrying `requires_connected`.
[`frs_params()`](https://newgraphenvironment.github.io/fresh/reference/frs_params.md)
refuses a rules file where two such rules differ; `params` built another
way are not checked. With a lake or wetland rear rule, the check is made
against that waterbody.

### Known spawning as a rearing trigger

With `known`, a range-keyed known-habitat table (one row per blue line,
measure range and species, with an indicator column per habitat type, as
[`frs_habitat_overlay()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat_overlay.md)
reads), the segments `known_col` marks count as spawning for the rearing
cluster check, and for no other. The trigger never sets `spawning`
itself; the checks that run after the rearing cluster read the habitat
it leaves. The segments are matched to the known ranges by `range_mode`
(see
[`frs_habitat_overlay()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat_overlay.md)),
and an indicator counts exactly where
[`frs_habitat_overlay()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat_overlay.md)
would set the flag: both read it with the same test.

bcfishpass reads known spawning in its rearing model this way, but not
for every species in every check: its rearing-on-spawning and
rearing-upstream-of-spawning blocks read it for bull trout, chinook,
coho, steelhead and westslope cutthroat, its
rearing-downstream-of-spawning block for bull trout alone, and sockeye
reads none. In
[`frs_cluster()`](https://newgraphenvironment.github.io/fresh/reference/frs_cluster.md)'s
terms that block is the upstream check (spawning upstream of the
cluster). The second example below sets those lists, with
`range_mode = "contain_round"`, bcfishpass's join. Three differences no
argument removes: where known rows overlap with a `1` and a negative
value, bcfishpass takes the minimum and does not trigger, where any `1`
triggers here; bcfishpass's rearing-on-spawning block has no access
test, where here an inaccessible segment has no `rearing` to keep; and
bcfishpass writes coho's known rearing into its coho model, which this
function does not.

Other differences have nothing to do with `known`. Both cluster checks
read spawning in every watershed group `table` holds, where bcfishpass's
queries read one. And for a cluster at a confluence the upstream check
also tries the parent stream, here only where the watershed code has
more than one label (see `confluence_m` in
[`frs_cluster()`](https://newgraphenvironment.github.io/fresh/reference/frs_cluster.md)),
where bcfishpass's queries for bull trout, chinook, coho, steelhead and
westslope cutthroat do so on every code.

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
[`frs_habitat()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat.md),
[`frs_habitat_access()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat_access.md),
[`frs_habitat_classify()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat_classify.md),
[`frs_habitat_models()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat_models.md),
[`frs_habitat_overlay()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat_overlay.md),
[`frs_habitat_predicates()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat_predicates.md),
[`frs_near_river()`](https://newgraphenvironment.github.io/fresh/reference/frs_near_river.md),
[`frs_near_river_specs()`](https://newgraphenvironment.github.io/fresh/reference/frs_near_river_specs.md),
[`frs_network_segment()`](https://newgraphenvironment.github.io/fresh/reference/frs_network_segment.md)

## Examples

``` r
if (FALSE) { # \dontrun{
conn <- frs_db_conn()
params <- frs_params(csv = system.file("extdata",
  "parameters_habitat_thresholds.csv", package = "fresh"))
pf <- utils::read.csv(system.file("extdata", "parameters_fresh.csv",
  package = "fresh"))

# After frs_network_segment() and frs_habitat_classify(): the same
# connectivity step frs_habitat() runs.
frs_habitat_connect(conn, "fresh.streams", "fresh.streams_habitat",
  species = c("BT", "CO"), params = params, params_fresh = pf)

# With known spawning as a rearing trigger, for the species and checks
# bcfishpass reads it in.
frs_habitat_connect(conn, "fresh.streams", "fresh.streams_habitat",
  species = c("BT", "CO"), params = params, params_fresh = pf,
  known = "ws.user_habitat_classification",
  known_species = c("BT", "CH", "CO", "ST", "WCT"),
  known_upstream = "BT", range_mode = "contain_round")

DBI::dbDisconnect(conn)
} # }
```
