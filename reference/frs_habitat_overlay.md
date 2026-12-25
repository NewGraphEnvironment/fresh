# Overlay flags from one table onto another

OR-in boolean flags from a source table (`from`) onto an existing
classified table (`to`), purely additively (`FALSE → TRUE` only, never
reversed). Surfaced for the bcfishpass / link blend of rule-based
classification
([`frs_habitat_classify()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat_classify.md))
with manually-curated knowns (`user_habitat_classification.csv`), but
the mechanism is generic: any boolean-flagged source over any
boolean-flagged target.

## Usage

``` r
frs_habitat_overlay(
  conn,
  from,
  to,
  bridge = NULL,
  species = NULL,
  habitat_types = c("spawning", "rearing", "lake_rearing", "wetland_rearing"),
  by = c("blue_line_key", "downstream_route_measure"),
  species_col = "species_code",
  range_mode = c("contain", "contain_round", "overlap"),
  verbose = TRUE
)
```

## Arguments

- conn:

  A
  [DBI::DBIConnection](https://dbi.r-dbi.org/reference/DBIConnection-class.html)
  object.

- from:

  Character. Schema-qualified source table providing the flags to
  overlay. Must follow the canonical shape — see "Source-table shape"
  above.

- to:

  Character. Schema-qualified destination table to UPDATE in place. Must
  have boolean columns named in `habitat_types` plus a `species_code`
  column. Either has the join keys (`by`) directly, or `id_segment` and
  `watershed_group_code` (use `bridge` to resolve).

- bridge:

  Character or `NULL`. Optional schema-qualified segments table
  providing `id_segment` + `watershed_group_code` + the join keys in
  `by` + `downstream_route_measure` + `upstream_route_measure`. When
  provided, switches to a 3-way range join on both keys (the rule is
  `range_mode`), and `to` must carry `watershed_group_code` too. Default
  `NULL` (direct point-match join — `to` must have the join keys).
  **Note:** the range column names are currently hardcoded to FWA
  convention (`downstream_route_measure` / `upstream_route_measure`).
  `from` and `bridge` must both use these names; non-FWA segment schemas
  would need a follow-up parameterisation.

- species:

  Character vector. Species codes to ingest. `NULL` (default) processes
  every species code present in `to`.

- habitat_types:

  Character vector. Habitat-type columns to OR in. Defaults to the four
  standard ones:
  `c("spawning", "rearing", "lake_rearing", "wetland_rearing")`. Each
  must be present in both `to` (as a boolean column) and `from` (as a
  per-row indicator column).

- by:

  Character vector. Columns used to match `from` to either `to` (when
  `bridge = NULL`) or to `bridge` (when bridge supplied). Default
  `c("blue_line_key", "downstream_route_measure")`. In direct mode a
  `by` with `id_segment` must name the other keys `to` carries (see Two
  join modes).

- species_col:

  Character. Name of the column in `from` carrying the species code per
  row. Default `"species_code"`.

- range_mode:

  Character. How a bridge segment is matched to a `from` row's measure
  range: `"contain"` (default, exact containment), `"contain_round"`
  (containment with both sides rounded to the metre, as bcfishpass
  joins) or `"overlap"` (the segment ends more than 1 cm above the
  range's start and starts more than 1 cm below its end). See "Range
  rules". Applies only with `bridge`; any other value without one is an
  error.

- verbose:

  Logical. Print per-species per-habitat summary. Default `TRUE`.

## Value

`conn` invisibly (for piping).

## Details

### Source-table shape

One row per (segment × species). Each row has:

- the join keys named in `by` (default
  `c("blue_line_key", "downstream_route_measure")`)

- a column carrying the species code (named in `species_col`, default
  `"species_code"`)

- one column per habitat type (named in `habitat_types`, default
  `c("spawning", "rearing", "lake_rearing", "wetland_rearing")`)

An indicator column can be integer, text or boolean. A value counts when
its text form, in any case and with spaces around it trimmed, is `true`,
`t` or `1`: integer `1`, boolean `TRUE`, `' T '`. Nothing else does,
`NULL` and negative values included. Only spaces are trimmed, so text
padded with a tab or a line break does not count, and neither does a
`numeric` `1.0`, whose text form is `1.0`.

Sources in other shapes — bcfishpass's pre-2026-04-26 long format
(`habitat_type` rows + `habitat_ind` indicator), or the
per-species-suffixed wide layout (`spawning_sk`, `rearing_sk`) —
transform first via a SQL view or `data-raw/` script, then call overlay.
Shape-translation lives with the consumer.

### Two join modes (`bridge`)

- **Direct (`bridge = NULL`)** — the `to` table has the join keys
  directly. SQL does `to.<by> = from.<by>` (point match). A `by` holding
  `id_segment` must also hold `watershed_group_code` when `to` carries
  it, `linear_feature_id` when both `to` and `from` carry it, and
  `downstream_route_measure` and `upstream_route_measure` when both
  carry those: `id_segment` is at most unique within a watershed group,
  so the short key would update every group holding the same id, and a
  row kept from an earlier cut of a stream can hold the id of another
  stretch. Such a call is refused. The default point join needs none of
  them.

- **Bridged (`bridge = "<segments_table>"`)** — the `to` table is keyed
  by `(id_segment, watershed_group_code)` (e.g. `fresh.streams_habitat`)
  and lacks the geographic keys in `by`. The bridge table provides the
  link, with `id_segment`, `watershed_group_code` and the range columns.
  SQL does a 3-way join:

      to.id_segment = bridge.id_segment
      AND to.watershed_group_code = bridge.watershed_group_code
      AND to.linear_feature_id = bridge.linear_feature_id   -- when both carry it
      -- when both also carry the two route measures, in place of id_segment:
      --   to.downstream_route_measure = bridge.downstream_route_measure
      --   AND to.upstream_route_measure = bridge.upstream_route_measure
      AND bridge.<by[1]> = from.<by[1]>
      AND <the range rule, range_mode>

  A range rule, not a point match — covers the case where one `from`
  row's `[drm, urm]` range maps to multiple bridge segments (e.g. when
  other break sources fall inside the range). The join matches
  `watershed_group_code` as well as `id_segment`, because `id_segment`
  is at most unique within a watershed group: a `to` table holding
  several groups (as `fresh.streams_habitat` does) has other groups'
  rows at the same `id_segment`, and they are left alone. It also
  matches `linear_feature_id` where both tables carry it: since
  fresh#293 scoped the partition delete to the ground a job reinserts,
  one group can hold **two jobs'** rows with independently derived
  `id_segment` values, and the parent segment is what separates those.
  Where `to` and `bridge` both carry `downstream_route_measure` and
  `upstream_route_measure` as well, as tables
  [`frs_habitat_classify()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat_classify.md)
  writes do, the match is on the parent segment and both measures
  instead of `id_segment`, so a row left from an earlier cut of the
  stream is not updated for another stretch.

### Range rules (`range_mode`, bridged only)

- **`"contain"`** (default) — the segment lies inside the `from` range,
  exact measures:
  `bridge.downstream_route_measure >= from.downstream_route_measure AND bridge.upstream_route_measure <= from.upstream_route_measure`.
  Unchanged from earlier releases.

- **`"contain_round"`** — the same with both sides rounded to the metre
  (cast to `numeric`, so a half metre rounds up), which is how
  bcfishpass joins its known habitat to its streams. It fits a network
  broken at the range ends, where an end that sits a fraction of a metre
  off the segment's own end would otherwise fail exact containment.

- **`"overlap"`** — the segment and the range share some length: the
  segment ends more than 1 cm above the range's start and starts more
  than 1 cm below its end, so a neighbour that only touches a range end
  is not taken, even where its measure overshoots that end by the few
  millimetres Freshwater Atlas measures can (a segment's
  `upstream_route_measure` often lies a little past the next segment's
  `downstream_route_measure`). It fits a network that is not broken at
  the range ends. It credits the whole segment for any part inside the
  range, so a long segment overhangs the range.

The rules are not nested: a sub-metre segment just past a range end,
such as `[200.1, 200.4]` against `[100, 200]`, is taken by
`"contain_round"` and not by `"overlap"`.

Future bridges aren't required to be `fresh.streams` — any table
providing `id_segment` + the join-key columns + range columns works. Use
cases include lake / wetland centerline segments or cottonwood-polygon
segmentations pinned to a hydrology network.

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
[`frs_habitat_partition()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat_partition.md),
[`frs_habitat_predicates()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat_predicates.md),
[`frs_habitat_species()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat_species.md),
[`frs_near_river()`](https://newgraphenvironment.github.io/fresh/reference/frs_near_river.md),
[`frs_near_river_specs()`](https://newgraphenvironment.github.io/fresh/reference/frs_near_river_specs.md),
[`frs_network_segment()`](https://newgraphenvironment.github.io/fresh/reference/frs_network_segment.md)

## Examples

``` r
if (FALSE) { # \dontrun{
# Direct join (target has the keys):
frs_habitat_overlay(conn,
  from = "ws.user_habitat_classification",
  to   = "ws.streams_habitat_keyed")

# Bridged join (target is fresh.streams_habitat, which has no blue line):
frs_habitat_overlay(conn,
  from   = "ws.user_habitat_classification",
  to     = "fresh.streams_habitat",
  bridge = "fresh.streams")

# Source uses a non-canonical shape (e.g. legacy long format):
# transform first via a SQL view, then overlay against the view.
DBI::dbExecute(conn, "
  CREATE OR REPLACE VIEW ws.uhc_canonical AS
  SELECT blue_line_key, downstream_route_measure,
         upstream_route_measure, species_code,
         MAX(CASE WHEN habitat_type = 'spawning'
                  THEN habitat_ind::text END) AS spawning,
         MAX(CASE WHEN habitat_type = 'rearing'
                  THEN habitat_ind::text END) AS rearing
  FROM ws.user_habitat_classification_long
  GROUP BY 1,2,3,4")
frs_habitat_overlay(conn,
  from   = "ws.uhc_canonical",
  to     = "fresh.streams_habitat",
  bridge = "fresh.streams")
} # }
```
