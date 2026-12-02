# FWA Network Queries

`fresh` (Irvine 2026a) wraps the network functions of
[fwapg](https://github.com/smnorris/fwapg) (Norris 2024b) in composable
R functions for upstream/downstream network queries, habitat model
filtering, and waterbody traversal.
[`frs_network()`](https://newgraphenvironment.github.io/fresh/reference/frs_network.md)
and the upstream and downstream queries take the table to read as an
argument, so the same calls work across BC Freshwater Atlas (FWA) base
tables (Ministry of Forests, Lands, Natural Resource Operations and
Rural Development 2021b, 2021a, 2021c) and the model views that
[bcfishpass](https://github.com/smnorris/bcfishpass) (Norris 2024a)
publishes, which this vignette queries.

Here we work in the Neexdzii Kwa (Upper Bulkley River) watershed in the
traditional territory of the Wet’suwet’en — querying upstream of the
Neexdzii Kwa / Wedzin Kwa confluence to pull the full stream network,
then zooming in to order 4+ coho rearing/spawning habitat from
bcfishpass. Results come back as sf objects (Pebesma 2018), and the map
below takes its styles from gq’s layer registry (Irvine 2026b).

``` r

library(fresh)
library(sf)
#> Linking to GEOS 3.13.0, GDAL 3.8.5, PROJ 9.5.1; sf_use_s2() is TRUE

conn <- frs_db_conn()

blk <- 360873822
drm <- 166030.4

# Watershed AOI via frs_watershed_at_measure()
aoi <- frs_watershed_at_measure(conn, blk, drm)

# Full upstream network: streams, coho habitat, lakes, wetlands — one call
result <- frs_network(conn, blk, drm, tables = list(
  streams = "whse_basemapping.fwa_stream_networks_sp",
  co = list(
    table = "bcfishpass.streams_co_vw",
    cols = c("segmented_stream_id", "blue_line_key", "waterbody_key",
             "gnis_name", "stream_order", "channel_width", "mapping_code",
             "rearing", "spawning", "access", "geom"),
    wscode_col = "wscode",
    localcode_col = "localcode",
    extra_where = "(s.rearing > 0 OR s.spawning > 0)"
  ),
  lakes = "whse_basemapping.fwa_lakes_poly",
  wetlands = "whse_basemapping.fwa_wetlands_poly"
))

streams_all <- result$streams
co_habitat <- result$co
lakes <- result$lakes
wetlands <- result$wetlands
```

8876 stream segments in the full network narrow to 2133 coho habitat
segments with rearing or spawning (orders 1, 2, 3, 4, 5, 6). 363 lakes
and 1293 wetlands upstream.

``` r

reg <- gq::gq_reg_main()
cls <- gq::gq_tmap_classes(reg$layers$streams_salmon)
lake_style <- gq::gq_tmap_style(reg$layers$lake)
wetland_style <- gq::gq_tmap_style(reg$layers$wetland)

co_habitat$col <- cls$values[co_habitat$mapping_code]
co_habitat$col[is.na(co_habitat$col)] <- "#999999"
co_habitat$lwd <- ifelse(co_habitat$spawning > 0, 1.7, 1.0)

plot(st_geometry(aoi), col = NA, border = "grey40", lwd = 1.5, main = "")
if (nrow(wetlands) > 0) {
  plot(st_geometry(wetlands), col = wetland_style$fill,
       border = wetland_style$fill, add = TRUE)
}
if (nrow(lakes) > 0) {
  plot(st_geometry(lakes), col = lake_style$fill,
       border = lake_style$col, add = TRUE)
}
plot(st_geometry(streams_all), col = "#a9e0ff", lwd = 0.3, add = TRUE)
plot(st_geometry(co_habitat), col = co_habitat$col,
     lwd = co_habitat$lwd, add = TRUE)

present <- names(cls$values) %in% unique(co_habitat$mapping_code)
legend(
  "topright",
  legend = c("Watershed AOI", "Stream", cls$labels[present], "Lake", "Wetland"),
  col = c("grey40", "#a9e0ff", cls$values[present], lake_style$col, wetland_style$fill),
  pch = c(NA, NA, rep(NA, sum(present)), 15, 15),
  lwd = c(1.5, 0.8, rep(2, sum(present)), NA, NA),
  pt.cex = c(NA, NA, rep(NA, sum(present)), 1.5, 1.5),
  cex = 0.7, bg = "white"
)
```

![Upstream network from the Neexdzii Kwa / Wedzin Kwa confluence. Light
blue: all FWA streams. Coloured overlay: coho rearing and spawning
habitat (order 4+) from bcfishpass, styled with the gq
registry.](figure/plot-network-1.png)

Upstream network from the Neexdzii Kwa / Wedzin Kwa confluence. Light
blue: all FWA streams. Coloured overlay: coho rearing and spawning
habitat (order 4+) from bcfishpass, styled with the gq registry.

See the [function
reference](https://newgraphenvironment.github.io/fresh/reference/) for
the full API.

## References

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
