# fresh

> Freshwater Referenced Spatial Hydrology

fresh places fish, habitat and crossing data on BC’s stream network and
walks it upstream and downstream, so habitat models can be built and
rerun anywhere on the Freshwater Atlas. It shows which streams fish can
reach and how much spawning and rearing habitat each holds: the
intrinsic habitat potential that conservation and restoration plans rank
barriers and reaches by.

What it does:

- **Segment** the network at barriers, falls, crossings and any other
  break points, and find gradient barriers from the network itself.
- **Classify habitat per species** from fish habitat definitions, by
  gradient and channel width or by mean annual discharge, the model
  chosen per watershed group. The output says which segments each
  species can reach and where it can spawn and rear.
- **Lake and wetland rearing** sized by polygon area, and able to
  require spawning connected to the waterbody.
- **Fill missing channel widths**, first-order streams included, from a
  bankfull regression
  ([`frs_channel_width()`](https://newgraphenvironment.github.io/fresh/reference/frs_channel_width.md)).
  Placeholder and unmapped FWA segments have no upstream area, so they
  stay empty unless given a constant.
- **Snap a whole dataset of points** to the network in one query
  ([`frs_point_snap()`](https://newgraphenvironment.github.io/fresh/reference/frs_point_snap.md)),
  and match two point datasets by in-stream distance.
- **Aggregate** features upstream or downstream of any point, and join
  any per-segment value: channel width, mean annual discharge,
  precipitation.
- **Fetch** streams, lakes and wetlands, and delineate the watershed
  above any point on the network.
- **Run many watershed groups** with parallel workers, or any area of
  interest as one job.

## Installation

``` r

pak::pak("NewGraphEnvironment/fresh")
```

## Prerequisites

PostgreSQL with [fwapg](https://github.com/smnorris/fwapg) loaded. A
local Docker setup is included:

``` bash
cd docker
docker compose up -d db
docker compose run --rm loader
```

See `docker/README.md` for details, and before running these if another
checkout of fresh already runs a database. Connection via
[`frs_db_conn()`](https://newgraphenvironment.github.io/fresh/reference/frs_db_conn.md),
which reads the standard libpq env vars (`PGHOST`, `PGPORT`,
`PGDATABASE`, `PGUSER`, `PGPASSWORD`), or direct
[`DBI::dbConnect()`](https://dbi.r-dbi.org/reference/dbConnect.html).

## Example

Segment a stream network at gradient barriers and classify habitat for
multiple species:

``` r

library(fresh)

conn <- DBI::dbConnect(RPostgres::Postgres(),
  host = "localhost", port = 5432,
  dbname = "fwapg", user = "postgres", password = "postgres")

# 1. Generate gradient access barriers
frs_break_find(conn, "working.tmp",
  attribute = "gradient", threshold = 0.15,
  to = "working.barriers_15")

# 2. Segment network at barriers + falls
frs_network_segment(conn, aoi = "BULK",
  to = "fresh.streams",
  break_sources = list(
    list(table = "working.barriers_15", label = "gradient_1500"),
    list(table = "working.falls", label = "blocked")))

# 3. Classify habitat per species
frs_habitat_classify(conn,
  table = "fresh.streams",
  to = "fresh.streams_habitat",
  species = c("CO", "BT", "ST"))
```

Or use the orchestrator for multi-WSG runs with any AOI:

``` r

# Province-wide with parallel workers
frs_habitat(conn, c("BULK", "MORR", "ZYMO"),
  to_streams = "fresh.streams",
  to_habitat = "fresh.streams_habitat",
  workers = 4, password = "postgres",
  break_sources = list(
    list(table = "working.falls", label = "blocked")))

# Custom AOI — sub-basin, territory, or any spatial extent
frs_habitat(conn,
  aoi = "wscode_ltree <@ '100.190442'::ltree",
  species = c("BT", "CO"),
  label = "richfield",
  to_streams = "fresh.streams",
  to_habitat = "fresh.streams_habitat")
```

See the [pkgdown site](https://newgraphenvironment.github.io/fresh/) for
vignettes and function reference.

## Primitives vs domain wrappers

fresh has two layers:

**Generic primitives** — segment / classify / cluster on the network:
[`frs_classify()`](https://newgraphenvironment.github.io/fresh/reference/frs_classify.md),
[`frs_break_find()`](https://newgraphenvironment.github.io/fresh/reference/frs_break_find.md),
[`frs_break_apply()`](https://newgraphenvironment.github.io/fresh/reference/frs_break_apply.md),
[`frs_network_segment()`](https://newgraphenvironment.github.io/fresh/reference/frs_network_segment.md),
[`frs_barriers_minimal()`](https://newgraphenvironment.github.io/fresh/reference/frs_barriers_minimal.md),
[`frs_col_generate()`](https://newgraphenvironment.github.io/fresh/reference/frs_col_generate.md),
[`frs_col_join()`](https://newgraphenvironment.github.io/fresh/reference/frs_col_join.md),
[`frs_aggregate()`](https://newgraphenvironment.github.io/fresh/reference/frs_aggregate.md),
[`frs_cluster()`](https://newgraphenvironment.github.io/fresh/reference/frs_cluster.md).
Plus FWA-spanning operations on arbitrary point datasets:
[`frs_network_features()`](https://newgraphenvironment.github.io/fresh/reference/frs_network_features.md)
(per-segment feature arrays for any FWA-snapped points),
[`frs_point_match()`](https://newgraphenvironment.github.io/fresh/reference/frs_point_match.md)
(match two point datasets along the network within in-stream distance),
[`frs_candidates_pick()`](https://newgraphenvironment.github.io/fresh/reference/frs_candidates_pick.md)
(score + filter + dedup, e.g. multi-stream PSCIS-to-stream selection),
[`frs_wsg_drainage()`](https://newgraphenvironment.github.io/fresh/reference/frs_wsg_drainage.md)
(watershed-group drainage-closure primitive). Domain-neutral building
blocks. Classify on any attribute into any label column. Break at any
position. Cluster by any connectivity rule. No assumptions about what’s
being modelled.

**Fish-habitat wrappers** —
[`frs_habitat()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat.md),
[`frs_habitat_classify()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat_classify.md),
[`frs_habitat_access()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat_access.md),
[`frs_habitat_overlay()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat_overlay.md),
[`frs_habitat_partition()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat_partition.md),
[`frs_habitat_predicates()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat_predicates.md),
[`frs_habitat_species()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat_species.md),
[`frs_params()`](https://newgraphenvironment.github.io/fresh/reference/frs_params.md).
Convenience wrappers that classify segments as
`accessible / spawning / rearing / lake_rearing / wetland_rearing` per
`species_code`, driven by per-species fish habitat definitions (a rules
YAML). The output schema is fish-specific.

For non-fish domains — thermal refugia, riparian connectivity,
sediment-transport models, custom classifications — compose the
primitives directly on your own output schema.
[`frs_classify()`](https://newgraphenvironment.github.io/fresh/reference/frs_classify.md)
is pipeable and takes any `label` column name. The wrappers are a
convenience, not the only way in.

## Using with link

For fish habitat and fish passage work, fresh pairs with
[link](https://www.newgraphenvironment.com/link/). link interprets
features — crossings, observations, falls, user-definite barriers,
habitat confirmations — and produces the two inputs that drive
[`frs_habitat_classify()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat_classify.md):

- **Break sources**: the per-table specs fresh consumes, which link
  builds and applies in
  [`lnk_pipeline_break()`](https://www.newgraphenvironment.com/link/reference/lnk_pipeline_break.html).
- **Barrier overrides** — a per-species skip list produced by
  [`lnk_barrier_overrides()`](https://www.newgraphenvironment.com/link/reference/lnk_barrier_overrides.html).
  Passed to `frs_habitat_classify(barrier_overrides = "...")`.

link’s `lnk_pipeline_*()` helpers wrap the network-modelling flow
end-to-end for a given config bundle, and
[`lnk_pipeline_run()`](https://www.newgraphenvironment.com/link/reference/lnk_pipeline_run.html)
chains them for one watershed group. See link’s [Parsnip River
article](https://www.newgraphenvironment.com/link/articles/pars-habitat-connectivity.html)
for a worked example.

Fresh still runs standalone on any break sources you construct yourself
— link is a convenient on-ramp, not a requirement.

## Ecosystem

| Package | Role |
|----|----|
| [link](https://www.newgraphenvironment.com/link/) | Build, compare and test fish habitat and access models, every fish habitat definition editable |
| **fresh** | Splits streams at barriers, classifies habitat by species, traces what’s upstream (this package) |
| [wet](https://www.newgraphenvironment.com/wet/) | Typical flow in nearly every stream, tested against gauges; station flow and temperature |
| [flooded](https://www.newgraphenvironment.com/flooded/) | Maps floodplains from terrain: the valley floor a river can spread across |
| [drift](https://www.newgraphenvironment.com/drift/) | Maps what changed in land cover, where and when, in a floodplain or any area, from free satellite maps or your own |
| [fly](https://www.newgraphenvironment.com/fly/) | Puts BC’s historic airphotos back on the map from free thumbnails |
| [cd](https://www.newgraphenvironment.com/cd/) | How far any BC watershed’s climate has shifted from your chosen baseline |
| [knowledge](https://www.newgraphenvironment.com/knowledge/) | Starts from each species’ life history and tunes its fish habitat definitions from where sampling did and did not catch it |
| [floodplains](https://www.newgraphenvironment.com/floodplains/) | Maps BC’s floodplains and how the land in them changed, one watershed group at a time |
| [crate](https://www.newgraphenvironment.com/crate/) | Canonical schemas for data that changes shape, and provenance receipts for outputs |
| [peek](https://www.newgraphenvironment.com/peek/) | Turns detection records from any survey into what was there and how often it was missed |
| [stac_floodplains_bc](https://www.newgraphenvironment.com/stac_floodplains_bc/) | Floodplains and land-cover change, a screen for where to look; by watershed group |

**Pipelines:**

- Fish habitat: **link → fresh**, with discharge from wet
- Land cover change: fresh (network) → flooded (floodplains) → drift
  (land cover change)

## License

MIT
