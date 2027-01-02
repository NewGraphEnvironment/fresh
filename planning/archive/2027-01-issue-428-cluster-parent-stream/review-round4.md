## Checklist read

- code-check-infra.md: in full
- code-check-python.md: in full
- code-check-r.md: 7 headings read (evidence blocks skipped), 137 not. Read: Forked `parallel::mclapply()` workers; Postgres row order is never fixed; A database driver's value is not a base R type; A CTE used once; `$` on a list partial-matches; `c(name = x)`; `bind_rows()` of all-`NULL`
- code-check-shell.md: 1 heading read (A verification command can be shadowed), 80 not
- code-check-spatial.md: 5 headings read (FWA main flow; A relation between FWA watershed codes is not a place; A Freshwater Atlas main stem's downstream end; `parallel::mclapply()` over a remote raster; The BC WFS caps an un-paged `GetFeature`), 98 not
- code-check.md: the prose of all 14 mechanisms, and 2 more headings (Documentation Staleness; An assertion that matches an interpolated value), 23 not
- index, diff and changed files read from file

## Enumeration

Every sentence and statement in the last commit's diff, the copies of each fact it changed, and round 3's five findings. "Scratch" is a run on the scratch server. "Atlas" is the public BC stream network service, read on 2027-01-01; "guide" is GeoBC 2010, the Freshwater Atlas User Guide.

Total: 50 rows.

| # | place | claim or statement | verdict | how checked |
|---|---|---|---|---|
| 1 | R/frs_cluster.R:53-54 (man :75-76) | a coastal river has a code of two labels | **false** (finding 1): a river on a small coastal island has three | guide Table 7; Atlas; `wsg_outlet.csv` |
| 2 | R/frs_cluster.R:54-55 (man :76-77) | the first label is a stretch of coast, not a stream | true of the two-label ones; on an island the parent the step tries is the island's code | guide Tables 6 and 7 |
| 3 | R/frs_cluster.R:55-56 (man :77-78) | there the check can still count another river of that coast | true for two labels: `920.388982` is kept by `920.559826`, both directions. On an island it is another stream of that island | scratch |
| 4 | R/frs_cluster.R:50-53 (man :72-75), unchanged lead-in | only on more than one label; a one-label cluster is never kept by another river | true | scratch: `100` by `900.100000`, and `990` by a placeholder, both removed |
| 5 | R/frs_cluster.R:752-754 | a coastal river's first label is no stream, and there the step runs | true | code; guide |
| 6 | R/frs_habitat.R:1075 (man :116) | two differences have nothing to do with `known` | true of the rearing cluster check of the five species the paragraph names; not a full list (see "not filed") | bcfishpass at 7bafb952 |
| 7 | R/frs_habitat.R:1075-1077 (man :116-118) | both cluster checks read spawning in every group of `table`; bcfishpass's queries read one | true | scratch: kept by spawning in another group, upstream and downstream; both conditions are in bt, ch, co, st and wct |
| 8 | R/frs_habitat.R:1077-1080 (man :118-121) | the upstream check also tries the parent stream, here on more than one label, there on every code | true | code; the step is in the five queries, not in sk |
| 9 | man/frs_cluster.Rd, man/frs_habitat_connect.Rd | copies of the roxygen | same bytes | roxygenised a copy of HEAD, compared with `cmp` |
| 10 | cluster_confluence_link_428.R:28-30 | the seven groups, and 1 m is the distance segments are joined at | true | `counts.tsv`; `ST_ClusterDBSCAN(geom, 1, 1)` |
| 11 | cluster_confluence_link_428.R:31-32 | two rivers are two first labels; coastal rivers of one prefix read as one | true | code |
| 12 | cluster_confluence_link_428.R:33-34 | `rivers.csv` has the pairs on one first label, which shows the search finds pairs | true | log; `stopifnot()` |
| 13 | cluster_confluence_link_428.R:34-35 | `rivers_pairs.csv` has each pair of two rivers, with how many segments the group has of each | true | scratch; log: 32,092 and 1, and `rivers.csv` has 32,093 |
| 14 | cluster_confluence_link_428.R:110-116 | temp table `s`: one group, no placeholder, ids as text | no fault; a missing code is left out, as before | code; scratch |
| 15 | cluster_confluence_link_428.R:117-118 | index and `ANALYZE` on `s` | no fault; the name resolves to the session's temp table | scratch |
| 16 | cluster_confluence_link_428.R:119-122 | `pair`: each pair once, and whether its rivers differ | no fault; ids compare as text on both sides, so a pair is neither lost nor doubled (fixture with ids 9, 10, 11, 100) | scratch |
| 17 | cluster_confluence_link_428.R:124-130 | counts | the same as the old statement on one fixture: 1 and 5 | scratch, old and new side by side |
| 18 | cluster_confluence_link_428.R:131-144 | pairs: one row per pair, the lower river first, segments counted per river | no fault: 5 rows for 5 pairs, a placeholder and another group's row left out; the order is on a unique key | scratch |
| 19 | cluster_confluence_link_428.R:145 | `one()` returns both frames before the connection closes | true | scratch |
| 20 | cluster_confluence_link_428.R:146-148 | a failed or lost worker stops the run | true: an error is a `try-error`, and a worker that returns nothing leaves fewer than 7 rows | code |
| 21 | cluster_confluence_link_428.R:149-152 | bind, then require 7 groups, a pair on one river in each, and as many pair rows as counted | no fault; a group with no pair gives no row | code; log |
| 22 | cluster_confluence_link_428.R:153-156 | both files written, both printed | true | code; both logs committed |
| 23 | logs/cluster_confluence_428/rivers.csv | the counts did not move in the rewrite | true: all seven rows equal, one column gone | compared with the commit before |
| 24 | logs/cluster_confluence_428/rivers_pairs.csv | two rows, one connector | agrees with `rivers.csv` and with every text that quotes it | read |
| 25 | fwa_upstream_checks_423.R:1-2 | re-derives the truth tables and the network counts | true | the sections; the counts quoted are rows of `counts.tsv` |
| 26 | fwa_upstream_checks_423.R:2-3 | the counts on a link build and of two rivers' lines come from the other script | true | both log folders |
| 27 | fwa_upstream_checks_423.R:9-11 | more than one label, which a coastal river's has | true of the two-label and the island ones; the Alsek, in the guide's coastal series, has one (`990`, the TATR row of `wsg_outlet.csv`) (finding 1) | guide Tables 5 and 6 |
| 28 | fwa_upstream_checks_423.R:292-293 | the coastal row: `900.100000` and `900.200000`, TRUE | true | `confluence.tsv` |
| 29 | research/fwa_upstream_predicate.md:3 | what each script writes, and where | true | the scripts' `out_dir`; the logs |
| 30 | research/fwa_upstream_predicate.md:3 | on a coastal river it still tries the coast's prefix | **false on an island** (finding 1): it tries the island's code | scratch: `905.354245.169155` is kept by `905.354245.211709`, not by another island of `905` |
| 31 | research/fwa_upstream_predicate.md:174-176 | a coastal river's code has two labels, and the first is coast | **false** (finding 1) | as row 1 |
| 32 | research/fwa_upstream_predicate.md:200-201 | on a coastal river the parent's code is a coast prefix | **false on an island** (finding 1) | as row 30 |
| 33 | research/fwa_upstream_predicate.md:201-203 | the second call counts any other river of that prefix whose code sorts above | true of two-label codes | scratch |
| 34 | research/fwa_upstream_predicate.md:203-204 | 37 groups have their outlet at 0 m on such a code | true | counted again: 37 |
| 35 | research/fwa_upstream_predicate.md:215 | the column "through 0.68.1" is no longer in the log | true of the three values that changed, the ones that matter | the log on main and now |
| 36 | research/fwa_upstream_predicate.md:244-248 | six groups have none; LSKE has one place, a connector, the group's only segment of that river, on a side stream of the Skeena | true | `rivers.csv`, `rivers_pairs.csv`: edge type 1450, 1 segment |
| 37 | research/bcfishpass_known_habitat.md:71 | two differences have nothing to do with known spawning | as row 6 | as row 6 |
| 38 | research/bcfishpass_known_habitat.md:71 | both checks read every group; `ch.sql:303` and the upstream condition read one | true | line 303 and line 192 at 7bafb952 |
| 39 | research/bcfishpass_known_habitat.md:71 | the parent stream: more than one label here, every code in the five queries, `ch.sql:189` | true | line 189 at 7bafb952 |
| 40 | research/bcfishpass_known_habitat.md:71 | the other file has what the step finds on a one-label code | true | read |
| 41 | research/README.md:12 | from a one-label code it reached another river, and from a coastal river's it still can | true | scratch |
| 42 | data-raw/parameters_fresh.R:24-26 | two parts are fresh's own, for the five species | true | as rows 7 and 8 |
| 43 | planning/active/task_plan.md:15 | a coastal river has a two-label code | **false** (finding 1) | as row 1 |
| 44 | planning/active/progress.md:115; tests/testthat/test-frs_connectivity_wsg.R:719 | coastal rivers' two-label codes | the same narrowing (finding 1) | as row 1 |
| 45 | planning/active/progress.md:120 | no pairs in six groups, 2 in LSKE at one place, a connector | true | the two logs |
| 46 | round 3, finding 1 | "runs into the sea" | gone everywhere outside the review files; the sentence that took its place is finding 1 here | grep over the repo |
| 47 | round 3, finding 2 | the smallest river bounds the spawning | gone: header, column, log | grep |
| 48 | round 3, finding 3 | one script writes every count; the connector in no log | gone: both provenance lines name both scripts, the place is in `rivers_pairs.csv`, and its length is no longer quoted | grep; logs |
| 49 | round 3, finding 4 | the group difference given of the upstream check alone | gone from both texts | read |
| 50 | round 3, finding 5 | "the two can differ only for" a river with another river's spawning | gone; no copy | grep |

## Findings

- **[severity: fragile]** R/frs_cluster.R:53-56 (man/frs_cluster.Rd:75-78), research/fwa_upstream_predicate.md:3, :174-176 and :200-203, planning/active/task_plan.md:15; narrower copies at planning/active/progress.md:115 and tests/testthat/test-frs_connectivity_wsg.R:719 — "A coastal river has a code of two labels, and the first is a stretch of coast" is false for rivers on the smaller coastal islands. The guide's Table 7 gives those three labels: the prefix, the island, and the place along the island's shore. So the parent the step tries is the island's code (`905.354245`), not a coast prefix, and it is no stream either. The Atlas has them: on prefixes 905, 915, 925, 935 and 955 it holds 153 named stream segments that start at 0 m with a three-label code and none with two (single-line streams only). Run on the scratch server at 0 m: a cluster on `905.354245.169155` is kept by spawning on `905.354245.211709`, another stream of that island, in both directions; it is removed at 1,000 m, and by spawning on another island or on `920`. At the other end, the Alsek, which the guide puts in the coastal series, has one label: `990`, the TATR row of `inst/extdata/wsg_outlet.csv`. Why it matters: a reader of the help with an island table takes the caveat not to apply, and whoever takes up #438 from these texts counts and guards two-label 9xx codes and leaves the island streams out. The body of #438 has the same sentence and the same count query. **This is the coastal sentence of the `confluence_m` help, wrong for the third time, so by the brief it is cut.** What holds without naming a set: a code of more than one label is tried whether or not its parent code is a stream, and where it is not one, as on the coast, the check can still count another river under that code (#438).
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

## Checked and not filed

- The rivers header, the group difference and the provenance lines hold. Of the four sentences on the watch list, only the coastal one is hit.
- "Two differences have nothing to do with `known`" (rows 6 and 37) is right for the rearing cluster check of bull trout, chinook, coho, steelhead and westslope cutthroat, which is what the paragraph is about. Read as a full list for the function it would be wrong: bcfishpass clusters no sockeye rearing, where the bundled settings do (data-raw/parameters_fresh.R:28-30). If that paragraph is touched again, leaving out the number removes the doubt.
- Rows 7 to 9 of the table in research/fwa_upstream_predicate.md:217-225 were not in the log before the guard; their "through 0.68.1" value is TRUE, because the guard only takes answers away.
- The Atlas counts are `resultType=hits` totals for segments with a name, edge type 1000 and a start at 0 m, so they undercount; unnamed streams and mouths drawn as connectors are not in them.
- No query was made on the local fwapg. `rivers.csv` and `rivers_pairs.csv` were checked against each other and against the log before the rewrite, not run again on real rows.
- Private text in the branch's added lines: searched for home paths, host names and network addresses; none found.
