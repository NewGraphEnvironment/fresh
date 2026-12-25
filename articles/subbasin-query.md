# Subbasin Network Queries

Network subtraction: query everything *between* two points on the same
blue line key — upstream of the downstream boundary minus upstream of
the upstream boundary. No spatial clipping needed.

Here we zoom into a subbasin of the Neexdzii Kwa (Upper Bulkley River)
in the traditional territory of the Wet’suwet’en, bounded by Byman Creek
(downstream) and Ailport Creek (upstream). We pull streams, lakes,
wetlands, crossings, fish observations, and falls with
[`frs_network()`](https://newgraphenvironment.github.io/fresh/reference/frs_network.md)
from fresh (Irvine 2026a), then classify coho salmon habitat on those
streams with
[`frs_habitat()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat.md).
Streams, lakes and wetlands come from the BC Freshwater Atlas (Ministry
of Forests, Lands, Natural Resource Operations and Rural Development
2021b, 2021a, 2021c), and the subbasin polygon from
[`frs_watershed_at_measure()`](https://newgraphenvironment.github.io/fresh/reference/frs_watershed_at_measure.md),
which fwapg (Norris 2024c) builds from the Freshwater Atlas watersheds,
assessment watersheds and watershed groups (GeoBC 2022, 2011a, 2011b).
Crossings and falls are the tables bundled with fresh
(`inst/extdata/crossings.csv` and `falls.csv`), taken from bcfishpass
(Norris 2024b), and fish observations come from the provincial fish
observation data (Ministry of Environment, Knowledge Management 2024) as
placed on the network by bcfishobs (Norris 2024a). Roads (Ministry of
Forests, Lands, Natural Resource Operations and Rural Development
2020a), forest service roads (Ministry of Forests, Lands, Natural
Resource Operations and Rural Development 2020b), and railway (GeoBC
2025) are fetched via spatial query against the subbasin polygon. The
keymap draws the Bulkley and Morice watershed groups. The map is drawn
with tmap (Tennekes 2018) on sf objects (Pebesma 2018), styled from gq’s
layer registry (Irvine 2026b).

Coho habitat is fresh’s classification with the habitat rules it
bundles. Falls that block fish passage (`barrier_ind = TRUE`, the only
falls the bundled table holds) stop access; crossings do not, so the
habitat shown is the potential behind falls and steep gradients.
bcfishpass models coho habitat for the same streams, and it is the
reference fresh’s classification is compared against.

Lake rearing counts only where coho spawning lies within 10 km of the
lake along the network, and
[`frs_habitat()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat.md)
reads that spawning only among the segments it classifies. Here those
are the stream segments between the two points, so a lake whose
connecting spawning lay outside them would lose its lake rearing. None
does: classifying the whole Bulkley River watershed group instead gives
the same habitat on every stream shown.

Note that lakes and wetlands returned by
[`frs_network()`](https://newgraphenvironment.github.io/fresh/reference/frs_network.md)
can straddle watershed boundaries — they are matched by waterbody key on
the stream network, not clipped spatially. `frs_network(clip = aoi)`
clips them to the subbasin polygon (see
[`frs_clip()`](https://newgraphenvironment.github.io/fresh/reference/frs_clip.md));
this vignette leaves them whole.

The data were pulled and classified by
`data-raw/vignette_subbasin_query.R`. The query between the two points:

``` r

blk <- 360873822
drm_byman <- 208877     # just upstream of Byman Creek
drm_ailport <- 233564   # just upstream of Ailport Creek

# Subbasin polygon (downstream watershed minus upstream watershed)
aoi <- frs_watershed_at_measure(conn, blk, drm_byman,
  upstream_measure = drm_ailport)

result <- frs_network(conn, blk, drm_byman, upstream_measure = drm_ailport,
  tables = list(
    streams = "whse_basemapping.fwa_stream_networks_sp",
    lakes = "whse_basemapping.fwa_lakes_poly",
    wetlands = "whse_basemapping.fwa_wetlands_poly",
    crossings = "working.vignette_crossings",
    falls = list(table = "working.vignette_falls",
      cols = c("falls_name", "height_m", "barrier_ind", "blue_line_key",
               "downstream_route_measure", "watershed_group_code", "geom"))
  )
)

# Fish observations: a second call, since the database holding bcfishobs's
# observations can be another one (see the script's header)
result$fish_obs <- frs_network(conn_obs, blk, drm_byman,
  upstream_measure = drm_ailport,
  tables = list(
    fish_obs = list(
      table = "bcfishobs.observations",
      cols = c("observation_key", "species_code", "observation_date",
               "life_stage", "activity", "blue_line_key",
               "downstream_route_measure", "watershed_group_code", "geom"),
      wscode_col = "wscode", localcode_col = "localcode"
    )
  )
)
```

where `working.vignette_crossings` and `working.vignette_falls` are the
bundled crossings and falls with the watershed codes of the segment each
lies on, which
[`frs_network()`](https://newgraphenvironment.github.io/fresh/reference/frs_network.md)
traverses by. The falls columns are named because
[`frs_network()`](https://newgraphenvironment.github.io/fresh/reference/frs_network.md)’s
preset for a falls table expects bcfishpass’s `falls_id`, which the
bundled table does not carry. `wscode_col` and `localcode_col` are given
because bcfishobs names its watershed code columns `wscode` and
`localcode`, where
[`frs_network()`](https://newgraphenvironment.github.io/fresh/reference/frs_network.md)
looks for `wscode_ltree` and `localcode_ltree`. The province keeps
editing its observations, so a later edition adds, removes and moves
some of the ones shown here.

``` r

library(fresh)
#> 
#>  'Before, my competitiveness and my desire to reach a position enslaved me. I didn't value everything I received from the fruits of my labor because I gave importance and I revered power and material things.' - Farruko
#>   source
library(sf)
#> Linking to GEOS 3.12.1, GDAL 3.8.4, PROJ 9.4.0; sf_use_s2() is TRUE
library(tmap)

sf_use_s2(FALSE)
#> Spherical geometry (s2) switched off

d <- readRDS(system.file("extdata", "subbasin_data.rds", package = "fresh"))
aoi <- d$aoi; result <- d$result; roads_other <- d$roads_other
highways <- d$highways; fsr <- d$fsr; railway <- d$railway
bc <- d$bc; wsg <- d$wsg

# result$habitat has one row per piece, and a stream segment
# (linear_feature_id) can hold more than one, so count streams, not rows
hab <- result$habitat
stopifnot(!anyNA(hab$linear_feature_id),
  setequal(hab$linear_feature_id, result$streams$linear_feature_id),
  anyDuplicated(result$streams$linear_feature_id) == 0)
n_hab <- length(unique(hab$linear_feature_id[!is.na(hab$habitat_type)]))

# A piece both rearing and lake rearing is classed as rearing, so the
# lake rearing class holds only the lake pieces that fail the rearing rule
both <- hab$rearing %in% TRUE & hab$lake_rearing %in% TRUE
lake_only <- hab$lake_rearing %in% TRUE & !both
stopifnot(any(both), all(hab$habitat_type[both] == "Rearing"),
  any(lake_only), identical(lake_only, hab$habitat_type %in% "Lake rearing"))
km <- function(x) round(sum(as.numeric(st_length(x))) / 1000, 1)
```

2167 stream segments, 499 of them with coho habitat, 89 lakes, 323
wetlands, 341 crossings, 21 coho observations (172 total fish
observations), and 4 barrier falls — all from network subtraction, no
spatial clip. 178 road segments, 19 forest service road segments, and 10
railway segments clipped to the subbasin.

[`frs_habitat()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat.md)
splits the stream segments at gradient and access breaks, which gives
3262 pieces here. A piece that is both rearing and lake rearing is
classed, and drawn, as rearing, so the lake rearing class holds only the
10 pieces (0.5 km of the 199.7 km of classed habitat) that do not also
meet the rearing rule, and is barely visible on the map.

``` r

reg <- gq::gq_reg_main()

# Coho habitat class of each piece
co <- result$habitat
co$habitat_type <- factor(co$habitat_type,
  levels = c("Spawning", "Rearing", "Lake rearing"))

logo_path <- system.file("logo", "nge_icon_200.png", package = "gq")

tmap_mode("plot")
#> ℹ tmap modes "plot" - "view"
#> ℹ toggle with `tmap::ttm()`

# Keymap inset
keymap <- tm_shape(bc) +
  tm_borders(col = "grey60", lwd = 0.5) +
tm_shape(wsg) +
  tm_polygons(fill = "#a9e0ff", fill_alpha = 0.5, col = "#1f78b4", lwd = 0.5) +
tm_shape(aoi) +
  tm_polygons(fill = "#ef4545", col = "#ef4545", lwd = 0.3) +
tm_layout(
  frame = TRUE,
  bg.color = "white",
  inner.margins = c(0.02, 0.02, 0.02, 0.02)
)

# Expand bbox slightly to fill more vertical space
bb <- st_bbox(aoi)
y_pad <- (bb["ymax"] - bb["ymin"]) * 0.03
bb["ymin"] <- bb["ymin"] - y_pad
bb["ymax"] <- bb["ymax"] + y_pad
bb_box <- st_as_sfc(bb, crs = st_crs(aoi))

# Main map — draw order: wetlands, streams, lakes ON TOP of streams, then lines/points
m <- tm_shape(bb_box) +
  tm_borders(lwd = 0, col = NA) +
tm_shape(aoi) +
  tm_borders(col = "grey40", lwd = 1.5) +
tm_shape(result$wetlands) +
  do.call(tm_polygons, gq::gq_tmap_style(reg$layers$wetland)) +
tm_shape(result$streams) +
  tm_lines(col = "#a9e0ff", lwd = 0.3) +
tm_shape(result$lakes) +
  do.call(tm_polygons, gq::gq_tmap_style(reg$layers$lake))

# Lake labels
lakes_named <- result$lakes[!is.na(result$lakes$gnis_name_1) &
                              result$lakes$gnis_name_1 != "", ]
if (nrow(lakes_named) > 0) {
  m <- m + tm_shape(lakes_named) +
    tm_text("gnis_name_1", size = 0.5, col = "#1f78b4",
            fontface = "italic", shadow = TRUE)
}
#> 
#> ── tmap v3 code detected ───────────────────────────────────────────────────────
#> [v3->v4] `tm_text()`: migrate the layer options 'shadow' to 'options =
#> opt_tm_text(<HERE>)'

# Transport — FSRs first (thinnest), then roads, highways on top
if (nrow(fsr) > 0) {
  m <- m + tm_shape(fsr) + tm_lines(col = "#787878", lwd = 0.3)
}
if (nrow(roads_other) > 0) {
  m <- m + tm_shape(roads_other) + tm_lines(col = "#484848", lwd = 0.5)
}
if (nrow(highways) > 0) {
  m <- m + tm_shape(highways) + tm_lines(col = "#ffc485", lwd = 1.3)
}
if (nrow(railway) > 0) {
  m <- m + tm_shape(railway) + tm_lines(col = "black", lwd = 0.8, lty = "twodash")
}

# Coho habitat: spawning / rearing / lake rearing classified
co_habitat <- co[!is.na(co$habitat_type), ]

m <- m +
tm_shape(co_habitat) +
  tm_lines(
    col = "habitat_type",
    col.scale = tm_scale_categorical(
      levels = c("Spawning", "Rearing", "Lake rearing"),
      values = c("#129bdb", "#ff9f85", "#41AB5D")
    ),
    col.legend = tm_legend(title = "Modelled Coho Habitat"),
    lwd = 1.2
  )

# Points
if (nrow(result$crossings) > 0) {
  m <- m + tm_shape(result$crossings) +
    tm_symbols(shape = 4, fill = "grey30", col = "grey30", size = 0.25)
}
if (nrow(result$falls) > 0) {
  m <- m + tm_shape(result$falls) +
    tm_symbols(shape = 15, fill = "black", size = 0.5)
}
fish_obs_co <- result$fish_obs[result$fish_obs$species_code == "CO", ]
if (nrow(fish_obs_co) > 0) {
  m <- m + tm_shape(fish_obs_co) +
    tm_symbols(shape = 17, fill = "#db1e2a", size = 0.5)
}

# Manual legends (tmap v4 syntax)
m <- m +
tm_add_legend(
  type = "lines",
  labels = c("Stream", "Highway", "Road", "Forest Service Road", "Railway"),
  col = c("#a9e0ff", "#ffc485", "#484848", "#787878", "black"),
  lwd = c(0.5, 1.3, 0.5, 0.3, 0.8),
  lty = c("solid", "solid", "solid", "solid", "twodash")
) +
tm_add_legend(
  type = "polygons",
  labels = c("Lake", "Wetland"),
  fill = c("#dcecf4", "#a3cdb9")
) +
tm_add_legend(
  type = "symbols",
  labels = c("Barrier falls", "Crossing", "CO Observation"),
  shape = c(15, 4, 17),
  fill = c("black", "grey30", "#db1e2a"),
  size = c(0.5, 0.25, 0.5)
)

# Layout: tight margins, elements close to frame edges
m <- m +
tm_scalebar(
  breaks = c(0, 1, 2, 3),
  text.size = 0.5,
  position = c("center", "bottom"),
  margins = c(0, 0, 0, 0)
) +
tm_logo(logo_path, position = c("right", "top"), height = 2.5,
        margins = c(0, 0, 0, 0)) +
tm_layout(
  frame = TRUE,
  frame.lwd = 0.5,
  asp = 0,
  legend.position = c("left", "bottom"),
  inner.margins = c(0.04, 0.001, 0.001, 0.001),
  outer.margins = c(0.003, 0.003, 0.003, 0.003),
  meta.margins = 0
)

# Print with keymap inset — tight to bottom-right corner
print(m)
print(keymap, vp = grid::viewport(x = 0.86, y = 0.12, width = 0.25, height = 0.22))
```

![Byman-Ailport subbasin of the Neexdzii Kwa showing coho spawning
(blue), rearing (salmon) and lake rearing (green, only where a lake
piece does not also meet the rearing rule) habitat classified by fresh.
Black squares: barrier falls; grey crosses: road and stream crossings,
both from the tables bundled with fresh. Red triangles: coho
observations. Highways (yellow), roads (dark grey), forest service roads
(light grey), and railway (dashed) clipped to the subbasin. Inset shows
the Bulkley and Morice watershed groups within British
Columbia.](subbasin-query_files/figure-html/plot-subbasin-1.png)

Byman-Ailport subbasin of the Neexdzii Kwa showing coho spawning (blue),
rearing (salmon) and lake rearing (green, only where a lake piece does
not also meet the rearing rule) habitat classified by fresh. Black
squares: barrier falls; grey crosses: road and stream crossings, both
from the tables bundled with fresh. Red triangles: coho observations.
Highways (yellow), roads (dark grey), forest service roads (light grey),
and railway (dashed) clipped to the subbasin. Inset shows the Bulkley
and Morice watershed groups within British Columbia.

## References

GeoBC. 2011a. *Freshwater Atlas Assessment Watersheds*. BC Data
Catalogue.
<https://catalogue.data.gov.bc.ca/dataset/freshwater-atlas-assessment-watersheds>.

GeoBC. 2011b. *Freshwater Atlas Watershed Groups*. BC Data Catalogue.
<https://catalogue.data.gov.bc.ca/dataset/freshwater-atlas-watershed-groups>.

GeoBC. 2022. *Freshwater Atlas Watersheds*. BC Data Catalogue.
<https://catalogue.data.gov.bc.ca/dataset/freshwater-atlas-watersheds>.

GeoBC. 2025. *Railway Track Line*. BC Data Catalogue.
<https://catalogue.data.gov.bc.ca/dataset/railway-track-line>.

Irvine, Allan. 2026a. *Fresh: Freshwater Referenced Spatial Hydrology*.
New Graph Environment Ltd. <https://doi.org/10.5281/zenodo.23524744>.

Irvine, Allan. 2026b. *Gq: One Set of Map Styles for QGIS, Report
Figures and Web Maps*. New Graph Environment Ltd.
<https://doi.org/10.5281/zenodo.23524719>.

Ministry of Environment, Knowledge Management. 2024. *Known BC Fish
Observations and BC Fish Distributions*. BC Data Catalogue.
<https://catalogue.data.gov.bc.ca/dataset/known-bc-fish-observations-and-bc-fish-distributions>.

Ministry of Forests, Lands, Natural Resource Operations and Rural
Development. 2020a. *Digital Road Atlas (DRA) - Master
Partially-Attributed Roads*. BC Data Catalogue.
<https://catalogue.data.gov.bc.ca/dataset/digital-road-atlas-dra-master-partially-attributed-roads>.

Ministry of Forests, Lands, Natural Resource Operations and Rural
Development. 2020b. *Forest Tenure Road Section Lines*. BC Data
Catalogue.
<https://catalogue.data.gov.bc.ca/dataset/forest-tenure-road-section-lines>.

Ministry of Forests, Lands, Natural Resource Operations and Rural
Development. 2021a. *Freshwater Atlas Lakes*. BC Data Catalogue.
<https://catalogue.data.gov.bc.ca/dataset/freshwater-atlas-lakes>.

Ministry of Forests, Lands, Natural Resource Operations and Rural
Development. 2021b. *Freshwater Atlas Stream Network*. BC Data
Catalogue.
<https://catalogue.data.gov.bc.ca/dataset/freshwater-atlas-stream-network>.

Ministry of Forests, Lands, Natural Resource Operations and Rural
Development. 2021c. *Freshwater Atlas Wetlands*. BC Data Catalogue.
<https://catalogue.data.gov.bc.ca/dataset/freshwater-atlas-wetlands>.

Norris, Simon. 2024a. *Bcfishobs*. GitHub repository.
<https://github.com/smnorris/bcfishobs>.

Norris, Simon. 2024b. *Bcfishpass*. GitHub repository.
<https://github.com/smnorris/bcfishpass>.

Norris, Simon. 2024c. *Fwapg*. GitHub repository.
<https://github.com/smnorris/fwapg>.

Pebesma, Edzer. 2018. “Simple Features for R: Standardized Support for
Spatial Vector Data.” *The R Journal* 10 (1): 439–46.
<https://doi.org/10.32614/RJ-2018-009>.

Tennekes, Martijn. 2018. “tmap: Thematic Maps in R.” *Journal of
Statistical Software* 84 (6): 1–39.
<https://doi.org/10.18637/jss.v084.i06>.
