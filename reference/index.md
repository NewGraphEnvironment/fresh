# Package index

## Connect and query

Open a connection to an fwapg database and run SQL against it.

- [`frs_db_conn()`](https://newgraphenvironment.github.io/fresh/reference/frs_db_conn.md)
  : Connect to FWA PostgreSQL Database
- [`frs_db_query()`](https://newgraphenvironment.github.io/fresh/reference/frs_db_query.md)
  : Query FWA PostgreSQL Database
- [`frs_sql_num()`](https://newgraphenvironment.github.io/fresh/reference/frs_sql_num.md)
  : Write a Number as fresh Writes It into SQL
- [`frs_edge_types()`](https://newgraphenvironment.github.io/fresh/reference/frs_edge_types.md)
  : FWA Edge Type Lookup Table
- [`frs_migration_trial()`](https://newgraphenvironment.github.io/fresh/reference/frs_migration_trial.md)
  : Apply Database Migrations Inside a Transaction That Is Rolled Back

## Fetch and stage network data

Read streams, lakes and wetlands, and stage them in a working table.

- [`frs_stream_fetch()`](https://newgraphenvironment.github.io/fresh/reference/frs_stream_fetch.md)
  : Fetch FWA Stream Network Segments
- [`frs_lake_fetch()`](https://newgraphenvironment.github.io/fresh/reference/frs_lake_fetch.md)
  : Fetch FWA Lakes
- [`frs_wetland_fetch()`](https://newgraphenvironment.github.io/fresh/reference/frs_wetland_fetch.md)
  : Fetch FWA Wetlands
- [`frs_extract()`](https://newgraphenvironment.github.io/fresh/reference/frs_extract.md)
  : Stage Data to Working Schema
- [`frs_clip()`](https://newgraphenvironment.github.io/fresh/reference/frs_clip.md)
  : Clip Spatial Features to an AOI Polygon
- [`frs_order_filter()`](https://newgraphenvironment.github.io/fresh/reference/frs_order_filter.md)
  : Filter Stream Segments by Strahler Order

## Walk the network

What is upstream or downstream of a position on the network.

- [`frs_network()`](https://newgraphenvironment.github.io/fresh/reference/frs_network.md)
  : Query Multiple Tables Upstream or Downstream of a Network Position
- [`frs_network_upstream()`](https://newgraphenvironment.github.io/fresh/reference/frs_network_upstream.md)
  : Get Stream Segments Upstream of a Network Position
- [`frs_network_downstream()`](https://newgraphenvironment.github.io/fresh/reference/frs_network_downstream.md)
  : Get Stream Segments Downstream of a Network Position
- [`frs_network_prune()`](https://newgraphenvironment.github.io/fresh/reference/frs_network_prune.md)
  : Get Pruned Upstream Network
- [`frs_network_features()`](https://newgraphenvironment.github.io/fresh/reference/frs_network_features.md)
  : Per-Segment Arrays of Features Relative to a Stream Network
- [`frs_waterbody_network()`](https://newgraphenvironment.github.io/fresh/reference/frs_waterbody_network.md)
  : Get Waterbody Polygons Upstream or Downstream of a Network Position
- [`frs_near_river()`](https://newgraphenvironment.github.io/fresh/reference/frs_near_river.md)
  : Distance from Each Segment Down to the Nearest River
- [`frs_wsg_drainage()`](https://newgraphenvironment.github.io/fresh/reference/frs_wsg_drainage.md)
  : WSG Drainage Closure (FWA Topology)
- [`frs_wsg_outlets()`](https://newgraphenvironment.github.io/fresh/reference/frs_wsg_outlets.md)
  : FWA Watershed Group Outlets

## Points on the network

Snap, locate and match point datasets along the network.

- [`frs_point_snap()`](https://newgraphenvironment.github.io/fresh/reference/frs_point_snap.md)
  : Snap Points to the Nearest Stream
- [`frs_point_locate()`](https://newgraphenvironment.github.io/fresh/reference/frs_point_locate.md)
  : Locate a Point on the FWA Stream Network
- [`frs_point_match()`](https://newgraphenvironment.github.io/fresh/reference/frs_point_match.md)
  : Match Two Point Datasets Along FWA Network Within Instream Distance
- [`frs_candidates_pick()`](https://newgraphenvironment.github.io/fresh/reference/frs_candidates_pick.md)
  : Score, Filter, and Dedup Candidates per Key
- [`frs_feature_find()`](https://newgraphenvironment.github.io/fresh/reference/frs_feature_find.md)
  : Find Features on a Stream Network
- [`frs_feature_index()`](https://newgraphenvironment.github.io/fresh/reference/frs_feature_index.md)
  : Index Upstream/Downstream Features for Stream Segments

## Break and segment

Find break points and split the network at them.

- [`frs_network_segment()`](https://newgraphenvironment.github.io/fresh/reference/frs_network_segment.md)
  : Segment a Stream Network at Break Points
- [`frs_break()`](https://newgraphenvironment.github.io/fresh/reference/frs_break.md)
  : Break Stream Network at an Attribute Threshold
- [`frs_break_find()`](https://newgraphenvironment.github.io/fresh/reference/frs_break_find.md)
  : Find Gradient Break Locations on a Stream Network
- [`frs_break_apply()`](https://newgraphenvironment.github.io/fresh/reference/frs_break_apply.md)
  : Apply Break Points to Split Stream Geometry
- [`frs_break_validate()`](https://newgraphenvironment.github.io/fresh/reference/frs_break_validate.md)
  : Validate Breaks Against Upstream Evidence
- [`frs_barriers_minimal()`](https://newgraphenvironment.github.io/fresh/reference/frs_barriers_minimal.md)
  : Reduce Barriers to Downstream-Most Per Flow Path

## Attributes and classification

Add per-segment values and classify segments on any attribute.

- [`frs_col_join()`](https://newgraphenvironment.github.io/fresh/reference/frs_col_join.md)
  : Join Columns from a Lookup Table onto a Working Table
- [`frs_col_generate()`](https://newgraphenvironment.github.io/fresh/reference/frs_col_generate.md)
  : Convert Columns to PostgreSQL Generated Columns from Geometry
- [`frs_channel_width()`](https://newgraphenvironment.github.io/fresh/reference/frs_channel_width.md)
  : Estimate Channel Width from a Bankfull Regression
- [`frs_classify()`](https://newgraphenvironment.github.io/fresh/reference/frs_classify.md)
  : Classify Features by Attribute Ranges, Breaks, or Overrides
- [`frs_categorize()`](https://newgraphenvironment.github.io/fresh/reference/frs_categorize.md)
  : Categorize Features by Priority-Ordered Boolean Columns
- [`frs_aggregate()`](https://newgraphenvironment.github.io/fresh/reference/frs_aggregate.md)
  : Aggregate Features Along the Network from Points
- [`frs_cluster()`](https://newgraphenvironment.github.io/fresh/reference/frs_cluster.md)
  : Validate Cluster Connectivity on Stream Network

## Fish habitat

Which streams each species can reach, and where it can spawn and rear.

- [`frs_habitat()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat.md)
  : Run Habitat Pipeline
- [`frs_habitat_classify()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat_classify.md)
  : Classify Habitat for Multiple Species
- [`frs_habitat_connect()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat_connect.md)
  : Run the connectivity checks on classified habitat
- [`frs_habitat_partition()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat_partition.md)
  : Prepare a Partition for Habitat Classification
- [`frs_habitat_species()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat_species.md)
  : Classify Habitat for One Species
- [`frs_habitat_access()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat_access.md)
  : Compute Access Breaks at a Gradient Threshold
- [`frs_habitat_predicates()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat_predicates.md)
  : Build SQL predicates for one species' habitat classification
- [`frs_habitat_models()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat_models.md)
  : Which Size Model Each Watershed Group Is Classified On
- [`frs_near_river_specs()`](https://newgraphenvironment.github.io/fresh/reference/frs_near_river_specs.md)
  : The near_river Pairs a Set of Species' Rules Ask For
- [`frs_habitat_overlay()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat_overlay.md)
  : Overlay flags from one table onto another
- [`frs_order_child()`](https://newgraphenvironment.github.io/fresh/reference/frs_order_child.md)
  : Classify rearing on direct children of large-order streams
- [`frs_params()`](https://newgraphenvironment.github.io/fresh/reference/frs_params.md)
  : Load Habitat Model Parameter Sets
- [`frs_wsg_species()`](https://newgraphenvironment.github.io/fresh/reference/frs_wsg_species.md)
  : Species Present in a Watershed Group

## Watersheds

The watershed above a position, and sub-basins split at points.

- [`frs_watershed_at_measure()`](https://newgraphenvironment.github.io/fresh/reference/frs_watershed_at_measure.md)
  : Watershed at Measure
- [`frs_watershed_split()`](https://newgraphenvironment.github.io/fresh/reference/frs_watershed_split.md)
  : Split a Watershed into Sub-Basins at Break Points
