# The near_river Pairs a Set of Species' Rules Ask For

A habitat rule can admit a small stream that lies close to a river (see
`near_river` in
[`frs_habitat_predicates()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat_predicates.md)).
Each such rule names a pair: how large a river has to be, by discharge,
channel width or stream order, and how far down the network it may lie.
This collects the distinct pairs from the spawning and rearing rules of
the species given, as
[`frs_habitat_classify()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat_classify.md)
does before it calls
[`frs_near_river()`](https://newgraphenvironment.github.io/fresh/reference/frs_near_river.md)
once for all of them.

## Usage

``` r
frs_near_river_specs(params, species, models = "cw")
```

## Arguments

- params:

  Named list from
  [`frs_params()`](https://newgraphenvironment.github.io/fresh/reference/frs_params.md).

- species:

  Character vector of species codes.

- models:

  Character. The size models to resolve the pairs under, `"cw"`
  (default), `"mad"` or both. The same rules can ask for different pairs
  under each: a pair measured by `model` is channel width under `"cw"`
  and discharge under `"mad"`, and whether a rule inherits a pair can
  depend on the model too.
  [`frs_habitat_models()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat_models.md)
  says which a watershed group is on.

## Value

Data frame with one row per distinct pair, ordered by its columns:
`measure` (`"discharge"`, `"channel_width"` or `"stream_order"`),
`threshold` (the least size that counts as a river, in the measure's
unit) and `distance_max` (m). No rows when no rule asks for a pair.

## Details

A rule's own pair counts, and so does one it inherits from the
thresholds CSV. A rule with `near_river: false` adds none, and neither
does a species that is not in `params`.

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
[`frs_habitat_connect()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat_connect.md),
[`frs_habitat_models()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat_models.md),
[`frs_habitat_overlay()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat_overlay.md),
[`frs_habitat_partition()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat_partition.md),
[`frs_habitat_predicates()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat_predicates.md),
[`frs_habitat_species()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat_species.md),
[`frs_near_river()`](https://newgraphenvironment.github.io/fresh/reference/frs_near_river.md),
[`frs_network_segment()`](https://newgraphenvironment.github.io/fresh/reference/frs_network_segment.md)

## Examples

``` r
# The bundled rules ask for no pair
params <- frs_params(csv = system.file("extdata",
  "parameters_habitat_thresholds.csv", package = "fresh"))
frs_near_river_specs(params, c("CH", "CO"))
#> [1] measure      threshold    distance_max
#> <0 rows> (or 0-length row.names)

# Let chinook rear in streams within 1 km of a river of at least 3 m3/s
params$CH$rules$rear[[1]]$near_river <- list(discharge_min = 3,
  distance_max = 1000)
frs_near_river_specs(params, c("CH", "CO"))
#>     measure threshold distance_max
#> 1 discharge         3         1000
```
