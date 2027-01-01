# Findings — frs_cluster() can count spawning on another river as upstream, at a mouth on a one-label watershed code (#428)

## Exploration, 2027-01-01 (origin/main 79b71441, v0.68.1)

- `.frs_cluster_up_pred(conf_m, ind)` is called in four places: `.frs_cluster_upstream()` and phase 2 of `.frs_cluster_both()`, and the known-spawning branch of each. It is the only text that holds the step. The other `subpath()` in `R/` (`frs_network_features.R`) starts at one label and cannot give the empty code.
- The guard, evaluated on made-up rows on a local fwapg (PostgreSQL 17.5), the cluster at 0 m:

  | cluster (`ws` / `local`) | spawning | today | with `nlevel(...) > 1` |
  |---|---|---|---|
  | `100` / `100` | `900.1` / `900.1`, another river | TRUE | FALSE |
  | `100` / `100` | `900.1`, no local code | NULL | FALSE |
  | `100` / `100` | `999.1` / `999.1`, placeholder | TRUE | FALSE |
  | `100` / `100` | `100.5` / `100.5`, its tributary | TRUE | TRUE |
  | `100` / `100` | `100` / `100.4`, another line of the river, above | TRUE | TRUE |
  | `100` / `100.2` | `100` / `100.4`, the same | TRUE | TRUE |
  | `100` / none | `100` / `100.4`, or `100.5` / `100.5` | FALSE | FALSE |
  | `100.3` / `100.3` | `100.5` / `100.5`, a tributary of the river it joins | TRUE | TRUE |

- Seven frozen places hold the step in `sql_baseline_323.rds` (1, 1, 1, 1 and 3); `sql_baseline_85.rds` holds none. The record made from unedited code on this date is `identical()` to the stored one.
- bcfishpass's queries for BT, CH, CO, ST and WCT hold the step (`load_habitat_linear_ch.sql:189` and its siblings), each with `st.watershed_group_code = :'wsg'` on the spawning side.
- link reaches the check through `fresh::frs_habitat_connect()` in `lnk_pipeline_connect()`. Both its `default` and `bcfishpass` bundles cluster rearing for SK too, at 10 m. They also set a spawning cluster for SK, but its rear rule is a lake rule, so its spawning takes the connected-waterbody step and never this check.
- No text in the vignettes describes the step, and no bundled vignette data holds a segment on a one-label code (two bundles carry codes, 2,167 rows each, none), so no bundle is rebuilt.
- Stored builds on the local database hold LFRA with 22 segments on a one-label code that start under 10 m, in each of three builds read.
- No two stream lines of different rivers lie within 1 m of each other in LFRA (placeholders left out; the plan review's query). The other six groups were not read.
- No open issue or pull request in link names the cluster check.

## Review round 2, 2027-01-01: coastal rivers

- On a scratch database, `FWA_Upstream('900', '900.100000', '900.200000', '900.200000')` is TRUE, so with the guard a cluster on `900.100000` from 0 m is still kept by spawning on `900.200000`. The first label there is a stretch of coast (GeoBC 2010, section 2.5.1.2).
- 37 watershed groups have their outlet at 0 m on a two-label 9xx code (`inst/extdata/wsg_outlet.csv`: 900 7, 910 12, 920 9, 930 7, 940 1, 950 1). Filed as #438; how many clusters it reaches is not measured.
- Counted on the local fwapg the same day, placeholders left out: 32,893 segments (25,990 watershed codes) have a code of two labels or more, start within 10 m of a mouth, and have a parent code no segment carries. 31,420 of them are on codes that start with 9: 20,369 with two labels and 11,051 with three (the islands). The other 1,473 are on 100, 200, 300, 600 and 800.

## Issue context

**If we do it:** a rearing cluster is kept only for spawning it connects to. **If we never do:** a cluster at the mouth of a line on a top-level river can be kept by spawning on another river in the same table. No stored flag was seen to rest on it.

## Problem

When a cluster starts within `confluence_m` (10 m) of its line's mouth, the upstream check also tries the parent stream, `subpath(cm.wscode_ltree, 0, -1)` (`.frs_cluster_up_pred()` in `R/frs_cluster.R`). A code of one label, such as `100`, has no parent: `subpath()` returns the empty code, and every code lies under it. `FWA_Upstream()` then returns TRUE for any segment that has a local code, on any river whose code sorts above.

Run on 2026-12-29 on made-up session temp tables, with `direction` as `"upstream"` and as `"both"`:

| rearing cluster | only spawning | rearing |
|---|---|---|
| on `100`, from 0 m | on `900.100000` | kept (wrong) |
| on `100`, from 1,000 m | on `900.100000` | removed |
| on `100.300000`, from 0 m | on `900.100000` | removed |

## How far it reaches

- 3,754 stream segments have a one-label code and start within 10 m of a mouth. 3,456 are connectors (edge type 1450).
- In a table of one watershed group, 7 groups hold such a segment and a second river whose code sorts above: BARR, CHWK, FRCN, INKR, KISP, LFRA, LSKE. The check has no group filter, so a table of several groups widens this. The `999` placeholder codes sort above too.
- In one stored build of link's default run, only LFRA had spawning on such a river, for bull trout, chinook, coho and steelhead. The ordinary check, `FWA_Upstream()` from the segment itself, already finds spawning above all 19 rearing segments at a mouth there, so none rests on this step.

## Proposed

- [ ] Decide first: this step is part of the clustering rule fresh follows for parity with bcfishpass. Its queries for bull trout, chinook, coho, steelhead and westslope cutthroat hold it, each reading spawning in one watershed group only; its sockeye query does not hold it. fresh's check has no group filter, and `parameters_fresh.csv` clusters sockeye too. Guard it in fresh, or keep the rule as it is and say so in the help and in `research/fwa_upstream_predicate.md`, which will name this issue as the place it is decided.
- [ ] If guarded: try the parent stream only where the cluster's code has more than one label (`nlevel(cm.wscode_ltree) > 1`). One edit in `.frs_cluster_up_pred()` reaches both directions; the downstream check is another statement.
- [ ] A test for the first row of the table, in both directions.
- [ ] The statement is one frozen in `test-sql_baseline_323.R`; say why it changes.
- [ ] If guarded: correct each text that describes the unguarded step, or that says fresh runs this check as bcfishpass does. No test fails to name them, so search when the guard is written: `git grep -nE 'subpath|confluence|load_habitat_linear|[Tt]hree differences'`. On 2026-12-30 these were among them: the help of `frs_cluster()` and of `frs_habitat_connect()`; `research/fwa_upstream_predicate.md` and `research/bcfishpass_known_habitat.md`; the header of `data-raw/parameters_fresh.R`; comments in `test-frs_connectivity_wsg.R` and `test-frs_cluster.R`.
- [ ] link's suite before and after, and one LFRA run compared: `frs_habitat_connect()`, which link calls, runs this check.

Not covered: on a side line whose code has several labels, the step tries the river's parent and not the line the side line joins.

Found by the backlog sweep #427 while reading #423, which corrects the research file.

## Added by the backlog sweep of 2027-01-01

This is move 25 of `planning/backlog.md`. The body above stays the plan's source; batch 31 there adds what this pass ran and the files it touches. Its gate is the first task above.

- With the guard, the first row of the table reads "removed", and two other answers stay TRUE: spawning on `100.5` for a cluster on `100` (its own tributary), and for one on `100.3` at its mouth (a tributary of the river it joins, which only this step finds).
- `data-raw/fwa_upstream_checks_423.R` evaluates the same statement and stops when a row differs from the value it expects. Three rows of its `confluence` section change with the guard.
- The LFRA run is made on link's `default` and `bcfishpass` bundles.
- This goes before #265 changes the downstream walks, and before #167 tags the same test files.

