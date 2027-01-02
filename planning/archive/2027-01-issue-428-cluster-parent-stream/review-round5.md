# Code-check round 5 (#428): enumeration of round 4's fixes

## Checklist read

- code-check-infra.md: in full.
- code-check-python.md: in full.
- code-check.md: the prose of all 14 sections under `## Mechanisms` (tables skipped), "Documentation Staleness" and "An assertion that matches an interpolated value cannot see the claim around it"; the other 23 headings not read.
- code-check-r.md: "`on.exit()` at a script's top level never fires", "A `data-raw/` script must load the source tree, not the installed package", "Postgres row order is never fixed unless the query fixes it, …", "Rscript reads a script as it runs, …"; the other 140 not read (no executable line changed since round 4).
- code-check-spatial.md: "A relation between FWA watershed codes is not a place", "FWA lookup area follows watershed codes, …", "FWA main flow is not edge type 1000 alone", "FWA `upstream_route_measure` misses the next segment's start", "A Freshwater Atlas main stem's downstream end …"; the other 98 not read.
- code-check-shell.md: none of its 81 headings names anything this commit changes.
- index, diff and changed files read from file: the index, and the diff of round 4's fixes; the changed texts in the checkout at 4abf01eb.

## Enumeration

Bounded to the sentences round 4's commit adds or changes, each copy of those facts, and the body of #438. "Scratch" is the scratch server, on made-up session temp tables through `frs_cluster()`, with `direction` as `"upstream"` and as `"both"`.

Total: 41 rows.

| # | place | claim | verdict | how checked |
|---|---|---|---|---|
| 1 | R/frs_cluster.R:53-54 | on a longer code, whether any stream carries the parent code is not checked | true | `.frs_cluster_up_pred()` asks only the measure and `nlevel() > 1` |
| 2 | R/frs_cluster.R:54-55 | no stream carries the `920` of `920.388982`; it is a stretch of coast | true | guide, Table 6: 920 is a region, Church Point to Cape Scott (East); findings.md:31 has the count; `wsg_outlet.csv` has no outlet on `920` alone |
| 3 | R/frs_cluster.R:55-56 | there the check can still count another river under that code | true | scratch: `920.388982` at 0 m, spawning on `920.559826`: kept in both; on `930.100000`: removed |
| 4 | R/frs_cluster.R:51-53 | a code of one label has no parent, and a cluster there is not kept by another river | true | scratch: `100` at 0 m, spawning on `900.100000`: removed in both |
| 5 | R/frs_cluster.R:56-57 | default `10` | true | formals and the Rd |
| 6 | man/frs_cluster.Rd:72-79 | the same as 1 to 5 | true | roxygen rerun in a copy: byte-identical |
| 7 | R/frs_cluster.R:749-752 | on one label `subpath()` is the empty ltree, every code is under it, TRUE for any river whose code sorts above | true | function body; `confluence.tsv`, and the "through 0.68.1" column |
| 8 | R/frs_cluster.R:752-753 | on an empty code never TRUE for a code under the cluster's own | true | function body: the tributary arm excludes it, the side channel arm needs an empty code |
| 9 | R/frs_cluster.R:754 | whether any stream carries the parent code is not checked | true | as 1 |
| 10 | R/frs_cluster.R:274-276 | the step is tried where the code has more than one label | true | code |
| 11 | R/frs_habitat.R:1075-1080 | "Other differences" than the three about `known`: groups read, and the parent step | true; no count is claimed now | code, and the bcfishpass lines cited in findings.md |
| 12 | man/frs_habitat_connect.Rd:116-122 | the same | true | roxygen rerun in a copy: byte-identical |
| 13 | data-raw/cluster_confluence_link_428.R:31-32 | two rivers are two first labels; two rivers of one coast prefix read as one | true | `subltree(wscode_ltree, 0, 1)` and `a.river <> b.river` |
| 14 | data-raw/cluster_confluence_link_428.R:32 | #438 is about those | true | the body of #438 |
| 15 | data-raw/fwa_upstream_checks_423.R:9-11 | the step is tried on more than one label, whether or not any stream carries the parent code | true | the script evaluates `.frs_cluster_up_pred()` itself |
| 16 | planning/active/findings.md:31 | 32,893 segments = 31,420 + 1,473; 31,420 = 20,369 + 11,051 | arithmetic true; source not checked, as briefed | 20,369 + 11,051 + 1,194 + 279 = 32,893 with #438's rows |
| 17 | planning/active/findings.md:31 | 25,990 watershed codes | arithmetic true; source not checked | 15,138 + 10,833 + 7 + 12 |
| 18 | planning/active/findings.md:31 | the other 1,473 are on 100, 200, 300, 600 and 800 | agrees with #438 | 1,194 + 279, and the labels of those two rows |
| 19 | planning/active/findings.md:31 | the three-label ones are the islands | true | guide, Table 7: on a coastal island level 2 names the island |
| 20 | planning/active/findings.md:29-30 | `900` case TRUE; 37 groups: 7, 12, 9, 7, 1, 1 | true | scratch; recounted from `wsg_outlet.csv` |
| 21 | planning/active/progress.md:115 | round 2: the guard does not reach a longer code whose parent code no stream carries, as on the coast | true | rows 1 and 3 |
| 22 | planning/active/progress.md:122 | 84 claims, then 50; round 3's fixes are 50d713a8 | true | the two review files; git log |
| 23 | planning/active/progress.md:122 | the sentence was wrong three times | true | findings of rounds 2, 3 and 4 |
| 24 | planning/active/progress.md:122 | the sentence now says what the code does, and #438 holds the count | true | rows 1, 27 and 33 |
| 25 | planning/active/task_plan.md:15 | the guard asks for more than one label, not for a parent stream; on the coast, among other places, no stream carries the parent code | true of a coastal river's own code, which is what it speaks of | rows 1, 2 and 16 |
| 26 | planning/active/task_plan.md:15 | on the coast nothing has been counted | **false** since the same commit | findings.md:31 and #438 count it; finding 1 |
| 27 | research/fwa_upstream_predicate.md:3, :198 | on a longer code the step runs whether or not any stream carries the parent code | true | as 1 |
| 28 | research/fwa_upstream_predicate.md:198-200 | there the second call counts spawning on another river under that code whose codes sort above | true | scratch: `920.559826` kept; `920.100000`, sorting below, removed; a local code missing or sorting below: not TRUE |
| 29 | research/fwa_upstream_predicate.md:200-201 | #438 holds how many mouths that is | **false**: it holds segments and watershed codes | the body of #438; finding 2 |
| 30 | research/fwa_upstream_predicate.md:222 | `900.100000` at 0 m, `900.200000`, under a parent code no stream carries: TRUE, TRUE before | true | scratch; `confluence.tsv`, last row; the guard only takes answers away |
| 31 | research/README.md:12 | from a one-label code it reached another river; where no stream carries the parent code it still can | true | rows 3 and 4 |
| 32 | research/bcfishpass_known_habitat.md:71 | "Other differences" than the three, two of them given | true; no count is claimed now | as 11 |
| 33 | tests/testthat/test-frs_connectivity_wsg.R:718-719 | tried only on two labels or more; one whose parent code no stream carries is #438 | true | code; the tests of #428 pass on scratch |
| 34 | data-raw/parameters_fresh.R:24-26, data-raw/sql_baseline_323.R:15-18, research/bcfishpass_known_habitat.md:77, tests/testthat/test-frs_cluster.R:95 | tried only where the code has more than one label | true | code |
| 35 | #438, title and opening | at a mouth where no stream carries the parent code, a cluster can be kept by a river it does not join; stored flags not measured | true | rows 1 and 3 |
| 36 | #438, Problem | a longer code always has a parent code, not always a parent stream; `920` a stretch of coast, `905.354245` an island | true | guide, section 2.5.1.2, Tables 6 and 7 |
| 37 | #438, Problem, table | both clusters are kept, in both directions | true | both rows run on scratch; at 1,000 m both are removed |
| 38 | #438, How far it reaches | four rows; #428's own case 3,754 segments | arithmetic true (16, 17); source not checked | `counts.tsv` for 3,754 |
| 39 | #438, How far it reaches | these count segments that pass the measure test, not clusters | true | as it says |
| 40 | #438, Proposed 1 and 2 | the script holds the query for one-label codes; bcfishpass's five queries run the step on every code, in one group | true | the script; findings.md |
| 41 | #438, Proposed 3 and 4 | test for a stream, not for prefixes, and not from the job's table alone; find the texts by `#438` | true as written; see below for the texts it does not find | code; `git grep` |

## Findings

Neither touches code, help, or what a run does.

- **[severity: fragile]** planning/active/task_plan.md:15 — "on the coast nothing has been counted" is false since the commit that rewrote this paragraph: findings.md:31, added by the same commit, and #438 count 31,420 segments there by the same test as #428's 3,754. Whoever reads this as the reason #438 was split off would count again, or take the reach as unknown. What is not counted is the clusters it reaches. Say that.
  - **Rule:** code-check.md "Documentation Staleness"
- **[severity: fragile]** research/fwa_upstream_predicate.md:200-201 — "#438 holds how many mouths that is" is not what #438 holds. It counts segments that start within 10 m of a mouth (20,369 on 15,138 codes in its first row) and watershed codes; several segments can share a mouth, and no row counts mouths. The same file is careful about this 25 lines on ("These count segments that pass the measure test"). A reader would quote the segments as mouths. Write "how many segments that is".
  - **Rule:** code-check.md "A proxy is not the property"

## Checked and not filed

- The sentence on which rivers the guard misses, wrong in rounds 2, 3 and 4, holds in every copy now. It names no set of rivers, and its one example is right.
- #438's last task finds the texts by `git grep '#438'`. If that issue ends in a changed guard, these also describe the rule and carry no `#438`: R/frs_cluster.R:275-276, R/frs_habitat.R:1078, data-raw/parameters_fresh.R:24, research/bcfishpass_known_habitat.md:71 and :77, tests/testthat/test-frs_cluster.R:95. `git grep 'more than one label'` finds most of them.
- On the scratch server test-frs_connectivity_wsg.R gives 21 tests, 44 expectations, and the same 4 errors as in rounds 1 to 3, which come from what that server lacks.
- No query was made on the local fwapg. The counts of findings.md:31 and #438 were checked for arithmetic only.
- Private text in the commit's added lines: searched for home paths, host names, network addresses and repository paths; none found.
