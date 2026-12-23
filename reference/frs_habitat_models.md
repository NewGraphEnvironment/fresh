# Which Size Model Each Watershed Group Is Classified On

Habitat rules test stream size by channel width (`"cw"`) or by mean
annual discharge (`"mad"`), and a table says which for each watershed
group. This is the lookup
[`frs_habitat_classify()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat_classify.md)
makes for its `params_method`, for code that has to know the model
without classifying.

## Usage

``` r
frs_habitat_models(wsg_codes, params_method)
```

## Arguments

- wsg_codes:

  Character. Watershed group codes to look up.

- params_method:

  Data frame with columns `watershed_group_code` and `model`, one row
  per group, such as the bundled `parameters_habitat_method.csv`. A
  `model` other than `"cw"` or `"mad"`, or a group listed twice, is an
  error.

## Value

Character vector of `"cw"` and `"mad"`, one per element of `wsg_codes`
and named by it.

## Details

A group the table does not list is `"cw"`, and so is a missing group
code.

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
[`frs_habitat_overlay()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat_overlay.md),
[`frs_habitat_partition()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat_partition.md),
[`frs_habitat_predicates()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat_predicates.md),
[`frs_habitat_species()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat_species.md),
[`frs_near_river()`](https://newgraphenvironment.github.io/fresh/reference/frs_near_river.md),
[`frs_near_river_specs()`](https://newgraphenvironment.github.io/fresh/reference/frs_near_river_specs.md),
[`frs_network_segment()`](https://newgraphenvironment.github.io/fresh/reference/frs_network_segment.md)

## Examples

``` r
# The bundled table puts every group on channel width
method <- utils::read.csv(system.file("extdata",
  "parameters_habitat_method.csv", package = "fresh"))
frs_habitat_models(c("BULK", "MORR"), method)
#> BULK MORR 
#> "cw" "cw" 

# Put the Bulkley on discharge; a group that is not listed stays on width
method <- data.frame(watershed_group_code = "BULK", model = "mad")
frs_habitat_models(c("BULK", "MORR"), method)
#>  BULK  MORR 
#> "mad"  "cw" 
```
