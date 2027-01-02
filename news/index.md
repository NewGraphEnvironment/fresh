# Changelog

## fresh 0.69.0

- [`frs_barriers_minimal()`](https://newgraphenvironment.github.io/fresh/reference/frs_barriers_minimal.md)
  keeps a barrier on every blocked path: every barrier of the input is
  kept, or has a kept one at or below it, whatever the watershed codes
  ([\#435](https://github.com/NewGraphEnvironment/fresh/issues/435)). On
  a line whose local codes do not rise going upstream, two barriers
  could each count as upstream of the other, and both were deleted, so a
  segment above them read as accessible. Now the measure decides between
  two barriers on one line, only a kept barrier removes another, and
  where every barrier left has another below it, the first position is
  kept. Measured on 241 watershed groups, at the default tolerance of 1
  m: barriers come back at 84 places in 19 groups, and no barrier kept
  before is lost. Accessible stream falls by 2.5 to 2.9 km in all, and
  rearing can move either way on a segment that is cut where it was not.
  Barriers that share a position no longer remove each other at any
  tolerance, so a very small one acts as `0` does. The call now needs a
  session that can create temp tables, and one backend throughout (not
  pgbouncer’s transaction pooling), as
  [`frs_point_snap()`](https://newgraphenvironment.github.io/fresh/reference/frs_point_snap.md)
  does. The help example now gives each barrier the codes of the segment
  that holds its measure.

## fresh 0.68.3

- [`frs_cluster()`](https://newgraphenvironment.github.io/fresh/reference/frs_cluster.md),
  and
  [`frs_habitat_connect()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat_connect.md)
  which calls it, no longer keep a habitat cluster at the mouth of a
  top-level river because of spawning on another river
  ([\#428](https://github.com/NewGraphEnvironment/fresh/issues/428)).
  Within `confluence_m` of a mouth the upstream check also tries the
  parent stream, and now does so only where the watershed code has more
  than one label: a code such as `100` has no parent, and the check then
  took any river whose code sorts above as upstream. Spawning on the
  cluster’s own river still counts, and a cluster at a tributary’s mouth
  is still kept by spawning above it on the river it joins. In the Lower
  Fraser group (LFRA), run on link’s `default` and `bcfishpass` bundles,
  no flag changed. Elsewhere a cluster whose only spawning is on another
  river loses its mark.

## fresh 0.68.2

- [`frs_barriers_minimal()`](https://newgraphenvironment.github.io/fresh/reference/frs_barriers_minimal.md)
  with `tolerance = 0` keeps barriers that share a position; it deleted
  all of them, so access above them was not blocked
  ([\#432](https://github.com/NewGraphEnvironment/fresh/issues/432)).
  Rows with one `blue_line_key` and one `downstream_route_measure` are
  no longer compared with each other, whatever their codes, and a
  barrier downstream of them still removes them. Nothing changes at the
  default of 1 m, or at any other tolerance above 0. Pass `0` itself
  rather than a very small number, which can act as 0 inside the
  database function without this rule.

## fresh 0.68.1

- No code change: `research/fwa_upstream_predicate.md` no longer says
  the forms of `FWA_Upstream()` that take measures fall back to the
  four-argument rule across blue lines; the longer form has its own test
  there
  ([\#423](https://github.com/NewGraphEnvironment/fresh/issues/423)).
  The comment on the internal stream guards no longer says the traversal
  functions always drop placeholder and no-local-code segments.
- No code change: `Remotes:` asks for gq at v0.25.2, the release link
  asks for, where it named no release
  ([\#430](https://github.com/NewGraphEnvironment/fresh/issues/430)).
  The `link-tests` workflow, which installs what both packages need in
  one step, stopped there because pak refused the two references. An
  install of fresh with its suggested packages now gets that release of
  gq, which two vignettes use for map colours.

## fresh 0.68.0

- **Breaking** for the knowledge package before v0.23.4, and for link
  v0.67.0 to v0.115.0, which already stop on fresh 0.67.0: the internal
  `.frs_near_river_specs()` is gone, and
  [`frs_near_river_specs()`](https://newgraphenvironment.github.io/fresh/reference/frs_near_river_specs.md),
  which did nothing but check `models` and call it, holds the code
  ([\#414](https://github.com/NewGraphEnvironment/fresh/issues/414)).
  The knowledge package calls the export from v0.23.4, the first version
  that does, and link v0.115.1 or later calls it too. The export gives
  the answers it gave, and nothing in a classification changes:
  [`frs_habitat_classify()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat_classify.md)
  passes it only `"cw"` and `"mad"`.
- No code change: each GitHub action the `link-tests` and
  `sync-link-rules` workflows run is named by its commit, and a
  pre-commit hook runs gitleaks on staged changes. Install the hook once
  per clone with `pre-commit install --allow-missing-config`.

## fresh 0.67.0

- The database `docker/` starts is now published on 127.0.0.1; it was
  published on every interface with a login written in the file
  ([\#409](https://github.com/NewGraphEnvironment/fresh/issues/409)).
  `FRESH_DB_BIND` names another address, and `0.0.0.0` opens it again:
  change the login first, and on Docker Engine older than 28.0.0 change
  it anyway. **With a database made before this change, read
  `docker/README.md`, “Ports”, before your next `docker compose up` or
  `run`:** its container keeps the old port until it is recreated, an
  address in `FRESH_DB_PORT` is now refused, and the recreate takes the
  image and data directory your settings give.
- **Breaking:** `frs_habitat_species()` and `frs_habitat_partition()`
  are removed
  ([\#407](https://github.com/NewGraphEnvironment/fresh/issues/407)). A
  script that calls either now stops with an error. Use
  [`frs_habitat()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat.md).
  It is not a drop-in replacement: it takes other inputs, runs the
  connectivity checks after classifying (so habitat can differ), and
  writes one long table, one row per segment and species, rather than
  one table per species.
  [`frs_habitat_access()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat_access.md)
  is unchanged.
- **Breaking** for link v0.56.0 to v0.115.0: the internal
  `.frs_habitat_models()` is gone, and
  [`frs_habitat_models()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat_models.md),
  which did nothing but call it, holds the code
  ([\#387](https://github.com/NewGraphEnvironment/fresh/issues/387)).
  Those releases of link take the internal by name and stop without it,
  so with this fresh use link v0.115.1 or later. The export gives the
  answers it gave. `.frs_near_river_specs()` and `.frs_sql_num()` stay.

## fresh 0.66.0

- `frs_habitat_species()` marks lake rearing by the species’ rules, as
  [`frs_habitat_classify()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat_classify.md)
  does
  ([\#330](https://github.com/NewGraphEnvironment/fresh/issues/330),
  [\#362](https://github.com/NewGraphEnvironment/fresh/issues/362)). An
  accessible segment in a lake or reservoir of at least the lake rule’s
  `lake_ha_min` is `<sp>_lake_rearing`, whatever the channel width;
  before, reservoirs were left out, lakes of any size counted, and the
  channel width had to be in the rearing range. Calls to this function
  return different `<sp>_lake_rearing` and `habitat_type` from this
  release on. A species with no lake rule, or parameters loaded with
  `rules_yaml = NULL`, gets no lake rearing. It is not filtered by
  connection to spawning;
  [`frs_habitat()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat.md)
  filters it for a species whose lake rule carries `requires_connected`.
- [`frs_params()`](https://newgraphenvironment.github.io/fresh/reference/frs_params.md)
  refuses a rules file where two of a species’ spawn rules that carry
  `requires_connected` differ in `connected_distance_max`, one giving it
  and the other not included, and where a spawn rule requires connection
  to anything but `rearing`
  ([\#352](https://github.com/NewGraphEnvironment/fresh/issues/352)).
  [`frs_habitat_connect()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat_connect.md)
  has always read the first such rule and applied it to all of the
  species’ spawning, so the others were silently ignored. The bundled
  rules and link’s load as before.
- A blank `cluster_direction` or `cluster_spawn_direction` in
  `parameters_fresh.csv` takes its default, `"upstream"` and `"both"`. A
  blank cell reads as an empty string when another row fills the column,
  and a run that used it stopped
  ([\#349](https://github.com/NewGraphEnvironment/fresh/issues/349)).
- Writing a whole watershed group from a streams table with no
  `linear_feature_id` into a table that has the column is refused,
  before any row is deleted or written
  ([\#353](https://github.com/NewGraphEnvironment/fresh/issues/353)).
- The connected spawning check sockeye and kokanee take reads their
  rearing segments once instead of once per spawning segment
  ([\#384](https://github.com/NewGraphEnvironment/fresh/issues/384)).
  Its statement took 0.02 to 4.3 s against 0.24 to 4.5 s in the five
  watershed groups timed. Its output does not change.
- The help for
  [`frs_habitat_overlay()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat_overlay.md)
  says which indicator values count
  ([\#351](https://github.com/NewGraphEnvironment/fresh/issues/351)).
  Only spaces are trimmed, so text padded with a tab or a line break
  does not. No behaviour changes.

## fresh 0.65.0

- [`frs_break_find()`](https://newgraphenvironment.github.io/fresh/reference/frs_break_find.md)
  refuses a call that gives both `threshold` and `classes`
  ([\#394](https://github.com/NewGraphEnvironment/fresh/issues/394)).
  Its help said that `classes` won, but the call returned the breaks of
  the one threshold. The refusal comes before the destination table is
  dropped. A call that gives either one alone is unchanged.
- The examples of
  [`frs_feature_find()`](https://newgraphenvironment.github.io/fresh/reference/frs_feature_find.md)
  and
  [`frs_break_validate()`](https://newgraphenvironment.github.io/fresh/reference/frs_break_validate.md),
  and the `subbasin-query` vignette, read fish observations from
  `bcfishobs.observations`, the table bcfishobs fills
  ([\#390](https://github.com/NewGraphEnvironment/fresh/issues/390)).
  They named an older view that it no longer fills, so the examples
  found no fish. The vignette’s map now shows 21 coho observations at 15
  places, where it showed 27 at 8. Nothing else on it changes.
  [`frs_network()`](https://newgraphenvironment.github.io/fresh/reference/frs_network.md)
  no longer has a column preset for the old view
  (`fiss_fish_obsrvtn_events_vw`), so a call that names it without
  `cols` returns all its columns.
- The docker README says that a bare `docker compose` command in a git
  worktree or a second clone of fresh acts on the database the first
  checkout started, and how to run one safely
  ([\#389](https://github.com/NewGraphEnvironment/fresh/issues/389)).

## fresh 0.64.1

- [`frs_feature_index()`](https://newgraphenvironment.github.io/fresh/reference/frs_feature_index.md)
  works on the table
  [`frs_feature_find()`](https://newgraphenvironment.github.io/fresh/reference/frs_feature_find.md)
  writes
  ([\#402](https://github.com/NewGraphEnvironment/fresh/issues/402)).
  That table has no watershed codes, and the call stopped with a
  database error; it now takes each feature’s codes from the stream
  segment the feature lies on, without changing the table, and a message
  counts the features that can be matched on their own blue line only,
  because they lie on no segment or on one with no local code. A
  features table with no ID column is indexed by row position, as the
  help said. A column you name in `col_feature_id` that the table lacks,
  a view with no ID column, and a table with one of the two codes are
  each refused by name, before an existing output table is dropped. A
  table that carries the codes and an ID gives the output it always has.

## fresh 0.64.0

- A habitat row that a species kept from an earlier run can no longer be
  read as a different stretch of stream
  ([\#300](https://github.com/NewGraphEnvironment/fresh/issues/300),
  [\#322](https://github.com/NewGraphEnvironment/fresh/issues/322)). Two
  runs that share a habitat table but classify different species can cut
  the same stream at different places, and matching on `id_segment` took
  one run’s segment for another’s. The tables
  [`frs_habitat_classify()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat_classify.md)
  and
  [`frs_near_river()`](https://newgraphenvironment.github.io/fresh/reference/frs_near_river.md)
  write now carry their segment’s `downstream_route_measure` and
  `upstream_route_measure`, and
  [`frs_cluster()`](https://newgraphenvironment.github.io/fresh/reference/frs_cluster.md),
  [`frs_habitat_connect()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat_connect.md),
  [`frs_habitat_overlay()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat_overlay.md),
  [`frs_order_child()`](https://newgraphenvironment.github.io/fresh/reference/frs_order_child.md)
  and `near_river` rules match on those and `linear_feature_id` wherever
  both tables carry them. Tables without them, such as a network with no
  `linear_feature_id`, are matched on `id_segment` as before.
  - A table that carries the parent segment and both measures gains a
    second unique index, on those, unless its owner keyed it on other
    columns.
  - A habitat table from an earlier release gains the two columns on its
    next write. Rows that write does not replace are matched to no
    segment until their ground and species are classified again, and the
    run that adds the columns gives their count in a message, or says it
    could not take it.
  - Now refused, before anything is written: a streams table with a
    missing measure, or with two segments of one parent at the same
    measures; a streams table without the measures written into a
    habitat or `near_river` table that has them; and
    [`frs_habitat_overlay()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat_overlay.md)
    without `bridge` when `by` holds `id_segment` but not the measures
    both tables carry.
  - [`frs_habitat_predicates()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat_predicates.md)
    gains `near_river_extent`, `FALSE` by default, which returns the
    text it returned before.

## fresh 0.63.1

- `docker compose run --rm loader --bcfishobs` loads fish observations
  into a local fwapg again. It ran a Makefile that bcfishobs no longer
  has, so it stopped after the fwapg load
  ([\#334](https://github.com/NewGraphEnvironment/fresh/issues/334)). A
  new flag, `--bcfishobs-only`, adds or replaces the observations in a
  database that is already loaded, and an unknown argument is refused.
  Read them from `bcfishobs.observations`.
- The tests that depend on fwapg fixes check each fix on its own, so a
  database with one of them runs that fix’s test
  ([\#336](https://github.com/NewGraphEnvironment/fresh/issues/336)). No
  package code changes.

## fresh 0.63.0

- [`frs_break_find()`](https://newgraphenvironment.github.io/fresh/reference/frs_break_find.md)
  gains `exits`, and
  [`frs_habitat()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat.md)
  gains `breaks_gradient_exits`, to also split the network where a
  stream is gentle again above a steep run
  ([\#325](https://github.com/NewGraphEnvironment/fresh/issues/325),
  [\#85](https://github.com/NewGraphEnvironment/fresh/issues/85)). Both
  are off by default, and default output is unchanged.

## fresh 0.62.0

- Three new exports give link, and any other caller, a documented way to
  three answers
  [`frs_habitat_classify()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat_classify.md)
  works out for itself
  ([\#365](https://github.com/NewGraphEnvironment/fresh/issues/365)).
  [`frs_habitat_models()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat_models.md)
  says which size model, channel width or discharge, each watershed
  group is classified on.
  [`frs_near_river_specs()`](https://newgraphenvironment.github.io/fresh/reference/frs_near_river_specs.md)
  lists the distinct `near_river` pairs a set of species’ rules ask for.
  [`frs_sql_num()`](https://newgraphenvironment.github.io/fresh/reference/frs_sql_num.md)
  writes a number as fresh writes a threshold or distance into SQL, so
  that code selecting or deleting
  [`frs_near_river()`](https://newgraphenvironment.github.io/fresh/reference/frs_near_river.md)
  rows by their numbers matches them. No existing function changes.

## fresh 0.61.3

- The lake-adjacent spawning test that sockeye and kokanee take
  ([`frs_habitat_connect()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat_connect.md),
  when `lake_adjacent` is TRUE) computes its kept clusters once.
  PostgreSQL could re-run the cluster aggregate and the lake test once
  per spawning segment upstream of rearing, which took 21 to 146 min on
  the large-lake inputs measured, where the test itself takes seconds
  ([\#382](https://github.com/NewGraphEnvironment/fresh/issues/382)).
  Its output does not change.

## fresh 0.61.2

- The `subbasin-query` vignette shows coho habitat classified on the
  rules bundled since 0.61.0. Its data are rebuilt, and it says that the
  10 km check for lake rearing reads spawning only among the stream
  segments
  [`frs_habitat()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat.md)
  classifies, which here gives the same habitat as classifying the whole
  Bulkley River watershed group
  ([\#376](https://github.com/NewGraphEnvironment/fresh/issues/376),
  [\#372](https://github.com/NewGraphEnvironment/fresh/issues/372)). No
  code changes.

## fresh 0.61.1

- The `fwa-network-query` vignette shows coho habitat classified on the
  rules bundled since 0.61.0. Its data are rebuilt, and it says that the
  10 km connected-spawning check reads spawning only among the segments
  [`frs_habitat()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat.md)
  classifies, which here gives the same habitat as classifying the whole
  Bulkley River watershed group. The `subbasin-query` vignette shows the
  rules bundled up to 0.60.1 until its data are rebuilt
  ([\#374](https://github.com/NewGraphEnvironment/fresh/issues/374),
  [\#376](https://github.com/NewGraphEnvironment/fresh/issues/376)). No
  code changes.

## fresh 0.61.0

**The sample habitat rules follow link’s.** This changes output. -
`inst/extdata/parameters_habitat_rules.yaml`, the rules
[`frs_habitat()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat.md)
classifies on when it is given none, is link’s `default` bundle as of
2026-11-23
([\#348](https://github.com/NewGraphEnvironment/fresh/pull/348)). Coho’s
lake and wetland rules set no area floor, where they were 2 ha and 0.5
ha. For every species with lake or wetland rearing except sockeye and
kokanee, a lake or wetland keeps its `lake_rearing` or `wetland_rearing`
flag only where same-species spawning lies on it or within 10 km
upstream or downstream of it; `rearing` is not filtered this way. Those
species’ lake rules take edge types 1200 to 1475 as well. The
wetland-flow rule (edge types 1050 and 1150) now takes the gradient and
channel width thresholds. Sockeye’s `spawn_connected` sets
`lake_adjacent: false`, so spawning upstream of a rearing lake is
credited without the check that its cluster touches the lake. A call
that passes its own rules YAML is unchanged. - The `habitat-pipeline`
walkthrough keeps its own 2 ha lake area rule and says how
[`frs_habitat()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat.md)’s
rule now differs. The `fwa-network-query` and `subbasin-query` vignettes
show habitat classified with the rules bundled up to 0.60.1 until their
data are rebuilt on the new ones
([\#372](https://github.com/NewGraphEnvironment/fresh/issues/372)). -
The README’s ecosystem table is re-rendered.

## fresh 0.60.1

- The vignettes show fresh’s own coho habitat, classified by
  [`frs_habitat()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat.md)
  (or the walkthrough’s primitives) with the barrier falls in the
  bundled `falls.csv`, and the bundled crossings, rather than
  bcfishpass’s model views. Each is knitted live from data a `data-raw/`
  script builds (against a database fwapg built, plus, for
  `subbasin-query`, one holding the road layers and fish observations),
  so the `.Rmd.orig` sources no longer ship; the walkthrough’s lake
  rearing follows the rules’ lake and reservoir area floor; the
  vignettes cite the Freshwater Atlas watershed layers; and the
  [`frs_channel_width()`](https://newgraphenvironment.github.io/fresh/reference/frs_channel_width.md)
  docs state fwapg’s area input as fwapg computes it
  ([\#345](https://github.com/NewGraphEnvironment/fresh/issues/345),
  [\#340](https://github.com/NewGraphEnvironment/fresh/issues/340),
  [\#346](https://github.com/NewGraphEnvironment/fresh/issues/346),
  [\#341](https://github.com/NewGraphEnvironment/fresh/issues/341),
  [\#342](https://github.com/NewGraphEnvironment/fresh/issues/342)).
- A contract test pins the four fresh internals link calls through
  [`getFromNamespace()`](https://rdrr.io/r/utils/getFromNamespace.html),
  their formals and the return shapes link reads, so a change to any of
  them fails a fresh test
  ([\#329](https://github.com/NewGraphEnvironment/fresh/issues/329)). No
  exported function changes.

## fresh 0.60.0

- The three tables fresh writes now carry a unique key, built on the
  first write to a table that has no unique index or primary key of its
  own:
  [`frs_habitat()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat.md)’s
  `to_streams` on `(linear_feature_id, id_segment)`, the long-format
  habitat table of
  [`frs_habitat_classify()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat_classify.md)
  and
  [`frs_habitat()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat.md)
  on that plus `species_code`, and `<to>_near_river` on that plus
  `measure`, `threshold` and `distance_max`; on a network with no
  `linear_feature_id`, `(id_segment, watershed_group_code)` takes the
  place of the first two. `overwrite = FALSE` over ground the table
  already holds now raises a duplicate-key error and writes nothing,
  where it wrote every row a second time (rows with NULL in a key column
  are not constrained; one way they are written is
  [\#353](https://github.com/NewGraphEnvironment/fresh/issues/353)). A
  table that already holds duplicate keys is refused, with the query
  that lists them, before anything is deleted, and
  [`frs_habitat()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat.md)
  checks an existing `to_streams` before it classifies. A table that
  already carries a unique key, such as link’s persist tables, keeps it
  and gains nothing.
  [`frs_habitat_classify()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat_classify.md)
  classifies a species given twice once
  ([\#218](https://github.com/NewGraphEnvironment/fresh/issues/218),
  [\#322](https://github.com/NewGraphEnvironment/fresh/issues/322)).

## fresh 0.59.0

**Bundled parameters follow bcfishpass.** This changes output. -
`inst/extdata/parameters_fresh.csv` sets `spawn_gradient_min` to 0 for
every species, where it was 0.25%, and clusters bull trout rearing like
chinook, coho, steelhead and westslope cutthroat
(`cluster_rearing = TRUE`, both directions, 5% bridge gradient, 10,000
m, 10 m confluence), where it was not clustered. Both are what
bcfishpass’s habitat SQL does. A
[`frs_habitat()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat.md)
or
[`frs_habitat_classify()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat_classify.md)
run on the bundled defaults gains low-gradient spawning, and in
[`frs_habitat()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat.md),
which runs the connectivity checks, bull trout rearing with no spawning
connected to it is removed. A call that passes its own `params_fresh`,
as link does, is unchanged. The table is built by the new
`data-raw/parameters_fresh.R`
([\#219](https://github.com/NewGraphEnvironment/fresh/issues/219)).

- [`frs_habitat_overlay()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat_overlay.md)
  gains `range_mode`, how a bridged join matches a segment to a source
  range: `"contain"` (the default, exact containment, unchanged),
  `"contain_round"` (containment with both sides rounded to the metre,
  as bcfishpass joins its known habitat) or `"overlap"` (the segment
  ends more than 1 cm above the range’s start and starts more than 1 cm
  below its end, for a network not broken at the range ends; a segment
  that only touches a range end is not taken, even where its measure
  overshoots that end by a few millimetres, as Freshwater Atlas measures
  can)
  ([\#178](https://github.com/NewGraphEnvironment/fresh/issues/178)).

- New
  [`frs_habitat_connect()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat_connect.md),
  the connectivity step
  [`frs_habitat()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat.md)
  runs after classification, exported. Given `known`, a known-habitat
  table, its known spawning keeps a rearing cluster connected as if it
  were spawning; the trigger never sets `spawning` itself, and the
  checks that run after the rearing cluster read the habitat it leaves.
  `known_species` and `known_upstream` say which species and which check
  take it. bcfishpass reads known spawning in its rearing model for bull
  trout, chinook, coho, steelhead and westslope cutthroat, and in the
  check for spawning upstream of rearing for bull trout alone.
  [`frs_cluster()`](https://newgraphenvironment.github.io/fresh/reference/frs_cluster.md)
  gains the primitive underneath, `connect_extra` and
  `connect_extra_upstream`. Neither changes an existing call: given the
  same parameters,
  [`frs_habitat()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat.md),
  [`frs_cluster()`](https://newgraphenvironment.github.io/fresh/reference/frs_cluster.md)
  and the overlay send the same SQL as before
  ([\#189](https://github.com/NewGraphEnvironment/fresh/issues/189)).

## fresh 0.58.0

Fixes [\#310](https://github.com/NewGraphEnvironment/fresh/issues/310),
[\#312](https://github.com/NewGraphEnvironment/fresh/issues/312),
[\#311](https://github.com/NewGraphEnvironment/fresh/issues/311),
[\#21](https://github.com/NewGraphEnvironment/fresh/issues/21),
[\#30](https://github.com/NewGraphEnvironment/fresh/issues/30) and
[\#244](https://github.com/NewGraphEnvironment/fresh/issues/244).

**Readers return 2D geometry.** This changes output. -
[`frs_db_query()`](https://newgraphenvironment.github.io/fresh/reference/frs_db_query.md)
gains `drop_zm = TRUE`, which drops Z (elevation) and M (route measure)
from every geometry column of its result, and the stream, lake and
wetland fetchers forward it. Every reader built on
[`frs_db_query()`](https://newgraphenvironment.github.io/fresh/reference/frs_db_query.md)
now returns 2D geometry: the three fetchers,
[`frs_network()`](https://newgraphenvironment.github.io/fresh/reference/frs_network.md),
[`frs_network_upstream()`](https://newgraphenvironment.github.io/fresh/reference/frs_network_upstream.md),
[`frs_network_downstream()`](https://newgraphenvironment.github.io/fresh/reference/frs_network_downstream.md),
[`frs_point_locate()`](https://newgraphenvironment.github.io/fresh/reference/frs_point_locate.md),
[`frs_point_snap()`](https://newgraphenvironment.github.io/fresh/reference/frs_point_snap.md)
without `to`,
[`frs_watershed_at_measure()`](https://newgraphenvironment.github.io/fresh/reference/frs_watershed_at_measure.md),
[`frs_watershed_split()`](https://newgraphenvironment.github.io/fresh/reference/frs_watershed_split.md),
[`frs_waterbody_network()`](https://newgraphenvironment.github.io/fresh/reference/frs_waterbody_network.md)
and
[`frs_network_prune()`](https://newgraphenvironment.github.io/fresh/reference/frs_network_prune.md).
Pass `drop_zm = FALSE` to
[`frs_db_query()`](https://newgraphenvironment.github.io/fresh/reference/frs_db_query.md)
or a fetcher to keep them. Tables fresh writes are unchanged
([\#30](https://github.com/NewGraphEnvironment/fresh/issues/30)).

- [`frs_db_query()`](https://newgraphenvironment.github.io/fresh/reference/frs_db_query.md)
  takes `params`, a list of values bound to `$1`, `$2`, … in the query,
  so values no longer have to be pasted into the SQL. Binding is by
  position; geometry comes back as `sf` the way it does without
  `params`. The subbasin-query vignette binds its bounding box this way
  ([\#21](https://github.com/NewGraphEnvironment/fresh/issues/21)).
- [`frs_network_features()`](https://newgraphenvironment.github.io/fresh/reference/frs_network_features.md)
  no longer warns “Could not find a simple features geometry column” on
  every call. Its results are unchanged
  ([\#244](https://github.com/NewGraphEnvironment/fresh/issues/244)).
- Scratch tables live in the schema `options(fresh.schema_working)`
  names, `"working"` by default: the `to` defaults of
  [`frs_break_find()`](https://newgraphenvironment.github.io/fresh/reference/frs_break_find.md),
  [`frs_break()`](https://newgraphenvironment.github.io/fresh/reference/frs_break.md),
  [`frs_feature_find()`](https://newgraphenvironment.github.io/fresh/reference/frs_feature_find.md),
  [`frs_feature_index()`](https://newgraphenvironment.github.io/fresh/reference/frs_feature_index.md),
  [`frs_barriers_minimal()`](https://newgraphenvironment.github.io/fresh/reference/frs_barriers_minimal.md)
  and
  [`frs_habitat_access()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat_access.md),
  and every table
  [`frs_habitat()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat.md)
  builds for a job, including on parallel workers
  ([\#310](https://github.com/NewGraphEnvironment/fresh/issues/310)).
- [`frs_habitat()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat.md)
  gains `conn_args`, libpq connection options (for example
  `connect_timeout` or `sslmode`) for its parallel workers’ connections,
  which cannot read back the options `conn` was opened with
  ([\#312](https://github.com/NewGraphEnvironment/fresh/issues/312)).
- The local-fwapg test connection and the `data-raw/` scripts that use
  the `FRESH_PG*` variables ignore `PGHOSTADDR` and `PGSERVICE`, which
  could send them to a different server than `FRESH_PGHOST` names
  ([\#311](https://github.com/NewGraphEnvironment/fresh/issues/311)).

## fresh 0.57.3

Fixes [\#303](https://github.com/NewGraphEnvironment/fresh/issues/303),
[\#255](https://github.com/NewGraphEnvironment/fresh/issues/255),
[\#299](https://github.com/NewGraphEnvironment/fresh/issues/299),
[\#11](https://github.com/NewGraphEnvironment/fresh/issues/11),
[\#227](https://github.com/NewGraphEnvironment/fresh/issues/227),
[\#316](https://github.com/NewGraphEnvironment/fresh/issues/316) and
[\#317](https://github.com/NewGraphEnvironment/fresh/issues/317).
Documentation and scripts only; no function changes.

- The README opens with what fresh is for, lists what has shipped since
  it was last revised (filling missing channel widths from a regression,
  the per-group channel-width or discharge model, lake and wetland
  rearing, snapping a whole point dataset) and drops the roadmap.
  DESCRIPTION says the same, and the reference index groups the
  functions by purpose.
- The vignettes cite fwapg, bcfishpass, Freshwater Atlas layers, the
  fish observation and road data, and R packages from one
  `references.bib`, and their cross-references are prose, which the
  website renders.
- `data-raw/pipeline_wsg.R` needs a watershed group code, and prints its
  usage and exits when given none, rather than running BULK.
- Two `data-raw/` scripts are renamed noun-first: `audit_persist_282.R`
  is now `persist_audit_282.R` (cited in 0.53.0 below) and
  `audit_habitat_293.R` is now `habitat_audit_293.R` (0.54.0).
- `research/fwa_waterbody_key_polygons.md` and
  `research/fwapg_channel_width.md` are re-measured by two new scripts,
  `data-raw/waterbody_key_polygons_check.R` and
  `data-raw/channel_width_check.R`.

## fresh 0.57.2

Fixes [\#333](https://github.com/NewGraphEnvironment/fresh/issues/333).

- [`frs_aggregate()`](https://newgraphenvironment.github.io/fresh/reference/frs_aggregate.md)
  places each point on one FWA segment. A point at or just above a
  segment’s start also lay in the segment below it, since FWA segments
  overlap by up to about a centimetre, and every feature upstream or
  downstream of it was counted once per segment, so sums and counts were
  too high (exactly double where the two segments share their codes). It
  now takes the segment with the highest start, then the lowest id, the
  rule
  [`frs_point_snap()`](https://newgraphenvironment.github.io/fresh/reference/frs_point_snap.md)
  uses. A point at the start of a segment with no local code, where the
  segment below also holds it, now returns no upstream row; before, it
  borrowed that segment’s walk. **This changes output** for points at
  segment starts: in ADMS, 3,531 of the 11,520 segment starts
  ([\#333](https://github.com/NewGraphEnvironment/fresh/issues/333)).

## fresh 0.57.1

Fixes [\#253](https://github.com/NewGraphEnvironment/fresh/issues/253),
[\#68](https://github.com/NewGraphEnvironment/fresh/issues/68),
[\#306](https://github.com/NewGraphEnvironment/fresh/issues/306) and
[\#302](https://github.com/NewGraphEnvironment/fresh/issues/302). No
package code changed.

- `docker/` builds a local fwapg from current fwapg again. `load.sh`
  runs fwapg’s `db/schema.sql`, sets the database `search_path`, then
  runs fwapg’s `db/migrate.sh`; the compose file pins
  `imresamu/postgis:17-3.6.1-trixie` (PostGIS 3.6.1, GEOS 3.13.1),
  overridable with `FRESH_DB_IMAGE`, and takes its container name, port
  and data directory from the environment so a second instance can run
  beside the first. A database built on the old bullseye image keeps it
  with `FRESH_DB_IMAGE` in `docker/.env` until it is moved
  ([\#335](https://github.com/NewGraphEnvironment/fresh/issues/335)).
- [`frs_lake_fetch()`](https://newgraphenvironment.github.io/fresh/reference/frs_lake_fetch.md),
  [`frs_wetland_fetch()`](https://newgraphenvironment.github.io/fresh/reference/frs_wetland_fetch.md)
  and
  [`frs_watershed_at_measure()`](https://newgraphenvironment.github.io/fresh/reference/frs_watershed_at_measure.md)
  now say that a `simplify_m` result depends on the GEOS version (3.11
  and 3.12 to 3.13 give different vertices), and that on GEOS 3.9.0
  under arm64 two calls on one database can differ
  ([\#306](https://github.com/NewGraphEnvironment/fresh/issues/306)).

## fresh 0.57.0

Fixes [\#267](https://github.com/NewGraphEnvironment/fresh/issues/267),
[\#250](https://github.com/NewGraphEnvironment/fresh/issues/250),
[\#251](https://github.com/NewGraphEnvironment/fresh/issues/251),
[\#239](https://github.com/NewGraphEnvironment/fresh/issues/239) and
[\#222](https://github.com/NewGraphEnvironment/fresh/issues/222).

**`lake_rearing` now counts reservoirs.** This changes output. - A
species’ `waterbody_type: L` rule already admitted reservoir lines (FWA
manmade waterbodies) to `rearing`, but its `lake_rearing` bucket read
natural lakes only. Both now read lakes and reservoirs, with the rule’s
`lake_ha_min` on each. On CHWK, CO gains 24 `lake_rearing` lines on 4
reservoirs and BT gains 20 on 2. `accessible`, `spawning`, `rearing` and
`wetland_rearing` are unchanged, and every changed line lies in a
reservoir. - Pipelines that persist `lake_rearing`, link among them, see
this change when they move to this release. - `frs_habitat_species()`,
the older wide-format path, still reads lakes only
([\#330](https://github.com/NewGraphEnvironment/fresh/issues/330)).

**Rules load the same way in every locale.** Under the C or POSIX
locale, the bundled rules file loaded with no rules at all. That file
has one non-ASCII character, in a comment. In other files, everything
after such a character was silently dropped. Rules files are now read as
UTF-8 whatever the session’s locale.

**A rules file that says nothing is no longer read as saying
something.** - A rule key with no value (`key:`, `key: ~`) is refused,
as are empty `channel_width_min_bypass` sub-keys. Before, they were read
as absent, so a file that loaded with one quietly lost that predicate.
`spawn_connected` is unchanged. - `gradient` and `channel_width` must be
a finite `[min, max]` with `min <= max`. A reversed range used to match
nothing without an error. A mixed integer/decimal range such as
`[0, 0.05]`, refused before, is now accepted. - Waterbody-connected
spawning applies no area floor when the rule declares none. It used to
apply 200 ha. Rules that set `lake_ha_min`, including every bundled SK
and KO rule, get exactly the SQL they did before.

**[`frs_col_join()`](https://newgraphenvironment.github.io/fresh/reference/frs_col_join.md)
gives new columns the source’s types.** A subquery’s columns were
created as `text`, so the first numeric comparison on them failed. They
now take the subquery’s types. A table source’s columns keep the types
they had, except `char(n)` and `bit(n)`, which were created one
character (or bit) wide and are now `character varying` and
`bit varying`. An unqualified source name resolves as the update
resolves it, `ltree` and `geometry` columns can be joined, and a column
the source lacks is refused before any column is added. Types carry no
length or precision modifier.

**Writing into an older table.** - A `to_habitat` created before a flag
column existed (`wetland_rearing`) gains that column, and its older rows
read `NULL` there. Before, the write failed after the partition delete.
A flag column that is not boolean is refused before anything is
changed. - `frs_feature_find(append = TRUE, col_id = ...)` adds
`feature_id` to a target created without it, and refuses one that is not
text.

## fresh 0.56.0

Fixes [\#294](https://github.com/NewGraphEnvironment/fresh/issues/294),
[\#308](https://github.com/NewGraphEnvironment/fresh/issues/308) and
[\#277](https://github.com/NewGraphEnvironment/fresh/issues/277).

**A shared `to_barriers` table keeps each watershed group’s gradient
barriers at that group’s own classes.** - Barrier detection reads every
segment of a blue line, so a job’s barriers covered the whole line,
including the neighbouring group’s part.
[`frs_habitat()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat.md)
deleted and rewrote `to_barriers` by `blue_line_key`, so the last group
to run on a line owned every group’s barriers on it, at classes built
from its own species. Nothing was deleted without being put back; the
classes were wrong. Measured: 108 of the 157 mainstem lines that span
groups join groups with different thresholds, and on 5 of 12 sampled
lines the second group’s run changed the first group’s barriers, 41 of
126 positions (`data-raw/barrier_span_294.R`). - Each barrier now
carries the `linear_feature_id` and `watershed_group_code` of the
segment it falls on. A job deletes and writes only the barriers on its
own segments, keyed by `linear_feature_id` as `to_streams` is, in one
transaction. Each segment’s top is taken from the next segment’s start,
because the Freshwater Atlas’s `upstream_route_measure` can stop
millimetres short of it, which would otherwise leave a barrier rounded
into the gap unkeyed and unwritten. A custom AOI is scoped the same way.
Barriers on the rest of a line are written only by the job that covers
that part. - A `to_barriers` table written by an earlier release has no
key, so its rows could never be replaced: the run refuses it before
deleting anything. Drop it and re-run.

**A network with no watershed group is refused instead of being
classified and never read.** - Every read that matches a habitat or
`near_river` row to its segment compares `watershed_group_code`, and
`NULL = NULL` is not true in SQL. On a network whose segments had no
group, `near_river` rules never passed, the connectivity passes did
nothing and `frs_cluster(species = NULL)` found no species, all without
an error. -
[`frs_habitat_classify()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat_classify.md),
[`frs_near_river()`](https://newgraphenvironment.github.io/fresh/reference/frs_near_river.md),
[`frs_cluster()`](https://newgraphenvironment.github.io/fresh/reference/frs_cluster.md),
[`frs_order_child()`](https://newgraphenvironment.github.io/fresh/reference/frs_order_child.md)
and
[`frs_habitat_overlay()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat_overlay.md)
with a `bridge` now refuse a streams table with any NULL group. Before,
only a table carrying `linear_feature_id` was refused. A network with no
watershed groups sets one constant value. Habitat rows already written
for segments with no group have to be rebuilt.

**[`frs_habitat_overlay()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat_overlay.md)
direct mode refuses a join on `id_segment` that leaves out a key.** -
`id_segment` is unique only within a watershed group, so
`by = "id_segment"` against a target holding several groups updated
every group with the same id. A `by` holding `id_segment` must now also
name `watershed_group_code` when the target carries it, and
`linear_feature_id` when both tables carry it. The default join on
`blue_line_key` and `downstream_route_measure` is unchanged.

## fresh 0.55.1

Fixes [\#279](https://github.com/NewGraphEnvironment/fresh/issues/279).
No change to the package’s functions: this release changes its tests.

**Two test runs against one database no longer drop each other’s
tables.** - Every table a live test creates is named
`working.t<run>_<name>`, and every
[`frs_habitat()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat.md)
label `t<run>_<label>`, where `<run>` comes from the R session’s random
tempdir. The helpers are `frs_test_tbl()`, `frs_test_label()`,
`frs_test_label_tbl()` and `frs_test_tbl_parts()`. -
`test-test_table_names.R` fails on a table, index or label name two runs
would share wherever a test can reach a database. Blocks that drive a
`"mock"` connection keep their `working.` literals, since there they are
SQL text. - At the end of a run, anything left under the run id is
dropped and named, as a test that missed its cleanup.

## fresh 0.55.0

Fixes [\#305](https://github.com/NewGraphEnvironment/fresh/issues/305).

**A database host that stops answering now fails the connection instead
of blocking it, so the test gates skip as documented.** -
[`frs_db_conn()`](https://newgraphenvironment.github.io/fresh/reference/frs_db_conn.md)
passed no timeout to libpq, whose waits have no limit by default. A host
that completed the TCP handshake and then went silent blocked the caller
indefinitely, and `skip_if_no_conn()` only turns an error into a skip. A
long validation run spent 7 h 31 m inside one site before it was
killed. -
[`frs_db_conn()`](https://newgraphenvironment.github.io/fresh/reference/frs_db_conn.md)
gains `connect_timeout`, resolved like the other fields: the argument,
then `PGCONNECT_TIMEOUT`, then 10 s. It also passes TCP keepalive timing
(60 s idle, 10 s between probes, 6 probes), so a dead established
connection is noticed in about two minutes rather than the operating
system’s default of about two hours. A new `...` passes any other libpq
keyword and replaces a default of the same name (`NULL` removes one). A
“Timeouts” section in its help says what is not bounded: long queries,
data already in flight, the far end of a local SSH tunnel. -
[`frs_habitat()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat.md)’s
parallel workers connect with the same bounds. - `tcp_user_timeout` is
deliberately not a default: libpq before PostgreSQL 12 refuses the
keyword, and every connection would then fail. Pass it through `...` on
Linux to bound unacknowledged data. - Whole numbers given as doubles
reach libpq as integers. RPostgres sent `tcp_user_timeout = 300000` as
`"3e+05"`, which libpq refused. A `connect_timeout` outside integer
range is refused rather than sent as `"NA"`.

## fresh 0.54.0

Fixes [\#293](https://github.com/NewGraphEnvironment/fresh/issues/293).

**A custom-AOI run no longer deletes whole watershed groups from the
shared habitat and `near_river` tables.** -
[`frs_habitat_classify()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat_classify.md)
read the watershed groups its working table mentioned and deleted each
one **whole** from `to`, then inserted only the AOI’s own rows. In WSG
mode that is a clean replace. In custom-AOI mode the working table holds
only the AOI’s segments while the groups it names extend far beyond it,
so every row those groups held outside the AOI went, with nothing to put
it back and no error.
[`frs_near_river()`](https://newgraphenvironment.github.io/fresh/reference/frs_near_river.md)
had the identical statement, and its target is derived from `to`, so a
shared `to` made it shared too. - Both targets now carry
`linear_feature_id` when the streams table does, and the delete keys on
it through the chooser 0.53.0 added for `to_streams` — the only key
measured correct against both generations of these tables, and the only
one that also clears sub-segments an earlier run broke at different
measures.
[`frs_habitat_classify()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat_classify.md)
and
[`frs_near_river()`](https://newgraphenvironment.github.io/fresh/reference/frs_near_river.md)
take a new `wsg_code`: `NULL`, the default, replaces only the ground the
working table holds, and a group code asserts the job covers that group
in full, which the call checks against the table rather than taking on
trust. - A custom-AOI delete is also scoped to the species the call
classifies, which is what `overwrite`’s documentation already promised:
a run for one species no longer removes another’s rows for the same
ground. A whole-group delete deliberately is **not** so scoped — it
stays a wholesale replace, because it is the repair path for a group an
earlier release emptied, and scoping it by species would leave rows for
a species no longer modelled holding a NULL key for ever, which no later
run could address. - The delete and the inserts are one transaction, run
after the accessibility tables are built rather than before.
Autocommitted separately, anything that stopped the pair in between — a
`statement_timeout`, a cancelled query, a dropped connection — left the
partition deleted and not written back, which is this issue’s loss
reached another way. Not one statement: a data-modifying CTE puts both
under one command id, so the insert’s uniqueness check still sees the
rows the delete is removing. - Measured before the fix, on the shared
instance (2026-11-02; the counts move as other work creates tables, the
shape does not): of 221 habitat tables **none** was shared across
watershed groups, so no habitat table had suffered the loss; of 114
`near_river` tables **20** were, across 2 to 125 groups. A deleted group
there is rebuilt by the next run of that group, but until then a
classify over another group reads a table missing those rows, so every
`near_river` predicate silently fails and the habitat written is
under-classified. `data-raw/audit_habitat_293.R` re-derives this against
any instance, finding the tables by their columns rather than their
names. - The issue said the rows deleted would outnumber the rows
written. They do not: on the documented AOI the job holds 50,808 of the
69,956 FWA segments in the five groups it touches, so it deletes 19,148
rows per species it does not put back — 0.38 per row written. The defect
was as described; its size was not.

**Narrowing the delete is what made the reads need the same key.** - The
whole-group delete was the reason `(id_segment, watershed_group_code)`
was a sound key for *reading* a shared habitat or `near_river` table:
after a job ran, the table held no other job’s rows for that job’s
groups. It can now, with ids derived independently — of one measured
job’s 275 derived `id_segment` values, 81 equalled a real
`linear_feature_id` **in its own watershed group**. The canonical case
is the repair this release recommends: a whole-group run, then a
custom-AOI run inside it. - Every match between a habitat row and a
stream segment in fresh is therefore built by one internal helper, which
adds the parent segment where both tables carry it. That covers the
connectivity and clustering passes,
[`frs_order_child()`](https://newgraphenvironment.github.io/fresh/reference/frs_order_child.md),
and
[`frs_habitat_overlay()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat_overlay.md)‘s
bridge mode; the cluster tables carry the parent so their write-back
pins on it too, and the per-species and per-pass row counts are scoped
by the delete key rather than by the watershed group, which would now
over-report. Two tests enumerate the parsed functions: one fails on any
site that still spells a join inline, the other on any of the 19 helper
calls that builds a key with the parent segment switched off — which the
first cannot see, since such a call spells no join of its own.
[`frs_habitat_overlay()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat_overlay.md)’s
direct mode keys on the caller’s `by` and remains
[\#277](https://github.com/NewGraphEnvironment/fresh/issues/277)’s
question. -
[`frs_habitat_predicates()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat_predicates.md)
takes `near_river_lfid`, and **requires it whenever `near_river_table`
is given**: the function is pure and cannot look at the tables, so a
default would hand a caller re-deriving the predicate 0.53.0’s short key
by omission while the table it reads has begun holding two jobs’ rows.
`FALSE` builds exactly the predicate 0.53.0 built;
[`frs_habitat_classify()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat_classify.md)
passes `TRUE` when both tables carry the column. Callers that pass a
table — link’s habitat validator among them — need the one-line
addition.

**Migrating a table written before this release.** - No habitat or
`near_river` table written before this release carries
`linear_feature_id`. A habitat table is given it on the next run and
then refused while any row still holds NULL for it, since such a row is
one no partition delete can ever address; re-running each watershed
group with `wsg` and no `aoi` backfills it one group at a time. A
`near_river` table is a cache rebuilt from the streams table, so it is
not backfilled: its shape check refuses it on any run, before anything
is written, and tells you to drop it and re-run. - The column is added
**only when the streams table has one**.
[`frs_habitat_classify()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat_classify.md)
has never required `linear_feature_id`, so creating it unconditionally
would have refused every network that is not the Freshwater Atlas; those
keep `id_segment`, the only identity they have. - Not fixed: a species’
rows that no later custom-AOI run classifies are not removed by one
(only a whole-group run of their group replaces them), so they keep an
`id_segment` from the numbering of the run that wrote them. Adding the
parent narrows that from “wrong parent segment” to “ambiguous within one
parent”, and closing it is the `id_segment`-at-assignment work, the
sibling of
[\#218](https://github.com/NewGraphEnvironment/fresh/issues/218),
tracked in
[\#300](https://github.com/NewGraphEnvironment/fresh/issues/300).
`research/id_segment_identity.md` carries the measurements and both
limits.

## fresh 0.53.0

Fixes [\#282](https://github.com/NewGraphEnvironment/fresh/issues/282).

**A custom-AOI run no longer deletes rows it will not put back from
`to_streams`.** -
[`frs_habitat()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat.md)
overwrote its partition of `to_streams` by watershed group when given
`wsg`, and by `id_segment` otherwise. `id_segment` does not identify a
row in a shared table, so a custom-AOI run removed rows belonging to
other segments and the `INSERT` after it wrote back only its own. Unlike
the rest of this family, which set a flag wrongly and could be repaired
by re-running the pass, this removed rows from a persisted table with no
error. - A custom AOI now overwrites by **parent segment**,
`linear_feature_id`. An AOI is a row predicate: it selects whole FWA
segments and never truncates one at the AOI boundary, so the run holds
all of the ground each segment it touches covers. Breaking then
subdivides those segments within the run, so deleting the target’s rows
for them and inserting the run’s own is a complete replace. No
`linear_feature_id` spans a watershed group — 0, measured across
`whse_basemapping.fwa_stream_networks_sp` — so the overwrite cannot
reach another group whatever the AOI covers. It also clears sub-segments
an earlier run broke at different measures, which the key originally
proposed for this issue did not. - `(id_segment, watershed_group_code)`
was the proposed fix and is not what shipped. It prevents a cross-group
delete but leaves the collisions that remain, and those turned out to be
**within** one group: of one run’s 275 derived `id_segment` values, 81
each equalled a real `linear_feature_id` in the run’s own watershed
group, and none fell in another group. On a table built by current code
the pair is therefore not unique within a group either. - With `wsg` and
no `aoi`, the watershed-group overwrite is unchanged. It is also the
repair for a table damaged by an earlier release: re-run the affected
group with `wsg` **and no `aoi`**, the whole-group overwrite being
self-healing. A table that also has to gain `linear_feature_id` is
repaired group by group, and until every group has been re-run the rows
of the remaining ones hold NULL for it, which a custom-AOI run refuses
rather than writing past — so finish the migration before mixing the two
modes, or drop the table. `wsg` together with an `aoi` is a subset job —
the AOI is ANDed into the group filter, or for an `sf` AOI replaces it —
and now keys on the parent segment like any other custom AOI. It
previously deleted the whole group and inserted back only the subset, so
narrowing a repair with an `aoi` made the damage larger; that is fixed
here, in the one place the key is decided.
`data-raw/audit_persist_282.R` reports, per group in a persisted
`to_streams`, the FWA segments the table is missing — against every FWA
segment in the group, which is what current code writes, and against the
subset passing `.frs_stream_guards()`, which is what the existing
`fresh.streams` holds. Reading the pair separates a filter from a loss;
either number alone is wrong about one of the two table generations. -
`id_segment` is no longer a fallback for a Freshwater Atlas table. It
remains the key only where neither table carries `linear_feature_id` — a
network that is not the FWA, where it is the only identity available.
One table carrying it while the other does not is an error naming the
table to migrate, rather than a silent fall back to the key this issue
is about.

**One persist path instead of two.** - Both
[`frs_habitat()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat.md)
job paths ran their own copy of the `to_streams` persist, and the copies
had drifted: the sequential one quoted `wsg` through the package’s
quoting helper while the parallel one pasted it into the statement. Both
now call one internal helper, so the key, the quoting and the guards
cannot differ between a serial and a parallel run. - The helper refuses
a `to_streams` equal to the working table the same call builds.
`DELETE ... WHERE col IN (SELECT col FROM <that same table>)` matches
every row against itself, so the table would empty and the `INSERT`
would then read from what it had just emptied. Nothing validated this
before. - It also refuses a target holding rows whose key is NULL, for
whichever of the three keys the run uses. Such a row is matched by no
overwrite, so it survives every run while the run’s own rows are
replaced beside it. A key column this call had to add is one way in — it
holds NULL on every pre-existing row — and the check asks the target
rather than asking whether this call added the column, which would be
true only on the first run. The error carries the row count and how to
repair it. - The overwrite is one transaction rather than a DELETE and
an INSERT autocommitted separately, so a run stopped between them — a
`statement_timeout`, a cancelled query, a dropped connection — no longer
leaves the partition deleted and not written back. Not one statement: a
data-modifying CTE would put both under one command id, so the insert’s
uniqueness check would still see the rows the delete is removing, and
every persisted streams table has a unique index to violate (296 such
tables measured, none without one).

**Documentation.** -
[`frs_habitat()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat.md)’s
`to_streams` entry states the overwrite key per mode, that an AOI
selects whole segments, and the two remaining limits. - `NEWS.md` 0.46.0
says `id_segment` is numbered per working table, restarting each run. It
is not: unbroken segments take their `linear_feature_id`, and only
sub-segments get `max(id_segment) + row_number()`. The released entry
stands as written, since a changelog is history;
`research/id_segment_identity.md` carries both assignment sites and the
measurements, and the conclusion those notes draw — join on
`(id_segment, watershed_group_code)`, never `id_segment` alone — is
still the right one for a persisted table.
[\#295](https://github.com/NewGraphEnvironment/fresh/issues/295) tracks
the rest. - Two siblings found while measuring this one and not fixed
here: [\#293](https://github.com/NewGraphEnvironment/fresh/issues/293),
where a custom-AOI run deletes whole watershed groups from the shared
habitat and `near_river` tables — a larger loss than this one, and not
the same mechanism — and
[\#294](https://github.com/NewGraphEnvironment/fresh/issues/294), where
`to_barriers` is overwritten by `blue_line_key` alone while 259 blue
lines span more than one watershed group, which reaches the `wsg` path
too.

## fresh 0.52.0

Relates to
[\#277](https://github.com/NewGraphEnvironment/fresh/issues/277). Part 3
of three, which completes the fixes it lists; whether
[`frs_habitat_overlay()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat_overlay.md)’s
direct mode should refuse an `id_segment` join without the group stays
open there.

**[`frs_feature_index()`](https://newgraphenvironment.github.io/fresh/reference/frs_feature_index.md)
keys its output on `id_segment` and `watershed_group_code`.** - The
output carried `id_segment` alone, which is unique only within a
watershed group, so a `segments` table holding several groups, such as a
persisted `fresh.streams`, collapsed its groups’ rows at a shared value
into one array, and a caller had no second column to join on. - `to` now
holds one row per segment of `segments`, carries `watershed_group_code`,
and is indexed on both columns. Join it back on both, as the updated
example does. - `segments` must carry `watershed_group_code`. A table
without it is refused by name, before the `DROP` that `overwrite = TRUE`
runs, so an existing `to` stays in place.

## fresh 0.51.0

Relates to
[\#277](https://github.com/NewGraphEnvironment/fresh/issues/277). Parts
1 and 2 of three; part 3 is a schema change and is not in this release.

**[`frs_order_child()`](https://newgraphenvironment.github.io/fresh/reference/frs_order_child.md)
and
[`frs_habitat_overlay()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat_overlay.md)’s
bridged join match `watershed_group_code`.** - Both wrote to a habitat
table through a join on `id_segment` alone, which is unique only within
a watershed group, so against a shared table such as
`fresh.streams_habitat` they flagged habitat `TRUE` in groups the job
never segmented. Both writes are additive, so no count went negative to
show it. -
[`frs_order_child()`](https://newgraphenvironment.github.io/fresh/reference/frs_order_child.md)
matches the group in its `UPDATE`, and its verbose “before” count takes
the shared watershed-group clause, so the count it returns and the lines
it prints are the job’s rather than the whole table’s. -
`frs_habitat_overlay(bridge = )` matches the group in its three-way
join. It now requires `watershed_group_code` on `bridge` and on `to`,
because a caller cannot add it through `by`, which governs the
bridge-to-source join only. The direct mode is unchanged — there the
caller names every join column. -
[`frs_habitat_overlay()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat_overlay.md)
reads a table’s columns with `SELECT * FROM t LIMIT 0` rather than an
`information_schema` lookup by literal schema and table name, which
misses a `pg_temp` table or a mixed-case name. Same resolution
[`frs_habitat_classify()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat_classify.md)
uses; error text and order are unchanged.

## fresh 0.50.1

Closes [\#289](https://github.com/NewGraphEnvironment/fresh/issues/289).
No change to the package’s functions.

**The tie sweep sends its measures exactly.** -
`data-raw/point_snap_tie_sweep.R` sends each measure at 17 significant
digits (`.frs_sql_exact()`), and in each state checks that the database
stores what it was sent. It used one
[`format()`](https://rdrr.io/r/base/format.html) call over the whole
frame, which rounded the CSV measures to 11 decimals. - Re-run against
the same migrations, CSV `fwa_locatealong()` misses are 36 before the
tiebreak migration and 31 after, and five measures now resolve. 0.44.0’s
“four of 23,540 measures now resolve” was measured on the rounded
measures. - The head case is now part of the sweep: of 400 blue lines,
none resolve their own top measure before the migration and 383 after
(`sweep_tops.csv`). `research/fwa_point_snap.md` carries the numbers.

## fresh 0.50.0

Closes [\#274](https://github.com/NewGraphEnvironment/fresh/issues/274).

**Route measures reach the SQL exactly.** -
[`frs_point_locate()`](https://newgraphenvironment.github.io/fresh/reference/frs_point_locate.md)
writes its measure at 17 significant digits. It wrote 15, which for a
stream’s top can name a point past the last segment’s end, and then
`fwa_locatealong()` returned no row. -
[`frs_network()`](https://newgraphenvironment.github.io/fresh/reference/frs_network.md),
[`frs_network_upstream()`](https://newgraphenvironment.github.io/fresh/reference/frs_network_upstream.md),
[`frs_network_downstream()`](https://newgraphenvironment.github.io/fresh/reference/frs_network_downstream.md),
[`frs_network_prune()`](https://newgraphenvironment.github.io/fresh/reference/frs_network_prune.md)
and
[`frs_waterbody_network()`](https://newgraphenvironment.github.io/fresh/reference/frs_waterbody_network.md)
find the segment a measure falls on (`downstream_route_measure <= m`)
with the measure at full precision too, so a measure at a segment’s own
start no longer risks picking the segment before. - These functions now
stop with `<arg> must be a single finite number` when a measure is `NA`,
infinite or not length 1. Before, the value reached the database and
failed there. -
[`frs_wsg_drainage()`](https://newgraphenvironment.github.io/fresh/reference/frs_wsg_drainage.md)
still writes outlet measures at 15 digits. `fwa_downstream()` gives the
same answer at either precision, and the bundled outlet table has at
most 10.

## fresh 0.49.0

Closes [\#286](https://github.com/NewGraphEnvironment/fresh/issues/286).
Relates to
[wet#155](https://github.com/NewGraphEnvironment/wet/issues/155).

**[`frs_lake_fetch()`](https://newgraphenvironment.github.io/fresh/reference/frs_lake_fetch.md),
[`frs_wetland_fetch()`](https://newgraphenvironment.github.io/fresh/reference/frs_wetland_fetch.md)
and
[`frs_stream_fetch()`](https://newgraphenvironment.github.io/fresh/reference/frs_stream_fetch.md)
return the same `sf` on every call to the same database, and can
simplify and clip in PostGIS.** - Each query ends on `ORDER BY` the
table’s unique key (`waterbody_poly_id`, `linear_feature_id`). A new
`order_by` names another table’s key, or `NULL` for none. **`limit = n`
now returns the `n` lowest keys**, not whichever rows came first. -
`simplify_m` simplifies in the database:
`ST_Normalize(ST_SimplifyPreserveTopology())` for lakes and wetlands,
and `ST_SimplifyPreserveTopology()` alone for streams, because
`ST_Normalize()` would reverse a line’s downstream-to-upstream
direction. Both drop M; `area_ha` and `length_metre` stay the stored
values. `frs_watershed_at_measure(simplify_m =)` simplifies a subbasin
once, after the difference. - `aoi` takes a polygon, a watershed group
code or a blue line key and measure, through the same resolver
[`frs_extract()`](https://newgraphenvironment.github.io/fresh/reference/frs_extract.md)
uses, and filters with `ST_Intersects()`. `bbox` stays envelope overlap.
The new arguments come after `limit`, so positional calls keep
working. - Simplified streams were byte-identical across two connections
and across GEOS 3.9.0 and 3.10.2 (BULK and MORR, 52,291 segments).
Across those GEOS versions 46 of 1,754 simplified BULK lakes differed by
1–2 vertices, so record `postgis_full_version()` with a saved result.
`research/fwa_fetch_determinism.md` has the detail.

**Numbers reach the SQL exactly.** -
[`frs_watershed_at_measure()`](https://newgraphenvironment.github.io/fresh/reference/frs_watershed_at_measure.md)
wrote a round blue line key passed as a double as `3.56e+08`, which
matches no fwapg function. Keys now go in as integers, and measures at
full precision, so a measure at a segment’s own start is no longer
rounded below it and returned no watershed. `aoi = list(blk, measure)`
shares the same builder. - An `sf` `aoi`’s WKT is written at 15 digits.
It followed `getOption("digits")`, which at the default 7 rounds BC
Albers x to the metre, so this also changes what
`frs_extract(aoi = <sf>)` sends. - `area_ha_min` in the lake and wetland
fetchers is validated and written exactly.

## fresh 0.48.0

Closes [\#284](https://github.com/NewGraphEnvironment/fresh/issues/284).
Relates to
[link#401](https://github.com/NewGraphEnvironment/link/issues/401).

**`frs_network_features(result = "distinct")` returns, per segment, the
feature IDs upstream or downstream once each, so a caller can ask which
kinds of feature lie there.** - With `feature_id_col` naming a kind (a
species code), each segment gets the set of kinds, sorted by the ID in
its type’s order, in the same list-column shape as `result = "ids"`. It
runs the array walk’s own join, predicate, `aoi` filter and scoped
downstream path, aggregating `array_agg(DISTINCT … ORDER BY …)` with no
ordered subquery. `result = "ids"` and `"exists"` send the same SQL as
0.47.0. - Over every watershed group’s fish records it costs less than
an `"ids"` walk over one group’s own: LFRA 65 → 37 to 39 s, BULK 21 → 8
s, SETN 47 → 44 to 46 s (m1, twice each). One existence walk per species
cost 3 to 7 times more. Evidence is in link’s
`data-raw/logs/obs_province_401/`.

## fresh 0.47.0

Closes [\#281](https://github.com/NewGraphEnvironment/fresh/issues/281).
Relates to
[link#394](https://github.com/NewGraphEnvironment/link/issues/394).

**`frs_network_features(result = "exists")` returns the segments that
have any feature downstream (or upstream), without building the
arrays.** - The result is one row per segment that has at least one
feature, with `<segment_id_col>` and a logical `has_features` that is
always `TRUE`. Segments with none are left out, as with the arrays, so a
caller testing `id %in% result$id` gets the same answer by adding one
argument. A segment whose only features have NULL ids is a row in both
forms. - It runs the array walk’s own join on the same predicate, `aoi`
filter and
[\#272](https://github.com/NewGraphEnvironment/fresh/issues/272) scoped
downstream path, and reduces it to `SELECT DISTINCT` segment ids.
Nothing is aggregated into an array and the walk has no `ORDER BY`.
`result = "ids"`, the default, sends the same SQL as 0.46.0. - On link’s
natural barrier views it is 1.00× (SALR) to 1.24× (SETN) faster end to
end. The saving in seconds grows with the number of segments reached: in
SETN, CH takes 41 s rather than 50 s. Most of the time is the join,
which both forms run. A correlated `EXISTS` was 1.1× to 15× slower than
the join, because it has to drive from the segments. Logs are in
`data-raw/logs/network_features_exists_281/`, from
`data-raw/network_features_exists.R`. `research/fwa_downstream_walk.md`,
“Existence walks”, has the plans.

## fresh 0.46.0

Closes [\#242](https://github.com/NewGraphEnvironment/fresh/issues/242).
Follows
[\#240](https://github.com/NewGraphEnvironment/fresh/issues/240).

**The connectivity passes no longer read or write other watershed
groups’ rows in a shared habitat table.** - `frs_habitat(to_habitat = )`
writes every watershed-group job into one habitat table, and the passes
that run after classification joined it on `id_segment` alone.
`id_segment` is unique only *within* a group — each working table
numbers its segments from `max(id_segment) + row_number()` — so one
group’s pass read and cleared another group’s rows. Every habitat join
in
[`frs_cluster()`](https://newgraphenvironment.github.io/fresh/reference/frs_cluster.md)
(all three directions), `.frs_distance_filter()` and
`.frs_connected_waterbody()` now matches `watershed_group_code` as well,
and every UPDATE is confined to the groups present in `table`.
`.frs_bucket_connected()` already did
([\#240](https://github.com/NewGraphEnvironment/fresh/issues/240)). -
**The worst of them cleared whole groups with no id collision
involved.** `.frs_connected_waterbody()`’s subtractive step named no
group at all: it set `spawning = FALSE` for the species wherever
`id_segment` was not among the ids *this* job qualified, so every group
already in the table lost its spawning. With the shipped parameters SK
and KO reach this path, which made it the live one. -
**`frs_cluster(direction = "both")` was also returning wrong answers for
the group it was processing.** Its downstream trace joined habitat with
a `LEFT JOIN` on `id_segment`, so a colliding row elsewhere in the table
duplicated the traced segment and the running sum of `length_metre`
counted it twice. A cluster inside `bridge_distance` could therefore
read as beyond it. The other group’s rows needed no flags set at all for
this. -
[`frs_cluster()`](https://newgraphenvironment.github.io/fresh/reference/frs_cluster.md)’s
`table` and `habitat` must now carry `watershed_group_code`. Anything
reaching it already needs `wscode_ltree`, `localcode_ltree`,
`blue_line_key`, `watershed_key`, `downstream_route_measure`,
`gradient`, `length_metre` and `linear_feature_id`, so in practice this
is a table from
[`frs_extract()`](https://newgraphenvironment.github.io/fresh/reference/frs_extract.md)
or
[`frs_network_segment()`](https://newgraphenvironment.github.io/fresh/reference/frs_network_segment.md),
which carry it. With `species = NULL` it now resolves only the species
present in `table`’s groups rather than every species in the table. -
On-spawning protection in `frs_cluster(direction = "both")` is now the
predicate `label_connect IS NOT TRUE` on the UPDATE rather than an
`id_segment NOT IN (…)` list read from the whole habitat table, where
another group’s row protected this group’s segment. It assumes
`(id_segment, watershed_group_code, species_code)` is unique in the
habitat table; no index enforces that. - **The progress lines now report
the job rather than the whole table.** The before/after counts are
aggregates with no join to carry the group, so they take a shared clause
instead; a serial multi-watershed-group run was printing another group’s
numbers as this job’s. Eight sites across five functions,
[`frs_habitat_classify()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat_classify.md)’s
included — it writes the shared table rather than reading it, which is
why the first pass at this missed it. - **The published examples no
longer teach the join this release fixes.**
[`frs_habitat_classify()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat_classify.md)’s
example built a view joining `fresh.streams` to `fresh.streams_habitat`
on `id_segment` alone, five lines above its own note that both tables
accumulate across groups — the defect
[\#218](https://github.com/NewGraphEnvironment/fresh/issues/218)
measured, shipped as the recommended recipe. With it, three example
`count(*)` queries that totalled a shared habitat table as though it
were one job’s result, and two prose claims that `id_segment` links the
two tables.
[`frs_feature_index()`](https://newgraphenvironment.github.io/fresh/reference/frs_feature_index.md)’s
output carries no `watershed_group_code` at all, so its example cannot
join on both; it now states the constraint, and widening that schema is
part of
[\#277](https://github.com/NewGraphEnvironment/fresh/issues/277). - Each
pass has a test in which a second group’s rows share `id_segment` values
with the first: it asserts that those rows are untouched, that they
neither rescue nor condemn the first group’s, and that the pass still
keeps and strips what it should. Every one of the 19 predicates was then
restored, one at a time, against a baseline confirmed green and
skip-free: all 19 are caught by a named test.

## fresh 0.45.0

Closes [\#272](https://github.com/NewGraphEnvironment/fresh/issues/272).
Relates to
[\#265](https://github.com/NewGraphEnvironment/fresh/issues/265) and
[link#261](https://github.com/NewGraphEnvironment/link/issues/261).

**`frs_network_features(direction = "downstream", aoi = )` walks only
the features the AOI can reach.** - A feature can be downstream of a
segment only when it is on the segment’s blue line, or when its
watershed code is an ancestor of, or equal to, the segment’s. These are
`fwa_downstream()`’s two criteria. The function now copies the AOI’s
segments into an indexed, analyzed session temp table, admits only the
features that meet either criterion against it, and walks those. The
answer is unchanged: every walk measured returned the same features per
segment. - Before, the join order depended on the tables. Against a
large feature table the planner could probe the AOI’s segments once for
every feature in the table, and with a province-wide segments table it
could leave the segment-driven plan altogether. With
`fresh_default.streams` and link’s barrier views, the v0.44.0 SQL did
not finish in 10 minutes on any CH or BT walk in SALR, LKEL, CHWK or
LSKE. The new form took 0.34 to 8.4 s (mean of two runs), temp table
included (0.07 to 0.7 s). The anthropogenic view went from 0.85-4.5 s to
0.17-1.7 s. Logs are in `data-raw/logs/network_features_272/`, from
`data-raw/network_features_prefilter.R`. link#261 measured these walks
as most of link’s recompute. - **New session requirement.** A scoped
downstream call needs one backend and a session that can create temp
tables, as
[`frs_point_snap()`](https://newgraphenvironment.github.io/fresh/reference/frs_point_snap.md)
does. In a read-only transaction or on a hot standby it now stops with
an error naming the cause. Under transaction pooling the call can fail,
with the same error while building the table or at the walk, when a
statement reaches a different backend from the one holding the temp
table. `aoi = NULL` and `direction = "upstream"` are unchanged and
create nothing. - Each segment’s `feature_ids` now ends its `ORDER BY`
on the feature id in both directions. Ties are therefore ordered the
same way on every run, where before they followed the plan. Within a tie
the order can differ from `bcfishpass.load_dnstr`’s. -
`research/fwa_downstream_walk.md`, “Prefiltering the feature side”, has
the planner mechanism, the alternative that was rejected, and what is
still open (upstream walks; `aoi = NULL` on a table already cut to one
group).

## fresh 0.44.0

Closes [\#266](https://github.com/NewGraphEnvironment/fresh/issues/266).
Relates to
[fwapg#41](https://github.com/NewGraphEnvironment/fwapg/issues/41) and
[link#383](https://github.com/NewGraphEnvironment/link/issues/383).

**[`frs_point_snap()`](https://newgraphenvironment.github.io/fresh/reference/frs_point_snap.md)
breaks an exact distance tie on position, not on the lowest segment
id.** - A tie is a point whose nearest point on two segments is the
vertex they share — common, since any point in the wedge outside a bend
is one. It now goes to the segment with the higher
`downstream_route_measure`: the one *starting* at that vertex, which is
the one a measure there falls on, because measures resolve
`[downstream, upstream)`. `linear_feature_id` breaks what is still tied.
This is fwapg’s rule, so
[`frs_point_snap()`](https://newgraphenvironment.github.io/fresh/reference/frs_point_snap.md)
and `fwa_indexpoint()` now agree on which segment a tie belongs to, and
therefore on its local code — which differs between the two whenever a
tributary joins at the vertex. - Three ordering sites carry it, not the
two the issue named. The lateral’s own `ORDER BY ... LIMIT` is the
load-bearing one: it decides which candidates survive, and is the only
one that matters at `num_features = 1`. - The key is the **raw**
measure, carried out of the lateral as an internal `measure_raw`. The
emitted measure is clamped to a whole metre, and two segments sharing a
vertex on a whole metre clamp to the same value, which would fall
through to `linear_feature_id` and reinstate the old rule. No new column
reaches the caller, and `EXPLAIN` confirms the GiST KNN index-ordered
scan survives the extra key. - Within one stream the rule is positional;
a tie across two blue lines is only deterministic. Of 3,463 ties counted
over 49,725 snapped positions, 440 are within one stream.

**[`frs_migration_trial()`](https://newgraphenvironment.github.io/fresh/reference/frs_migration_trial.md)
applies pending migrations inside a transaction it rolls back.** -
`frs_migration_trial(conn, files, env)` applies the files in one
transaction and defers
[`DBI::dbRollback()`](https://dbi.r-dbi.org/reference/transactions.html)
to `env`’s exit, so a pending fwapg migration can be measured, or tests
run against it, without migrating a database anyone else uses. A
migration’s own `BEGIN;`/`COMMIT;` pair is stripped with line numbers
preserved, and any other transaction control — or any call a rollback
does not undo — is refused before anything runs. - The screen is a small
SQL lexer: comments, string literals, quoted identifiers and
dollar-quoted bodies are blanked to spaces with line breaks kept, so
transaction control is looked for only where the server would execute
it. A plpgsql body’s own `BEGIN` / `END;` is therefore not mistaken for
one, which matters because fwapg’s `db/schema.sql` writes bare `END;`
seven times. An unterminated region is a refusal rather than a guess. -
`env = globalenv()` is refused: there the rollback would be deferred to
the end of the session, holding the migration’s `AccessExclusiveLock`s
unannounced. `withr` moves from Suggests to Imports.

**What fwapg#41 changes on fresh, measured before and after.** -
`data-raw/point_snap_tie_sweep.R` runs fresh’s inputs through three
states — base, the tiebreak migration alone, and both pending migrations
— with each trial rolled back. Logs in `data-raw/logs/indexpoint_266/`;
the report’s body is reproducible, its header is not. **No database is
migrated**: that waits on fwapg#41 / smnorris/fwapg#201. - All 49,725 of
fresh’s own snapped positions resolve in every state. fresh clamps its
measure to a whole metre and no candidate segment has an integer
`upstream_route_measure`, so the head case the migration fixes is not
reachable through
[`frs_point_snap()`](https://newgraphenvironment.github.io/fresh/reference/frs_point_snap.md)
→
[`frs_point_locate()`](https://newgraphenvironment.github.io/fresh/reference/frs_point_locate.md).
It is reachable when a caller passes a segment’s own upstream measure. -
What does move: four of 23,540 measures from `crossings.csv` and
`wsg_outlet.csv` now resolve (named exactly in `sweep_changed.csv`), and
one position stops raising
`line_interpolate_point: 2nd arg isn't within [0,1]`. Every change
belongs to the tiebreak migration. What does not move: 293 of 970
positions error identically in all three states with
`more than one row returned by a subquery used as an expression`, a
pre-existing fwapg defect. - `research/fwa_point_snap.md` carries the
numbers and the reasoning, including why a measure at a stream’s head
could never be placed: the old `fwa_locatealong()` compares bounds
rounded to 4 decimals, so `round(us, 4) > round(us, 4)` is false by
construction.

**Live tests that gate on the database without hiding a stale one.** -
`tests/testthat/test-frs_fwapg_gate.R` pins both changes. They skip,
naming the migration, on a database that predates it;
`FRESH_FWAPG_TRIAL` trials it so they run anyway; and
`FRESH_FWAPG_CURRENT=true` says the database should already be current,
in which case a stale one fails instead of skipping — including one test
that reads committed state on its own direct connection, so neither an
unreachable database nor a rolled-back trial can turn the suite green. -
`tests/testthat/helper-db.R` gains `frs_fwapg_conn()` on `FRESH_PG*`
with the `docker/` defaults. These tests must not reach the shared
instance `PG*` names. See CLAUDE.md, “Testing on alternate hosts”.

## fresh 0.43.0

Closes [\#269](https://github.com/NewGraphEnvironment/fresh/issues/269).
Relates to
[link#326](https://github.com/NewGraphEnvironment/link/issues/326).

**[`frs_order_child()`](https://newgraphenvironment.github.io/fresh/reference/frs_order_child.md)
can apply bcfishpass’s width and gradient tests on its order-1 rearing
exception.** - Two new arguments, both `NULL` by default, so existing
calls are unchanged. `channel_width_max` admits only a direct child
whose width is known and at most the value. `gradient_max` admits only
one whose gradient is at most the value. - bcfishpass’s exception sits
inside the rest of its rearing test (`smnorris/bcfishpass@7f444f1b`,
`load_habitat_linear_bt.sql:88-97`). A line with no width never
qualifies, and neither does one steeper than the rearing maximum. Passed
the species’ rearing width minimum and gradient maximum, the function
applies both tests. - The docs list what the function still leaves to
the caller or does differently: the group’s model (`cw` only), spawning
and connectivity, bcfishpass’s waterbody and edge-type filters for CH,
CO, ST and WCT (three forms), and the `stream_order_max` direct-child
test. - A rules YAML `channel_width_min_bypass` block accepts
`width_known_below_min: true|false`. It is validated as a logical
scalar, and callers read it to pass the two bounds.

## fresh 0.42.0

Closes [\#262](https://github.com/NewGraphEnvironment/fresh/issues/262)
and [\#263](https://github.com/NewGraphEnvironment/fresh/issues/263).

**A river nearby is measured by discharge, channel width or stream
order. Breaking change to
[`frs_near_river()`](https://newgraphenvironment.github.io/fresh/reference/frs_near_river.md).** -
`frs_near_river(conn, table, to, threshold, distance_max, measure = "discharge")`
reads `mad_m3s`, `channel_width` or `stream_order`. A segment smaller
than the threshold by that measure is an origin, and one at least that
size is a target. The rest of the walk is unchanged. - The output table
records `measure` and `threshold` in place of `discharge_min`. A table
written by 0.41.0 stops the call with a message to drop it. - A rule’s
mapping takes exactly one of `discharge_min`, `channel_width_min` or
`stream_order_min`, with `distance_max`. The predicate matches the
measure, the threshold and the distance. - The measures see different
rivers. fwapg’s discharge is missing on some main stems (none of BULK’s
1,118 river-polygon rows carries one), while channel width is modelled
on every river-polygon row. Most lake flow lines carry an order but no
width. - On BULK, each walk by width (20 m) and by order (5) equals, row
for row, the discharge walk on a copy of the table whose `mad_m3s` holds
that measure (`data-raw/near_river_measure_check.R`, logs in
`data-raw/logs/near_river_262/`). The independent reference that checked
the walk in 0.41.0 reads discharge only, so it does not score these.
Each walk takes 13 to 16 s at 1 km on BULK’s 32,472 segments.

**The near-river pair is a threshold, inherited like gradient, width and
discharge.** - `parameters_habitat_thresholds.csv` can carry ten
columns: per stage, `<stage>_river_measure` (`discharge`,
`channel_width`, `stream_order`, or `model`, the default, which reads
width under `cw` and discharge under `mad`), the threshold of each
measure, and `<stage>_river_distance_max`.
[`frs_params()`](https://newgraphenvironment.github.io/fresh/reference/frs_params.md)
stores the pair as `params[[sp]]$near_river`, beside `ranges`. Half a
pair or a bad value stops, and an unknown `*_river_*` column warns. - A
spawn or rear rule that inherits thresholds and has a size test takes
its stage’s pair. Its own mapping overrides the pair, and
`near_river: false` opts it out. A rule with no size test takes no pair,
because the pair would become its only size test. `waterbody_type: R`
rules inherit like stream rules. - The compiler and the walk’s list of
pairs use one resolver, so a pair is walked exactly when a rule reads
it.
[`frs_habitat_classify()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat_classify.md)
collects pairs only from species with a `params_fresh` row, and builds
predicates only for the size models its groups use. It now walks before
it writes the habitat table, so a walk that fails leaves the group’s
habitat rows in place. Its checks of the walk’s inputs, including each
measure’s column and type, run before anything is written. - With the
columns absent or NA, every rule compiles exactly as in 0.41.0. A test
checks this against 0.41.0’s own output for fresh’s bundled rules and
two of link’s bundles. The bundled CSV carries the columns as NA.

## fresh 0.41.0

Closes [\#259](https://github.com/NewGraphEnvironment/fresh/issues/259).

**A habitat rule can admit a small stream near a large river
(`near_river`).** - A spawn or rear rule can carry
`near_river: {discharge_min, distance_max}`. A segment that fails the
rule’s size test (channel width under `cw`, `mad_m3s` under `mad`) then
passes when a segment carrying at least `discharge_min` m³/s lies within
`distance_max` m downstream. The rule’s edge-type, gradient and
waterbody tests still apply, and rules without the key compile exactly
as before. See
[`frs_habitat_predicates()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat_predicates.md). -
New
[`frs_near_river()`](https://newgraphenvironment.github.io/fresh/reference/frs_near_river.md)
measures the distance.
[`frs_habitat_classify()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat_classify.md)
runs it into `<to>_near_river` when any rule asks, one walk for each
distinct pair of discharge and distance, so no rule’s answer depends on
another’s, and keeps that table.
[`frs_habitat_predicates()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat_predicates.md)
gains `near_river_table`. The walk reads `mad_m3s`, so a near_river rule
needs it on the table under either model. - The distance runs from the
segment’s downstream end to the river’s bank. A tributary’s connector
across the river’s polygon is left out, and so is the jump from its
mouth where FWA draws the connector as a side line. Any other gap in the
path, such as a stretch of river outside the table, counts at its
straight length. A row is walked only below the point where the walk
enters it. - Only segments below a discharge are measured at it, so a
river that large passes or fails on its own size test. - Where a
tributary joins its parent follows FWA’s local codes, as in every
downstream trace in fresh, so where a code places a confluence away from
where the lines meet, the distance can differ from a nearest-point walk
either way. - Two consequences to know. A `thresholds: false` rule with
`near_river` has no gradient test unless it carries `gradient:`. Under
`mad`, a species with no MAD range now qualifies through `near_river`
where a river is near. - Limits: the walk sees only the table, one
watershed group, so a river beyond the group’s outlet is not found. A
segment with no local watershed code never walks. That covers most side
channels: 238 of 358 edge-1100 rows in BULK, and 50,280 of 83,642
province-wide. - Checked on BULK at 3 m³/s against an independent
route-measure walk on raw FWA (`data-raw/near_river_check.R`). Of 2,462
sampled segments, every residual falls in a named class: the bank rule,
past the 20 km reach, where the two walks enter a parent line, and a
main-stem row whose local code nests under a tributary’s. None is
unexplained. The walk takes 16 s at 1 km and 73 s at 20 km on BULK’s
32,472 segments.

**`citation("fresh")` cites the Zenodo concept DOI.** `Config/DOI` in
DESCRIPTION holds it, and it resolves to every archived release;
`CITATION.cff` carries it too.

## fresh 0.40.1

No change to the package’s functions. This release exists so the package
has a citable, archived version.

- **Citation.** The maintainer is the author, and New Graph Environment
  Ltd. the copyright holder and funder (`cph`, `fnd` in `Authors@R`) and
  the publisher in `CITATION.cff`. `citation("fresh")` and
  [`knitr::write_bib()`](https://rdrr.io/pkg/knitr/man/write_bib.html)
  give the entry the stable key `fresh`.
- `CITATION.cff` is regenerated from DESCRIPTION by the
  `update-citation-cff` workflow and is kept out of the build tarball.
- The build excludes a git worktree’s `.git` file.

## fresh 0.40.0

Closes [\#247](https://github.com/NewGraphEnvironment/fresh/issues/247).

**[`frs_point_snap()`](https://newgraphenvironment.github.io/fresh/reference/frs_point_snap.md)
snaps a whole dataset in one query and returns `watershed_group_code`.
Breaking change.** - It takes `points`: a data frame with coordinate
columns (`col_x`, `col_y`, `srid`), an `sf` POINT object, or a
schema-qualified table (`col_geom`, with `col_id` required). 1,000
points are one snap query, not 1,000. - It returns the input id
(`col_id`, or `id_point` for the row number) with `blue_line_key`,
`downstream_route_measure`, `watershed_group_code`, `linear_feature_id`,
`wscode_ltree`, `localcode_ltree`, `gnis_name` and `distance_to_stream`,
plus `candidate_rank` when `num_features > 1`. `to =` writes the result
to a table, ready for
[`frs_candidates_pick()`](https://newgraphenvironment.github.io/fresh/reference/frs_candidates_pick.md). -
`col_blk` names a per-row `blue_line_key` hint column. A point with no
hint snaps to any stream. - The default `tolerance` is now 100 m (was
5000 m), the distance bcfishobs accepts for A/B matches. - Every snap
now uses the lateral nearest-neighbour search that
`link::lnk_points_snap()` uses, and the `fwa_indexpoint()` path is gone.
The measure is a whole metre, as in bcfishpass: rounded down, but never
below the segment’s start rounded up. Placeholder (`999.*`) and unmapped
segments are never candidates, and subsurface-flow (1425) segments are
excluded by default (`exclude_edge_types`). Unlike `fwa_indexpoint()`,
edge type 6010 (connectors where a stream leaves and re-enters a
watershed group) is a candidate. - To migrate,
`frs_point_snap(conn, x = lon, y = lat)` becomes
`frs_point_snap(conn, data.frame(x = lon, y = lat))`; add
`tolerance = 5000` to keep the old reach. The old call errors with this
hint. - Parity with `lnk_points_snap()` on all 19,905 PSCIS crossings at
150 m: 18,180 identical picks, 22 equidistant ties (same stream, at most
1 m apart), 11 where link picked a `999.*` placeholder that fresh
excludes, and no other differences
(`data-raw/point_snap_parity_check.R`).

**`frs_feature_find(points = <sf>)` works.** - It always failed, because
it passed the `sf` to the single-point snap. It now snaps through
[`frs_point_snap()`](https://newgraphenvironment.github.io/fresh/reference/frs_point_snap.md),
and `col_id`, `label`, `label_col`, `label_map`, `append` and the stream
scoping to `table` apply as they do for `points_table`. - Both paths
write `feature_id` as text. A `label_map` now works on an integer or
logical `label_col` (map logicals with `"TRUE"` / `"FALSE"` or `"t"` /
`"f"` keys). A call that fails its checks or the snap no longer drops an
existing `to`.

**[`frs_watershed_split()`](https://newgraphenvironment.github.io/fresh/reference/frs_watershed_split.md)
snaps its points in one query.** Its measures are now whole metres. It
no longer snaps to subsurface-flow, placeholder or unmapped segments,
and it can now snap to edge-type 6010 connectors.

## fresh 0.39.0

Closes [\#234](https://github.com/NewGraphEnvironment/fresh/issues/234),
[\#29](https://github.com/NewGraphEnvironment/fresh/issues/29),
[\#28](https://github.com/NewGraphEnvironment/fresh/issues/28).

**New
[`frs_channel_width()`](https://newgraphenvironment.github.io/fresh/reference/frs_channel_width.md)
gives every segment a channel width, first-order streams included.** -
It writes a width predicted from upstream area and mean annual
precipitation, which are joined first with
[`frs_col_join()`](https://newgraphenvironment.github.io/fresh/reference/frs_col_join.md). -
Models: `"poisson2021"` (the model behind fwapg’s `MODELLED` widths),
`"hall2007"` (the VCA bankfull regression flooded uses), or a custom
power law. - By default it fills only NULL widths. Point `to` at a new
column for an independent estimate instead. - `value` assigns a
constant, labelled `ASSIGNED`, to rows with no inputs. - It is not wired
into
[`frs_network_segment()`](https://newgraphenvironment.github.io/fresh/reference/frs_network_segment.md)
/
[`frs_habitat()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat.md),
so bcfishpass parity is unchanged. - Why first-order streams had no
width: fwapg’s regression covers them, and one `stream_order > 1` filter
drops them. Matching fwapg’s stored `MODELLED` values depends on taking
the largest upstream area per watershed-code pair; the docs give the
join. See `research/fwapg_channel_width.md`. Placeholder and unmapped
segments have no inputs
([\#246](https://github.com/NewGraphEnvironment/fresh/issues/246)).

**[`frs_break()`](https://newgraphenvironment.github.io/fresh/reference/frs_break.md)
works again.** - It errored on every call: it passed point-break
arguments that
[`frs_break_find()`](https://newgraphenvironment.github.io/fresh/reference/frs_break_find.md)
dropped when point breaks moved to
[`frs_feature_find()`](https://newgraphenvironment.github.io/fresh/reference/frs_feature_find.md).
[`frs_break()`](https://newgraphenvironment.github.io/fresh/reference/frs_break.md)
now does attribute breaks only. -
[`frs_habitat_access()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat_access.md)
failed whenever `break_sources` was given. It now locates them with
[`frs_feature_find()`](https://newgraphenvironment.github.io/fresh/reference/frs_feature_find.md).

**Habitat-pipeline vignette now includes gradient barriers.** - Its
example code, and the scripts that build its data, had the same stale
call and skipped the watershed codes `frs_classify(breaks =)` needs.
They now go through
[`frs_habitat_access()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat_access.md). -
The cached data had falls-only access. Regenerated: access barriers 4 to
278, accessible 638.0 to 499.0 km of 964.7 km.

**Documentation.** - The `gate` direction is corrected: segments
upstream of a blocking break are inaccessible. -
[`frs_habitat_predicates()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat_predicates.md)
docs now match its input, and its example runs without a database. -
Previously undocumented arguments are documented. `R CMD check` is
clean.

## fresh 0.38.0

Closes [\#237](https://github.com/NewGraphEnvironment/fresh/issues/237).

**A wetland rule’s `wetland_ha_min` now gates `rearing`, not only
`wetland_rearing`.** - The compiler for the main `spawn` / `rear`
predicates read only `lake_ha_min`, so a `waterbody_type: W` rule
admitted wetlands of every size. The floor now comes from the key of the
rule’s type (`lake_ha_min` on `L`, `wetland_ha_min` on `W`) through one
internal reader. The lake / wetland bucket predicates and the
waterbody-connected spawning pass use the same reader. - **Rearing moves
for every bundle with a wetland floor:** fresh’s bundled rules and
link’s `default*` (BT, CH, CO, RB, ST, WCT). The `bcfishpass` bundle has
no `W` rules and is unchanged. On link’s `fresh_default`, persisted
rearing loses at least 40 segments (2.1 km) for NATR BT, 60 (3.1 km) for
PARS BT and 2 for BULK CO. It is “at least” because `cluster_rearing`
reruns on the narrower set. The change is small because the stream rule
already admits most stream edges in wetlands
(`data-raw/logs/rear_wetland_floor_237/`). - The floor holds per rule,
not per predicate. Other rear rules still admit segments in smaller
wetlands, chiefly the
`edge_types_explicit: [1050, 1150], thresholds: false` wetland-flow
rule. For NATR BT, about 307 segments (26.4 km) of rearing sit on
wetland-flow lines in wetlands under 1 ha. That is an upper bound until
`cluster_rearing` reruns. See
[link#311](https://github.com/NewGraphEnvironment/link/issues/311). -
The rules loader now rejects an empty, null, `NA` or `NaN` `lake_ha_min`
or `wetland_ha_min`. Before, an empty value meant no floor and `NA`
compiled to invalid SQL. - For waterbody-connected spawning on a species
whose first lake / wetland rear rule is `W`, the floor is now its
`wetland_ha_min` rather than the 200 ha default. No bundled species
takes that path.

## fresh 0.37.0

Closes [\#240](https://github.com/NewGraphEnvironment/fresh/issues/240).

**Lake and wetland rearing buckets are sized by polygon area, and can
require connected spawning.** - `lake_rearing` / `wetland_rearing` test
polygon membership and the rule’s `lake_ha_min` / `wetland_ha_min` only,
under both `cw` and `mad`. There is no channel-width or discharge test
on the line through the polygon, which sized the inflow rather than the
polygon, and no `cw` fallback to `FALSE` for a species with no rear
width range. **Every bundle’s buckets change on upgrade.** On NATR, BT
lake bucket km go from 310 to 521 and wetland km from 684 to 1,287
(`data-raw/logs/bucket_connected_240/`). - A species’ first rear
`waterbody_type: L` / `W` rule may carry `requires_connected: spawning`
and `connected_distance_max` (m). After classification, a polygon then
keeps the flag only where same-species spawning is on one of its lines,
downstream of an outlet, or upstream of it within that distance. The
polygon is the unit, and `rearing` is unaffected. See
[`frs_habitat()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat.md),
“Lake and wetland rearing”. - On a rear rule, `requires_connected` now
errors at rules load unless it is on the first L / W rule, set to
`spawning`, with a finite distance \> 0. Before, it was accepted and
read by nothing. - The connectivity pass creates a GiST index on the
working table’s `geom` if one is missing and ANALYZEs, which keeps it to
a few seconds per species per watershed group.

## fresh 0.36.3

- README: [wet](https://github.com/NewGraphEnvironment/wet) joins the
  ecosystem table as an open source of the mean annual discharge the
  `mad` habitat rules read. Documentation only.

## fresh 0.36.2

Closes [\#229](https://github.com/NewGraphEnvironment/fresh/issues/229).

- Live integration tests now skip when the database can’t be reached,
  instead of erroring. A new test helper, `skip_if_no_conn()` in
  `tests/testthat/helper-db.R`, attempts a real connection and skips
  with the error text on failure. `test-frs_network_features-live.R`
  uses it in place of checking that a credential env var is set.
  Test-only change.

## fresh 0.36.1

Closes [\#223](https://github.com/NewGraphEnvironment/fresh/issues/223).

- The bundled-rules test
  (`frs_params bundled rules has expected species blocks`) now checks
  rule content instead of rule count and position. It had failed since
  v0.34.0, when link’s `lnk_rules_build()` added a CO lake rearing rule.
  It now finds the `thresholds: false` carve-out by predicate and checks
  R/W/L waterbody coverage, so future rule resyncs won’t break it.

## fresh 0.36.0

Closes [\#213](https://github.com/NewGraphEnvironment/fresh/issues/213).

**[`frs_db_conn()`](https://newgraphenvironment.github.io/fresh/reference/frs_db_conn.md)
reads the standard libpq env vars.** Connection parameters now resolve
as explicit args → `PGHOST` / `PGPORT` / `PGDATABASE` / `PGUSER` /
`PGPASSWORD` (and anything else libpq reads, such as `PGSERVICE` or
`~/.pgpass`) → legacy `PG_*_SHARE` → libpq defaults. Arguments default
to `NULL`, and it no longer
[`stop()`](https://rdrr.io/r/base/stop.html)s when variables are
unset. - `PG_*_SHARE` is a deprecated fallback. It is used only when
none of the standard variables are set, and shows a message once per
session. - The two groups are never mixed, so a `PG_DB_SHARE` name is
never paired with a `PGHOST` host.

**Behaviour change.** On a machine that sets both groups, a bare
[`frs_db_conn()`](https://newgraphenvironment.github.io/fresh/reference/frs_db_conn.md)
now connects to the `PG*` target instead of the `PG_*_SHARE` one. If
`PG*` points at a local fwapg and `PG_*_SHARE` at the bcfishpass tunnel,
code reading `bcfishpass.*` through the default connection now errors
with “relation does not exist”. That includes `frs_params(conn)` and
some `data-raw/` scripts. Point `PG*` at the tunnel or pass arguments
explicitly. -
[`frs_habitat()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat.md)
parallel workers inherit `password = ""` and let libpq read the worker’s
`PGPASSWORD`. Pass `password` when connecting through the legacy
fallback.

The test suite gates DB tests on `.frs_db_available()` and skips
`bcfishpass.*` tests when that schema is absent.

## fresh 0.35.0

Closes [\#220](https://github.com/NewGraphEnvironment/fresh/issues/220).

**Per-watershed-group channel width vs MAD model.**
[`frs_habitat()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat.md)
and
[`frs_habitat_classify()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat_classify.md)
take `params_method`, the bcfishpass `parameters_habitat_method.csv`
table (`watershed_group_code`, `model`). Groups set to `mad` classify on
`mad_m3s` using the CSV `*_mad_min`/`*_mad_max` thresholds in place of
channel width. This covers the CSV-ranges path, rules-path inheritance,
and lake/wetland rearing. -
[`frs_habitat_predicates()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat_predicates.md)
gains `model = "cw" | "mad"`. - The bundled table is all `cw`, so
default outputs are unchanged. Groups missing from `params_method` use
`cw`. - A table spanning both models is classified per row on
`watershed_group_code`. - A `mad` group on a table without `mad_m3s`
stops before any writes.

Under `mad`, fresh follows bcfishpass: - Species with no MAD thresholds
(BT, GR, KO, RB) get no stream habitat from rules that inherit
thresholds. - Rule-level `channel_width` (the river-polygon bypass) is
ignored. - SK/KO lake rearing is based on polygon membership.

Divergences from bcfishpass: - The minimum is inclusive (`BETWEEN`)
where bcfishpass uses a strict `>`. - fresh does not implement
bcfishpass’s `stream_order >= 8` spawning bypass. -
`frs_habitat_partition()` / `frs_habitat_species()` remain cw-only.

**Fix: infinite thresholds.** A blank `*_max` threshold (`Inf` from
[`frs_params()`](https://newgraphenvironment.github.io/fresh/reference/frs_params.md))
now renders as valid SQL. Previously it produced a bare `Inf` token.

## fresh 0.34.0

Closes [\#114](https://github.com/NewGraphEnvironment/fresh/issues/114).

**Streams carry `mad_m3s`.**
[`frs_network_segment()`](https://newgraphenvironment.github.io/fresh/reference/frs_network_segment.md)
and
[`frs_habitat()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat.md)
now join `mad_m3s` (mean annual discharge) from
`whse_basemapping.fwa_stream_networks_discharge`, next to
`channel_width`.

**New `mad` rule predicate.** The rules YAML accepts `mad: [min, max]`,
which compiles to `s.mad_m3s BETWEEN min AND max`. The validator rejects
an empty value, non-numeric entries, the wrong number of values,
non-finite bounds, and a reversed range. - MAD applies only where a rule
asks for it. CSV `*_mad_min`/`*_mad_max` thresholds are still parsed but
never applied or inherited, because the choice between channel width and
MAD is made per watershed group. The bundled method table sets every
group to `cw`, so existing outputs are unchanged. - The per-group switch
is [\#220](https://github.com/NewGraphEnvironment/fresh/issues/220). -
Segments with no modelled discharge (NULL `mad_m3s`) fail a `mad` rule.
Coverage is uneven: the local fwapg has discharge for 123 groups, and
BULK and LDEN are absent entirely.

**Fix: saving `to_streams` in
[`frs_habitat()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat.md).**
It now inserts by column name, and adds any columns missing from a table
persisted by an older run. Previously the save was a positional
`INSERT ... SELECT *` that ran after the per-group DELETE. On an older
table, the new column would have made the insert fail and lost that
group’s rows. A type mismatch on a shared column now stops the run
before anything is deleted.

## fresh 0.33.0

Closes [\#214](https://github.com/NewGraphEnvironment/fresh/issues/214).
Rebuilds
[`frs_wsg_drainage()`](https://newgraphenvironment.github.io/fresh/reference/frs_wsg_drainage.md)
on a per-group outlet **point** and the measure-aware
`whse_basemapping.fwa_downstream()`, replacing the single-ltree ancestry
test introduced in
[\#211](https://github.com/NewGraphEnvironment/fresh/issues/211). That
test was wrong, and the fact that its backing table —
`public.wsg_outlet`, materialized ad-hoc and never committed
([link#227](https://github.com/NewGraphEnvironment/link/issues/227)) —
kept going missing was masking it. A lone ltree cannot order two groups
sharing a stem: all 14 Fraser groups carry wscode `100` and five Skeena
groups carry `400`, so `frs_wsg_drainage(conn, "UFRA")` silently omitted
**LFRA**, the group the entire basin drains through. Province-wide, 62
of 246 groups resolved to an outlet shallower than their own polygon
code, only 167 distinct outlets existed for 246 groups, and equal
outlets fell through to an alphabetical `wsg ASC` tiebreak — which is a
correctness hazard, not just wasted work, because downstream-first
ordering is what makes cross-WSG barrier state settle in a single pass.

Outlets now come from `fwa_stream_networks_sp`, selected as **max stream
order first, then shallowest `wscode_ltree`, then lowest measure**. The
order filter is what removes the polygon slivers that defeated the old
derivation: MORR (Morice) clips a 2-segment, 0 km, order-1 piece of the
Bulkley-coded line `400.431358` alongside 1,236 segments and 275 km of
the order-8 Morice line, and selecting on ltree depth alone picked the
sliver — making the Bulkley appear to drain through the Morice, exactly
inverting the hydrology. FWA carried the “Bulkley” name down through the
confluence, so the larger flow is filed as the tributary; the fixtures
now pin that case by name.

The 246-row table ships as `inst/extdata/wsg_outlet.csv` with a
documented generator at `data-raw/wsg_outlet.R`, and is read by the new
exported
[`frs_wsg_outlets()`](https://newgraphenvironment.github.io/fresh/reference/frs_wsg_outlets.md).
Outlets are passed to the database as a `VALUES` list, so **no table is
required in the target database** — only the `fwa_downstream()` routine.
That removes the `public.wsg_outlet` dependency outright rather than
repairing it. Ordering is now derived from topology (count of groups
downstream) instead of ltree depth. Validated on 12 hydrology fixtures
plus province-wide structural invariants: 0 cycles, 0 self-edges, **0
transitivity violations across 3,537 checks**, 62 coastal terminal
groups, and every non-terminal group reaching one.

Breaking: the `table` argument is replaced by `outlets`, a data frame.
Closures get tighter and more correct —
`frs_wsg_drainage(conn, c("PARS","BULK"))` returns 9 groups where it
previously returned 15, dropping LKEL (a separate tributary), MSKE/USKE
(upstream of the confluence), LBTN (a sibling) and MORR (upstream).

## fresh 0.32.0

Closes [\#211](https://github.com/NewGraphEnvironment/fresh/issues/211).
Adds
[`frs_wsg_drainage()`](https://newgraphenvironment.github.io/fresh/reference/frs_wsg_drainage.md)
— a pure FWA-topology primitive that returns the drainage closure of a
focal set of watershed groups (focal + every WSG they flow through),
ordered downstream-first by outlet ltree depth.

- Promotes the inline closure query from
  `NewGraphEnvironment/link@v0.40.5` `data-raw/study_area_wsgs.R` into a
  reusable, tested function. Pure FWA topology — no species / bundle /
  overrides knowledge — so other fresh consumers (vignettes, ad-hoc R
  sessions, future provincial drivers) can use it without going through
  link.
- Closure predicate `f.outlet <@ w.outlet` against `public.wsg_outlet`
  (ltree-based FWA WSG outlet table). Order
  `nlevel(outlet) ASC, wsg ASC` — most downstream WSGs first,
  alphabetical within a depth. Running per-WSG work in this order
  persists downstream barriers before upstream WSGs read them, which is
  what link’s study-area runner relies on for cross-WSG access flags to
  settle within a single pass.
- Signature
  `frs_wsg_drainage(conn, watershed_group_code, table = "public.wsg_outlet")`
  follows fresh vocabulary (`watershed_group_code`, matches
  `frs_wsg_species` + `frs_stream_fetch`). Table identifier validated
  via `.frs_validate_identifier`; focal codes upper-cased internally and
  quoted via
  [`DBI::dbQuoteLiteral`](https://dbi.r-dbi.org/reference/dbQuoteLiteral.html)
  (no injection surface). Unmatched focal codes warn rather than
  silently drop; all-unmatched errors.
- First consumer: `link::lnk_wsg_resolve`
  ([NewGraphEnvironment/link#207](https://github.com/NewGraphEnvironment/link/issues/207))
  — the link wrapper composes this primitive with the bundle’s
  species-presence filter
  ([\#157](https://github.com/NewGraphEnvironment/fresh/issues/157)) to
  drive `data-raw/study_area_wsgs.R` (and replaces the inline query
  there).
- New `@family wsg` family. `frs_wsg_species` retag deferred to a
  separate concern.
- 11 tests / 14 expectations: 6 arg-validation (no DB), 5 live-DB (gated
  on `PG_DB_SHARE`) covering the 15-WSG PARS+BULK regression baseline,
  focal-order invariance, case-folding, unmatched-focal warning, and
  all-unmatched error. Live-validated against fwapg.

## fresh 0.31.0

Closes [\#207](https://github.com/NewGraphEnvironment/fresh/issues/207).
Adds
[`frs_candidates_pick()`](https://newgraphenvironment.github.io/fresh/reference/frs_candidates_pick.md)
— fourth primitive in the point-handling family (alongside
`frs_point_snap`, `frs_network_features`, `frs_point_match`). Given a
candidates table where multiple rows can share the same key value,
optionally compute a per-row score from a caller-supplied SQL
expression, optionally filter via a caller-supplied WHERE clause, then
keep one row per key via `DISTINCT ON (col_key) ORDER BY ...`.

- Generic over any “score + filter + dedup per key” workflow where
  column-to-column comparisons disambiguate matches: stream-name
  matching, watershed-group agreement, species-code overlap,
  assessment-date proximity, channel-width × stream-order compatibility,
  etc.
- Closes the BULK 5-diff gap from fresh#206 at the dedup-step level.
  Live validation on BULK PSCIS-to-stream selection (using bcfp’s
  pre-computed `pscis_streams_150m` as the scored-candidates input):
  **102 / 102 ref picks byte-identical**, 0 missing. The 4 “extras” are
  bcfp’s downstream `suspect_match` routing filter that lives
  caller-side, not in this primitive.
- Parameter naming follows the `table_<role>` / `col_<role>` /
  `exp_<role>` conventions (link/CLAUDE.md): `table_in`, `table_to`,
  `col_key`, `exp_score`, `exp_filter`, `order_by`.
- Composition: `frs_point_snap(num_features = N)` →
  `frs_candidates_pick(exp_score, exp_filter, order_by)` →
  `frs_point_match(distance_max, tiebreak)` reproduces the bcfp
  PSCIS-build pipeline byte-identically. First consumer: link#154
  (`lnk_pipeline_crossings` PSCIS↔︎modelled auto-snap), which will rewire
  to this three-step composition.
- SQL composition: optional
  `WITH scored AS (SELECT *, (<exp_score>) AS score FROM <table_in>)`
  CTE; `SELECT DISTINCT ON (<col_key>) * FROM (scored | table_in)`;
  optional `WHERE <exp_filter>`;
  `ORDER BY <col_key>, <caller's order_by clauses>`. `col_key` prepended
  to ORDER BY to satisfy PostgreSQL’s DISTINCT-ON requirement. DROP +
  CREATE split into two
  [`DBI::dbExecute`](https://dbi.r-dbi.org/reference/dbExecute.html)
  calls (RPostgres can’t run multi-statement SQL).
- 25 mocked tests covering input validation, identifier sanitization,
  reserved-column collision (when `exp_score` set), SQL composition
  (full path + `exp_score = NULL` variant + `exp_filter = NULL`
  variant), and the existing-`score`-column-allowed-when-exp_score-null
  edge case.

## fresh 0.30.0

Closes [\#206](https://github.com/NewGraphEnvironment/fresh/issues/206).
Adds
[`frs_point_match()`](https://newgraphenvironment.github.io/fresh/reference/frs_point_match.md)
— a third primitive in the point-handling family alongside
`frs_point_snap` (point↔︎stream) and `frs_network_features`
(segment↔︎feature dnstr/upstr). Matches two point datasets along the FWA
stream network within an instream-distance threshold and writes the
joined result to a destination table.

- Generic over any pair of FWA-snapped point datasets (PSCIS↔︎modelled
  crossings, observations↔︎habitat confirmations,
  field-assessed↔︎user-added crossing dedup, etc.). All point inputs must
  already carry `blue_line_key` and `downstream_route_measure` (the FWA
  convention) — typically via `frs_point_snap` upstream.
- Algorithm mirrors bcfp’s `02_pscis_streams_150m.sql` (at
  `smnorris/bcfishpass@v0.7.14-125-g6e9cf1c`, tunnel
  `bcfishpass.log.model_run_id=121` rebuilt 2026-05-05) —
  same-`blue_line_key` join + `ABS(drm_a - drm_b) < distance_max` +
  `DISTINCT ON (table_a_id, blue_line_key) ORDER BY distance_instream ASC NULLS LAST`.
  LEFT JOIN preserves `table_a` rows with no match (their
  `table_b_id_col` ends up NULL).
- Function parameters follow the `table_*` convention from
  link/CLAUDE.md: `table_a` / `table_b` / `table_to` for the three
  tables, `table_a_id_col` / `table_b_id_col` for the ID columns.
- Network-position columns (`blue_line_key`, `downstream_route_measure`)
  hard-coded to the FWA convention. Per-side overrides (à la
  `frs_network_features` v0.29.0) can be added if a real divergence
  appears.
- Write-to-table contract: drops + recreates `table_to` via two separate
  [`DBI::dbExecute`](https://dbi.r-dbi.org/reference/dbExecute.html)
  calls (RPostgres requires one statement per call). Returns `conn`
  invisibly. Different from `frs_point_snap` (returns sf) and
  `frs_network_features` (returns tibble) because the result here is a
  derived *dataset* not a query result, and bcfp’s analog also writes
  table→table.
- Live parity on ADMS PSCIS↔︎modelled at 100m instream: **60 / 60
  (stream_crossing_id, modelled_crossing_id) pairs byte-identical** to
  `bcfishpass.pscis.modelled_crossing_id`. 0 in ours-not-ref, 0 in
  ref-not-ours.
- Live parity on BULK PSCIS↔︎modelled (xref-excluded snap-only subset):
  **77 / 78 ref pairs identical** (98.7% on ref, 5 in ours-not-ref). The
  4–5 BULK edge-case divergences are documented in the function’s
  `@details` — bcfp considers multi-stream candidates within 150m planar
  before settling on (PSCIS, stream), while `frs_point_match` assumes
  the caller has already snapped each PSCIS to one stream. The
  `tiebreak = "planar"` parameter closes the b-side dedup gap (from 6 →
  5 diffs); the remaining 5 are addressed by
  [\#207](https://github.com/NewGraphEnvironment/fresh/issues/207)
  (`frs_candidates_pick`) — a sibling primitive that scores + picks
  per-key from a multi-candidate table. With
  [\#206](https://github.com/NewGraphEnvironment/fresh/issues/206) +
  [\#207](https://github.com/NewGraphEnvironment/fresh/issues/207)
  composed, the bcfp PSCIS-to-stream + PSCIS-to-modelled algorithm
  reproduces byte-identically.
- `tiebreak` parameter (`c("instream", "planar")`) controls the b-side
  dedup metric. Default `"instream"` (`ABS(drm_a - drm_b)`) requires no
  geometry and is self-consistent with the threshold filter. `"planar"`
  (`ST_Distance(a.geom, b.geom)`) mirrors bcfp’s
  `02_pscis_streams_150m.sql` line 190 tiebreak; requires `geom` column
  on both tables.
- 21 mocked tests covering validation (required args, scalar positive
  numeric `distance_max`, identifier sanitization, same-name guard) and
  SQL composition (DROP + CREATE order, DISTINCT ON,
  same-`blue_line_key` join predicate, `distance_max` literal, LEFT
  JOIN, ASC NULLS LAST tiebreak, ID-column carry-through).
- First consumer: link#154
  (`lnk_pipeline_crossings: missing PSCIS↔︎modelled 100m-instream auto-snap layer`)
  which wires this primitive into link’s per-WSG crossings build.

## fresh 0.29.0

Closes [\#204](https://github.com/NewGraphEnvironment/fresh/issues/204).
Two ergonomic upgrades to
[`frs_network_features()`](https://newgraphenvironment.github.io/fresh/reference/frs_network_features.md)
surfaced when wiring it into link’s `lnk_pipeline_access` (link#124).

- Per-side wscode/localcode column overrides. New args
  `segments_wscode_col`, `segments_localcode_col`,
  `features_wscode_col`, `features_localcode_col` (all default
  `"wscode_ltree"` / `"localcode_ltree"`). The original “unified” intent
  in [\#204](https://github.com/NewGraphEnvironment/fresh/issues/204)
  didn’t survive contact with `bcfishpass.observations` (unsuffixed
  `wscode` / `localcode`) joined against `bcfishpass.streams` (`_ltree`)
  — segments and features can have different column conventions on the
  same query. Pass `features_wscode_col = "wscode"` +
  `features_localcode_col = "localcode"` for that case.
- `feature_ids` is now an R list-column of character vectors rather than
  a `pq__text` column of array-literal strings (`"{a,b,c}"`). Callers
  can [`lengths()`](https://rdrr.io/r/base/lengths.html),
  [`lapply()`](https://rdrr.io/r/base/lapply.html), `%in%` directly.
  Empty / NULL arrays parse to `character(0)`. Internal helper
  `.frs_parse_pg_array()` does the parse — limited to unquoted-element
  arrays (the common case for FWA-snapped IDs); arrays containing commas
  or quotes inside elements would need a fuller parser per [PostgreSQL
  arrays
  I/O](https://www.postgresql.org/docs/current/arrays.html#ARRAYS-IO).
- Live parity on ADMS PSCIS barriers: still 1031 / 1031 byte-identical
  to bcfp.
- Live test added covers `bcfishpass.observations` with the per-side
  override — confirms column-resolution succeeds and `feature_ids[[1]]`
  is a character vector of `observation_key` strings, not a `{...}`
  literal.

## fresh 0.28.0

Closes [\#201](https://github.com/NewGraphEnvironment/fresh/issues/201).
Adds
[`frs_network_features()`](https://newgraphenvironment.github.io/fresh/reference/frs_network_features.md)
— a direction-agnostic primitive that returns per-segment arrays of
features at a relative position on the FWA stream network. For each row
in a segments table, the function `array_agg`s feature IDs from a
features table that lie either downstream of, or upstream of, that
segment. Generic over any FWA-snapped point dataset (barriers,
observations, water-quality stations, fish surveys, sediment samples —
anything keyed by
`(blue_line_key, downstream_route_measure, wscode_ltree, localcode_ltree)`).

- Sibling to `frs_network_downstream` / `frs_network_upstream` (which
  are point→segments). New shape: segments→features (per-segment
  arrays).
- `direction = c("downstream", "upstream")` is required (no default).
  [`match.arg()`](https://rdrr.io/r/base/match.arg.html) enforces.
- `aoi` defaults to `NULL` (process all segments). Accepts WSG codes
  today; polygon / ltree forward-compat — will route through
  `.frs_resolve_aoi()` when generalised.
- Output is a 2-column tibble. `feature_ids` is `text[]`; segments with
  zero matches are absent from the output (INNER-JOIN semantics,
  mirroring `bcfishpass.load_dnstr`). Callers wanting
  all-segments-with-NULL can LEFT-JOIN the result back to their segments
  table.
- SQL pattern mirrors `bcfishpass.load_dnstr` exactly:
  subquery-INNER-JOIN feeding outer GROUP BY, with the canonical
  `ORDER BY segment_id, wscode DESC, localcode DESC, drm DESC` triple at
  the subquery level for byte-identical element ordering.
- Live parity test against bcfp’s `streams_dnstr_barriers` for ADMS
  PSCIS barriers: 1031 / 1031 segments byte-identical (mod sort).
- First consumer: link’s `lnk_pipeline_access` (link#124, in flight) —
  composes calls across (source × species) into the bcfp-shape
  `streams_access` table.

## fresh 0.27.6

Set SSD-friendly planner-cost defaults in `docker/docker-compose.yml`:
`random_page_cost=1.1`, `effective_io_concurrency=200`,
`temp_buffers=64MB`. PostgreSQL ships with values calibrated for
spinning rust (4.0 / 1 / 8MB), which biased the planner away from index
scans on segment-keyed lookups (`WHERE blue_line_key = … AND drm <= …`
against `streams_breaks` is the hot path in link’s pipeline). Documents
the new settings in `docker/tuning.md` and notes that the M1/cypher
docker-compose override file (tracked separately) needs the same flags —
compose merges override `command:` lists by replacing the base, not
appending.

## fresh 0.27.5

`channel_width_min_bypass` block schema change: replace single
`stream_order` key with `stream_order_min` + `stream_order_max` to
express child-order ranges. The single key was modeling only
`stream_order = 1` (bcfp parity), but `frs_order_child` always supported
a range — `child_order_min` / `child_order_max` parameters. The new pair
maps directly. Validator rejects the legacy `stream_order` key with
`unknown keys` to flag stale rules.yaml files for regeneration.

Unblocks link’s `dimensions.csv::rear_stream_order_child_min` /
`rear_stream_order_child_max` columns. No behaviour change for
`frs_order_child` itself; this is a YAML schema rename only.

## fresh 0.27.4

Allow optional `distance_max` key inside `channel_width_min_bypass`
block in rules YAML — link uses it to cap the bypass to the lower N
metres of each direct-trib BLK
(i.e. `frs_order_child(distance_max = N)`). Validator accepts a positive
numeric scalar; rejects zero / negative / non-numeric values.

## fresh 0.27.3

Restore `stream_order_max` predicate in
[`frs_order_child()`](https://newgraphenvironment.github.io/fresh/reference/frs_order_child.md)
— the previous patch (0.27.2) removed the
`s.stream_order = s.stream_order_max` filter because the column doesn’t
exist on `fresh.streams`. That was the wrong fix: the predicate is
load-bearing for direct-child semantics. Without it, multi-order BLKs
like a named creek that grows from order-1 headwaters to order-3 mouth
(e.g. Divan Creek, BLK 356353593 in HORS) get their order-1 headwater
segments credited as direct trib mouths of large rivers — they are not.

Fix: derive `stream_order_max` per BLK on the fly via
`MAX(stream_order) OVER (PARTITION BY blue_line_key)` in a CTE, then
apply `s.stream_order = s.stream_order_max` to bound the bypass to
mouth-side reaches only. Same answer as
`bcfishpass.streams.stream_order_max` (which is a stored column there).
Verified against HORS BT — eliminates ~95 km of spurious credit on
multi-order BLK headwaters.

## fresh 0.27.2

Fix
[`frs_order_child()`](https://newgraphenvironment.github.io/fresh/reference/frs_order_child.md)
SQL referencing nonexistent column `s.stream_order_max`. `fresh.streams`
has `stream_order` and `stream_order_parent` from FWA but no
`stream_order_max` — the 0.27.0 SQL failed at execution against any real
database (only the SQL-shape unit tests passed, and they asserted the
broken predicate). Drop the broken predicate; default both
`child_order_min` and `child_order_max` to `1L` when neither is set,
which matches bcfishpass’s hardcoded `stream_order = 1` predicate
exactly. Caller-passed bounds still apply unchanged.

Adds a regression test that scans the emitted SQL across every parameter
combination for `stream_order_max` and fails if it reappears.

## fresh 0.27.1

Patch follow-up to 0.27.0. `.frs_load_rules` validator now accepts the
`channel_width_min_bypass` predicate that link emits to drive
[`frs_order_child()`](https://newgraphenvironment.github.io/fresh/reference/frs_order_child.md)
post-classify (link#96 wiring). Validates that the field is a named
mapping with `stream_order` and `stream_order_parent_min` integer
scalars. Without this patch, link’s emitted rules.yaml fails fast at
[`frs_params()`](https://newgraphenvironment.github.io/fresh/reference/frs_params.md)
with `unknown predicates: channel_width_min_bypass` before any
classification runs.

## fresh 0.27.0

Closes [\#158](https://github.com/NewGraphEnvironment/fresh/pull/193).
New
[`frs_order_child()`](https://newgraphenvironment.github.io/fresh/reference/frs_order_child.md):
post-classification UPDATE that credits direct order-1 (or other)
tributaries of order-N+ rivers with `<label> = TRUE`. Captures the
bcfishpass rearing bypass currently hard-coded in
`model/02_habitat_linear/sql/load_habitat_linear_<sp>.sql` for
BT/CH/CO/ST/WCT — predicate
`cw.channel_width >= rear_channel_width_min OR (s.stream_order_parent >= 5 AND s.stream_order = 1)`.

- Parametric: `parent_order_min` (default `5L` matches bcfp),
  `child_order_min/max`, `distance_max`. Generic on label column
  (`rearing` / `lake_rearing` / `wetland_rearing`).
- Idempotent + additive: `<label> IS NOT TRUE` guard. Never adds rearing
  above an inaccessible barrier: `accessible = TRUE` guard.
- No existing-caller behaviour change. Wiring into link’s pipeline is a
  follow-up PR (link side: `lnk_pipeline_classify` calls
  `frs_order_child` post-classify per-species, gated on
  `dimensions.csv::rear_stream_order_bypass`).

## fresh 0.26.0

Closes [\#191](https://github.com/NewGraphEnvironment/fresh/pull/192).
`.frs_connected_waterbody` Phase 2 (upstream spawn) cluster +
lake-adjacency gate is now opt-out via a `lake_adjacent` parameter on
the rule. Default `TRUE` keeps bcfishpass-parity behaviour
byte-identical for any caller not setting the knob; passing
`lake_adjacent: no` in `<sp>.spawn_connected.lake_adjacent` runs the
relaxed Phase 2 that credits any spawn-eligible segment upstream of and
accessible from a qualifying rearing waterbody. Used by callers that
need to credit upstream tributary reaches not in lake-adjacent clusters
(e.g. NewGraph default-bundle SK methodology — link#87).
`.frs_load_rules` validator updated to accept the new key.

Cross-host testing pattern (m4 ↔︎ m1 over Tailscale, with
[`Sys.setenv()`](https://rdrr.io/r/base/Sys.setenv.html) overrides for
`PG_*_SHARE` to point fresh tests at a host’s local Docker fwapg when
the bcfp tunnel is unavailable) documented in `CLAUDE.md` “Testing on
alternate hosts.”

## fresh 0.25.0

Two bcfishpass-parity fixes surfaced during link’s WSG-coverage
expansion (link’s MORR + KISP runs, 2026-04-30).

**`frs_cluster` phase-1 + confluence-boost interaction**
([\#186](https://github.com/NewGraphEnvironment/fresh/issues/186)).
`.frs_cluster_both` previously excluded on-spawning rearing segments
from the clustering CTE. Removing those segments could shift
`cluster_minimums` into the confluence-boost zone (DRM \<
`confluence_m`) and validate clusters that `bridge_gradient` should
deny. bcfishpass’s path-2 keeps on-spawning segments in clusters, so its
cluster_min stays high and the confluence boost doesn’t fire. Phase-1
protection now lives only in the final `UPDATE` step — on-spawning
segments retain `label_cluster = TRUE` regardless of cluster outcome,
but the cluster boundaries used for phase-2 / phase-3 testing are
unchanged. Reproduction case: MORR ST cluster 502 (Nado Creek +
tributary 360704379, 12.58% gradient between trib confluence and
downstream spawning) — bcfp denies the trib’s rearing-eligible segments;
fresh now matches.

**`.frs_trace_downstream` averaged FWA gradient**
([\#187](https://github.com/NewGraphEnvironment/fresh/issues/187)).
`.frs_trace_downstream` previously used
`whse_basemapping.fwa_downstreamtrace`, an iterator returning
FWA-original `linear_feature_id` rows with feature-averaged gradients.
Localized barriers on a sub-piece of a long FWA feature (e.g. a 7 m, 84%
lake-outlet drop inside an otherwise flat 3 km feature) are invisible to
that approach. Switched to a `FWA_Downstream` predicate join against the
broken streams `table` arg — same pattern `.frs_cluster_both` phase-3
already uses. Localized gradients produced by
[`frs_network_segment()`](https://newgraphenvironment.github.io/fresh/reference/frs_network_segment.md)
are now visible to the trace. New required columns in `origins_sql`:
`wscode_ltree`, `localcode_ltree` (`.frs_connected_waterbody` is the
only caller; updated). Reproduction case: KISP SK at Kitwancool Lake —
bcfp’s `model/02_habitat_linear/sql/load_habitat_linear_sk.sql`
correctly stops at the lake-outlet drop; fresh now matches.

Both fixes tighten link’s bcfishpass-config parity rollup. No API
changes for end users; `.frs_trace_downstream` is an internal helper.
NEWS bump from 0.24.1 → 0.25.0 because behaviour changes are observable
in `frs_habitat_classify` / `frs_cluster` / `frs_habitat` outputs for
any caller running connectivity or cluster-aware classifications.

## fresh 0.24.1

Refresh bundled `inst/extdata/parameters_habitat_rules.yaml` to match
link’s current default-bundle output. The bundled sample had drifted to
pre-`in_waterbody` / pre-`area_only` shape (last synced 2026-04-12)
while link’s bundles evolved through three
[\#69](https://github.com/NewGraphEnvironment/fresh/issues/69) phases.
Sync recovers the canonical sample for any
[`frs_habitat()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat.md)
caller using fresh’s bundled defaults.

Reframe `vignettes/habitat-pipeline.Rmd` as a primitives walkthrough.
Header note up front directs production users to
[`frs_habitat()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat.md)
and link’s rule-based pipeline; vignette body unchanged — primitives are
still useful for debugging, custom pipelines, and understanding what
[`frs_habitat()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat.md)
does internally.

No behaviour change to any exported function.

## fresh 0.24.0

Add `area_only: true` flag to rule grammar — decouples bucket-flag
derivation from the main `rear` predicate
([\#182](https://github.com/NewGraphEnvironment/fresh/issues/182)).

Today, a `waterbody_type: L` or `W` rule placed in a species’ `rear:`
list does two things at once: triggers fresh to derive a `lake_rearing`
/ `wetland_rearing` predicate (the per-segment flag that drives
`lake_rearing_ha` / `wetland_rearing_ha` area rollups), AND OR’s into
the main `rear` predicate (the per-segment `rearing` flag, which drives
linear `rearing_km`). The two effects are coupled, so a user can’t say
“credit the polygon area but exclude polygon-mainlines from linear km.”

This release adds `area_only: true` on a rule. When set, fresh uses the
rule’s predicate to derive the corresponding bucket flag (lake_rearing
or wetland_rearing) but **does not include** the rule in the OR-chain
that builds the main `rear` predicate. Stream-edge rules (with
`in_waterbody: false` from
[\#180](https://github.com/NewGraphEnvironment/fresh/issues/180)) decide
what counts as linear; L/W rules with `area_only: true` decide what
polygons contribute area without double-counting the polygon-mainline as
linear.

- **`area_only: true`** on a `waterbody_type: L|W` rule → rule
  contributes to `lake_rear` / `wetland_rear` predicate derivation only,
  excluded from main `rear` predicate.
- **`area_only: false`** or absent → today’s behaviour (rule contributes
  to both). Backward compatible.
- Validator: requires `waterbody_type: L` or `W` (no bucket flag to
  drive on stream-edge rules or `waterbody_type: R`); rejects
  non-logical / NA / length\>1 values.
- 13 new tests across `test-frs_params.R` (validator) and
  `test-frs_habitat_predicates.R` (decoupling). 167 PASS in those files
  (was 154). Full suite green.

Coordinates with [link#69 phase
2](https://github.com/NewGraphEnvironment/link/issues/69) —
`lnk_rules_build()` will emit `area_only: true` on L/W polygon rule
blocks driven by per-species `rear_lake_area_only` /
`rear_wetland_area_only` columns in `dimensions.csv`. Combined with the
polygon-rule `edge_types_explicit: [1000, 1100]` filter (mainlines
only), this expresses the use-case-2 model: linear excludes
polygon-mainlines, area still rolls up.

## fresh 0.23.1

Hotfix on top of 0.23.0 — register `in_waterbody` with the rules-YAML
validator so emitted rules pass loading.

`.frs_load_rules()` validates each rule entry’s keys against an
allowlist of known predicates (`valid_predicates` in `R/frs_params.R`).
0.23.0 added the predicate at the SQL emission layer
(`.frs_rule_to_sql()`) but missed adding it to the allowlist, so a rules
YAML carrying `in_waterbody:` was rejected by `.frs_load_rules()` before
SQL emission ever ran. This release adds `in_waterbody` to
`valid_predicates`.

- 1 new test: `.frs_load_rules` accepts a YAML with
  `in_waterbody: true|false` on edge-type and waterbody-type rules (113
  PASS in `test-frs_params.R`, was 112).
- No behaviour change beyond unblocking the predicate that 0.23.0
  introduced.

## fresh 0.23.0

Add `in_waterbody` boolean predicate to the rule grammar
([\#180](https://github.com/NewGraphEnvironment/fresh/issues/180)).

The rule grammar in `parameters_habitat_rules.yaml` already had positive
predicates for selecting segments inside polygon waterbodies
(`waterbody_type: R/L/W`) but no symmetric way to restrict a rule to
segments **outside** any waterbody. That left the stream-edge rule
families silent on polygon membership, so a stream rule like
`edge_types_explicit: [1000, 1100, 2000, 2300]` matched both true
streams and the same-coded centerlines that thread through
wetland/lake/river polygons — overlapping with the polygon rules on
those segments and double-classifying.

This release adds `in_waterbody: false | true` as the natural complement
to `waterbody_type:`. Stream-edge rules can now express “this
classification only applies outside polygon footprints,” which is the
semantic complement of the existing polygon rules. Together the two
predicates partition the network into stream-edge classifications and
polygon-classifications with no overlap.

- **`in_waterbody: false`** → adds `s.waterbody_key IS NULL` to the
  rule’s AND chain.
- **`in_waterbody: true`** → adds `s.waterbody_key IS NOT NULL`.
- **absent** → no constraint (pre-`in_waterbody` behaviour, backward
  compatible).
- Composes with `waterbody_type: <letter>` — the positive predicate
  already implies `IS NOT NULL`, so the two together are redundant
  rather than contradictory.
- Validation: non-logical / NA / length\>1 values raise an error at
  `.frs_rule_to_sql()` time.
- 5 new tests under `test-frs_params.R` (112 in that file, was 107).
  Full suite green.

Coordinates with
[link#69](https://github.com/NewGraphEnvironment/link/issues/69) —
`lnk_rules_build()` will emit `in_waterbody: false` on stream-edge rule
blocks once this lands.

## fresh 0.22.0

[`frs_habitat_overlay()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat_overlay.md)
simplified — drop `format` and `long_value_col` parameters; accept only
the canonical source-table shape
([\#177](https://github.com/NewGraphEnvironment/fresh/issues/177)).

- **Canonical shape**: one row per (segment × species), with join keys
  in `by`, the species code in `species_col` (default `"species_code"`),
  and one indicator column per habitat type. Indicator coercion accepts
  integer 1, text `'true'`/`'t'`/`'1'` (any case, surrounding spaces
  trimmed), boolean.
- **Dropped paths** (breaking, pre-1.0): `format = "wide"`
  per-species-suffix layout (`spawning_sk`, `rearing_sk`) and
  `format = "long"` (`habitat_type` rows + `habitat_ind` indicator).
  Neither had current production consumers — the wide-suffix layout was
  scoped for direct reads of `bcfishpass.streams_habitat_known` (never
  integrated); the long format was link’s read of bcfishpass’s
  pre-2026-04-26 CSV (bcfishpass moved to a different shape on
  2026-04-26).
- **New parameter**: `species_col` (default `"species_code"`). Was added
  in PR
  [\#176](https://github.com/NewGraphEnvironment/fresh/issues/176)’s
  first attempt as an additive bolt-on; this release lands it as the
  only path.
- **Non-canonical sources**: transform first via a SQL view, R pivot, or
  upstream adapter (e.g., link’s forthcoming `lnk_ingest_bcfishpass()`),
  then call overlay against the canonical-shape view. Shape-translation
  lives with the consumer; fresh stays a thin SQL adapter.
- **Bridge mode** (`bridge = NULL`) unchanged — orthogonal to source
  shape.
- Tests: dropped wide-suffix and long-format paths; canonical-shape
  integration tests exercise integer + text + boolean indicators,
  additive guard, custom `species_col`, custom `by`, and bridge mode.

Coordinated link release (0.12.0) updates the call site in
`lnk_pipeline_classify`.

## fresh 0.21.0

[`frs_habitat_overlay()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat_overlay.md)
rename + 3-way bridge join. Pre-1.0 cleanup driven by review of v0.20.0;
no deprecation alias.

- **Param renames** (breaking):
  - `table` → `to` (matches fresh’s “destination” convention)
  - `known` → `from` (matches “source” convention; also detaches from
    the “known habitat” provenance framing — function is the abstract
    overlay mechanism)
- **New `bridge = NULL` parameter** for 3-way joins. When supplied, the
  SQL becomes `to ← bridge ← from` with range containment:
  `bridge.downstream_route_measure >= from.downstream_route_measure AND bridge.upstream_route_measure <= from.upstream_route_measure`.
  Lets `to` tables keyed by `id_segment` (e.g. `fresh.streams_habitat`)
  overlay from sources keyed by `(blue_line_key, drm)` ranges.
- **Range columns auto-stripped from `by` in bridge mode** —
  `downstream_route_measure` / `upstream_route_measure` are handled by
  the range predicates, so they don’t need to be (and shouldn’t be) in
  the equality `by` clause.
- [`frs_habitat_classify()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat_classify.md)’s
  `known = NULL` shortcut **dropped** (also breaking). Convenience hid
  configurability now that overlay has format + bridge knobs. Caller
  pattern is now explicitly two-step:
  [`frs_habitat_classify()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat_classify.md)
  then
  [`frs_habitat_overlay()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat_overlay.md).
- Reads as a sentence:
  `frs_habitat_overlay(from = X, to = Y, bridge = Z)` — “overlay flags
  from X to Y via this bridge.” Domain-agnostic — bridge isn’t required
  to be `fresh.streams`; any segments table providing `id_segment` +
  range columns works (lake centerlines, wetland shorelines, future
  cottonwood-pinned segmentations).

Surfaced in
[link#55](https://github.com/NewGraphEnvironment/link/issues/55) when
`fresh.streams_habitat` (keyed by `id_segment` only) needed overlay from
`user_habitat_classification` (keyed by `(blue_line_key, drm)` with
range `[drm, urm]`).

Tests: 52 (was 43 in v0.20.0) — added bridge schema validation, SQL
shape verification, range-containment integration test on a 3-segment
fixture.

## fresh 0.20.0

[`frs_habitat_overlay()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat_overlay.md)
accepts long-format known-habitat tables in addition to the original
wide-format. Backward-compatible: the new `format` arg defaults to
`"wide"`.

- New args: `format = c("wide", "long")` and
  `long_value_col = "habitat_ind"`.
- Long-format expects: join keys (per `by`) + `species_code` +
  `habitat_type` + a boolean / text indicator column. Each row is one
  (segment × species × habitat_type) tuple. Matches link’s
  `user_habitat_classification.csv` shape, which is the bcfishpass
  `user_habitat_classification.csv` source format (before bcfishpass
  pivots it to wide for `streams_habitat_known`).
- Indicator accepts boolean OR text — `'TRUE'` / `'t'` / `'true'` all
  qualify. Non-matching values (e.g. `'FALSE'`, NULL) skip.
- Up-front validation: long-format known table must have all required
  columns (join keys + `species_code` + `habitat_type` + indicator).
  Errors clearly if missing.
- Wide-format path unchanged. 11 new tests covering long-format unit +
  integration; previous wide tests all still pass (42 total on
  `frs_habitat_overlay`).

Surfaced in
[link#55](https://github.com/NewGraphEnvironment/link/issues/55) —
link’s `user_habitat_classification` table is loaded long-format by
`lnk_pipeline_prepare`. Forcing a pivot in link to satisfy the
wide-format assumption was special-case overhead. Now fresh handles
either shape so callers use whichever they have.

## fresh 0.19.0

Decompose
[`frs_habitat_classify()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat_classify.md)
into composable pieces; rename `frs_habitat_known()` →
[`frs_habitat_overlay()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat_overlay.md).
Pre-1.0, breaking changes accepted to set the right shape before
external use.

- New exported `frs_habitat_predicates(sp_params)` — pure-R helper that
  takes a single species’ params and returns a named list of SQL boolean
  predicates (`spawn`, `rear`, `lake_rear`, `wetland_rear`) ready to
  embed in `CASE WHEN <pred> THEN TRUE ELSE FALSE END`. Extracted from
  [`frs_habitat_classify()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat_classify.md)’s
  per-species loop. Testable without a DB; 33 unit tests cover both
  rules-YAML and CSV-ranges paths, edge_type filters, and the
  lake/wetland W-rule gating.
- [`frs_habitat_classify()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat_classify.md)
  shrinks from 551 → ~447 lines and gains a `known = NULL` parameter —
  when supplied, calls
  [`frs_habitat_overlay()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat_overlay.md)
  automatically as a post-step. Rule-based classification + observation
  overlay can now be a single call.
- **Breaking:** `frs_habitat_known()` renamed to
  [`frs_habitat_overlay()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat_overlay.md).
  The mechanism is overlay (additive OR-in); “known” presupposed
  provenance the function doesn’t enforce. No deprecation alias —
  pre-1.0, no external users.

## fresh 0.18.0

- New
  [`frs_habitat_overlay()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat_overlay.md)
  — stitches known-habitat boolean flags from a wide-format lookup table
  INTO an existing `streams_habitat` classified by
  [`frs_habitat_classify()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat_classify.md).
  Mirrors the bcfishpass blend of model output (`habitat_linear_<sp>`)
  with manual / observation-based knowns (`streams_habitat_known`) into
  the published `streams_habitat_linear` integer encoding. Purely
  additive (`FALSE → TRUE` only). Per-species columns
  `{habitat}_{species_lower}` matched against the species code in
  `streams_habitat`; missing per-species columns skip with a verbose
  message rather than erroring. Compound join key parameterisable via
  `by` (default `c("blue_line_key", "downstream_route_measure")`).
  Surfaced as a need in
  [link#55](https://github.com/NewGraphEnvironment/link/issues/55) —
  link’s pipeline loaded `user_habitat_classification.csv` for
  break-points + barrier overrides but never propagated its flags into
  `fresh.streams_habitat`. After this lands, link’s
  `lnk_pipeline_classify` can call
  [`frs_habitat_overlay()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat_overlay.md)
  as a post-step.

## fresh 0.17.1

- Params validator accepts `wetland_ha_min` predicate on rear rules with
  `waterbody_type: W` — mirrors the existing `lake_ha_min` /
  `waterbody_type: L` rule. The classifier in 0.17.0 already read
  `wetland_ha_min` from rear rules to filter the fwa_wetlands_poly join;
  the validator predicate allowlist hadn’t been extended so rules YAML
  with the key was rejected. Surfaced in
  [link#51](https://github.com/NewGraphEnvironment/link/issues/51) when
  `lnk_rules_build()` started emitting `waterbody_type: W` rules with
  the threshold.

## fresh 0.17.0

- [`frs_habitat_classify()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat_classify.md)
  now honours the `waterbody_type: L` / `waterbody_type: W` entries
  under a species’ `rear:` rules in the rules YAML. Previously the
  `lake_rearing` / `wetland_rearing` booleans were set whenever a
  segment fell in the species’ rear channel-width window and matched a
  lake/wetland `waterbody_key` — regardless of whether the species had a
  lake/wetland rear rule declared. Now the flag is `FALSE` unless the
  species has the matching rule, and the rule’s optional `lake_ha_min` /
  `wetland_ha_min` threshold filters the polygon join to exclude
  waterbodies below that area
  ([\#165](https://github.com/NewGraphEnvironment/fresh/issues/165)).
  Surfaced in link#51 when every species in link’s bcfishpass and
  default bundles produced bit-identical `lake_rearing_ha` totals
  despite the bundles declaring different rear rules.

## fresh 0.16.0

- [`frs_habitat_classify()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat_classify.md)
  output schema gains a `wetland_rearing` boolean column, mirroring
  `lake_rearing` but joined to `whse_basemapping.fwa_wetlands_poly` on
  `waterbody_key`
  ([\#164](https://github.com/NewGraphEnvironment/fresh/pull/164)).
  Additive schema change — existing callers are unaffected;
  `lake_rearing` semantics unchanged. Prerequisite for link’s compound
  rearing rollup (link#51).

## fresh 0.15.0

- Remove unused `frs_fish_habitat()` and `frs_fish_obs()`. Both were
  BC-specific fetchers hard-coded to bcfishpass/bcfishobs table names
  and had no callers in fresh or link. If BC-specific fetchers become
  useful later they belong in link where the domain context lives
  ([\#162](https://github.com/NewGraphEnvironment/fresh/pull/162))
- Exported function count: 41 → 39.
- Add missing `@param barrier_overrides` docstring on
  [`frs_habitat_classify()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat_classify.md)
  — the parameter was already in the signature but absent from roxygen
  so the rendered help didn’t describe link’s main integration point.
- Docs role-clarity refresh: README + CLAUDE.md ecosystem tables updated
  to describe link’s full scope; pipeline wording split into
  fish-habitat (link → fresh) and land-cover-change (fresh → flooded →
  drift); CLAUDE.md version + architecture file list brought current.

## fresh 0.14.0

- Add
  [`frs_barriers_minimal()`](https://newgraphenvironment.github.io/fresh/reference/frs_barriers_minimal.md)
  — reduce barrier points to the downstream-most per flow path via
  `fwa_upstream()` self-join. Extracts the bcfishpass “non-minimal
  removal” pattern from link’s compare pipeline into a reusable fresh
  function. Typical reduction ~27,000 raw gradient barriers → ~700
  minimal on a full watershed group
  ([\#160](https://github.com/NewGraphEnvironment/fresh/issues/160))

## fresh 0.13.8

Three-phase cluster connectivity for rearing.

- Phase 1: on-spawning segments (both rearing AND spawning) excluded
  from clustering — always valid. Prevents over-removal of rearing on
  spawning streams
  ([\#153](https://github.com/NewGraphEnvironment/fresh/issues/153))
- Phase 3: `FWA_Downstream()` on the broken streams table (mainstem
  only) replaces `fwa_downstreamtrace()` on raw FWA. Finds spawning
  downstream of rearing clusters with path gradient + distance
  constraints
  ([\#153](https://github.com/NewGraphEnvironment/fresh/issues/153))
- BULK CH rearing +6.0% → +2.6%, BT rearing +1.3% → -2.2%. All species
  within 5% across 4 WSGs

## fresh 0.13.7

Apply bridge gradient along downstream path in `frs_cluster`.

- [`frs_cluster()`](https://newgraphenvironment.github.io/fresh/reference/frs_cluster.md)
  downstream check now applies `bridge_gradient` and `bridge_distance`
  segment-by-segment along the `fwa_downstreamtrace` path. Upstream
  check remains boolean — `FWA_Upstream` returns tributaries that
  interleave with mainstem in `row_number()` ordering, making path
  gradient unreliable on branching networks
  ([\#153](https://github.com/NewGraphEnvironment/fresh/issues/153))

## fresh 0.13.6

Support `spawn_connected` rules for waterbody-adjacent spawning.

- Parse `spawn_connected` block in rules YAML — permissive spawn
  thresholds for segments in the downstream trace from waterbody
  outlets. Own validation separate from spawn/rear rules
  ([\#154](https://github.com/NewGraphEnvironment/fresh/issues/154))
- Additive step in `.frs_connected_waterbody()`: accessible segments in
  the trace meeting `spawn_connected` thresholds get `spawning = TRUE`
  even if they failed standard classification. BULK SK spawning -9.6% to
  -0.7% vs bcfishpass
  ([\#154](https://github.com/NewGraphEnvironment/fresh/issues/154))

## fresh 0.13.5

Fix lake outlet ordering and extract reusable downstream trace.

- Fix multi-BLK lake outlet selection: use `wscode_ltree` network
  topology instead of `downstream_route_measure` (meaningless across
  BLKs). BULK SK spawning -22.6% to +0.1% vs bcfishpass
  ([\#147](https://github.com/NewGraphEnvironment/fresh/issues/147))
- Fix cumulative distance partitioning: partition by `waterbody_key`
  instead of `blue_line_key` so distance accumulates per lake, not per
  BLK ([\#147](https://github.com/NewGraphEnvironment/fresh/issues/147))
- Extract `.frs_trace_downstream()` — reusable downstream trace with
  distance cap and gradient stop
  ([\#147](https://github.com/NewGraphEnvironment/fresh/issues/147))
- Rename `.frs_connected_spawning()` to `.frs_connected_waterbody()` —
  parameterized for any waterbody type
  ([\#147](https://github.com/NewGraphEnvironment/fresh/issues/147))
- `waterbody_type: L` now includes reservoirs
  (`fwa_manmade_waterbodies_poly`) via shared `.frs_waterbody_tables()`
  helper — the FWA table split is digitization origin, not ecology
  ([\#147](https://github.com/NewGraphEnvironment/fresh/issues/147))

## fresh 0.13.4

Index input tables for standalone `frs_habitat_classify` performance.

- [`frs_habitat_classify()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat_classify.md)
  now indexes input tables before the access gating loop — 35x speedup
  when called directly (bypassing `frs_habitat`)
  ([\#150](https://github.com/NewGraphEnvironment/fresh/issues/150))
- `.frs_index_working()` is now idempotent with `IF NOT EXISTS` — safe
  to call multiple times on the same table
  ([\#150](https://github.com/NewGraphEnvironment/fresh/issues/150))

## fresh 0.13.3

Two-phase connected spawning and multi-label breaks.

- Two-phase connected spawning for lake-rearing species (SK, KO)
  matching bcfishpass v0.5.0: downstream trace from lake outlets (3km
  cap, gradient stop) + upstream cluster with lake polygon proximity
  (`ST_DWithin`). Auto-dispatched when rearing rules include
  `waterbody_type: L`
  ([\#147](https://github.com/NewGraphEnvironment/fresh/issues/147))
- Multiple labels per break position preserved — a gradient_15 and a
  falls at the same measure both survive in `streams_breaks`
  ([\#145](https://github.com/NewGraphEnvironment/fresh/issues/145))

## fresh 0.13.2

Preserve multiple labels per break position.

- Multiple labels at the same
  `(blue_line_key, downstream_route_measure)` now survive in
  `streams_breaks` — a gradient_15 and a falls at the same measure are
  both preserved. Enables per-barrier overrides, access reporting, and
  habitat reporting by barrier type
  ([\#145](https://github.com/NewGraphEnvironment/fresh/issues/145))

## fresh 0.13.1

Persist gradient barriers and downstream-only distance fix.

- `to_barriers` parameter on
  [`frs_habitat()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat.md)
  — persist gradient barriers table with ltree enrichment for link’s
  `lnk_barrier_overrides()`
  ([\#143](https://github.com/NewGraphEnvironment/fresh/issues/143))
- `connected_distance_max` distance filter now downstream-only with
  correct `fwa_upstream` direction
  ([\#133](https://github.com/NewGraphEnvironment/fresh/issues/133))
- Fix `aoi` + `wsg` interaction — character aoi ANDed with WSG filter
  instead of replacing it
  ([\#141](https://github.com/NewGraphEnvironment/fresh/issues/141))

## fresh 0.13.0

Distance filter, aoi fix, and measure rounding.

- `connected_distance_max` distance filter now downstream-only —
  upstream spawning has no distance cap, matching bcfishpass v0.5.0 SK
  spawning logic. Uses DRM difference (same-BLK) and ST_Distance
  Euclidean (cross-BLK)
  ([\#133](https://github.com/NewGraphEnvironment/fresh/issues/133))
- Fix `aoi` replacing `wsg` filter instead of being additive —
  `frs_habitat(wsg = "ADMS", aoi = "edge_type != 6010")` now correctly
  scopes to ADMS, not province-wide
  ([\#141](https://github.com/NewGraphEnvironment/fresh/issues/141))
- `measure_precision` parameter on
  [`frs_network_segment()`](https://newgraphenvironment.github.io/fresh/reference/frs_network_segment.md)
  and
  [`frs_habitat()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat.md)
  — controls break measure rounding. Default `0` (integer, matching
  bcfishpass). Breaks table rounded and deduped before splitting
  ([\#135](https://github.com/NewGraphEnvironment/fresh/issues/135))
- Auto-skip gradient/channel_width inheritance on
  `waterbody_type: L`/`W` rules
  ([\#131](https://github.com/NewGraphEnvironment/fresh/issues/131))

## fresh 0.12.9

Post-cluster distance filter, measure rounding, and lake threshold
auto-skip.

- `connected_distance_max` now caps habitat EXTENT from connected
  segments (not just search distance). Post-cluster filter removes
  individual segments beyond the cap. SK spawning 112 km → ~74 km
  ([\#133](https://github.com/NewGraphEnvironment/fresh/issues/133))
- `measure_precision` parameter on
  [`frs_network_segment()`](https://newgraphenvironment.github.io/fresh/reference/frs_network_segment.md)
  and
  [`frs_habitat()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat.md)
  — controls decimal places for break measure rounding. Default `0`
  (integer, matching bcfishpass). Breaks table rounded and deduped
  before splitting
  ([\#135](https://github.com/NewGraphEnvironment/fresh/issues/135))
- Auto-skip gradient/channel_width inheritance on
  `waterbody_type: L`/`W` rules — lake/wetland flow lines are routing
  lines
  ([\#131](https://github.com/NewGraphEnvironment/fresh/issues/131))

## fresh 0.12.8

Lake/wetland threshold auto-skip and connected distance cap.

- Auto-skip gradient/channel_width CSV inheritance on
  `waterbody_type: L` and `waterbody_type: W` rules — lake/wetland flow
  lines are routing lines, channel dimensions are meaningless
  ([\#131](https://github.com/NewGraphEnvironment/fresh/issues/131))
- `connected_distance_max` predicate in rules YAML — caps network
  distance from connected habitat when `requires_connected` is present.
  SK/KO spawning capped at 3km from rearing lake
  ([\#133](https://github.com/NewGraphEnvironment/fresh/issues/133))

## fresh 0.12.7

Replace observations with barrier_overrides.

- `barrier_overrides` parameter replaces `observations` on
  [`frs_habitat()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat.md)
  and
  [`frs_habitat_classify()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat_classify.md)
  — accepts a pre-computed table of
  `(blue_line_key, downstream_route_measure, species_code)` from link.
  Fresh skips matched barriers without counting, thresholds, or date
  filters
  ([\#129](https://github.com/NewGraphEnvironment/fresh/issues/129))
- Remove observation counting SQL and `observation_*` columns from
  `parameters_fresh.csv` — fish passage interpretation belongs in link,
  not the network engine

## fresh 0.12.6

Multi-class gradient barrier detection.

- `frs_break_find(classes =)` — single-pass multi-class gradient
  detection matching bcfishpass v0.5.0. Tags every vertex with its
  gradient class, groups consecutive same-class vertices into islands,
  places one barrier at each class transition. Catches transitions
  WITHIN steep sections that boolean above/below missed
  ([\#127](https://github.com/NewGraphEnvironment/fresh/issues/127))
- `frs_break_find(blk_filter =)` — restrict to main flow lines
  (`blue_line_key = watershed_key`). Default TRUE (matches bcfishpass)
- [`frs_habitat()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat.md)
  now calls
  [`frs_break_find()`](https://newgraphenvironment.github.io/fresh/reference/frs_break_find.md)
  once with all gradient classes instead of looping per threshold.
  Simpler, faster, more barriers detected.

## fresh 0.12.5

Observation-based access override.

- `observations` parameter on
  [`frs_habitat()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat.md)
  and
  [`frs_habitat_classify()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat_classify.md)
  — fish observations upstream of gradient/falls barriers override
  access gating per species. Thresholds from `parameters_fresh.csv`:
  `observation_threshold`, `observation_date_min`,
  `observation_buffer_m`, `observation_species`
  ([\#69](https://github.com/NewGraphEnvironment/fresh/issues/69))
- Defaults match bcfishpass v0.5.0: BT \>= 1 obs (all salmonids count),
  CH/CO/SK/PK/CM/ST \>= 5 obs (species-specific), since 1990, 20m buffer
- ADMS: BT accessible +103%, CH/CO +10% with `bcfishobs.observations`

## fresh 0.12.4

Post-segmentation gradient control.

- `gradient_recompute` parameter on
  [`frs_network_segment()`](https://newgraphenvironment.github.io/fresh/reference/frs_network_segment.md)
  and
  [`frs_habitat()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat.md)
  — `TRUE` (default) recomputes gradient from DEM vertices after
  splitting; `FALSE` inherits parent segment gradient, matching
  bcfishpass v0.5.0 behavior
  ([\#124](https://github.com/NewGraphEnvironment/fresh/issues/124))
- `frs_col_generate(exclude =)` — skip named columns from regeneration
  (generic, reusable)

## fresh 0.12.3

SK/KO spawning requires connected rearing lake.

- `requires_connected` predicate in rules YAML — spawning segments must
  be spatially connected to rearing via
  [`frs_cluster()`](https://newgraphenvironment.github.io/fresh/reference/frs_cluster.md).
  No rearing lake = no spawning
  ([\#120](https://github.com/NewGraphEnvironment/fresh/issues/120))
- New `.frs_run_connectivity()` orchestrates both rearing cluster checks
  (`cluster_rearing`) and spawning connectivity checks
  (`requires_connected` + `cluster_spawning`) after classification
- SK/KO: `cluster_spawning = TRUE` with 3km bridge distance. KO added to
  `parameters_fresh.csv`
- ADMS sub-basin: SK spawning 15 → 0 (correct — no lakes \>= 200 ha)

## fresh 0.12.2

Fix short barrier detection.

- [`frs_break_find()`](https://newgraphenvironment.github.io/fresh/reference/frs_break_find.md)
  gains `min_length` parameter (default `0`) — keeps all gradient
  islands regardless of length. A 30m waterfall at 20% gradient is a
  real barrier but was silently dropped by the old 100m minimum. Pass
  `min_length = 100` to restore pre-0.12.2 behavior
  ([\#118](https://github.com/NewGraphEnvironment/fresh/issues/118))
- ADMS sub-basin at 15%: 137 barriers (was 98, +39 recovered)

## fresh 0.12.1

Per-rule threshold overrides in habitat rules YAML.

- Rules can now specify `gradient: [min, max]` and
  `channel_width: [min, max]` that override CSV inheritance per rule.
  Missing fields still inherit from CSV when `thresholds: true`
  ([\#116](https://github.com/NewGraphEnvironment/fresh/issues/116))
- Bundled YAML updated: all `waterbody_type: R` rules now have
  `channel_width: [0, 9999]` — skips channel_width_min on river polygons
  (matching bcfishpass v0.5.0 pattern where river polygon widths are
  unreliable)

## fresh 0.12.0

Habitat eligibility rules format (Phase 1).

- YAML-based habitat rules for multi-rule species — each species gets a
  list of rules per habitat type joined by OR, each rule is AND of
  predicates. Replaces the single-rule-per-CSV-row limitation
  ([\#113](https://github.com/NewGraphEnvironment/fresh/issues/113))
- Bundled `inst/extdata/parameters_habitat_rules.yaml` with NGE defaults
  for 11 species (synced from
  `link/inst/extdata/parameters_habitat_dimensions.csv`)
- `frs_params(rules_yaml =)` loads rules YAML (default = bundled, `NULL`
  = skip rules for backward compat)
- `frs_habitat(rules =)` pass-through (`NULL` = bundled, `FALSE` =
  disable, string path = custom file)
- `thresholds: false` per rule — wetland-flow carve-out pattern where a
  rule bypasses CSV gradient/channel_width inheritance
- **Default behavior change**: SK rearing now lake-only (area \>= 200
  ha); PK/CM rearing = 0 (explicit `rear: []`); CO/BT/CH/ST/WCT/RB
  rearing expanded to include river polygons + wetland-flow segments.
  Pass `rules = FALSE` to restore pre-0.12.0 behavior.
- Phase 2 MAD support deferred to
  [\#114](https://github.com/NewGraphEnvironment/fresh/issues/114)

## fresh 0.11.1

Gradient barrier label format precision fix.

- New `gradient_NNNN` label format — 4-digit zero-padded basis points
  (threshold × 10000) preserves precision for fractional thresholds.
  `0.05` → `gradient_0500`, `0.0549` → `gradient_0549`, `0.15` →
  `gradient_1500`. Resolution: 1 basis point
  ([\#110](https://github.com/NewGraphEnvironment/fresh/issues/110))
- Fixes silent precision loss in 0.11.0 where `as.integer(thr * 100)`
  collapsed `0.05` and `0.0549` both to `gradient_5`, causing distinct
  biological thresholds to share a single break
- New `.frs_validate_gradient_thresholds()` errors on out-of-range,
  excess precision, NA, or label-collision inputs (catches the bug class
  going forward)
- Parser `.frs_access_label_filter()` accepts BOTH new format and legacy
  `gradient_N` for backward compat with user-supplied labels via
  `frs_break_find(label = "gradient_15")`

## fresh 0.11.0

Sub-segment gradient resolution via auto-derived breaks.

- `breaks_gradient` parameter on
  [`frs_habitat()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat.md)
  — generates gradient breaks at biologically meaningful thresholds
  derived from `spawn_gradient_max` + `rear_gradient_max` in
  `parameters_habitat_thresholds.csv`. Three modes: `NULL` (default
  auto-derive), numeric vector (explicit override), `numeric(0)`
  (disable, 0.10.0 behavior)
  ([\#101](https://github.com/NewGraphEnvironment/fresh/issues/101))
- Default behavior change:
  [`frs_habitat()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat.md)
  now produces ~30% more segments on typical sub-basins (ADMS test: 312
  → 409). The added breaks are at biologically meaningful gradient
  thresholds and give
  [`frs_cluster()`](https://newgraphenvironment.github.io/fresh/reference/frs_cluster.md)
  the resolution it needs to detect within-segment steep sections that
  would otherwise be hidden by averaging
- Pass `breaks_gradient = numeric(0)` to restore 0.10.0 behavior (only
  species access thresholds)

## fresh 0.10.0

Network cluster connectivity analysis.

- [`frs_cluster()`](https://newgraphenvironment.github.io/fresh/reference/frs_cluster.md)
  — generic cluster connectivity validation. Groups adjacent segments
  sharing one label, checks if another label exists upstream,
  downstream, or both on the network. Disconnected clusters set to
  FALSE. Uses `ST_ClusterDBSCAN` for spatial clustering and
  `fwa_downstreamtrace()` for downstream trace with gradient bridge and
  distance cap
  ([\#107](https://github.com/NewGraphEnvironment/fresh/issues/107))
- Per-species cluster config in `parameters_fresh.csv` —
  `cluster_rearing`, `cluster_direction`, `cluster_bridge_gradient`,
  `cluster_bridge_distance`, `cluster_confluence_m`. Anadromous species
  opt in; resident species do not
- `direction = "both"` evaluates upstream and downstream independently,
  keeps clusters valid in either direction

## fresh 0.9.0

Flexible AOI, configurable access gating, and feature indexing.

- [`frs_habitat()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat.md)
  accepts any AOI — sf polygons, WHERE clauses, ltree filters — not just
  WSG codes. Add `species` and `label` params for custom runs
  ([\#96](https://github.com/NewGraphEnvironment/fresh/issues/96))
- `gate` parameter on
  [`frs_habitat_classify()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat_classify.md)
  — set `FALSE` to classify raw habitat potential without access
  restrictions
  ([\#98](https://github.com/NewGraphEnvironment/fresh/issues/98))
- `blocking_labels` parameter — configurable which labels restrict
  access. Default `"blocked"`. Set `c("blocked", "potential")` for
  conservative analysis. Only `"blocked"` and `gradient_N` block by
  default; everything else passes through
- [`frs_feature_find()`](https://newgraphenvironment.github.io/fresh/reference/frs_feature_find.md)
  — locate any point features on the network (crossings, observations,
  stations) with `col_id` for feature identity
  ([\#92](https://github.com/NewGraphEnvironment/fresh/issues/92))
- [`frs_feature_index()`](https://newgraphenvironment.github.io/fresh/reference/frs_feature_index.md)
  — index upstream/downstream relationships between segments and
  features as ID arrays
  ([\#93](https://github.com/NewGraphEnvironment/fresh/issues/93))
- [`frs_break_find()`](https://newgraphenvironment.github.io/fresh/reference/frs_break_find.md)
  slimmed to gradient-only. Point/table modes moved to
  [`frs_feature_find()`](https://newgraphenvironment.github.io/fresh/reference/frs_feature_find.md)
- Province-wide run completed: 229 WSGs, 5.98M segments
- Classify growth penalty fixed: constant-time DELETE by
  `watershed_group_code`
  ([\#91](https://github.com/NewGraphEnvironment/fresh/issues/91))

## fresh 0.8.0

Unified pipeline, domain-agnostic network segmentation, and major
performance improvements.

### New functions

- [`frs_network_segment()`](https://newgraphenvironment.github.io/fresh/reference/frs_network_segment.md)
  — domain-agnostic network segmentation. Extracts, enriches, breaks at
  any point sources, assigns `id_segment`. One table, one copy of
  geometry.
- [`frs_habitat_classify()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat_classify.md)
  — long-format habitat classification. One row per segment x species
  with `accessible`, `spawning`, `rearing`, `lake_rearing`.
  Species-specific accessibility via break label filtering.
- [`frs_feature_find()`](https://newgraphenvironment.github.io/fresh/reference/frs_feature_find.md)
  — locate any point features on the network (crossings, observations,
  stations). Replaces
  [`frs_break_find()`](https://newgraphenvironment.github.io/fresh/reference/frs_break_find.md)
  points/table modes.
- [`frs_feature_index()`](https://newgraphenvironment.github.io/fresh/reference/frs_feature_index.md)
  — index upstream/downstream relationships between segments and
  features. Stores feature ID arrays per segment.

### Pipeline changes

- [`frs_habitat()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat.md)
  rewritten to wrap
  [`frs_network_segment()`](https://newgraphenvironment.github.io/fresh/reference/frs_network_segment.md) +
  [`frs_habitat_classify()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat_classify.md).
  Auto-generates gradient barriers per WSG from species parameters.
- `to_streams` + `to_habitat` params replace `to_prefix` for persistent
  output tables.
- mirai replaces furrr for parallel execution — lighter daemons,
  foundation for crew.aws.batch.
- [`frs_break_find()`](https://newgraphenvironment.github.io/fresh/reference/frs_break_find.md)
  slimmed to gradient-only (island detection). Point/table modes moved
  to
  [`frs_feature_find()`](https://newgraphenvironment.github.io/fresh/reference/frs_feature_find.md).

### Performance

- Island-based gradient barriers: 85% fewer barriers than interval
  method
  ([\#86](https://github.com/NewGraphEnvironment/fresh/issues/86))
- Accessibility recycled by threshold group: 5 queries → 2 for species
  sharing thresholds
  ([\#89](https://github.com/NewGraphEnvironment/fresh/issues/89))
- Classify growth penalty fixed: constant time DELETE by
  `watershed_group_code`
  ([\#91](https://github.com/NewGraphEnvironment/fresh/issues/91))
- Breaks table indexed with ltree GIST for cross-BLK queries: 15x
  speedup
- Province-wide: 229 WSGs, 5.98M segments completed

### Other

- `id_segment` for unique sub-segment identity after breaking
  ([\#82](https://github.com/NewGraphEnvironment/fresh/issues/82))
- `col_blk` + `col_measure` on break sources for configurable column
  names ([\#80](https://github.com/NewGraphEnvironment/fresh/issues/80))
- `.frs_sql_num()` for locale-safe numeric SQL literals
- Docker-based local fwapg tuned for M4 Max Pro (128GB/16 cores)

## fresh 0.7.0

Local Docker fwapg instance and generic network-referenced
classification via `break_sources`.

- Replace `falls` parameter with `break_sources` list across pipeline
  ([`frs_habitat()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat.md),
  `frs_habitat_partition()`,
  [`frs_habitat_access()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat_access.md))
  — accepts any number of point tables with `label`, `label_col`, and
  `label_map` for flexible classification
  ([\#70](https://github.com/NewGraphEnvironment/fresh/issues/70))
- Add `label` and `source` columns to breaks table for provenance
  tracking
- Ship `inst/extdata/falls.csv` (3,294 barrier falls) and
  `inst/extdata/crossings.csv` (533k crossings) with `data-raw/` refresh
  scripts
- Add Docker-based local fwapg: containerized PostGIS + loader with
  GDAL/psql/bcdata
  ([\#63](https://github.com/NewGraphEnvironment/fresh/issues/63))
- Fix Phase 2 sequential mode to reuse `conn` instead of calling
  [`frs_db_conn()`](https://newgraphenvironment.github.io/fresh/reference/frs_db_conn.md)

## fresh 0.6.0

Parallelized multi-WSG habitat pipeline — 2.5x speedup over sequential
on BULK.

- Add
  [`frs_habitat()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat.md)
  — orchestrator: run the full habitat pipeline across watershed groups
  with `furrr` parallelism
  ([\#61](https://github.com/NewGraphEnvironment/fresh/issues/61))
- Add `frs_habitat_partition()` — generic partition prep (extract,
  enrich, pre-compute breaks). Accepts any AOI, not just WSG codes
- Add
  [`frs_habitat_access()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat_access.md)
  — gradient + falls barrier computation at a threshold, deduplicated
  across species sharing the same `access_gradient_max`
- Add `frs_habitat_species()` — classify one species with pre-computed
  access and habitat breaks
- Both Phase 1 (partition prep across WSGs) and Phase 2 (species
  classification) parallelize via `furrr::future_map()` when
  `workers > 1`
- Benchmark scripts and logs in `scripts/habitat/`

## fresh 0.5.0

Watershed-group habitat pipeline — run the full pipeline across all
species in a WSG.

- Add `where` parameter to
  [`frs_extract()`](https://newgraphenvironment.github.io/fresh/reference/frs_extract.md)
  for SQL predicate filtering, ANDed with `aoi` when both provided
  ([\#60](https://github.com/NewGraphEnvironment/fresh/issues/60))
- Add
  [`frs_wsg_species()`](https://newgraphenvironment.github.io/fresh/reference/frs_wsg_species.md)
  to look up species presence and bcfishpass view names per watershed
  group from bundled `wsg_species_presence.csv`
- Add `data-raw/pipeline_wsg.R` — runs full habitat pipeline per species
  per WSG with timing (baseline: 20 min for BULK, 7 species, 32K
  segments)

## fresh 0.4.1

- Add
  [`frs_categorize()`](https://newgraphenvironment.github.io/fresh/reference/frs_categorize.md)
  for priority-ordered boolean-to-category collapse — mapping codes for
  QGIS, reporting, gq style registry
  ([\#57](https://github.com/NewGraphEnvironment/fresh/issues/57))
- Refine habitat pipeline vignette: code below each narrative section
  with function links, 2x2 scenario grid, access barriers on habitat map

## fresh 0.4.0

Coho habitat pipeline — classify habitat on the database at any scale.
New vignette proves the workflow on the Byman-Ailport subbasin of the
Neexdzii Kwa.

- Add
  [`frs_col_join()`](https://newgraphenvironment.github.io/fresh/reference/frs_col_join.md)
  for generic lookup table enrichment — channel width, MAD, upstream
  area, any key
  ([\#51](https://github.com/NewGraphEnvironment/fresh/issues/51))
- Add
  [`frs_edge_types()`](https://newgraphenvironment.github.io/fresh/reference/frs_edge_types.md)
  lookup helper with bundled FWA edge type CSV (41 codes from GeoBC User
  Guide)
- Add `to` param to
  [`frs_network()`](https://newgraphenvironment.github.io/fresh/reference/frs_network.md)
  — write results to DB working tables instead of pulling to R, scales
  to any number of watershed groups
  ([\#53](https://github.com/NewGraphEnvironment/fresh/issues/53))
- Add `where` param to
  [`frs_classify()`](https://newgraphenvironment.github.io/fresh/reference/frs_classify.md)
  — scope classification by SQL predicate for edge-type-aware and
  accessibility-filtered habitat modelling
- Add `where` and `append` params to
  [`frs_break_find()`](https://newgraphenvironment.github.io/fresh/reference/frs_break_find.md)
  table mode — filter points table and combine multiple break sources
  (gradient + falls) in one breaks table
  ([\#38](https://github.com/NewGraphEnvironment/fresh/issues/38))
- Add `exclude_edge_types` param to
  [`frs_point_snap()`](https://newgraphenvironment.github.io/fresh/reference/frs_point_snap.md)
  — only exclude subsurface flow (1425) by default, not wetland
  connectors (1410)
  ([\#52](https://github.com/NewGraphEnvironment/fresh/issues/52))
- Bundle bcfishpass habitat parameter CSVs and fresh-specific access
  gradient thresholds
  ([\#54](https://github.com/NewGraphEnvironment/fresh/issues/54))
- Add coho habitat pipeline vignette: extract → enrich → break
  (gradient + falls) → classify (accessible, spawning, rearing, lake
  rearing) → aggregate → scenario comparison

## fresh 0.3.1

- Add `from` and `extra_where` params to waterbody specs in
  [`frs_network()`](https://newgraphenvironment.github.io/fresh/reference/frs_network.md)
  for filtering waterbodies to those connected to habitat streams
  ([\#49](https://github.com/NewGraphEnvironment/fresh/issues/49))
- Network traversal table configurable via `.frs_opt("tbl_network")`
  ([\#44](https://github.com/NewGraphEnvironment/fresh/issues/44))

## fresh 0.3.0

Server-side habitat model pipeline — replaces ~34 bcfishpass SQL scripts
with 4 composable functions. See the [function
reference](https://newgraphenvironment.github.io/fresh/reference/) for
details.

- Add
  [`frs_extract()`](https://newgraphenvironment.github.io/fresh/reference/frs_extract.md)
  for staging read-only data to writable working schema
  ([\#36](https://github.com/NewGraphEnvironment/fresh/issues/36))
- Add
  [`frs_break()`](https://newgraphenvironment.github.io/fresh/reference/frs_break.md)
  family (`find`, `validate`, `apply`, wrapper) for network geometry
  splitting via `ST_LocateBetween` and `fwa_slopealonginterval` gradient
  sampling
  ([\#38](https://github.com/NewGraphEnvironment/fresh/issues/38))
- Add
  [`frs_classify()`](https://newgraphenvironment.github.io/fresh/reference/frs_classify.md)
  for labeling features by attribute ranges, break accessibility (via
  `fwa_upstream`), and manual overrides — pipeable for multi-label
  classification
  ([\#39](https://github.com/NewGraphEnvironment/fresh/issues/39))
- Add
  [`frs_aggregate()`](https://newgraphenvironment.github.io/fresh/reference/frs_aggregate.md)
  for network-directed feature summarization from points
  ([\#40](https://github.com/NewGraphEnvironment/fresh/issues/40))
- Add
  [`frs_col_generate()`](https://newgraphenvironment.github.io/fresh/reference/frs_col_generate.md)
  to convert gradient/measures/length to PostgreSQL generated columns —
  auto-recompute after geometry changes
  ([\#45](https://github.com/NewGraphEnvironment/fresh/issues/45))
- Add `.frs_opt()` for configurable column names via
  [`options()`](https://rdrr.io/r/base/options.html) — foundation for
  spyda compatibility
  ([\#44](https://github.com/NewGraphEnvironment/fresh/issues/44))
- All write functions return `conn` invisibly for consistent `|>`
  chaining

## fresh 0.2.0

CRAN release: 2020-05-29

- **Breaking:** All DB-using functions now take `conn` as the first
  required parameter instead of `...` connection args. Create a
  connection once with `conn <- frs_db_conn()` and pass it to all calls.
  Enables piping: `conn |> frs_break() |> frs_classify()`
  ([\#35](https://github.com/NewGraphEnvironment/fresh/issues/35))

## fresh 0.1.0

CRAN release: 2019-10-21

- Multi-blue-line-key support for
  [`frs_watershed_at_measure()`](https://newgraphenvironment.github.io/fresh/reference/frs_watershed_at_measure.md)
  and
  [`frs_network()`](https://newgraphenvironment.github.io/fresh/reference/frs_network.md)
  via `upstream_blk` param
  ([\#20](https://github.com/NewGraphEnvironment/fresh/issues/20))
- Add
  [`frs_watershed_at_measure()`](https://newgraphenvironment.github.io/fresh/reference/frs_watershed_at_measure.md)
  for watershed polygon delineation with subbasin subtraction
- Add
  [`frs_network()`](https://newgraphenvironment.github.io/fresh/reference/frs_network.md)
  unified multi-table traversal function replacing per-type fetch
  functions
- Add `frs_default_cols()` with sensible column defaults for streams,
  lakes, crossings, fish obs, and falls
- Add `upstream_measure` param for network subtraction between two
  points on the same stream
- Add
  [`frs_waterbody_network()`](https://newgraphenvironment.github.io/fresh/reference/frs_waterbody_network.md)
  for upstream/downstream lake and wetland queries via waterbody key
  bridge
- Add `wscode_col`, `localcode_col`, and `extra_where` params for custom
  table schemas
- Add `frs_check_upstream()` validation for cross-BLK network
  connectivity
- Add `blue_line_key` and `stream_order_min` params to
  [`frs_point_snap()`](https://newgraphenvironment.github.io/fresh/reference/frs_point_snap.md)
  for targeted snapping via KNN
  ([\#16](https://github.com/NewGraphEnvironment/fresh/issues/16),
  [\#17](https://github.com/NewGraphEnvironment/fresh/issues/17),
  [\#7](https://github.com/NewGraphEnvironment/fresh/issues/7),
  [\#18](https://github.com/NewGraphEnvironment/fresh/issues/18))
- Add stream filtering guards: exclude placeholder streams (999 wscode)
  and unmapped tributaries (NULL localcode) from network queries;
  `include_all` to bypass. Subsurface flow (edge_type 1410/1425) kept in
  network results (real connectivity) but excluded from KNN snap
  candidates
  ([\#15](https://github.com/NewGraphEnvironment/fresh/issues/15))
- Add
  [`frs_clip()`](https://newgraphenvironment.github.io/fresh/reference/frs_clip.md)
  for clipping sf results to an AOI polygon, with `clip` param on
  [`frs_network()`](https://newgraphenvironment.github.io/fresh/reference/frs_network.md)
  for inline use
  ([\#12](https://github.com/NewGraphEnvironment/fresh/issues/12))
- Add
  [`frs_watershed_split()`](https://newgraphenvironment.github.io/fresh/reference/frs_watershed_split.md)
  for programmatic sub-basin delineation from break points — snap,
  delineate, subtract with stable `blk`/`drm` identifiers
  ([\#31](https://github.com/NewGraphEnvironment/fresh/issues/31))
- Security hardening: quote string values in SQL, validate table/column
  identifiers, clear error on missing PG env vars, gitignore credential
  files ([\#19](https://github.com/NewGraphEnvironment/fresh/issues/19))
- Input type validation on all numeric params
- Add subbasin query vignette with tmap v4 composition
- Fix ref CTE to always query stream network, not target table

Initial release. Stream network-aware spatial operations via direct SQL
against fwapg and bcfishpass. See the [function
reference](https://newgraphenvironment.github.io/fresh/reference/) for
details.
