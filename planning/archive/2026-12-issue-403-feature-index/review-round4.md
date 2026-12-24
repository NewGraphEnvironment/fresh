# Code-check round 4 (closing round)

## Checklist read

- `code-check-infra.md`: in full.
- `code-check-r.md`: by heading. Read "Tests that silently do not run". 137 headings not read in full text.
- `code-check-shell.md`: by heading. The last commit holds no shell, so none read; 77 headings not read.
- `code-check-spatial.md`: by heading. Read "A point on a polygon edge can test outside on arm64 and inside on amd64", "sf: name validation must account for the geometry column", "sf: `st_intersection()` / `st_difference()` return a GEOMETRYCOLLECTION that QGIS will not draw", "FWA `upstream_route_measure` misses the next segment's start", "FWA main flow is not edge type 1000 alone", "FWA lookup area follows watershed codes, so side channels get the river's", "A relation between FWA watershed codes is not a place", "terra: `focal(na.rm = TRUE)` drops NA cells from the vote, so where you fill NA around a filter changes its output". 95 not read.
- `code-check.md`: by heading. Read "A proxy is not the property" (its instance table only in part), "A guard's scope, escape hatches, and remedies", "One fact derived twice", "Verification that reads its own output", "Written data outlives the fix" (rule text of these four, not their instance tables), "Documentation Staleness". 33 not read.
- index, diff and changed files read from file

## Claims

Set (a), the sentences the last commit wrote or changed, then (b), the other copies outside `planning/` of a fact they state. Queries ran on the local database, read only plus session temp tables.

| # | place | claim | how checked | verdict |
|---|---|---|---|---|
| 1 | R/frs_feature_index.R:135-136 | the codes are written out once by the cast, kept in place by the OFFSET | code line 139-142; the frozen-shape test passes; same pairs with and without the cast | true |
| 2 | R/frs_feature_index.R:136-137 | carried as they are, about one in six in BULK is a pointer into the network table's TOAST storage | `pg_column_toast_chunk_id()`: 5,542 of 32,472 wscodes (17 %), 5,599 of 30,046 local codes (19 %) | true |
| 3 | R/frs_feature_index.R:137-138 | a pointer is read again for every segment and feature pair | the extra time grows with the features: 0.9, 2.4 and 4.8 s for 171, 350 and 687 | true |
| 4 | R/frs_feature_index.R:138 | 4 to 5 times slower on that group | the function's own statement, A B B A: 4.5 times with 350 features on a narrow segments table; 1.7 to 2.3 times (171, 350, 687 features) on the table `frs_network_segment()` writes | false as an unqualified figure (finding 3) |
| 5 | tests/testthat/test-frs_feature_index.R:510 | the answer is the same either way, only slower | 82,674 pairs in both forms | true |
| 6 | tests/testthat/test-frs_feature_index.R:510-511 | only the statement can show it; the reason is beside the cast in `frs_feature_index()` | comment is at R lines 135-138, directly above the cast | true |
| 7 | data-raw/fwa_downstream_counts_399.R:1 | re-derives counts the research file gives | five sections against the file | true |
| 8 | data-raw/fwa_downstream_counts_399.R:3-4 | one row per count it derives: the value held, the value now, the image | code of `write_section()`; tsv files (the held value is blank where the row is new, as the script says) | true |
| 9 | data-raw/fwa_downstream_counts_399.R:22-23 | what it does not derive: timings, plan figures, counts of `fresh_default` | no such row in a tsv, but 3,229 in the file has no row either and is none of the three | false as the whole list (finding 1) |
| 10 | research/fwa_downstream_walk.md:3 | counts come from that script, in that log folder | script and folder | true but for 3,229 (finding 1) |
| 11 | research/fwa_downstream_walk.md:3 | the script's header lists what it does not derive | as 9 | false (finding 1) |
| 12 | research/fwa_downstream_walk.md:9 | the 10-argument form only calls the 11-argument one | saved body and `pg_proc`; its body is one call | true |
| 13 | research/fwa_downstream_walk.md:9 | so all of this holds for both | the 11-argument body never reads `upstream_route_measure_a`, the one argument filled from another | true |
| 14 | research/fwa_downstream_walk.md:22 | 3,227 of 3,229 BULK connector rows carry a `waterbody_key` | own count on a BULK table from `frs_network_segment()`: edge 1400 1,603 of 1,605, edge 1450 1,624 of 1,624 | true |
| 15 | research/fwa_downstream_walk.md:22 | those lie wholly inside the polygon with that key | 0 of the 3,227 fail `ST_Covers()` | true |
| 16 | research/fwa_downstream_walk.md:142 | GEOS 3.9.0 is the local fwapg's, as the header says | `postgis_geos_version()` today: 3.9.0 | true |
| 17 | research/fwa_downstream_walk.md:142 | it returns EMPTY for a vertical line inside a box | run today at x = 1000: `LINESTRING EMPTY`; `image_probe.txt` has 1000 and 1500 | true |
| 18 | data-raw/fwa_downstream_counts_399.R:6 | copy: the body section saves the 11-argument body | saved file holds it, and the 10-argument one | true |
| 19 | data-raw/fwa_downstream_counts_399.R:127 and counts_body.tsv row 1 | copy: the 10-argument form calls the 11-argument one with one measure twice | body passes `downstream_route_measure_a` twice | true |
| 20 | research/fwa_downstream_walk.md:41 | copy: the 11-argument body is true only on the blue line or for an ancestor-or-equal wscode | saved body, both branches | true |
| 21 | counts_bulk.tsv row 8 | copy: 3,227 connectors (1400, 1450) with a key | own count | true |
| 22 | counts_bulk.tsv rows 9-10 | copy: none over 1 m outside, none without a polygon | own `ST_Covers()` count, 0 | true |
| 23 | research/fwa_downstream_walk.md:22, first sentence | copy (which rows are connectors): about a third of connectors are side lines | 574 of 1,624 edge 1450 (35 %), but 574 of the 3,229 the same bullet now counts (18 %) | false for the bullet's own set (finding 2) |
| 24 | R/frs_near_river.R:22-26 | copy: connectors are edge types 1400 and 1450; FWA draws about a third as side lines | province: 99,170 of 555,539 (18 %); all are edge 1450, no edge 1400 row is a side line | false (finding 2) |
| 25 | R/frs_near_river.R:542-543 | copy: about a third of connectors as side lines | as 24 | false (finding 2) |
| 26 | man/frs_near_river.Rd:98-102 | generated copy of 24 | as 24 | false (finding 2) |
| 27 | docker/README.md:121 and docker/docker-compose.yml:24-25 | copy: `docker/`'s image was GEOS 3.9.0 up to 2026-11 and is 3.13 now | the compose file's pin; about the image, not the local database | true |
| 28 | NEWS.md:88-89 | copy: `docker/` pins the GEOS 3.13.1 image; 3.9.0 under arm64 can differ between calls | compose pin; `image_probe.txt` (556 and 557 points) | true |
| 29 | research/fwa_fetch_determinism.md:6, 37 | copy: the local fwapg is GEOS 3.9.0, the old `docker/` image | running database; `image_probe.txt` | true |
| 30 | R/utils.R:943 | copy: measured on PostGIS 3.5 / GEOS 3.9 | running database's versions | true |
| 31 | tests/testthat/test-frs_near_river.R:186-187 | copy: 3.9.0 gives EMPTY at x = 1000, 3.11 to 3.13 (arm64) the line | run today; `image_probe.txt` | true |
| 32 | research/README.md:10 | copy: what the walk file covers | row read; gives no count, image or slowdown | true |
| 33 | research/fwa_downstream_walk.md:142 | copy: GEOS 3.11.1, 3.12.2 and 3.13.1 return the line; `docker/` pins the 3.13.1 image | `image_probe.txt`, four images; compose file line 41 | true |
| 34 | R/frs_lake_fetch.R:15, R/frs_wetland_fetch.R:15, R/frs_watershed_at_measure.R:25 and their man pages; research/fwa_fetch_determinism.md:46 | copy: 3.9.0 on arm64 can give two answers on one database | `image_probe.txt`: 556 points 4 times, 557 points 16 times | true |

No copy of these facts was found in `dev/` or in CLAUDE.md above its marker, and no other copy of the pointer or slowdown figures.

Total: 34 claims; 26 true, 1 true but for one number, 7 false (three findings).

## Findings

- **[severity: fragile]** R/frs_near_river.R:22-26, R/frs_near_river.R:542-543, man/frs_near_river.Rd:98-102, and research/fwa_downstream_walk.md:22 — "FWA draws about a third of connectors as side lines" is about edge type 1450 only, but the help defines a connector as edge types 1400 and 1450 just above it. On that definition it is 18 %, in the province (99,170 of 555,539) and in BULK (574 of 3,229). No edge 1400 row is a side line. The last commit put the 3,229 beside the "third" in one bullet of the research file, so that bullet now uses two meanings of connector. A reader of the exported help who estimates how often the walk jumps to the centreline gets twice the true share. The help text is older than this branch; the research bullet was changed by the last commit. Saying "about a third of edge type 1450" fixes each. Reproduced by counting both edge types, side lines being `blue_line_key <> watershed_key`.
  - **Rule:** code-check.md "One fact derived twice"
- **[severity: fragile]** research/fwa_downstream_walk.md:3 with data-raw/fwa_downstream_counts_399.R:22-23 — line 3 says the counts come from the script and that "its header lists what it does not derive". The last commit added 3,229 (all BULK connector rows) at line 22, and the script writes only the 3,227 with a key. 3,229 is not a timing, a plan figure or a `fresh_default` count, so the header's list does not name it, and the section's own line says its figures come from the script's `bulk` and `province` sections. Someone who reruns the script and restamps the section dates a figure nobody took again. The number itself is right today. One row for all 1400 and 1450 rows closes it.
  - **Rule:** code-check.md "Written data outlives the fix"
- **[severity: fragile]** R/frs_feature_index.R:138 — "4 to 5 times slower on that group" depends on the segments table, and the comment does not say so. It holds on a narrow table whose codes are stored inline (4.5 times with 350 features, 2.8 to 3.0 with 171). On the table `frs_network_segment()` writes, the documented input, it is 1.7 to 2.3 times (1.2 against 2.1 s with 171 features, 2.1 against 4.5 s with 350, 3.9 against 8.7 s with 687). That table's own codes are partly out of line (5,635 of 32,472), so both forms pay for reading them. The cast is still worth having and the code is right. This is the weakest of the three: someone who checks the figure on fresh's own output gets half of it and may take the reason for wrong. Measured on the function's own statement, runs interleaved, no other active session, session temp tables only (so no parallel plan).
  - **Rule:** code-check-infra.md "Benchmark Postgres with a SELECT on an idle server, settings interleaved"

No bug, security problem or data loss was found in the branch diff. The feature-index test file was run from a copy of the branch's source: 13 tests, 0 failed, 0 skipped. link's code, in the local checkout, does not call `frs_feature_index()`.

Private text: the diff was searched for home paths, tailnet and private network addresses, host labels and credentials. The only match is the documented default password of the local container.
