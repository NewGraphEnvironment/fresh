# FWA Network Queries

`fresh` (Irvine 2026a) wraps the network functions of
[fwapg](https://github.com/smnorris/fwapg) (Norris 2024b) in composable
R functions for upstream/downstream network queries, habitat
classification, and waterbody traversal.
[`frs_network()`](https://newgraphenvironment.github.io/fresh/reference/frs_network.md)
takes the tables to read as an argument, so one call pulls streams,
lakes and wetlands from the BC Freshwater Atlas (FWA) (Ministry of
Forests, Lands, Natural Resource Operations and Rural Development 2021b,
2021a, 2021c) along with any point table placed on the same network.

Here we work in the Neexdzii Kwa (Upper Bulkley River) watershed in the
traditional territory of the Wet’suwet’en: everything upstream of the
Neexdzii Kwa / Wedzin Kwa confluence, with coho salmon habitat
classified on it by
[`frs_habitat()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat.md).
The watershed polygon comes from
[`frs_watershed_at_measure()`](https://newgraphenvironment.github.io/fresh/reference/frs_watershed_at_measure.md),
which fwapg builds from the FWA watersheds, assessment watersheds and
watershed groups (GeoBC 2022, 2011a, 2011b). Results come back as sf
objects (Pebesma 2018), and the map below takes its lake and wetland
styles from gq’s layer registry (Irvine 2026b).

## Query and classify

The data were pulled and classified by
`data-raw/vignette_fwa_network_query.R` against a database built by
fwapg. The query is one
[`frs_network()`](https://newgraphenvironment.github.io/fresh/reference/frs_network.md)
call, which also reads the bundled falls placed on the network:

``` r

blk <- 360873822
drm <- 166030.4

aoi <- frs_watershed_at_measure(conn, blk, drm)

result <- frs_network(conn, blk, drm, tables = list(
  streams = "whse_basemapping.fwa_stream_networks_sp",
  lakes = "whse_basemapping.fwa_lakes_poly",
  wetlands = "whse_basemapping.fwa_wetlands_poly",
  falls = list(table = "working.vignette_falls",
    cols = c("falls_name", "height_m", "barrier_ind", "blue_line_key",
             "downstream_route_measure", "watershed_group_code", "geom"))
))
```

Coho habitat is classified on the same segments with the habitat rules
fresh bundles. Waterfalls that block fish passage stop access: they come
from the falls table bundled with fresh (`inst/extdata/falls.csv`, taken
from bcfishpass (Norris 2024a)) and are labelled `blocked`, the label
[`frs_habitat()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat.md)
blocks on. Road and stream crossings are not barriers here, so the
habitat shown is the potential behind falls and steep gradients.

Lake and wetland rearing count only where coho spawning lies within 10
km of them along the network, and
[`frs_habitat()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat.md)
reads that spawning only among the segments it classifies. Here those
are the segments upstream of the confluence, so a lake whose connecting
spawning lay outside them would lose its lake rearing. None does:
classifying the whole Bulkley River watershed group instead gives the
same habitat on every segment shown.

``` r

frs_habitat(conn,
  aoi = sprintf("linear_feature_id IN (%s)",
    paste(result$streams$linear_feature_id, collapse = ", ")),
  species = "CO", label = "neexdzii",
  break_sources = list(
    list(table = "working.falls", where = "barrier_ind = TRUE",
         label = "blocked")))
```

## Results

``` r

library(fresh)
#> 
#>  'Before, my competitiveness and my desire to reach a position enslaved me. I didn't value everything I received from the fruits of my labor because I gave importance and I revered power and material things.' - Farruko
#>   source
library(sf)
#> Linking to GEOS 3.12.1, GDAL 3.8.4, PROJ 9.4.0; sf_use_s2() is TRUE

d <- readRDS(system.file("extdata", "fwa_network_query.rds",
  package = "fresh"))
aoi <- d$aoi
streams <- d$streams
habitat <- d$habitat
lakes <- d$lakes
wetlands <- d$wetlands
falls <- d$falls

n_type <- table(factor(habitat$habitat_type,
  levels = c("Spawning", "Rearing", "Lake rearing")))
```

The 8876 stream segments upstream of the confluence hold 2022 km of
stream accessible to coho.
[`frs_habitat()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat.md)
splits them at gradient and access breaks into 14896 pieces, of which
1184 are spawning habitat, a further 1296 rearing and 59 lake rearing,
in stream orders 1, 2, 3, 4, 5, 6. A piece that is both rearing and lake
rearing is counted once, as rearing, and drawn as rearing. 363 lakes,
1293 wetlands and 21 barrier falls lie upstream.

``` r

reg <- gq::gq_reg_main()
lake_style <- gq::gq_tmap_style(reg$layers$lake)
wetland_style <- gq::gq_tmap_style(reg$layers$wetland)

cols_habitat <- c(Spawning = "#129bdb", Rearing = "#ff9f85",
  "Lake rearing" = "#41AB5D")

plot(st_geometry(aoi), col = NA, border = "grey40", lwd = 1.5, main = "")
if (nrow(wetlands) > 0) {
  plot(st_geometry(wetlands), col = wetland_style$fill,
       border = wetland_style$fill, add = TRUE)
}
if (nrow(lakes) > 0) {
  plot(st_geometry(lakes), col = lake_style$fill,
       border = lake_style$col, add = TRUE)
}
plot(st_geometry(streams), col = "#a9e0ff", lwd = 0.3, add = TRUE)
for (h in c("Lake rearing", "Rearing", "Spawning")) {
  sub <- habitat[habitat$habitat_type == h, ]
  if (nrow(sub) > 0) {
    plot(st_geometry(sub), col = cols_habitat[[h]],
         lwd = if (h == "Spawning") 1.7 else 1.0, add = TRUE)
  }
}
if (nrow(falls) > 0) {
  plot(st_geometry(falls), pch = 15, col = "black", cex = 0.8, add = TRUE)
}

legend(
  "topright",
  legend = c("Watershed AOI", "Stream", names(cols_habitat), "Barrier falls",
             "Lake", "Wetland"),
  col = c("grey40", "#a9e0ff", cols_habitat, "black", lake_style$col,
          wetland_style$fill),
  pch = c(NA, NA, NA, NA, NA, 15, 15, 15),
  lwd = c(1.5, 0.8, 2, 2, 2, NA, NA, NA),
  pt.cex = c(NA, NA, NA, NA, NA, 1, 1.5, 1.5),
  cex = 0.7, bg = "white"
)
```

![Upstream network from the Neexdzii Kwa / Wedzin Kwa confluence. Light
blue: all FWA streams. Coho habitat classified by fresh: spawning
(blue), rearing (salmon) and lake rearing (green). Black squares:
barrier falls from the falls table bundled with fresh. Lakes and
wetlands styled with the gq
registry.](fwa-network-query_files/figure-html/plot-network-1.png)

Upstream network from the Neexdzii Kwa / Wedzin Kwa confluence. Light
blue: all FWA streams. Coho habitat classified by fresh: spawning
(blue), rearing (salmon) and lake rearing (green). Black squares:
barrier falls from the falls table bundled with fresh. Lakes and
wetlands styled with the gq registry.

bcfishpass models coho habitat for the same streams, and it is the
reference fresh’s classification is compared against. See the [function
reference](https://newgraphenvironment.github.io/fresh/reference/) for
the full API.

## References

GeoBC. 2011a. *Freshwater Atlas Assessment Watersheds*. BC Data
Catalogue.
<https://catalogue.data.gov.bc.ca/dataset/freshwater-atlas-assessment-watersheds>.

GeoBC. 2011b. *Freshwater Atlas Watershed Groups*. BC Data Catalogue.
<https://catalogue.data.gov.bc.ca/dataset/freshwater-atlas-watershed-groups>.

GeoBC. 2022. *Freshwater Atlas Watersheds*. BC Data Catalogue.
<https://catalogue.data.gov.bc.ca/dataset/freshwater-atlas-watersheds>.

Irvine, Allan. 2026a. *Fresh: Freshwater Referenced Spatial Hydrology*.
New Graph Environment Ltd. <https://doi.org/10.5281/zenodo.23524744>.

Irvine, Allan. 2026b. *Gq: One Set of Map Styles for QGIS, Report
Figures and Web Maps*. New Graph Environment Ltd.
<https://doi.org/10.5281/zenodo.23524719>.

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

Norris, Simon. 2024a. *Bcfishpass*. GitHub repository.
<https://github.com/smnorris/bcfishpass>.

Norris, Simon. 2024b. *Fwapg*. GitHub repository.
<https://github.com/smnorris/fwapg>.

Pebesma, Edzer. 2018. “Simple Features for R: Standardized Support for
Spatial Vector Data.” *The R Journal* 10 (1): 439–46.
<https://doi.org/10.32614/RJ-2018-009>.
